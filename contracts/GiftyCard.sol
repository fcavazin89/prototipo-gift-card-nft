// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "./ERC6551Registry.sol";

/**
 * @title GiftyCard
 * @dev Contrato principal para Gift Cards NFT com Token Bound Accounts
 * @notice Implementação corrigida para resolver conflitos de herança e funcionar na Sepolia
 */
contract GiftyCard is ERC721, ERC721URIStorage, Ownable {
    
    // Mapeia tokenId para endereço da TBA
    mapping(uint256 => address) public tokenBoundAccounts;
    
    // Endereço do registry ERC-6551
    address public immutable registry;
    
    // Endereço do implementation ERC-6551
    address public immutable implementation;
    
    // Endereço do stablecoin (USDC)
    address public immutable stablecoin;

    // Contador para IDs únicos
    uint256 private _tokenIds;
    
    event TBAccountCreated(uint256 indexed tokenId, address account);
    event BalanceLoaded(uint256 indexed tokenId, uint256 amount);
    event BalanceRedeemed(uint256 indexed tokenId, uint256 amount, address merchant);
    event TrocoGerado(uint256 originalTokenId, uint256 novoTokenId, uint256 valor);

    constructor(
        address _registry,
        address _implementation,
        address _stablecoin
    ) ERC721("GiftyCard", "GFC") ERC721URIStorage() Ownable(msg.sender) {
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
     * @dev Verifica se um token existe
     */
    function _tokenExists(uint256 tokenId) internal view returns (bool) {
        try this.ownerOf(tokenId) returns (address) {
            return true;
        } catch {
            return false;
        }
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
        (bool success, bytes memory result) = registry.call(
            abi.encodeWithSignature(
                "createAccount(address,uint256,bytes32)",
                implementation,
                block.chainid,
                address(this),
                tokenId,
                salt
            )
        );
        
        require(success, "TBA creation failed");
        return abi.decode(result, (address));
    }

    /**
     * @dev Resgata valor do Gift Card para um comerciante
     */
    function redeem(
        uint256 tokenId, 
        uint256 amount,
        address merchant
    ) external {
        require(_tokenExists(tokenId), "Token does not exist");
        require(ownerOf(tokenId) == msg.sender, "Not token owner");
        require(amount > 0, "Amount must be > 0");
        
        address tba = tokenBoundAccounts[tokenId];
        require(tba != address(0), "TBA not created");
        
        // Transferir USDC da TBA para o comerciante
        bool success = IERC20(stablecoin).transferFrom(tba, merchant, amount);
        require(success, "Redemption failed");
        
        emit BalanceRedeemed(tokenId, amount, merchant);
    }

    /**
     * @dev Obtém o saldo atual da TBA
     */
    function getBalance(uint256 tokenId) public view returns (uint256) {
        require(_tokenExists(tokenId), "Token does not exist");
        address tba = tokenBoundAccounts[tokenId];
        require(tba != address(0), "TBA not created");
        return IERC20(stablecoin).balanceOf(tba);
    }
    
    /**
     * @dev Gera troco para um gift card parcialmente utilizado
     */
    function gerarTroco(uint256 tokenId, uint256 valor) external onlyOwner {
        uint256 saldoAtual = getBalance(tokenId);
        require(saldoAtual >= valor, "Saldo insuficiente para troco");
        require(valor > 0, "Valor do troco deve ser maior que zero");
        
        // Cria um novo gift card com o valor do troco
        _tokenIds++;
        uint256 novoTokenId = _tokenIds;
        
        // Cria o NFT do troco
        _mint(msg.sender, novoTokenId);
        _setTokenURI(novoTokenId, string(abi.encodePacked("troco-", tokenId)));
        
        // Cria a TBA para o novo gift card
        address novaTba = _createTokenBoundAccount(novoTokenId);
        tokenBoundAccounts[novoTokenId] = novaTba;
        
        // Transferir o valor do troco para a nova TBA
        bool success = IERC20(stablecoin).transferFrom(
            tokenBoundAccounts[tokenId], 
            novaTba, 
            valor
        );
        require(success, "Transfer failed");
        
        emit TrocoGerado(tokenId, novoTokenId, valor);
    }
}
