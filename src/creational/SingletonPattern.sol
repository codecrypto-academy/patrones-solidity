// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

/// @title Singleton Pattern
/// @notice Asegura que solo exista una instancia del contrato en la blockchain
contract GlobalRegistry {
    // La direccion de la unica instancia permitida
    address private singletonInstance;

    // Datos del registro global
    mapping(string => string) private registry;
    address public owner;
    uint256 public totalEntries;

    event EntryAdded(string indexed key, string value);
    event EntryUpdated(string indexed key, string oldValue, string newValue);
    event InstanceInitialized(address indexed instanceAddress);

    /// @notice Constructor que implementa el patron Singleton
    constructor() {
        // Verificar si ya existe una instancia
        require(singletonInstance == address(0), "Singleton: Instance already exists");

        // Establecer esta como la unica instancia
        singletonInstance = address(this);
        owner = msg.sender;

        emit InstanceInitialized(singletonInstance);
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this");
        _;
    }

    /// @notice Obtener la direccion de la instancia Singleton
    function getInstance() external view returns (address) {
        return singletonInstance;
    }

    /// @notice Verificar si esta es la instancia valida
    function isValidInstance() external view returns (bool) {
        return address(this) == singletonInstance;
    }

    /// @notice Agregar o actualizar una entrada en el registro
    function setEntry(string memory key, string memory value) external onlyOwner {
        bytes memory oldValue = bytes(registry[key]);

        if (oldValue.length == 0) {
            // Nueva entrada
            totalEntries++;
            emit EntryAdded(key, value);
        } else {
            // Actualizar entrada existente
            emit EntryUpdated(key, registry[key], value);
        }

        registry[key] = value;
    }

    /// @notice Obtener una entrada del registro
    function getEntry(string memory key) external view returns (string memory) {
        return registry[key];
    }

    /// @notice Verificar si existe una entrada
    function hasEntry(string memory key) external view returns (bool) {
        return bytes(registry[key]).length > 0;
    }
}

/// @title Singleton Factory
/// @notice Fabrica que garantiza que solo se cree una instancia del Singleton
contract SingletonFactory {
    address public singletonInstance;
    bool public isDeployed;

    event SingletonDeployed(address indexed instanceAddress);

    /// @notice Desplegar la unica instancia del Singleton
    function deploySingleton() external returns (address) {
        require(!isDeployed, "Singleton already deployed");

        GlobalRegistry singleton = new GlobalRegistry();
        singletonInstance = address(singleton);
        isDeployed = true;

        emit SingletonDeployed(singletonInstance);

        return singletonInstance;
    }

    /// @notice Obtener la instancia del Singleton
    function getSingletonInstance() external view returns (address) {
        require(isDeployed, "Singleton not yet deployed");
        return singletonInstance;
    }
}
