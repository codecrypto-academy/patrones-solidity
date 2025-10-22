// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {Diamond, UserManagementFacet, BalanceManagementFacet} from "../src/advanced/DiamondPattern.sol";
import {VaultFactory, VaultImplementation} from "../src/advanced/ClonePattern.sol";

contract DiamondPatternTest is Test {
    Diamond public diamond;
    UserManagementFacet public userFacet;
    BalanceManagementFacet public balanceFacet;
    address public owner;
    address public user1;

    function setUp() public {
        owner = address(this);
        user1 = address(0x1);

        vm.deal(user1, 10 ether);

        diamond = new Diamond(owner);
        userFacet = new UserManagementFacet();
        balanceFacet = new BalanceManagementFacet();
    }

    function test_AddUserFacet() public {
        bytes4[] memory selectors = new bytes4[](5);
        selectors[0] = UserManagementFacet.registerUser.selector;
        selectors[1] = UserManagementFacet.updateUserName.selector;
        selectors[2] = UserManagementFacet.getUserName.selector;
        selectors[3] = UserManagementFacet.isUserRegistered.selector;
        selectors[4] = UserManagementFacet.getTotalUsers.selector;

        diamond.addFacet(address(userFacet), selectors);

        assertEq(diamond.getFacetAddress(selectors[0]), address(userFacet));
    }

    function test_UseUserFacet() public {
        bytes4[] memory selectors = new bytes4[](5);
        selectors[0] = UserManagementFacet.registerUser.selector;
        selectors[1] = UserManagementFacet.updateUserName.selector;
        selectors[2] = UserManagementFacet.getUserName.selector;
        selectors[3] = UserManagementFacet.isUserRegistered.selector;
        selectors[4] = UserManagementFacet.getTotalUsers.selector;

        diamond.addFacet(address(userFacet), selectors);

        UserManagementFacet diamondAsUserFacet = UserManagementFacet(address(diamond));

        vm.prank(user1);
        diamondAsUserFacet.registerUser("Alice");

        assertEq(diamondAsUserFacet.getUserName(user1), "Alice");
        assertTrue(diamondAsUserFacet.isUserRegistered(user1));
        assertEq(diamondAsUserFacet.getTotalUsers(), 1);
    }

    function test_AddBalanceFacet() public {
        bytes4[] memory selectors = new bytes4[](5);
        selectors[0] = BalanceManagementFacet.deposit.selector;
        selectors[1] = BalanceManagementFacet.withdraw.selector;
        selectors[2] = BalanceManagementFacet.transfer.selector;
        selectors[3] = BalanceManagementFacet.getBalance.selector;
        selectors[4] = BalanceManagementFacet.getTotalBalance.selector;

        diamond.addFacet(address(balanceFacet), selectors);

        BalanceManagementFacet diamondAsBalanceFacet = BalanceManagementFacet(
            payable(address(diamond))
        );

        vm.prank(user1);
        diamondAsBalanceFacet.deposit{value: 1 ether}();

        assertEq(diamondAsBalanceFacet.getBalance(user1), 1 ether);
    }

    function test_MultipleFacets() public {
        // Add user facet
        bytes4[] memory userSelectors = new bytes4[](5);
        userSelectors[0] = UserManagementFacet.registerUser.selector;
        userSelectors[1] = UserManagementFacet.updateUserName.selector;
        userSelectors[2] = UserManagementFacet.getUserName.selector;
        userSelectors[3] = UserManagementFacet.isUserRegistered.selector;
        userSelectors[4] = UserManagementFacet.getTotalUsers.selector;

        diamond.addFacet(address(userFacet), userSelectors);

        // Add balance facet
        bytes4[] memory balanceSelectors = new bytes4[](5);
        balanceSelectors[0] = BalanceManagementFacet.deposit.selector;
        balanceSelectors[1] = BalanceManagementFacet.withdraw.selector;
        balanceSelectors[2] = BalanceManagementFacet.transfer.selector;
        balanceSelectors[3] = BalanceManagementFacet.getBalance.selector;
        balanceSelectors[4] = BalanceManagementFacet.getTotalBalance.selector;

        diamond.addFacet(address(balanceFacet), balanceSelectors);

        // Use both facets
        UserManagementFacet diamondAsUserFacet = UserManagementFacet(address(diamond));
        BalanceManagementFacet diamondAsBalanceFacet = BalanceManagementFacet(
            payable(address(diamond))
        );

        vm.startPrank(user1);
        diamondAsUserFacet.registerUser("Alice");
        diamondAsBalanceFacet.deposit{value: 2 ether}();
        vm.stopPrank();

        assertEq(diamondAsUserFacet.getUserName(user1), "Alice");
        assertEq(diamondAsBalanceFacet.getBalance(user1), 2 ether);
    }
}

contract ClonePatternTest is Test {
    VaultFactory public factory;
    address public user1;
    address public user2;

    function setUp() public {
        factory = new VaultFactory();
        user1 = address(0x1);
        user2 = address(0x2);

        vm.deal(user1, 10 ether);
        vm.deal(user2, 10 ether);
    }

    function test_CreateVault() public {
        vm.prank(user1);
        address vaultAddress = factory.createVault("MyVault");

        assertTrue(vaultAddress != address(0));

        VaultImplementation vault = VaultImplementation(vaultAddress);
        assertEq(vault.owner(), user1);
        assertEq(vault.vaultName(), "MyVault");
    }

    function test_VaultDeposit() public {
        vm.prank(user1);
        address vaultAddress = factory.createVault("MyVault");

        VaultImplementation vault = VaultImplementation(vaultAddress);

        vm.prank(user1);
        vault.deposit{value: 1 ether}();

        assertEq(vault.getBalance(user1), 1 ether);
        assertEq(vault.totalDeposits(), 1 ether);
    }

    function test_VaultWithdraw() public {
        vm.prank(user1);
        address vaultAddress = factory.createVault("MyVault");

        VaultImplementation vault = VaultImplementation(vaultAddress);

        vm.prank(user1);
        vault.deposit{value: 2 ether}();

        vm.prank(user1);
        vault.withdraw(1 ether);

        assertEq(vault.getBalance(user1), 1 ether);
        assertEq(user1.balance, 9 ether);
    }

    function test_MultipleVaults() public {
        vm.prank(user1);
        factory.createVault("Vault1");

        vm.prank(user1);
        factory.createVault("Vault2");

        address[] memory userVaults = factory.getUserVaults(user1);
        assertEq(userVaults.length, 2);
    }

    function test_GetImplementation() public view {
        address impl = factory.getImplementation();

        // Just verify the implementation is set
        assertTrue(impl != address(0));
    }

    function test_IndependentVaultState() public {
        vm.prank(user1);
        address vault1 = factory.createVault("Vault1");

        vm.prank(user2);
        address vault2 = factory.createVault("Vault2");

        VaultImplementation v1 = VaultImplementation(vault1);
        VaultImplementation v2 = VaultImplementation(vault2);

        vm.prank(user1);
        v1.deposit{value: 1 ether}();

        vm.prank(user2);
        v2.deposit{value: 2 ether}();

        assertEq(v1.getBalance(user1), 1 ether);
        assertEq(v1.getBalance(user2), 0);
        assertEq(v2.getBalance(user2), 2 ether);
        assertEq(v2.getBalance(user1), 0);
    }

    function test_GetTotalVaults() public {
        vm.prank(user1);
        factory.createVault("Vault1");

        vm.prank(user2);
        factory.createVault("Vault2");

        assertEq(factory.getTotalVaults(), 2);
    }
}
