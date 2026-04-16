import React, { useState, useEffect } from 'react';
import { ethers } from 'ethers';
import { CONTRACT_ADDRESSES, GIFTY_DEFI_ABI } from '../contracts';
import '../styles/DeFiComponent.css';

const DeFiComponent = ({ provider, signer, account }) => {
  const [loading, setLoading] = useState(false);
  const [message, setMessage] = useState(null);
  const [activeTab, setActiveTab] = useState('stake');

  // State for staking
  const [stakeFormData, setStakeFormData] = useState({
    tokenId: ''
  });

  // State for unstaking
  const [unstakeTokenId, setUnstakeTokenId] = useState('');

  // State for claiming rewards
  const [claimTokenId, setClaimTokenId] = useState('');

  // State for loan
  const [loanFormData, setLoanFormData] = useState({
    tokenId: '',
    amount: '',
    interestRate: '',
    duration: ''
  });

  // State for repaying loan
  const [repayTokenId, setRepayTokenId] = useState('');

  // State for stake and loan info
  const [stakeInfo, setStakeInfo] = useState(null);
  const [loanInfo, setLoanInfo] = useState(null);
  const [totalStaked, setTotalStaked] = useState(null);

  const showMessage = (msg, type = 'info') => {
    setMessage({ text: msg, type });
    setTimeout(() => setMessage(null), 5000);
  };

  const handleStakeChange = (e) => {
    const { name, value } = e.target;
    setStakeFormData(prev => ({ ...prev, [name]: value }));
  };

  const handleLoanChange = (e) => {
    const { name, value } = e.target;
    setLoanFormData(prev => ({ ...prev, [name]: value }));
  };

  // Load total staked
  const loadTotalStaked = async () => {
    if (!signer) return;

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.GiftyDeFi, GIFTY_DEFI_ABI, signer);
      const total = await contract.totalStaked();
      setTotalStaked(ethers.formatUnits(total, 6));
    } catch (error) {
      console.error('Error loading total staked:', error);
    }
  };

  useEffect(() => {
    if (account) {
      loadTotalStaked();
    }
  }, [account]);

  // Stake tokens
  const handleStake = async () => {
    if (!stakeFormData.tokenId) {
      showMessage('Please enter a token ID', 'error');
      return;
    }

    setLoading(true);
    setMessage(null);

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.GiftyDeFi, GIFTY_DEFI_ABI, signer);
      
      showMessage('Staking tokens...', 'info');
      
      const tx = await contract.stake(stakeFormData.tokenId);
      const receipt = await tx.wait();
      showMessage(`Tokens staked successfully! TX: ${receipt.hash.slice(0, 20)}...`, 'success');
      setStakeFormData({ tokenId: '' });
      loadTotalStaked();
    } catch (error) {
      console.error('Error staking:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  // Unstake tokens
  const handleUnstake = async () => {
    if (!unstakeTokenId) {
      showMessage('Please enter a token ID', 'error');
      return;
    }

    setLoading(true);
    setMessage(null);

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.GiftyDeFi, GIFTY_DEFI_ABI, signer);
      
      showMessage('Unstaking tokens...', 'info');
      
      const tx = await contract.unstake(unstakeTokenId);
      const receipt = await tx.wait();
      showMessage(`Tokens unstaked successfully! TX: ${receipt.hash.slice(0, 20)}...`, 'success');
      setUnstakeTokenId('');
      loadTotalStaked();
    } catch (error) {
      console.error('Error unstaking:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  // Claim rewards
  const handleClaimRewards = async () => {
    if (!claimTokenId) {
      showMessage('Please enter a token ID', 'error');
      return;
    }

    setLoading(true);
    setMessage(null);

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.GiftyDeFi, GIFTY_DEFI_ABI, signer);
      
      showMessage('Claiming rewards...', 'info');
      
      const tx = await contract.claimRewards(claimTokenId);
      const receipt = await tx.wait();
      showMessage(`Rewards claimed successfully! TX: ${receipt.hash.slice(0, 20)}...`, 'success');
      setClaimTokenId('');
    } catch (error) {
      console.error('Error claiming rewards:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  // Request loan
  const handleRequestLoan = async (e) => {
    e.preventDefault();
    setLoading(true);
    setMessage(null);

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.GiftyDeFi, GIFTY_DEFI_ABI, signer);
      
      const amount = ethers.parseUnits(loanFormData.amount, 6);
      const interestRate = loanFormData.interestRate;
      const duration = loanFormData.duration;

      showMessage('Requesting loan...', 'info');
      
      const tx = await contract.requestLoan(
        loanFormData.tokenId,
        amount,
        interestRate,
        duration
      );
      
      const receipt = await tx.wait();
      showMessage(`Loan requested successfully! TX: ${receipt.hash.slice(0, 20)}...`, 'success');
      setLoanFormData({ tokenId: '', amount: '', interestRate: '', duration: '' });
    } catch (error) {
      console.error('Error requesting loan:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  // Repay loan
  const handleRepayLoan = async () => {
    if (!repayTokenId) {
      showMessage('Please enter a token ID', 'error');
      return;
    }

    setLoading(true);
    setMessage(null);

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.GiftyDeFi, GIFTY_DEFI_ABI, signer);
      
      showMessage('Repaying loan...', 'info');
      
      const tx = await contract.repayLoan(repayTokenId);
      const receipt = await tx.wait();
      showMessage(`Loan repaid successfully! TX: ${receipt.hash.slice(0, 20)}...`, 'success');
      setRepayTokenId('');
    } catch (error) {
      console.error('Error repaying loan:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  // Check stake info
  const handleCheckStakeInfo = async (tokenId) => {
    setLoading(true);
    setMessage(null);

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.GiftyDeFi, GIFTY_DEFI_ABI, signer);
      const stake = await contract.stakes(tokenId);
      
      setStakeInfo({
        amount: ethers.formatUnits(stake.amount, 6),
        stakedAt: new Date(Number(stake.stakedAt) * 1000).toLocaleString(),
        rewards: ethers.formatUnits(stake.rewards, 6),
        isActive: stake.isActive
      });
      showMessage('Stake info retrieved', 'success');
    } catch (error) {
      console.error('Error getting stake info:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  // Check loan info
  const handleCheckLoanInfo = async (tokenId) => {
    setLoading(true);
    setMessage(null);

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.GiftyDeFi, GIFTY_DEFI_ABI, signer);
      const loan = await contract.loans(tokenId);
      const isDefault = await contract.checkDefault(tokenId);
      
      setLoanInfo({
        amount: ethers.formatUnits(loan.amount, 6),
        interestRate: loan.interestRate.toString(),
        duration: loan.duration.toString(),
        createdAt: new Date(Number(loan.createdAt) * 1000).toLocaleString(),
        repaid: loan.repaid,
        isDefault: isDefault
      });
      showMessage('Loan info retrieved', 'success');
    } catch (error) {
      console.error('Error getting loan info:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="defi-component">
      {message && (
        <div className={`message ${message.type}`}>
          {message.type === 'success' && '✅'}
          {message.type === 'error' && '❌'}
          {message.type === 'info' && 'ℹ️'}
          {' '}{message.text}
        </div>
      )}

      <div className="component-header">
        <h3>💰 DeFi Services</h3>
        {totalStaked && (
          <div className="total-staked">
            <strong>Total Staked:</strong> {totalStaked} USDC
          </div>
        )}
      </div>

      <div className="component-tabs">
        <button
          className={`component-tab ${activeTab === 'stake' ? 'active' : ''}`}
          onClick={() => setActiveTab('stake')}
        >
          📈 Stake
        </button>
        <button
          className={`component-tab ${activeTab === 'unstake' ? 'active' : ''}`}
          onClick={() => setActiveTab('unstake')}
        >
          📉 Unstake
        </button>
        <button
          className={`component-tab ${activeTab === 'rewards' ? 'active' : ''}`}
          onClick={() => setActiveTab('rewards')}
        >
          🎁 Rewards
        </button>
        <button
          className={`component-tab ${activeTab === 'loan' ? 'active' : ''}`}
          onClick={() => setActiveTab('loan')}
        >
          💸 Loan
        </button>
        <button
          className={`component-tab ${activeTab === 'repay' ? 'active' : ''}`}
          onClick={() => setActiveTab('repay')}
        >
          💳 Repay
        </button>
        <button
          className={`component-tab ${activeTab === 'info' ? 'active' : ''}`}
          onClick={() => setActiveTab('info')}
        >
          ℹ️ Info
        </button>
      </div>

      <div className="component-content">
        {activeTab === 'stake' && (
          <div className="panel">
            <h4>Stake Gift Card</h4>
            <p className="panel-description">Stake your gift card balance to earn rewards over time.</p>
            <div className="form-group">
              <label>Token ID</label>
              <input
                type="number"
                name="tokenId"
                value={stakeFormData.tokenId}
                onChange={handleStakeChange}
                placeholder="Enter token ID"
              />
            </div>
            <button className="submit-btn" onClick={handleStake} disabled={loading}>
              {loading ? 'Staking...' : '📈 Stake Token'}
            </button>
          </div>
        )}

        {activeTab === 'unstake' && (
          <div className="panel">
            <h4>Unstake Gift Card</h4>
            <p className="panel-description">Unstake your gift card and claim your rewards.</p>
            <div className="form-group">
              <label>Token ID</label>
              <input
                type="number"
                value={unstakeTokenId}
                onChange={(e) => setUnstakeTokenId(e.target.value)}
                placeholder="Enter token ID"
              />
            </div>
            <button className="submit-btn" onClick={handleUnstake} disabled={loading}>
              {loading ? 'Unstaking...' : '📉 Unstake Token'}
            </button>
          </div>
        )}

        {activeTab === 'rewards' && (
          <div className="panel">
            <h4>Claim Rewards</h4>
            <p className="panel-description">Claim your staking rewards without unstaking.</p>
            <div className="form-group">
              <label>Token ID</label>
              <input
                type="number"
                value={claimTokenId}
                onChange={(e) => setClaimTokenId(e.target.value)}
                placeholder="Enter token ID"
              />
            </div>
            <button className="submit-btn" onClick={handleClaimRewards} disabled={loading}>
              {loading ? 'Claiming...' : '🎁 Claim Rewards'}
            </button>
          </div>
        )}

        {activeTab === 'loan' && (
          <div className="panel">
            <h4>Request Loan</h4>
            <p className="panel-description">Request a collateralized loan using your gift card.</p>
            <form onSubmit={handleRequestLoan}>
              <div className="form-group">
                <label>Token ID (Collateral)</label>
                <input
                  type="number"
                  name="tokenId"
                  value={loanFormData.tokenId}
                  onChange={handleLoanChange}
                  placeholder="Enter token ID"
                  required
                />
              </div>

              <div className="form-row">
                <div className="form-group">
                  <label>Loan Amount (USDC)</label>
                  <input
                    type="number"
                    name="amount"
                    value={loanFormData.amount}
                    onChange={handleLoanChange}
                    placeholder="0.0"
                    step="0.01"
                    min="0"
                    required
                  />
                </div>

                <div className="form-group">
                  <label>Interest Rate (%)</label>
                  <input
                    type="number"
                    name="interestRate"
                    value={loanFormData.interestRate}
                    onChange={handleLoanChange}
                    placeholder="5"
                    step="0.1"
                    min="0"
                    required
                  />
                </div>
              </div>

              <div className="form-group">
                <label>Duration (Days)</label>
                <input
                  type="number"
                  name="duration"
                  value={loanFormData.duration}
                  onChange={handleLoanChange}
                  placeholder="30"
                  min="1"
                  required
                />
              </div>

              <button type="submit" className="submit-btn" disabled={loading}>
                {loading ? 'Requesting...' : '💸 Request Loan'}
              </button>
            </form>
          </div>
        )}

        {activeTab === 'repay' && (
          <div className="panel">
            <h4>Repay Loan</h4>
            <p className="panel-description">Repay your active loan to release collateral.</p>
            <div className="form-group">
              <label>Token ID</label>
              <input
                type="number"
                value={repayTokenId}
                onChange={(e) => setRepayTokenId(e.target.value)}
                placeholder="Enter token ID"
              />
            </div>
            <button className="submit-btn" onClick={handleRepayLoan} disabled={loading}>
              {loading ? 'Repaying...' : '💳 Repay Loan'}
            </button>
          </div>
        )}

        {activeTab === 'info' && (
          <div className="panel">
            <h4>Check Staking & Loan Info</h4>
            <p className="panel-description">View your staking position or loan details.</p>
            
            <div className="info-section">
              <h5>Staking Information</h5>
              <div className="form-group">
                <label>Token ID</label>
                <input
                  type="number"
                  placeholder="Enter token ID"
                  onBlur={(e) => {
                    if (e.target.value) handleCheckStakeInfo(e.target.value);
                  }}
                />
              </div>
              <button className="submit-btn" onClick={() => handleCheckStakeInfo(stakeFormData.tokenId || prompt('Token ID:'))} disabled={loading}>
                {loading ? 'Loading...' : 'Get Stake Info'}
              </button>
              
              {stakeInfo && (
                <div className="info-result">
                  <p><strong>Amount:</strong> {stakeInfo.amount} USDC</p>
                  <p><strong>Staked At:</strong> {stakeInfo.stakedAt}</p>
                  <p><strong>Rewards:</strong> {stakeInfo.rewards} USDC</p>
                  <p><strong>Active:</strong> {stakeInfo.isActive ? 'Yes ✅' : 'No ❌'}</p>
                </div>
              )}
            </div>

            <div className="info-section">
              <h5>Loan Information</h5>
              <div className="form-group">
                <label>Token ID</label>
                <input
                  type="number"
                  placeholder="Enter token ID"
                  onBlur={(e) => {
                    if (e.target.value) handleCheckLoanInfo(e.target.value);
                  }}
                />
              </div>
              <button className="submit-btn" onClick={() => handleCheckLoanInfo(repayTokenId || prompt('Token ID:'))} disabled={loading}>
                {loading ? 'Loading...' : 'Get Loan Info'}
              </button>
              
              {loanInfo && (
                <div className="info-result">
                  <p><strong>Amount:</strong> {loanInfo.amount} USDC</p>
                  <p><strong>Interest Rate:</strong> {loanInfo.interestRate}%</p>
                  <p><strong>Duration:</strong> {loanInfo.duration} days</p>
                  <p><strong>Created:</strong> {loanInfo.createdAt}</p>
                  <p><strong>Repaid:</strong> {loanInfo.repaid ? 'Yes ✅' : 'No ❌'}</p>
                  <p><strong>Default:</strong> {loanInfo.isDefault ? 'Yes ❌' : 'No ✅'}</p>
                </div>
              )}
            </div>
          </div>
        )}
      </div>
    </div>
  );
};

export default DeFiComponent;
