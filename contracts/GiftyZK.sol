// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/Ownable.sol";

// Interface do GiftyCard para integração
interface IGiftyCard {
    function ownerOf(uint256 tokenId) external view returns (address);
    function getBalance(uint256 tokenId) external view returns (uint256);
    function redeem(uint256 tokenId, uint256 amount, address merchant) external;
}

// Interface do verificador ZK
interface IZKVerifier {
    function verifyProof(
        uint256[2] memory a,
        uint256[2][2] memory b,
        uint256[2] memory c,
        uint256[1] memory input
    ) external view returns (bool);
}

/**
 * @title GiftyZK
 * @dev Contrato para implementação de ZK Proofs no GIFTY
 * @notice Permite resgate privado de Gift Cards sem revelar o saldo
 */
contract GiftyZK is Ownable {
    // Interface do GiftyCard
    IGiftyCard public immutable giftyCard;
    
    // Endereço do verificador ZK
    address public zkVerifier;
    
    // Taxa de privacidade (em basis points)
    uint256 public privacyFee = 10; // 0.1%
    
    // Limite mínimo de valor para resgate privado
    uint256 public minRedeemAmount = 1000000; // 1 USDC (6 casas decimais)
    
    // Histórico de resgates privados
    mapping(uint256 => mapping(uint256 => bool)) public usedNullifiers;
    
    // Eventos
    event ZKVerifierUpdated(address oldVerifier, address newVerifier);
    event PrivacyFeeUpdated(uint256 oldFee, uint256 newFee);
    event MinRedeemAmountUpdated(uint256 oldAmount, uint256 newAmount);
    event RedemptionWithProof(uint256 indexed tokenId, uint256 amount, address merchant, address redeemer, uint256 nullifier);
    event ProofVerified(address indexed user, uint256 amount, uint256 nullifier);
    event NullifierUsed(uint256 nullifier);

    /**
     * @dev Construtor
     * @param _giftyCard Endereço do contrato GiftyCard
     * @param _zkVerifier Endereço do verificador ZK
     */
    constructor(address _giftyCard, address _zkVerifier) Ownable(msg.sender) {
        giftyCard = IGiftyCard(_giftyCard);
        zkVerifier = _zkVerifier;
    }

    /**
     * @dev Resgata valor do Gift Card com prova ZK
     * @param tokenId ID do Gift Card
     * @param amount Valor a ser resgatado
     * @param merchant Endereço do comerciante
     * @param a Primeira parte da prova ZK
     * @param b Segunda parte da prova ZK
     * @param c Terceira parte da prova ZK
     * @param input Inputs da prova ZK
     * @param nullifier Identificador único para evitar double spending
     */
    function redeemWithProof(
        uint256 tokenId,
        uint256 amount,
        address merchant,
        uint256[2] memory a,
        uint256[2][2] memory b,
        uint256[2] memory c,
        uint256[1] memory input,
        uint256 nullifier
    ) external {
        require(giftyCard.ownerOf(tokenId) == msg.sender, "Not token owner");
        require(amount >= minRedeemAmount, "Amount below minimum");
        
        // Verificar se o nullifier já foi usado
        require(!usedNullifiers[tokenId][nullifier], "Nullifier already used");
        
        // Verificar a prova ZK
        require(
            IZKVerifier(zkVerifier).verifyProof(a, b, c, input),
            "Invalid ZK proof"
        );
        
        // Verificar se o input corresponde ao amount
        require(input[0] == amount, "Amount mismatch");
        
        // Marcar nullifier como usado
        usedNullifiers[tokenId][nullifier] = true;
        
        // Registrar verificação
        emit ProofVerified(msg.sender, amount, nullifier);
        
        // Processar o resgate
        giftyCard.redeem(tokenId, amount, merchant);
        
        emit RedemptionWithProof(tokenId, amount, merchant, msg.sender, nullifier);
    }

    /**
     * @dev Gera inputs para o circuito ZK
     * @param tokenId ID do Gift Card
     * @param amount Valor a ser resgatado
     */
    function getZkInputs(uint256 tokenId, uint256 amount) external view returns (uint256[1] memory) {
        // Na implementação real, você validaria o amount
        require(amount >= minRedeemAmount, "Amount below minimum");
        require(giftyCard.getBalance(tokenId) >= amount, "Insufficient balance");
        
        return [amount];
    }

    /**
     * @dev Gera um nullifier único para evitar double spending
     * @param tokenId ID do Gift Card
     * @param amount Valor a ser resgatado
     */
    function generateNullifier(uint256 tokenId, uint256 amount) external view returns (uint256) {
        return uint256(keccak256(abi.encodePacked(tokenId, amount, msg.sender, block.timestamp)));
    }

    /**
     * @dev Atualiza o endereço do verificador ZK
     * @param newVerifier Novo endereço do verificador
     */
    function updateZKVerifier(address newVerifier) external onlyOwner {
        emit ZKVerifierUpdated(zkVerifier, newVerifier);
        zkVerifier = newVerifier;
    }

    /**
     * @dev Atualiza a taxa de privacidade
     * @param newFee Nova taxa de privacidade (em basis points)
     */
    function updatePrivacyFee(uint256 newFee) external onlyOwner {
        require(newFee <= 100, "Fee too high"); // Máximo 1%
        emit PrivacyFeeUpdated(privacyFee, newFee);
        privacyFee = newFee;
    }

    /**
     * @dev Atualiza o limite mínimo de resgate
     * @param newMin Novo limite mínimo
     */
    function updateMinRedeemAmount(uint256 newMin) external onlyOwner {
        emit MinRedeemAmountUpdated(minRedeemAmount, newMin);
        minRedeemAmount = newMin;
    }
