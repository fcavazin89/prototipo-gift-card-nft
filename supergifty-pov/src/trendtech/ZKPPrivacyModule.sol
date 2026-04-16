// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./TrendTechModule.sol";

/**
 * @title ZKPPrivacyModule
 * @dev Módulo TrendTech para "Privacidade por Design" via ZK-SNARKs/Semaphore.
 *
 * Funcionalidades:
 *   1. Toggle de privacidade: ativação condicional baseada em valor, tipo de merchant e preferência.
 *   2. Verificação de prova ZK com registro de nullifier (anti double-spend).
 *   3. Rate limiting: uma prova por janela de tempo por instância.
 *   4. Score de relevância baseado na adoção de ZKP pelos usuários.
 */
contract ZKPPrivacyModule is TrendTechModule {

    // ─── Interface do verificador ZKP ─────────────────────────────────────────

    interface IZKPVerifier {
        function verifyProof(uint256[8] calldata proof, uint256[4] calldata publicSignals) external view returns (bool);
        function markNullifierUsed(bytes32 nullifier) external;
        function isNullifierUsed(bytes32 nullifier) external view returns (bool);
        function getCurrentNullifierRoot() external view returns (bytes32);
    }

    // ─── Estruturas ───────────────────────────────────────────────────────────

    struct PrivacyConfig {
        bool    zkpEnabled;
        uint256 anonymitySetSize;      // Mínimo de participantes no conjunto de anonimato
        bytes32 nullifierRoot;         // Raiz Merkle de nullifiers válidos
        uint256 lastProofTimestamp;    // Anti-spam: intervalo mínimo entre provas
        uint256 proofCooldownSecs;     // Ex: 60s entre provas consecutivas
    }

    // ─── Estado ───────────────────────────────────────────────────────────────

    IZKPVerifier public zkpVerifier;
    mapping(bytes32 => PrivacyConfig) public privacyConfigs;

    // Contadores para score de relevância
    uint256 public totalProofsGenerated;
    uint256 public totalZKPActivations;

    // ─── Eventos ──────────────────────────────────────────────────────────────

    event ZKPActivated(bytes32 indexed instanceId, uint256 anonymitySetSize);
    event ZKPProofVerified(bytes32 indexed txCommitment, bytes32 nullifier, uint256 timestamp);
    event ZKPProofRejected(bytes32 indexed txCommitment, string reason);

    constructor(address _zkpVerifier) {
        zkpVerifier = IZKPVerifier(_zkpVerifier);
        moduleMetadata = ModuleMetadata({
            trendId: "PRIVACY_BY_DESIGN",
            technologyStandard: "Semaphore/ZK-SNARKs",
            version: "4.0.0",
            deployedAt: block.timestamp,
            auditor: address(0),
            isOptional: true
        });
    }

    // ─── Configuração de privacidade ─────────────────────────────────────────

    /**
     * @dev Gera configuração de privacidade baseada em valor, merchant e preferência.
     * Decisão é determinística e auditável on-chain.
     */
    function generateOptimalPrivacyConfig(
        uint256 transactionValue,
        uint256 merchantSensitivityTier, // 1-5: 5=saúde/educação, 1=varejo comum
        uint256 userPreferenceScore,     // 0-10 (off-chain, registrado por assinatura)
        bool    regulatoryRequirement
    ) external pure returns (bool zkpShouldBeEnabled, uint256 recommendedAnonymitySet) {

        // Tier de valor: 1=<$10, 2=<$100, 3=<$1000, 4=<$10k, 5=>$10k
        uint256 valueTier =
            transactionValue >= 10_000e18 ? 5 :
            transactionValue >= 1_000e18  ? 4 :
            transactionValue >= 100e18    ? 3 :
            transactionValue >= 10e18     ? 2 : 1;

        zkpShouldBeEnabled = (
            valueTier >= 3               ||
            merchantSensitivityTier >= 4 ||
            userPreferenceScore >= 8     ||
            regulatoryRequirement
        );

        if (zkpShouldBeEnabled) {
            // Quanto maior o risco, maior o conjunto de anonimato exigido
            uint256 riskScore = valueTier + merchantSensitivityTier;
            recommendedAnonymitySet =
                riskScore >= 8 ? 1000 :
                riskScore >= 6 ? 500  :
                riskScore >= 4 ? 100  : 50;
        }
    }

    /**
     * @dev Ativa privacidade ZKP para uma instância.
     */
    function activateZKP(
        bytes32 instanceId,
        uint256 anonymitySetSize,
        uint256 cooldownSecs
    ) external {
        privacyConfigs[instanceId] = PrivacyConfig({
            zkpEnabled: true,
            anonymitySetSize: anonymitySetSize,
            nullifierRoot: zkpVerifier.getCurrentNullifierRoot(),
            lastProofTimestamp: 0,
            proofCooldownSecs: cooldownSecs
        });
        totalZKPActivations++;
        emit ZKPActivated(instanceId, anonymitySetSize);
    }

    // ─── Verificação de provas ZK ─────────────────────────────────────────────

    /**
     * @dev Verifica prova ZK para uma transação privada.
     * Registra o nullifier para prevenção de double-spend.
     */
    function verifyPrivateTransaction(
        bytes32 txCommitment,
        uint256[8] calldata proof,
        uint256[4] calldata publicSignals
    ) external returns (bool valid) {

        PrivacyConfig storage config = privacyConfigs[txCommitment];
        require(config.zkpEnabled, "ZKP not enabled for this instance");

        // Rate limiting
        require(
            block.timestamp >= config.lastProofTimestamp + config.proofCooldownSecs,
            "Proof cooldown active"
        );

        // Verificar nullifier não foi usado (anti double-spend)
        bytes32 nullifier = bytes32(publicSignals[0]);
        if (zkpVerifier.isNullifierUsed(nullifier)) {
            emit ZKPProofRejected(txCommitment, "Nullifier already used");
            return false;
        }

        // Verificar prova criptográfica
        valid = zkpVerifier.verifyProof(proof, publicSignals);

        if (valid) {
            zkpVerifier.markNullifierUsed(nullifier);
            config.lastProofTimestamp = block.timestamp;
            totalProofsGenerated++;
            emit ZKPProofVerified(txCommitment, nullifier, block.timestamp);
        } else {
            emit ZKPProofRejected(txCommitment, "Invalid proof");
        }
    }

    // ─── Score de relevância ──────────────────────────────────────────────────

    function evaluateTrendRelevance(bytes32 /*instanceId*/)
        public
        view
        override
        returns (uint256 currentScore, bytes32[] memory signals)
    {
        // Score baseado em: total de ativações e provas geradas (crescimento = alta relevância)
        currentScore = (totalZKPActivations * 5) + (totalProofsGenerated * 2);
        if (currentScore > 1000) currentScore = 1000;

        signals = new bytes32[](2);
        signals[0] = bytes32(totalZKPActivations);
        signals[1] = bytes32(totalProofsGenerated);
    }
}
