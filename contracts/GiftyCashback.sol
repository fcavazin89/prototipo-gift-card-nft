// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

// Interface do GiftyCard para integração
interface IGiftyCard {
    function ownerOf(uint256 tokenId) external view returns (address);
    function tokenBoundAccounts(uint256 tokenId) external view returns (address);
}

/**
 * @title GiftyCashback
 * @dev Contrato para sistema de cashback e fidelização do GIFTY
 * @notice Implementa programa de cashback baseado em transações de Gift Cards
 */
contract GiftyCashback is Ownable {
    // Interface do GiftyCard
    IGiftyCard public immutable giftyCard;
    
    // Endereço do stablecoin (USDC)
    address public immutable stablecoin;
    
    // Taxa de cashback base (em basis points)
    uint256 public baseCashbackRate = 100; // 1%
    
    // Taxa de cashback para parceiros (em basis points)
    mapping(address => uint256) public partnerCashbackRates;
    
    // Histórico de cashback por usuário
    mapping(address => uint256) public userCashbackBalance;
    
    // Histórico de cashback por Gift Card
    mapping(uint256 => uint256) public cardCashbackBalance;
    
    // Limite máximo de cashback por transação
    uint256 public maxCashbackPerTransaction = 5000000; // 5 USDC (6 casas decimais)
    
    // Níveis de fidelidade
    enum Tier { BRONZE, SILVER, GOLD, PLATINUM }
    
    // Mapeamento de níveis de fidelidade por usuário
    mapping(address => Tier) public userTiers;
    
    // Mapeamento de pontos de fidelidade por usuário
    mapping(address => uint256) public userLoyaltyPoints;
    
    // Requisitos de pontos para cada nível
    mapping(Tier => uint256) public tierRequirements;
    
    // Bônus de cashback por nível
    mapping(Tier => uint256) public tierBonuses;
    
    // Eventos
    event CashbackEarned(address indexed user, uint256 amount, uint256 tokenId);
    event CashbackRedeemed(address indexed user, uint256 amount);
    event CashbackTransferred(uint256 indexed tokenId, uint256 amount);
    event PartnerRateUpdated(address indexed partner, uint256 oldRate, uint256 newRate);
    event BaseRateUpdated(uint256 oldRate, uint256 newRate);
    event MaxCashbackUpdated(uint256 oldMax, uint256 newMax);
    event TierUpgraded(address indexed user, Tier oldTier, Tier newTier);
    event PointsEarned(address indexed user, uint256 points);

    /**
     * @dev Construtor
     * @param _giftyCard Endereço do contrato GiftyCard
     * @param _stablecoin Endereço do stablecoin (USDC)
     */
    constructor(address _giftyCard, address _stablecoin) Ownable(msg.sender) {
        giftyCard = IGiftyCard(_giftyCard);
        stablecoin = _stablecoin;
        
        // Configurar requisitos de níveis
        tierRequirements[Tier.BRONZE] = 0;
        tierRequirements[Tier.SILVER] = 1000;
        tierRequirements[Tier.GOLD] = 5000;
        tierRequirements[Tier.PLATINUM] = 20000;
        
        // Configurar bônus de cashback por nível
        tierBonuses[Tier.BRONZE] = 0;
        tierBonuses[Tier.SILVER] = 50; // +0.5%
        tierBonuses[Tier.GOLD] = 100; // +1.0%
        tierBonuses[Tier.PLATINUM] = 200; // +2.0%
    }

    /**
     * @dev Registra cashback após uma transação
     * @param tokenId ID do Gift Card usado na transação
     * @param amount Valor da transação
     * @param merchant Endereço do comerciante
     */
    function registerCashback(
        uint256 tokenId,
        uint256 amount,
        address merchant
    ) external {
        require(giftyCard.ownerOf(tokenId) == msg.sender, "Not token owner");
        
        // Verificar se o merchant é um parceiro registrado
        uint256 baseRate = partnerCashbackRates[merchant] > 0 ? 
                          partnerCashbackRates[merchant] : 
                          baseCashbackRate;
        
        // Obter nível de fidelidade do usuário
        Tier userTier = userTiers[msg.sender];
        uint256 tierBonus = tierBonuses[userTier];
        
        // Calcular cashback total
        uint256 cashbackRate = baseRate + tierBonus;
        uint256 cashbackAmount = (amount * cashbackRate) / 10000;
        
        // Aplicar limite máximo
        if (cashbackAmount > maxCashbackPerTransaction) {
            cashbackAmount = maxCashbackPerTransaction;
        }
        
        // Atualizar saldos
        userCashbackBalance[msg.sender] += cashbackAmount;
        cardCashbackBalance[tokenId] += cashbackAmount;
        
        // Registrar pontos de fidelidade (1 ponto por cada $1 gasto)
        uint256 pointsEarned = amount / 10**6; // Considerando 6 casas decimais para USDC
        userLoyaltyPoints[msg.sender] += pointsEarned;
        
        // Verificar upgrade de nível
        Tier oldTier = userTiers[msg.sender];
        userTiers[msg.sender] = _calculateTier(userLoyaltyPoints[msg.sender]);
        if (userTiers[msg.sender] > oldTier) {
            emit TierUpgraded(msg.sender, oldTier, userTiers[msg.sender]);
        }
        
        emit CashbackEarned(msg.sender, cashbackAmount, tokenId);
        emit PointsEarned(msg.sender, pointsEarned);
    }

    /**
     * @dev Resgata cashback acumulado
     * @param amount Valor a ser resgatado
     */
    function redeemCashback(uint256 amount) external {
        require(userCashbackBalance[msg.sender] >= amount, "Insufficient balance");
        
        // Primeiro, encontrar um Gift Card do usuário
        uint256 tokenId = _getUserFirstTokenId(msg.sender);
        require(tokenId > 0, "No gift card");
        
        address tba = giftyCard.tokenBoundAccounts(tokenId);
        require(IERC20(stablecoin).transfer(tba, amount), "Transfer failed");
        
        // Atualizar saldos
        userCashbackBalance[msg.sender] -= amount;
        cardCashbackBalance[tokenId] += amount;
        
        emit CashbackRedeemed(msg.sender, amount);
        emit CashbackTransferred(tokenId, amount);
    }

    /**
     * @dev Obtém o primeiro tokenId de um usuário
     */
    function _getUserFirstTokenId(address user) internal view returns (uint256) {
        // Na implementação real, você teria um mapeamento de usuários para tokenIds
        // Para simplificação, assumimos que o usuário tem pelo menos um Gift Card
        // e retornamos um tokenId qualquer
        // Esta é uma implementação simplificada para demonstração
        return 1; // Em uma implementação real, você precisaria de um mapeamento adequado
    }

    /**
     * @dev Calcula o nível de fidelidade com base nos pontos
     */
    function _calculateTier(uint256 points) internal view returns (Tier) {
        if (points >= tierRequirements[Tier.PLATINUM]) return Tier.PLATINUM;
        if (points >= tierRequirements[Tier.GOLD]) return Tier.GOLD;
        if (points >= tierRequirements[Tier.SILVER]) return Tier.SILVER;
        return Tier.BRONZE;
    }

    /**
     * @dev Atualiza a taxa de cashback base
     * @param newRate Nova taxa de cashback (em basis points)
     */
    function updateBaseCashbackRate(uint256 newRate) external onlyOwner {
        require(newRate <= 500, "Rate too high"); // Máximo 5%
        emit BaseRateUpdated(baseCashbackRate, newRate);
        baseCashbackRate = newRate;
    }

    /**
     * @dev Atualiza a taxa de cashback para um parceiro
     * @param partner Endereço do parceiro
     * @param newRate Nova taxa de cashback (em basis points)
     */
    function updatePartnerRate(address partner, uint256 newRate) external onlyOwner {
        require(newRate <= 1000, "Rate too high"); // Máximo 10%
        emit PartnerRateUpdated(partner, partnerCashbackRates[partner], newRate);
        partnerCashbackRates[partner] = newRate;
    }

    /**
     * @dev Atualiza o limite máximo de cashback por transação
     * @param newMax Novo limite máximo
     */
    function updateMaxCashback(uint256 newMax) external onlyOwner {
        emit MaxCashbackUpdated(maxCashbackPerTransaction, newMax);
        maxCashbackPerTransaction = newMax;
    }

    /**
     * @dev Obtém o saldo total de cashback de um usuário
     * @param user Endereço do usuário
     */
    function getUserCashbackBalance(address user) external view returns (uint256) {
        return userCashbackBalance[user];
    }

    /**
     * @dev Obtém o saldo de cashback de um Gift Card
     * @param tokenId ID do Gift Card
     */
    function getCardCashbackBalance(uint256 tokenId) external view returns (uint256) {
        return cardCashbackBalance[tokenId];
    }
