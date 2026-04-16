// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {GenealogyRegistry} from "./GenealogyRegistry.sol";
import {LineageScorer} from "./LineageScorer.sol";
import {DigitalWill} from "./DigitalWill.sol";
import {GiftyCard} from "../GiftyCard.sol";
import {RelationshipType} from "./interfaces/ILineageOracle.sol";

/**
 * @title GenealogyIntegration
 * @dev Bridge contract connecting GiftyCard with the Genealogy module
 * Allows automatic genealogical relationship creation on gift card operations
 * 
 * Operations supported:
 * - Value Split: When a gift card is split, creates parent-child relationships
 * - Upgrade: When a card is upgraded, creates lineage between old and new cards
 * - Change Generation: When change is generated, creates sibling relationships
 */
contract GenealogyIntegration is AccessControl {
    bytes32 public constant OPERATOR_ROLE = keccak256("OPERATOR_ROLE");

    // Connected contracts
    GenealogyRegistry public genealogyRegistry;
    LineageScorer public lineageScorer;
    DigitalWill public digitalWill;
    GiftyCard public giftyCard;

    // Event signatures for genealogy
    mapping(bytes32 => bool) public processedEvents;

    // Events
    event GenealogyRelationCreated(
        uint256 indexed childTokenId,
        uint256 indexed parentTokenId,
        RelationshipType relationType,
        string operation
    );

    event IntegrationUpdated(
        address genealogyRegistry,
        address lineageScorer,
        address digitalWill,
        address giftyCard
    );

    constructor(
        address _genealogyRegistry,
        address _lineageScorer,
        address _giftyCard
    ) {
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        genealogyRegistry = GenealogyRegistry(_genealogyRegistry);
        lineageScorer = LineageScorer(_lineageScorer);
        giftyCard = GiftyCard(_giftyCard);
    }

    /**
     * @dev Update contract addresses
     */
    function updateContracts(
        address _genealogyRegistry,
        address _lineageScorer,
        address _digitalWill,
        address _giftyCard
    ) external onlyRole(DEFAULT_ADMIN_ROLE) {
        genealogyRegistry = GenealogyRegistry(_genealogyRegistry);
        lineageScorer = LineageScorer(_lineageScorer);
        if (_digitalWill != address(0)) {
            digitalWill = DigitalWill(_digitalWill);
        }
        giftyCard = GiftyCard(_giftyCard);

        emit IntegrationUpdated(
            _genealogyRegistry,
            _lineageScorer,
            _digitalWill,
            _giftyCard
        );
    }

    /**
     * @dev Register genealogical relation for value split operation
     * @param originalTokenId Original card that was split
     * @param newTokenId New card created from split
     */
    function registerValueSplit(
        uint256 originalTokenId,
        uint256 newTokenId
    ) external onlyRole(OPERATOR_ROLE) {
        bytes32 eventSig = keccak256(abi.encodePacked("ValueSplit", originalTokenId, newTokenId, block.number));
        
        genealogyRegistry.registerGenealogicalRelation(
            newTokenId,
            originalTokenId,
            RelationshipType.DIRECT_DESCENDANT,
            eventSig
        );

        emit GenealogyRelationCreated(
            newTokenId,
            originalTokenId,
            RelationshipType.DIRECT_DESCENDANT,
            "ValueSplit"
        );
    }

    /**
     * @dev Register genealogical relation for upgrade operation
     * @param oldTokenId Old card being upgraded
     * @param newTokenId New upgraded card
     */
    function registerUpgrade(
        uint256 oldTokenId,
        uint256 newTokenId
    ) external onlyRole(OPERATOR_ROLE) {
        bytes32 eventSig = keccak256(abi.encodePacked("Upgrade", oldTokenId, newTokenId, block.number));
        
        genealogyRegistry.registerGenealogicalRelation(
            newTokenId,
            oldTokenId,
            RelationshipType.DIRECT_DESCENDANT,
            eventSig
        );

        emit GenealogyRelationCreated(
            newTokenId,
            oldTokenId,
            RelationshipType.DIRECT_DESCENDANT,
            "Upgrade"
        );
    }

    /**
     * @dev Register genealogical relation for change generation
     * @param originalTokenId Original card
     * @param changeTokenId New change card
     */
    function registerChangeGeneration(
        uint256 originalTokenId,
        uint256 changeTokenId
    ) external onlyRole(OPERATOR_ROLE) {
        bytes32 eventSig = keccak256(abi.encodePacked("ChangeGenerated", originalTokenId, changeTokenId, block.number));
        
        genealogyRegistry.registerGenealogicalRelation(
            changeTokenId,
            originalTokenId,
            RelationshipType.DIRECT_DESCENDANT,
            eventSig
        );

        emit GenealogyRelationCreated(
            changeTokenId,
            originalTokenId,
            RelationshipType.DIRECT_DESCENDANT,
            "ChangeGeneration"
        );
    }

    /**
     * @dev Register batch of siblings (same batch issuance)
     * @param tokenIds Array of token IDs issued in same batch
     * @param parentTokenId Parent token (0 if genesis batch)
     */
    function registerBatchIssuance(
        uint256[] calldata tokenIds,
        uint256 parentTokenId
    ) external onlyRole(OPERATOR_ROLE) {
        for (uint256 i = 0; i < tokenIds.length; i++) {
            bytes32 eventSig = keccak256(abi.encodePacked("BatchIssuance", tokenIds[i], parentTokenId, i));
            
            genealogyRegistry.registerGenealogicalRelation(
                tokenIds[i],
                parentTokenId,
                parentTokenId == 0 ? RelationshipType.NONE : RelationshipType.DIRECT_DESCENDANT,
                eventSig
            );
        }

        
        // Register siblings
        for (uint256 i = 0; i < tokenIds.length; i++) {
            for (uint256 j = i + 1; j < tokenIds.length; j++) {
                emit GenealogyRelationCreated(
                    tokenIds[j],
                    tokenIds[i],
                    RelationshipType.SIBLING,
                    "BatchIssuance"
                );
            }
        }
    }

    /**
     * @dev Update PoV metrics for a token after redemption
     * @param tokenId Token ID
     * @param amount Redemption amount
     * @param merchant Merchant address
     * @param category MCC category
     */
    function recordRedemptionForPoV(
        uint256 tokenId,
        uint256 amount,
        address merchant,
        uint8 category
    ) external onlyRole(OPERATOR_ROLE) {
        lineageScorer.recordRedemption(tokenId, amount, merchant, category);
    }

    /**
     * @dev Get comprehensive genealogy info for a token
     */
    function getTokenGenealogy(
        uint256 tokenId,
        uint8 maxDepth
    ) external view returns (
        GenealogyRegistry.LineageResponse memory lineage,
        uint256 povScore,
        bool hasDigitalWill,
        uint256[] memory children
    ) {
        lineage = genealogyRegistry.getFullLineage(tokenId, maxDepth);
        povScore = lineageScorer.calculateLineageScore(tokenId, maxDepth);
        hasDigitalWill = digitalWill.hasWill(tokenId);
        children = genealogyRegistry.getChildren(tokenId);
    }
}

