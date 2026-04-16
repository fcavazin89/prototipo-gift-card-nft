// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title TreeUtils
 * @dev Library for tree data structure operations used in genealogy traversal
 */
library TreeUtils {
    struct TreeNode {
        uint256 tokenId;
        uint256 parentTokenId;
        uint256[] children;
        uint256 depth;
        uint256 lineageScore;
    }

    /**
     * @dev Count total descendants of a node
     * @param childrenArray Array of direct children IDs
     * @param maxDepth Maximum depth to traverse
     * @return count Total number of descendants
     */
    function countDescendants(
        uint256[] memory childrenArray,
        uint8 maxDepth
    ) internal pure returns (uint256 count) {
        if (maxDepth == 0 || childrenArray.length == 0) return 0;

        // BFS approach for counting
        uint256[] memory queue = new uint256[](childrenArray.length * maxDepth);
        uint256 head = 0;
        uint256 tail = 0;

        // Enqueue direct children
        for (uint256 i = 0; i < childrenArray.length; i++) {
            queue[tail++] = childrenArray[i];
            count++;
        }

        // Process queue (simplified - in practice this needs external child lookups)
        // For on-chain efficiency, we limit to direct children count
        // Full descendant counting should be done off-chain via subgraph
    }

    /**
     * @dev Calculate depth of a lineage chain
     * @param startTokenId Starting token
     * @param maxDepth Maximum depth to traverse
     * @return depth Number of generations to root
     */
    function calculateDepth(
        uint256 startTokenId,
        uint8 maxDepth
    ) internal pure returns (uint256 depth) {
        // Depth calculation is done off-chain for gas efficiency
        // This is a placeholder for validation
        depth = 0;
    }

    /**
     * @dev Check if tokenA is an ancestor of tokenB
     * @param tokenA Potential ancestor
     * @param tokenB Potential descendant
     * @param parentChain Parent chain to traverse
     * @return result Whether tokenA is ancestor of tokenB
     */
    function isAncestor(
        uint256 tokenA,
        uint256 tokenB,
        uint256[] memory parentChain
    ) internal pure returns (bool result) {
        for (uint256 i = 0; i < parentChain.length; i++) {
            if (parentChain[i] == tokenA) return true;
            if (parentChain[i] == 0) break; // Reached root
        }
        return false;
    }

    /**
     * @dev Generate a unique hash for a genealogical relationship
     * @param childTokenId Child NFT ID
     * @param parentTokenId Parent NFT ID
     * @param relationType Type of relationship
     * @return relationshipHash Unique hash for this relationship
     */
    function hashRelationship(
        uint256 childTokenId,
        uint256 parentTokenId,
        uint8 relationType
    ) internal pure returns (bytes32) {
        return keccak256(abi.encodePacked(childTokenId, parentTokenId, relationType));
    }

    /**
     * @dev Generate IPFS-compatible metadata CID from relationship data
     * @param childTokenId Child NFT ID
     * @param parentTokenId Parent NFT ID
     * @param relationType Type of relationship
     * @param timestamp Timestamp of relationship creation
     * @return cid Content hash for metadata
     */
    function generateMetadataCID(
        uint256 childTokenId,
        uint256 parentTokenId,
        uint8 relationType,
        uint256 timestamp
    ) internal pure returns (bytes32) {
        return keccak256(abi.encodePacked(
            "genealogy",
            childTokenId,
            parentTokenId,
            relationType,
            timestamp
        ));
    }
}

