// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

/// @title Checks-Effects-Interactions Pattern
/// @notice Previene ataques de reentrancy siguiendo el orden: Checks -> Effects -> Interactions
contract Bank {
    mapping(address => uint256) public balances;

    event Deposit(address indexed user, uint256 amount);
    event Withdrawal(address indexed user, uint256 amount);

    /// @notice Depositar fondos en el banco
    function deposit() external payable {
        require(msg.value > 0, "Must deposit some ETH");

        // Effects: Actualizar el estado ANTES de interacciones externas
        balances[msg.sender] += msg.value;

        emit Deposit(msg.sender, msg.value);
    }

    /// @notice Retirar fondos siguiendo el patron Checks-Effects-Interactions
    function withdraw(uint256 amount) external {
        // 1. CHECKS: Validar todas las condiciones
        require(amount > 0, "Amount must be greater than 0");
        require(balances[msg.sender] >= amount, "Insufficient balance");

        // 2. EFFECTS: Actualizar el estado del contrato
        balances[msg.sender] -= amount;

        // 3. INTERACTIONS: Realizar llamadas externas al final
        (bool success, ) = msg.sender.call{value: amount}("");
        require(success, "Transfer failed");

        emit Withdrawal(msg.sender, amount);
    }

    /// @notice Obtener el balance total del contrato
    function getContractBalance() external view returns (uint256) {
        return address(this).balance;
    }
}
