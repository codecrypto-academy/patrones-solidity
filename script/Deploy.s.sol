// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";

// Security Patterns
import {Bank} from "../src/security/ChecksEffectsInteractions.sol";
import {VaultWithRoles} from "../src/security/AccessRestriction.sol";
import {TokenSale} from "../src/security/EmergencyStop.sol";
import {Auction} from "../src/security/WithdrawalPattern.sol";

// Creational Patterns
import {TokenFactory} from "../src/creational/FactoryPattern.sol";
import {SingletonFactory} from "../src/creational/SingletonPattern.sol";

// Behavioral Patterns
import {CrowdfundingCampaign} from "../src/behavioral/StateMachine.sol";

// Upgradeability Patterns
import {UpgradeableProxy, ImplementationV1, ImplementationV2} from "../src/upgradeability/ProxyPattern.sol";

// Advanced Patterns
import {Diamond, UserManagementFacet, BalanceManagementFacet} from "../src/advanced/DiamondPattern.sol";
import {VaultFactory} from "../src/advanced/ClonePattern.sol";

contract DeployAllPatterns is Script {
    // Security Patterns
    Bank public bank;
    VaultWithRoles public vaultWithRoles;
    TokenSale public tokenSale;
    Auction public auction;

    // Creational Patterns
    TokenFactory public tokenFactory;
    SingletonFactory public singletonFactory;

    // Behavioral Patterns
    CrowdfundingCampaign public crowdfunding;

    // Upgradeability Patterns
    ImplementationV1 public implV1;
    ImplementationV2 public implV2;
    UpgradeableProxy public proxy;

    // Advanced Patterns
    Diamond public diamond;
    UserManagementFacet public userFacet;
    BalanceManagementFacet public balanceFacet;
    VaultFactory public vaultFactory;

    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        console.log("===========================================");
        console.log("Deploying All Design Patterns");
        console.log("===========================================");
        console.log("Deployer:", deployer);
        console.log("Balance:", deployer.balance / 1e18, "ETH");
        console.log("");

        vm.startBroadcast(deployerPrivateKey);

        // ===== Security Patterns =====
        console.log(">>> Deploying Security Patterns...");

        bank = new Bank();
        console.log("- Bank (Checks-Effects-Interactions):", address(bank));

        vaultWithRoles = new VaultWithRoles();
        console.log("- VaultWithRoles (Access Restriction):", address(vaultWithRoles));

        tokenSale = new TokenSale();
        console.log("- TokenSale (Emergency Stop):", address(tokenSale));

        auction = new Auction();
        console.log("- Auction (Withdrawal Pattern):", address(auction));
        console.log("");

        // ===== Creational Patterns =====
        console.log(">>> Deploying Creational Patterns...");

        tokenFactory = new TokenFactory();
        console.log("- TokenFactory (Factory Pattern):", address(tokenFactory));

        singletonFactory = new SingletonFactory();
        console.log("- SingletonFactory (Singleton Pattern):", address(singletonFactory));
        console.log("");

        // ===== Behavioral Patterns =====
        console.log(">>> Deploying Behavioral Patterns...");

        crowdfunding = new CrowdfundingCampaign(5 ether, 30); // 5 ETH goal, 30 days
        console.log("- CrowdfundingCampaign (State Machine):", address(crowdfunding));
        console.log("");

        // ===== Upgradeability Patterns =====
        console.log(">>> Deploying Upgradeability Patterns...");

        implV1 = new ImplementationV1();
        console.log("- ImplementationV1:", address(implV1));

        implV2 = new ImplementationV2();
        console.log("- ImplementationV2:", address(implV2));

        proxy = new UpgradeableProxy(address(implV1));
        console.log("- UpgradeableProxy (Proxy Pattern):", address(proxy));
        console.log("");

        // ===== Advanced Patterns =====
        console.log(">>> Deploying Advanced Patterns...");

        diamond = new Diamond(deployer);
        console.log("- Diamond (Diamond Pattern/EIP-2535):", address(diamond));

        userFacet = new UserManagementFacet();
        console.log("- UserManagementFacet:", address(userFacet));

        balanceFacet = new BalanceManagementFacet();
        console.log("- BalanceManagementFacet:", address(balanceFacet));

        vaultFactory = new VaultFactory();
        console.log("- VaultFactory (Clone Pattern/EIP-1167):", address(vaultFactory));
        console.log("");

        vm.stopBroadcast();

        console.log("===========================================");
        console.log("Deployment Complete!");
        console.log("===========================================");
        console.log("");

        // Save addresses to file for interaction scripts
        _saveAddresses();
    }

    function _saveAddresses() internal view {
        console.log("Save these addresses for interaction scripts:");
        console.log("");
        console.log("BANK_ADDRESS=", address(bank));
        console.log("VAULT_WITH_ROLES_ADDRESS=", address(vaultWithRoles));
        console.log("TOKEN_SALE_ADDRESS=", address(tokenSale));
        console.log("AUCTION_ADDRESS=", address(auction));
        console.log("TOKEN_FACTORY_ADDRESS=", address(tokenFactory));
        console.log("SINGLETON_FACTORY_ADDRESS=", address(singletonFactory));
        console.log("CROWDFUNDING_ADDRESS=", address(crowdfunding));
        console.log("IMPL_V1_ADDRESS=", address(implV1));
        console.log("IMPL_V2_ADDRESS=", address(implV2));
        console.log("PROXY_ADDRESS=", address(proxy));
        console.log("DIAMOND_ADDRESS=", address(diamond));
        console.log("USER_FACET_ADDRESS=", address(userFacet));
        console.log("BALANCE_FACET_ADDRESS=", address(balanceFacet));
        console.log("VAULT_FACTORY_ADDRESS=", address(vaultFactory));
    }
}
