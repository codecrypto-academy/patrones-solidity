// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

/// @title Access Restriction Pattern
/// @notice Implementa control de acceso basado en roles
contract VaultWithRoles {
    address public owner;
    mapping(address => bool) public admins;
    mapping(address => bool) public operators;

    struct Admin {
        address addr;
        bool isAdmin;
    }

    Admin[] public adminList;

    

    uint256 public totalFunds;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event AdminAdded(address indexed admin);
    event AdminRemoved(address indexed admin);
    event OperatorAdded(address indexed operator);
    event OperatorRemoved(address indexed operator);
    event FundsDeposited(address indexed depositor, uint256 amount);
    event FundsWithdrawn(address indexed recipient, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this");
        _;
    }

    modifier onlyAdmin() {
        require(admins[msg.sender] || msg.sender == owner, "Only admin can call this");
        _;
    }

    modifier onlyOperator() {
        require(
            operators[msg.sender] || admins[msg.sender] || msg.sender == owner,
            "Only operator can call this"
        );
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    /// @notice Transferir la propiedad del contrato
    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "New owner cannot be zero address");
        address previousOwner = owner;
        owner = newOwner;
        emit OwnershipTransferred(previousOwner, newOwner);
    }

    /// @notice Agregar un administrador
    function addAdmin(address admin) external onlyOwner {
        require(admin != address(0), "Admin cannot be zero address");
        admins[admin] = true;
        adminList.push( Admin(admin, true) );
        emit AdminAdded(admin);
    }

    /// @notice Remover un administrador
    function removeAdmin(address admin) external onlyOwner {
        admins[admin] = false;
        emit AdminRemoved(admin);
    }
    
    /// @notice Agregar un operador
    function addOperator(address operator) external onlyAdmin {
        require(operator != address(0), "Operator cannot be zero address");
        operators[operator] = true;
        emit OperatorAdded(operator);
    }

    /// @notice Remover un operador
    function removeOperator(address operator) external onlyAdmin {
        operators[operator] = false;
        emit OperatorRemoved(operator);
    }

    /// @notice Depositar fondos (cualquiera puede hacerlo)
    function depositFunds() external payable {
        require(msg.value > 0, "Must deposit some ETH");
        totalFunds += msg.value;
        emit FundsDeposited(msg.sender, msg.value);
    }

    /// @notice Retirar fondos (solo operadores y superiores)
    function withdrawFunds(uint256 amount) external onlyOperator {
        require(amount <= address(this).balance, "Insufficient contract balance");
        totalFunds -= amount;

        (bool success, ) = msg.sender.call{value: amount}("");
        require(success, "Transfer failed");

        emit FundsWithdrawn(msg.sender, amount);
    }
}
