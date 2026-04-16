import React, { useState, useEffect } from 'react';
import { ethers } from 'ethers';
import { CONTRACT_ADDRESSES, VOUCHER_NFT_ABI, USDC_ABI } from '../contracts';
import '../styles/VoucherNFTComponent.css';

const VoucherNFTComponent = ({ provider, signer, account }) => {
  const [loading, setLoading] = useState(false);
  const [message, setMessage] = useState(null);
  const [activeTab, setActiveTab] = useState('create');

  // State for creating voucher
  const [createFormData, setCreateFormData] = useState({
    nomeTitular: '',
    genero: 'M',
    valorFiat: '',
    moeda: 'USD',
    descricao: '',
    observacao: '',
    diasValidade: '365',
    initialBalance: '',
    uri: ''
  });

  // State for redeeming
  const [redeemFormData, setRedeemFormData] = useState({
    tokenId: '',
    merchant: account
  });

  // State for loading balance
  const [loadFormData, setLoadFormData] = useState({
    tokenId: '',
    amount: ''
  });

  // State for balance check
  const [balanceTokenId, setBalanceTokenId] = useState('');
  const [balanceResult, setBalanceResult] = useState(null);
  const [voucherInfo, setVoucherInfo] = useState(null);

  // State for user's vouchers
  const [userVouchers, setUserVouchers] = useState([]);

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

  const handleLoadChange = (e) => {
    const { name, value } = e.target;
    setLoadFormData(prev => ({ ...prev, [name]: value }));
  };

  // Load user's vouchers
  const loadUserVouchers = async () => {
    if (!signer || !account) return;

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.VoucherNFT, VOUCHER_NFT_ABI, signer);
      const voucherCount = await contract.balanceOf(account);
      
      const vouchers = [];
      for (let i = 0; i < voucherCount; i++) {
        const tokenId = await contract.tokenOfOwnerByIndex(account, i);
        const info = await contract.obterInformacoesVoucher(tokenId);
        const balance = await contract.obterSaldo(tokenId);
        const isExpired = await contract.estaExpirado(tokenId);
        const canRedeem = await contract.podeSerResgatado(tokenId);
        const uri = await contract.tokenURI(tokenId);
        
        vouchers.push({
          tokenId: tokenId.toString(),
          nomeTitular: info.nomeTitular,
          genero: info.genero,
          valorFiat: ethers.formatUnits(info.valorFiat, 6),
          moeda: info.moeda,
          descricao: info.descricao,
          observacao: info.observacao,
          diasValidade: info.diasValidade.toString(),
          createdAt: new Date(Number(info.createdAt) * 1000).toLocaleDateString(),
          expirado: info.expirado,
          balance: ethers.formatUnits(balance, 6),
          isExpired,
          canRedeem,
          uri
        });
      }
      
      setUserVouchers(vouchers);
    } catch (error) {
      console.error('Error loading user vouchers:', error);
      showMessage('Error loading vouchers. Make sure contract addresses are configured.', 'error');
    }
  };

  useEffect(() => {
    if (account) {
      loadUserVouchers();
    }
  }, [account]);

  // Create Voucher
  const handleCreateVoucher = async (e) => {
    e.preventDefault();
    setLoading(true);
    setMessage(null);

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.VoucherNFT, VOUCHER_NFT_ABI, signer);
      
      const valorFiat = ethers.parseUnits(createFormData.valorFiat, 6);
      const initialBalance = ethers.parseUnits(createFormData.initialBalance, 6);
      
      showMessage('Approving USDC transfer...', 'info');
      
      const usdcContract = new ethers.Contract(CONTRACT_ADDRESSES.USDC, USDC_ABI, signer);
      const allowance = await usdcContract.allowance(account, CONTRACT_ADDRESSES.VoucherNFT);
      
      if (allowance < initialBalance) {
        const approveTx = await usdcContract.approve(CONTRACT_ADDRESSES.VoucherNFT, initialBalance);
        await approveTx.wait();
      }

      showMessage('Creating voucher...', 'info');
      
      const tx = await contract.criarVoucher(
        createFormData.nomeTitular,
        createFormData.genero,
        valorFiat,
        createFormData.moeda,
        createFormData.descricao,
        createFormData.observacao,
        createFormData.diasValidade,
        initialBalance,
        createFormData.uri || `Voucher-${Date.now()}`
      );
      
      const receipt = await tx.wait();
      showMessage(`Voucher created successfully! TX: ${receipt.hash.slice(0, 20)}...`, 'success');
      
      setCreateFormData({
        nomeTitular: '',
        genero: 'M',
        valorFiat: '',
        moeda: 'USD',
        descricao: '',
        observacao: '',
        diasValidade: '365',
        initialBalance: '',
        uri: ''
      });
      loadUserVouchers();
    } catch (error) {
      console.error('Error creating voucher:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  // Redeem Voucher
  const handleRedeem = async () => {
    if (!redeemFormData.tokenId) {
      showMessage('Please enter a token ID', 'error');
      return;
    }

    setLoading(true);
    setMessage(null);

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.VoucherNFT, VOUCHER_NFT_ABI, signer);
      
      const tx = await contract.resgatarVoucher(
        redeemFormData.tokenId,
        redeemFormData.merchant
      );
      
      const receipt = await tx.wait();
      showMessage(`Voucher redeemed successfully! TX: ${receipt.hash.slice(0, 20)}...`, 'success');
      setRedeemFormData({ tokenId: '', merchant: account });
      loadUserVouchers();
    } catch (error) {
      console.error('Error redeeming voucher:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  // Load Balance
  const handleLoadBalance = async () => {
    if (!loadFormData.tokenId || !loadFormData.amount) {
      showMessage('Please fill in all fields', 'error');
      return;
    }

    setLoading(true);
    setMessage(null);

    try {
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.VoucherNFT, VOUCHER_NFT_ABI, signer);
      const amount = ethers.parseUnits(loadFormData.amount, 6);
      
      showMessage('Approving USDC transfer...', 'info');
      
      const usdcContract = new ethers.Contract(CONTRACT_ADDRESSES.USDC, USDC_ABI, signer);
      const approveTx = await usdcContract.approve(CONTRACT_ADDRESSES.VoucherNFT, amount);
      await approveTx.wait();

      showMessage('Loading balance...', 'info');
      
      const tx = await contract.carregarSaldo(loadFormData.tokenId, amount);
      const receipt = await tx.wait();
      showMessage(`Balance loaded successfully! TX: ${receipt.hash.slice(0, 20)}...`, 'success');
      setLoadFormData({ tokenId: '', amount: '' });
      loadUserVouchers();
    } catch (error) {
      console.error('Error loading balance:', error);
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
      const contract = new ethers.Contract(CONTRACT_ADDRESSES.VoucherNFT, VOUCHER_NFT_ABI, signer);
      const balance = await contract.obterSaldo(balanceTokenId);
      const info = await contract.obterInformacoesVoucher(balanceTokenId);
      const isExpired = await contract.estaExpirado(balanceTokenId);
      const canRedeem = await contract.podeSerResgatado(balanceTokenId);
      
      setBalanceResult(ethers.formatUnits(balance, 6));
      setVoucherInfo({
        nomeTitular: info.nomeTitular,
        valorFiat: ethers.formatUnits(info.valorFiat, 6),
        moeda: info.moeda,
        isExpired,
        canRedeem
      });
      showMessage('Information retrieved', 'success');
    } catch (error) {
      console.error('Error checking balance:', error);
      showMessage(`Error: ${error.reason || error.message}`, 'error');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="voucher-nft-component">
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
          className={`component-tab ${activeTab === 'load' ? 'active' : ''}`}
          onClick={() => setActiveTab('load')}
        >
          💳 Load Balance
        </button>
        <button
          className={`component-tab ${activeTab === 'balance' ? 'active' : ''}`}
          onClick={() => setActiveTab('balance')}
        >
          💰 Check Info
        </button>
        <button
          className={`component-tab ${activeTab === 'myvouchers' ? 'active' : ''}`}
          onClick={() => setActiveTab('myvouchers')}
        >
          🎫 My Vouchers
        </button>
      </div>

      <div className="component-content">
        {activeTab === 'create' && (
          <div className="panel">
            <h3>Create New Voucher</h3>
            <form onSubmit={handleCreateVoucher}>
              <div className="form-row">
                <div className="form-group">
                  <label>Holder Name</label>
                  <input
                    type="text"
                    name="nomeTitular"
                    value={createFormData.nomeTitular}
                    onChange={handleCreateChange}
                    placeholder="John Doe"
                    required
                  />
                </div>

                <div className="form-group">
                  <label>Gender</label>
                  <select
                    name="genero"
                    value={createFormData.genero}
                    onChange={handleCreateChange}
                  >
                    <option value="M">Male</option>
                    <option value="F">Female</option>
                    <option value="O">Other</option>
                  </select>
                </div>
              </div>

              <div className="form-row">
                <div className="form-group">
                  <label>Fiat Value</label>
                  <input
                    type="number"
                    name="valorFiat"
                    value={createFormData.valorFiat}
                    onChange={handleCreateChange}
                    placeholder="100.0"
                    step="0.01"
                    min="0"
                    required
                  />
                </div>

                <div className="form-group">
                  <label>Currency</label>
                  <select
                    name="moeda"
                    value={createFormData.moeda}
                    onChange={handleCreateChange}
                  >
                    <option value="USD">USD</option>
                    <option value="EUR">EUR</option>
                    <option value="BRL">BRL</option>
                    <option value="GBP">GBP</option>
                  </select>
                </div>
              </div>

              <div className="form-group">
                <label>Description</label>
                <textarea
                  name="descricao"
                  value={createFormData.descricao}
                  onChange={handleCreateChange}
                  placeholder="Voucher description..."
                  rows="2"
                />
              </div>

              <div className="form-group">
                <label>Notes</label>
                <input
                  type="text"
                  name="observacao"
                  value={createFormData.observacao}
                  onChange={handleCreateChange}
                  placeholder="Additional notes..."
                />
              </div>

              <div className="form-row">
                <div className="form-group">
                  <label>Validity (Days)</label>
                  <input
                    type="number"
                    name="diasValidade"
                    value={createFormData.diasValidade}
                    onChange={handleCreateChange}
                    placeholder="365"
                    min="1"
                  />
                </div>

                <div className="form-group">
                  <label>Initial Balance (USDC)</label>
                  <input
                    type="number"
                    name="initialBalance"
                    value={createFormData.initialBalance}
                    onChange={handleCreateChange}
                    placeholder="0.0"
                    step="0.01"
                    min="0"
                  />
                </div>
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
                {loading ? 'Creating...' : '🎫 Create Voucher'}
              </button>
            </form>
          </div>
        )}

        {activeTab === 'redeem' && (
          <div className="panel">
            <h3>Redeem Voucher</h3>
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
              {loading ? 'Redeeming...' : '💱 Redeem Voucher'}
            </button>
          </div>
        )}

        {activeTab === 'load' && (
          <div className="panel">
            <h3>Load Voucher Balance</h3>
            <div className="form-group">
              <label>Token ID</label>
              <input
                type="number"
                name="tokenId"
                value={loadFormData.tokenId}
                onChange={handleLoadChange}
                placeholder="Enter token ID"
              />
            </div>

            <div className="form-group">
              <label>Amount (USDC)</label>
              <input
                type="number"
                name="amount"
                value={loadFormData.amount}
                onChange={handleLoadChange}
                placeholder="0.0"
                step="0.01"
                min="0"
              />
            </div>

            <button className="submit-btn" onClick={handleLoadBalance} disabled={loading}>
              {loading ? 'Loading...' : '💳 Load Balance'}
            </button>
          </div>
        )}

        {activeTab === 'balance' && (
          <div className="panel">
            <h3>Check Voucher Information</h3>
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
              {loading ? 'Checking...' : '💰 Get Information'}
            </button>

            {balanceResult !== null && voucherInfo && (
              <div className="info-result">
                <h4>Voucher Information</h4>
                <div className="info-grid">
                  <p><strong>Balance:</strong> {balanceResult} USDC</p>
                  <p><strong>Holder:</strong> {voucherInfo.nomeTitular}</p>
                  <p><strong>Fiat Value:</strong> {voucherInfo.valorFiat} {voucherInfo.moeda}</p>
                  <p><strong>Expired:</strong> {voucherInfo.isExpired ? 'Yes ❌' : 'No ✅'}</p>
                  <p><strong>Can Redeem:</strong> {voucherInfo.canRedeem ? 'Yes ✅' : 'No ❌'}</p>
                </div>
              </div>
            )}
          </div>
        )}

        {activeTab === 'myvouchers' && (
          <div className="panel">
            <h3>My Vouchers ({userVouchers.length})</h3>
            {userVouchers.length === 0 ? (
              <div className="empty-state">
                <p>No vouchers yet</p>
                <p className="hint">Create a voucher to get started</p>
              </div>
            ) : (
              <div className="vouchers-grid">
                {userVouchers.map(voucher => (
                  <div key={voucher.tokenId} className="voucher-item">
                    <div className="voucher-header">
                      <span className="voucher-id">Voucher #{voucher.tokenId}</span>
                      <span className={`voucher-status ${voucher.canRedeem ? 'active' : 'inactive'}`}>
                        {voucher.canRedeem ? '✅ Valid' : '❌ Invalid'}
                      </span>
                    </div>
                    <div className="voucher-details">
                      <p><strong>Holder:</strong> {voucher.nomeTitular}</p>
                      <p><strong>Balance:</strong> {voucher.balance} USDC</p>
                      <p><strong>Fiat Value:</strong> {voucher.valorFiat} {voucher.moeda}</p>
                      <p><strong>Created:</strong> {voucher.createdAt}</p>
                      <p><strong>Expired:</strong> {voucher.isExpired ? 'Yes ❌' : 'No ✅'}</p>
                      {voucher.descricao && <p><strong>Description:</strong> {voucher.descricao}</p>}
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

export default VoucherNFTComponent;
