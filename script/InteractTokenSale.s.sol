// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import {TokenSale} from "../src/security/EmergencyStop.sol";

/// @title Interact with TokenSale (Emergency Stop Pattern)
/// @notice Demonstrates the circuit breaker pattern
contract InteractTokenSale is Script {
    function run() external {
        uint256 privateKey = vm.envUint("PRIVATE_KEY");
        address owner = vm.addr(privateKey);
        address tokenSaleAddress = vm.envAddress("TOKEN_SALE_ADDRESS");

        TokenSale sale = TokenSale(payable(tokenSaleAddress));

        console.log("===========================================");
        console.log("Demonstrating: Emergency Stop (Circuit Breaker) Pattern");
        console.log("===========================================");
        console.log("Owner:", owner);
        console.log("TokenSale:", address(sale));
        console.log("");

        vm.startBroadcast(privateKey);

        // 1. Check initial state
        console.log(">>> Step 1: Initial State");
        console.log("- Is Paused?:", sale.paused());
        console.log("- Token Price:", sale.tokenPrice());
        console.log("");

        // 2. Buy tokens (normal operation)
        console.log(">>> Step 2: Buying 100 tokens (0.1 ETH)");
        sale.buyTokens{value: 0.1 ether}(100);
        console.log("- Tokens purchased: 100");
        console.log("- Token Balance:", sale.tokenBalance(owner));
        console.log("- Total Tokens Sold:", sale.totalTokensSold());
        console.log("");

        // 3. Pause the contract (emergency)
        console.log(">>> Step 3: EMERGENCY! Pausing contract...");
        sale.pause();
        console.log("- Contract Paused:", sale.paused());
        console.log("- All buy/sell operations are now blocked!");
        console.log("");

        // 4. Try to buy tokens while paused (will fail in real scenario)
        console.log(">>> Step 4: Attempting to buy tokens while paused");
        console.log("- This would revert with 'Contract is paused'");
        console.log("- Users are protected from potentially exploited functions");
        console.log("");

        // 5. Unpause the contract
        console.log(">>> Step 5: Emergency resolved, unpausing contract...");
        sale.unpause();
        console.log("- Contract Unpaused:", sale.paused());
        console.log("- Normal operations resumed");
        console.log("");

        // 6. Buy more tokens after unpause
        console.log(">>> Step 6: Buying 50 more tokens (0.05 ETH)");
        sale.buyTokens{value: 0.05 ether}(50);
        console.log("- Tokens purchased: 50");
        console.log("- Total Token Balance:", sale.tokenBalance(owner));
        console.log("- Total Tokens Sold:", sale.totalTokensSold());
        console.log("");

        console.log("KEY CONCEPT:");
        console.log("Emergency Stop (Circuit Breaker) allows pausing critical");
        console.log("functions during attacks or bugs. Only the owner can pause/unpause.");
        console.log("This is essential for security in production contracts!");

        vm.stopBroadcast();
    }
}
