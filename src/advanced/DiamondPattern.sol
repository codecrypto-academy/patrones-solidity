// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

/// @title Diamond Storage Library
/// @notice Libreria para manejar el almacenamiento del Diamond
library DiamondStorageLib {
    bytes32 constant DIAMOND_STORAGE_POSITION = keccak256("diamond.standard.diamond.storage");

    struct FacetAddressAndPosition {
        address facetAddress;
        uint96 functionSelectorPosition;
    }

    struct DiamondStorage {
        mapping(bytes4 => FacetAddressAndPosition) selectorToFacetAndPosition;
        bytes4[] selectors;
        address owner;
    }

    function diamondStorage() internal pure returns (DiamondStorage storage ds) {
        bytes32 position = DIAMOND_STORAGE_POSITION;
        assembly {
            ds.slot := position
        }
    }
}

/// @title Facet 1 - User Management
/// @notice Primera faceta que maneja usuarios
contract UserManagementFacet {
    event UserRegistered(address indexed user, string name);
    event UserUpdated(address indexed user, string newName);

    struct UserStorage {
        mapping(address => string) userNames;
        mapping(address => bool) isRegistered;
        uint256 totalUsers;
    }

    bytes32 constant USER_STORAGE_POSITION = keccak256("diamond.user.storage");

    function userStorage() internal pure returns (UserStorage storage us) {
        bytes32 position = USER_STORAGE_POSITION;
        assembly {
            us.slot := position
        }
    }

    function registerUser(string memory name) external {
        UserStorage storage us = userStorage();
        require(!us.isRegistered[msg.sender], "User already registered");
        require(bytes(name).length > 0, "Name cannot be empty");

        us.userNames[msg.sender] = name;
        us.isRegistered[msg.sender] = true;
        us.totalUsers++;

        emit UserRegistered(msg.sender, name);
    }

    function updateUserName(string memory newName) external {
        UserStorage storage us = userStorage();
        require(us.isRegistered[msg.sender], "User not registered");
        require(bytes(newName).length > 0, "Name cannot be empty");

        us.userNames[msg.sender] = newName;

        emit UserUpdated(msg.sender, newName);
    }

    function getUserName(address user) external view returns (string memory) {
        UserStorage storage us = userStorage();
        return us.userNames[user];
    }

    function isUserRegistered(address user) external view returns (bool) {
        UserStorage storage us = userStorage();
        return us.isRegistered[user];
    }

    function getTotalUsers() external view returns (uint256) {
        UserStorage storage us = userStorage();
        return us.totalUsers;
    }
}

/// @title Facet 2 - Balance Management
/// @notice Segunda faceta que maneja balances
contract BalanceManagementFacet {
    event BalanceUpdated(address indexed user, uint256 newBalance);
    event Transfer(address indexed from, address indexed to, uint256 amount);

    struct BalanceStorage {
        mapping(address => uint256) balances;
        uint256 totalBalance;
    }

    bytes32 constant BALANCE_STORAGE_POSITION = keccak256("diamond.balance.storage");

    function balanceStorage() internal pure returns (BalanceStorage storage bs) {
        bytes32 position = BALANCE_STORAGE_POSITION;
        assembly {
            bs.slot := position
        }
    }

    function deposit() external payable {
        require(msg.value > 0, "Must deposit some ETH");

        BalanceStorage storage bs = balanceStorage();
        bs.balances[msg.sender] += msg.value;
        bs.totalBalance += msg.value;

        emit BalanceUpdated(msg.sender, bs.balances[msg.sender]);
    }

    function withdraw(uint256 amount) external {
        BalanceStorage storage bs = balanceStorage();
        require(bs.balances[msg.sender] >= amount, "Insufficient balance");

        bs.balances[msg.sender] -= amount;
        bs.totalBalance -= amount;

        (bool success, ) = msg.sender.call{value: amount}("");
        require(success, "Transfer failed");

        emit BalanceUpdated(msg.sender, bs.balances[msg.sender]);
    }

    function transfer(address to, uint256 amount) external {
        require(to != address(0), "Cannot transfer to zero address");

        BalanceStorage storage bs = balanceStorage();
        require(bs.balances[msg.sender] >= amount, "Insufficient balance");

        bs.balances[msg.sender] -= amount;
        bs.balances[to] += amount;

        emit Transfer(msg.sender, to, amount);
    }

    function getBalance(address user) external view returns (uint256) {
        BalanceStorage storage bs = balanceStorage();
        return bs.balances[user];
    }

    function getTotalBalance() external view returns (uint256) {
        BalanceStorage storage bs = balanceStorage();
        return bs.totalBalance;
    }
}

/// @title Diamond Pattern
/// @notice Contrato Diamond que enruta llamadas a diferentes facetas
contract Diamond {
    using DiamondStorageLib for bytes32;

    event FacetAdded(address indexed facetAddress, bytes4[] functionSelectors);
    event FacetRemoved(address indexed facetAddress, bytes4[] functionSelectors);

    constructor(address _owner) {
        DiamondStorageLib.DiamondStorage storage ds = DiamondStorageLib.diamondStorage();
        ds.owner = _owner;
    }

    modifier onlyOwner() {
        DiamondStorageLib.DiamondStorage storage ds = DiamondStorageLib.diamondStorage();
        require(msg.sender == ds.owner, "Only owner");
        _;
    }

    /// @notice Agregar funciones de una faceta
    function addFacet(address facetAddress, bytes4[] memory functionSelectors) external onlyOwner {
        require(facetAddress != address(0), "Invalid facet address");
        require(functionSelectors.length > 0, "No function selectors provided");

        DiamondStorageLib.DiamondStorage storage ds = DiamondStorageLib.diamondStorage();

        for (uint256 i = 0; i < functionSelectors.length; i++) {
            bytes4 selector = functionSelectors[i];
            require(
                ds.selectorToFacetAndPosition[selector].facetAddress == address(0),
                "Function already exists"
            );

            ds.selectorToFacetAndPosition[selector] = DiamondStorageLib.FacetAddressAndPosition({
                facetAddress: facetAddress,
                functionSelectorPosition: uint96(ds.selectors.length)
            });

            ds.selectors.push(selector);
        }

        emit FacetAdded(facetAddress, functionSelectors);
    }

    /// @notice Remover funciones de una faceta
    function removeFacet(bytes4[] memory functionSelectors) external onlyOwner {
        require(functionSelectors.length > 0, "No function selectors provided");

        DiamondStorageLib.DiamondStorage storage ds = DiamondStorageLib.diamondStorage();
        address facetAddress;

        for (uint256 i = 0; i < functionSelectors.length; i++) {
            bytes4 selector = functionSelectors[i];
            DiamondStorageLib.FacetAddressAndPosition memory oldFacet = ds
                .selectorToFacetAndPosition[selector];

            require(oldFacet.facetAddress != address(0), "Function does not exist");

            if (i == 0) {
                facetAddress = oldFacet.facetAddress;
            }

            // Remover el selector
            uint256 lastSelectorPosition = ds.selectors.length - 1;
            uint256 selectorPosition = oldFacet.functionSelectorPosition;

            if (selectorPosition != lastSelectorPosition) {
                bytes4 lastSelector = ds.selectors[lastSelectorPosition];
                ds.selectors[selectorPosition] = lastSelector;
                ds.selectorToFacetAndPosition[lastSelector].functionSelectorPosition = uint96(
                    selectorPosition
                );
            }

            ds.selectors.pop();
            delete ds.selectorToFacetAndPosition[selector];
        }

        emit FacetRemoved(facetAddress, functionSelectors);
    }

    /// @notice Obtener la faceta para un selector
    function getFacetAddress(bytes4 functionSelector) external view returns (address) {
        DiamondStorageLib.DiamondStorage storage ds = DiamondStorageLib.diamondStorage();
        return ds.selectorToFacetAndPosition[functionSelector].facetAddress;
    }

    /// @notice Obtener todos los selectores
    function getAllSelectors() external view returns (bytes4[] memory) {
        DiamondStorageLib.DiamondStorage storage ds = DiamondStorageLib.diamondStorage();
        return ds.selectors;
    }

    /// @notice Fallback que delega a la faceta correcta
    fallback() external payable {
        DiamondStorageLib.DiamondStorage storage ds = DiamondStorageLib.diamondStorage();
        address facet = ds.selectorToFacetAndPosition[msg.sig].facetAddress;
        require(facet != address(0), "Function does not exist");

        assembly {
            calldatacopy(0, 0, calldatasize())
            let result := delegatecall(gas(), facet, 0, calldatasize(), 0, 0)
            returndatacopy(0, 0, returndatasize())

            switch result
            case 0 {
                revert(0, returndatasize())
            }
            default {
                return(0, returndatasize())
            }
        }
    }

    receive() external payable {}
}
