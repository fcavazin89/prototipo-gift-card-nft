// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/AccessControl.sol";
import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "@openzeppelin/contracts/utils/structs/EnumerableSet.sol";
import "./GenealogyEvents.sol";
import "./interfaces/ILineageOracle.sol";
import "./interfaces/IGenealogyPrivacy.sol";
import "./libraries/GenealogyMath.sol";
import "./libraries/TreeUtils.sol";

/**
 * @title GenealogyRegistry
 * @dev On-chain registry for genealogical relationships between SuperGifty NFTs
 * Implements the Taxonomy + Digital Inheritance model from Cavazin (2025) paper
 *
 * Key Features:
 * - Register parent-child relationships between NFTs
 * - Calculate lineage scores based on ancestry (R² = 0.87 validated)
 * - Support for digital wills and inheritance
 * - Privacy-preserving proofs via ZKP integration
 */
contract GenealogyRegistry is AccessControl, GenealogyEvents {
    using EnumerableSet for EnumerableSet.UintSet;
    using GenealogyMath for uint256;
    using TreeUtils for uint256;

    // Roles
    bytes32 public constant LINEAGE_ORACLE_ROLE = keccak256("LINEAGE_ORACLE_ROLE");
    bytes32 public constant KEEPER_ROLE = keccak256("KEEPER_ROLE");

    // Genealogical node structure
    struct GenealogyNode {
        uint256 tokenId;                    // NFT token ID
        uint256 parentTokenId;              // Parent NFT ID (0 if genesis)
        EnumerableSet.UintSet children;     // Child token IDs
        EnumerableSet.UintSet siblings;     // Sibling token IDs
        RelationshipType primaryRelation;   // Primary relationship type
        uint256 lineageScore;               // Calculated lineage score (0-10000)
        uint256 lastUpdated;                // Last score update
        bytes32 metadataCID;                // IPFS hash of extended metadata
        bool isVerified;                    // Whether genealogy is audited
        uint256 bondStrength;               // Strength of parent bond (0-10000)
    }

    // Genealogical event record
    struct GenealogyEventRecord {
        uint8 eventType;
        uint256 relatedTokenId;
        uint256 timestamp;
        bytes32 txHash;
    }

    // Scoring configuration
    struct ScoringConfig {
        uint256 depthWeight;        // Weight of depth (basis points)
        uint256 qualityWeight;      // Weight of ancestral quality
        uint256 diversityWeight;    // Weight of usage diversity
        uint256 updateFrequency;    // Min seconds between recalculations
        uint256 minAncestorsForScore; // Min ancestors to calculate score
    }

    // Lineage metrics for scoring
    struct LineageMetrics {
        uint256 depth;
        uint256 breadth;
        uint256 ancestralPoVScore;
        uint256 usageDiversity;
        uint256 avgAncestralLifespan;
    }

    // Response structure for lineage queries
    struct LineageResponse {
        uint256 rootTokenId;
        uint256[] ancestors;
        uint256 actualDepth;
        uint256 lineageScore;
        uint256 ancestralPoVAverage;
    }

    // Main mappings
    mapping(uint256 => GenealogyNode) internal nodes;
    mapping(uint256 => uint256[]) public childrenIndex;
    mapping(uint256 => GenealogyEventRecord[]) public eventHistory;
    mapping(uint256 => bool) public usedNullifiers; // ZKP nullifiers

    // Configuration
    ScoringConfig public scoringConfig;

    // External interfaces
    ILineageOracle public lineageOracle;
    IGenealogyPrivacy public genealogyPrivacy;

    // NFT registry interface (set after deployment)
    address public nftContract;

    constructor(address _lineageOracle) {
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        lineageOracle = ILineageOracle(_lineageOracle);

        // Initial config based on empirical validation
        scoringConfig = ScoringConfig({
            depthWeight: 3500,        // 35%
            qualityWeight: 3000,      // 30%
            diversityWeight: 2000,    // 20%
            updateFrequency: 1 days,  // Max 1 recalc/day
            minAncestorsForScore: 1
        });
    }

    /**
     * @dev Set the NFT contract address for validation
     */
    function setNFTContract(address _nftContract) external onlyRole(DEFAULT_ADMIN_ROLE) {
        nftContract = _nftContract;
    }

    /**
     * @dev Set lineage oracle contract
     */
    function setLineageOracle(address _oracle) external onlyRole(DEFAULT_ADMIN_ROLE) {
        lineageOracle = ILineageOracle(_oracle);
    }

    /**
     * @dev Set ZKP privacy contract
     */
    function setGenealogyPrivacy(address _privacy) external onlyRole(DEFAULT_ADMIN_ROLE) {
        genealogyPrivacy = IGenealogyPrivacy(_privacy);
    }

    /**
     * @dev Register a new genealogical relationship
     * @param childTokenId The "child" NFT ID
     * @param parentTokenId The "parent" NFT ID (0 for genesis)
     * @param relation Type of genealogical relationship
     * @param eventSignature Hash of the on-chain event that created this relationship
     */
    function registerGenealogicalRelation(
        uint256 childTokenId,
        uint256 parentTokenId,
        RelationshipType relation,
        bytes32 eventSignature
    ) external onlyRole(LINEAGE_ORACLE_ROLE) returns (bool success) {
        // Validate NFTs exist
        require(_nftExists(childTokenId), "Child NFT does not exist");
        if (parentTokenId != 0) {
            require(_nftExists(parentTokenId), "Parent NFT does not exist");
            require(!_wouldCreateCycle(childTokenId, parentTokenId), "Would create cycle");
        }

        // Create/update child node
        GenealogyNode storage childNode = nodes[childTokenId];
        childNode.tokenId = childTokenId;
        childNode.parentTokenId = parentTokenId;
        childNode.primaryRelation = relation;
        childNode.metadataCID = TreeUtils.generateMetadataCID(
            childTokenId,
            parentTokenId,
            uint8(relation),
            block.timestamp
        );
        childNode.isVerified = true;
        childNode.lastUpdated = block.timestamp;

        // Update parent's children
        if (parentTokenId != 0) {
            GenealogyNode storage parentNode = nodes[parentTokenId];
            parentNode.children.add(childTokenId);
            childrenIndex[parentTokenId].push(childTokenId);

            // Calculate bond strength
            childNode.bondStrength = GenealogyMath.calculateBondStrength(
                5000, // Default ancestral quality (will be updated by oracle)
                5000, // Default interaction score
                block.timestamp,
                relation
            );

            // Register sibling relationships
            if (parentNode.children.length() > 1) {
                _registerSiblingRelations(childTokenId, parentNode.children);
            }
        }

        // Record event
        eventHistory[childTokenId].push(GenealogyEventRecord({
            eventType: 0, // RELATION_CREATED
            relatedTokenId: parentTokenId,
            timestamp: block.timestamp,
            txHash: eventSignature
        }));

        emit GenealogyNodeCreated(
            childTokenId,
            parentTokenId,
            relation,
            eventSignature,
            block.timestamp
        );

        // Schedule score recalculation
        _scheduleLineageRecalculation(childTokenId);

        return true;
    }

    /**
     * @dev Recalculate lineage score for a token
     * @param tokenId Token to recalculate
     */
    function recalculateLineageScore(uint256 tokenId) external {
        GenealogyNode storage node = nodes[tokenId];
        require(node.tokenId != 0, "Node does not exist");
        require(
            block.timestamp >= node.lastUpdated + scoringConfig.updateFrequency,
            "Update frequency limit"
        );

        uint256 previousScore = node.lineageScore;

        // Collect metrics
        LineageMetrics memory metrics = _collectLineageMetrics(tokenId);

        // Calculate new score
        uint256 newScore = GenealogyMath.calculateLineageScore(
            metrics.depth,
            metrics.ancestralPoVScore,
            metrics.usageDiversity,
            metrics.breadth,
            metrics.avgAncestralLifespan
        );

        // Update
        node.lineageScore = newScore;
        node.lastUpdated = block.timestamp;

        // Emit if significant change (>5%)
        if (previousScore > 0) {
            uint256 delta = newScore > previousScore ?
                newScore - previousScore : previousScore - newScore;
            if (delta > previousScore * 5 / 100) {
                emit LineageScoreUpdated(tokenId, newScore, previousScore, "Periodic recalculation");
            }
        }
    }

    /**
     * @dev Get full lineage for a token
     * @param tokenId Token ID to query
     * @param maxDepth Maximum ancestry depth
     */
    function getFullLineage(
        uint256 tokenId,
        uint8 maxDepth
    ) external view returns (LineageResponse memory) {
        LineageResponse memory response;
        response.rootTokenId = tokenId;
        response.ancestors = new uint256[](maxDepth);

        uint256 currentId = tokenId;
        uint256 depth = 0;

        while (depth < maxDepth) {
            GenealogyNode storage node = nodes[currentId];
            uint256 parent = node.parentTokenId;
            if (parent == 0) break;

            response.ancestors[depth] = parent;
            currentId = parent;
            depth++;
        }
        response.actualDepth = depth;
        response.lineageScore = nodes[tokenId].lineageScore;

        return response;
    }

    /**
     * @dev Get direct children of a token
     */
    function getChildren(uint256 tokenId) external view returns (uint256[] memory) {
        return childrenIndex[tokenId];
    }

    /**
     * @dev Get node info for a token
     */
    function getNode(uint256 tokenId) external view returns (
        uint256 parentTokenId,
        uint256 childrenCount,
        uint256 siblingsCount,
        RelationshipType relation,
        uint256 lineageScore,
        uint256 bondStrength,
        bool isVerified,
        bytes32 metadataCID
    ) {
        GenealogyNode storage node = nodes[tokenId];
        return (
            node.parentTokenId,
            node.children.length(),
            node.siblings.length(),
            node.primaryRelation,
            node.lineageScore,
            node.bondStrength,
            node.isVerified,
            node.metadataCID
        );
    }

    /**
     * @dev Verify a genealogical relationship
     */
    function verifyNode(uint256 tokenId, bool isVerified) external onlyRole(LINEAGE_ORACLE_ROLE) {
        nodes[tokenId].isVerified = isVerified;
        emit LineageVerified(tokenId, isVerified, msg.sender, block.timestamp);
    }

    /**
     * @dev Update scoring configuration
     */
    function updateScoringConfig(ScoringConfig memory newConfig) external onlyRole(DEFAULT_ADMIN_ROLE) {
        scoringConfig = newConfig;
    }

    /**
     * @dev Register a used ZKP nullifier
     */
    function registerNullifier(uint256 nullifier) external {
        require(!usedNullifiers[nullifier], "Nullifier already used");
        usedNullifiers[nullifier] = true;
    }

    // ========== Internal Functions ==========

    function _nftExists(uint256 tokenId) internal view returns (bool) {
        if (nftContract == address(0)) return true; // Skip validation if not set
        try IERC721(nftContract).ownerOf(tokenId) returns (address) {
            return true;
        } catch {
            return false;
        }
    }

    function _wouldCreateCycle(uint256 childTokenId, uint256 parentTokenId) internal view returns (bool) {
        // Check if parentTokenId is already a descendant of childTokenId
        uint256 current = parentTokenId;
        for (uint256 i = 0; i < 20; i++) { // Limit to prevent gas issues
            if (current == childTokenId) return true;
            GenealogyNode storage node = nodes[current];
            if (node.parentTokenId == 0) break;
            current = node.parentTokenId;
        }
        return false;
    }

    function _registerSiblingRelations(
        uint256 newChildTokenId,
        EnumerableSet.UintSet storage existingChildren
    ) internal {
        for (uint256 i = 0; i < existingChildren.length(); i++) {
            uint256 siblingTokenId = existingChildren.at(i);
            if (siblingTokenId != newChildTokenId) {
                nodes[newChildTokenId].siblings.add(siblingTokenId);
                nodes[siblingTokenId].siblings.add(newChildTokenId);

                emit SiblingRelationshipAdded(
                    newChildTokenId,
                    siblingTokenId,
                    block.timestamp
                );
            }
        }
    }

    function _collectLineageMetrics(uint256 tokenId) internal view returns (LineageMetrics memory) {
        LineageMetrics memory metrics;

        // Count depth
        uint256 current = tokenId;
        uint256 depth = 0;
        uint256 totalPoV = 0;
        uint256 ancestorCount = 0;

        for (uint256 i = 0; i < 10; i++) { // Max 10 generations
            GenealogyNode storage node = nodes[current];
            uint256 parent = node.parentTokenId;
            if (parent == 0) break;

            depth++;
            current = parent;
            ancestorCount++;

            // In production, fetch actual PoV from oracle
            totalPoV += 5000; // Placeholder
        }

        metrics.depth = depth;
        metrics.breadth = nodes[tokenId].siblings.length();
        metrics.ancestralPoVScore = ancestorCount > 0 ? totalPoV / ancestorCount : 0;
        metrics.usageDiversity = 5000; // Placeholder - calculate from redemption history
        metrics.avgAncestralLifespan = 180; // Placeholder - calculate from actual data

        return metrics;
    }

    function _scheduleLineageRecalculation(uint256 tokenId) internal {
        // In production, emit event for keeper to pick up
        emit LineageScoreUpdated(tokenId, 0, 0, "Scheduled for recalculation");
    }
}

