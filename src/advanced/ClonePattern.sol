// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

/// @title Minimal Proxy Library (EIP-1167)
/// @notice Libreria para crear clones minimos
library Clones {
    /// @notice Desplegar un clon minimal proxy
    function clone(address implementation) internal returns (address instance) {
        assembly {
            let ptr := mload(0x40)

            // Bytecode del proxy minimo (EIP-1167)
            // 3d602d80600a3d3981f3363d3d373d3d3d363d73bebebebebebebebebebebebebebebebebebebebe5af43d82803e903d91602b57fd5bf3
            mstore(ptr, 0x3d602d80600a3d3981f3363d3d373d3d3d363d73000000000000000000000000)
            mstore(add(ptr, 0x14), shl(0x60, implementation))
            mstore(add(ptr, 0x28), 0x5af43d82803e903d91602b57fd5bf30000000000000000000000000000000000)

            instance := create(0, ptr, 0x37)
        }

        require(instance != address(0), "Clone creation failed");
    }

    /// @notice Calcular la direccion de un clon deterministico
    function predictDeterministicAddress(
        address implementation,
        bytes32 salt,
        address deployer
    ) internal pure returns (address predicted) {
        assembly {
            let ptr := mload(0x40)
            mstore(ptr, 0x3d602d80600a3d3981f3363d3d373d3d3d363d73000000000000000000000000)
            mstore(add(ptr, 0x14), shl(0x60, implementation))
            mstore(add(ptr, 0x28), 0x5af43d82803e903d91602b57fd5bf30000000000000000000000000000000000)

            let initCodeHash := keccak256(ptr, 0x37)

            // Calcular CREATE2 address
            mstore(0x00, 0xff)
            mstore(0x01, shl(0x60, deployer))
            mstore(0x15, salt)
            mstore(0x35, initCodeHash)

            predicted := keccak256(0x00, 0x55)
        }
    }

    /// @notice Desplegar un clon deterministico usando CREATE2
    function cloneDeterministic(
        address implementation,
        bytes32 salt
    ) internal returns (address instance) {
        assembly {
            let ptr := mload(0x40)

            mstore(ptr, 0x3d602d80600a3d3981f3363d3d373d3d3d363d73000000000000000000000000)
            mstore(add(ptr, 0x14), shl(0x60, implementation))
            mstore(add(ptr, 0x28), 0x5af43d82803e903d91602b57fd5bf30000000000000000000000000000000000)

            instance := create2(0, ptr, 0x37, salt)
        }

        require(instance != address(0), "Clone creation failed");
    }
}

/// @title Vault Implementation (Master Contract)
/// @notice Contrato maestro que contiene la logica completa
contract VaultImplementation {
    address public owner;
    string public vaultName;
    uint256 public totalDeposits;

    mapping(address => uint256) public deposits;

    bool private initialized;

    event Initialized(address indexed owner, string name);
    event Deposited(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount);

    /// @notice Inicializar el clon (reemplaza al constructor)
    function initialize(address _owner, string memory _name) external {
        require(!initialized, "Already initialized");
        require(_owner != address(0), "Invalid owner address");

        owner = _owner;
        vaultName = _name;
        initialized = true;

        emit Initialized(_owner, _name);
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    modifier onlyInitialized() {
        require(initialized, "Not initialized");
        _;
    }

    function deposit() external payable onlyInitialized {
        require(msg.value > 0, "Must deposit some ETH");

        deposits[msg.sender] += msg.value;
        totalDeposits += msg.value;

        emit Deposited(msg.sender, msg.value);
    }

    function withdraw(uint256 amount) external onlyInitialized {
        require(deposits[msg.sender] >= amount, "Insufficient balance");

        deposits[msg.sender] -= amount;
        totalDeposits -= amount;

        (bool success, ) = msg.sender.call{value: amount}("");
        require(success, "Transfer failed");

        emit Withdrawn(msg.sender, amount);
    }

    function getBalance(address user) external view returns (uint256) {
        return deposits[user];
    }
}

/// @title Clone Factory Pattern
/// @notice Fabrica que crea clones eficientes usando EIP-1167
contract VaultFactory {
    using Clones for address;

    address public implementation;
    address[] public allVaults;

    mapping(address => address[]) public userVaults;

    event VaultCreated(address indexed vaultAddress, address indexed owner, string name);

    constructor() {
        // Desplegar el contrato maestro una sola vez
        implementation = address(new VaultImplementation());
    }

    /// @notice Crear un nuevo vault (clon)
    function createVault(string memory name) external returns (address) {
        // Crear un clon del contrato maestro
        address clone = implementation.clone();

        // Inicializar el clon
        VaultImplementation(clone).initialize(msg.sender, name);

        // Registrar el vault
        allVaults.push(clone);
        userVaults[msg.sender].push(clone);

        emit VaultCreated(clone, msg.sender, name);

        return clone;
    }

    /// @notice Crear un vault con direccion deterministica
    function createVaultDeterministic(
        string memory name,
        bytes32 salt
    ) external returns (address) {
        // Crear un clon deterministico
        address clone = implementation.cloneDeterministic(salt);

        // Inicializar el clon
        VaultImplementation(clone).initialize(msg.sender, name);

        // Registrar el vault
        allVaults.push(clone);
        userVaults[msg.sender].push(clone);

        emit VaultCreated(clone, msg.sender, name);

        return clone;
    }

    /// @notice Predecir la direccion de un vault deterministico
    function predictVaultAddress(bytes32 salt) external view returns (address) {
        return Clones.predictDeterministicAddress(implementation, salt, address(this));
    }

    /// @notice Obtener todos los vaults creados
    function getAllVaults() external view returns (address[] memory) {
        return allVaults;
    }

    /// @notice Obtener vaults de un usuario
    function getUserVaults(address user) external view returns (address[] memory) {
        return userVaults[user];
    }

    /// @notice Obtener numero total de vaults
    function getTotalVaults() external view returns (uint256) {
        return allVaults.length;
    }

    /// @notice Obtener la direccion del contrato maestro
    function getImplementation() external view returns (address) {
        return implementation;
    }
}
