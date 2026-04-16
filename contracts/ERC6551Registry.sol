// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./ERC6551Account.sol";
import "@openzeppelin/contracts/utils/Create2.sol";

/**
 * @title ERC6551Registry
 * @dev Registry simplificado para criação de Token Bound Accounts
 * @notice Esta versão foi otimizada para funcionar no Remix IDE
 */
contract ERC6551Registry {
    event AccountCreated(
        address indexed account,
        address indexed implementation,
        bytes32 indexed salt,
        uint256 chainId,
        address tokenContract,
        uint256 tokenId
    );

    /**
     * @dev Cria uma nova Token Bound Account
     * @param implementation Endereço do contrato de implementação
     * @param chainId ID da blockchain
     * @param tokenContract Endereço do contrato do token (NFT)
     * @param tokenId ID do token
     * @param salt Valor aleatório para garantir unicidade
     */
    function createAccount(
        address implementation,
        uint256 chainId,
        address tokenContract,
        uint256 tokenId,
        bytes32 salt
    ) external {
        bytes memory creationCode = getCreationCode(implementation, chainId, tokenContract, tokenId);
        address account = Create2.deploy(0, salt, creationCode);
        
        emit AccountCreated(
            account,
            implementation,
            salt,
            chainId,
            tokenContract,
            tokenId
        );
    }

    /**
     * @dev Obtém o código de criação para a TBA
     */
    function getCreationCode(
        address implementation,
        uint256 chainId,
        address tokenContract,
        uint256 tokenId
    ) public pure returns (bytes memory) {
        return abi.encodePacked(
            type(ERC6551Account).creationCode,
            abi.encode(implementation, chainId, tokenContract, tokenId)
        );
    }
}
