#!/bin/bash
# Script de ativação do ambiente ESP32-S3
# Uso: source activate.sh
#
# Este script assume que:
# 1. espup está instalado: cargo install espup --locked
# 2. A toolchain ESP foi instalada: espup install --targets esp32s3
# 3. O arquivo de export existe: ~/.config/espup/export-esp32s3.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EXPORT_FILE="$HOME/.config/espup/export-esp32s3.sh"

# Verificar se espup está instalado
if ! command -v espup &> /dev/null; then
    echo "❌ espup não encontrado. Instale com:"
    echo "   cargo install espup --locked"
    return 1
fi

# Verificar se o arquivo de export existe
if [ ! -f "$EXPORT_FILE" ]; then
    echo "⚠️  Arquivo de export não encontrado: $EXPORT_FILE"
    echo "   Execute: espup install --targets esp32s3"
    echo ""
    echo "   Ou gerar manualmente: espup install --targets esp32s3 --export-file $EXPORT_FILE"
    return 1
fi

# Salvar PATH original
export _ESP_OLD_PATH="$PATH"

# Carregar variáveis de ambiente do espup
source "$EXPORT_FILE"

echo "✅ Ambiente ESP32-S3 ativado!"
echo "   - rustc: $(rustc --version)"
echo "   - xtensa-esp32s3-elf-gcc: $(xtensa-esp32s3-elf-gcc --version | head -1)"
echo "   - espflash: $(espflash --version 2>/dev/null || echo 'não encontrado')"
echo ""
echo "   Para desativar: source deactivate.sh"
