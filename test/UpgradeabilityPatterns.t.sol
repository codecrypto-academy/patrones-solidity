// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {UpgradeableProxy, ImplementationV1, ImplementationV2} from "../src/upgradeability/ProxyPattern.sol";

contract ProxyPatternTest is Test {
    UpgradeableProxy public proxy;
    ImplementationV1 public implV1;
    ImplementationV2 public implV2;
    address public owner;

    function setUp() public {
        owner = address(this);
        implV1 = new ImplementationV1();
        proxy = new UpgradeableProxy(address(implV1));
    }

    function test_InitialImplementation() public view {
        assertEq(proxy.implementation(), address(implV1));
    }

    function test_InitializeV1() public {
        ImplementationV1 proxied = ImplementationV1(address(proxy));

        proxied.initialize(owner);

        assertEq(proxied.owner(), owner);
    }

    function test_SetValueV1() public {
        ImplementationV1 proxied = ImplementationV1(address(proxy));

        proxied.initialize(owner);
        proxied.setValue(42);

        assertEq(proxied.getValue(), 42);
        assertEq(proxied.version(), 1);
    }

    function test_UpgradeToV2() public {
        ImplementationV1 proxiedV1 = ImplementationV1(address(proxy));

        proxiedV1.initialize(owner);
        proxiedV1.setValue(100);

        // Deploy V2
        implV2 = new ImplementationV2();

        // Upgrade
        proxy.upgradeTo(address(implV2));

        assertEq(proxy.implementation(), address(implV2));

        // Check state persisted
        ImplementationV2 proxiedV2 = ImplementationV2(address(proxy));
        assertEq(proxiedV2.getValue(), 100);
        assertEq(proxiedV2.owner(), owner);
        assertEq(proxiedV2.version(), 2);
    }

    function test_V2NewFunctionality() public {
        ImplementationV1 proxiedV1 = ImplementationV1(address(proxy));

        proxiedV1.initialize(owner);
        proxiedV1.setValue(10);

        // Upgrade to V2
        implV2 = new ImplementationV2();
        proxy.upgradeTo(address(implV2));

        ImplementationV2 proxiedV2 = ImplementationV2(address(proxy));

        // Test new functionality
        proxiedV2.setMultiplier(5);
        assertEq(proxiedV2.getValueMultiplied(), 50);
    }

    function test_RevertWhen_UpgradeByNonOwner() public {
        implV2 = new ImplementationV2();

        vm.prank(address(0x1));
        vm.expectRevert("Only owner");
        proxy.upgradeTo(address(implV2));
    }
}
