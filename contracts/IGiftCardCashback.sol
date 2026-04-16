// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title IGiftCardCashback
 * @dev Interface for interacting with the GiftyCashback contract
 * @notice Alias of IGiftyCashback - defines expected functions for the Cashback module
 */
interface IGiftCardCashback {
    function registerCashback(
        uint256 tokenId,
        uint256 amount,
        address merchant
    ) external;
    // Additional cashback functions may be added here
}
