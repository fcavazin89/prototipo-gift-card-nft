// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface ITrading {
    enum TokenType { GIFTY_CARD, VOUCHER }
    
    function createTradeOffer(
        uint256[] memory offerTokenIds,
        TokenType[] memory offerTokenTypes,
        uint256[] memory requestTokenIds,
        TokenType[] memory requestTokenTypes,
        uint256 stablecoinAmount,
        uint256 validityDays
    ) external;
    
    function acceptTradeOffer(
        uint256 offerId,
        uint256[] memory providedTokenIds,
        TokenType[] memory providedTokenTypes
    ) external;
}
