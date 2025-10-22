// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import {TokenFactory, SimpleToken} from "../src/creational/FactoryPattern.sol";

/// @title Interact with TokenFactory (Factory Pattern)
/// @notice Demonstrates creating multiple contract instances
contract InteractFactory is Script {
    function run() external {
        uint256 privateKey = vm.envUint("PRIVATE_KEY");
        address user = vm.addr(privateKey);
        address factoryAddress = vm.envAddress("TOKEN_FACTORY_ADDRESS");

        TokenFactory factory = TokenFactory(factoryAddress);

        console.log("===========================================");
        console.log("Demonstrating: Factory Pattern");
        console.log("===========================================");
        console.log("User:", user);
        console.log("TokenFactory:", address(factory));
        console.log("");

        vm.startBroadcast(privateKey);

        // 1. Create first token
        console.log(">>> Step 1: Creating first token (MyToken)");
        address token1Address = factory.createToken("MyToken", "MTK", 1000000);
        SimpleToken token1 = SimpleToken(token1Address);
        console.log("- Token1 deployed at:", token1Address);
        console.log("- Name:", token1.name());
        console.log("- Symbol:", token1.symbol());
        console.log("- Total Supply:", token1.totalSupply());
        console.log("- Creator balance:", token1.balanceOf(user));
        console.log("");

        // 2. Create second token
        console.log(">>> Step 2: Creating second token (GameCoin)");
        address token2Address = factory.createToken("GameCoin", "GAME", 5000000);
        SimpleToken token2 = SimpleToken(token2Address);
        console.log("- Token2 deployed at:", token2Address);
        console.log("- Name:", token2.name());
        console.log("- Symbol:", token2.symbol());
        console.log("- Total Supply:", token2.totalSupply());
        console.log("");

        // 3. Create third token
        console.log(">>> Step 3: Creating third token (RewardPoints)");
        address token3Address = factory.createToken("RewardPoints", "RWD", 10000000);
        SimpleToken token3 = SimpleToken(token3Address);
        console.log("- Token3 deployed at:", token3Address);
        console.log("- Name:", token3.name());
        console.log("- Symbol:", token3.symbol());
        console.log("");

        // 4. Check factory statistics
        console.log(">>> Step 4: Factory Statistics");
        console.log("- Total tokens created:", factory.getTotalTokensCreated());
        address[] memory userTokens = factory.getUserTokens(user);
        console.log("- Tokens created by user:", userTokens.length);
        console.log("");

        // 5. Demonstrate token transfer
        address recipient = address(0xDDDD);
        console.log(">>> Step 5: Transferring tokens from Token1");
        token1.transfer(recipient, 1000);
        console.log("- Transferred 1000 MTK to:", recipient);
        console.log("- User balance:", token1.balanceOf(user));
        console.log("- Recipient balance:", token1.balanceOf(recipient));
        console.log("");

        // 6. List all deployed tokens
        console.log(">>> Step 6: All deployed tokens:");
        address[] memory allTokens = factory.getDeployedTokens();
        for (uint256 i = 0; i < allTokens.length; i++) {
            SimpleToken token = SimpleToken(allTokens[i]);
            console.log("- Token", i + 1, ":", allTokens[i]);
            console.log("  Name:", token.name());
            console.log("  Symbol:", token.symbol());
        }
        console.log("");

        console.log("KEY CONCEPT:");
        console.log("Factory Pattern allows creating multiple instances of similar");
        console.log("contracts programmatically. Perfect for token launches, NFT");
        console.log("collections, or any scenario requiring multiple contract copies.");

        vm.stopBroadcast();
    }
}
