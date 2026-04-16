// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title IGenealogyPrivacy
 * @dev Interface for ZKP-based privacy-preserving genealogy proofs
 * Allows proving lineage relationships without revealing identities
 */
interface IGenealogyPrivacy {
    /**
     * @dev Verify a ZKP of genealogical relationship
     * @param childCommitment Hash commitment of child NFT + salt
     * @param ancestorPoVThreshold Minimum PoV score threshold of ancestor
     * @param nullifier Unique nullifier to prevent double-proof
     * @param relationshipType Type of relationship being proven
     * @param proof ZK proof data (Groth16)
     * @return isValid Whether the proof is valid
     */
    function verifyGenealogyProof(
        uint256 childCommitment,
        uint256 ancestorPoVThreshold,
        uint256 nullifier,
        uint8 relationshipType,
        bytes calldata proof
    ) external view returns (bool isValid);

    /**
     * @dev Check if a nullifier has already been used
     * @param nullifier The nullifier to check
     * @return isUsed Whether the nullifier is already spent
     */
    function isNullifierUsed(uint256 nullifier) external view returns (bool isUsed);

    /**
     * @dev Register a used nullifier
     * @param nullifier The nullifier to mark as used
     */
    function useNullifier(uint256 nullifier) external;

    event NullifierUsed(uint256 indexed nullifier, address indexed user);
}

