// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {CrowdfundingCampaign} from "../src/behavioral/StateMachine.sol";

contract StateMachineTest is Test {
    CrowdfundingCampaign public campaign;
    address public owner;
    address public backer1;
    address public backer2;

    // Allow test contract to receive ETH
    receive() external payable {}

    function setUp() public {
        owner = address(this);
        backer1 = address(0x1);
        backer2 = address(0x2);

        vm.deal(backer1, 10 ether);
        vm.deal(backer2, 10 ether);

        campaign = new CrowdfundingCampaign(5 ether, 7);
    }

    function test_InitialState() public view {
        assertEq(uint256(campaign.currentState()), uint256(CrowdfundingCampaign.State.Inactive));
    }

    function test_StartCampaign() public {
        campaign.startCampaign();
        assertEq(uint256(campaign.currentState()), uint256(CrowdfundingCampaign.State.Fundraising));
    }

    function test_RevertWhen_ContributeWhenInactive() public {
        vm.prank(backer1);
        vm.expectRevert("Invalid state for this operation");
        campaign.contribute{value: 1 ether}();
    }

    function test_Contribute() public {
        campaign.startCampaign();

        vm.prank(backer1);
        campaign.contribute{value: 2 ether}();

        assertEq(campaign.contributions(backer1), 2 ether);
        assertEq(campaign.totalFundsRaised(), 2 ether);
    }

    function test_SuccessfulCampaign() public {
        campaign.startCampaign();

        vm.prank(backer1);
        campaign.contribute{value: 3 ether}();

        vm.prank(backer2);
        campaign.contribute{value: 2 ether}();

        // Avanzar el tiempo
        vm.warp(block.timestamp + 8 days);

        campaign.finalizeCampaign();

        assertEq(uint256(campaign.currentState()), uint256(CrowdfundingCampaign.State.Successful));
    }

    function test_FailedCampaign() public {
        campaign.startCampaign();

        vm.prank(backer1);
        campaign.contribute{value: 2 ether}();

        // Avanzar el tiempo
        vm.warp(block.timestamp + 8 days);

        campaign.finalizeCampaign();

        assertEq(uint256(campaign.currentState()), uint256(CrowdfundingCampaign.State.Failed));
    }

    function test_WithdrawFundsAfterSuccess() public {
        vm.deal(owner, 1 ether); // Give owner some initial balance

        campaign.startCampaign();

        vm.prank(backer1);
        campaign.contribute{value: 5 ether}();

        vm.warp(block.timestamp + 8 days);
        campaign.finalizeCampaign();

        uint256 balanceBefore = owner.balance;
        campaign.withdrawFunds();

        assertEq(owner.balance - balanceBefore, 5 ether);
        assertEq(uint256(campaign.currentState()), uint256(CrowdfundingCampaign.State.Closed));
    }

    function test_RequestRefundAfterFailed() public {
        campaign.startCampaign();

        vm.prank(backer1);
        campaign.contribute{value: 2 ether}();

        vm.warp(block.timestamp + 8 days);
        campaign.finalizeCampaign();

        vm.prank(backer1);
        campaign.requestRefund();

        assertEq(backer1.balance, 10 ether);
        assertEq(campaign.contributions(backer1), 0);
    }

    function test_GetProgress() public {
        campaign.startCampaign();

        vm.prank(backer1);
        campaign.contribute{value: 2 ether}();

        (uint256 raised, uint256 goal, uint256 percentage) = campaign.getProgress();

        assertEq(raised, 2 ether);
        assertEq(goal, 5 ether);
        assertEq(percentage, 40);
    }
}
