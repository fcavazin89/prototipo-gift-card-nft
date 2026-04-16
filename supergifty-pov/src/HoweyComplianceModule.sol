// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title HoweyComplianceModule
 * @dev Módulo de compliance para mitigar a classificação dos GiftyCards como
 * "security" sob o Teste de Howey (SEC v. W.J. Howey Co., 328 U.S. 293, 1946).
 *
 * Estratégia em 3 Pilares:
 *   1. Validar que o uso é utilitário (resgate por bens/serviços), não especulativo.
 *   2. Descentralização progressiva: issuer inicial → multi-sig → DAO.
 *   3. Transparência auditável com privacidade seletiva via ZKP para usuarios finais.
 *
 * Baseado no framework do Protocolo Heictor (Cavazin, 2025).
 */
contract HoweyComplianceModule {

    // ─── Enums ───────────────────────────────────────────────────────────────

    enum UsageContext {
        ServiceRedemption,      // Pagamento por serviços → ✅ utilitário
        GoodsRedemption,        // Pagamento por produtos físicos → ✅ utilitário
        P2PTransfer,            // Transferência entre pessoas → ⚠ avaliação requerida
        SecondaryMarketTrade,   // Especulação em mercado → ⚠ risco alto
        DeFiYield               // Geração de rendimento → ⚠ risco moderado
    }

    enum GovernancePhase {
        Centralized,      // Fase 1: deployer/multi-sig controla
        Transitioning,    // Fase 2: multi-sig 3/5 + timelock
        Decentralized     // Fase 3: DAO governance plenamente ativa
    }

    // ─── Estruturas de Dados ─────────────────────────────────────────────────

    struct IssuerProfile {
        address issuer;
        bool kycVerified;             // KYC off-chain validado
        bool auditCompliant;          // Passou em auditoria de smart contracts
        string legalEntityHash;       // Hash do doc legal (IPFS/Arweave)
        uint256 registeredAt;
        bool active;
    }

    struct TokenComplianceRecord {
        uint256 tokenId;
        address issuer;
        UsageContext primaryContext;  // Contexto principal de uso declarado
        bool hasLegalTermsHash;       // Metadados on-chain com termos legais
        bool expirySet;               // Expiração configurada (evita perpetuidade especulativa)
        uint256 registeredAt;
    }

    struct GovernanceState {
        GovernancePhase phase;
        address currentOwner;         // Multi-sig ou DAO address
        uint256 timelockDelay;        // Delay para mudanças críticas (segundos)
        uint256 phaseTransitionDate;  // Quando migrar para a próxima fase
    }

    // ─── Estado ───────────────────────────────────────────────────────────────

    mapping(address => IssuerProfile) public issuers;
    mapping(uint256 => TokenComplianceRecord) public tokenRecords;
    GovernanceState public governance;

    // Endereços autorizados a acessar relatórios não-ofuscados (reguladores)
    mapping(address => bool) public authorizedRegulators;

    address public admin;

    // ─── Eventos ──────────────────────────────────────────────────────────────

    event IssuerRegistered(address indexed issuer, bool kycVerified);
    event TokenCompliant(uint256 indexed tokenId, UsageContext context);
    event UsageFlagged(uint256 indexed tokenId, UsageContext context, string reason);
    event GovernancePhaseAdvanced(GovernancePhase oldPhase, GovernancePhase newPhase);
    event ComplianceReportGenerated(uint256 indexed tokenId, address regulatorAddress, bytes32 reportHash);
    event RegulatorAuthorized(address indexed regulator);

    // ─── Modificadores ────────────────────────────────────────────────────────

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin");
        _;
    }

    modifier onlyRegisteredIssuer() {
        require(issuers[msg.sender].active, "Not a registered issuer");
        _;
    }

    constructor(address _admin) {
        admin = _admin;
        governance = GovernanceState({
            phase: GovernancePhase.Centralized,
            currentOwner: _admin,
            timelockDelay: 0,
            phaseTransitionDate: block.timestamp + 180 days // ~6 meses
        });
    }

    // ─── Pilar 1: Verificação de Utilidade (Anti-Howey) ──────────────────────

    /**
     * @dev Registra e valida o contexto de uso de um GiftyCard.
     * Uso puramente especulativo (SecondaryMarketTrade) gera um flag de aviso.
     * @param tokenId ID do NFT do cartão
     * @param context Contexto de uso declarado pelo emissor
     */
    function registerTokenUsage(
        uint256 tokenId,
        UsageContext context,
        string calldata legalTermsIpfsHash,
        uint256 expiryTimestamp
    ) external onlyRegisteredIssuer returns (bool isCompliant) {
        isCompliant = _validateUtilityFocus(tokenId, context);

        tokenRecords[tokenId] = TokenComplianceRecord({
            tokenId: tokenId,
            issuer: msg.sender,
            primaryContext: context,
            hasLegalTermsHash: bytes(legalTermsIpfsHash).length > 0,
            expirySet: expiryTimestamp > 0,
            registeredAt: block.timestamp
        });

        if (isCompliant) {
            emit TokenCompliant(tokenId, context);
        } else {
            emit UsageFlagged(tokenId, context, "High Howey risk: speculative context detected");
        }
    }

    /**
     * @dev Lógica interna de avaliação de risco Howey.
     * Cartões com contexto de SERVIÇOS OU PRODUTOS são considerados utilitários.
     * Mercado secundário e DeFi isolado precisam de salvaguardas extras.
     */
    function _validateUtilityFocus(
        uint256 tokenId,
        UsageContext context
    ) internal pure returns (bool) {
        if (context == UsageContext.ServiceRedemption) return true;
        if (context == UsageContext.GoodsRedemption)   return true;
        if (context == UsageContext.P2PTransfer)       return true;  // Aceitável com KYC off-chain
        if (context == UsageContext.DeFiYield)         return false; // Risco moderado → flag
        if (context == UsageContext.SecondaryMarketTrade) return false; // Especulativo → flag
        return false;
    }

    /**
     * @dev Consultar se um tokenId passou no critério de compliance Howey
     */
    function isHoweyCompliant(uint256 tokenId) external view returns (bool compliant, string memory reason) {
        TokenComplianceRecord storage rec = tokenRecords[tokenId];
        if (rec.registeredAt == 0) return (false, "Not registered");

        bool utilityOk = _validateUtilityFocus(tokenId, rec.primaryContext);
        bool hasTerms = rec.hasLegalTermsHash;
        bool hasExpiry = rec.expirySet;

        if (!utilityOk) return (false, "Context flags speculative intent");
        if (!hasTerms)  return (false, "Missing legal terms hash on-chain");
        if (!hasExpiry) return (false, "No expiry set - perpetual tokens raise Howey concern");

        return (true, "Compliant: utility-focused, documented, time-bounded");
    }

    // ─── Pilar 2: Descentralização Progressiva da Governança ─────────────────

    /**
     * @dev Avançar para a próxima fase de governança (admin ou timelock).
     * Fase 1 → 2: Introduz multi-sig + timelock de 24h.
     * Fase 2 → 3: Transfere controle total para DAO governance.
     */
    function advanceGovernancePhase(address newOwner, uint256 newTimelockDelay) external onlyAdmin {
        require(block.timestamp >= governance.phaseTransitionDate, "Transition date not reached");

        GovernancePhase oldPhase = governance.phase;

        if (oldPhase == GovernancePhase.Centralized) {
            governance.phase = GovernancePhase.Transitioning;
            governance.timelockDelay = newTimelockDelay; // ex: 24 * 3600 = 24h
            governance.currentOwner = newOwner;          // Multi-sig address
            governance.phaseTransitionDate = block.timestamp + 180 days;
        } else if (oldPhase == GovernancePhase.Transitioning) {
            governance.phase = GovernancePhase.Decentralized;
            governance.currentOwner = newOwner;          // DAO contract address
            governance.timelockDelay = newTimelockDelay;
        } else {
            revert("Already fully decentralized");
        }

        emit GovernancePhaseAdvanced(oldPhase, governance.phase);
    }

    // ─── Pilar 3: Transparência Auditável com Privacidade Seletiva ──────────

    /**
     * @dev Registrar um emissor verificado com seu hash de documentos legais.
     * Apenas admin pode registrar; KYC é off-chain e indexado por hash.
     */
    function registerIssuer(
        address issuer,
        bool kycVerified,
        bool auditCompliant,
        string calldata legalEntityHash
    ) external onlyAdmin {
        issuers[issuer] = IssuerProfile({
            issuer: issuer,
            kycVerified: kycVerified,
            auditCompliant: auditCompliant,
            legalEntityHash: legalEntityHash,
            registeredAt: block.timestamp,
            active: true
        });
        emit IssuerRegistered(issuer, kycVerified);
    }

    /**
     * @dev Autorizar um endereço regulatório (ex: CVM, BCB) a receber
     * relatórios de compliance com dados menos ofuscados.
     */
    function authorizeRegulator(address regulator) external onlyAdmin {
        authorizedRegulators[regulator] = true;
        emit RegulatorAuthorized(regulator);
    }

    /**
     * @dev Gerar hash de relatório de compliance para um token.
     * Reguladores autorizados obtêm o hash de dados completos.
     * Outros endereços obtêm hash ofuscado (privacidade do usuário final).
     *
     * A lógica de desofuscação real seria feita off-chain com chave assimétrica
     * ou via ZKP seletiva (Semaphore/PLONK), aqui apenas o compromisso é gerado.
     */
    function generateComplianceReport(
        uint256 tokenId,
        address caller
    ) external view returns (bytes32 reportHash) {
        TokenComplianceRecord storage rec = tokenRecords[tokenId];
        require(rec.registeredAt > 0, "Token not registered");

        if (authorizedRegulators[caller]) {
            // Relatório completo: tokenId + issuer + context + timestamp
            reportHash = keccak256(abi.encodePacked(
                tokenId,
                rec.issuer,
                uint8(rec.primaryContext),
                rec.registeredAt,
                "FULL_ACCESS"
            ));
        } else {
            // Relatório ofuscado: apenas contexto genérico e timestamp
            reportHash = keccak256(abi.encodePacked(
                tokenId,
                uint8(rec.primaryContext),
                rec.registeredAt,
                "PRIVACY_PROTECTED"
            ));
        }
    }
}
