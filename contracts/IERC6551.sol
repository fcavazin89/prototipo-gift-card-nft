// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IERC6551 {
    function createAccount(
        address implementation,
        uint256 chainId,
        address tokenContract,
        uint256 tokenId,
        bytes32 salt
    ) external returns (address);
    
    function account(
        address implementation,
        uint256 chainId,
        address tokenContract,
        uint256 tokenId,
        bytes32 salt
    ) external view returns (address);
}
