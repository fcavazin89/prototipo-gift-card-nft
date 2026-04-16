// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../../contracts/genealogy/GenealogyRegistry.sol";
import "../../contracts/genealogy/LineageScorer.sol";
import "../../contracts/genealogy/DigitalWill.sol";
import "../../contracts/genealogy/interfaces/ILineageOracle.sol";
import "../../contracts/genealogy/libraries/GenealogyMath.sol";

contract GenealogyRegistryTest is Test {
    GenealogyRegistry public registry;
    LineageScorer public scorer;
    DigitalWill public digitalWill;

    address public admin = address(this);
    address public oracle;
    address public user1 = address(0x1);
    address public user2 = address(0x2);

    // Mock NFT contract
    MockNFT public mockNFT;

    event GenealogyNodeCreated(
        uint256 indexed tokenId,
        uint256 indexed parentTokenId,
        RelationshipType relation,
        bytes32 eventSignature,
        uint256 timestamp
    );

    function setUp() public {
        // Deploy scorer first (dependency)
        scorer = new LineageScorer();
        
        // Deploy registry with scorer as oracle
        registry = new GenealogyRegistry(address(scorer));
        
        // Deploy digital will
        digitalWill = new DigitalWill(
            address(scorer),
            30 days,    // inactivity period for testing
            7 days      // contestation period
        );

        // Deploy mock NFT
        mockNFT = new MockNFT();

        // Setup roles
        oracle = address(0xABC);
        registry.grantRole(registry.LINEAGE_ORACLE_ROLE(), oracle);
        scorer.grantRole(scorer.SCORER_ROLE(), oracle);

        // Set NFT contract
        registry.setNFTContract(address(mockNFT));
    }

    function test_InitialState() public view {
        (
            uint256 depthWeight,
            uint256 qualityWeight,
            uint256 diversityWeight,
            uint256 updateFrequency,
            uint256 minAncestors
        ) = registry.scoringConfig();

        assertEq(depthWeight, 3500);
        assertEq(qualityWeight, 3000);
        assertEq(diversityWeight, 2000);
        assertEq(updateFrequency, 1 days);
        assertEq(minAncestors, 1);
    }

    function test_RegisterGenealogicalRelation() public {
        // Mint test NFTs
        mockNFT.mint(user1, 1);
        mockNFT.mint(user1, 2);
        mockNFT.mint(user1, 3);

        vm.prank(oracle);
        vm.expectEmit(true, true, false, true);
        emit GenealogyNodeCreated(2, 1, RelationshipType.DIRECT_DESCENDANT, bytes32(0), block.timestamp);

        registry.registerGenealogicalRelation(2, 1, RelationshipType.DIRECT_DESCENDANT, bytes32(0));

        // Verify node was created
        (
            uint256 parentTokenId,
            uint256 childrenCount,
            uint256 siblings_count,
            RelationshipType relation,
            uint256 lineageScore,
            uint256 bondStrength,
            bool isVerified,
            bytes32 metadataCID
        ) = registry.getNode(2);

        assertEq(parentTokenId, 1);
        assertEq(uint8(relation), uint8(RelationshipType.DIRECT_DESCENDANT));
        assertTrue(isVerified);
    }

    function test_RegisterSiblingRelation() public {
        // Mint NFTs
        mockNFT.mint(user1, 1);
        mockNFT.mint(user1, 2);
        mockNFT.mint(user1, 3);

        vm.prank(oracle);
        registry.registerGenealogicalRelation(2, 1, RelationshipType.DIRECT_DESCENDANT, bytes32(0));

        vm.prank(oracle);
        registry.registerGenealogicalRelation(3, 1, RelationshipType.DIRECT_DESCENDANT, bytes32(0));

        // Verify siblings
        (, , uint256 siblings2, , , , ,) = registry.getNode(2);
        (, , uint256 siblings3, , , , ,) = registry.getNode(3);

        assertEq(siblings2, 1);
        assertEq(siblings3, 1);
    }

    function test_RevertIfNotOracle() public {
        mockNFT.mint(user1, 1);
        mockNFT.mint(user1, 2);

        vm.prank(user1);
        vm.expectRevert();
        registry.registerGenealogicalRelation(2, 1, RelationshipType.DIRECT_DESCENDANT, bytes32(0));
    }

    function test_RevertIfCycleCreated() public {
        mockNFT.mint(user1, 1);
        mockNFT.mint(user1, 2);
        mockNFT.mint(user1, 3);

        // 1 → 2 → 3
        vm.prank(oracle);
        registry.registerGenealogicalRelation(2, 1, RelationshipType.DIRECT_DESCENDANT, bytes32(0));
        
        vm.prank(oracle);
        registry.registerGenealogicalRelation(3, 2, RelationshipType.DIRECT_DESCENDANT, bytes32(0));

        // Try to make 1 a child of 3 (would create cycle)
        vm.prank(oracle);
        vm.expectRevert("Would create cycle");
        registry.registerGenealogicalRelation(1, 3, RelationshipType.DIRECT_DESCENDANT, bytes32(0));
    }

    function test_GetFullLineage() public {
        mockNFT.mint(user1, 1);
        mockNFT.mint(user1, 2);
        mockNFT.mint(user1, 3);
        mockNFT.mint(user1, 4);

        // Create chain: 1 → 2 → 3 → 4
        vm.prank(oracle);
        registry.registerGenealogicalRelation(2, 1, RelationshipType.DIRECT_DESCENDANT, bytes32(0));
        vm.prank(oracle);
        registry.registerGenealogicalRelation(3, 2, RelationshipType.DIRECT_DESCENDANT, bytes32(0));
        vm.prank(oracle);
        registry.registerGenealogicalRelation(4, 3, RelationshipType.DIRECT_DESCENDANT, bytes32(0));

        GenealogyRegistry.LineageResponse memory lineage = registry.getFullLineage(4, 10);

        assertEq(lineage.actualDepth, 3);
        assertEq(lineage.ancestors[0], 3);
        assertEq(lineage.ancestors[1], 2);
        assertEq(lineage.ancestors[2], 1);
    }

    function test_GetChildren() public {
        mockNFT.mint(user1, 1);
        mockNFT.mint(user1, 2);
        mockNFT.mint(user1, 3);

        vm.prank(oracle);
        registry.registerGenealogicalRelation(2, 1, RelationshipType.DIRECT_DESCENDANT, bytes32(0));
        vm.prank(oracle);
        registry.registerGenealogicalRelation(3, 1, RelationshipType.DIRECT_DESCENDANT, bytes32(0));

        uint256[] memory children = registry.getChildren(1);

        assertEq(children.length, 2);
        assertEq(children[0], 2);
        assertEq(children[1], 3);
    }

    function test_RecalculateLineageScore() public {
        mockNFT.mint(user1, 1);
        mockNFT.mint(user1, 2);

        vm.prank(oracle);
        registry.registerGenealogicalRelation(2, 1, RelationshipType.DIRECT_DESCENDANT, bytes32(0));

        // Should succeed after update frequency (skip time)
        vm.warp(block.timestamp + 1 days);
        registry.recalculateLineageScore(2);

        (, , , , uint256 lineageScore, , , ) = registry.getNode(2);
        // Score should be calculated
        assertGe(lineageScore, 0);
    }

    function test_RevertIfUpdateFrequencyNotMet() public {
        mockNFT.mint(user1, 1);
        mockNFT.mint(user1, 2);

        vm.prank(oracle);
        registry.registerGenealogicalRelation(2, 1, RelationshipType.DIRECT_DESCENDANT, bytes32(0));

        vm.expectRevert("Update frequency limit");
        registry.recalculateLineageScore(2);
    }
}

// ========== LineageScorer Tests ==========
contract LineageScorerTest is Test {
    LineageScorer public scorer;

    function setUp() public {
        scorer = new LineageScorer();
    }

    function test_UpdatePoVMetrics() public {
        scorer.grantRole(scorer.SCORER_ROLE(), address(this));

        scorer.updatePoVMetrics(
            1,      // tokenId
            8000,   // compositeScore
            7500,   // consumerUtility
            8500,   // merchantUtility
            7000    // liquidity
        );

        (
            uint256 compositeScore,
            uint256 consumerUtility,
            uint256 merchantUtility,
            uint256 liquidity,
            uint256 lastUpdated
        ) = scorer.povMetrics(1);

        assertEq(compositeScore, 8000);
        assertEq(consumerUtility, 7500);
        assertEq(merchantUtility, 8500);
        assertEq(liquidity, 7000);
        assertEq(lastUpdated, block.timestamp);
    }

    function test_CalculateLineageScore() public view {
        uint256 score = scorer.calculateLineageScore(1, 10);
        // Should return a valid score (even if 0 with no data)
        assertLe(score, 10000);
    }

    function test_GetUsageDiversity_Empty() public view {
        uint256 diversity = scorer.getUsageDiversity(1);
        assertEq(diversity, 0);
    }
}

// ========== DigitalWill Tests ==========
contract DigitalWillTest is Test {
    DigitalWill public digitalWill;
    MockNFT public mockNFT;
    LineageScorer public scorer;

    address public testator = address(0x1);
    address public beneficiary1 = address(0x2);
    address public beneficiary2 = address(0x3);

    function setUp() public {
        scorer = new LineageScorer();
        mockNFT = new MockNFT();
        digitalWill = new DigitalWill(
            address(scorer),
            30 days,
            7 days
        );

        digitalWill.setNFTContract(address(mockNFT));
    }

    function test_CreateWill() public {
        mockNFT.mint(testator, 1);

        address[] memory beneficiaries = new address[](2);
        beneficiaries[0] = beneficiary1;
        beneficiaries[1] = beneficiary2;

        uint256[] memory shares = new uint256[](2);
        shares[0] = 6000;  // 60%
        shares[1] = 4000;  // 40%

        vm.prank(testator);
        digitalWill.createWill(1, beneficiaries, shares, new bytes32[](0));

        assertTrue(digitalWill.hasWill(1));

        DigitalWill.DigitalWillRecord memory will = digitalWill.getWill(1);
        assertEq(will.tokenId, 1);
        assertEq(will.testator, testator);
        assertEq(uint8(will.status), uint8(DigitalWill.WillStatus.ACTIVE));
    }

    function test_RevertIfSharesDontSumTo100() public {
        mockNFT.mint(testator, 1);

        address[] memory beneficiaries = new address[](1);
        beneficiaries[0] = beneficiary1;

        uint256[] memory shares = new uint256[](1);
        shares[0] = 5000;  // Only 50%, should revert

        vm.prank(testator);
        vm.expectRevert("Shares must sum to 100%");
        digitalWill.createWill(1, beneficiaries, shares, new bytes32[](0));
    }

    function test_CancelWill() public {
        mockNFT.mint(testator, 1);

        address[] memory beneficiaries = new address[](1);
        beneficiaries[0] = beneficiary1;

        uint256[] memory shares = new uint256[](1);
        shares[0] = 10000;

        vm.prank(testator);
        digitalWill.createWill(1, beneficiaries, shares, new bytes32[](0));

        vm.prank(testator);
        digitalWill.cancelWill(1);

        DigitalWill.DigitalWillRecord memory will = digitalWill.getWill(1);
        assertEq(uint8(will.status), uint8(DigitalWill.WillStatus.CANCELLED));
    }

    function test_TriggerWillByInactivity() public {
        mockNFT.mint(testator, 1);

        address[] memory beneficiaries = new address[](1);
        beneficiaries[0] = beneficiary1;

        uint256[] memory shares = new uint256[](1);
        shares[0] = 10000;

        vm.prank(testator);
        digitalWill.createWill(1, beneficiaries, shares, new bytes32[](0));

        // Skip past inactivity period
        vm.warp(block.timestamp + 31 days);

        digitalWill.triggerWillByInactivity(1);

        DigitalWill.DigitalWillRecord memory will = digitalWill.getWill(1);
        assertEq(uint8(will.status), uint8(DigitalWill.WillStatus.TRIGGERED));
    }
}

// ========== GenealogyMath Library Tests ==========
contract GenealogyMathTest is Test {
    function test_Normalize() public pure {
        assertEq(GenealogyMath.normalize(5, 10), 5000);
        assertEq(GenealogyMath.normalize(10, 10), 10000);
        assertEq(GenealogyMath.normalize(15, 10), 10000); // Saturation
        assertEq(GenealogyMath.normalize(0, 10), 0);
    }

    function test_CalculateLineageScore() public pure {
        uint256 score = GenealogyMath.calculateLineageScore(
            5,      // depth
            8000,   // ancestralPoV
            6000,   // usageDiversity
            10,     // breadth
            180     // avgLifespanDays
        );

        assertGe(score, 0);
        assertLe(score, 10000);
    }

    function test_CalculateTimeDecay() public {
        uint256 decay = GenealogyMath.calculateTimeDecay(block.timestamp);
        assertEq(decay, 10000); // Fresh = 1.0

        vm.warp(block.timestamp + 180 days);
        decay = GenealogyMath.calculateTimeDecay(block.timestamp - 180 days);
        assertEq(decay, 7500); // Half year = 0.75

        vm.warp(block.timestamp + 365 days);
        decay = GenealogyMath.calculateTimeDecay(block.timestamp - 365 days);
        assertEq(decay, 5000); // Full year = 0.5
    }

    function test_RelationshipMultipliers() public pure {
        assertEq(GenealogyMath.getRelationshipMultiplier(RelationshipType.DIRECT_DESCENDANT), 2000);
        assertEq(GenealogyMath.getRelationshipMultiplier(RelationshipType.SIBLING), 1200);
        assertEq(GenealogyMath.getRelationshipMultiplier(RelationshipType.MERGED), 1500);
        assertEq(GenealogyMath.getRelationshipMultiplier(RelationshipType.NONE), 500);
    }

    function test_CalculateBondStrength() public {
        uint256 strength = GenealogyMath.calculateBondStrength(
            8000,                   // ancestralQuality
            7000,                   // interactionScore
            block.timestamp,        // createdAt
            RelationshipType.DIRECT_DESCENDANT
        );

        assertGe(strength, 0);
        assertLe(strength, 10000);
    }
}

// ========== Mock NFT for Testing ==========
contract MockNFT {
    mapping(uint256 => address) public owners;
    uint256 public nextTokenId = 1;

    function mint(address to, uint256 tokenId) external {
        owners[tokenId] = to;
        if (tokenId >= nextTokenId) {
            nextTokenId = tokenId + 1;
        }
    }

    function ownerOf(uint256 tokenId) external view returns (address) {
        address owner = owners[tokenId];
        require(owner != address(0), "Token does not exist");
        return owner;
    }
}
