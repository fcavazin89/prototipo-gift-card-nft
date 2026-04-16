// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title ERC6551Account
 * @dev Implementação mínima da Token Bound Account para funcionar no Remix IDE
 * @notice Esta versão foi otimizada para evitar problemas de deploy
 */
contract ERC6551Account {
    // Eventos
    event Received(address indexed sender, uint256 value);
    event Executed(address indexed to, uint256 value, bytes data);

    /**
     * @dev Recebe ETH
     */
    receive() external payable {
        emit Received(msg.sender, msg.value);
    }
    
    /**
     * @dev Executa uma chamada para outro contrato
     * @param to Endereço do contrato de destino
     * @param value Valor em ETH a ser enviado
     * @param data Dados da chamada
     */
    function execute(
        address to,
        uint256 value,
        bytes calldata data
    ) external payable {
        (bool success,) = to.call{value: value}(data);
        require(success, "Call failed");
        emit Executed(to, value, data);
    }
    
    /**
     * @dev Fallback para rejeitar chamadas diretas
     */
    fallback() external payable {
        revert("Direct calls not allowed");
    }
}
