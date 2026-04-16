// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

/**
 * @title ChainlinkPriceFeed
 * @notice Monitors token prices using Chainlink price feeds
 */
contract ChainlinkPriceFeed {
    AggregatorV3Interface internal priceFeed;
    
    // Address: 0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419 (ETH/USD on Mainnet)
    // Address: 0x694AA1769357215DE4FAC081bf1f309aDC325306 (ETH/USD on Sepolia)
    
    mapping(string => address) public priceFeeds;
    
    event PriceUpdated(string token, int256 price, uint256 timestamp);
    event PriceFeedAdded(string token, address feedAddress);
    
    constructor() {
        // Default ETH/USD feed for Sepolia
        priceFeeds["ETH"] = 0x694AA1769357215DE4FAC081bf1f309aDC325306;
    }

    /**
     * @notice Get the latest price from Chainlink
     * @param token The token symbol (e.g., "ETH", "BTC")
     * @return price The latest price
     * @return timestamp The timestamp of the price update
     */
    function getLatestPrice(string memory token) public view returns (int256 price, uint256 timestamp) {
        address feedAddress = priceFeeds[token];
        require(feedAddress != address(0), "Price feed not available for this token");
        
        AggregatorV3Interface feed = AggregatorV3Interface(feedAddress);
        (
            uint80 roundID,
            int256 _price,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        ) = feed.latestRoundData();
        
        // If the round is not complete yet, revert
        require(answeredInRound >= roundID, "Round not complete");
        require(_price > 0, "Invalid price");

        price = _price;
        timestamp = updatedAt;
    }

    /**
     * @notice Get price with specific decimals
     * @param token The token symbol
     * @return adjustedPrice The price adjusted to 18 decimals
     */
    function getPriceWithDecimals(string memory token) public view returns (uint256 adjustedPrice) {
        (int256 price, ) = getLatestPrice(token);
        AggregatorV3Interface feed = AggregatorV3Interface(priceFeeds[token]);
        uint8 decimals = feed.decimals();
        
        // Adjust price to 18 decimals
        if (decimals < 18) {
            adjustedPrice = uint256(price) * (10 ** (18 - decimals));
        } else {
            adjustedPrice = uint256(price);
        }
    }

    /**
     * @notice Add a new price feed
     * @param token The token symbol
     * @param feedAddress The Chainlink price feed address
     */
    function addPriceFeed(string memory token, address feedAddress) external {
        require(feedAddress != address(0), "Invalid feed address");
        priceFeeds[token] = feedAddress;
        emit PriceFeedAdded(token, feedAddress);
    }

    /**
     * @notice Check if price is stale
     * @param token The token symbol
     * @param maxAge Maximum age in seconds
     * @return isStale Whether the price is stale
     */
    function isPriceStale(string memory token, uint256 maxAge) public view returns (bool isStale) {
        address feedAddress = priceFeeds[token];
        require(feedAddress != address(0), "Price feed not available");
        
        AggregatorV3Interface feed = AggregatorV3Interface(feedAddress);
        (, , , uint256 updatedAt, ) = feed.latestRoundData();
        
        isStale = (block.timestamp - updatedAt) > maxAge;
    }

    /**
     * @notice Get multiple prices at once
     * @param tokens Array of token symbols
     * @return prices Array of prices
     */
    function getMultiplePrices(string[] memory tokens) public view returns (int256[] memory prices) {
        prices = new int256[](tokens.length);
        for (uint256 i = 0; i < tokens.length; i++) {
            (int256 price, ) = getLatestPrice(tokens[i]);
            prices[i] = price;
        }
    }
}

