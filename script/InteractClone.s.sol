// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import {VaultFactory, VaultImplementation} from "../src/advanced/ClonePattern.sol";

/// @title Interact with VaultFactory (Clone Pattern / EIP-1167)
/// @notice Demonstrates gas-efficient contract cloning
contract InteractClone is Script {
    function run() external {
        uint256 privateKey = vm.envUint("PRIVATE_KEY");
        address owner = vm.addr(privateKey);
        address factoryAddress = vm.envAddress("VAULT_FACTORY_ADDRESS");

        VaultFactory factory = VaultFactory(factoryAddress);

        console.log("===========================================");
        console.log("Demonstrating: Clone Pattern (EIP-1167)");
        console.log("===========================================");
        console.log("Owner:", owner);
        console.log("VaultFactory:", address(factory));
        console.log("");

        vm.startBroadcast(privateKey);

        // 1. Check master implementation
        console.log(">>> Step 1: Master Implementation");
        address masterImpl = factory.getImplementation();
        console.log("- Master deployed once at:", masterImpl);
        console.log("- All clones will delegate to this address");
        console.log("");

        // 2. Create first vault (clone)
        console.log(">>> Step 2: Creating first vault clone");
        uint256 gasBefore = gasleft();
        address vault1 = factory.createVault("Personal Savings");
        uint256 gasUsed = gasBefore - gasleft();

        console.log("- Vault1 deployed at:", vault1);
        console.log("- Gas used for clone:", gasUsed);
        console.log("- This is MUCH cheaper than deploying full contract!");
        console.log("");

        // 3. Use vault1
        console.log(">>> Step 3: Using Vault1");
        VaultImplementation v1 = VaultImplementation(vault1);
        console.log("- Name:", v1.vaultName());
        console.log("- Owner:", v1.owner());

        v1.deposit{value: 2 ether}();
        console.log("- Deposited: 2 ETH");
        console.log("- Balance:", v1.getBalance(owner) / 1e18, "ETH");
        console.log("");

        // 4. Create second vault
        console.log(">>> Step 4: Creating second vault clone");
        address vault2 = factory.createVault("Emergency Fund");
        VaultImplementation v2 = VaultImplementation(vault2);

        console.log("- Vault2 deployed at:", vault2);
        console.log("- Name:", v2.vaultName());
        console.log("");

        // 5. Use vault2
        console.log(">>> Step 5: Using Vault2");
        v2.deposit{value: 5 ether}();
        console.log("- Deposited: 5 ETH");
        console.log("- Vault2 Balance:", v2.getBalance(owner) / 1e18, "ETH");
        console.log("");

        // 6. Demonstrate independent state
        console.log(">>> Step 6: Each clone has independent state");
        console.log("- Vault1 name:", v1.vaultName());
        console.log("- Vault1 balance:", v1.getBalance(owner) / 1e18, "ETH");
        console.log("- Vault2 name:", v2.vaultName());
        console.log("- Vault2 balance:", v2.getBalance(owner) / 1e18, "ETH");
        console.log("- Same logic, different storage!");
        console.log("");

        // 7. Create third vault
        console.log(">>> Step 7: Creating third vault clone");
        address vault3 = factory.createVault("Vacation Fund");
        VaultImplementation v3 = VaultImplementation(vault3);
        v3.deposit{value: 1 ether}();
        console.log("- Vault3:", vault3);
        console.log("- Deposited: 1 ETH");
        console.log("");

        // 8. Factory statistics
        console.log(">>> Step 8: Factory statistics");
        console.log("- Total vaults created:", factory.getTotalVaults());
        address[] memory userVaults = factory.getUserVaults(owner);
        console.log("- Vaults owned by user:", userVaults.length);
        console.log("");

        console.log(">>> All user vaults:");
        for (uint256 i = 0; i < userVaults.length; i++) {
            VaultImplementation vault = VaultImplementation(userVaults[i]);
            console.log("- Vault", i + 1, ":", userVaults[i]);
            console.log("  Name:", vault.vaultName());
            console.log("  Balance:", vault.totalDeposits() / 1e18, "ETH");
        }
        console.log("");

        // 9. Demonstrate withdrawal
        console.log(">>> Step 9: Withdrawing from Vault1");
        v1.withdraw(1 ether);
        console.log("- Withdrawn: 1 ETH from Vault1");
        console.log("");

        console.log("KEY CONCEPT:");
        console.log("Clone Pattern (EIP-1167) creates minimal proxy contracts that");
        console.log("delegatecall to a master implementation. Deployment costs ~10x");
        console.log("less gas than full contracts! Each clone has independent state");
        console.log("but shares the same code. Perfect for creating many similar");
        console.log("contracts (tokens, vaults, accounts, etc.).");

        vm.stopBroadcast();
    }
}
