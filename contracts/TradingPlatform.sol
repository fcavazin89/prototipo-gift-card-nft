// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/**
 * @title TradingPlatform
 * @dev Contrato para trading peer-to-peer de Gifty Cards e Vouchers NFT
 * @notice Permite trocas diretas entre usuÃ¡rios com funcionalidades avanÃ§adas
 */
contract TradingPlatform is Ownable(msg.sender) {
    
    // Estrutura de uma oferta de trading
    struct TradeOffer {
        uint256 id;
        address creator;
        uint256[] offerTokenIds;      // IDs dos NFTs oferecidos
        TokenType[] offerTokenTypes;  // Tipos dos NFTs oferecidos
        uint256[] requestTokenIds;    // IDs dos NFTs solicitados
        TokenType[] requestTokenTypes;// Tipos dos NFTs solicitados
        uint256 stablecoinAmount;     // Quantidade de stablecoin solicitada (se aplicÃ¡vel)
        uint256 deadline;             // Prazo de validade da oferta
        bool isActive;                // Status da oferta
        address taker;                // Quem aceitou a oferta (se aceita)
    }
    
    // Tipos de tokens
    enum TokenType { GIFTY_CARD, VOUCHER }
    
    // Mapeamentos
    mapping(uint256 => TradeOffer) public tradeOffers;
    mapping(address => uint256[]) public userActiveOffers;
    mapping(uint256 => address) public offerCreators;
    
    // EndereÃ§os dos contratos
    address public immutable giftyCard;
    address public immutable voucherNFT;
    address public immutable stablecoin;
    
    // Taxa de trading (em basis points - 100 = 1%)
    uint256 public tradingFee = 50; // 0.5%

    // Contador para IDs Ãºnicos
    uint256 private _offerIds;
    
    // Eventos
    event TradeOfferCreated(
        uint256 indexed offerId,
        address indexed creator,
        uint256[] offerTokenIds,
        TokenType[] offerTokenTypes,
        uint256[] requestTokenIds,
        TokenType[] requestTokenTypes,
        uint256 stablecoinAmount,
        uint256 deadline
    );
    
    event TradeOfferAccepted(
        uint256 indexed offerId,
        address indexed taker,
        uint256 feePaid
    );
    
    event TradeOfferCancelled(uint256 indexed offerId);
    event TradingFeeUpdated(uint256 oldFee, uint256 newFee);
    
    /**
     * @dev Construtor
     * @param _giftyCard EndereÃ§o do contrato GiftyCard
     * @param _voucherNFT EndereÃ§o do contrato VoucherNFT
     * @param _stablecoin EndereÃ§o do stablecoin (USDC)
     */
    constructor(
        address _giftyCard,
        address _voucherNFT,
        address _stablecoin
    ) {
        giftyCard = _giftyCard;
        voucherNFT = _voucherNFT;
        stablecoin = _stablecoin;
    }
    
    /**
     * @dev Cria uma nova oferta de trading
     */
    function createTradeOffer(
        uint256[] memory offerTokenIds,
        TokenType[] memory offerTokenTypes,
        uint256[] memory requestTokenIds,
        TokenType[] memory requestTokenTypes,
        uint256 stablecoinAmount,
        uint256 validityDays
    ) external {
        require(offerTokenIds.length > 0, "Must offer at least one token");
        require(
            offerTokenIds.length == offerTokenTypes.length,
            "Offer arrays length mismatch"
        );
        require(
            requestTokenIds.length == requestTokenTypes.length,
            "Request arrays length mismatch"
        );
        require(validityDays > 0, "Validity must be greater than 0");
        
        // Verificar propriedade dos tokens oferecidos
        for (uint256 i = 0; i < offerTokenIds.length; i++) {
            if (offerTokenTypes[i] == TokenType.GIFTY_CARD) {
                require(
                    IGiftyCard(giftyCard).ownerOf(offerTokenIds[i]) == msg.sender,
                    "Not owner of Gifty Card"
                );
            } else if (offerTokenTypes[i] == TokenType.VOUCHER) {
                require(
                    IVoucherNFT(voucherNFT).ownerOf(offerTokenIds[i]) == msg.sender,
                    "Not owner of Voucher"
                );
            }
        }
        
        // Gerar novo ID
        _offerIds++;
        uint256 offerId = _offerIds;
        
        // Criar a oferta
        tradeOffers[offerId] = TradeOffer({
            id: offerId,
            creator: msg.sender,
            offerTokenIds: offerTokenIds,
            offerTokenTypes: offerTokenTypes,
            requestTokenIds: requestTokenIds,
            requestTokenTypes: requestTokenTypes,
            stablecoinAmount: stablecoinAmount,
            deadline: block.timestamp + (validityDays * 1 days),
            isActive: true,
            taker: address(0)
        });
        
        offerCreators[offerId] = msg.sender;
        userActiveOffers[msg.sender].push(offerId);
        
        emit TradeOfferCreated(
            offerId,
            msg.sender,
            offerTokenIds,
            offerTokenTypes,
            requestTokenIds,
            requestTokenTypes,
            stablecoinAmount,
            block.timestamp + (validityDays * 1 days)
        );
    }
    
    /**
     * @dev Aceita uma oferta de trading
     */
    function acceptTradeOffer(
        uint256 offerId,
        uint256[] memory providedTokenIds,
        TokenType[] memory providedTokenTypes
    ) external {
        TradeOffer storage offer = tradeOffers[offerId];
        
        require(offer.isActive, "Offer not active");
        require(offer.creator != msg.sender, "Cannot accept own offer");
        require(block.timestamp <= offer.deadline, "Offer expired");
        require(
            providedTokenIds.length == providedTokenTypes.length,
            "Provided arrays length mismatch"
        );
        
        // Verificar se o solicitante tem os tokens necessÃ¡rios
        TradeOffer memory offerCopy = offer; // CÃ³pia para evitar problemas de referÃªncia
        
        // Verificar tokens solicitados na oferta
        for (uint256 i = 0; i < offerCopy.requestTokenIds.length; i++) {
            bool found = false;
            for (uint256 j = 0; j < providedTokenIds.length; j++) {
                if (
                    providedTokenIds[j] == offerCopy.requestTokenIds[i] &&
                    providedTokenTypes[j] == offerCopy.requestTokenTypes[i]
                ) {
                    found = true;
                    break;
                }
            }
            require(found, "Missing requested token");
        }
        
        // Verificar propriedade dos tokens fornecidos
        for (uint256 i = 0; i < providedTokenIds.length; i++) {
            if (providedTokenTypes[i] == TokenType.GIFTY_CARD) {
                require(
                    IGiftyCard(giftyCard).ownerOf(providedTokenIds[i]) == msg.sender,
                    "Not owner of provided Gifty Card"
                );
            } else if (providedTokenTypes[i] == TokenType.VOUCHER) {
                require(
                    IVoucherNFT(voucherNFT).ownerOf(providedTokenIds[i]) == msg.sender,
                    "Not owner of provided Voucher"
                );
            }
        }
        
        // Calcular taxa de trading
        uint256 fee = (offerCopy.stablecoinAmount * tradingFee) / 10000;
        uint256 amountToTransfer = offerCopy.stablecoinAmount - fee;
        
        // Transferir stablecoin se houver valor
        if (offerCopy.stablecoinAmount > 0) {
            // Transferir taxa para o contrato (ou para um endereÃ§o de fee)
            if (fee > 0) {
                require(
                    IERC20(stablecoin).transferFrom(msg.sender, address(this), fee),
                    "Fee transfer failed"
                );
            }
            
            // Transferir valor lÃ­quido para o criador da oferta
            if (amountToTransfer > 0) {
                require(
                    IERC20(stablecoin).transferFrom(msg.sender, offerCopy.creator, amountToTransfer),
                    "Value transfer failed"
                );
            }
        }
        
        // Transferir tokens oferecidos para o aceitador
        for (uint256 i = 0; i < offerCopy.offerTokenIds.length; i++) {
            if (offerCopy.offerTokenTypes[i] == TokenType.GIFTY_CARD) {
                // Transferir Gifty Card
                IGiftyCard(giftyCard).safeTransferFrom(
                    offerCopy.creator,
                    msg.sender,
                    offerCopy.offerTokenIds[i]
                );
            } else if (offerCopy.offerTokenTypes[i] == TokenType.VOUCHER) {
                // Transferir Voucher
                IVoucherNFT(voucherNFT).safeTransferFrom(
                    offerCopy.creator,
                    msg.sender,
                    offerCopy.offerTokenIds[i]
                );
            }
        }
        
        // Transferir tokens fornecidos para o criador da oferta
        for (uint256 i = 0; i < providedTokenIds.length; i++) {
            if (providedTokenTypes[i] == TokenType.GIFTY_CARD) {
                // Transferir Gifty Card
                IGiftyCard(giftyCard).safeTransferFrom(
                    msg.sender,
                    offerCopy.creator,
                    providedTokenIds[i]
                );
            } else if (providedTokenTypes[i] == TokenType.VOUCHER) {
                // Transferir Voucher
                IVoucherNFT(voucherNFT).safeTransferFrom(
                    msg.sender,
                    offerCopy.creator,
                    providedTokenIds[i]
                );
            }
        }
        
        // Atualizar status da oferta
        offer.isActive = false;
        offer.taker = msg.sender;
        
        // Remover da lista de ofertas ativas do criador
        _removeActiveOffer(offerCopy.creator, offerId);
        
        emit TradeOfferAccepted(offerId, msg.sender, fee);
    }
    
    /**
     * @dev Cancela uma oferta de trading
     */
    function cancelTradeOffer(uint256 offerId) external {
        TradeOffer storage offer = tradeOffers[offerId];
        
        require(offer.creator == msg.sender, "Not offer creator");
        require(offer.isActive, "Offer not active");
        
        offer.isActive = false;
        _removeActiveOffer(msg.sender, offerId);
        
        emit TradeOfferCancelled(offerId);
    }
    
    /**
     * @dev Atualiza a taxa de trading
     */
    function updateTradingFee(uint256 newFee) external onlyOwner {
        require(newFee <= 1000, "Fee too high (max 10%)");
        emit TradingFeeUpdated(tradingFee, newFee);
        tradingFee = newFee;
    }
    
    /**
     * @dev Retira as taxas acumuladas
     */
    function withdrawFees(uint256 amount) external onlyOwner {
        require(
            IERC20(stablecoin).balanceOf(address(this)) >= amount,
            "Insufficient balance"
        );
        require(
            IERC20(stablecoin).transfer(msg.sender, amount),
            "Transfer failed"
        );
    }
    
    /**
     * @dev Remove uma oferta da lista de ofertas ativas de um usuÃ¡rio
     */
    function _removeActiveOffer(address user, uint256 offerId) internal {
        uint256[] storage offers = userActiveOffers[user];
        for (uint256 i = 0; i < offers.length; i++) {
            if (offers[i] == offerId) {
                offers[i] = offers[offers.length - 1];
                offers.pop();
                break;
            }
        }
    }
    
    /**
     * @dev Verifica se uma oferta ainda Ã© vÃ¡lida
     */
    function isOfferValid(uint256 offerId) external view returns (bool) {
        TradeOffer storage offer = tradeOffers[offerId];
        return offer.isActive && block.timestamp <= offer.deadline;
    }
    
    /**
     * @dev ObtÃ©m todas as ofertas ativas de um usuÃ¡rio
     */
    function getUserActiveOffers(address user) external view returns (uint256[] memory) {
        return userActiveOffers[user];
    }
}

/**
 * @dev Interface do GiftyCard
 */
interface IGiftyCard {
    function ownerOf(uint256 tokenId) external view returns (address);
    function safeTransferFrom(address from, address to, uint256 tokenId) external;
    function getBalance(uint256 tokenId) external view returns (uint256);
}

/**
 * @dev Interface do VoucherNFT
 */
interface IVoucherNFT {
    function ownerOf(uint256 tokenId) external view returns (address);
    function safeTransferFrom(address from, address to, uint256 tokenId) external;
    function getBalance(uint256 tokenId) external view returns (uint256);
}
