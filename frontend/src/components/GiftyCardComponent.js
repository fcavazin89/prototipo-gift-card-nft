import React, { useState, useEffect } from 'react';
import { ethers } from 'ethers';
import { CONTRACT_ADDRESSES, GIFTY_CARD_ABI, USDC_ABI } from '../contracts';
import '../styles/GiftyCardComponent.css';

const GiftyCardComponent = ({ provider, signer, account }) => {
  const [loading, setLoading] = useState(false);
  const [message, setMessage] = useState(null);
  const [activeTab, setActiveTab] = useState('create');
  
  // State for creating gift card
  const [createFormData, setCreateFormData] = useState({
    recipient: account,
    amount: '',
    uri: ''
  });

  // State for redeeming
  const [redeemFormData, setRedeemFormData] = useState({
    tokenId: '',
    amount: '',
    merchant: account
  });

  // State for balance check
  const [balanceTokenId, setBalanceTokenId] = useState('');
  const [balanceResult, setBalanceResult] = useState(null);

  // State for user's cards
  const [userCards, setUserCards] = useState([]);
  const [cardBalances, setCardBalances] = useState({});

  const showMessage = (msg, type = 'info') => {
    setMessage({ text: msg, type });
    setTimeout(() => setMessage(null), 5000);
  };

  const handleCreateChange = (e) => {
    const { name, value } = e.target;
    setCreateFormData(prev => ({ ...prev, [name]: value }));
  };

  const handleRedeemChange = (e) => {
    const { name, value } = e.target;
    setRedeemFormData(prev => ({ ...prev, [name]: value }));
  };

  // Load user's gift cards
  const loadUserCards = async () => {
    if (!signer || !account) return;

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.GiftyCard, GIFTY_CARD_ABI, signer);
      const cardCount = await contract.balanceOf(account);
      
      const cards = [];
      for (let i = 0; i < cardCount; i++) {
        const tokenId = await contract.tokenOfOwnerByIndex(account, i);
        const info = await contract.getGiftCardInfo(tokenId);
        const uri = await contract.tokenURI(tokenId);
        cards.push({
          tokenId: tokenId.toString(),
          owner: info.owner,
          createdAt: new Date(Number(info.createdAt) * 1000).toLocaleDateString(),
          isActive: info.isActive,
          uri
        });

        // Get TBA balance
        try {
          const balance = await contract.getBalance(tokenId);
          setCardBalances(prev => ({
            ...prev,
            [tokenId.toString()]: ethers.formatUnits(balance, 6)
          }));
        } catch (err) {
          console.error(`Error getting balance for token ${tokenId}:`, err);
        }
      }
      
      setUserCards(cards);
    } catch (error) {
      console.error('Error loading user cards:', error);
      showMessage('Error loading cards. Make sure contract addresses are configured.', 'error');
    }
  };

  useEffect(() => {
    if (account) {
      loadUserCards();
    }
  }, [account]);

  // Create Gift Card
  const handleCreateGiftCard = async (e) => {
    e.preventDefault();
    setLoading(true);
    setMessage(null);

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.GiftyCard, GIFTY_CARD_ABI, signer);
      
      // Convert amount to USDC decimals (6)
      const amount = ethers.parseUnits(createFormData.amount, 6);
      
      showMessage('Approving USDC transfer...', 'info');
      
      // First approve USDC transfer if needed
      const usdcContract = new ethers.Contract(CONTRACT_ADDRESSES.USDC, USDC_ABI, signer);
      const allowance = await usdcContract.allowance(account, CONTRACT_ADDRESSES.GiftyCard);
      
      if (allowance < amount) {
        const approveTx = await usdcContract.approve(CONTRACT_ADDRESSES.GiftyCard, amount);
        await approveTx.wait();
      }

      showMessage('Creating gift card...', 'info');
      
      const tx = await contract.createGiftCard(
        createFormData.recipient,
        amount,
        createFormData.uri || `GiftyCard-${Date.now()}`
      );
      
      const receipt = await tx.wait();
      showMessage(`Gift card created successfully! TX: ${receipt.hash.slice(0, 20)}...`, 'success');
      
      // Reset form and reload cards
      setCreateFormData({ recipient: account, amount: '', uri: '' });
      loadUserCards();
    } catch (error) {
      console.error('Error creating gift card:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  // Redeem Gift Card
  const handleRedeem = async () => {
    if (!redeemFormData.tokenId || !redeemFormData.amount) {
      showMessage('Please fill in all fields', 'error');
      return;
    }

    setLoading(true);
    setMessage(null);

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.GiftyCard, GIFTY_CARD_ABI, signer);
      const amount = ethers.parseUnits(redeemFormData.amount, 6);
      
      const tx = await contract.redeem(
        redeemFormData.tokenId,
        amount,
        redeemFormData.merchant
      );
      
      const receipt = await tx.wait();
      showMessage(`Redeemed successfully! TX: ${receipt.hash.slice(0, 20)}...`, 'success');
      setRedeemFormData({ tokenId: '', amount: '', merchant: account });
      loadUserCards();
    } catch (error) {
      console.error('Error redeeming:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  // Check Balance
  const handleCheckBalance = async () => {
    if (!balanceTokenId) {
      showMessage('Please enter a token ID', 'error');
      return;
    }

    setLoading(true);
    setMessage(null);

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.GiftyCard, GIFTY_CARD_ABI, signer);
      const balance = await contract.getBalance(balanceTokenId);
      setBalanceResult(ethers.formatUnits(balance, 6));
      showMessage('Balance retrieved', 'success');
    } catch (error) {
      console.error('Error checking balance:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  // Generate Change
  const handleGenerateChange = async (tokenId, amount) => {
    setLoading(true);
    setMessage(null);

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.GiftyCard, GIFTY_CARD_ABI, signer);
      const valor = ethers.parseUnits(amount, 6);
      
      const tx = await contract.gerarTroco(tokenId, valor);
      const receipt = await tx.wait();
      showMessage(`Change generated! New card created. TX: ${receipt.hash.slice(0, 20)}...`, 'success');
      loadUserCards();
    } catch (error) {
      console.error('Error generating change:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="gifty-card-component">
      {message && (
        <div className={`message ${message.type}`}>
          {message.type === 'success' && '✅'}
          {message.type === 'error' && '❌'}
          {message.type === 'info' && 'ℹ️'}
          {' '}{message.text}
        </div>
      )}

      <div className="component-tabs">
        <button
          className={`component-tab ${activeTab === 'create' ? 'active' : ''}`}
          onClick={() => setActiveTab('create')}
        >
          ➕ Create
        </button>
        <button
          className={`component-tab ${activeTab === 'redeem' ? 'active' : ''}`}
          onClick={() => setActiveTab('redeem')}
        >
          💱 Redeem
        </button>
        <button
          className={`component-tab ${activeTab === 'balance' ? 'active' : ''}`}
          onClick={() => setActiveTab('balance')}
        >
          💰 Check Balance
        </button>
        <button
          className={`component-tab ${activeTab === 'mycards' ? 'active' : ''}`}
          onClick={() => setActiveTab('mycards')}
        >
          🎴 My Cards
        </button>
      </div>

      <div className="component-content">
        {activeTab === 'create' && (
          <div className="panel">
            <h3>Create New Gift Card</h3>
            <form onSubmit={handleCreateGiftCard}>
              <div className="form-group">
                <label>Recipient Address</label>
                <input
                  type="text"
                  name="recipient"
                  value={createFormData.recipient}
                  onChange={handleCreateChange}
                  placeholder="0x..."
                  required
                />
              </div>

              <div className="form-group">
                <label>Amount (USDC)</label>
                <input
                  type="number"
                  name="amount"
                  value={createFormData.amount}
                  onChange={handleCreateChange}
                  placeholder="0.0"
                  step="0.01"
                  min="0"
                  required
                />
              </div>

              <div className="form-group">
                <label>Metadata URI (Optional)</label>
                <input
                  type="text"
                  name="uri"
                  value={createFormData.uri}
                  onChange={handleCreateChange}
                  placeholder="ipfs://... or https://..."
                />
              </div>

              <button type="submit" className="submit-btn" disabled={loading}>
                {loading ? 'Creating...' : '🎁 Create Gift Card'}
              </button>
            </form>
          </div>
        )}

        {activeTab === 'redeem' && (
          <div className="panel">
            <h3>Redeem Gift Card</h3>
            <div className="form-group">
              <label>Token ID</label>
              <input
                type="number"
                name="tokenId"
                value={redeemFormData.tokenId}
                onChange={handleRedeemChange}
                placeholder="Enter token ID"
              />
            </div>

            <div className="form-group">
              <label>Amount (USDC)</label>
              <input
                type="number"
                name="amount"
                value={redeemFormData.amount}
                onChange={handleRedeemChange}
                placeholder="0.0"
                step="0.01"
                min="0"
              />
            </div>

            <div className="form-group">
              <label>Merchant Address</label>
              <input
                type="text"
                name="merchant"
                value={redeemFormData.merchant}
                onChange={handleRedeemChange}
                placeholder="0x..."
              />
            </div>

            <button className="submit-btn" onClick={handleRedeem} disabled={loading}>
              {loading ? 'Redeeming...' : '💱 Redeem Now'}
            </button>
          </div>
        )}

        {activeTab === 'balance' && (
          <div className="panel">
            <h3>Check Gift Card Balance</h3>
            <div className="form-group">
              <label>Token ID</label>
              <input
                type="number"
                value={balanceTokenId}
                onChange={(e) => setBalanceTokenId(e.target.value)}
                placeholder="Enter token ID"
              />
            </div>

            <button className="submit-btn" onClick={handleCheckBalance} disabled={loading}>
              {loading ? 'Checking...' : '💰 Check Balance'}
            </button>

            {balanceResult !== null && (
              <div className="balance-result">
                <h4>Balance:</h4>
                <p className="balance-value">{balanceResult} USDC</p>
              </div>
            )}
          </div>
        )}

        {activeTab === 'mycards' && (
          <div className="panel">
            <h3>My Gift Cards ({userCards.length})</h3>
            {userCards.length === 0 ? (
              <div className="empty-state">
                <p>No gift cards yet</p>
                <p className="hint">Create a gift card to get started</p>
              </div>
            ) : (
              <div className="cards-grid">
                {userCards.map(card => (
                  <div key={card.tokenId} className="card-item">
                    <div className="card-header">
                      <span className="card-id">Card #{card.tokenId}</span>
                      <span className={`card-status ${card.isActive ? 'active' : 'inactive'}`}>
                        {card.isActive ? 'Active' : 'Inactive'}
                      </span>
                    </div>
                    <div className="card-details">
                      <p><strong>Balance:</strong> {cardBalances[card.tokenId] || '0'} USDC</p>
                      <p><strong>Created:</strong> {card.createdAt}</p>
                      <p><strong>Owner:</strong> {card.owner.slice(0, 10)}...</p>
                    </div>
                    <div className="card-actions">
                      <button
                        className="card-btn"
                        onClick={() => {
                          const amount = prompt('Enter amount for change:');
                          if (amount) handleGenerateChange(card.tokenId, amount);
                        }}
                        disabled={loading}
                      >
                        💱 Generate Change
                      </button>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        )}
      </div>
    </div>
  );
};

export default GiftyCardComponent;
