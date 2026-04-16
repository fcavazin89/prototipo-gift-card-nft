import React from 'react';
import '../styles/WalletConnection.css';

const WalletConnection = ({ account, balance, network, onConnect, onDisconnect }) => {
  const formatAddress = (address) => {
    if (!address) return '';
    return `${address.slice(0, 6)}...${address.slice(-4)}`;
  };

  const formatBalance = (bal) => {
    if (!bal) return '0';
    return parseFloat(bal).toFixed(4);
  };

  const getNetworkName = (chainId) => {
    if (!chainId) return 'Unknown';
    const id = Number(chainId);
    const networks = {
      1: 'Ethereum Mainnet',
      11155111: 'Sepolia Testnet',
      31337: 'Local Host',
      137: 'Polygon',
      56: 'BSC',
      42161: 'Arbitrum',
      10: 'Optimism',
    };
    return networks[id] || `Network ${id}`;
  };

  return (
    <div className="wallet-connection">
      {!account ? (
        <button className="connect-button" onClick={onConnect}>
          🔗 Connect Wallet
        </button>
      ) : (
        <div className="wallet-info">
          <div className="wallet-card">
            <div className="wallet-header">
              <div className="wallet-address">{formatAddress(account)}</div>
              <button className="disconnect-button" onClick={onDisconnect}>
                ✕
              </button>
            </div>
            <div className="wallet-balance">
              <span className="balance-value">{formatBalance(balance)} ETH</span>
            </div>
            <div className="network-badge">
              {getNetworkName(network?.chainId)}
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default WalletConnection;
