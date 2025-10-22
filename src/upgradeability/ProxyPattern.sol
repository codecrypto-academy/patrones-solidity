// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

/// @title Storage Contract
/// @notice Contiene el almacenamiento que sera compartido entre versiones
contract StorageSlot {
    // Slot para almacenar la direccion de implementacion
    bytes32 private constant IMPLEMENTATION_SLOT =
        bytes32(uint256(keccak256("eip1967.proxy.implementation")) - 1);

    function _getImplementation() internal view returns (address implementation) {
        bytes32 slot = IMPLEMENTATION_SLOT;
        assembly {
            implementation := sload(slot)
        }
    }

    function _setImplementation(address newImplementation) internal {
        bytes32 slot = IMPLEMENTATION_SLOT;
        assembly {
            sstore(slot, newImplementation)
        }
    }
}

/// @title Implementation V1
/// @notice Primera version de la logica del contrato
contract ImplementationV1 {
    // Estado (debe coincidir con el layout del Proxy)
    address public owner;
    uint256 public value;

    event ValueChanged(uint256 newValue);

    function initialize(address _owner) external {
        require(owner == address(0), "Already initialized");
        owner = _owner;
    }

    function setValue(uint256 newValue) external {
        require(msg.sender == owner, "Only owner");
        value = newValue;
        emit ValueChanged(newValue);
    }

    function getValue() external view returns (uint256) {
        return value;
    }

    function version() external pure returns (uint256) {
        return 1;
    }
}

/// @title Implementation V2
/// @notice Segunda version con funcionalidad adicional
contract ImplementationV2 {
    // Estado (debe coincidir exactamente con V1 mas nuevas variables)
    address public owner;
    uint256 public value;
    uint256 public multiplier; // Nueva variable

    event ValueChanged(uint256 newValue);
    event MultiplierChanged(uint256 newMultiplier);

    function setValue(uint256 newValue) external {
        require(msg.sender == owner, "Only owner");
        value = newValue;
        emit ValueChanged(newValue);
    }

    function getValue() external view returns (uint256) {
        return value;
    }

    // Nueva funcionalidad en V2
    function setMultiplier(uint256 newMultiplier) external {
        require(msg.sender == owner, "Only owner");
        multiplier = newMultiplier;
        emit MultiplierChanged(newMultiplier);
    }

    function getValueMultiplied() external view returns (uint256) {
        if (multiplier == 0) {
            return value;
        }
        return value * multiplier;
    }

    function version() external pure returns (uint256) {
        return 2;
    }
}

/// @title Proxy Pattern
/// @notice Proxy que delega llamadas a la implementacion actual
contract UpgradeableProxy is StorageSlot {
    address public owner;
    uint256 public value;
    uint256 public multiplier;

    event Upgraded(address indexed newImplementation);

    constructor(address _implementation) {
        // Note: owner will be initialized via initialize() call on implementation
        _setImplementation(_implementation);
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    /// @notice Actualizar a una nueva implementacion
    function upgradeTo(address newImplementation) external onlyOwner {
        require(newImplementation != address(0), "Invalid implementation address");
        _setImplementation(newImplementation);
        emit Upgraded(newImplementation);
    }

    /// @notice Obtener la direccion de implementacion actual
    function implementation() external view returns (address) {
        return _getImplementation();
    }

    /// @notice Fallback que delega todas las llamadas a la implementacion
    fallback() external payable {
        address impl = _getImplementation();
        require(impl != address(0), "Implementation not set");

        assembly {
            // Copiar calldata
            calldatacopy(0, 0, calldatasize())

            // Delegatecall a la implementacion
            let result := delegatecall(gas(), impl, 0, calldatasize(), 0, 0)

            // Copiar los datos de retorno
            returndatacopy(0, 0, returndatasize())

            // Retornar o revertir segun el resultado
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
