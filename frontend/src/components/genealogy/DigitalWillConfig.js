import React, { useState } from 'react';
import '../../styles/GenealogyComponent.css';

const DigitalWillConfig = ({ account, onCreateWill, onTriggerWill, wills }) => {
  const [activeTab, setActiveTab] = useState('create');
  const [formData, setFormData] = useState({
    tokenId: '',
    beneficiaries: [{ address: '', share: '' }],
    inactivityPeriod: '365',
    identityCommitments: []
  });
  const [loading, setLoading] = useState(false);
  const [message, setMessage] = useState(null);

  const showMessage = (msg, type = 'info') => {
    setMessage({ text: msg, type });
    setTimeout(() => setMessage(null), 5000);
  };

  const handleBeneficiaryChange = (index, field, value) => {
    const newBeneficiaries = [...formData.beneficiaries];
    newBeneficiaries[index] = { ...newBeneficiaries[index], [field]: value };
    setFormData(prev => ({ ...prev, beneficiaries: newBeneficiaries }));
  };

  const addBeneficiary = () => {
    if (formData.beneficiaries.length >= 5) {
      showMessage('Maximum 5 beneficiaries allowed', 'error');
      return;
    }
    setFormData(prev => ({
      ...prev,
      beneficiaries: [...prev.beneficiaries, { address: '', share: '' }]
    }));
  };

  const removeBeneficiary = (index) => {
    if (formData.beneficiaries.length <= 1) {
      showMessage('At least 1 beneficiary required', 'error');
      return;
    }
    setFormData(prev => ({
      ...prev,
      beneficiaries: prev.beneficiaries.filter((_, i) => i !== index)
    }));
  };

  const validateShares = () => {
    const totalShares = formData.beneficiaries.reduce((sum, b) => {
      const share = parseFloat(b.share) || 0;
      return sum + share;
    }, 0);
    return Math.abs(totalShares - 100) < 0.01;
  };

  const handleCreateWill = async (e) => {
    e.preventDefault();
    setLoading(true);
    setMessage(null);

    if (!validateShares()) {
      showMessage('Shares must sum to 100%', 'error');
      setLoading(false);
      return;
    }

    try {
      const beneficiaryAddresses = formData.beneficiaries.map(b => b.address);
      const sharePercentages = formData.beneficiaries.map(b => 
        Math.round((parseFloat(b.share) / 100) * 10000)
      );

      await onCreateWill(
        formData.tokenId,
        beneficiaryAddresses,
        sharePercentages,
        formData.identityCommitments
      );

      showMessage('Digital will created successfully!', 'success');
      setFormData({
        tokenId: '',
        beneficiaries: [{ address: '', share: '' }],
        inactivityPeriod: '365',
        identityCommitments: []
      });
    } catch (error) {
      console.error('Error creating will:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  const handleTriggerWill = async (tokenId) => {
    setLoading(true);
    setMessage(null);

    try {
      await onTriggerWill(tokenId);
      showMessage('Will triggered successfully!', 'success');
    } catch (error) {
      console.error('Error triggering will:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="digital-will-config">
      {message && (
        <div className={`message ${message.type}`}>
          {message.type === 'success' && '✅'}
          {message.type === 'error' && '❌'}
          {message.type === 'info' && 'ℹ️'}
          {' '}{message.text}
        </div>
      )}

      <div className="will-tabs">
        <button
          className={`will-tab ${activeTab === 'create' ? 'active' : ''}`}
          onClick={() => setActiveTab('create')}
        >
          ➕ Create Will
        </button>
        <button
          className={`will-tab ${activeTab === 'mywills' ? 'active' : ''}`}
          onClick={() => setActiveTab('mywills')}
        >
          📋 My Wills
        </button>
      </div>

      <div className="will-content">
        {activeTab === 'create' && (
          <div className="will-form">
            <h3>Create Digital Will</h3>
            <p className="form-description">
              Configure inheritance for your NFT. Beneficiaries will receive the NFT after 
              the inactivity period or upon oracle verification.
            </p>

            <form onSubmit={handleCreateWill}>
              <div className="form-group">
                <label>Token ID</label>
                <input
                  type="number"
                  value={formData.tokenId}
                  onChange={(e) => setFormData(prev => ({ ...prev, tokenId: e.target.value }))}
                  placeholder="Enter NFT token ID"
                  required
                />
              </div>

              <div className="form-group">
                <label>Beneficiaries</label>
                {formData.beneficiaries.map((beneficiary, index) => (
                  <div key={index} className="beneficiary-row">
                    <input
                      type="text"
                      value={beneficiary.address}
                      onChange={(e) => handleBeneficiaryChange(index, 'address', e.target.value)}
                      placeholder="Beneficiary address (0x...)"
                      required
                    />
                    <input
                      type="number"
                      value={beneficiary.share}
                      onChange={(e) => handleBeneficiaryChange(index, 'share', e.target.value)}
                      placeholder="Share %"
                      min="0"
                      max="100"
                      step="0.01"
                      required
                    />
                    <button
                      type="button"
                      className="remove-btn"
                      onClick={() => removeBeneficiary(index)}
                    >
                      ✕
                    </button>
                  </div>
                ))}
                <button type="button" className="add-btn" onClick={addBeneficiary}>
                  + Add Beneficiary
                </button>
              </div>

              <div className="form-group">
                <label>Inactivity Period (Days)</label>
                <input
                  type="number"
                  value={formData.inactivityPeriod}
                  onChange={(e) => setFormData(prev => ({ ...prev, inactivityPeriod: e.target.value }))}
                  placeholder="365"
                  min="30"
                />
              </div>

              <button type="submit" className="submit-btn" disabled={loading}>
                {loading ? 'Creating...' : '📜 Create Digital Will'}
              </button>
            </form>
          </div>
        )}

        {activeTab === 'mywills' && (
          <div className="wills-list">
            <h3>My Digital Wills</h3>
            {wills && wills.length > 0 ? (
              <div className="wills-grid">
                {wills.map(will => (
                  <div key={will.tokenId} className="will-item">
                    <div className="will-header">
                      <span className="will-token">Token #{will.tokenId}</span>
                      <span className={`will-status ${will.status?.toLowerCase()}`}>
                        {will.status}
                      </span>
                    </div>
                    <div className="will-details">
                      <p><strong>Created:</strong> {new Date(will.createdAt * 1000).toLocaleDateString()}</p>
                      <p><strong>Beneficiaries:</strong> {will.beneficiaries?.length || 0}</p>
                      <p><strong>Total Share:</strong> {will.totalShare / 100}%</p>
                      {will.triggeredBy && (
                        <p><strong>Triggered By:</strong> {will.triggeredBy}</p>
                      )}
                    </div>
                    {will.status === 'ACTIVE' && (
                      <button
                        className="trigger-btn"
                        onClick={() => handleTriggerWill(will.tokenId)}
                        disabled={loading}
                      >
                        ⚡ Trigger Will
                      </button>
                    )}
                  </div>
                ))}
              </div>
            ) : (
              <div className="empty-state">
                <p>No digital wills created</p>
                <p className="hint">Create a will to ensure your NFTs are inherited</p>
              </div>
            )}
          </div>
        )}
      </div>
    </div>
  );
};

export default DigitalWillConfig;
