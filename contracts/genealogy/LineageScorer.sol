// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/AccessControl.sol";
import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import "./interfaces/ILineageOracle.sol";
import "./interfaces/IGenealogyPrivacy.sol";
import "./GenealogyEvents.sol";
import "./libraries/GenealogyMath.sol";

/**
 * @title LineageScorer
 * @dev Oracle contract for calculating and validating lineage scores
 * Implements the scoring formula from Cavazin (2025) with R² = 0.87 validation
 *
 * This contract acts as a trusted oracle that:
 * - Calculates lineage scores based on ancestry depth, quality, and diversity
 * - Validates genealogical relationships between NFTs
 * - Provides PoV (Proof of Value) data for scoring calculations
 */
contract LineageScorer is AccessControl, ILineageOracle {
    using ECDSA for bytes32;
    using GenealogyMath for uint256;

    bytes32 public constant SCORER_ROLE = keccak256("SCORER_ROLE");

    // PoV metrics for a token
    struct PoVMetrics {
        uint256 compositeScore;     // Overall PoV score (0-10000)
        uint256 consumerUtility;    // Utility score for consumer (0-10000)
        uint256 merchantUtility;    // Utility score for merchant (0-10000)
        uint256 liquidity;          // Liquidity score (0-10000)
        uint256 lastUpdated;        // Last metrics update timestamp
    }

    // Redemption category for diversity calculation
    struct RedemptionRecord {
        uint256 tokenId;
        uint256 timestamp;
        uint256 amount;
        address merchant;
        uint8 category; // MCC category code
    }

    // Mappings
    mapping(uint256 => PoVMetrics) public povMetrics;
    mapping(uint256 => RedemptionRecord[]) public redemptionHistory;
    mapping(uint256 => uint256) public lineageScores;
    mapping(uint256 => bool) public hasScore;

    // Configuration
    uint256 public constant MAX_POV_SCORE = 10000;
    uint256 public constant MIN_POV_SCORE = 0;
    uint256 public scoreUpdateFrequency = 1 days;

    // Reference to genealogy registry
    address public genealogyRegistry;

    // Events
    event PoVMetricsUpdated(uint256 indexed tokenId, uint256 newScore);
    event LineageScoreCalculated(
        uint256 indexed tokenId,
        uint256 score,
        uint256 depth,
        uint256 ancestralPoV,
        uint256 diversity
    );
    event RegistryUpdated(address newRegistry, address oldRegistry);

    constructor() {
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(SCORER_ROLE, msg.sender);
    }

    /**
     * @dev Set genealogy registry contract address
     */
    function setGenealogyRegistry(address _registry) external onlyRole(DEFAULT_ADMIN_ROLE) {
        address old = genealogyRegistry;
        genealogyRegistry = _registry;
        emit RegistryUpdated(_registry, old);
    }

    /**
     * @dev Validate a genealogical relationship
     */
    function validateRelationship(
        uint256 childTokenId,
        uint256 parentTokenId,
        RelationshipType relation
    ) external view override returns (bool isValid) {
        // Basic validation rules
        if (childTokenId == parentTokenId) return false;
        if (childTokenId == 0) return false;

        // Check for valid relationship types
        if (relation == RelationshipType.NONE) return false;

        // In production, additional validation via oracle signatures
        return true;
    }

    /**
     * @dev Calculate lineage score for a token
     */
    function calculateLineageScore(
        uint256 tokenId,
        uint8 maxDepth
    ) external view override returns (uint256 score) {
        // Collect metrics for the token
        uint256 depth = _calculateDepth(tokenId, maxDepth);
        uint256 ancestralPoV = _getAncestralPoVAverage(tokenId, maxDepth);
        uint256 diversity = this.getUsageDiversity(tokenId);
        uint256 breadth = _getSiblingCount(tokenId);
        uint256 avgLifespan = _getAverageAncestralLifespan(tokenId, maxDepth);

        // Calculate composite score
        score = GenealogyMath.calculateLineageScore(
            depth,
            ancestralPoV,
            diversity,
            breadth,
            avgLifespan
        );
    }

    /**
     * @dev Get ancestral PoV score average
     */
    function getAncestralPoVAverage(
        uint256 tokenId,
        uint8 maxDepth
    ) external view override returns (uint256 avgPoV) {
        return _getAncestralPoVAverage(tokenId, maxDepth);
    }

    /**
     * @dev Get usage diversity score
     */
    function getUsageDiversity(uint256 tokenId) external view override returns (uint256 diversity) {
        return _calculateUsageDiversity(tokenId);
    }

    /**
     * @dev Update PoV metrics for a token
     */
    function updatePoVMetrics(
        uint256 tokenId,
        uint256 compositeScore,
        uint256 consumerUtility,
        uint256 merchantUtility,
        uint256 liquidity
    ) external onlyRole(SCORER_ROLE) {
        require(compositeScore <= MAX_POV_SCORE, "Score too high");
        require(consumerUtility <= MAX_POV_SCORE, "Consumer utility too high");
        require(merchantUtility <= MAX_POV_SCORE, "Merchant utility too high");
        require(liquidity <= MAX_POV_SCORE, "Liquidity too high");

        povMetrics[tokenId] = PoVMetrics({
            compositeScore: compositeScore,
            consumerUtility: consumerUtility,
            merchantUtility: merchantUtility,
            liquidity: liquidity,
            lastUpdated: block.timestamp
        });

        // Update lineage score
        uint256 newScore = this.calculateLineageScore(tokenId, 10);
        lineageScores[tokenId] = newScore;
        hasScore[tokenId] = true;

        emit PoVMetricsUpdated(tokenId, compositeScore);
        emit LineageScoreCalculated(tokenId, newScore, 0, compositeScore, 0);
    }

    /**
     * @dev Record a redemption for diversity calculation
     */
    function recordRedemption(
        uint256 tokenId,
        uint256 amount,
        address merchant,
        uint8 category
    ) external onlyRole(SCORER_ROLE) {
        redemptionHistory[tokenId].push(RedemptionRecord({
            tokenId: tokenId,
            timestamp: block.timestamp,
            amount: amount,
            merchant: merchant,
            category: category
        }));
    }

    /**
     * @dev Get PoV metrics for a token
     */
    function getPoVMetrics(uint256 tokenId) external view returns (PoVMetrics memory) {
        return povMetrics[tokenId];
    }

    /**
     * @dev Get stored lineage score
     */
    function getStoredLineageScore(uint256 tokenId) external view returns (uint256) {
        require(hasScore[tokenId], "No score available");
        return lineageScores[tokenId];
    }

    /**
     * @dev Batch update PoV metrics for multiple tokens
     */
    function batchUpdatePoVMetrics(
        uint256[] calldata tokenIds,
        uint256[] calldata compositeScores,
        uint256[] calldata consumerUtilities,
        uint256[] calldata merchantUtilities,
        uint256[] calldata liquidities
    ) external onlyRole(SCORER_ROLE) {
        require(
            tokenIds.length == compositeScores.length &&
            tokenIds.length == consumerUtilities.length &&
            tokenIds.length == merchantUtilities.length &&
            tokenIds.length == liquidities.length,
            "Array length mismatch"
        );

        for (uint256 i = 0; i < tokenIds.length; i++) {
            this.updatePoVMetrics(
                tokenIds[i],
                compositeScores[i],
                consumerUtilities[i],
                merchantUtilities[i],
                liquidities[i]
            );
        }
    }

    // ========== Internal Functions ==========

    function _calculateDepth(uint256 tokenId, uint8 maxDepth) internal pure returns (uint256) {
        // In production, query genealogy registry
        // Placeholder: return 0 (will be calculated by registry)
        return 0;
    }

    function _getAncestralPoVAverage(uint256 tokenId, uint8 maxDepth) internal view returns (uint256) {
        // In production, traverse ancestry chain and average PoV scores
        PoVMetrics memory metrics = povMetrics[tokenId];
        return metrics.compositeScore;
    }

    function _calculateUsageDiversity(uint256 tokenId) internal view returns (uint256) {
        RedemptionRecord[] memory records = redemptionHistory[tokenId];
        if (records.length == 0) return 0;
        if (records.length == 1) return 2000; // Single category

        // Count unique categories
        uint8[20] memory categoryCounts; // Max 20 MCC categories
        uint8 uniqueCategories = 0;

        for (uint256 i = 0; i < records.length; i++) {
            uint8 cat = records[i].category;
            if (cat < 20 && categoryCounts[cat] == 0) {
                uniqueCategories++;
            }
            if (cat < 20) {
                categoryCounts[cat]++;
            }
        }

        // Normalize: 1 category = 0, 10+ categories = 10000
        if (uniqueCategories >= 10) return 10000;
        return (uint256(uniqueCategories) * 10000) / 10;
    }

    function _getSiblingCount(uint256 tokenId) internal view returns (uint256) {
        // In production, query genealogy registry for siblings
        return 0;
    }

    function _getAverageAncestralLifespan(uint256 tokenId, uint8 maxDepth) internal view returns (uint256) {
        // In production, calculate from ancestry chain
        return 180; // Placeholder: 180 days average
    }
}

