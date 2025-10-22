// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import {CrowdfundingCampaign} from "../src/behavioral/StateMachine.sol";

/// @title Interact with Crowdfunding (State Machine Pattern)
/// @notice Demonstrates state transitions and lifecycle management
contract InteractCrowdfunding is Script {
    // Helper function to print state
    function _printState(CrowdfundingCampaign campaign) internal view {
        uint256 state = uint256(campaign.currentState());
        string memory stateName;
        if (state == 0) stateName = "Inactive";
        else if (state == 1) stateName = "Fundraising";
        else if (state == 2) stateName = "Successful";
        else if (state == 3) stateName = "Failed";
        else if (state == 4) stateName = "Closed";

        console.log("- Current State:", stateName);
    }

    function run() external {
        uint256 privateKey = vm.envUint("PRIVATE_KEY");
        address owner = vm.addr(privateKey);
        address crowdfundingAddress = vm.envAddress("CROWDFUNDING_ADDRESS");

        CrowdfundingCampaign campaign = CrowdfundingCampaign(payable(crowdfundingAddress));

        console.log("===========================================");
        console.log("Demonstrating: State Machine Pattern");
        console.log("===========================================");
        console.log("Owner:", owner);
        console.log("Campaign:", address(campaign));
        console.log("");

        vm.startBroadcast(privateKey);

        // 1. Check initial state
        console.log(">>> Step 1: Initial State");
        _printState(campaign);
        console.log("- Funding Goal:", campaign.fundingGoal() / 1e18, "ETH");
        console.log("- Deadline:", campaign.deadline());
        console.log("- Total Funds:", campaign.totalFundsRaised() / 1e18, "ETH");
        console.log("");

        // 2. Start campaign (Inactive -> Fundraising)
        console.log(">>> Step 2: Starting Campaign");
        console.log("- Transitioning: Inactive -> Fundraising");
        campaign.startCampaign();
        _printState(campaign);
        console.log("");

        // Simulate multiple backers
        address backer1 = address(0xAAAA);
        address backer2 = address(0xBBBB);
        address backer3 = address(0xCCCC);

        vm.deal(backer1, 10 ether);
        vm.deal(backer2, 10 ether);
        vm.deal(backer3, 10 ether);

        // 3. First contribution
        console.log(">>> Step 3: First contribution (Backer1: 2 ETH)");
        vm.stopBroadcast();
        vm.prank(backer1);
        campaign.contribute{value: 2 ether}();
        vm.startBroadcast(privateKey);

        (uint256 raised, uint256 goal, uint256 percentage) = campaign.getProgress();
        console.log("- Contribution: 2 ETH");
        console.log("- Total Raised:", raised / 1e18, "ETH");
        console.log("- Goal:", goal / 1e18, "ETH");
        console.log("- Progress:", percentage, "%");
        console.log("");

        // 4. Second contribution
        console.log(">>> Step 4: Second contribution (Backer2: 1.5 ETH)");
        vm.stopBroadcast();
        vm.prank(backer2);
        campaign.contribute{value: 1.5 ether}();
        vm.startBroadcast(privateKey);

        (raised, goal, percentage) = campaign.getProgress();
        console.log("- Contribution: 1.5 ETH");
        console.log("- Total Raised:", raised / 1e18, "ETH");
        console.log("- Progress:", percentage, "%");
        console.log("");

        // 5. Third contribution (reaching goal)
        console.log(">>> Step 5: Third contribution (Backer3: 2 ETH)");
        vm.stopBroadcast();
        vm.prank(backer3);
        campaign.contribute{value: 2 ether}();
        vm.startBroadcast(privateKey);

        (raised, goal, percentage) = campaign.getProgress();
        console.log("- Contribution: 2 ETH");
        console.log("- Total Raised:", raised / 1e18, "ETH");
        console.log("- Progress:", percentage, "%");
        console.log("- GOAL REACHED!");
        console.log("");

        // 6. Simulate time passing (fast forward)
        console.log(">>> Step 6: Time passes...");
        console.log("- Fast forwarding 31 days");
        vm.warp(block.timestamp + 31 days);
        console.log("- Deadline passed?:", campaign.hasDeadlinePassed());
        console.log("");

        // 7. Finalize campaign (Fundraising -> Successful)
        console.log(">>> Step 7: Finalizing Campaign");
        console.log("- Transitioning: Fundraising -> Successful");
        campaign.finalizeCampaign();
        _printState(campaign);
        console.log("");

        // 8. Withdraw funds (Successful -> Closed)
        console.log(">>> Step 8: Owner withdraws funds");
        uint256 balanceBefore = owner.balance;
        console.log("- Owner balance before:", balanceBefore / 1e18, "ETH");
        campaign.withdrawFunds();
        console.log("- Owner balance after:", owner.balance / 1e18, "ETH");
        console.log("- Funds withdrawn:", (owner.balance - balanceBefore) / 1e18, "ETH");
        _printState(campaign);
        console.log("");

        console.log("KEY CONCEPT:");
        console.log("State Machine Pattern controls contract lifecycle with defined");
        console.log("states and valid transitions. Each state allows only specific");
        console.log("operations, preventing invalid actions (e.g., can't contribute");
        console.log("after campaign ends). States: Inactive -> Fundraising ->");
        console.log("Successful/Failed -> Closed");

        vm.stopBroadcast();
    }
}
