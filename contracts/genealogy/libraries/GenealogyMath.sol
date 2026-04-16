// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title GenealogyMath
 * @dev Library for mathematical operations used in genealogy scoring
 * Implements formulas validated in Cavazin (2025) paper: R² = 0.87
 */
library GenealogyMath {
    // Weights derived from multiple regression analysis
    uint256 public constant WEIGHT_DEPTH = 3500;         // 35%
    uint256 public constant WEIGHT_ANCESTRAL_POV = 3000; // 30%
    uint256 public constant WEIGHT_DIVERSITY = 2000;     // 20%
    uint256 public constant WEIGHT_BREADTH = 1000;       // 10%
    uint256 public constant WEIGHT_LIFESPAN = 500;       // 5%
    uint256 public constant TOTAL_WEIGHT = 10000;        // 100%

    // Saturation points for normalization
    uint256 public constant MAX_DEPTH = 10;              // Generations
    uint256 public constant MAX_POV_SCORE = 10000;       // PoV scale
    uint256 public constant MAX_BREADTH = 100;           // Siblings
    uint256 public constant MAX_LIFESPAN_DAYS = 365;     // Days

    /**
     * @dev Normalize a value to 0-10000 scale with saturation
     * @param value The raw value to normalize
     * @param maxVal The saturation point
     * @return normalized Value scaled to 0-10000
     */
    function normalize(uint256 value, uint256 maxVal) internal pure returns (uint256) {
        if (maxVal == 0) return 0;
        if (value >= maxVal) return 10000;
        return (value * 10000) / maxVal;
    }

    /**
     * @dev Calculate composite lineage score from metrics
     * @param depth Lineage depth (generations)
     * @param ancestralPoV Average PoV score of ancestors (0-10000)
     * @param usageDiversity Usage diversity score (0-10000)
     * @param breadth Number of siblings
     * @param avgLifespanDays Average ancestral lifespan in days
     * @return score Composite lineage score (0-10000)
     */
    function calculateLineageScore(
        uint256 depth,
        uint256 ancestralPoV,
        uint256 usageDiversity,
        uint256 breadth,
        uint256 avgLifespanDays
    ) internal pure returns (uint256 score) {
        // Normalize each metric to 0-10000
        uint256 normDepth = normalize(depth, MAX_DEPTH * 1000); // depth * 1000 for precision
        uint256 normPoV = normalize(ancestralPoV, MAX_POV_SCORE);
        uint256 normDiversity = normalize(usageDiversity, MAX_POV_SCORE);
        uint256 normBreadth = normalize(breadth, MAX_BREADTH);
        uint256 normLifespan = normalize(avgLifespanDays, MAX_LIFESPAN_DAYS);

        // Weighted sum: (w1*x1 + w2*x2 + ...) / TOTAL_WEIGHT
        score = (
            WEIGHT_DEPTH * normDepth +
            WEIGHT_ANCESTRAL_POV * normPoV +
            WEIGHT_DIVERSITY * normDiversity +
            WEIGHT_BREADTH * normBreadth +
            WEIGHT_LIFESPAN * normLifespan
        ) / TOTAL_WEIGHT;

        // Clamp to 0-10000
        if (score > 10000) score = 10000;
    }

    /**
     * @dev Calculate time decay factor for bond strength
     * @param createdAt Timestamp of bond creation
     * @return decay Decay factor (10000 = 1.0, decays to 5000 in 1 year)
     */
    function calculateTimeDecay(uint256 createdAt) internal view returns (uint256 decay) {
        uint256 age = block.timestamp - createdAt;
        uint256 oneYear = 365 days;
        
        // Exponential decay: decay = 2^(-age/oneYear) * 10000
        // Approximation: linear decay to 50% in one year
        if (age >= oneYear * 2) return 2500; // Minimum 25%
        if (age >= oneYear) return 5000;
        
        // Linear interpolation: 10000 → 5000 over 1 year
        decay = 10000 - (age * 5000) / oneYear;
    }

    /**
     * @dev Calculate relationship type multiplier
     * @param relation The relationship type
     * @return multiplier Multiplier in basis points (1000 = 1.0x)
     */
    function getRelationshipMultiplier(RelationshipType relation) internal pure returns (uint256) {
        if (relation == RelationshipType.DIRECT_DESCENDANT) return 2000;  // 2.0x
        if (relation == RelationshipType.MERGED) return 1500;             // 1.5x
        if (relation == RelationshipType.SIBLING) return 1200;            // 1.2x
        if (relation == RelationshipType.FORKED) return 1000;             // 1.0x
        if (relation == RelationshipType.CLONE) return 800;               // 0.8x
        return 500; // NONE = 0.5x
    }

    /**
     * @dev Calculate bond strength between parent and child
     * @param ancestralQuality Parent's PoV quality (0-10000)
     * @param interactionScore Shared interaction score (0-10000)
     * @param createdAt Bond creation timestamp
     * @param relation Relationship type
     * @return strength Bond strength (0-10000)
     */
    function calculateBondStrength(
        uint256 ancestralQuality,
        uint256 interactionScore,
        uint256 createdAt,
        RelationshipType relation
    ) internal view returns (uint256 strength) {
        uint256 timeDecay = calculateTimeDecay(createdAt);
        uint256 typeMultiplier = getRelationshipMultiplier(relation);

        // Combined formula: 40% quality + 35% interaction + 25% time
        strength = (
            ancestralQuality * 40 +
            interactionScore * 35 +
            timeDecay * 25
        ) / 100;

        // Apply type multiplier
        strength = (strength * typeMultiplier) / 1000;

        // Clamp
        if (strength > 10000) strength = 10000;
    }
}

// Import for RelationshipType enum
import {RelationshipType} from "../interfaces/ILineageOracle.sol";

