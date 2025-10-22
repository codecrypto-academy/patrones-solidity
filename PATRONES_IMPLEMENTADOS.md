# Patrones de Diseño en Solidity - Ejemplos Implementados

Este repositorio contiene implementaciones educativas de los patrones de diseño más importantes en Solidity para desarrollo de contratos inteligentes en Ethereum.

## Estructura del Proyecto

```
src/
├── security/          # Patrones de Seguridad
├── creational/        # Patrones Creacionales
├── behavioral/        # Patrones Comportamentales
├── upgradeability/    # Patrones de Actualización
└── advanced/          # Patrones Avanzados

test/
├── SecurityPatterns.t.sol
├── CreationalPatterns.t.sol
├── BehavioralPatterns.t.sol
├── UpgradeabilityPatterns.t.sol
└── AdvancedPatterns.t.sol
```

## Patrones Implementados

### 1. Patrones de Seguridad (Security Patterns)

#### Checks-Effects-Interactions (`src/security/ChecksEffectsInteractions.sol`)
- **Contrato:** `Bank`
- **Propósito:** Prevenir ataques de reentrancy
- **Características:**
  - Validación de condiciones (Checks)
  - Actualización de estado (Effects)
  - Llamadas externas al final (Interactions)
- **Caso de uso:** Sistema bancario simple con depósitos y retiros

#### Access Restriction (`src/security/AccessRestriction.sol`)
- **Contrato:** `VaultWithRoles`
- **Propósito:** Control de acceso basado en roles
- **Características:**
  - Roles: Owner, Admin, Operator
  - Modificadores: `onlyOwner`, `onlyAdmin`, `onlyOperator`
  - Gestión jerárquica de permisos
- **Caso de uso:** Bóveda con control de acceso multi-nivel

#### Emergency Stop / Circuit Breaker (`src/security/EmergencyStop.sol`)
- **Contrato:** `TokenSale`
- **Propósito:** Pausar funciones críticas en emergencias
- **Características:**
  - Estado de pausa (`paused`)
  - Modificadores: `whenNotPaused`, `whenPaused`
  - Retiro de emergencia
- **Caso de uso:** Venta de tokens con capacidad de pausa

#### Withdrawal Pattern (Pull over Push) (`src/security/WithdrawalPattern.sol`)
- **Contrato:** `Auction`
- **Propósito:** Evitar fallos en transferencias y reentrancy
- **Características:**
  - Balance pendiente por usuario (`pendingReturns`)
  - Función `withdraw()` para que usuarios reclamen fondos
  - No envío automático de fondos
- **Caso de uso:** Sistema de subasta

### 2. Patrones Creacionales (Creational Patterns)

#### Factory Pattern (`src/creational/FactoryPattern.sol`)
- **Contratos:** `TokenFactory` y `SimpleToken`
- **Propósito:** Crear múltiples instancias de contratos
- **Características:**
  - Despliegue programático de tokens
  - Registro de tokens creados
  - Seguimiento por usuario
- **Caso de uso:** Fábrica de tokens ERC20 simplificados

#### Singleton Pattern (`src/creational/SingletonPattern.sol`)
- **Contratos:** `GlobalRegistry` y `SingletonFactory`
- **Propósito:** Asegurar una única instancia del contrato
- **Características:**
  - Validación de instancia única
  - Registro global de key-value
  - Factory que garantiza un solo despliegue
- **Caso de uso:** Registro global compartido

### 3. Patrones Comportamentales (Behavioral Patterns)

#### State Machine (`src/behavioral/StateMachine.sol`)
- **Contrato:** `CrowdfundingCampaign`
- **Propósito:** Controlar el ciclo de vida del contrato
- **Características:**
  - Estados: Inactive, Fundraising, Successful, Failed, Closed
  - Transiciones de estado validadas
  - Modificador `inState`
- **Caso de uso:** Campaña de crowdfunding con estados definidos

### 4. Patrones de Actualización (Upgradeability Patterns)

#### Proxy Pattern (`src/upgradeability/ProxyPattern.sol`)
- **Contratos:** `UpgradeableProxy`, `ImplementationV1`, `ImplementationV2`
- **Propósito:** Actualizar lógica sin cambiar la dirección
- **Características:**
  - Patrón proxy con `delegatecall`
  - Almacenamiento persistente
  - Función `upgradeTo()`
  - Storage slot pattern (EIP-1967)
- **Caso de uso:** Contrato actualizable con dos versiones

### 5. Patrones Avanzados (Advanced Patterns)

#### Diamond Pattern / EIP-2535 (`src/advanced/DiamondPattern.sol`)
- **Contratos:** `Diamond`, `UserManagementFacet`, `BalanceManagementFacet`
- **Propósito:** Superar límites de tamaño, modularidad ilimitada
- **Características:**
  - Múltiples facetas (módulos)
  - Función `addFacet()` y `removeFacet()`
  - Router con `delegatecall`
  - Almacenamiento compartido entre facetas
- **Caso de uso:** Sistema modular con gestión de usuarios y balances

#### Clone Pattern / EIP-1167 (`src/advanced/ClonePattern.sol`)
- **Contratos:** `VaultFactory`, `VaultImplementation`
- **Propósito:** Despliegue eficiente de contratos idénticos
- **Características:**
  - Minimal Proxy Contract
  - Ahorro masivo de gas en despliegue
  - Patrón `initialize()` en lugar de constructor
  - Soporte CREATE2 para direcciones determinísticas
- **Caso de uso:** Fábrica de bóvedas personales

## Ejecutar Tests

```bash
# Compilar todos los contratos
forge build

# Ejecutar todos los tests
forge test

# Ejecutar tests con resumen
forge test --summary

# Ejecutar tests con verbosidad
forge test -vvv

# Ejecutar tests de un patrón específico
forge test --match-contract SecurityPatterns
forge test --match-contract CreationalPatterns
forge test --match-contract BehavioralPatterns
forge test --match-contract UpgradeabilityPatterns
forge test --match-contract AdvancedPatterns
```

## Resultados de Tests

```
╭----------------------+--------+--------+---------╮
| Test Suite           | Passed | Failed | Skipped |
+==================================================+
| ClonePatternTest     | 7      | 0      | 0       |
| DiamondPatternTest   | 4      | 0      | 0       |
| StateMachineTest     | 9      | 0      | 0       |
| FactoryPatternTest   | 4      | 0      | 0       |
| SingletonPatternTest | 5      | 0      | 0       |
| AuctionTest          | 3      | 0      | 0       |
| BankTest             | 3      | 0      | 0       |
| TokenSaleTest        | 4      | 0      | 0       |
| VaultWithRolesTest   | 5      | 0      | 0       |
| ProxyPatternTest     | 6      | 0      | 0       |
╰----------------------+--------+--------+---------╯

Total: 52 tests passed ✅
```

## Conceptos Clave por Patrón

### Seguridad
- **Checks-Effects-Interactions:** Orden de ejecución para prevenir reentrancy
- **Access Restriction:** Control granular de permisos
- **Emergency Stop:** Botón de pánico para pausar operaciones
- **Withdrawal:** Usuario reclama fondos vs. envío automático

### Creación
- **Factory:** Despliegue en masa de contratos similares
- **Singleton:** Garantía de instancia única

### Comportamiento
- **State Machine:** Ciclo de vida con estados y transiciones

### Actualización
- **Proxy:** Separación de lógica y almacenamiento con `delegatecall`

### Avanzados
- **Diamond:** Módulos ilimitados compartiendo almacenamiento
- **Clone:** Proxy mínimo para despliegues eficientes

## Casos de Uso Reales

- **DeFi:** Patrones Proxy, Diamond, Factory
- **DAOs:** State Machine, Access Restriction
- **NFTs:** Factory, Clone
- **Subastas:** Withdrawal, State Machine
- **Protocolos:** Emergency Stop, Checks-Effects-Interactions

## Notas de Seguridad

⚠️ **Estos contratos son ejemplos educativos.** No están auditados y no deben usarse en producción sin una revisión exhaustiva de seguridad.

## Recursos Adicionales

- [Solidity Patterns](https://fravoll.github.io/solidity-patterns/)
- [EIP-1167: Minimal Proxy Contract](https://eips.ethereum.org/EIPS/eip-1167)
- [EIP-2535: Diamonds, Multi-Facet Proxy](https://eips.ethereum.org/EIPS/eip-2535)
- [OpenZeppelin Contracts](https://docs.openzeppelin.com/contracts/)
- [Foundry Book](https://book.getfoundry.sh/)
