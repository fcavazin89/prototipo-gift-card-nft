// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "./ERC6551Registry.sol";

/**
 * @title EnhancedGiftyCard
 * @dev Gifty Card com funcionalidades avançadas para trading
 * @notice Extensão do GiftyCard com suporte a trading e funcionalidades avançadas
 */
contract EnhancedGiftyCard is ERC721, ERC721URIStorage, Ownable {
    
    // Mapeia tokenId para endereço da TBA
    mapping(uint256 => address) public tokenBoundAccounts;
    
    // Mapeia tokenId para status de bloqueio para trading
    mapping(uint256 => bool) public isLockedForTrading;
    
    // Endereço do registry ERC-6551
    address public immutable registry;
    
    // Endereço do implementation ERC-6551
    address public immutable implementation;
    
    // Endereço do stablecoin (USDC)
    address public immutable stablecoin;

    // Contador para IDs únicos
    uint256 private _tokenIds;
    
    // Eventos
    event TBAccountCreated(uint256 indexed tokenId, address account);
    event BalanceLoaded(uint256 indexed tokenId, uint256 amount);
    event BalanceRedeemed(uint256 indexed tokenId, uint256 amount, address merchant);
    event TradingLocked(uint256 indexed tokenId, bool locked);
    event GiftCardUpgraded(uint256 indexed tokenId, string newFeature);

    constructor(
        address _registry,
        address _implementation,
        address _stablecoin
    ) ERC721("EnhancedGiftyCard", "EGFC") ERC721URIStorage() Ownable(msg.sender) {
        registry = _registry;
        implementation = _implementation;
        stablecoin = _stablecoin;
    }

    /**
     * @dev Override necessário para resolver conflito de herança
     */
    function supportsInterface(bytes4 interfaceId) public view virtual override(ERC721, ERC721URIStorage) returns (bool) {
        return super.supportsInterface(interfaceId);
    }

    /**
     * @dev Override necessário para resolver conflito de herança
     */
    function tokenURI(uint256 tokenId) public view virtual override(ERC721, ERC721URIStorage) returns (string memory) {
        return super.tokenURI(tokenId);
    }

    /**
     * @dev Cria um novo Gift Card NFT e sua TBA associada
     */
    function createGiftCard(
        address to,
        uint256 initialBalance,
        string memory uri
    ) external onlyOwner {
        require(initialBalance > 0, "Initial balance must be > 0");

        // Gera novo ID
        _tokenIds++;
        uint256 tokenId = _tokenIds;
        
        // Cria o NFT
        _mint(to, tokenId);
        _setTokenURI(tokenId, uri);
        
        // Cria a TBA associada ao NFT
        address tba = _createTokenBoundAccount(tokenId);
        tokenBoundAccounts[tokenId] = tba;
        
        // Transfere USDC para a TBA
        bool success = IERC20(stablecoin).transferFrom(msg.sender, tba, initialBalance);
        require(success, "Transfer failed");
        
        emit TBAccountCreated(tokenId, tba);
        emit BalanceLoaded(tokenId, initialBalance);
    }

    /**
     * @dev Cria a TBA para o NFT específico
     */
    function _createTokenBoundAccount(uint256 tokenId) private returns (address) {
        bytes32 salt = keccak256(abi.encodePacked(tokenId));
        
        // Chama o registry para criar a conta
        ERC6551Registry(registry).createAccount(
            implementation,
            block.chainid,
            address(this),
            tokenId,
            salt
        );
        
        // Calcula o endereço da TBA
        bytes32 bytecodeHash = keccak256(
            abi.encodePacked(
                type(ERC6551Account).creationCode,
                abi.encode(implementation, block.chainid, address(this), tokenId)
            )
        );
        
        return address(uint160(uint256(keccak256(
            abi.encodePacked(
                bytes1(0xff),
                registry,
                salt,
                bytecodeHash
            )
        ))));
    }

    /**
     * @dev Resgata valor do Gift Card para um comerciante
     */
    function redeem(
        uint256 tokenId, 
        uint256 amount,
        address merchant
    ) external {
        require(_exists(tokenId), "Token does not exist");
        require(ownerOf(tokenId) == msg.sender, "Not token owner");
        require(amount > 0, "Amount must be > 0");
        require(!isLockedForTrading[tokenId], "Token locked for trading");
        
        address tba = tokenBoundAccounts[tokenId];
        require(tba != address(0), "TBA not created");
        
        // Transferir USDC da TBA para o comerciante
        bool success = IERC20(stablecoin).transferFrom(tba, merchant, amount);
        require(success, "Redemption failed");
        
        emit BalanceRedeemed(tokenId, amount, merchant);
    }

    /**
     * @dev Bloqueia/desbloqueia um Gift Card para trading
     */
    function setTradingLock(uint256 tokenId, bool lock) external {
        require(_exists(tokenId), "Token does not exist");
        require(ownerOf(tokenId) == msg.sender, "Not token owner");
        
        isLockedForTrading[tokenId] = lock;
        emit TradingLocked(tokenId, lock);
    }

    /**
     * @dev Atualiza funcionalidades do Gift Card
     */
    function upgradeGiftCard(uint256 tokenId, string memory newFeature) external onlyOwner {
        require(_exists(tokenId), "Token does not exist");
        
        // Aqui poderia implementar lógica de upgrade
        emit GiftCardUpgraded(tokenId, newFeature);
    }

    /**
     * @dev Obtém o saldo atual da TBA
     */
    function getBalance(uint256 tokenId) public view returns (uint256) {
        require(_exists(tokenId), "Token does not exist");
        address tba = tokenBoundAccounts[tokenId];
        require(tba != address(0), "TBA not created");
        return IERC20(stablecoin).balanceOf(tba);
    }
    
    /**
     * @dev Verifica se um token existe
     */
    function _exists(uint256 tokenId) internal view returns (bool) {
        return _ownerOf(tokenId) != address(0);
    }

    /**
     * @dev Override para verificar bloqueio antes de transferir
     */
    function _update(
        address to,
        uint256 tokenId,
        address auth
    ) internal override returns (address) {
        // Verificar se o token está bloqueado para trading
        if (isLockedForTrading[tokenId]) {
            revert("Token locked for trading");
        }
        return super._update(to, tokenId, auth);
    }
}
