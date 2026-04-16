// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title RelationshipType
 * @dev Enum defining types of genealogical relationships between NFTs
 */
enum RelationshipType {
    NONE,               // No genealogical relationship
    DIRECT_DESCENDANT,  // Child NFT (e.g., value split, upgrade)
    SIBLING,            // Same batch/issuance
    CLONE,              // Same metadata, different token ID
    MERGED,             // Two NFTs combined into one
    FORKED              // One NFT generated multiple children
}

/**
 * @title ILineageOracle
 * @dev Interface for trusted oracles that validate and score lineage relationships
 */
interface ILineageOracle {
    /**
     * @dev Validate a genealogical relationship between two NFTs
     * @param childTokenId The "child" NFT ID
     * @param parentTokenId The "parent" NFT ID (0 if genesis)
     * @param relation Type of genealogical relationship
     * @return isValid Whether the relationship is valid
     */
    function validateRelationship(
        uint256 childTokenId,
        uint256 parentTokenId,
        RelationshipType relation
    ) external view returns (bool isValid);

    /**
     * @dev Calculate lineage score for a token based on its ancestry
     * @param tokenId The NFT to score
     * @param maxDepth Maximum depth of ancestry to consider
     * @return score Lineage score (0-10000)
     */
    function calculateLineageScore(
        uint256 tokenId,
        uint8 maxDepth
    ) external view returns (uint256 score);

    /**
     * @dev Get ancestral PoV score average for a token
     * @param tokenId The NFT to query
     * @param maxDepth Maximum ancestry depth
     * @return avgPoV Average PoV score of ancestors
     */
    function getAncestralPoVAverage(
        uint256 tokenId,
        uint8 maxDepth
    ) external view returns (uint256 avgPoV);

    /**
     * @dev Get usage diversity score (entropy of redemption categories)
     * @param tokenId The NFT to analyze
     * @return diversity Score 0-10000
     */
    function getUsageDiversity(uint256 tokenId) external view returns (uint256 diversity);
}

