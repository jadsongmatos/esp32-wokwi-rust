#!/bin/bash
# Script para rodar o simulador Wokwi CLI
# Uso: ./run_wokwi.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Carregar token do .bashrc se não estiver definido
if [ -z "$WOKWI_CLI_TOKEN" ]; then
    source ~/.bashrc 2>/dev/null || true
fi

# Verificar token
if [ -z "$WOKWI_CLI_TOKEN" ]; then
    echo "❌ WOKWI_CLI_TOKEN não definido!"
    echo ""
    echo "1. Acesse: https://wokwi.com/dashboard/ci"
    echo "2. Faça login e copie seu token"
    echo "3. Adicione ao ~/.bashrc:"
    echo "   export WOKWI_CLI_TOKEN='seu-token-aqui'"
    echo ""
    exit 1
fi

# Adicionar wokwi-cli ao PATH
export PATH="$HOME/.wokwi/bin:$HOME/.cargo/bin:$PATH"

# Compilar se necessário
if [ ! -f "target/riscv32imc-unknown-none-elf/debug/main" ]; then
    echo "⚠️  Binário não encontrado. Compilando..."
    cargo build || exit 1
fi

echo "🚀 Iniciando Wokwi Simulator..."
echo ""
wokwi-cli --timeout 30000 .
