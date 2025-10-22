// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {TokenFactory, SimpleToken} from "../src/creational/FactoryPattern.sol";
import {GlobalRegistry, SingletonFactory} from "../src/creational/SingletonPattern.sol";

contract FactoryPatternTest is Test {
    TokenFactory public factory;
    address public user1;
    address public user2;

    function setUp() public {
        factory = new TokenFactory();
        user1 = address(0x1);
        user2 = address(0x2);
    }

    function test_CreateToken() public {
        vm.prank(user1);
        address tokenAddress = factory.createToken("MyToken", "MTK", 1000000);

        assertTrue(tokenAddress != address(0));

        SimpleToken token = SimpleToken(tokenAddress);
        assertEq(token.name(), "MyToken");
        assertEq(token.symbol(), "MTK");
        assertEq(token.totalSupply(), 1000000);
        // Creator will be user1
        assertEq(token.creator(), user1);
    }

    function test_CreateMultipleTokens() public {
        vm.prank(user1);
        factory.createToken("Token1", "TK1", 1000);

        vm.prank(user1);
        factory.createToken("Token2", "TK2", 2000);

        address[] memory userTokens = factory.getUserTokens(user1);
        assertEq(userTokens.length, 2);
    }

    function test_GetTotalTokensCreated() public {
        vm.prank(user1);
        factory.createToken("Token1", "TK1", 1000);

        vm.prank(user2);
        factory.createToken("Token2", "TK2", 2000);

        assertEq(factory.getTotalTokensCreated(), 2);
    }

    function test_TokenTransfer() public {
        // Create token as user1
        vm.prank(user1);
        address tokenAddress = factory.createToken("MyToken", "MTK", 1000);

        SimpleToken token = SimpleToken(tokenAddress);

        // Transfer tokens from user1 to user2
        vm.prank(user1);
        bool success = token.transfer(user2, 100);
        require(success, "Transfer failed");

        assertEq(token.balanceOf(user1), 900);
        assertEq(token.balanceOf(user2), 100);
    }
}

contract SingletonPatternTest is Test {
    SingletonFactory public factory;
    address public user1;

    function setUp() public {
        factory = new SingletonFactory();
        user1 = address(0x1);
    }

    function test_DeploySingleton() public {
        address singletonAddress = factory.deploySingleton();

        assertTrue(singletonAddress != address(0));
        assertTrue(factory.isDeployed());
        assertEq(factory.getSingletonInstance(), singletonAddress);
    }

    function test_RevertWhen_DeployMultipleSingletons() public {
        factory.deploySingleton();
        vm.expectRevert("Singleton already deployed");
        factory.deploySingleton(); // Should fail
    }

    function test_SingletonFunctionality() public {
        address singletonAddress = factory.deploySingleton();
        GlobalRegistry registry = GlobalRegistry(singletonAddress);

        assertTrue(registry.isValidInstance());
        assertEq(registry.getInstance(), singletonAddress);
    }

    function test_SetAndGetEntry() public {
        address singletonAddress = factory.deploySingleton();
        GlobalRegistry registry = GlobalRegistry(singletonAddress);

        // The owner of the singleton is the factory (msg.sender during deployment)
        vm.prank(address(factory));
        registry.setEntry("key1", "value1");

        assertEq(registry.getEntry("key1"), "value1");
        assertTrue(registry.hasEntry("key1"));
        assertEq(registry.totalEntries(), 1);
    }

    function test_UpdateEntry() public {
        address singletonAddress = factory.deploySingleton();
        GlobalRegistry registry = GlobalRegistry(singletonAddress);

        vm.startPrank(address(factory));
        registry.setEntry("key1", "value1");
        registry.setEntry("key1", "value2");
        vm.stopPrank();

        assertEq(registry.getEntry("key1"), "value2");
        assertEq(registry.totalEntries(), 1);
    }
}
