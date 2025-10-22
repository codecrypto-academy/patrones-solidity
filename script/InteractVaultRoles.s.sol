// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import {VaultWithRoles} from "../src/security/AccessRestriction.sol";

/// @title Interact with VaultWithRoles (Access Restriction Pattern)
/// @notice Demonstrates role-based access control
contract InteractVaultRoles is Script {
    function run() external {
        uint256 privateKey = vm.envUint("PRIVATE_KEY");
        address owner = vm.addr(privateKey);
        address vaultAddress = vm.envAddress("VAULT_WITH_ROLES_ADDRESS");

        VaultWithRoles vault = VaultWithRoles(payable(vaultAddress));

        console.log("===========================================");
        console.log("Demonstrating: Access Restriction Pattern");
        console.log("===========================================");
        console.log("Owner:", owner);
        console.log("Vault:", address(vault));
        console.log("");

        vm.startBroadcast(privateKey);

        // Create mock addresses for roles
        address admin = address(0x1111);
        address operator = address(0x2222);
        address regularUser = address(0x3333);

        // 1. Add an admin (only owner can do this)
        console.log(">>> Step 1: Owner adds an Admin");
        vault.addAdmin(admin);
        console.log("- Admin added:", admin);
        console.log("- Is Admin?:", vault.admins(admin));
        console.log("");

        // 2. Add an operator (owner or admin can do this)
        console.log(">>> Step 2: Owner adds an Operator");
        vault.addOperator(operator);
        console.log("- Operator added:", operator);
        console.log("- Is Operator?:", vault.operators(operator));
        console.log("");

        // 3. Deposit funds (anyone can do this)
        console.log(">>> Step 3: Depositing 5 ETH to vault");
        vault.depositFunds{value: 5 ether}();
        console.log("- Deposited: 5 ETH");
        console.log("- Total Funds:", vault.totalFunds() / 1e18, "ETH");
        console.log("- Vault Balance:", address(vault).balance / 1e18, "ETH");
        console.log("");

        // 4. Demonstrate role hierarchy
        console.log(">>> Step 4: Role Hierarchy");
        console.log("- Owner can:", "Everything");
        console.log("- Admin can:", "Manage operators, withdraw funds");
        console.log("- Operator can:", "Withdraw funds");
        console.log("- Regular User can:", "Only deposit funds");
        console.log("");

        // 5. Remove operator
        console.log(">>> Step 5: Owner removes Operator");
        vault.removeOperator(operator);
        console.log("- Operator removed:", operator);
        console.log("- Is still Operator?:", vault.operators(operator));
        console.log("");

        console.log("KEY CONCEPT:");
        console.log("Access Restriction pattern implements role-based access control");
        console.log("using modifiers (onlyOwner, onlyAdmin, onlyOperator).");
        console.log("This ensures only authorized addresses can execute critical functions.");

        vm.stopBroadcast();
    }
}
