




// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// Importações necessárias do OpenZeppelin
import "@openzeppelin/contracts/access/Ownable.sol";
// Se você precisar interagir diretamente com NFTs, pode precisar de:
// import "@openzeppelin/contracts/token/ERC721/IERC721.sol";

/**
 * @title IGiftyCard
 * @dev Interface para interagir com o contrato GiftyCard
 * @notice Define as funções esperadas do contrato principal de Gift Cards
 */
interface IGiftyCard {
    // Funções padrão ERC721
    function ownerOf(uint256 tokenId) external view returns (address);
    // Funções específicas do GiftyCard
    function createGiftCard(address to, uint256 initialBalance, string memory uri) external returns (uint256);
    function getBalance(uint256 tokenId) external view returns (uint256);
    function gerarTroco(uint256 tokenId, uint256 valor) external;
    function tokenBoundAccounts(uint256 tokenId) external view returns (address);
    // Função para obter o próximo tokenId (pode ser um getter público para _tokenIds)
    function getCurrentTokenId() external view returns (uint256);
}

/**
 * @title IGiftyDeFi
 * @dev Interface para interagir com o contrato GiftyDeFi
 * @notice Define as funções esperadas do módulo DeFi
 */
interface IGiftyDeFi {
    function stake(uint256 tokenId) external;
    function requestLoan(uint256 tokenId, uint256 amount, uint256 interestRate, uint256 duration) external;
    // Outras funções DeFi podem ser adicionadas aqui
}

/**
 * @title IGiftyCashback
 * @dev Interface para interagir com o contrato GiftyCashback
 * @notice Define as funções esperadas do módulo de Cashback
 */
interface IGiftyCashback {
    function registerCashback(uint256 tokenId, uint256 amount, address merchant) external;
    // Outras funções de cashback podem ser adicionadas aqui
}

/**
 * @title IGiftyZK
 * @dev Interface para interagir com o contrato GiftyZK
 * @notice Define as funções esperadas para resgate com ZK Proofs
 */
interface IGiftyZK {
    function redeemWithProof(
        uint256 tokenId,
        uint256 amount,
        address merchant,
        uint256[2] memory a,
        uint256[2][2] memory b,
        uint256[2] memory c,
        uint256[1] memory input,
        uint256 nullifier
    ) external;
    // Outras funções ZK podem ser adicionadas aqui
}

/**
 * @title SuperGiftCard
 * @dev Contrato de orquestração para o Super GiftCard
 * @notice Conecta todos os componentes para formar o Super GiftCard completo
 * @custom:security-contact ferreiracavazin@gmail.com
 * @custom:doc "Yellow Paper Acadêmico: Arquitetura Técnica do Projeto GIFTY"
 * @custom:doc "White Paper GIFTY HEICTOR_.docx.pdf"
 * @custom:doc "APLICAÇÃO GIFTY CARD.pdf"
 * @custom:doc "PROPOSTA CIELO - GIFTY .pdf"
 */
contract SuperGiftCard is Ownable {
    // --- Estados e Variáveis ---
    
    // Interfaces dos contratos integrados
    IGiftyCard public immutable giftyCard;
    IGiftyDeFi public immutable giftyDeFi;
    IGiftyCashback public immutable giftyCashback;
    IGiftyZK public immutable giftyZK;

    // --- Eventos ---
    event SuperGiftCardCreated(uint256 indexed tokenId, address indexed creator);
    event DeFiEnabled(uint256 indexed tokenId);
    event CashbackEnabled(uint256 indexed tokenId);
    event ZKEnabled(uint256 indexed tokenId);
    event TrocoGerado(uint256 indexed originalTokenId, uint256 indexed novoTokenId, uint256 valor);
    event CashbackEarned(uint256 indexed tokenId, uint256 amount, address indexed merchant);
    event RedeemedWithPrivacy(uint256 indexed tokenId, uint256 amount, address indexed merchant);
    event Staked(uint256 indexed tokenId, uint256 amount);
    event LoanCreated(uint256 indexed tokenId, uint256 amount, uint256 interestRate, uint256 duration);

    /**
     * @dev Construtor
     * @param _giftyCard Endereço do contrato GiftyCard
     * @param _giftyDeFi Endereço do contrato GiftyDeFi
     * @param _giftyCashback Endereço do contrato GiftyCashback
     * @param _giftyZK Endereço do contrato GiftyZK
     */
    constructor(
        address _giftyCard,
        address _giftyDeFi,
        address _giftyCashback,
        address _giftyZK
    ) Ownable(msg.sender) {
        require(_giftyCard != address(0), "GiftyCard address cannot be zero");
        require(_giftyDeFi != address(0), "GiftyDeFi address cannot be zero");
        require(_giftyCashback != address(0), "GiftyCashback address cannot be zero");
        require(_giftyZK != address(0), "GiftyZK address cannot be zero");

        giftyCard = IGiftyCard(_giftyCard);
        giftyDeFi = IGiftyDeFi(_giftyDeFi);
        giftyCashback = IGiftyCashback(_giftyCashback);
        giftyZK = IGiftyZK(_giftyZK);
    }

    /**
     * @dev MODIFICADOR: Verifica se o chamador é o proprietário de um token
     * @param tokenId ID do token
     */
    modifier onlyTokenOwner(uint256 tokenId) {
        require(giftyCard.ownerOf(tokenId) == msg.sender, "Caller is not the token owner");
        _;
    }

    // --- Funções Principais ---

    /**
     * @dev Cria um Super GiftCard
     * @param to Endereço do destinatário
     * @param initialBalance Saldo inicial
     * @param uri URI do NFT
     * @return tokenId ID do novo Gift Card
     * @custom:doc "Yellow Paper Acadêmico" - Seção sobre Smart Contracts
     * @custom:status Ja esboçado
     */
    function createSuperGiftCard(
        address to,
        uint256 initialBalance,
        string memory uri
    ) external onlyOwner returns (uint256 tokenId) {
        require(to != address(0), "Invalid recipient address");
        require(initialBalance > 0, "Initial balance must be greater than 0");

        tokenId = giftyCard.createGiftCard(to, initialBalance, uri);
        
        emit SuperGiftCardCreated(tokenId, msg.sender);
    }

    /**
     * @dev Habilita funcionalidades DeFi para um Gift Card
     * @param tokenId ID do Gift Card
     * @custom:doc "PROPOSTA CIELO - GIFTY .pdf" - APLICAÇÃO DEFI EM PESQUISAS
     * @custom:status Pesquisas em desenvolvimento
     */
    function enableDeFi(uint256 tokenId) external onlyTokenOwner(tokenId) {
        giftyDeFi.stake(tokenId);
        emit DeFiEnabled(tokenId);
    }

    /**
     * @dev Habilita cashback para um Gift Card
     * @param tokenId ID do Gift Card
     * @custom:doc "White Paper GIFTY HEICTOR_.docx.pdf" - Gamificação Financeira
     */
    function enableCashback(uint256 tokenId) external onlyTokenOwner(tokenId) {
        // Na implementação real, você registraria o Gift Card para cashback
        // Aqui, estamos apenas emitindo o evento para indicar a intenção
        emit CashbackEnabled(tokenId);
    }

    /**
     * @dev Habilita resgate privado com ZK para um Gift Card
     * @param tokenId ID do Gift Card
     * @custom:doc "Yellow Paper Acadêmico" - Seção sobre ZKPs
     * @custom:doc "gift card nft.pdf" - Aplicação do protótipo: Erc721-zK para privacidade
     */
    function enableZK(uint256 tokenId) external onlyTokenOwner(tokenId) {
        // Na implementação real, você configuraria o Gift Card para usar ZK
        // Aqui, estamos apenas emitindo o evento para indicar a intenção
        emit ZKEnabled(tokenId);
    }

    /**
     * @dev Resgata valor com privacidade (usando ZK)
     * @param tokenId ID do Gift Card
     * @param amount Valor a ser resgatado
     * @param merchant Endereço do comerciante
     * @param a Primeira parte da prova ZK
     * @param b Segunda parte da prova ZK
     * @param c Terceira parte da prova ZK
     * @param input Inputs da prova ZK
     * @param nullifier Identificador único para evitar double spending
     * @custom:doc "Yellow Paper Acadêmico" - Seção sobre ZKPs
     * @custom:doc "gift card nft.pdf" - Aplicação do protótipo: Erc721-zK para privacidade
     * @custom:status Em desenvolvimento
     */
    function redeemWithPrivacy(
        uint256 tokenId,
        uint256 amount,
        address merchant,
        uint256[2] memory a,
        uint256[2][2] memory b,
        uint256[2] memory c,
        uint256[1] memory input,
        uint256 nullifier
    ) external onlyTokenOwner(tokenId) {
        require(amount > 0, "Amount must be greater than 0");
        require(merchant != address(0), "Invalid merchant address");

        giftyZK.redeemWithProof(tokenId, amount, merchant, a, b, c, input, nullifier);
        emit RedeemedWithPrivacy(tokenId, amount, merchant);
    }

    /**
     * @dev Registra cashback após uma transação
     * @param tokenId ID do Gift Card
     * @param amount Valor da transação
     * @param merchant Endereço do comerciante
     * @custom:doc "White Paper GIFTY HEICTOR_.docx.pdf" - Gamificação Financeira
     */
    function registerCashback(
        uint256 tokenId,
        uint256 amount,
        address merchant
    ) external onlyTokenOwner(tokenId) {
        require(amount > 0, "Amount must be greater than 0");
        require(merchant != address(0), "Invalid merchant address");

        giftyCashback.registerCashback(tokenId, amount, merchant);
        emit CashbackEarned(tokenId, amount, merchant);
    }

    /**
     * @dev Gera troco para um gift card parcialmente utilizado
     * @param tokenId ID do Gift Card
     * @param valor Valor do troco
     * @custom:doc "White Paper GIFTY HEICTOR_.docx.pdf" - Eliminado via recarregabilidade
     * @custom:status Em desenvolvimento
     */
    function generateChange(uint256 tokenId, uint256 valor) external onlyTokenOwner(tokenId) {
        require(valor > 0, "Change value must be greater than 0");
        
        // Obter o ID atual antes de gerar o troco
        uint256 currentTokenId = giftyCard.getCurrentTokenId(); // Assumindo que existe uma função para isso
        
        giftyCard.gerarTroco(tokenId, valor);
        
        // O novo tokenId será o próximo ID gerado pelo contrato GiftyCard
        uint256 novoTokenId = currentTokenId + 1;
        
        emit TrocoGerado(tokenId, novoTokenId, valor);
    }

    /**
     * @dev Stake de saldo do Gift Card
     * @param tokenId ID do Gift Card
     * @custom:doc "PROPOSTA CIELO - GIFTY .pdf" - APLICAÇÃO DEFI EM PESQUISAS
     * @custom:status Pesquisas em desenvolvimento
     */
    function stake(uint256 tokenId) external onlyTokenOwner(tokenId) {
        uint256 balance = giftyCard.getBalance(tokenId);
        require(balance > 0, "No balance to stake");

        giftyDeFi.stake(tokenId);
        emit Staked(tokenId, balance);
    }

    /**
     * @dev Solicita um empréstimo usando o saldo do Gift Card como garantia
     * @param tokenId ID do Gift Card
     * @param amount Valor do empréstimo
     * @param interestRate Taxa diária de juros (em basis points)
     * @param duration Duração do empréstimo em segundos
     * @custom:doc "APLICAÇÃO GIFTY CARD.pdf" - Diagrama de sequência de empréstimo
     */
    function requestLoan(
        uint256 tokenId,
        uint256 amount,
        uint256 interestRate,
        uint256 duration
    ) external onlyTokenOwner(tokenId) {
        require(amount > 0, "Loan amount must be greater than 0");
        require(interestRate > 0, "Interest rate must be greater than 0");
        require(duration > 0, "Duration must be greater than 0");

        giftyDeFi.requestLoan(tokenId, amount, interestRate, duration);
        emit LoanCreated(tokenId, amount, interestRate, duration);
    }

    /**
     * @dev Função de fallback para receber ETH (não usada neste contrato básico)
     */
    receive() external payable {
        revert("Este contrato nao aceita ETH diretamente.");
    }

    /**
     * @dev Função fallback para rejeitar chamadas diretas
     */
    fallback() external payable {
        revert("Chamada invalida para este contrato.");
    }
}