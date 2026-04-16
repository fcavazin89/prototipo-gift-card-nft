// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "./ERC6551Registry.sol";

/**
 * @title EnhancedVoucherNFT
 * @dev Voucher NFT com funcionalidades avançadas para trading
 * @notice Extensão do VoucherNFT com suporte a trading e funcionalidades avançadas
 */
contract EnhancedVoucherNFT is ERC721, Ownable {
    
    // Estrutura de Voucher
    struct Voucher {
        string nome;              // Nome do titular ou descrição
        string genero;            // Gênero ou categoria
        uint256 valorFiat;        // Valor em moeda fiat (centavos)
        string moeda;             // Moeda (BRL, USD, etc)
        string observacao;        // Observações/descrição
        uint256 validade;         // Timestamp de expiração
        bool resgatado;           // Status de resgate
        address comerciante;      // Endereço do comerciante
    }
    
    // Mapeia tokenId para Voucher
    mapping(uint256 => Voucher) public vouchers;
    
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
    event VoucherCreated(
        uint256 indexed tokenId,
        address owner,
        string nome,
        uint256 valorFiat,
        string moeda,
        uint256 validade
    );
    
    event VoucherRedeemed(
        uint256 indexed tokenId,
        address comerciante,
        uint256 valor,
        uint256 timestamp
    );
    
    event VoucherLoaded(uint256 indexed tokenId, uint256 amount);
    event VoucherCancelled(uint256 indexed tokenId);
    event TradingLocked(uint256 indexed tokenId, bool locked);
    event VoucherUpgraded(uint256 indexed tokenId, string newFeature);

    constructor(
        address _registry,
        address _implementation,
        address _stablecoin
    ) ERC721("EnhancedVoucherNFT", "EVCHR") Ownable(msg.sender) {
        registry = _registry;
        implementation = _implementation;
        stablecoin = _stablecoin;
    }

    /**
     * @dev Cria um novo Voucher NFT com TBA associada
     */
    function createVoucher(
        address to,
        string memory nome,
        string memory genero,
        uint256 valorFiat,
        string memory moeda,
        string memory observacao,
        uint256 diasValidade,
        uint256 initialBalance
    ) external onlyOwner {
        require(initialBalance > 0, "Initial balance must be > 0");
        require(valorFiat > 0, "Valor fiat must be > 0");
        require(bytes(nome).length > 0, "Nome is required");

        // Gera novo ID
        _tokenIds++;
        uint256 tokenId = _tokenIds;
        
        // Calcula validade
        uint256 validade = 0;
        if (diasValidade > 0) {
            validade = block.timestamp + (diasValidade * 1 days);
        }
        
        // Cria o Voucher
        vouchers[tokenId] = Voucher({
            nome: nome,
            genero: genero,
            valorFiat: valorFiat,
            moeda: moeda,
            observacao: observacao,
            validade: validade,
            resgatado: false,
            comerciante: address(0)
        });
        
        // Cria o NFT
        _mint(to, tokenId);
        
        // Cria a TBA associada ao NFT
        address tba = _createTokenBoundAccount(tokenId);
        tokenBoundAccounts[tokenId] = tba;
        
        // Transfere USDC para a TBA
        bool success = IERC20(stablecoin).transferFrom(msg.sender, tba, initialBalance);
        require(success, "Transfer failed");
        
        emit VoucherCreated(tokenId, to, nome, valorFiat, moeda, validade);
        emit VoucherLoaded(tokenId, initialBalance);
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
     * @dev Resgata o voucher para um comerciante
     */
    function redeemVoucher(
        uint256 tokenId,
        address merchant
    ) external {
        require(_exists(tokenId), "Voucher does not exist");
        require(ownerOf(tokenId) == msg.sender, "Not voucher owner");
        require(!vouchers[tokenId].resgatado, "Voucher already redeemed");
        require(!isLockedForTrading[tokenId], "Token locked for trading");
        
        // Verifica validade
        if (vouchers[tokenId].validade > 0) {
            require(block.timestamp <= vouchers[tokenId].validade, "Voucher expired");
        }
        
        address tba = tokenBoundAccounts[tokenId];
        require(tba != address(0), "TBA not created");
        
        // Marca como resgatado
        vouchers[tokenId].resgatado = true;
        vouchers[tokenId].comerciante = merchant;
        
        // Transfere todo o saldo da TBA para o comerciante
        uint256 balance = IERC20(stablecoin).balanceOf(tba);
        require(balance > 0, "No balance to redeem");
        
        bool success = IERC20(stablecoin).transferFrom(tba, merchant, balance);
        require(success, "Redemption failed");
        
        emit VoucherRedeemed(tokenId, merchant, balance, block.timestamp);
    }

    /**
     * @dev Bloqueia/desbloqueia um Voucher para trading
     */
    function setTradingLock(uint256 tokenId, bool lock) external {
        require(_exists(tokenId), "Token does not exist");
        require(ownerOf(tokenId) == msg.sender, "Not token owner");
        
        isLockedForTrading[tokenId] = lock;
        emit TradingLocked(tokenId, lock);
    }

    /**
     * @dev Atualiza funcionalidades do Voucher
     */
    function upgradeVoucher(uint256 tokenId, string memory newFeature) external onlyOwner {
        require(_exists(tokenId), "Token does not exist");
        
        // Aqui poderia implementar lógica de upgrade
        emit VoucherUpgraded(tokenId, newFeature);
    }

    /**
     * @dev Obtém o saldo atual da TBA do voucher
     */
    function getBalance(uint256 tokenId) public view returns (uint256) {
        require(_exists(tokenId), "Voucher does not exist");
        address tba = tokenBoundAccounts[tokenId];
        require(tba != address(0), "TBA not created");
        return IERC20(stablecoin).balanceOf(tba);
    }

    /**
     * @dev Verifica se um voucher está expirado
     */
    function isExpired(uint256 tokenId) public view returns (bool) {
        require(_exists(tokenId), "Voucher does not exist");
        if (vouchers[tokenId].validade == 0) {
            return false;
        }
        return block.timestamp > vouchers[tokenId].validade;
    }

    /**
     * @dev Obtém informações completas do voucher
     */
    function getVoucherInfo(uint256 tokenId) external view returns (
        string memory nome,
        string memory genero,
        uint256 valorFiat,
        string memory moeda,
        string memory observacao,
        uint256 validade,
        bool resgatado,
        address comerciante,
        bool expirado
    ) {
        require(_exists(tokenId), "Voucher does not exist");
        Voucher storage voucher = vouchers[tokenId];
        
        return (
            voucher.nome,
            voucher.genero,
            voucher.valorFiat,
            voucher.moeda,
            voucher.observacao,
            voucher.validade,
            voucher.resgatado,
            voucher.comerciante,
            isExpired(tokenId)
        );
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
