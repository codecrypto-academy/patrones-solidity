#!/bin/bash

# Script para ejecutar demostracion completa de todos los patrones de diseño
# Este script debe ejecutarse con Anvil corriendo en otra terminal

set -e

echo "=========================================="
echo "    PATRONES DE DISEÑO EN SOLIDITY"
echo "     Demostración Completa en Anvil"
echo "=========================================="
echo ""

# Colores para output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Verificar que Anvil está corriendo
echo -e "${YELLOW}Verificando que Anvil está corriendo...${NC}"
if ! curl -s -X POST --data '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}' http://127.0.0.1:8545 > /dev/null; then
    echo -e "${YELLOW}Anvil no está corriendo. Por favor ejecuta en otra terminal:${NC}"
    echo "  anvil"
    exit 1
fi
echo -e "${GREEN}✓ Anvil está corriendo${NC}"
echo ""

# Crear archivo .env si no existe
if [ ! -f .env ]; then
    echo -e "${YELLOW}Creando archivo .env...${NC}"
    cp .env.example .env
    echo -e "${GREEN}✓ Archivo .env creado${NC}"
fi

# Source .env
source .env

echo "=========================================="
echo "  PASO 1: DEPLOYMENT DE TODOS LOS CONTRATOS"
echo "=========================================="
echo ""
ç
echo ""
echo -e "${GREEN}✓ Deployment completado${NC}"
echo ""

# Extraer direcciones del output
echo -e "${YELLOW}Extrayendo direcciones de contratos...${NC}"

export BANK_ADDRESS=$(grep "Bank (Checks-Effects-Interactions):" deploy_output.log | awk '{print $NF}')
export VAULT_WITH_ROLES_ADDRESS=$(grep "VaultWithRoles (Access Restriction):" deploy_output.log | awk '{print $NF}')
export TOKEN_SALE_ADDRESS=$(grep "TokenSale (Emergency Stop):" deploy_output.log | awk '{print $NF}')
export AUCTION_ADDRESS=$(grep "Auction (Withdrawal Pattern):" deploy_output.log | awk '{print $NF}')
export TOKEN_FACTORY_ADDRESS=$(grep "TokenFactory (Factory Pattern):" deploy_output.log | awk '{print $NF}')
export SINGLETON_FACTORY_ADDRESS=$(grep "SingletonFactory (Singleton Pattern):" deploy_output.log | awk '{print $NF}')
export CROWDFUNDING_ADDRESS=$(grep "CrowdfundingCampaign (State Machine):" deploy_output.log | awk '{print $NF}')
export IMPL_V1_ADDRESS=$(grep "ImplementationV1:" deploy_output.log | awk '{print $NF}')
export IMPL_V2_ADDRESS=$(grep "ImplementationV2:" deploy_output.log | awk '{print $NF}')
export PROXY_ADDRESS=$(grep "UpgradeableProxy (Proxy Pattern):" deploy_output.log | awk '{print $NF}')
export DIAMOND_ADDRESS=$(grep "Diamond (Diamond Pattern/EIP-2535):" deploy_output.log | awk '{print $NF}')
export USER_FACET_ADDRESS=$(grep "UserManagementFacet:" deploy_output.log | awk '{print $NF}')
export BALANCE_FACET_ADDRESS=$(grep "BalanceManagementFacet:" deploy_output.log | awk '{print $NF}')
export VAULT_FACTORY_ADDRESS=$(grep "VaultFactory (Clone Pattern/EIP-1167):" deploy_output.log | awk '{print $NF}')

echo -e "${GREEN}✓ Direcciones extraídas${NC}"
echo ""

# Función para ejecutar demos
run_demo() {
    local script=$1
    local pattern=$2

    echo ""
    echo "=========================================="
    echo "  $pattern"
    echo "=========================================="
    echo ""
    forge script $script --rpc-url $RPC_URL --broadcast -vvv
    echo ""
    echo -e "${GREEN}✓ Demo completado${NC}"
    echo ""
    read -p "Presiona ENTER para continuar con el siguiente patrón..."
}

# Ejecutar demos de cada patrón
echo ""
echo "=========================================="
echo "  PASO 2: DEMOSTRACIONES INTERACTIVAS"
echo "=========================================="
echo ""

run_demo "script/InteractBank.s.sol:InteractBank" "PATRÓN: Checks-Effects-Interactions"
run_demo "script/InteractVaultRoles.s.sol:InteractVaultRoles" "PATRÓN: Access Restriction"
run_demo "script/InteractTokenSale.s.sol:InteractTokenSale" "PATRÓN: Emergency Stop"
run_demo "script/InteractAuction.s.sol:InteractAuction" "PATRÓN: Withdrawal (Pull over Push)"
run_demo "script/InteractFactory.s.sol:InteractFactory" "PATRÓN: Factory"
run_demo "script/InteractSingleton.s.sol:InteractSingleton" "PATRÓN: Singleton"
run_demo "script/InteractCrowdfunding.s.sol:InteractCrowdfunding" "PATRÓN: State Machine"
run_demo "script/InteractProxy.s.sol:InteractProxy" "PATRÓN: Proxy (Upgradeability)"
run_demo "script/InteractDiamond.s.sol:InteractDiamond" "PATRÓN: Diamond (EIP-2535)"
run_demo "script/InteractClone.s.sol:InteractClone" "PATRÓN: Clone (EIP-1167)"

echo ""
echo "=========================================="
echo "     ✓ DEMOSTRACIÓN COMPLETA"
echo "=========================================="
echo ""
echo -e "${GREEN}Has completado la demostración de todos los patrones!${NC}"
echo ""
echo "Patrones demostrados:"
echo "  ✓ Checks-Effects-Interactions"
echo "  ✓ Access Restriction"
echo "  ✓ Emergency Stop"
echo "  ✓ Withdrawal Pattern"
echo "  ✓ Factory Pattern"
echo "  ✓ Singleton Pattern"
echo "  ✓ State Machine"
echo "  ✓ Proxy Pattern"
echo "  ✓ Diamond Pattern"
echo "  ✓ Clone Pattern"
echo ""
echo "Para revisar los logs, consulta: deploy_output.log"
echo ""
