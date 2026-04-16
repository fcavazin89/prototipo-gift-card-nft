// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./TrendTechModule.sol";

/**
 * @title ComplianceOracleAdapter
 * @dev Módulo TrendTech para conformidade regulatória dinâmica.
 * Integra a tendência de "Regulação de Stablecoins" com Chainlink Oracle.
 *
 * Pilares:
 *   1. Validação de jurisdição (KYC, limites por transação, emissores autorizados)
 *   2. Travel Rule AML para transações cross-border
 *   3. Score de relevância baseado em volume de queries e alertas ativos
 */
contract ComplianceOracleAdapter is TrendTechModule {

    // ─── Interfaces externas (mock para testes; substituir por Chainlink em prod) ──

    interface IComplianceOracle {
        function getUserKYCLevel(address user) external view returns (uint256);
        function verifyTravelRule(address from, address to, uint256 value, string calldata jurisdiction) external view returns (bool);
        function getQueryVolume(bytes32 instanceId, uint256 period) external view returns (uint256);
        function getNewJurisdictionsCount(uint256 period) external view returns (uint256);
        function getRuleUpdatesCount(uint256 period) external view returns (uint256);
        function getActiveAlertsCount(bytes32 instanceId) external view returns (uint256);
    }

    // ─── Estruturas ───────────────────────────────────────────────────────────

    struct JurisdictionRules {
        bool     stablecoinAllowed;
        uint256  maxTransactionValue;
        bool     requiresKYC;
        uint256  kycLevel;             // 1=básico, 2=intermediário, 3=aprimorado
        address[] approvedIssuers;
        bool     travelRuleEnabled;
    }

    // ─── Estado ───────────────────────────────────────────────────────────────

    IComplianceOracle public complianceOracle;
    mapping(string => JurisdictionRules) public jurisdictionRules;
    address public admin;

    // ─── Eventos ──────────────────────────────────────────────────────────────

    event JurisdictionConfigured(string jurisdiction, bool stablecoinAllowed, bool requiresKYC);
    event ComplianceCheckPassed(address indexed user, string jurisdiction, uint256 value);
    event ComplianceCheckFailed(address indexed user, string jurisdiction, string reason);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin");
        _;
    }

    constructor(address _oracle, address _admin) {
        complianceOracle = IComplianceOracle(_oracle);
        admin = _admin;
        moduleMetadata = ModuleMetadata({
            trendId: "STABLECOIN_REGULATION",
            technologyStandard: "Chainlink Oracle",
            version: "4.0.0",
            deployedAt: block.timestamp,
            auditor: address(0),
            isOptional: true
        });
    }

    // ─── Configuração de jurisdições ──────────────────────────────────────────

    function configureJurisdiction(
        string calldata jurisdiction,
        bool stablecoinAllowed,
        uint256 maxTxValue,
        bool requiresKYC,
        uint256 kycLevel,
        bool travelRuleEnabled
    ) external onlyAdmin {
        JurisdictionRules storage rules = jurisdictionRules[jurisdiction];
        rules.stablecoinAllowed  = stablecoinAllowed;
        rules.maxTransactionValue = maxTxValue;
        rules.requiresKYC        = requiresKYC;
        rules.kycLevel           = kycLevel;
        rules.travelRuleEnabled  = travelRuleEnabled;
        emit JurisdictionConfigured(jurisdiction, stablecoinAllowed, requiresKYC);
    }

    // ─── Validação de compliance ──────────────────────────────────────────────

    /**
     * @dev Ponto central de validação de uma transação contra as regras da jurisdição.
     */
    function validateCompliance(
        address user,
        address merchant,
        uint256 value,
        string calldata jurisdiction
    ) external returns (bool compliant, string memory reason) {

        JurisdictionRules storage rules = jurisdictionRules[jurisdiction];

        if (!rules.stablecoinAllowed) {
            emit ComplianceCheckFailed(user, jurisdiction, "Stablecoin not authorized");
            return (false, "Stablecoin not authorized in jurisdiction");
        }

        if (value > rules.maxTransactionValue) {
            emit ComplianceCheckFailed(user, jurisdiction, "Exceeds jurisdictional limit");
            return (false, "Transaction exceeds jurisdictional limit");
        }

        if (rules.requiresKYC) {
            uint256 userKYCLevel = complianceOracle.getUserKYCLevel(user);
            if (userKYCLevel < rules.kycLevel) {
                emit ComplianceCheckFailed(user, jurisdiction, "Insufficient KYC level");
                return (false, "Insufficient KYC level for jurisdiction");
            }
        }

        if (rules.approvedIssuers.length > 0) {
            bool isApproved = false;
            for (uint i = 0; i < rules.approvedIssuers.length; i++) {
                if (rules.approvedIssuers[i] == merchant) {
                    isApproved = true;
                    break;
                }
            }
            if (!isApproved) {
                emit ComplianceCheckFailed(user, jurisdiction, "Issuer not authorized");
                return (false, "Issuer not authorized in jurisdiction");
            }
        }

        if (rules.travelRuleEnabled && user != merchant) {
            bool travelRuleOk = complianceOracle.verifyTravelRule(user, merchant, value, jurisdiction);
            if (!travelRuleOk) {
                emit ComplianceCheckFailed(user, jurisdiction, "Travel Rule failed");
                return (false, "Travel Rule compliance failed");
            }
        }

        emit ComplianceCheckPassed(user, jurisdiction, value);
        return (true, "Compliant");
    }

    // ─── Score de relevância da tendência (impl. obrigatória do módulo base) ──

    function evaluateTrendRelevance(bytes32 instanceId)
        public
        view
        override
        returns (uint256 currentScore, bytes32[] memory signals)
    {
        uint256 queryVolume       = complianceOracle.getQueryVolume(instanceId, 30 days);
        uint256 newJurisdictions  = complianceOracle.getNewJurisdictionsCount(30 days);
        uint256 ruleUpdates       = complianceOracle.getRuleUpdatesCount(30 days);
        uint256 activeAlerts      = complianceOracle.getActiveAlertsCount(instanceId);

        // Score 0-1000 ponderado
        currentScore =
            (queryVolume      * 4)  +   // max 400
            (newJurisdictions * 50) +   // max 250
            (ruleUpdates      * 30) +   // max 150
            (activeAlerts     * 40);    // max 200

        if (currentScore > 1000) currentScore = 1000;

        signals = new bytes32[](4);
        signals[0] = bytes32(queryVolume);
        signals[1] = bytes32(newJurisdictions);
        signals[2] = bytes32(ruleUpdates);
        signals[3] = bytes32(activeAlerts);
    }
}
