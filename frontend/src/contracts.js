// Contract ABIs and Configuration for GiftyCard Ecosystem
// Update CONTRACT_ADDRESSES after deploying contracts to your network

export const CONTRACT_ADDRESSES = {
  // TODO: Update these addresses after deployment
  GiftyCard: '0x0000000000000000000000000000000000000000',
  VoucherNFT: '0x0000000000000000000000000000000000000000',
  TradingPlatform: '0x0000000000000000000000000000000000000000',
  GiftyDeFi: '0x0000000000000000000000000000000000000000',
  GiftyCashback: '0x0000000000000000000000000000000000000000',
  GiftyZK: '0x0000000000000000000000000000000000000000',
  SuperGiftCard: '0x0000000000000000000000000000000000000000',
  VoucherManager: '0x0000000000000000000000000000000000000000',
  ERC6551Registry: '0x0000000000000000000000000000000000000000',
  USDC: '0x0000000000000000000000000000000000000000', // Stablecoin address
};

// GiftyCard ABI
export const GIFTY_CARD_ABI = [
  'function createGiftCard(address to, uint256 initialBalance, string memory uri) external returns (uint256)',
  'function redeem(uint256 tokenId, uint256 amount, address merchant) external',
  'function getBalance(uint256 tokenId) external view returns (uint256)',
  'function gerarTroco(uint256 tokenId, uint256 valor) external returns (uint256)',
  'function ownerOf(uint256 tokenId) external view returns (address)',
  'function tokenOfOwnerByIndex(address owner, uint256 index) external view returns (uint256)',
  'function balanceOf(address owner) external view returns (uint256)',
  'function tokenURI(uint256 tokenId) external view returns (string memory)',
  'function giftCardOwner(uint256 tokenId) external view returns (address)',
  'function getGiftCardInfo(uint256 tokenId) external view returns (address owner, uint256 createdAt, bool isActive, string memory uri)',
  'event GiftCardCreated(uint256 indexed tokenId, address indexed recipient, uint256 initialBalance)',
  'event GiftCardRedeemed(uint256 indexed tokenId, address indexed merchant, uint256 amount)',
];

// VoucherNFT ABI
export const VOUCHER_NFT_ABI = [
  'function criarVoucher(string memory nomeTitular, string memory genero, uint256 valorFiat, string memory moeda, string memory descricao, string memory observacao, uint256 diasValidade, uint256 initialBalance, string memory uri) external returns (uint256)',
  'function carregarSaldo(uint256 tokenId, uint256 amount) external',
  'function resgatarVoucher(uint256 tokenId, address merchant) external',
  'function obterSaldo(uint256 tokenId) external view returns (uint256)',
  'function estaExpirado(uint256 tokenId) external view returns (bool)',
  'function podeSerResgatado(uint256 tokenId) external view returns (bool)',
  'function obterInformacoesVoucher(uint256 tokenId) external view returns (string memory nomeTitular, string memory genero, uint256 valorFiat, string memory moeda, string memory descricao, string memory observacao, uint256 diasValidade, uint256 createdAt, bool expirado)',
  'function ownerOf(uint256 tokenId) external view returns (address)',
  'function tokenOfOwnerByIndex(address owner, uint256 index) external view returns (uint256)',
  'function balanceOf(address owner) external view returns (uint256)',
  'function tokenURI(uint256 tokenId) external view returns (string memory)',
  'event VoucherCriado(uint256 indexed tokenId, string nomeTitular, uint256 valorFiat)',
  'event VoucherResgatado(uint256 indexed tokenId, address indexed merchant)',
];

// TradingPlatform ABI
export const TRADING_PLATFORM_ABI = [
  'function createTradeOffer(uint256[] memory offerTokenIds, string[] memory offerTokenTypes, uint256[] memory requestTokenIds, string[] memory requestTokenTypes, uint256 stablecoinAmount, uint256 validityDays) external returns (uint256)',
  'function acceptTradeOffer(uint256 offerId, uint256[] memory providedTokenIds, string[] memory providedTokenTypes) external',
  'function cancelTradeOffer(uint256 offerId) external',
  'function updateTradingFee(uint256 newFee) external',
  'function withdrawFees(uint256 amount) external',
  'function isOfferValid(uint256 offerId) external view returns (bool)',
  'function getUserActiveOffers(address user) external view returns (uint256[] memory)',
  'function tradeOffers(uint256) external view returns (address creator, uint256 stablecoinAmount, uint256 createdAt, uint256 expiresAt, bool isActive)',
  'event TradeOfferCreated(uint256 indexed offerId, address indexed creator)',
  'event TradeOfferAccepted(uint256 indexed offerId, address indexed acceptor)',
  'event TradeOfferCancelled(uint256 indexed offerId, address indexed creator)',
];

// GiftyDeFi ABI
export const GIFTY_DEFI_ABI = [
  'function stake(uint256 tokenId) external',
  'function unstake(uint256 tokenId) external',
  'function claimRewards(uint256 tokenId) external',
  'function requestLoan(uint256 tokenId, uint256 amount, uint256 interestRate, uint256 duration) external',
  'function repayLoan(uint256 tokenId) external',
  'function checkDefault(uint256 tokenId) external view returns (bool)',
  'function updateDailyYield(uint256 newYield) external',
  'function updateAdminFee(uint256 newFee) external',
  'function stakes(uint256) external view returns (uint256 amount, uint256 stakedAt, uint256 rewards, bool isActive)',
  'function loans(uint256) external view returns (uint256 amount, uint256 interestRate, uint256 duration, uint256 createdAt, bool repaid, bool isDefault)',
  'function totalStaked() external view returns (uint256)',
  'event TokensStaked(uint256 indexed tokenId, uint256 amount)',
  'event TokensUnstaked(uint256 indexed tokenId, uint256 amount, uint256 rewards)',
  'event LoanCreated(uint256 indexed tokenId, uint256 amount, uint256 interestRate)',
  'event LoanRepaid(uint256 indexed tokenId, uint256 amount)',
];

// GiftyCashback ABI
export const GIFTY_CASHBACK_ABI = [
  'function registerCashback(uint256 tokenId, uint256 amount, address merchant) external',
  'function redeemCashback(uint256 amount) external',
  'function updateBaseCashbackRate(uint256 newRate) external',
  'function updatePartnerRate(address partner, uint256 newRate) external',
  'function updateMaxCashback(uint256 newMax) external',
  'function getUserCashbackBalance(address user) external view returns (uint256)',
  'function getCardCashbackBalance(uint256 tokenId) external view returns (uint256)',
  'function userTiers(address) external view returns (uint8)',
  'function userLoyaltyPoints(address) external view returns (uint256)',
  'event CashbackRegistered(uint256 indexed tokenId, uint256 amount)',
  'event CashbackRedeemed(address indexed user, uint256 amount)',
];

// GiftyZK ABI
export const GIFTY_ZK_ABI = [
  'function redeemWithProof(uint256 tokenId, uint256 amount, address merchant, uint256[2] memory a, uint256[2][2] memory b, uint256[2] memory c, uint256[1] memory input, uint256 nullifier) external',
  'function getZkInputs(uint256 tokenId, uint256 amount) external view returns (uint256[] memory)',
  'function generateNullifier(uint256 tokenId, uint256 amount) external view returns (uint256)',
  'function updateZKVerifier(address newVerifier) external',
  'function updatePrivacyFee(uint256 newFee) external',
  'function updateMinRedeemAmount(uint256 newMin) external',
];

// SuperGiftCard ABI
export const SUPER_GIFT_CARD_ABI = [
  'function createSuperGiftCard(address to, uint256 initialBalance, string memory uri) external returns (uint256)',
  'function enableDeFi(uint256 tokenId) external',
  'function enableCashback(uint256 tokenId) external',
  'function enableZK(uint256 tokenId) external',
  'function redeemWithPrivacy(uint256 tokenId, uint256 amount, address merchant) external',
  'function registerCashback(uint256 tokenId, uint256 amount, address merchant) external',
  'function generateChange(uint256 tokenId, uint256 valor) external returns (uint256)',
  'function stake(uint256 tokenId) external',
  'function requestLoan(uint256 tokenId, uint256 amount, uint256 interestRate, uint256 duration) external',
];

// VoucherManager ABI
export const VOUCHER_MANAGER_ABI = [
  'function createBulkVouchers(string[] memory nomeTitular, string[] memory genero, uint256[] memory valorFiat, string[] memory moeda, string[] memory descricao, string[] memory observacao, uint256[] memory diasValidade, uint256[] memory initialBalance, string[] memory uri) external',
  'function registerCategory(string memory categoria) external',
  'function authorizeMerchant(address merchant) external',
  'function deauthorizeMerchant(address merchant) external',
  'function redeemVoucherWithDeFi(uint256 tokenId, bool enableDeFi) external',
  'function redeemVoucherWithCashback(uint256 tokenId, address merchant) external',
];

// ERC6551Registry ABI
export const ERC6551_REGISTRY_ABI = [
  'function createAccount(address implementation, uint256 chainId, address tokenContract, uint256 tokenId, bytes32 salt) external returns (address)',
  'function account(address implementation, uint256 chainId, address tokenContract, uint256 tokenId, bytes32 salt) external view returns (address)',
];

// USDC (ERC20) ABI for approvals
export const USDC_ABI = [
  'function approve(address spender, uint256 amount) external returns (bool)',
  'function allowance(address owner, address spender) external view returns (uint256)',
  'function balanceOf(address account) external view returns (uint256)',
  'function decimals() external view returns (uint8)',
  'function symbol() external view returns (string memory)',
];

// Helper function to get contract instance
export function getContract(address, abi, signerOrProvider) {
  const { ethers } = require('ethers');
  return new ethers.Contract(address, abi, signerOrProvider);
}
