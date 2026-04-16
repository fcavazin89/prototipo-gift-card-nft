// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title TrendTechModule
 * @dev Contrato abstrato base para módulos TrendTech.
 * Define o ciclo de vida (ativação/desativação), score de relevância da tendência
 * e o padrão de eventos para monitoramento on-chain.
 *
 * Baseado no Paper: "TrendTech no GIFTY CARD NFT" (Cavazin, 2025)
 * DOI: 10.6084/m9.figshare.30275845
 */
abstract contract TrendTechModule {

    // ─── Estruturas ───────────────────────────────────────────────────────────

    struct ModuleMetadata {
        string  trendId;              // Tendência habilitada (ex: "TOKENIZATION_RWA")
        string  technologyStandard;   // Padrão (ex: "ERC-6551", "Semaphore")
        string  version;              // SemVer do módulo
        uint256 deployedAt;           // Timestamp de deploy
        address auditor;              // Auditoria de segurança
        bool    isOptional;           // Pode ser desativado sem afetar o core
    }

    struct TrendConfig {
        bool     enabled;                // Módulo ativo?
        uint256  activationThreshold;    // Score >= X → ativar
        uint256  deactivationThreshold;  // Score <= X → desativar
        address[] approvedIntegrations;  // Oráculos e parceiros autorizados
    }

    // ─── Estado ───────────────────────────────────────────────────────────────

    ModuleMetadata public moduleMetadata;

    // instanceId = keccak256(tokenId ou merchantId, dependendo do módulo)
    mapping(bytes32 => TrendConfig) public moduleConfigs;

    // ─── Eventos ──────────────────────────────────────────────────────────────

    event TrendModuleActivated(
        bytes32 indexed instanceId,
        string  trendId,
        uint256 activationScore,
        uint256 timestamp
    );

    event TrendModuleDeactivated(
        bytes32 indexed instanceId,
        string  trendId,
        string  reason,
        uint256 timestamp
    );

    // ─── Interface obrigatória para subclasses ────────────────────────────────

    /**
     * @dev Avalia a relevância atual da tendência para a instância.
     * @return currentScore  0-1000 (1000 = extremamente relevante)
     * @return signals       Hashes dos sinais de mercado utilizados
     */
    function evaluateTrendRelevance(bytes32 instanceId)
        public
        view
        virtual
        returns (uint256 currentScore, bytes32[] memory signals);

    // ─── Lógica de ciclo de vida ─────────────────────────────────────────────

    /**
     * @dev Keeper ou oracle chama periodicamente para auto-gestão do módulo.
     */
    function autoActivateIfRelevant(bytes32 instanceId) external {
        TrendConfig storage config = moduleConfigs[instanceId];
        require(config.enabled, "Module disabled by governance");

        (uint256 score, ) = evaluateTrendRelevance(instanceId);

        if (score >= config.activationThreshold) {
            _activateModule(instanceId, score);
        } else if (score <= config.deactivationThreshold) {
            _deactivateModule(instanceId, "Trend relevance below threshold");
        }
    }

    function _activateModule(bytes32 instanceId, uint256 score) internal virtual {
        emit TrendModuleActivated(instanceId, moduleMetadata.trendId, score, block.timestamp);
    }

    function _deactivateModule(bytes32 instanceId, string memory reason) internal virtual {
        emit TrendModuleDeactivated(instanceId, moduleMetadata.trendId, reason, block.timestamp);
    }
}
