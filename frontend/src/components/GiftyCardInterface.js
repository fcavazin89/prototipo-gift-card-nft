import React, { useState } from 'react';
import '../styles/GiftyCardInterface.css';

const GiftyCardInterface = ({ provider, signer, account }) => {
  const [activeTab, setActiveTab] = useState('overview');
  const [loading, setLoading] = useState(false);
  const [message, setMessage] = useState(null);
  const [formData, setFormData] = useState({
    recipient: '',
    amount: '',
    token: 'ETH',
    message: ''
  });

  const handleInputChange = (e) => {
    const { name, value } = e.target;
    setFormData(prev => ({
      ...prev,
      [name]: value
    }));
  };

  const showMessage = (msg, type = 'info') => {
    setMessage({ text: msg, type });
    setTimeout(() => setMessage(null), 5000);
  };

  const handleCreateGiftCard = async (e) => {
    e.preventDefault();
    setLoading(true);
    setMessage(null);

    try {
      // TODO: Implement actual contract interaction
      showMessage('Gift card creation initiated (implement contract interaction)', 'info');
      console.log('Creating gift card:', formData);
      
      // Example contract call:
      // const contract = new ethers.Contract(CONTRACT_ADDRESS, CONTRACT_ABI, signer);
      // const tx = await contract.createGiftCard(
      //   formData.recipient,
      //   ethers.parseEther(formData.amount),
      //   formData.message
      // );
      // await tx.wait();
      // showMessage('Gift card created successfully!', 'success');
      
    } catch (error) {
      console.error('Error creating gift card:', error);
      showMessage(`Error: ${error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  const handleRedeemGiftCard = async () => {
    setLoading(true);
    setMessage(null);

    try {
      // TODO: Implement redeem logic
      showMessage('Gift card redemption initiated (implement contract interaction)', 'info');
    } catch (error) {
      showMessage(`Error: ${error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  const handleCheckBalance = async () => {
    setLoading(true);
    setMessage(null);

    try {
      // TODO: Implement balance check
      showMessage('Balance check initiated (implement contract interaction)', 'info');
    } catch (error) {
      showMessage(`Error: ${error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="gifty-card-interface">
      <div className="interface-header">
        <h2>🎁 GiftyCard Interface</h2>
      </div>

      {message && (
        <div className={`message ${message.type}`}>
          {message.type === 'success' && '✅'} 
          {message.type === 'error' && '❌'} 
          {message.type === 'info' && 'ℹ️'} 
          {' '}{message.text}
        </div>
      )}

      <div className="tabs">
        <button 
          className={`tab ${activeTab === 'overview' ? 'active' : ''}`}
          onClick={() => setActiveTab('overview')}
        >
          Overview
        </button>
        <button 
          className={`tab ${activeTab === 'create' ? 'active' : ''}`}
          onClick={() => setActiveTab('create')}
        >
          Create Card
        </button>
        <button 
          className={`tab ${activeTab === 'redeem' ? 'active' : ''}`}
          onClick={() => setActiveTab('redeem')}
        >
          Redeem Card
        </button>
        <button 
          className={`tab ${activeTab === 'history' ? 'active' : ''}`}
          onClick={() => setActiveTab('history')}
        >
          History
        </button>
      </div>

      <div className="tab-content">
        {activeTab === 'overview' && (
          <div className="overview-panel">
            <div className="stats-grid">
              <div className="stat-card">
                <div className="stat-label">Total Cards Created</div>
                <div className="stat-value">--</div>
              </div>
              <div className="stat-card">
                <div className="stat-label">Total Value Locked</div>
                <div className="stat-value">-- ETH</div>
              </div>
              <div className="stat-card">
                <div className="stat-label">Cards Redeemed</div>
                <div className="stat-value">--</div>
              </div>
              <div className="stat-card">
                <div className="stat-label">Your Cards</div>
                <div className="stat-value">--</div>
              </div>
            </div>

            <div className="quick-actions">
              <h3>Quick Actions</h3>
              <div className="action-buttons">
                <button 
                  className="action-btn"
                  onClick={() => setActiveTab('create')}
                >
                  ➕ Create New Card
                </button>
                <button 
                  className="action-btn"
                  onClick={() => setActiveTab('redeem')}
                >
                  🎟️ Redeem Card
                </button>
                <button 
                  className="action-btn"
                  onClick={handleCheckBalance}
                >
                  💰 Check Balance
                </button>
              </div>
            </div>
          </div>
        )}

        {activeTab === 'create' && (
          <div className="create-panel">
            <h3>Create New Gift Card</h3>
            <form onSubmit={handleCreateGiftCard}>
              <div className="form-group">
                <label>Recipient Address</label>
                <input
                  type="text"
                  name="recipient"
                  value={formData.recipient}
                  onChange={handleInputChange}
                  placeholder="0x..."
                  required
                />
              </div>

              <div className="form-group">
                <label>Amount (ETH)</label>
                <input
                  type="number"
                  name="amount"
                  value={formData.amount}
                  onChange={handleInputChange}
                  placeholder="0.0"
                  step="0.01"
                  min="0"
                  required
                />
              </div>

              <div className="form-group">
                <label>Token</label>
                <select
                  name="token"
                  value={formData.token}
                  onChange={handleInputChange}
                >
                  <option value="ETH">ETH</option>
                  <option value="DAI">DAI</option>
                  <option value="USDC">USDC</option>
                </select>
              </div>

              <div className="form-group">
                <label>Message (Optional)</label>
                <textarea
                  name="message"
                  value={formData.message}
                  onChange={handleInputChange}
                  placeholder="Add a personal message..."
                  rows="3"
                />
              </div>

              <button 
                type="submit" 
                className="submit-btn"
                disabled={loading}
              >
                {loading ? 'Creating...' : '🎁 Create Gift Card'}
              </button>
            </form>
          </div>
        )}

        {activeTab === 'redeem' && (
          <div className="redeem-panel">
            <h3>Redeem Gift Card</h3>
            <div className="redeem-form">
              <div className="form-group">
                <label>Card ID or Code</label>
                <input
                  type="text"
                  placeholder="Enter gift card ID or code"
                />
              </div>
              <button 
                className="submit-btn"
                onClick={handleRedeemGiftCard}
                disabled={loading}
              >
                {loading ? 'Redeeming...' : '🎟️ Redeem Now'}
              </button>
            </div>
          </div>
        )}

        {activeTab === 'history' && (
          <div className="history-panel">
            <h3>Transaction History</h3>
            <div className="empty-state">
              <p>No transactions yet</p>
              <p className="hint">Create or redeem gift cards to see history</p>
            </div>
          </div>
        )}
      </div>
    </div>
  );
};

export default GiftyCardInterface;
