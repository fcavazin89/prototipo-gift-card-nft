// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title PoVEngine
 * @dev Módulo de Consenso Proof of Value (PoV) focado em alinhar incentivos 
 * e aplicar penalidades (slashing) para emissores, comerciantes e consumidores.
 * Previne fraudes através de staking (collateral) e atestação por validadores.
 */
contract PoVEngine {

    // --- Tipos & Estruturas de Dados ---

    enum ActorRole { None, Consumer, Merchant, Issuer, Validator }

    // Representa o staking de um ator no sistema
    struct Stake {
        uint256 amount;
        uint256 lastUpdate;
        bool isActive;
        ActorRole role;
    }

    struct ValueAttestation {
        uint256 tokenId;
        uint256 timestamp;
        uint256 povScore; // 0 a 10000
        bytes32 metricsCommitment; // Hash of the metrics
        uint256 signatureCount;
        bool finalized;
    }

    // Configurações do Consenso
    struct ConsensusConfig {
        uint256 minValidatorStake;
        uint256 minMerchantStake;
        uint256 minConsumerStake;
        uint256 slashingPenaltyPct; // % base de penalidade na fraude
        uint256 quorumThreshold; // Mínimo de assinaturas pra finalizar
        uint256 fraudBountyPct; // % dado aos validadores que detectam a fraude
    }

    ConsensusConfig public config;

    // --- Estado On-Chain ---

    // Endereço -> Detalhes de Stake
    mapping(address => Stake) public stakes;
    
    // Mapeamento de VAs: Hash(Submission) -> VA
    mapping(bytes32 => ValueAttestation) public attestations;
    
    // Registro de fraudes: submissionId -> foi reportado como fraudulento?
    mapping(bytes32 => bool) public isFraudulent;

    // --- Eventos ---
    event Staked(address indexed actor, uint256 amount, ActorRole role);
    event Unstaked(address indexed actor, uint256 amount);
    event MetricsSubmitted(bytes32 indexed submissionId, address indexed submitter, uint256 tokenId);
    event AttestationFinalized(bytes32 indexed submissionId, uint256 povScore);
    event FraudDetected(bytes32 indexed submissionId, address indexed fraudster, uint256 slashedAmount);

    constructor() {
        // Valores default para testes (poderia ser parametrizável)
        config = ConsensusConfig({
            minValidatorStake: 1000 ether,
            minMerchantStake: 500 ether,
            minConsumerStake: 10 ether,
            slashingPenaltyPct: 50, // Punição de 50% em tentativa de fraude
            quorumThreshold: 3,     // Mínimo de 3 validadores
            fraudBountyPct: 20      // Recompensa de 20% para os validadores honestos
        });
    }

    // --- Lógica de Segurança Monetária e Staking ---

    // Em um sistema real, "value" seria em um token ERC-20 (ex: USDC ou token próprio DAO)
    function stake(ActorRole role) external payable {
        if(role == ActorRole.Validator) require(msg.value >= config.minValidatorStake, "Insufficient validator stake");
        if(role == ActorRole.Merchant || role == ActorRole.Issuer) require(msg.value >= config.minMerchantStake, "Insufficient merchant stake");
        if(role == ActorRole.Consumer) require(msg.value >= config.minConsumerStake, "Insufficient consumer stake");

        stakes[msg.sender].amount += msg.value;
        stakes[msg.sender].lastUpdate = block.timestamp;
        stakes[msg.sender].isActive = true;
        stakes[msg.sender].role = role;

        emit Staked(msg.sender, msg.value, role);
    }

    function unstake(uint256 amount) external {
        require(stakes[msg.sender].isActive, "Not active stake");
        require(stakes[msg.sender].amount >= amount, "Insufficient stake balance");

        stakes[msg.sender].amount -= amount;
        if(stakes[msg.sender].amount == 0) {
            stakes[msg.sender].isActive = false;
        }

        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Transfer failed");

        emit Unstaked(msg.sender, amount);
    }

    // --- Submissão de Métricas e Fraude ---

    /**
     * @dev Um emissor/comerciante/consumidor reporta métricas de uso ao sistema.
     * Ex: Frequência de uso, satisfação.
     * Isso gera um commit onde os validadores devem atestar ou reportar fraude.
     */
    function submitMetrics(uint256 tokenId, bytes32 metricsCommitment) external returns (bytes32) {
        require(stakes[msg.sender].isActive, "Stake required to submit");

        bytes32 submissionId = keccak256(abi.encodePacked(tokenId, metricsCommitment, block.timestamp, msg.sender));
        
        attestations[submissionId] = ValueAttestation({
            tokenId: tokenId,
            timestamp: block.timestamp,
            povScore: 0,
            metricsCommitment: metricsCommitment,
            signatureCount: 0,
            finalized: false
        });

        emit MetricsSubmitted(submissionId, msg.sender, tokenId);
        return submissionId;
    }

    /**
     * @dev Validador assina e atesta as métricas como *válidas*, sugerindo um score PoV.
     */
    function attestMetrics(bytes32 submissionId, uint256 proposedScore) external {
        require(stakes[msg.sender].role == ActorRole.Validator, "Only validators");
        require(stakes[msg.sender].isActive, "Inactive validator");
        require(!isFraudulent[submissionId], "Submission frozen due to fraud");

        ValueAttestation storage va = attestations[submissionId];
        require(!va.finalized, "Already finalized");

        // Em uma implementação real, acumularíamos as assinaturas (BLS signature aggregation)
        // e verificaríamos se esse validador não votou duplamente.
        va.signatureCount += 1;
        
        // Média ponderada simplificada apenas para fins do protótipo
        if(va.povScore == 0) {
            va.povScore = proposedScore;
        } else {
            va.povScore = (va.povScore + proposedScore) / 2;
        }

        if(va.signatureCount >= config.quorumThreshold) {
            va.finalized = true;
            emit AttestationFinalized(submissionId, va.povScore);
        }
    }

    /**
     * @dev Validador detectou que os dados submetidos pelo comerciante/consumidor são FRAUDULENTOS 
     * (ex: reviews falsos para subir artificialmente o PoV e gerar reward excessivo no yield deflacionário).
     */
    function reportFraud(bytes32 submissionId, address fraudster) external {
        require(stakes[msg.sender].role == ActorRole.Validator, "Only validators");
        require(stakes[msg.sender].isActive, "Inactive validator");

        // Bloqueia aquela submissão
        isFraudulent[submissionId] = true;
        
        Stake storage s = stakes[fraudster];
        require(s.isActive && s.amount > 0, "Fraudster has no stake");

        // Calcular penalidade de Slashing baseada na config
        uint256 penaltyAmount = (s.amount * config.slashingPenaltyPct) / 100;
        uint256 bountyAmount = (penaltyAmount * config.fraudBountyPct) / 100;

        s.amount -= penaltyAmount;

        // Bonifica o Validator honesto
        stakes[msg.sender].amount += bountyAmount;

        // O restante dos fundos penalizados (penaltyAmount - bountyAmount)
        // seriam tipicamente mandados para a Tesouraria (DAO) ou "queimados".
        
        emit FraudDetected(submissionId, fraudster, penaltyAmount);
    }
}
