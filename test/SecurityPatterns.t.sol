// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {Bank} from "../src/security/ChecksEffectsInteractions.sol";
import {VaultWithRoles} from "../src/security/AccessRestriction.sol";
import {TokenSale} from "../src/security/EmergencyStop.sol";
import {Auction} from "../src/security/WithdrawalPattern.sol";

contract BankTest is Test {
    Bank public bank;
    address public user1;
    address public user2;

    function setUp() public {
        bank = new Bank();
        user1 = address(0x1);
        user2 = address(0x2);

        vm.deal(user1, 10 ether);
        vm.deal(user2, 10 ether);
    }

    function test_Deposit() public {
        vm.prank(user1);
        bank.deposit{value: 1 ether}();

        assertEq(bank.balances(user1), 1 ether);
        assertEq(bank.getContractBalance(), 1 ether);
    }

    function test_Withdraw() public {
        vm.prank(user1);
        bank.deposit{value: 2 ether}();

        vm.prank(user1);
        bank.withdraw(1 ether);

        assertEq(bank.balances(user1), 1 ether);
        assertEq(user1.balance, 9 ether);
    }

    function test_RevertWhen_WithdrawInsufficientBalance() public {
        vm.prank(user1);
        vm.expectRevert("Insufficient balance");
        bank.withdraw(1 ether);
    }
}

contract VaultWithRolesTest is Test {
    VaultWithRoles public vault;
    address public owner;
    address public admin;
    address public operator;
    address public user;

    function setUp() public {
        owner = address(this);
        admin = address(0x1);
        operator = address(0x2);
        user = address(0x3);

        vault = new VaultWithRoles();

        vm.deal(admin, 10 ether);
        vm.deal(operator, 10 ether);
        vm.deal(user, 10 ether);
    }

    function test_AddAdmin() public {
        vault.addAdmin(admin);
        assertTrue(vault.admins(admin));
    }

    function test_AddOperator() public {
        vault.addAdmin(admin);

        vm.prank(admin);
        vault.addOperator(operator);

        assertTrue(vault.operators(operator));
    }

    function test_DepositFunds() public {
        vm.prank(user);
        vault.depositFunds{value: 1 ether}();

        assertEq(vault.totalFunds(), 1 ether);
    }

    function test_WithdrawFundsAsOperator() public {
        vault.addAdmin(admin);

        vm.prank(admin);
        vault.addOperator(operator);

        vm.prank(user);
        vault.depositFunds{value: 2 ether}();

        vm.prank(operator);
        vault.withdrawFunds(1 ether);

        assertEq(operator.balance, 11 ether);
    }

    function test_RevertWhen_WithdrawFundsAsUser() public {
        vm.prank(user);
        vault.depositFunds{value: 1 ether}();

        vm.prank(user);
        vm.expectRevert("Only operator can call this");
        vault.withdrawFunds(1 ether);
    }
}

contract TokenSaleTest is Test {
    TokenSale public sale;
    address public owner;
    address public buyer;

    function setUp() public {
        owner = address(this);
        sale = new TokenSale();
        buyer = address(0x1);

        vm.deal(buyer, 10 ether);
    }

    function test_BuyTokens() public {
        vm.prank(buyer);
        sale.buyTokens{value: 0.01 ether}(10);

        assertEq(sale.tokenBalance(buyer), 10);
    }

    function test_PauseAndUnpause() public {
        sale.pause();
        assertTrue(sale.paused());

        sale.unpause();
        assertFalse(sale.paused());
    }

    function test_RevertWhen_BuyTokensWhenPaused() public {
        sale.pause();

        vm.prank(buyer);
        vm.expectRevert("Contract is paused");
        sale.buyTokens{value: 0.01 ether}(10);
    }

    function test_RedeemTokens() public {
        vm.prank(buyer);
        sale.buyTokens{value: 0.01 ether}(10);

        vm.prank(buyer);
        sale.redeemTokens(5);

        assertEq(sale.tokenBalance(buyer), 5);
        assertEq(buyer.balance, 9.995 ether);
    }
}

contract AuctionTest is Test {
    Auction public auction;
    address public owner;
    address public bidder1;
    address public bidder2;

    // Allow test contract to receive ETH
    receive() external payable {}

    function setUp() public {
        owner = address(this);
        auction = new Auction();
        bidder1 = address(0x1);
        bidder2 = address(0x2);

        vm.deal(bidder1, 10 ether);
        vm.deal(bidder2, 10 ether);
    }

    function test_PlaceBid() public {
        vm.prank(bidder1);
        auction.bid{value: 1 ether}();

        assertEq(auction.highestBidder(), bidder1);
        assertEq(auction.highestBid(), 1 ether);
    }

    function test_OutbidAndWithdraw() public {
        vm.prank(bidder1);
        auction.bid{value: 1 ether}();

        vm.prank(bidder2);
        auction.bid{value: 2 ether}();

        assertEq(auction.highestBidder(), bidder2);
        assertEq(auction.pendingReturns(bidder1), 1 ether);

        vm.prank(bidder1);
        auction.withdraw();

        assertEq(bidder1.balance, 10 ether);
    }

    function test_EndAuction() public {
        // Give contract balance to owner to allow transfer
        vm.deal(owner, 10 ether);

        vm.prank(bidder1);
        auction.bid{value: 1 ether}();

        uint256 ownerBalanceBefore = owner.balance;
        auction.endAuction();

        assertTrue(auction.auctionEnded());
        assertEq(owner.balance, ownerBalanceBefore + 1 ether);
    }
}
