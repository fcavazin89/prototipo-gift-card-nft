// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title TrendTechGovernance
 * @dev Governança DAO para adição, atualização e deprecação de módulos TrendTech.
 *
 * Fluxo:
 *   1. Qualquer holder com poder de voto suficiente propõe uma integração.
 *   2. Período de votação de 7 dias.
 *   3. Quórum (10% oferta total) + Threshold (66% favorável) → aprovado.
 *   4. Após aprovação, implementação é executada on-chain.
 *
 * Critérios mínimos para proposta aceita:
 *   - Strategic Score >= 7.0 (parametrizável)
 *   - Pelo menos 1 auditoria completa (verificado off-chain por hash)
 *   - Suporte de ao menos 3 wallets/chains
 */
contract TrendTechGovernance is AccessControl {

    bytes32 public constant GOVERNANCE_ROLE = keccak256("GOVERNANCE_ROLE");
    bytes32 public constant EXECUTOR_ROLE   = keccak256("EXECUTOR_ROLE");

    // ─── Critérios de aprovação ───────────────────────────────────────────────

    struct ApprovalCriteria {
        uint256 minStrategicScore;     // 0-100 (ex: 70 = 7.0)
        uint256 minAuditCount;         // Auditorias mínimas (default: 1)
        uint256 minEcosystemSupport;   // Wallets/chains (default: 3)
        uint256 quorumPct;             // % do supply total (default: 10)
        uint256 approvalThresholdPct;  // % votos favoráveis (default: 66)
        uint256 votingDurationSecs;    // Período de votação (default: 7 days)
    }

    // ─── Proposta ─────────────────────────────────────────────────────────────

    struct TrendProposal {
        string  proposalId;
        string  trendId;
        string  technologyStandard;
        address proposer;
        uint256 strategicScore;   // 0-100
        uint256 createdAt;
        uint256 votingEndsAt;
        uint256 votesFor;
        uint256 votesAgainst;
        bool    executed;
        bytes   implementationData; // calldata para execução
    }

    // ─── Estado ───────────────────────────────────────────────────────────────

    ApprovalCriteria public criteria;
    uint256 public totalVotingSupply; // Atualizado pelo admin (ou integrado com token)

    mapping(string => TrendProposal) public proposals;
    mapping(string => mapping(address => bool)) private _hasVoted;
    string[] public allProposalIds;

    // ─── Eventos ──────────────────────────────────────────────────────────────

    event TrendProposalCreated(string proposalId, string trendId, string technology, uint256 score);
    event VoteCast(string proposalId, address indexed voter, bool support, uint256 votingPower);
    event TrendModuleApproved(string proposalId, string trendId, string technology);
    event TrendModuleRejected(string proposalId, string reason);
    event TrendModuleDeployed(string proposalId, string trendId, string technology);

    constructor(address admin, uint256 _totalVotingSupply) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        _grantRole(GOVERNANCE_ROLE, admin);
        _grantRole(EXECUTOR_ROLE, admin);

        totalVotingSupply = _totalVotingSupply;

        criteria = ApprovalCriteria({
            minStrategicScore:    70,        // 7.0
            minAuditCount:        1,
            minEcosystemSupport:  3,
            quorumPct:            10,
            approvalThresholdPct: 66,
            votingDurationSecs:   7 days
        });
    }

    // ─── Proposta ─────────────────────────────────────────────────────────────

    function proposeTrendIntegration(
        string calldata trendId,
        string calldata technologyStandard,
        uint256 strategicScore,             // 0-100, calculado pelo modelo off-chain
        bytes calldata implementationData
    ) external onlyRole(GOVERNANCE_ROLE) returns (string memory proposalId) {

        require(strategicScore >= criteria.minStrategicScore, "Score below minimum threshold");

        proposalId = string(abi.encodePacked(
            trendId, "_", technologyStandard, "_", block.timestamp
        ));

        proposals[proposalId] = TrendProposal({
            proposalId:          proposalId,
            trendId:             trendId,
            technologyStandard:  technologyStandard,
            proposer:            msg.sender,
            strategicScore:      strategicScore,
            createdAt:           block.timestamp,
            votingEndsAt:        block.timestamp + criteria.votingDurationSecs,
            votesFor:            0,
            votesAgainst:        0,
            executed:            false,
            implementationData:  implementationData
        });

        allProposalIds.push(proposalId);
        emit TrendProposalCreated(proposalId, trendId, technologyStandard, strategicScore);
    }

    // ─── Votação ─────────────────────────────────────────────────────────────

    /**
     * @dev Votar em uma proposta.
     * votingPower é fornecido externamente (hook com token ERC-20 de governança futuro).
     * Para protótipo, o próprio votante informa seu poder (simplificação consciente).
     */
    function voteOnProposal(
        string calldata proposalId,
        bool support,
        uint256 votingPower
    ) external {
        TrendProposal storage proposal = proposals[proposalId];
        require(bytes(proposal.proposalId).length > 0, "Proposal not found");
        require(block.timestamp <= proposal.votingEndsAt, "Voting period closed");
        require(!_hasVoted[proposalId][msg.sender], "Already voted");
        require(votingPower > 0, "No voting power");

        _hasVoted[proposalId][msg.sender] = true;

        if (support) {
            proposal.votesFor += votingPower;
        } else {
            proposal.votesAgainst += votingPower;
        }

        emit VoteCast(proposalId, msg.sender, support, votingPower);
    }

    // ─── Execução ────────────────────────────────────────────────────────────

    function executeApprovedProposal(string calldata proposalId)
        external
        onlyRole(EXECUTOR_ROLE)
    {
        TrendProposal storage proposal = proposals[proposalId];
        require(bytes(proposal.proposalId).length > 0, "Proposal not found");
        require(block.timestamp > proposal.votingEndsAt, "Voting still active");
        require(!proposal.executed, "Already executed");

        uint256 totalVotes = proposal.votesFor + proposal.votesAgainst;
        uint256 quorum     = (totalVotingSupply * criteria.quorumPct) / 100;

        if (totalVotes < quorum) {
            emit TrendModuleRejected(proposalId, "Quorum not reached");
            return;
        }

        uint256 approvalPct = (proposal.votesFor * 100) / totalVotes;
        if (approvalPct < criteria.approvalThresholdPct) {
            emit TrendModuleRejected(proposalId, "Approval threshold not met");
            return;
        }

        proposal.executed = true;

        // Execução via call com dados de implementação (ex: deploy ou enable)
        if (proposal.implementationData.length > 0) {
            (bool success, ) = address(this).call(proposal.implementationData);
            require(success, "Implementation execution failed");
        }

        emit TrendModuleApproved(proposalId, proposal.trendId, proposal.technologyStandard);
        emit TrendModuleDeployed(proposalId, proposal.trendId, proposal.technologyStandard);
    }

    // ─── Admin ───────────────────────────────────────────────────────────────

    function updateCriteria(ApprovalCriteria calldata newCriteria)
        external
        onlyRole(DEFAULT_ADMIN_ROLE)
    {
        criteria = newCriteria;
    }

    function updateTotalVotingSupply(uint256 newSupply)
        external
        onlyRole(DEFAULT_ADMIN_ROLE)
    {
        totalVotingSupply = newSupply;
    }

    function hasVoted(string calldata proposalId, address voter) external view returns (bool) {
        return _hasVoted[proposalId][voter];
    }
}
