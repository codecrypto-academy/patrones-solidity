# Scripts de Deployment e Interacción

Este directorio contiene scripts completos de Foundry para desplegar e interactuar con todos los patrones de diseño implementados.

## 📁 Estructura

```
script/
├── Deploy.s.sol                # 🚀 Deployment de TODOS los contratos
├── InteractBank.s.sol          # 🏦 Demo: Checks-Effects-Interactions
├── InteractVaultRoles.s.sol    # 🔐 Demo: Access Restriction
├── InteractTokenSale.s.sol     # ⏸️  Demo: Emergency Stop
├── InteractAuction.s.sol       # 💰 Demo: Withdrawal Pattern
├── InteractFactory.s.sol       # 🏭 Demo: Factory Pattern
├── InteractSingleton.s.sol     # 1️⃣  Demo: Singleton Pattern
├── InteractCrowdfunding.s.sol  # 📊 Demo: State Machine
├── InteractProxy.s.sol         # ⬆️  Demo: Proxy (Upgradeability)
├── InteractDiamond.s.sol       # 💎 Demo: Diamond (EIP-2535)
└── InteractClone.s.sol         # 👯 Demo: Clone (EIP-1167)
```

## 🚀 Uso Rápido

### Opción 1: Demostración Automática Completa

```bash
# Terminal 1: Iniciar Anvil
anvil

# Terminal 2: Ejecutar todas las demos
./run_demo.sh
```

### Opción 2: Deployment y Demos Manuales

#### 1. Iniciar Anvil

```bash
anvil
```

#### 2. Configurar Entorno

```bash
# Copiar archivo de configuración
cp .env.example .env

# El .env ya contiene la clave privada de Anvil (solo para desarrollo)
```

#### 3. Desplegar Todos los Contratos

```bash
forge script script/Deploy.s.sol:DeployAllPatterns \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast \
  -vvv
```

**⚠️ IMPORTANTE:** Guarda las direcciones que aparecen en el output y agrégalas a tu `.env`:

```env
BANK_ADDRESS=0x...
VAULT_WITH_ROLES_ADDRESS=0x...
TOKEN_SALE_ADDRESS=0x...
# ... etc
```

#### 4. Ejecutar Demos Individuales

```bash
# Ejemplo: Demo del patrón Factory
forge script script/InteractFactory.s.sol:InteractFactory \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast
```

## 📋 Descripción de Cada Script

### Deploy.s.sol
**Propósito:** Desplegar todos los contratos de patrones en una sola transacción.

**Output:**
- Direcciones de todos los contratos desplegados
- Variables de entorno para copiar a `.env`
- Resumen de gas usado

**Contratos desplegados:**
- 4 contratos de seguridad
- 2 contratos creacionales
- 1 contrato comportamental
- 3 contratos de actualización
- 4 contratos avanzados

### InteractBank.s.sol
**Patrón:** Checks-Effects-Interactions

**Demuestra:**
- ✅ Depósitos seguros
- ✅ Retiros siguiendo el orden correcto
- ✅ Prevención de reentrancy

**Operaciones:**
1. Depositar 2 ETH
2. Depositar 1 ETH adicional
3. Retirar 1 ETH
4. Verificar balances

### InteractVaultRoles.s.sol
**Patrón:** Access Restriction

**Demuestra:**
- ✅ Roles jerárquicos (Owner > Admin > Operator)
- ✅ Modificadores de acceso
- ✅ Gestión de permisos

**Operaciones:**
1. Agregar admin
2. Agregar operator
3. Depositar fondos
4. Intentar retiros con diferentes roles

### InteractTokenSale.s.sol
**Patrón:** Emergency Stop

**Demuestra:**
- ✅ Operación normal (compra de tokens)
- ✅ Pausa de emergencia
- ✅ Reanudación de operaciones

**Operaciones:**
1. Comprar tokens
2. Pausar contrato
3. Intentar comprar (falla)
4. Reanudar
5. Comprar más tokens

### InteractAuction.s.sol
**Patrón:** Withdrawal (Pull over Push)

**Demuestra:**
- ✅ Múltiples ofertas
- ✅ Acumulación de fondos pendientes
- ✅ Retiro (pull) por usuarios

**Operaciones:**
1. Primera oferta (1 ETH)
2. Segunda oferta superior (2 ETH)
3. Primer oferente retira fondos
4. Finalizar subasta

### InteractFactory.s.sol
**Patrón:** Factory

**Demuestra:**
- ✅ Creación de múltiples tokens
- ✅ Seguimiento de tokens creados
- ✅ Transferencias independientes

**Operaciones:**
1. Crear 3 tokens diferentes
2. Verificar estadísticas
3. Transferir tokens
4. Listar todos los tokens

### InteractSingleton.s.sol
**Patrón:** Singleton

**Demuestra:**
- ✅ Instancia única garantizada
- ✅ Registro global compartido
- ✅ Prevención de múltiples instancias

**Operaciones:**
1. Desplegar singleton
2. Verificar unicidad
3. Agregar entradas al registro
4. Leer y actualizar entradas

### InteractCrowdfunding.s.sol
**Patrón:** State Machine

**Demuestra:**
- ✅ Transiciones de estado
- ✅ Validación de operaciones por estado
- ✅ Ciclo de vida completo

**Operaciones:**
1. Verificar estado inicial (Inactive)
2. Iniciar campaña (→ Fundraising)
3. Recibir contribuciones
4. Alcanzar objetivo
5. Finalizar (→ Successful)
6. Retirar fondos (→ Closed)

### InteractProxy.s.sol
**Patrón:** Proxy (Upgradeability)

**Demuestra:**
- ✅ Implementación V1
- ✅ Actualización a V2
- ✅ Preservación de estado
- ✅ Nueva funcionalidad en V2

**Operaciones:**
1. Inicializar con V1
2. Usar funcionalidad V1
3. Actualizar a V2
4. Verificar estado preservado
5. Usar nueva funcionalidad V2

### InteractDiamond.s.sol
**Patrón:** Diamond (EIP-2535)

**Demuestra:**
- ✅ Múltiples facetas (módulos)
- ✅ Enrutamiento de funciones
- ✅ Almacenamiento compartido

**Operaciones:**
1. Agregar faceta de usuarios
2. Agregar faceta de balances
3. Registrar usuarios
4. Gestionar balances
5. Transferir entre usuarios

### InteractClone.s.sol
**Patrón:** Clone (EIP-1167)

**Demuestra:**
- ✅ Despliegue ultra-eficiente
- ✅ Estados independientes
- ✅ Ahorro de gas (~10x)

**Operaciones:**
1. Verificar implementación maestra
2. Crear 3 vaults (clones)
3. Depositar en cada vault
4. Verificar independencia de estado
5. Retirar de un vault

## 📊 Comparación de Operaciones

| Script | Transacciones | Gas Aproximado | Conceptos Demostrados |
|--------|--------------|----------------|----------------------|
| Deploy | 14 | ~15M | Deployment masivo |
| Bank | 4 | ~500K | Seguridad básica |
| VaultRoles | 6 | ~800K | Control de acceso |
| TokenSale | 6 | ~700K | Circuit breaker |
| Auction | 6 | ~900K | Pull pattern |
| Factory | 5 | ~2M | Creación masiva |
| Singleton | 4 | ~900K | Instancia única |
| Crowdfunding | 8 | ~1.5M | Estados y ciclo de vida |
| Proxy | 6 | ~1.2M | Actualización |
| Diamond | 7 | ~2M | Modularidad infinita |
| Clone | 5 | ~800K | Eficiencia extrema |

## 🔧 Troubleshooting

### Error: "PRIVATE_KEY not set"

```bash
cp .env.example .env
# Verificar que .env contiene PRIVATE_KEY
```

### Error: "Address not found"

Ejecutar primero el deployment:

```bash
forge script script/Deploy.s.sol:DeployAllPatterns \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast
```

### Error: "Connection refused"

Verificar que Anvil está corriendo:

```bash
anvil
```

### Reiniciar Todo

```bash
# Ctrl+C en Anvil, luego:
anvil

# En otra terminal:
forge script script/Deploy.s.sol:DeployAllPatterns \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast
```

## 🎯 Para Estudiantes

### Orden Recomendado de Estudio

1. **Principiantes:**
   - Bank (Checks-Effects-Interactions)
   - VaultRoles (Access Restriction)
   - Factory

2. **Intermedios:**
   - TokenSale (Emergency Stop)
   - Auction (Withdrawal)
   - Singleton
   - Crowdfunding (State Machine)

3. **Avanzados:**
   - Proxy (Upgradeability)
   - Diamond (EIP-2535)
   - Clone (EIP-1167)

### Ejercicios Sugeridos

1. **Modificar scripts:** Cambia cantidades, nombres, parámetros
2. **Agregar funcionalidad:** Extiende los scripts con nuevas operaciones
3. **Comparar gas:** Ejecuta scripts y compara costos
4. **Combinar patrones:** Crea scripts que usen múltiples patrones

## 📚 Recursos Adicionales

- [GUIA_DEMOS.md](./GUIA_DEMOS.md) - Guía detallada paso a paso
- [PATRONES_IMPLEMENTADOS.md](./PATRONES_IMPLEMENTADOS.md) - Documentación de patrones
- [Foundry Book](https://book.getfoundry.sh/) - Documentación oficial

## ⚡ Tips de Performance

- Usar `--broadcast` solo cuando necesites enviar transacciones
- Usar `-vvv` para debug detallado
- Usar `--gas-report` para análisis de gas
- Mantener Anvil corriendo entre demos para mayor velocidad

¡Disfruta explorando los patrones de diseño! 🚀
