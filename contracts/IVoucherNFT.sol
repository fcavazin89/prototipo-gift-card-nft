// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IVoucherNFT {
    function ownerOf(uint256 tokenId) external view returns (address);
    function createVoucher(
        address to,
        string memory nome,
        string memory genero,
        uint256 valorFiat,
        string memory moeda,
        string memory observacao,
        uint256 diasValidade,
        uint256 initialBalance
    ) external;
    function redeemVoucher(uint256 tokenId, address merchant) external;
    function getBalance(uint256 tokenId) external view returns (uint256);
    function _tokenIds() external view returns (uint256);
    function getCurrentTokenId() external view returns (uint256);
}
