# Patrones de Diseño en Solidity

Implementación educativa completa de los patrones de diseño más importantes en Solidity para desarrollo de contratos inteligentes en Ethereum.

## 🎯 Descripción del Proyecto

Este repositorio contiene **10 patrones de diseño** implementados con:
- ✅ Código bien documentado con NatSpec
- ✅ Tests exhaustivos (52 tests, 100% passing)
- ✅ Scripts de deployment para Anvil
- ✅ Scripts de demostración interactiva
- ✅ Sin warnings de compilación
- ✅ Ejemplos prácticos y educativos

## 📚 Patrones Implementados

### 🔒 Patrones de Seguridad (4)
1. **Checks-Effects-Interactions** - Prevención de reentrancy
2. **Access Restriction** - Control de acceso basado en roles
3. **Emergency Stop** - Circuit breaker para pausar funciones
4. **Withdrawal Pattern** - Pull over Push para transferencias

### 🏭 Patrones Creacionales (2)
5. **Factory Pattern** - Creación de múltiples contratos
6. **Singleton Pattern** - Garantía de instancia única

### 📊 Patrones Comportamentales (1)
7. **State Machine** - Gestión de ciclo de vida con estados

### ⬆️ Patrones de Actualización (1)
8. **Proxy Pattern** - Contratos actualizables

### 💎 Patrones Avanzados (2)
9. **Diamond Pattern (EIP-2535)** - Modularidad ilimitada
10. **Clone Pattern (EIP-1167)** - Despliegue ultra-eficiente

## 🚀 Inicio Rápido

### Requisitos Previos

- [Foundry](https://book.getfoundry.sh/getting-started/installation) instalado
- Terminal con bash (Linux, macOS, WSL)

### Compilar y Testear

```bash
# Clonar el repositorio
git clone <repo-url>
cd patrones-de-diseño

# Instalar dependencias
forge install

# Compilar todos los contratos
forge build

# Ejecutar todos los tests
forge test

# Ver resumen de tests
forge test --summary
```

### Demostración Completa en Anvil

```bash
# Terminal 1: Iniciar red local
anvil

# Terminal 2: Ejecutar todas las demos
./run_demo.sh
```

Este script ejecutará:
1. ✅ Deployment de todos los contratos
2. ✅ Demostración interactiva de cada patrón
3. ✅ Explicaciones de conceptos clave

## 📁 Estructura del Proyecto

```
patrones-de-diseño/
├── src/
│   ├── security/          # Patrones de seguridad
│   ├── creational/        # Patrones creacionales
│   ├── behavioral/        # Patrones comportamentales
│   ├── upgradeability/    # Patrones de actualización
│   └── advanced/          # Patrones avanzados
├── test/
│   ├── SecurityPatterns.t.sol
│   ├── CreationalPatterns.t.sol
│   ├── BehavioralPatterns.t.sol
│   ├── UpgradeabilityPatterns.t.sol
│   └── AdvancedPatterns.t.sol
├── script/
│   ├── Deploy.s.sol              # Deployment completo
│   ├── InteractBank.s.sol        # Demo Checks-Effects-Interactions
│   ├── InteractVaultRoles.s.sol  # Demo Access Restriction
│   ├── InteractTokenSale.s.sol   # Demo Emergency Stop
│   ├── InteractAuction.s.sol     # Demo Withdrawal
│   ├── InteractFactory.s.sol     # Demo Factory
│   ├── InteractSingleton.s.sol   # Demo Singleton
│   ├── InteractCrowdfunding.s.sol # Demo State Machine
│   ├── InteractProxy.s.sol       # Demo Proxy
│   ├── InteractDiamond.s.sol     # Demo Diamond
│   └── InteractClone.s.sol       # Demo Clone
├── PATRONES_IMPLEMENTADOS.md    # Documentación detallada de patrones
├── GUIA_DEMOS.md                # Guía paso a paso de demos
├── SCRIPTS_README.md            # Documentación de scripts
└── run_demo.sh                  # Script maestro de demostración
```

## 🎓 Uso Educativo

### Para Estudiantes

Orden recomendado de aprendizaje:

**Nivel Básico:**
1. Checks-Effects-Interactions (seguridad básica)
2. Access Restriction (control de acceso)
3. Factory Pattern (creación de contratos)

**Nivel Intermedio:**
4. Emergency Stop (circuit breaker)
5. Withdrawal Pattern (pull over push)
6. Singleton Pattern (instancia única)
7. State Machine (ciclo de vida)

**Nivel Avanzado:**
8. Proxy Pattern (actualización)
9. Diamond Pattern (modularidad)
10. Clone Pattern (eficiencia)

### Para Profesores

Cada patrón incluye:
- 📝 Código fuente completo y comentado
- ✅ Tests unitarios exhaustivos
- 🎬 Script de demostración interactiva
- 📚 Documentación con casos de uso reales
- 💡 Explicación de conceptos clave

## 🧪 Testing

```bash
# Todos los tests
forge test

# Tests específicos por categoría
forge test --match-contract SecurityPatterns
forge test --match-contract CreationalPatterns
forge test --match-contract BehavioralPatterns
forge test --match-contract UpgradeabilityPatterns
forge test --match-contract AdvancedPatterns

# Tests con verbosidad
forge test -vvv

# Reporte de gas
forge test --gas-report
```

### Resultados de Tests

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

Total: 52/52 tests passed ✅
```

## 🔧 Deployment y Demos Individuales

### Deployment

```bash
# Iniciar Anvil
anvil

# Deploy todos los contratos
forge script script/Deploy.s.sol:DeployAllPatterns \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast
```

### Demos Individuales

```bash
# Ejemplo: Demo del Factory Pattern
forge script script/InteractFactory.s.sol:InteractFactory \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast
```

Ver [GUIA_DEMOS.md](./GUIA_DEMOS.md) para instrucciones detalladas.

## 📖 Documentación

- **[PATRONES_IMPLEMENTADOS.md](./PATRONES_IMPLEMENTADOS.md)** - Descripción completa de cada patrón con ejemplos
- **[GUIA_DEMOS.md](./GUIA_DEMOS.md)** - Guía paso a paso para ejecutar demostraciones
- **[SCRIPTS_README.md](./SCRIPTS_README.md)** - Documentación de scripts de deployment e interacción
- **[CLAUDE.md](./CLAUDE.md)** - Guía de desarrollo del proyecto

## 🎯 Casos de Uso por Patrón

| Patrón | Casos de Uso Reales |
|--------|---------------------|
| Checks-Effects-Interactions | DeFi protocols, DEXs, Lending platforms |
| Access Restriction | DAOs, Multi-sig wallets, Protocol governance |
| Emergency Stop | DeFi protocols, Token sales, Critical infrastructure |
| Withdrawal | Auctions, Staking rewards, Payment splitters |
| Factory | Token launches, NFT collections, Account abstraction |
| Singleton | Global registries, Configuration managers |
| State Machine | Crowdfunding, Escrow, Vesting schedules |
| Proxy | Protocol upgrades, Bug fixes, Feature additions |
| Diamond | Complex protocols, DeFi composability |
| Clone | Wallet factories, Token vesting, Vault systems |

## ⚠️ Notas de Seguridad

Estos contratos son **ejemplos educativos**. No están auditados y **no deben usarse en producción** sin:

1. Auditoría de seguridad completa
2. Revisión por expertos
3. Testing exhaustivo adicional
4. Consideración del contexto específico

## 🛠️ Tecnologías Utilizadas

- **Solidity** ^0.8.13 - Lenguaje de contratos
- **Foundry** - Framework de desarrollo y testing
  - Forge - Compilación y testing
  - Anvil - Red local de Ethereum
  - Cast - Herramientas CLI
- **OpenZeppelin** patterns - Mejores prácticas

## 📚 Recursos Adicionales

- [Solidity Documentation](https://docs.soliditylang.org/)
- [Foundry Book](https://book.getfoundry.sh/)
- [Solidity Patterns](https://fravoll.github.io/solidity-patterns/)
- [OpenZeppelin Contracts](https://docs.openzeppelin.com/contracts/)
- [EIP-1167: Minimal Proxy](https://eips.ethereum.org/EIPS/eip-1167)
- [EIP-2535: Diamonds](https://eips.ethereum.org/EIPS/eip-2535)
- [Ethereum Smart Contract Best Practices](https://consensys.github.io/smart-contract-best-practices/)

## 🤝 Contribuciones

Este proyecto es educativo. Las contribuciones son bienvenidas:

1. Fork del repositorio
2. Crear rama de feature (`git checkout -b feature/AmazingFeature`)
3. Commit de cambios (`git commit -m 'Add AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abrir Pull Request

## 📄 Licencia

MIT License - Ver archivo [LICENSE](./LICENSE) para detalles.

## 👨‍💻 Autor

Creado con fines educativos para enseñar patrones de diseño en Solidity.

## ⭐ Agradecimientos

- Comunidad de Ethereum
- Foundry team
- OpenZeppelin
- Todos los contribuidores de patrones de diseño en Solidity

---

**¿Preguntas? ¿Sugerencias?** Abre un issue o contribuye al proyecto!

🚀 **¡Disfruta aprendiendo patrones de diseño en Solidity!**
