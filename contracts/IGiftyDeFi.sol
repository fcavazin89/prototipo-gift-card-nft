// SPDX-License-Identifier: MIT
pragma solidity 0.8.34;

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
