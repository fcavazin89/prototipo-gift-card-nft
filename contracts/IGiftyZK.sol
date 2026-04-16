// SPDX-License-Identifier: MIT
pragma solidity 0.8.34;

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
