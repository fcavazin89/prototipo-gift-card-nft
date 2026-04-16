import React, { useState, useEffect } from 'react';
import { ethers } from 'ethers';
import '../styles/PriceFeed.css';

// Chainlink Price Feed ABI (simplified)
const PRICE_FEED_ABI = [
  "function latestRoundData() external view returns (uint80 roundId, int256 answer, uint256 startedAt, uint256 updatedAt, uint80 answeredInRound)",
  "function decimals() external view returns (uint8)"
];

// ChainlinkPriceFeed contract ABI
const CHAINLINK_PRICE_FEED_ABI = [
  "function getLatestPrice(string memory token) external view returns (int256 price, uint256 timestamp)",
  "function getPriceWithDecimals(string memory token) external view returns (uint256 adjustedPrice)",
  "function isPriceStale(string memory token, uint256 maxAge) external view returns (bool isStale)",
  "function getMultiplePrices(string[] memory tokens) external view returns (int256[] memory prices)",
  "function addPriceFeed(string memory token, address feedAddress) external",
  "function priceFeeds(string memory token) external view returns (address)"
];

// Default Chainlink price feed addresses
const PRICE_FEEDS = {
  11155111: { // Sepolia
    'ETH': '0x694AA1769357215DE4FAC081bf1f309aDC325306',
  },
  1: { // Mainnet
    'ETH': '0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419',
  },
  31337: { // Local
    'ETH': '0x0000000000000000000000000000000000000000',
  }
};

const PriceFeed = ({ provider, signer, account }) => {
  const [priceFeedContract, setPriceFeedContract] = useState(null);
  const [ethPrice, setEthPrice] = useState(null);
  const [lastUpdate, setLastUpdate] = useState(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);
  const [selectedToken, setSelectedToken] = useState('ETH');
  const [autoRefresh, setAutoRefresh] = useState(false);

  useEffect(() => {
    const initPriceFeed = async () => {
      if (!provider) return;

      try {
        const network = await provider.getNetwork();
        const chainId = Number(network.chainId);
        
        // You can deploy the ChainlinkPriceFeed contract and add its address here
        // For now, we'll directly interact with Chainlink's AggregatorV3Interface
        const feedAddress = PRICE_FEEDS[chainId]?.[selectedToken];
        
        if (feedAddress && feedAddress !== ethers.ZeroAddress) {
          const contract = new ethers.Contract(feedAddress, PRICE_FEED_ABI, provider);
          setPriceFeedContract(contract);
          await fetchPrice(contract);
        } else {
          setError('Price feed not available on this network');
        }
      } catch (err) {
        console.error('Error initializing price feed:', err);
        setError('Failed to initialize price feed');
      }
    };

    initPriceFeed();
  }, [provider, selectedToken]);

  useEffect(() => {
    let interval;
    if (autoRefresh && priceFeedContract) {
      interval = setInterval(() => {
        fetchPrice(priceFeedContract);
      }, 30000); // Refresh every 30 seconds
    }

    return () => {
      if (interval) clearInterval(interval);
    };
  }, [autoRefresh, priceFeedContract]);

  const fetchPrice = async (contract) => {
    if (!contract) return;
    
    setLoading(true);
    setError(null);

    try {
      const roundData = await contract.latestRoundData();
      
      // Format price with decimals
      const decimals = await contract.decimals();
      const priceFormatted = ethers.formatUnits(roundData.answer, decimals);
      
      setEthPrice(parseFloat(priceFormatted).toFixed(2));
      setLastUpdate(new Date(Number(roundData.updatedAt) * 1000).toLocaleString());
    } catch (err) {
      console.error('Error fetching price:', err);
      setError('Failed to fetch price');
    } finally {
      setLoading(false);
    }
  };

  const formatPrice = (price) => {
    return new Intl.NumberFormat('en-US', {
      style: 'currency',
      currency: 'USD',
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    }).format(price);
  };

  return (
    <div className="price-feed">
      <div className="price-feed-header">
        <h2>📊 Chainlink Price Feed</h2>
        <div className="price-feed-controls">
          <select 
            value={selectedToken} 
            onChange={(e) => setSelectedToken(e.target.value)}
            className="token-selector"
          >
            <option value="ETH">ETH/USD</option>
            <option value="BTC">BTC/USD</option>
            <option value="LINK">LINK/USD</option>
          </select>
          <button 
            className={`auto-refresh-btn ${autoRefresh ? 'active' : ''}`}
            onClick={() => setAutoRefresh(!autoRefresh)}
          >
            {autoRefresh ? '⏸ Auto-Refresh ON' : '▶ Auto-Refresh OFF'}
          </button>
        </div>
      </div>

      <div className="price-feed-content">
        {loading && !ethPrice && (
          <div className="loading">Loading price...</div>
        )}

        {error && (
          <div className="error-message">
            ⚠️ {error}
          </div>
        )}

        {ethPrice && (
          <div className="price-display">
            <div className="price-main">
              <span className="price-label">{selectedToken}/USD</span>
              <span className="price-value">{formatPrice(ethPrice)}</span>
            </div>
            <div className="price-details">
              <div className="detail-row">
                <span className="detail-label">Last Updated:</span>
                <span className="detail-value">{lastUpdate}</span>
              </div>
              <div className="detail-row">
                <span className="detail-label">Status:</span>
                <span className="status-indicator live">● Live</span>
              </div>
            </div>
          </div>
        )}

        <button 
          className="refresh-button"
          onClick={() => priceFeedContract && fetchPrice(priceFeedContract)}
          disabled={loading}
        >
          {loading ? '⏳ Refreshing...' : '🔄 Refresh Price'}
        </button>

        <div className="price-feed-info">
          <p className="info-text">
            💡 Price data provided by <strong>Chainlink</strong> decentralized oracle network
          </p>
          <p className="info-text">
            🔗 Feed Address: <code>{priceFeedContract?.address || 'N/A'}</code>
          </p>
        </div>
      </div>
    </div>
  );
};

export default PriceFeed;
