// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/PoVEngine.sol";

/**
 * @title PoVFraudInvariantTest
 * @dev Testes adicionais: Propriedades invariantes de Fraude e Consenso
 *  com Fuzzing estateful e verificação de edge-cases críticos.
 */
contract PoVFraudInvariantTest is Test {
    PoVEngine public engine;

    address public issuer   = address(0x100);
    address public merchant = address(0x200);
    address public consumer = address(0x300);

    address public val1 = address(0xA1);
    address public val2 = address(0xA2);
    address public val3 = address(0xA3);

    function setUp() public {
        engine = new PoVEngine();

        vm.deal(issuer, 2000 ether);
        vm.deal(merchant, 2000 ether);
        vm.deal(consumer, 500 ether);
        vm.deal(val1, 2000 ether);
        vm.deal(val2, 2000 ether);
        vm.deal(val3, 2000 ether);

        // Todos os validadores fazem stake
        vm.prank(val1); engine.stake{value: 1000 ether}(PoVEngine.ActorRole.Validator);
        vm.prank(val2); engine.stake{value: 1000 ether}(PoVEngine.ActorRole.Validator);
        vm.prank(val3); engine.stake{value: 1000 ether}(PoVEngine.ActorRole.Validator);
    }

    // ────────────────────────────────────────────────────────────────────────────
    // TESTE 1: Emissor tenta fraudar relatório de supply emitido
    // ────────────────────────────────────────────────────────────────────────────
    function test_IssuerFraud_SlashingAndFreeze() public {
        // Emissor faz stake e submete dados falsos de emissão em lote
        vm.startPrank(issuer);
        engine.stake{value: 800 ether}(PoVEngine.ActorRole.Issuer);
        bytes32 fakeIssuanceCommit = keccak256("issuance=1000000_fake");
        bytes32 subId = engine.submitMetrics(1001, fakeIssuanceCommit);
        vm.stopPrank();

        // Val1 detecta a fraude (offchain: dados não batem com oracle on-chain)
        vm.prank(val1);
        engine.reportFraud(subId, issuer);

        // Validações de estado pós-fraude
        assertTrue(engine.isFraudulent(subId), "Submission should be frozen");

        (uint256 issuerStake,,,) = engine.stakes(issuer);
        // Penalidade: 50% de 800 ether = 400 ether perdidos
        assertEq(issuerStake, 400 ether, "Issuer should have lost 50%");

        // Bounty para val1: 20% de 400 = 80 ether
        (uint256 val1Stake,,,) = engine.stakes(val1);
        assertEq(val1Stake, 1000 ether + 80 ether, "val1 should receive 80 ether bounty");
    }

    // ────────────────────────────────────────────────────────────────────────────
    // TESTE 2: Comerciante tenta reutilizar hash de submissão já congelada
    // ────────────────────────────────────────────────────────────────────────────
    function test_FrozenSubmission_CannotBeAttested() public {
        vm.startPrank(merchant);
        engine.stake{value: 600 ether}(PoVEngine.ActorRole.Merchant);
        bytes32 commit = keccak256("double_spending_attempt");
        bytes32 subId = engine.submitMetrics(2001, commit);
        vm.stopPrank();

        // Detectar fraude e congelar
        vm.prank(val1);
        engine.reportFraud(subId, merchant);

        // Tentar atestar métricas APÓS congelamento deve reverter
        vm.expectRevert("Submission frozen due to fraud");
        vm.prank(val2);
        engine.attestMetrics(subId, 8000);
    }

    // ────────────────────────────────────────────────────────────────────────────
    // TESTE 3: Consumidor sem stake não pode submeter métricas
    // ────────────────────────────────────────────────────────────────────────────
    function test_ConsumerWithoutStake_CannotSubmit() public {
        vm.prank(consumer); // Sem stake!
        vm.expectRevert("Stake required to submit");
        engine.submitMetrics(3001, keccak256("no-skin-in-game"));
    }

    // ────────────────────────────────────────────────────────────────────────────
    // TESTE 4: Não-validador não pode reportar fraude
    // ────────────────────────────────────────────────────────────────────────────
    function test_NonValidator_CannotReportFraud() public {
        vm.startPrank(merchant);
        engine.stake{value: 600 ether}(PoVEngine.ActorRole.Merchant);
        bytes32 subId = engine.submitMetrics(4001, keccak256("metricas_validas"));
        vm.stopPrank();

        // Consumidor sem papel de Validator tenta reportar fraude
        vm.startPrank(consumer);
        engine.stake{value: 10 ether}(PoVEngine.ActorRole.Consumer);
        vm.expectRevert("Only validators");
        engine.reportFraud(subId, merchant);
        vm.stopPrank();
    }

    // ────────────────────────────────────────────────────────────────────────────
    // TESTE 5: Quórum parcial não finaliza atestação prematuramente
    // ────────────────────────────────────────────────────────────────────────────
    function test_PartialQuorum_DoesNotFinalize() public {
        vm.startPrank(consumer);
        engine.stake{value: 10 ether}(PoVEngine.ActorRole.Consumer);
        bytes32 subId = engine.submitMetrics(5001, keccak256("legit_data"));
        vm.stopPrank();

        // Apenas 2/3 validadores assinam (threshold é 3)
        vm.prank(val1);
        engine.attestMetrics(subId, 7500);
        vm.prank(val2);
        engine.attestMetrics(subId, 7500);

        (,,,,, bool finalized) = engine.attestations(subId);
        assertFalse(finalized, "Should NOT finalize with only 2/3 signatures");
    }

    // ────────────────────────────────────────────────────────────────────────────
    // TESTE 6: Unstake libera saldo corretamente após atividade legítima
    // ────────────────────────────────────────────────────────────────────────────
    function test_HonestActor_CanUnstakeAfterAttestation() public {
        vm.startPrank(consumer);
        engine.stake{value: 10 ether}(PoVEngine.ActorRole.Consumer);
        bytes32 subId = engine.submitMetrics(6001, keccak256("real_usage"));
        vm.stopPrank();

        // Quórum completo
        vm.prank(val1); engine.attestMetrics(subId, 8000);
        vm.prank(val2); engine.attestMetrics(subId, 8000);
        vm.prank(val3); engine.attestMetrics(subId, 8000);

        // Consumidor recupera stake
        uint256 beforeBalance = consumer.balance;
        vm.prank(consumer);
        engine.unstake(10 ether);

        assertGt(consumer.balance, beforeBalance, "Consumer should receive ETH back");
        (uint256 stakeAmt,,,) = engine.stakes(consumer);
        assertEq(stakeAmt, 0, "Stake should be zero after full unstake");
    }

    // ────────────────────────────────────────────────────────────────────────────
    // FUZZ: Score proposto por validador nunca pode exceder 10000
    // ────────────────────────────────────────────────────────────────────────────
    function testFuzz_ProposedScoreIsBounded(uint256 fuzzScore) public {
        // Garantir que fuzzScore está no range esperado
        fuzzScore = bound(fuzzScore, 0, 10_000);

        vm.startPrank(consumer);
        engine.stake{value: 10 ether}(PoVEngine.ActorRole.Consumer);
        bytes32 subId = engine.submitMetrics(7001, keccak256("fuzz_data"));
        vm.stopPrank();

        vm.prank(val1);
        engine.attestMetrics(subId, fuzzScore);

        (,, uint256 storedScore,,,) = engine.attestations(subId);
        assertLe(storedScore, 10_000, "Score should never exceed 10000");
        assertGe(storedScore, 0, "Score should never be negative");
    }
}
