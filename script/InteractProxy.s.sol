// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import {UpgradeableProxy, ImplementationV1, ImplementationV2} from "../src/upgradeability/ProxyPattern.sol";

/// @title Interact with Proxy (Proxy Pattern)
/// @notice Demonstrates upgrading contract logic while preserving state
contract InteractProxy is Script {
    function run() external {
        uint256 privateKey = vm.envUint("PRIVATE_KEY");
        address owner = vm.addr(privateKey);
        address proxyAddress = vm.envAddress("PROXY_ADDRESS");
        address implV2Address = vm.envAddress("IMPL_V2_ADDRESS");

        UpgradeableProxy proxy = UpgradeableProxy(payable(proxyAddress));

        console.log("===========================================");
        console.log("Demonstrating: Proxy Pattern (Upgradeability)");
        console.log("===========================================");
        console.log("Owner:", owner);
        console.log("Proxy:", address(proxy));
        console.log("");

        vm.startBroadcast(privateKey);

        // 1. Check initial implementation
        console.log(">>> Step 1: Initial Implementation (V1)");
        console.log("- Implementation address:", proxy.implementation());
        console.log("");

        // 2. Initialize the proxy with V1
        console.log(">>> Step 2: Initializing V1");
        ImplementationV1 proxiedV1 = ImplementationV1(address(proxy));
        proxiedV1.initialize(owner);
        console.log("- Initialized with owner:", proxiedV1.owner());
        console.log("- Version:", proxiedV1.version());
        console.log("");

        // 3. Use V1 functionality
        console.log(">>> Step 3: Using V1 functionality");
        proxiedV1.setValue(42);
        console.log("- Set value to: 42");
        console.log("- Current value:", proxiedV1.getValue());
        console.log("");

        // 4. Upgrade to V2
        console.log(">>> Step 4: Upgrading to V2");
        console.log("- Old implementation:", proxy.implementation());
        proxy.upgradeTo(implV2Address);
        console.log("- New implementation:", proxy.implementation());
        console.log("");

        // 5. Check state persistence
        console.log(">>> Step 5: Verifying state persistence after upgrade");
        ImplementationV2 proxiedV2 = ImplementationV2(address(proxy));
        console.log("- Owner (preserved):", proxiedV2.owner());
        console.log("- Value (preserved):", proxiedV2.getValue());
        console.log("- Version (new):", proxiedV2.version());
        console.log("");

        // 6. Use NEW V2 functionality
        console.log(">>> Step 6: Using NEW V2 functionality");
        console.log("- V2 adds a multiplier feature!");
        proxiedV2.setMultiplier(10);
        console.log("- Set multiplier to: 10");
        console.log("- Value:", proxiedV2.getValue());
        console.log("- Value * Multiplier:", proxiedV2.getValueMultiplied());
        console.log("");

        // 7. Update value with V2
        console.log(">>> Step 7: Updating value with V2");
        proxiedV2.setValue(100);
        console.log("- New value:", proxiedV2.getValue());
        console.log("- Value * Multiplier:", proxiedV2.getValueMultiplied());
        console.log("");

        // 8. Demonstrate state is shared
        console.log(">>> Step 8: State is stored in Proxy, not Implementation");
        console.log("- Proxy address:", address(proxy));
        console.log("- Implementation address:", proxy.implementation());
        console.log("- State (owner, value, multiplier) lives in PROXY");
        console.log("- Logic (functions) lives in IMPLEMENTATION");
        console.log("- This is why upgrading preserves state!");
        console.log("");

        console.log("KEY CONCEPT:");
        console.log("Proxy Pattern separates STORAGE (proxy) from LOGIC (implementation).");
        console.log("Using delegatecall, the proxy executes implementation code in its");
        console.log("own storage context. This allows upgrading logic while preserving");
        console.log("state and address. Critical for fixing bugs or adding features!");

        vm.stopBroadcast();
    }
}
