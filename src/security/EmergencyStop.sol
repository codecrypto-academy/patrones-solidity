// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

/// @title Emergency Stop Pattern (Circuit Breaker)
/// @notice Permite pausar funciones criticas en caso de emergencia
contract TokenSale {
    address public owner;
    bool public paused;

    mapping(address => uint256) public tokenBalance;
    uint256 public tokenPrice = 0.001 ether;
    uint256 public totalTokensSold;

    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event TokensPurchased(address indexed buyer, uint256 amount, uint256 cost);
    event TokensRedeemed(address indexed seller, uint256 amount, uint256 refund);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "Contract is paused");
        _;
    }

    modifier whenPaused() {
        require(paused, "Contract is not paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        paused = false;
    }

    /// @notice Pausar el contrato en caso de emergencia
    function pause() external onlyOwner whenNotPaused {
        paused = true;
        emit Paused(msg.sender);
    }

    /// @notice Reanudar el contrato despues de resolver la emergencia
    function unpause() external onlyOwner whenPaused {
        paused = false;
        emit Unpaused(msg.sender);
    }

    /// @notice Comprar tokens (solo cuando no esta pausado)
    function buyTokens(uint256 amount) external payable whenNotPaused {
        require(amount > 0, "Amount must be greater than 0");
        uint256 cost = amount * tokenPrice;
        require(msg.value >= cost, "Insufficient ETH sent");

        tokenBalance[msg.sender] += amount;
        totalTokensSold += amount;

        // Devolver el exceso de ETH
        if (msg.value > cost) {
            (bool success, ) = msg.sender.call{value: msg.value - cost}("");
            require(success, "Refund failed");
        }

        emit TokensPurchased(msg.sender, amount, cost);
    }

    /// @notice Canjear tokens por ETH (solo cuando no esta pausado)
    function redeemTokens(uint256 amount) external whenNotPaused {
        require(amount > 0, "Amount must be greater than 0");
        require(tokenBalance[msg.sender] >= amount, "Insufficient token balance");

        uint256 refund = amount * tokenPrice;
        require(address(this).balance >= refund, "Insufficient contract balance");

        tokenBalance[msg.sender] -= amount;
        totalTokensSold -= amount;

        (bool success, ) = msg.sender.call{value: refund}("");
        require(success, "Refund failed");

        emit TokensRedeemed(msg.sender, amount, refund);
    }

    /// @notice Retirar fondos de emergencia (solo cuando esta pausado)
    function emergencyWithdraw() external onlyOwner whenPaused {
        uint256 balance = address(this).balance;
        (bool success, ) = owner.call{value: balance}("");
        require(success, "Emergency withdrawal failed");
    }
}
