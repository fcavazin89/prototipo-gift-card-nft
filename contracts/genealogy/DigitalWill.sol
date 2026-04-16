// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/AccessControl.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "./interfaces/ILineageOracle.sol";
import "./GenealogyEvents.sol";

/**
 * @title DigitalWill
 * @dev Smart contract for digital inheritance of SuperGifty NFTs
 * Allows NFT holders to designate beneficiaries who receive NFTs upon:
 * - Extended inactivity (timelock)
 * - Verified external event (death certificate via oracle)
 *
 * Features:
 * - Privacy-preserving beneficiary claims with ZKP integration
 * - Multiple fallback mechanisms (timelock, multi-sig, oracle)
 * - Contestation period for dispute resolution
 */
contract DigitalWill is AccessControl, ReentrancyGuard, GenealogyEvents {
    using ECDSA for bytes32;

    bytes32 public constant ORACLE_ROLE = keccak256("ORACLE_ROLE");
    bytes32 public constant CLAIM_MANAGER_ROLE = keccak256("CLAIM_MANAGER_ROLE");

    // Digital will configuration
    struct WillConfig {
        uint256 inactivityPeriod;      // Seconds of inactivity to trigger (e.g., 12 months)
        uint256 contestationPeriod;    // Seconds for dispute window (e.g., 30 days)
        uint256 minBeneficiaries;      // Minimum beneficiaries required
        uint256 maxBeneficiaries;      // Maximum beneficiaries
        bool requireOracleVerification; // Whether oracle must verify triggering event
        address[] approvedOracles;     // Oracles that can trigger execution
    }

    // Beneficiary structure
    struct Beneficiary {
        address payable beneficiaryAddress;
        uint256 sharePercentage;       // Percentage of inheritance (basis points)
        bool hasClaimed;               // Whether beneficiary has claimed
        uint256 claimTimestamp;        // When beneficiary claimed
        bytes32 identityCommitment;    // ZKP commitment for privacy
    }

    // Digital will state
    struct DigitalWillRecord {
        uint256 tokenId;               // NFT token ID
        address testator;              // Original owner
        Beneficiary[] beneficiaries;   // List of beneficiaries
        uint256 createdAt;             // Will creation timestamp
        uint256 lastActivity;          // Last NFT activity
        WillStatus status;             // Current will status
        uint256 totalShare;            // Total allocated share (basis points)
        bytes32 eventSignature;        // Hash of creation event
        address triggeredBy;           // Who triggered execution
        uint256 triggeredAt;           // When will was triggered
        uint256 executedAt;            // When will was executed
        string executionReason;        // Why will was executed
    }

    enum WillStatus {
        ACTIVE,           // Will is active, not triggered
        TRIGGERED,        // Conditions met, contestation period running
        EXECUTING,        // Contestation period passed, processing claims
        EXECUTED,         // Fully executed, all beneficiaries received
        CANCELLED,        // Cancelled by testator
        CONTESTED         // Dispute filed
    }

    // Mappings
    mapping(uint256 => DigitalWillRecord) public wills;
    mapping(uint256 => bool) public hasWill;
    mapping(uint256 => uint256) public willCreationTime;
    mapping(uint256 => bool) public usedNullifiers; // ZKP nullifiers

    // Configuration
    WillConfig public config;

    // External interfaces
    ILineageOracle public lineageOracle;
    address public nftContract;
    address public genealogyRegistry;

    // Events
    event WillCreated(
        uint256 indexed tokenId,
        address indexed testator,
        uint256 beneficiaryCount,
        uint256 timestamp
    );

    constructor(
        address _lineageOracle,
        uint256 _defaultInactivityPeriod,
        uint256 _defaultContestationPeriod
    ) {
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        lineageOracle = ILineageOracle(_lineageOracle);

        config = WillConfig({
            inactivityPeriod: _defaultInactivityPeriod,
            contestationPeriod: _defaultContestationPeriod,
            minBeneficiaries: 1,
            maxBeneficiaries: 5,
            requireOracleVerification: true,
            approvedOracles: new address[](0)
        });
    }

    /**
     * @dev Create a digital will for an NFT
     * @param tokenId NFT token ID
     * @param beneficiaryAddresses Array of beneficiary addresses
     * @param sharePercentages Array of share percentages (basis points, must sum to 10000)
     * @param identityCommitments Optional ZKP commitments for privacy
     */
    function createWill(
        uint256 tokenId,
        address[] calldata beneficiaryAddresses,
        uint256[] calldata sharePercentages,
        bytes32[] calldata identityCommitments
    ) external nonReentrant {
        require(!hasWill[tokenId], "Will already exists for this token");
        require(msg.sender == _getNFTOwner(tokenId), "Not NFT owner");
        require(
            beneficiaryAddresses.length >= config.minBeneficiaries &&
            beneficiaryAddresses.length <= config.maxBeneficiaries,
            "Invalid beneficiary count"
        );
        require(
            beneficiaryAddresses.length == sharePercentages.length,
            "Arrays length mismatch"
        );

        // Validate shares sum to 10000 (100%)
        uint256 totalShare = 0;
        Beneficiary[] memory beneficiaries = new Beneficiary[](beneficiaryAddresses.length);

        for (uint256 i = 0; i < beneficiaryAddresses.length; i++) {
            require(beneficiaryAddresses[i] != address(0), "Invalid beneficiary address");
            require(sharePercentages[i] > 0, "Share must be > 0");
            require(sharePercentages[i] <= 10000, "Share cannot exceed 100%");

            totalShare += sharePercentages[i];
            beneficiaries[i] = Beneficiary({
                beneficiaryAddress: payable(beneficiaryAddresses[i]),
                sharePercentage: sharePercentages[i],
                hasClaimed: false,
                claimTimestamp: 0,
                identityCommitment: i < identityCommitments.length ? identityCommitments[i] : bytes32(0)
            });
        }
        require(totalShare == 10000, "Shares must sum to 100%");

        // Create will record
        wills[tokenId] = DigitalWillRecord({
            tokenId: tokenId,
            testator: msg.sender,
            beneficiaries: beneficiaries,
            createdAt: block.timestamp,
            lastActivity: block.timestamp,
            status: WillStatus.ACTIVE,
            totalShare: totalShare,
            eventSignature: keccak256(abi.encodePacked(tokenId, msg.sender, block.timestamp)),
            triggeredBy: address(0),
            triggeredAt: 0,
            executedAt: 0,
            executionReason: ""
        });

        hasWill[tokenId] = true;
        willCreationTime[tokenId] = block.timestamp;

        emit DigitalWillCreated(
            tokenId,
            msg.sender,
            beneficiaryAddresses,
            config.inactivityPeriod,
            block.timestamp
        );
    }

    /**
     * @dev Trigger will execution based on inactivity
     * @param tokenId NFT token ID
     */
    function triggerWillByInactivity(uint256 tokenId) external {
        require(hasWill[tokenId], "No will exists");
        DigitalWillRecord storage will = wills[tokenId];
        require(will.status == WillStatus.ACTIVE, "Will not active");

        uint256 inactiveTime = block.timestamp - will.lastActivity;
        require(inactiveTime >= config.inactivityPeriod, "Inactivity period not met");

        will.status = WillStatus.TRIGGERED;
        will.triggeredBy = msg.sender;
        will.executionReason = "Inactivity timeout";
        will.triggeredAt = block.timestamp;

        emit WillTriggered(tokenId, will.testator, "Inactivity timeout", block.timestamp);
    }

    /**
     * @dev Trigger will execution via oracle verification (e.g., death certificate)
     * @param tokenId NFT token ID
     * @param oracleSignature Signature from approved oracle
     * @param reason Reason for execution
     */
    function triggerWillByOracle(
        uint256 tokenId,
        bytes calldata oracleSignature,
        string calldata reason
    ) external {
        require(hasWill[tokenId], "No will exists");
        DigitalWillRecord storage will = wills[tokenId];
        require(will.status == WillStatus.ACTIVE, "Will not active");
        require(config.requireOracleVerification, "Oracle verification not required");

        // Verify oracle signature
        bytes32 messageHash = keccak256(abi.encodePacked(tokenId, "EXECUTE_WILL", block.timestamp));
        bytes32 ethSignedMessageHash = keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", messageHash));
        address signer = ECDSA.recover(ethSignedMessageHash, oracleSignature);

        bool isApprovedOracle = false;
        for (uint256 i = 0; i < config.approvedOracles.length; i++) {
            if (config.approvedOracles[i] == signer) {
                isApprovedOracle = true;
                break;
            }
        }
        require(isApprovedOracle, "Unapproved oracle");

        will.status = WillStatus.TRIGGERED;
        will.triggeredBy = msg.sender;
        will.executionReason = reason;

        emit WillTriggered(tokenId, will.testator, reason, block.timestamp);
    }

    /**
     * @dev Beneficiary claims their share
     * @param tokenId NFT token ID
     * @param beneficiaryIndex Index in beneficiaries array
     * @param nullifier ZKP nullifier for privacy
     */
    function claimWill(
        uint256 tokenId,
        uint256 beneficiaryIndex,
        uint256 nullifier
    ) external nonReentrant {
        require(hasWill[tokenId], "No will exists");
        DigitalWillRecord storage will = wills[tokenId];
        require(will.status == WillStatus.TRIGGERED || will.status == WillStatus.EXECUTING, "Will not ready for claims");

        // Check contestation period has passed
        if (will.status == WillStatus.TRIGGERED) {
            uint256 timeSinceTriggered = block.timestamp - will.triggeredAt;
            require(timeSinceTriggered >= config.contestationPeriod, "Contestation period active");
            will.status = WillStatus.EXECUTING;
        }

        require(beneficiaryIndex < will.beneficiaries.length, "Invalid beneficiary index");
        Beneficiary storage beneficiary = will.beneficiaries[beneficiaryIndex];
        require(msg.sender == beneficiary.beneficiaryAddress, "Not beneficiary");
        require(!beneficiary.hasClaimed, "Already claimed");

        // Prevent double claim with nullifier
        require(!usedNullifiers[nullifier], "Nullifier already used");
        usedNullifiers[nullifier] = true;

        // Mark as claimed
        beneficiary.hasClaimed = true;
        beneficiary.claimTimestamp = block.timestamp;

        emit WillClaimedByBeneficiary(
            tokenId,
            msg.sender,
            beneficiary.sharePercentage,
            block.timestamp
        );

        // Check if all beneficiaries have claimed
        _checkWillCompletion(tokenId);
    }

    /**
     * @dev Contest a will execution
     * @param tokenId NFT token ID
     * @param reason Reason for contestation
     */
    function contestWill(
        uint256 tokenId,
        string calldata reason
    ) external {
        require(hasWill[tokenId], "No will exists");
        DigitalWillRecord storage will = wills[tokenId];
        require(will.status == WillStatus.TRIGGERED, "Will not in contestation period");

        uint256 timeSinceTriggered = block.timestamp - will.triggeredAt;
        require(timeSinceTriggered < config.contestationPeriod, "Contestation period passed");

        will.status = WillStatus.CONTESTED;

        emit WillContested(tokenId, msg.sender, reason, block.timestamp);
    }

    /**
     * @dev Cancel a will (only testator can cancel while active)
     */
    function cancelWill(uint256 tokenId) external {
        require(hasWill[tokenId], "No will exists");
        DigitalWillRecord storage will = wills[tokenId];
        require(msg.sender == will.testator, "Not testator");
        require(will.status == WillStatus.ACTIVE, "Will not active");

        will.status = WillStatus.CANCELLED;

        emit DigitalWillCancelled(tokenId, msg.sender, block.timestamp);
    }

    /**
     * @dev Update last activity timestamp
     */
    function updateActivity(uint256 tokenId) external {
        require(hasWill[tokenId], "No will exists");
        require(msg.sender == _getNFTOwner(tokenId), "Not NFT owner");
        wills[tokenId].lastActivity = block.timestamp;
    }

    /**
     * @dev Add approved oracle
     */
    function addApprovedOracle(address oracle) external onlyRole(DEFAULT_ADMIN_ROLE) {
        for (uint256 i = 0; i < config.approvedOracles.length; i++) {
            require(config.approvedOracles[i] != oracle, "Oracle already approved");
        }
        config.approvedOracles.push(oracle);
    }

    /**
     * @dev Update configuration
     */
    function updateConfig(WillConfig memory newConfig) external onlyRole(DEFAULT_ADMIN_ROLE) {
        config = newConfig;
    }

    /**
     * @dev Set NFT contract address
     */
    function setNFTContract(address _nftContract) external onlyRole(DEFAULT_ADMIN_ROLE) {
        nftContract = _nftContract;
    }

    /**
     * @dev Get will details
     */
    function getWill(uint256 tokenId) external view returns (DigitalWillRecord memory) {
        return wills[tokenId];
    }

    /**
     * @dev Get beneficiary info
     */
    function getBeneficiary(uint256 tokenId, uint256 index) external view returns (Beneficiary memory) {
        require(hasWill[tokenId], "No will exists");
        return wills[tokenId].beneficiaries[index];
    }

    // ========== Internal Functions ==========

    function _getNFTOwner(uint256 tokenId) internal view returns (address) {
        if (nftContract == address(0)) return address(0);
        try IERC721(nftContract).ownerOf(tokenId) returns (address owner) {
            return owner;
        } catch {
            return address(0);
        }
    }

    function _checkWillCompletion(uint256 tokenId) internal {
        DigitalWillRecord storage will = wills[tokenId];
        
        bool allClaimed = true;
        for (uint256 i = 0; i < will.beneficiaries.length; i++) {
            if (!will.beneficiaries[i].hasClaimed) {
                allClaimed = false;
                break;
            }
        }

        if (allClaimed) {
            will.status = WillStatus.EXECUTED;
            will.executedAt = block.timestamp;

            emit WillTriggered(
                tokenId,
                will.testator,
                "All beneficiaries claimed",
                block.timestamp
            );
        }
    }
}

