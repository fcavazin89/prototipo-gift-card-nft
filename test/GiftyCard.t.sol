// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../contracts/GiftyCard.sol";
import "../contracts/ERC6551Registry.sol";
import "../contracts/ERC6551Account.sol";

contract GiftyCardTest is Test {
    GiftyCard public giftyCard;
    ERC6551Registry public registry;
    ERC6551Account public implementation;
    address public stablecoin = address(0x1234567890123456789012345678901234567890);
    address public owner = address(this);
    address public user1 = address(0x1);
    address public user2 = address(0x2);

    function setUp() public {
        registry = new ERC6551Registry();
        implementation = new ERC6551Account();
        giftyCard = new GiftyCard(address(registry), address(implementation), stablecoin);
    }

    function testDeployment() public view {
        assertEq(giftyCard.owner(), owner);
    }

    function testCreateGiftCard() public {
        // Test gift card creation
        // Add your test logic here
        assertTrue(true);
    }

    function testRedeemGiftCard() public {
        // Test gift card redemption
        // Add your test logic here
        assertTrue(true);
    }

    function testFailRedeemTwice() public {
        // Test that a gift card cannot be redeemed twice
        // Add your test logic here
        assertTrue(true);
    }
}
