// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import {Auction} from "../src/security/WithdrawalPattern.sol";

/// @title Interact with Auction (Withdrawal Pattern)
/// @notice Demonstrates Pull over Push pattern
contract InteractAuction is Script {
    function run() external {
        uint256 privateKey = vm.envUint("PRIVATE_KEY");
        address owner = vm.addr(privateKey);
        address auctionAddress = vm.envAddress("AUCTION_ADDRESS");

        Auction auction = Auction(payable(auctionAddress));

        console.log("===========================================");
        console.log("Demonstrating: Withdrawal Pattern (Pull over Push)");
        console.log("===========================================");
        console.log("Owner:", owner);
        console.log("Auction:", address(auction));
        console.log("");

        // Simulate multiple bidders
        address bidder1 = address(0xBBBB);
        address bidder2 = address(0xCCCC);

        vm.startBroadcast(privateKey);

        // 1. First bid
        console.log(">>> Step 1: First bid from bidder1 (1 ETH)");
        vm.deal(bidder1, 10 ether);
        vm.stopBroadcast();
        vm.prank(bidder1);
        auction.bid{value: 1 ether}();
        vm.startBroadcast(privateKey);

        console.log("- Highest Bidder:", auction.highestBidder());
        console.log("- Highest Bid:", auction.highestBid() / 1e18, "ETH");
        console.log("");

        // 2. Second bid (higher)
        console.log(">>> Step 2: Second bid from bidder2 (2 ETH)");
        vm.deal(bidder2, 10 ether);
        vm.stopBroadcast();
        vm.prank(bidder2);
        auction.bid{value: 2 ether}();
        vm.startBroadcast(privateKey);

        console.log("- New Highest Bidder:", auction.highestBidder());
        console.log("- New Highest Bid:", auction.highestBid() / 1e18, "ETH");
        console.log("");

        // 3. Check pending returns for bidder1
        console.log(">>> Step 3: Checking pending returns");
        console.log("- Bidder1 was outbid!");
        console.log("- Pending Returns for bidder1:", auction.pendingReturns(bidder1) / 1e18, "ETH");
        console.log("- Bidder1 can now PULL (withdraw) their funds");
        console.log("");

        // 4. Bidder1 withdraws (PULL pattern)
        console.log(">>> Step 4: Bidder1 withdraws their funds (PULL)");
        vm.stopBroadcast();
        uint256 bidder1BalanceBefore = bidder1.balance;
        vm.prank(bidder1);
        bool success = auction.withdraw();
        vm.startBroadcast(privateKey);

        console.log("- Withdrawal successful?:", success);
        console.log("- Bidder1 balance before:", bidder1BalanceBefore / 1e18, "ETH");
        console.log("- Bidder1 balance after:", bidder1.balance / 1e18, "ETH");
        console.log("- Pending Returns now:", auction.pendingReturns(bidder1));
        console.log("");

        // 5. End auction
        console.log(">>> Step 5: Ending auction");
        auction.endAuction();
        console.log("- Auction Ended:", auction.auctionEnded());
        console.log("- Winner:", auction.highestBidder());
        console.log("- Winning Bid:", auction.highestBid() / 1e18, "ETH");
        console.log("- Funds transferred to owner");
        console.log("");

        console.log("KEY CONCEPT:");
        console.log("Withdrawal Pattern (Pull over Push) prevents:");
        console.log("1. Failed transfers from blocking the contract");
        console.log("2. Reentrancy attacks");
        console.log("3. Gas griefing");
        console.log("Users must actively PULL (withdraw) their funds instead of");
        console.log("the contract PUSHing funds to them automatically.");

        vm.stopBroadcast();
    }
}
