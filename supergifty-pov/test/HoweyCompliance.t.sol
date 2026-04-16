// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/HoweyComplianceModule.sol";

contract HoweyComplianceTest is Test {
    HoweyComplianceModule public howey;

    address admin    = address(0xAD);
    address issuer   = address(0x1A);
    address regulator = address(0xCB); // ex: BCB
    address publicUser = address(0xFF);

    function setUp() public {
        vm.prank(admin);
        howey = new HoweyComplianceModule(admin);

        // Registrar emissor verificado
        vm.prank(admin);
        howey.registerIssuer(issuer, true, true, "QmHashDocLegal123");

        // Registrar regulador BCB
        vm.prank(admin);
        howey.authorizeRegulator(regulator);
    }

    function test_ServiceRedemption_IsCompliant() public {
        vm.prank(issuer);
        howey.registerTokenUsage(1, HoweyComplianceModule.UsageContext.ServiceRedemption, "QmTerms", block.timestamp + 365 days);

        (bool compliant, string memory reason) = howey.isHoweyCompliant(1);
        assertTrue(compliant);
        assertEq(reason, "Compliant: utility-focused, documented, time-bounded");
    }

    function test_SecondaryMarket_IsFlagged() public {
        vm.prank(issuer);
        howey.registerTokenUsage(2, HoweyComplianceModule.UsageContext.SecondaryMarketTrade, "QmTerms", block.timestamp + 365 days);

        (bool compliant, string memory reason) = howey.isHoweyCompliant(2);
        assertFalse(compliant);
        assertEq(reason, "Context flags speculative intent");
    }

    function test_MissingLegalTerms_IsNonCompliant() public {
        vm.prank(issuer);
        howey.registerTokenUsage(3, HoweyComplianceModule.UsageContext.GoodsRedemption, "", block.timestamp + 365 days);

        (bool compliant, string memory reason) = howey.isHoweyCompliant(3);
        assertFalse(compliant);
        assertEq(reason, "Missing legal terms hash on-chain");
    }

    function test_NoExpiry_IsNonCompliant() public {
        vm.prank(issuer);
        howey.registerTokenUsage(4, HoweyComplianceModule.UsageContext.GoodsRedemption, "QmTerms", 0);

        (bool compliant, string memory reason) = howey.isHoweyCompliant(4);
        assertFalse(compliant);
        assertEq(reason, "No expiry set - perpetual tokens raise Howey concern");
    }

    function test_RegulatorGetsFullReport_PublicGetsObfuscated() public {
        vm.prank(issuer);
        howey.registerTokenUsage(5, HoweyComplianceModule.UsageContext.ServiceRedemption, "QmTerms", block.timestamp + 365 days);

        bytes32 fullReport = howey.generateComplianceReport(5, regulator);
        bytes32 publicReport = howey.generateComplianceReport(5, publicUser);

        // Os dois relatórios devem ser diferentes
        assertTrue(fullReport != publicReport, "Reports should differ by access level");
    }

    function test_GovernancePhaseAdvancement() public {
        // Acelerar tempo para > 180 dias
        vm.warp(block.timestamp + 181 days);

        address multisig = address(0x5AFE);
        vm.prank(admin);
        howey.advanceGovernancePhase(multisig, 24 * 3600);

        (, address owner, uint256 delay, ) = howey.governance();
        assertEq(owner, multisig);
        assertEq(delay, 24 * 3600);
    }
}
