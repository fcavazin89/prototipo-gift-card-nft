// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {RelationshipType} from "./interfaces/ILineageOracle.sol";

/**
 * @title GenealogyEvents
 * @dev Event emission interface and base contract for genealogy tracking
 * Provides standardized events for subgraph indexing
 */
contract GenealogyEvents {
    // Genealogical relationship events
    event GenealogyNodeCreated(
        uint256 indexed tokenId,
        uint256 indexed parentTokenId,
        RelationshipType relation,
        bytes32 eventSignature,
        uint256 timestamp
    );

    event LineageScoreUpdated(
        uint256 indexed tokenId,
        uint256 newScore,
        uint256 previousScore,
        string reason
    );

    event GenealogicalBondFormed(
        uint256 indexed childTokenId,
        uint256 indexed parentTokenId,
        RelationshipType relation,
        uint256 bondStrength,
        uint256 timestamp
    );

    event SiblingRelationshipAdded(
        uint256 indexed tokenId,
        uint256 indexed siblingTokenId,
        uint256 timestamp
    );

    event LineageVerified(
        uint256 indexed tokenId,
        bool isVerified,
        address indexed verifier,
        uint256 timestamp
    );

    event GenealogyMetadataUpdated(
        uint256 indexed tokenId,
        bytes32 newMetadataCID,
        bytes32 oldMetadataCID,
        uint256 timestamp
    );

    // Digital will events
    event DigitalWillCreated(
        uint256 indexed tokenId,
        address indexed testator,
        address[] beneficiaries,
        uint256 inactivityPeriod,
        uint256 timestamp
    );

    event WillTriggered(
        uint256 indexed tokenId,
        address indexed testator,
        string reason,
        uint256 timestamp
    );

    event WillClaimedByBeneficiary(
        uint256 indexed tokenId,
        address indexed beneficiary,
        uint256 sharePercentage,
        uint256 timestamp
    );

    event WillContested(
        uint256 indexed tokenId,
        address indexed challenger,
        string reason,
        uint256 timestamp
    );

    event DigitalWillExecuted(
        uint256 indexed tokenId,
        address indexed testator,
        address indexed beneficiary,
        uint256 timestamp,
        string reason
    );

    event DigitalWillCancelled(
        uint256 indexed tokenId,
        address indexed testator,
        uint256 timestamp
    );
    event PrivateRelationshipProven(
        uint256 indexed childCommitment,
        uint256 ancestorPoVThreshold,
        uint256 nullifier,
        uint8 relationshipType,
        uint256 timestamp
    );

    // Analytics events
    event LineageAnalyticsUpdated(
        uint256 indexed tokenId,
        uint256 depth,
        uint256 breadth,
        uint256 usageDiversity,
        uint256 ancestralPoVAverage,
        uint256 timestamp
    );
}

