// SPDX-License-Identifier: MIT
pragma solidity 0.8.34;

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
