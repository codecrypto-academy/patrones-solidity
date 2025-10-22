// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

/// @title Withdrawal Pattern (Pull over Push)
/// @notice Los usuarios retiran sus fondos en lugar de que el contrato los envie automaticamente
contract Auction {
    address public owner;
    address public highestBidder;
    uint256 public highestBid;
    bool public auctionEnded;

    // Patron Pull: Los usuarios tienen fondos pendientes que pueden retirar
    mapping(address => uint256) public pendingReturns;

    event BidPlaced(address indexed bidder, uint256 amount);
    event AuctionEnded(address indexed winner, uint256 amount);
    event Withdrawal(address indexed recipient, uint256 amount);

    constructor() {
        owner = msg.sender;
        auctionEnded = false;
    }

    /// @notice Hacer una oferta en la subasta
    function bid() external payable {
        require(!auctionEnded, "Auction has ended");
        require(msg.value > highestBid, "Bid must be higher than current highest bid");

        // Si ya hay un mejor postor, acumular su dinero para que lo retire
        if (highestBidder != address(0)) {
            // PULL: En lugar de enviar directamente, acumulamos para retiro
            pendingReturns[highestBidder] += highestBid;
        }

        highestBidder = msg.sender;
        highestBid = msg.value;

        emit BidPlaced(msg.sender, msg.value);
    }

    /// @notice Finalizar la subasta
    function endAuction() external {
        require(msg.sender == owner, "Only owner can end auction");
        require(!auctionEnded, "Auction already ended");

        auctionEnded = true;
        emit AuctionEnded(highestBidder, highestBid);

        // Transferir fondos al propietario
        if (highestBid > 0) {
            (bool success, ) = owner.call{value: highestBid}("");
            require(success, "Transfer to owner failed");
        }
    }

    /// @notice Retirar fondos acumulados (PULL Pattern)
    /// @dev Los usuarios deben llamar esta funcion para reclamar sus fondos
    function withdraw() external returns (bool) {
        uint256 amount = pendingReturns[msg.sender];

        if (amount > 0) {
            // Importante: Establecer a 0 ANTES de enviar para prevenir reentrancy
            pendingReturns[msg.sender] = 0;

            (bool success, ) = msg.sender.call{value: amount}("");
            if (!success) {
                // Si falla, restaurar el balance
                pendingReturns[msg.sender] = amount;
                return false;
            }

            emit Withdrawal(msg.sender, amount);
        }

        return true;
    }

    /// @notice Verificar fondos pendientes de retiro
    function checkPendingReturns(address user) external view returns (uint256) {
        return pendingReturns[user];
    }
}
