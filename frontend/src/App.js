import React, { useState, useEffect } from 'react';
import { ethers } from 'ethers';
import { CONTRACT_ADDRESSES } from './contracts';
import WalletConnection from './components/WalletConnection';
import GiftyCardComponent from './components/GiftyCardComponent';
import VoucherNFTComponent from './components/VoucherNFTComponent';
import TradingPlatformComponent from './components/TradingPlatformComponent';
import DeFiComponent from './components/DeFiComponent';
import CashbackComponent from './components/CashbackComponent';
import './styles/App.css';

function App() {
  const [account, setAccount] = useState(null);
  const [provider, setProvider] = useState(null);
  const [signer, setSigner] = useState(null);
  const [network, setNetwork] = useState(null);
  const [balance, setBalance] = useState(null);
  const [activeTab, setActiveTab] = useState('giftycard');

  const connectWallet = async () => {
    if (typeof window.ethereum !== 'undefined') {
      try {
        const accounts = await window.ethereum.request({
          method: 'eth_requestAccounts'
        });

        if (!accounts || accounts.length === 0) {
          console.log('No accounts returned from MetaMask');
          return;
        }

        const selectedProvider = new ethers.BrowserProvider(window.ethereum);
        const selectedSigner = await selectedProvider.getSigner();
        const selectedNetwork = await selectedProvider.getNetwork();
        const selectedBalance = await selectedProvider.getBalance(accounts[0]);

        setProvider(selectedProvider);
        setSigner(selectedSigner);
        setNetwork(selectedNetwork);
        setAccount(accounts[0]);
        setBalance(ethers.formatEther(selectedBalance));

        console.log('Wallet connected:', accounts[0]);
      } catch (error) {
        console.error('Failed to connect wallet:', error);
        // User rejected the connection request
        if (error.code === 4001) {
          console.log('User rejected connection request');
        } else {
          alert('Failed to connect wallet: ' + (error.message || 'Unknown error'));
        }
      }
    } else {
      alert('Please install MetaMask!');
      window.open('https://metamask.io/download/', '_blank');
    }
  };

  const disconnectWallet = () => {
    setAccount(null);
    setProvider(null);
    setSigner(null);
    setNetwork(null);
    setBalance(null);
  };

  useEffect(() => {
    if (window.ethereum) {
      const handleAccountsChanged = (accounts) => {
        if (accounts.length === 0) {
          disconnectWallet();
        } else {
          setAccount(accounts[0]);
          // Update provider/signer when account changes
          if (provider) {
            provider.getBalance(accounts[0]).then(balance => {
              setBalance(ethers.formatEther(balance));
            });
          }
        }
      };

      const handleChainChanged = () => {
        window.location.reload();
      };

      // Use optional chaining to prevent errors
      window.ethereum.on?.('accountsChanged', handleAccountsChanged);
      window.ethereum.on?.('chainChanged', handleChainChanged);

      console.log('MetaMask event listeners registered');

      return () => {
        window.ethereum.removeListener?.('accountsChanged', handleAccountsChanged);
        window.ethereum.removeListener?.('chainChanged', handleChainChanged);
      };
    } else {
      console.log('MetaMask not detected');
    }
  }, [provider]);

  const tabs = [
    { id: 'giftycard', label: '🎁 Gift Cards', component: GiftyCardComponent },
    { id: 'voucher', label: '🎟️ Vouchers', component: VoucherNFTComponent },
    { id: 'trading', label: '🔄 Trading', component: TradingPlatformComponent },
    { id: 'defi', label: '💰 DeFi', component: DeFiComponent },
    { id: 'cashback', label: '💎 Cashback', component: CashbackComponent },
  ];

  const ActiveComponent = tabs.find(t => t.id === activeTab)?.component;

  return (
    <div className="app">
      <header className="app-header">
        <div className="header-content">
          <div className="header-left">
            <h1>🎁 GiftyCard</h1>
            <p className="subtitle">Decentralized Gift Card Platform</p>
          </div>
          <WalletConnection
            account={account}
            balance={balance}
            network={network}
            onConnect={connectWallet}
            onDisconnect={disconnectWallet}
          />
        </div>
      </header>

      {account && (
        <nav className="main-nav">
          {tabs.map(tab => (
            <button
              key={tab.id}
              className={`nav-tab ${activeTab === tab.id ? 'active' : ''}`}
              onClick={() => setActiveTab(tab.id)}
            >
              {tab.label}
            </button>
          ))}
        </nav>
      )}

      {account && ActiveComponent && (
        <main className="app-main">
          <ActiveComponent
            provider={provider}
            signer={signer}
            account={account}
          />
        </main>
      )}

      {!account && (
        <div className="connect-prompt">
          <div className="prompt-card">
            <h2>Welcome to GiftyCard</h2>
            <p>Connect your wallet to create, manage, and trade gift cards, vouchers, and more.</p>
            <button className="connect-btn" onClick={connectWallet}>
              🔗 Connect Wallet
            </button>
          </div>
        </div>
      )}

      <footer className="app-footer">
        <p>Built with React + Ethers.js + Solidity</p>
        <p className="network-info">
          {network && `Connected to: ${network.name} (Chain ID: ${network.chainId})`}
        </p>
        <p className="contract-addresses">
          <small>Contract addresses in </small>
          <code>src/contracts.js</code>
        </p>
      </footer>
    </div>
  );
}

export default App;
