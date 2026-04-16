import React, { useState, useEffect } from 'react';
import { ethers } from 'ethers';
import { CONTRACT_ADDRESSES, TRADING_PLATFORM_ABI } from '../contracts';
import '../styles/TradingPlatformComponent.css';

const TradingPlatformComponent = ({ provider, signer, account }) => {
  const [loading, setLoading] = useState(false);
  const [message, setMessage] = useState(null);
  const [activeTab, setActiveTab] = useState('create');

  // State for creating trade offer
  const [createFormData, setCreateFormData] = useState({
    offerTokenIds: '',
    offerTokenTypes: '',
    requestTokenIds: '',
    requestTokenTypes: '',
    stablecoinAmount: '',
    validityDays: '7'
  });

  // State for accepting trade
  const [acceptFormData, setAcceptFormData] = useState({
    offerId: '',
    providedTokenIds: '',
    providedTokenTypes: ''
  });

  // State for canceling trade
  const [cancelOfferId, setCancelOfferId] = useState('');

  // State for trade offers
  const [userOffers, setUserOffers] = useState([]);
  const [allOffers, setAllOffers] = useState([]);

  const showMessage = (msg, type = 'info') => {
    setMessage({ text: msg, type });
    setTimeout(() => setMessage(null), 5000);
  };

  const handleCreateChange = (e) => {
    const { name, value } = e.target;
    setCreateFormData(prev => ({ ...prev, [name]: value }));
  };

  const handleAcceptChange = (e) => {
    const { name, value } = e.target;
    setAcceptFormData(prev => ({ ...prev, [name]: value }));
  };

  // Load trade offers
  const loadTradeOffers = async () => {
    if (!signer || !account) return;

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.TradingPlatform, TRADING_PLATFORM_ABI, signer);
      
      // Load user's active offers
      const userOfferIds = await contract.getUserActiveOffers(account);
      const offers = [];
      
      for (const offerId of userOfferIds) {
        const offer = await contract.tradeOffers(offerId);
        const isValid = await contract.isOfferValid(offerId);
        offers.push({
          offerId: offerId.toString(),
          creator: offer.creator,
          stablecoinAmount: ethers.formatUnits(offer.stablecoinAmount, 6),
          createdAt: new Date(Number(offer.createdAt) * 1000).toLocaleString(),
          expiresAt: new Date(Number(offer.expiresAt) * 1000).toLocaleString(),
          isActive: offer.isActive && isValid
        });
      }
      
      setUserOffers(offers);
    } catch (error) {
      console.error('Error loading trade offers:', error);
    }
  };

  useEffect(() => {
    if (account) {
      loadTradeOffers();
    }
  }, [account]);

  // Create Trade Offer
  const handleCreateTradeOffer = async (e) => {
    e.preventDefault();
    setLoading(true);
    setMessage(null);

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.TradingPlatform, TRADING_PLATFORM_ABI, signer);
      
      // Parse comma-separated IDs and types
      const offerTokenIds = createFormData.offerTokenIds.split(',').map(id => id.trim()).filter(id => id);
      const offerTokenTypes = createFormData.offerTokenTypes.split(',').map(t => t.trim()).filter(t => t);
      const requestTokenIds = createFormData.requestTokenIds.split(',').map(id => id.trim()).filter(id => id);
      const requestTokenTypes = createFormData.requestTokenTypes.split(',').map(t => t.trim()).filter(t => t);
      
      if (offerTokenIds.length === 0 || requestTokenIds.length === 0) {
        showMessage('Please provide at least one offer and request token', 'error');
        return;
      }

      // Ensure arrays match
      if (offerTokenIds.length !== offerTokenTypes.length) {
        showMessage('Offer token IDs and types count must match', 'error');
        return;
      }

      if (requestTokenIds.length !== requestTokenTypes.length) {
        showMessage('Request token IDs and types count must match', 'error');
        return;
      }

      const stablecoinAmount = ethers.parseUnits(createFormData.stablecoinAmount || '0', 6);

      showMessage('Creating trade offer...', 'info');
      
      const tx = await contract.createTradeOffer(
        offerTokenIds,
        offerTokenTypes,
        requestTokenIds,
        requestTokenTypes,
        stablecoinAmount,
        createFormData.validityDays
      );
      
      const receipt = await tx.wait();
      showMessage(`Trade offer created successfully! TX: ${receipt.hash.slice(0, 20)}...`, 'success');
      
      setCreateFormData({
        offerTokenIds: '',
        offerTokenTypes: '',
        requestTokenIds: '',
        requestTokenTypes: '',
        stablecoinAmount: '',
        validityDays: '7'
      });
      loadTradeOffers();
    } catch (error) {
      console.error('Error creating trade offer:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  // Accept Trade Offer
  const handleAcceptTradeOffer = async () => {
    if (!acceptFormData.offerId) {
      showMessage('Please enter an offer ID', 'error');
      return;
    }

    setLoading(true);
    setMessage(null);

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.TradingPlatform, TRADING_PLATFORM_ABI, signer);
      
      const providedTokenIds = acceptFormData.providedTokenIds.split(',').map(id => id.trim()).filter(id => id);
      const providedTokenTypes = acceptFormData.providedTokenTypes.split(',').map(t => t.trim()).filter(t => t);

      showMessage('Accepting trade offer...', 'info');
      
      const tx = await contract.acceptTradeOffer(
        acceptFormData.offerId,
        providedTokenIds,
        providedTokenTypes
      );
      
      const receipt = await tx.wait();
      showMessage(`Trade offer accepted successfully! TX: ${receipt.hash.slice(0, 20)}...`, 'success');
      setAcceptFormData({ offerId: '', providedTokenIds: '', providedTokenTypes: '' });
      loadTradeOffers();
    } catch (error) {
      console.error('Error accepting trade offer:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  // Cancel Trade Offer
  const handleCancelTradeOffer = async () => {
    if (!cancelOfferId) {
      showMessage('Please enter an offer ID', 'error');
      return;
    }

    setLoading(true);
    setMessage(null);

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.TradingPlatform, TRADING_PLATFORM_ABI, signer);
      
      showMessage('Cancelling trade offer...', 'info');
      
      const tx = await contract.cancelTradeOffer(cancelOfferId);
      const receipt = await tx.wait();
      showMessage(`Trade offer cancelled successfully! TX: ${receipt.hash.slice(0, 20)}...`, 'success');
      setCancelOfferId('');
      loadTradeOffers();
    } catch (error) {
      console.error('Error cancelling trade offer:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="trading-platform-component">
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
          ➕ Create Offer
        </button>
        <button
          className={`component-tab ${activeTab === 'accept' ? 'active' : ''}`}
          onClick={() => setActiveTab('accept')}
        >
          ✅ Accept Offer
        </button>
        <button
          className={`component-tab ${activeTab === 'cancel' ? 'active' : ''}`}
          onClick={() => setActiveTab('cancel')}
        >
          ❌ Cancel Offer
        </button>
        <button
          className={`component-tab ${activeTab === 'myoffers' ? 'active' : ''}`}
          onClick={() => setActiveTab('myoffers')}
        >
          📋 My Offers
        </button>
      </div>

      <div className="component-content">
        {activeTab === 'create' && (
          <div className="panel">
            <h3>Create Trade Offer</h3>
            <form onSubmit={handleCreateTradeOffer}>
              <div className="form-group">
                <label>Offer Token IDs (comma-separated)</label>
                <input
                  type="text"
                  name="offerTokenIds"
                  value={createFormData.offerTokenIds}
                  onChange={handleCreateChange}
                  placeholder="1, 2, 3"
                  required
                />
              </div>

              <div className="form-group">
                <label>Offer Token Types (comma-separated, e.g., "GiftyCard,Voucher")</label>
                <input
                  type="text"
                  name="offerTokenTypes"
                  value={createFormData.offerTokenTypes}
                  onChange={handleCreateChange}
                  placeholder="GiftyCard,Voucher"
                  required
                />
              </div>

              <div className="form-group">
                <label>Request Token IDs (comma-separated)</label>
                <input
                  type="text"
                  name="requestTokenIds"
                  value={createFormData.requestTokenIds}
                  onChange={handleCreateChange}
                  placeholder="4, 5"
                  required
                />
              </div>

              <div className="form-group">
                <label>Request Token Types (comma-separated)</label>
                <input
                  type="text"
                  name="requestTokenTypes"
                  value={createFormData.requestTokenTypes}
                  onChange={handleCreateChange}
                  placeholder="GiftyCard,Voucher"
                  required
                />
              </div>

              <div className="form-row">
                <div className="form-group">
                  <label>Stablecoin Amount (USDC)</label>
                  <input
                    type="number"
                    name="stablecoinAmount"
                    value={createFormData.stablecoinAmount}
                    onChange={handleCreateChange}
                    placeholder="0.0"
                    step="0.01"
                    min="0"
                  />
                </div>

                <div className="form-group">
                  <label>Validity (Days)</label>
                  <input
                    type="number"
                    name="validityDays"
                    value={createFormData.validityDays}
                    onChange={handleCreateChange}
                    placeholder="7"
                    min="1"
                  />
                </div>
              </div>

              <button type="submit" className="submit-btn" disabled={loading}>
                {loading ? 'Creating...' : '🔄 Create Trade Offer'}
              </button>
            </form>
          </div>
        )}

        {activeTab === 'accept' && (
          <div className="panel">
            <h3>Accept Trade Offer</h3>
            <div className="form-group">
              <label>Offer ID</label>
              <input
                type="number"
                name="offerId"
                value={acceptFormData.offerId}
                onChange={handleAcceptChange}
                placeholder="Enter offer ID"
              />
            </div>

            <div className="form-group">
              <label>Provided Token IDs (comma-separated)</label>
              <input
                type="text"
                name="providedTokenIds"
                value={acceptFormData.providedTokenIds}
                onChange={handleAcceptChange}
                placeholder="10, 11"
              />
            </div>

            <div className="form-group">
              <label>Provided Token Types (comma-separated)</label>
              <input
                type="text"
                name="providedTokenTypes"
                value={acceptFormData.providedTokenTypes}
                onChange={handleAcceptChange}
                placeholder="GiftyCard,Voucher"
              />
            </div>

            <button className="submit-btn" onClick={handleAcceptTradeOffer} disabled={loading}>
              {loading ? 'Accepting...' : '✅ Accept Trade Offer'}
            </button>
          </div>
        )}

        {activeTab === 'cancel' && (
          <div className="panel">
            <h3>Cancel Trade Offer</h3>
            <div className="form-group">
              <label>Offer ID</label>
              <input
                type="number"
                value={cancelOfferId}
                onChange={(e) => setCancelOfferId(e.target.value)}
                placeholder="Enter offer ID to cancel"
              />
            </div>

            <button className="submit-btn" onClick={handleCancelTradeOffer} disabled={loading}>
              {loading ? 'Cancelling...' : '❌ Cancel Trade Offer'}
            </button>
          </div>
        )}

        {activeTab === 'myoffers' && (
          <div className="panel">
            <h3>My Trade Offers ({userOffers.length})</h3>
            {userOffers.length === 0 ? (
              <div className="empty-state">
                <p>No trade offers yet</p>
                <p className="hint">Create a trade offer to get started</p>
              </div>
            ) : (
              <div className="offers-list">
                {userOffers.map(offer => (
                  <div key={offer.offerId} className="offer-item">
                    <div className="offer-header">
                      <span className="offer-id">Offer #{offer.offerId}</span>
                      <span className={`offer-status ${offer.isActive ? 'active' : 'inactive'}`}>
                        {offer.isActive ? '✅ Active' : '❌ Inactive'}
                      </span>
                    </div>
                    <div className="offer-details">
                      <p><strong>Stablecoin Amount:</strong> {offer.stablecoinAmount} USDC</p>
                      <p><strong>Created:</strong> {offer.createdAt}</p>
                      <p><strong>Expires:</strong> {offer.expiresAt}</p>
                      <p><strong>Creator:</strong> {offer.creator.slice(0, 10)}...</p>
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

export default TradingPlatformComponent;
