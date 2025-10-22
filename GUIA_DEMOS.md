# Guía de Demostraciones - Patrones de Diseño en Solidity

Esta guía explica cómo ejecutar las demostraciones interactivas de todos los patrones de diseño implementados en Anvil (red local de Ethereum).

## Requisitos Previos

1. **Foundry instalado** - [Instalar Foundry](https://book.getfoundry.sh/getting-started/installation)
2. **Terminal con bash** - Linux, macOS, o WSL en Windows

## Inicio Rápido

### Opción 1: Demostración Completa Automática

```bash
# Terminal 1: Iniciar Anvil
anvil

# Terminal 2: Ejecutar todas las demos
./run_demo.sh
```

Este script ejecutará automáticamente:
1. Deployment de todos los contratos
2. Demostración interactiva de cada patrón
3. Pausas entre demos para revisar el output

### Opción 2: Demos Individuales

#### Paso 1: Iniciar Anvil

```bash
# En una terminal separada
anvil
```

Anvil iniciará una red local de Ethereum con:
- 10 cuentas pre-financiadas con 10,000 ETH cada una
- URL RPC: `http://127.0.0.1:8545`
- Chain ID: 31337

#### Paso 2: Configurar Variables de Entorno

```bash
# Copiar archivo de ejemplo
cp .env.example .env

# El archivo ya contiene la clave privada de la primera cuenta de Anvil
# ADVERTENCIA: Esta clave es SOLO para desarrollo local, NUNCA en producción
```

#### Paso 3: Deploy de Todos los Contratos

```bash
forge script script/Deploy.s.sol:DeployAllPatterns \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast \
  -vvv
```

**Guarda las direcciones** que aparecen en el output. Agrégalas a tu archivo `.env`.

#### Paso 4: Ejecutar Demos Individuales

Ahora puedes ejecutar cualquier demo individual:

##### 1. Checks-Effects-Interactions Pattern (Bank)

```bash
forge script script/InteractBank.s.sol:InteractBank \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast
```

**Demuestra:**
- Depósitos en un banco
- Retiros seguros
- Orden correcto para prevenir reentrancy

##### 2. Access Restriction Pattern (VaultWithRoles)

```bash
forge script script/InteractVaultRoles.s.sol:InteractVaultRoles \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast
```

**Demuestra:**
- Roles: Owner, Admin, Operator
- Permisos jerárquicos
- Gestión de acceso

##### 3. Emergency Stop Pattern (TokenSale)

```bash
forge script script/InteractTokenSale.s.sol:InteractTokenSale \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast
```

**Demuestra:**
- Compra de tokens normal
- Pausa de emergencia
- Reanudación de operaciones

##### 4. Withdrawal Pattern (Auction)

```bash
forge script script/InteractAuction.s.sol:InteractAuction \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast
```

**Demuestra:**
- Subastas con múltiples oferentes
- Patrón Pull: usuarios retiran fondos
- Prevención de fallos en transferencias

##### 5. Factory Pattern (TokenFactory)

```bash
forge script script/InteractFactory.s.sol:InteractFactory \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast
```

**Demuestra:**
- Creación de múltiples tokens
- Seguimiento de tokens creados
- Transferencias entre cuentas

##### 6. Singleton Pattern (GlobalRegistry)

```bash
forge script script/InteractSingleton.s.sol:InteractSingleton \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast
```

**Demuestra:**
- Instancia única en blockchain
- Registro global de configuraciones
- Prevención de múltiples instancias

##### 7. State Machine Pattern (Crowdfunding)

```bash
forge script script/InteractCrowdfunding.s.sol:InteractCrowdfunding \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast
```

**Demuestra:**
- Estados del ciclo de vida
- Transiciones válidas
- Crowdfunding exitoso

##### 8. Proxy Pattern (Upgradeability)

```bash
forge script script/InteractProxy.s.sol:InteractProxy \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast
```

**Demuestra:**
- Actualización de V1 a V2
- Preservación de estado
- Nueva funcionalidad en V2

##### 9. Diamond Pattern (EIP-2535)

```bash
forge script script/InteractDiamond.s.sol:InteractDiamond \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast
```

**Demuestra:**
- Múltiples facetas (módulos)
- Almacenamiento compartido
- Contrato sin límite de tamaño

##### 10. Clone Pattern (EIP-1167)

```bash
forge script script/InteractClone.s.sol:InteractClone \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast
```

**Demuestra:**
- Clones de bajo costo
- Estados independientes
- Ahorro masivo de gas

## Estructura de Archivos

```
script/
├── Deploy.s.sol              # Deployment de todos los contratos
├── InteractBank.s.sol        # Demo: Checks-Effects-Interactions
├── InteractVaultRoles.s.sol  # Demo: Access Restriction
├── InteractTokenSale.s.sol   # Demo: Emergency Stop
├── InteractAuction.s.sol     # Demo: Withdrawal Pattern
├── InteractFactory.s.sol     # Demo: Factory Pattern
├── InteractSingleton.s.sol   # Demo: Singleton Pattern
├── InteractCrowdfunding.s.sol # Demo: State Machine
├── InteractProxy.s.sol       # Demo: Proxy Pattern
├── InteractDiamond.s.sol     # Demo: Diamond Pattern
└── InteractClone.s.sol       # Demo: Clone Pattern
```

## Troubleshooting

### Error: "PRIVATE_KEY not found"

```bash
# Asegúrate de que .env existe y contiene:
PRIVATE_KEY=0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
RPC_URL=http://127.0.0.1:8545
```

### Error: "Contract address not found"

Ejecuta primero el script de deployment:

```bash
forge script script/Deploy.s.sol:DeployAllPatterns \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast
```

### Error: "Connection refused"

Verifica que Anvil está corriendo:

```bash
# En otra terminal
anvil
```

### Reiniciar Demostración

Para empezar de cero:

```bash
# Detener Anvil (Ctrl+C) y reiniciarlo
anvil

# En otra terminal, volver a ejecutar deployment
forge script script/Deploy.s.sol:DeployAllPatterns \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast
```

## Conceptos Clave por Patrón

### Seguridad
- **Checks-Effects-Interactions:** Orden de operaciones para prevenir reentrancy
- **Access Restriction:** Control basado en roles
- **Emergency Stop:** Circuit breaker para pausar funciones
- **Withdrawal:** Pull over Push para transferencias seguras

### Creación
- **Factory:** Despliegue programático de múltiples contratos
- **Singleton:** Garantía de instancia única

### Comportamiento
- **State Machine:** Ciclo de vida con estados y transiciones

### Actualización
- **Proxy:** Separación de lógica y almacenamiento con delegatecall

### Avanzados
- **Diamond:** Modularidad ilimitada con múltiples facetas
- **Clone:** Despliegue ultra-eficiente con minimal proxy

## Recursos Adicionales

- [Foundry Book](https://book.getfoundry.sh/)
- [Solidity Patterns](https://fravoll.github.io/solidity-patterns/)
- [EIP-1167: Minimal Proxy](https://eips.ethereum.org/EIPS/eip-1167)
- [EIP-2535: Diamond](https://eips.ethereum.org/EIPS/eip-2535)

## Consejos para Estudiantes

1. **Ejecuta las demos en orden** para ver la progresión de complejidad
2. **Lee el código** de cada patrón mientras ves la demo
3. **Experimenta** modificando los scripts de interacción
4. **Compara** el gas usado entre patrones similares
5. **Pregunta** por qué cada patrón resuelve su problema específico

¡Disfruta aprendiendo los patrones de diseño en Solidity! 🚀
