import React, { useState, useEffect } from 'react';
import { ethers } from 'ethers';
import { CONTRACT_ADDRESSES, GIFTY_CASHBACK_ABI } from '../contracts';
import '../styles/CashbackComponent.css';

const CashbackComponent = ({ provider, signer, account }) => {
  const [loading, setLoading] = useState(false);
  const [message, setMessage] = useState(null);
  const [activeTab, setActiveTab] = useState('register');

  // State for registering cashback
  const [registerFormData, setRegisterFormData] = useState({
    tokenId: '',
    amount: '',
    merchant: account
  });

  // State for redeeming cashback
  const [redeemAmount, setRedeemAmount] = useState('');

  // State for cashback balances
  const [userCashbackBalance, setUserCashbackBalance] = useState(null);
  const [cardCashbackBalance, setCardCashbackBalance] = useState(null);
  const [checkTokenId, setCheckTokenId] = useState('');
  const [loyaltyPoints, setLoyaltyPoints] = useState(null);
  const [userTier, setUserTier] = useState(null);

  const showMessage = (msg, type = 'info') => {
    setMessage({ text: msg, type });
    setTimeout(() => setMessage(null), 5000);
  };

  const handleRegisterChange = (e) => {
    const { name, value } = e.target;
    setRegisterFormData(prev => ({ ...prev, [name]: value }));
  };

  // Load cashback info
  const loadCashbackInfo = async () => {
    if (!signer || !account) return;

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.GiftyCashback, GIFTY_CASHBACK_ABI, signer);
      
      const cashbackBalance = await contract.getUserCashbackBalance(account);
      const points = await contract.userLoyaltyPoints(account);
      const tier = await contract.userTiers(account);
      
      setUserCashbackBalance(ethers.formatUnits(cashbackBalance, 6));
      setLoyaltyPoints(points.toString());
      
      // Tier enum: 0=BRONZE, 1=SILVER, 2=GOLD, 3=PLATINUM
      const tierNames = ['BRONZE 🥉', 'SILVER 🥈', 'GOLD 🥇', 'PLATINUM 💎'];
      setUserTier(tierNames[Number(tier)] || 'Unknown');
    } catch (error) {
      console.error('Error loading cashback info:', error);
    }
  };

  useEffect(() => {
    if (account) {
      loadCashbackInfo();
    }
  }, [account]);

  // Register cashback
  const handleRegisterCashback = async () => {
    if (!registerFormData.tokenId || !registerFormData.amount) {
      showMessage('Please fill in all fields', 'error');
      return;
    }

    setLoading(true);
    setMessage(null);

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.GiftyCashback, GIFTY_CASHBACK_ABI, signer);
      const amount = ethers.parseUnits(registerFormData.amount, 6);
      
      showMessage('Registering cashback...', 'info');
      
      const tx = await contract.registerCashback(
        registerFormData.tokenId,
        amount,
        registerFormData.merchant
      );
      
      const receipt = await tx.wait();
      showMessage(`Cashback registered successfully! TX: ${receipt.hash.slice(0, 20)}...`, 'success');
      setRegisterFormData({ tokenId: '', amount: '', merchant: account });
      loadCashbackInfo();
    } catch (error) {
      console.error('Error registering cashback:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  // Redeem cashback
  const handleRedeemCashback = async () => {
    if (!redeemAmount) {
      showMessage('Please enter an amount', 'error');
      return;
    }

    setLoading(true);
    setMessage(null);

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.GiftyCashback, GIFTY_CASHBACK_ABI, signer);
      const amount = ethers.parseUnits(redeemAmount, 6);
      
      showMessage('Redeeming cashback...', 'info');
      
      const tx = await contract.redeemCashback(amount);
      const receipt = await tx.wait();
      showMessage(`Cashback redeemed successfully! TX: ${receipt.hash.slice(0, 20)}...`, 'success');
      setRedeemAmount('');
      loadCashbackInfo();
    } catch (error) {
      console.error('Error redeeming cashback:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  // Check card cashback
  const handleCheckCardCashback = async () => {
    if (!checkTokenId) {
      showMessage('Please enter a token ID', 'error');
      return;
    }

    setLoading(true);
    setMessage(null);

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.GiftyCashback, GIFTY_CASHBACK_ABI, signer);
      const balance = await contract.getCardCashbackBalance(checkTokenId);
      
      setCardCashbackBalance(ethers.formatUnits(balance, 6));
      showMessage('Card cashback retrieved', 'success');
    } catch (error) {
      console.error('Error checking card cashback:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  const getTierColor = (tier) => {
    if (tier?.includes('PLATINUM')) return '#E5E4E2';
    if (tier?.includes('GOLD')) return '#FFD700';
    if (tier?.includes('SILVER')) return '#C0C0C0';
    return '#CD7F32';
  };

  return (
    <div className="cashback-component">
      {message && (
        <div className={`message ${message.type}`}>
          {message.type === 'success' && '✅'}
          {message.type === 'error' && '❌'}
          {message.type === 'info' && 'ℹ️'}
          {' '}{message.text}
        </div>
      )}

      <div className="component-header">
        <h3>💎 Cashback & Loyalty Program</h3>
        {userCashbackBalance !== null && (
          <div className="cashback-summary">
            <div className="summary-item">
              <strong>Cashback Balance:</strong> {userCashbackBalance} USDC
            </div>
            {loyaltyPoints && (
              <div className="summary-item">
                <strong>Loyalty Points:</strong> {loyaltyPoints}
              </div>
            )}
            {userTier && (
              <div className="summary-item">
                <strong>Tier:</strong> 
                <span 
                  className="tier-badge" 
                  style={{ backgroundColor: getTierColor(userTier) }}
                >
                  {userTier}
                </span>
              </div>
            )}
          </div>
        )}
      </div>

      <div className="component-tabs">
        <button
          className={`component-tab ${activeTab === 'register' ? 'active' : ''}`}
          onClick={() => setActiveTab('register')}
        >
          📝 Register
        </button>
        <button
          className={`component-tab ${activeTab === 'redeem' ? 'active' : ''}`}
          onClick={() => setActiveTab('redeem')}
        >
          💰 Redeem
        </button>
        <button
          className={`component-tab ${activeTab === 'check' ? 'active' : ''}`}
          onClick={() => setActiveTab('check')}
        >
          🔍 Check Card
        </button>
      </div>

      <div className="component-content">
        {activeTab === 'register' && (
          <div className="panel">
            <h4>Register Cashback</h4>
            <p className="panel-description">Register cashback after a transaction with a merchant.</p>
            
            <div className="form-group">
              <label>Token ID</label>
              <input
                type="number"
                name="tokenId"
                value={registerFormData.tokenId}
                onChange={handleRegisterChange}
                placeholder="Enter gift card token ID"
              />
            </div>

            <div className="form-group">
              <label>Cashback Amount (USDC)</label>
              <input
                type="number"
                name="amount"
                value={registerFormData.amount}
                onChange={handleRegisterChange}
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
                value={registerFormData.merchant}
                onChange={handleRegisterChange}
                placeholder="0x..."
              />
            </div>

            <button className="submit-btn" onClick={handleRegisterCashback} disabled={loading}>
              {loading ? 'Registering...' : '📝 Register Cashback'}
            </button>
          </div>
        )}

        {activeTab === 'redeem' && (
          <div className="panel">
            <h4>Redeem Cashback</h4>
            <p className="panel-description">Redeem your accumulated cashback balance.</p>
            
            <div className="form-group">
              <label>Amount to Redeem (USDC)</label>
              <input
                type="number"
                value={redeemAmount}
                onChange={(e) => setRedeemAmount(e.target.value)}
                placeholder="0.0"
                step="0.01"
                min="0"
              />
            </div>

            <button className="submit-btn" onClick={handleRedeemCashback} disabled={loading}>
              {loading ? 'Redeeming...' : '💰 Redeem Cashback'}
            </button>
          </div>
        )}

        {activeTab === 'check' && (
          <div className="panel">
            <h4>Check Card Cashback</h4>
            <p className="panel-description">View cashback balance for a specific gift card.</p>
            
            <div className="form-group">
              <label>Token ID</label>
              <input
                type="number"
                value={checkTokenId}
                onChange={(e) => setCheckTokenId(e.target.value)}
                placeholder="Enter token ID"
              />
            </div>

            <button className="submit-btn" onClick={handleCheckCardCashback} disabled={loading}>
              {loading ? 'Checking...' : '🔍 Check Cashback'}
            </button>

            {cardCashbackBalance !== null && (
              <div className="info-result">
                <p><strong>Card Cashback Balance:</strong> {cardCashbackBalance} USDC</p>
              </div>
            )}
          </div>
        )}
      </div>
    </div>
  );
};

export default CashbackComponent;
