#!/bin/bash
# Script de build e execução para ESP32 + Wokwi Simulator
# Uso: ./build.sh [--run]

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "🔨 Building ESP32 Rust project..."

# Source o ambiente ESP (espup)
if [ -f "$HOME/.config/espup/export-esp32s3.sh" ]; then
    source "$HOME/.config/espup/export-esp32s3.sh"
fi

# Build release
$HOME/.cargo/bin/cargo build --release

ELF_PATH="target/xtensa-esp32-espidf/release/esp32-wokwi-rust"
echo ""
echo "✅ Build completed successfully!"
echo "📁 ELF file: $ELF_PATH"

# Executar no Wokwi se --run foi passado
if [ "$1" == "--run" ]; then
    echo ""
    echo "🚀 Running in Wokwi Simulator..."
    export WOKWI_CLI_TOKEN="wok_hrYqLR74Z6jtR42Qwtl0QZxveDzloRnq3f0ef2cw"
    export PATH="$HOME/.wokwi/bin:$HOME/.cargo/bin:$PATH"
    wokwi-cli --elf "$ELF_PATH" --diagram-file diagram.json --serial-log-file serial_output.txt .
    echo ""
    echo "📄 Serial output:"
    cat serial_output.txt
fi
