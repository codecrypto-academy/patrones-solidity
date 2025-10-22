// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import {Bank} from "../src/security/ChecksEffectsInteractions.sol";

/// @title Interact with Bank (Checks-Effects-Interactions Pattern)
/// @notice Demonstrates the Checks-Effects-Interactions pattern to prevent reentrancy
contract InteractBank is Script {
    function run() external {
        uint256 privateKey = vm.envUint("PRIVATE_KEY");
        address user = vm.addr(privateKey);
        address bankAddress = vm.envAddress("BANK_ADDRESS");

        Bank bank = Bank(bankAddress);

        console.log("===========================================");
        console.log("Demonstrating: Checks-Effects-Interactions Pattern");
        console.log("===========================================");
        console.log("User:", user);
        console.log("Bank:", address(bank));
        console.log("User Balance:", user.balance / 1e18, "ETH");
        console.log("");

        vm.startBroadcast(privateKey);

        // 1. Deposit funds
        console.log(">>> Step 1: Depositing 2 ETH...");
        bank.deposit{value: 2 ether}();
        console.log("- Deposited: 2 ETH");
        console.log("- Bank Balance for user:", bank.balances(user) / 1e18, "ETH");
        console.log("- Contract Total Balance:", bank.getContractBalance() / 1e18, "ETH");
        console.log("");

        // 2. Deposit more funds
        console.log(">>> Step 2: Depositing 1 more ETH...");
        bank.deposit{value: 1 ether}();
        console.log("- Total Deposited: 3 ETH");
        console.log("- Bank Balance for user:", bank.balances(user) / 1e18, "ETH");
        console.log("");

        // 3. Withdraw some funds
        console.log(">>> Step 3: Withdrawing 1 ETH...");
        bank.withdraw(1 ether);
        console.log("- Withdrawn: 1 ETH");
        console.log("- Bank Balance for user:", bank.balances(user) / 1e18, "ETH");
        console.log("- User ETH Balance:", user.balance / 1e18, "ETH");
        console.log("");

        // 4. Check final state
        console.log(">>> Final State:");
        console.log("- User balance in Bank:", bank.balances(user) / 1e18, "ETH");
        console.log("- Contract Total Balance:", bank.getContractBalance() / 1e18, "ETH");
        console.log("");

        console.log("KEY CONCEPT:");
        console.log("The Checks-Effects-Interactions pattern ensures:");
        console.log("1. CHECKS: Validate conditions (require statements)");
        console.log("2. EFFECTS: Update state variables");
        console.log("3. INTERACTIONS: Make external calls");
        console.log("This order prevents reentrancy attacks!");

        vm.stopBroadcast();
    }
}
