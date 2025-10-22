// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

/// @title Token Product
/// @notice Contrato simple de token que sera creado por la fabrica
contract SimpleToken {
    string public name;
    string public symbol;
    uint256 public totalSupply;
    address public creator;

    mapping(address => uint256) public balanceOf;

    event Transfer(address indexed from, address indexed to, uint256 value);

    constructor(string memory _name, string memory _symbol, uint256 _initialSupply, address _creator) {
        name = _name;
        symbol = _symbol;
        totalSupply = _initialSupply;
        creator = _creator; // El creador pasado como parametro
        balanceOf[creator] = _initialSupply;
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        require(balanceOf[msg.sender] >= amount, "Insufficient balance");
        require(to != address(0), "Cannot transfer to zero address");

        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;

        emit Transfer(msg.sender, to, amount);
        return true;
    }
}

/// @title Factory Pattern
/// @notice Fabrica para crear multiples instancias de tokens
contract TokenFactory {
    // Almacenar todas las direcciones de tokens creados
    address[] public deployedTokens;

    // Mapear cada usuario a sus tokens creados
    mapping(address => address[]) public userTokens;

    event TokenCreated(
        address indexed tokenAddress,
        address indexed creator,
        string name,
        string symbol,
        uint256 initialSupply
    );

    /// @notice Crear un nuevo token
    function createToken(
        string memory name,
        string memory symbol,
        uint256 initialSupply
    ) external returns (address) {
        // Crear nueva instancia del contrato SimpleToken
        SimpleToken newToken = new SimpleToken(name, symbol, initialSupply, msg.sender);

        address tokenAddress = address(newToken);

        // Almacenar la direccion del token
        deployedTokens.push(tokenAddress);
        userTokens[msg.sender].push(tokenAddress);

        emit TokenCreated(tokenAddress, msg.sender, name, symbol, initialSupply);

        return tokenAddress;
    }

    /// @notice Obtener todos los tokens desplegados
    function getDeployedTokens() external view returns (address[] memory) {
        return deployedTokens;
    }

    /// @notice Obtener tokens creados por un usuario especifico
    function getUserTokens(address user) external view returns (address[] memory) {
        return userTokens[user];
    }

    /// @notice Obtener el numero total de tokens creados
    function getTotalTokensCreated() external view returns (uint256) {
        return deployedTokens.length;
    }
}
