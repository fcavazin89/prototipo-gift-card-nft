// SPDX-License-Identifier: MIT
pragma solidity 0.8.34;

/**
 * @title IGiftyCashback
 * @dev Interface para interagir com o contrato GiftyCashback
 * @notice Define as funções esperadas do módulo de Cashback
 */
interface IGiftyCashback {
    function registerCashback(uint256 tokenId, uint256 amount, address merchant) external;
    // Outras funções de cashback podem ser adicionadas aqui
}
