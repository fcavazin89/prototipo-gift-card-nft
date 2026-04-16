// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/PoVEngine.sol";

contract PoVEngineTest is Test {
    PoVEngine public engine;
    
    // Contas simuladas
    address public consumer = address(1);
    address public fraudsterMerchant = address(2);
    
    address public validator1 = address(10);
    address public validator2 = address(11);
    address public validator3 = address(12);

    function setUp() public {
        engine = new PoVEngine();

        // Enviar saldo base (ETH mock) para os participantes
        vm.deal(consumer, 100 ether);
        vm.deal(fraudsterMerchant, 1000 ether);
        vm.deal(validator1, 2000 ether);
        vm.deal(validator2, 2000 ether);
        vm.deal(validator3, 2000 ether);

        // Validadores fazem o Staking obrigatório de >1000 ether
        vm.startPrank(validator1);
        engine.stake{value: 1000 ether}(PoVEngine.ActorRole.Validator);
        vm.stopPrank();

        vm.startPrank(validator2);
        engine.stake{value: 1000 ether}(PoVEngine.ActorRole.Validator);
        vm.stopPrank();

        vm.startPrank(validator3);
        engine.stake{value: 1000 ether}(PoVEngine.ActorRole.Validator);
        vm.stopPrank();
    }

    function test_HealthySubmissionAndConsensus() public {
        // Consumidor honesto faz stake de 10 ether
        vm.startPrank(consumer);
        engine.stake{value: 10 ether}(PoVEngine.ActorRole.Consumer);
        
        // Consumidor envia métricas saudáveis (PoV Score ~ 8500 esperado)
        bytes32 commitments = keccak256("healthy_metrics");
        bytes32 subId = engine.submitMetrics(1, commitments);
        vm.stopPrank();

        // Validadores atestam as métricas provando o score 8500
        vm.prank(validator1);
        engine.attestMetrics(subId, 8500);

        vm.prank(validator2);
        engine.attestMetrics(subId, 8500);

        // Config de threshold é 3, precisa do último pra finalizar
        vm.prank(validator3);
        engine.attestMetrics(subId, 8500);

        // Verificando que a atestação foi consolidada em score definitivo
        (,, uint256 finalScore,,, bool finalized) = engine.attestations(subId);
        assertTrue(finalized);
        assertEq(finalScore, 8500);
    }

    function test_FraudDetectionAndSlashing() public {
        // Comerciante faz stake base (500 ether)
        vm.startPrank(fraudsterMerchant);
        engine.stake{value: 500 ether}(PoVEngine.ActorRole.Merchant);
        
        // Saldo inicial em "Staking" real deveria ser 500 ether;
        (uint256 initAmount, , , ) = engine.stakes(fraudsterMerchant);
        assertEq(initAmount, 500 ether);

        // Comerciante malicioco submete métricas falsas com volume inflado
        bytes32 fakeCommitment = keccak256("fake_volume_1_million");
        bytes32 subId = engine.submitMetrics(99, fakeCommitment);
        vm.stopPrank();

        // Validador 1 percebe a quebra de padrão on-chain/off-chain da fraude e reporta
        (uint256 valStakeInit, , , ) = engine.stakes(validator1);
        
        vm.startPrank(validator1);
        engine.reportFraud(subId, fraudsterMerchant);
        vm.stopPrank();

        // VALIDAR REGRAS DO SLASHING

        // 1. O SubID tem que estar congelado como fraude
        assertTrue(engine.isFraudulent(subId));

        // 2. O Merchant fraudador precisa perder 50% do stake (Penalty de 500 ether * 0.5 = 250 ether)
        (uint256 finalAmount, , , ) = engine.stakes(fraudsterMerchant);
        assertEq(finalAmount, 250 ether); // Restou metade

        // 3. Validador 1 ganha o Bounty (20% do penalizado: 250 ether * 0.20 = 50 ether)
        (uint256 valStakeFinal, , , ) = engine.stakes(validator1);
        assertEq(valStakeFinal, valStakeInit + 50 ether);
    }
}
