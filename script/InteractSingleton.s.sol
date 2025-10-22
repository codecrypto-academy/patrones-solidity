// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import {SingletonFactory, GlobalRegistry} from "../src/creational/SingletonPattern.sol";

/// @title Interact with Singleton (Singleton Pattern)
/// @notice Demonstrates ensuring only one instance exists
contract InteractSingleton is Script {
    function run() external {
        uint256 privateKey = vm.envUint("PRIVATE_KEY");
        address user = vm.addr(privateKey);
        address factoryAddress = vm.envAddress("SINGLETON_FACTORY_ADDRESS");

        SingletonFactory factory = SingletonFactory(factoryAddress);

        console.log("===========================================");
        console.log("Demonstrating: Singleton Pattern");
        console.log("===========================================");
        console.log("User:", user);
        console.log("SingletonFactory:", address(factory));
        console.log("");

        vm.startBroadcast(privateKey);

        // 1. Deploy the singleton instance
        console.log(">>> Step 1: Deploying the ONLY instance");
        address singletonAddress = factory.deploySingleton();
        GlobalRegistry registry = GlobalRegistry(singletonAddress);
        console.log("- Singleton deployed at:", singletonAddress);
        console.log("- Is deployed?:", factory.isDeployed());
        console.log("");

        // 2. Verify it's a valid singleton
        console.log(">>> Step 2: Verifying singleton properties");
        console.log("- Is valid instance?:", registry.isValidInstance());
        console.log("- Instance address:", registry.getInstance());
        console.log("- Owner:", registry.owner());
        console.log("");

        // 3. Try to deploy another instance (will fail)
        console.log(">>> Step 3: Attempting to deploy SECOND instance");
        console.log("- This will fail because Singleton already exists!");
        console.log("- Factory prevents multiple deployments");
        console.log("");

        // 4. Add entries to the global registry
        console.log(">>> Step 4: Using the singleton registry");

        // Note: Only factory is owner, so we need to simulate factory calling
        vm.stopBroadcast();
        vm.startPrank(address(factory));

        registry.setEntry("protocol.version", "1.0.0");
        console.log("- Added entry: protocol.version = 1.0.0");

        registry.setEntry("protocol.name", "DesignPatterns");
        console.log("- Added entry: protocol.name = DesignPatterns");

        registry.setEntry("admin.address", "0x1234...5678");
        console.log("- Added entry: admin.address = 0x1234...5678");

        vm.stopPrank();
        vm.startBroadcast(privateKey);
        console.log("");

        // 5. Read entries
        console.log(">>> Step 5: Reading from global registry");
        console.log("- protocol.version:", registry.getEntry("protocol.version"));
        console.log("- protocol.name:", registry.getEntry("protocol.name"));
        console.log("- admin.address:", registry.getEntry("admin.address"));
        console.log("- Total entries:", registry.totalEntries());
        console.log("");

        // 6. Check if entries exist
        console.log(">>> Step 6: Checking entry existence");
        console.log("- Has 'protocol.version'?:", registry.hasEntry("protocol.version"));
        console.log("- Has 'nonexistent.key'?:", registry.hasEntry("nonexistent.key"));
        console.log("");

        // 7. Update an entry
        vm.stopBroadcast();
        vm.prank(address(factory));
        registry.setEntry("protocol.version", "2.0.0");
        vm.startBroadcast(privateKey);

        console.log(">>> Step 7: Updating entry");
        console.log("- Updated protocol.version to:", registry.getEntry("protocol.version"));
        console.log("- Total entries (unchanged):", registry.totalEntries());
        console.log("");

        console.log("KEY CONCEPT:");
        console.log("Singleton Pattern ensures only ONE instance of a contract exists");
        console.log("on the blockchain. Perfect for global registries, configuration");
        console.log("managers, or shared state that must be unique across the system.");

        vm.stopBroadcast();
    }
}
