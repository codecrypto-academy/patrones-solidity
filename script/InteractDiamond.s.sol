// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import {Diamond, UserManagementFacet, BalanceManagementFacet} from "../src/advanced/DiamondPattern.sol";

/// @title Interact with Diamond (Diamond Pattern / EIP-2535)
/// @notice Demonstrates modular unlimited contract size
contract InteractDiamond is Script {
    function run() external {
        uint256 privateKey = vm.envUint("PRIVATE_KEY");
        address owner = vm.addr(privateKey);
        address diamondAddress = vm.envAddress("DIAMOND_ADDRESS");
        address userFacetAddress = vm.envAddress("USER_FACET_ADDRESS");
        address balanceFacetAddress = vm.envAddress("BALANCE_FACET_ADDRESS");

        Diamond diamond = Diamond(payable(diamondAddress));

        console.log("===========================================");
        console.log("Demonstrating: Diamond Pattern (EIP-2535)");
        console.log("===========================================");
        console.log("Owner:", owner);
        console.log("Diamond:", address(diamond));
        console.log("");

        vm.startBroadcast(privateKey);

        // 1. Add UserManagement Facet
        console.log(">>> Step 1: Adding UserManagement Facet");
        bytes4[] memory userSelectors = new bytes4[](5);
        userSelectors[0] = UserManagementFacet.registerUser.selector;
        userSelectors[1] = UserManagementFacet.updateUserName.selector;
        userSelectors[2] = UserManagementFacet.getUserName.selector;
        userSelectors[3] = UserManagementFacet.isUserRegistered.selector;
        userSelectors[4] = UserManagementFacet.getTotalUsers.selector;

        diamond.addFacet(userFacetAddress, userSelectors);
        console.log("- UserManagement Facet added");
        console.log("- Facet address:", userFacetAddress);
        console.log("- Functions added:", userSelectors.length);
        console.log("");

        // 2. Add BalanceManagement Facet
        console.log(">>> Step 2: Adding BalanceManagement Facet");
        bytes4[] memory balanceSelectors = new bytes4[](5);
        balanceSelectors[0] = BalanceManagementFacet.deposit.selector;
        balanceSelectors[1] = BalanceManagementFacet.withdraw.selector;
        balanceSelectors[2] = BalanceManagementFacet.transfer.selector;
        balanceSelectors[3] = BalanceManagementFacet.getBalance.selector;
        balanceSelectors[4] = BalanceManagementFacet.getTotalBalance.selector;

        diamond.addFacet(balanceFacetAddress, balanceSelectors);
        console.log("- BalanceManagement Facet added");
        console.log("- Facet address:", balanceFacetAddress);
        console.log("- Functions added:", balanceSelectors.length);
        console.log("");

        // 3. Use UserManagement Facet through Diamond
        console.log(">>> Step 3: Using UserManagement Facet");
        UserManagementFacet diamondAsUserFacet = UserManagementFacet(address(diamond));

        diamondAsUserFacet.registerUser("Alice");
        console.log("- Registered user: Alice");
        console.log("- User name:", diamondAsUserFacet.getUserName(owner));
        console.log("- Is registered?:", diamondAsUserFacet.isUserRegistered(owner));
        console.log("- Total users:", diamondAsUserFacet.getTotalUsers());
        console.log("");

        // 4. Use BalanceManagement Facet through Diamond
        console.log(">>> Step 4: Using BalanceManagement Facet");
        BalanceManagementFacet diamondAsBalanceFacet = BalanceManagementFacet(
            payable(address(diamond))
        );

        diamondAsBalanceFacet.deposit{value: 3 ether}();
        console.log("- Deposited: 3 ETH");
        console.log("- User balance:", diamondAsBalanceFacet.getBalance(owner) / 1e18, "ETH");
        console.log("- Total balance:", diamondAsBalanceFacet.getTotalBalance() / 1e18, "ETH");
        console.log("");

        // 5. Demonstrate both facets working together
        console.log(">>> Step 5: Both facets working through same Diamond");

        // Create another user
        address user2 = address(0xEEEE);
        vm.deal(user2, 10 ether);

        vm.stopBroadcast();
        vm.startPrank(user2);

        diamondAsUserFacet.registerUser("Bob");
        diamondAsBalanceFacet.deposit{value: 2 ether}();

        vm.stopPrank();
        vm.startBroadcast(privateKey);

        console.log("- User2 registered as:", diamondAsUserFacet.getUserName(user2));
        console.log("- User2 balance:", diamondAsBalanceFacet.getBalance(user2) / 1e18, "ETH");
        console.log("- Total users:", diamondAsUserFacet.getTotalUsers());
        console.log("- Total balance:", diamondAsBalanceFacet.getTotalBalance() / 1e18, "ETH");
        console.log("");

        // 6. Transfer between users
        console.log(">>> Step 6: Transferring funds");
        diamondAsBalanceFacet.transfer(user2, 1 ether);
        console.log("- Transferred 1 ETH from Alice to Bob");
        console.log("- Alice balance:", diamondAsBalanceFacet.getBalance(owner) / 1e18, "ETH");
        console.log("- Bob balance:", diamondAsBalanceFacet.getBalance(user2) / 1e18, "ETH");
        console.log("");

        // 7. Show all function selectors
        console.log(">>> Step 7: Diamond function registry");
        bytes4[] memory allSelectors = diamond.getAllSelectors();
        console.log("- Total functions registered:", allSelectors.length);
        console.log("- Diamond routes each call to correct facet using delegatecall");
        console.log("");

        console.log("KEY CONCEPT:");
        console.log("Diamond Pattern (EIP-2535) allows UNLIMITED contract size by");
        console.log("splitting logic into multiple facets (modules). The Diamond");
        console.log("routes function calls to the correct facet using delegatecall,");
        console.log("with all facets sharing the same storage. Perfect for complex");
        console.log("protocols that exceed the 24KB contract size limit!");

        vm.stopBroadcast();
    }
}
