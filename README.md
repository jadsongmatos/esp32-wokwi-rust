# ESP32 Wokwi Rust Template

[![Rust](https://img.shields.io/badge/rust-1.70+-orange.svg)](https://www.rust-lang.org)
[![ESP32](https://img.shields.io/badge/ESP32-Xtensa-green.svg)](https://www.espressif.com/en/products/socs/esp32)
[![Wokwi](https://img.shields.io/badge/Wokwi-Simulator-blue.svg)](https://wokwi.com)
[![License](https://img.shields.io/badge/license-MIT%2FApache--2.0-blue.svg)](LICENSE)

Template de firmware **ESP32** em **Rust** para desenvolvimento e simulação no **Wokwi**. Desenvolva e teste seu código embedded sem hardware físico!

## 🎯 Objetivo

Desenvolver firmware ESP32 em Rust com **simulação rápida e gratuita** no Wokwi, permitindo:

- ✅ Testar lógica de firmware sem hardware
- ✅ Prototipagem rápida de circuitos
- ✅ Debug sem necessidade de cabos/programador
- ✅ Compartilhamento fácil de projetos

## 🚀 Características

| Feature | Descrição |
|---------|-----------|
| 🦀 **Rust** | Segurança de memória e type system forte |
| 🔌 **esp-idf-hal** | Acesso a todos periféricos ESP32 (GPIO, SPI, I2C, UART, PWM, etc.) |
| 🧪 **Wokwi Simulator** | Simulação online e local do circuito |
| ⚡ **embuild** | ESP-IDF gerenciado automaticamente |
| 🔄 **Async** | Suporte opcional com Embassy |

## 📦 Stack Tecnológico

```
Rust (esp-idf-hal) → ESP IDF SDK → Wokwi Simulator
```

| Componente | Versão | Função |
|------------|--------|--------|
| `esp-idf-hal` | 0.45 | Drivers ESP32 em Rust |
| `esp-idf-sys` | 0.36 | Bindings ESP IDF |
| `embuild` | 0.32 | Build system |
| `embassy` | 0.7 | Executor async (opcional) |

## 🛠️ Instalação

### Ferramentas Necessárias

```bash
# espup - Toolchain ESP Rust
cargo install espup --locked

# ldproxy - Linker para ESP IDF
cargo install ldproxy --locked

# Wokwi CLI (opcional - simulação local)
curl -d @/dev/null https://wokwi.com/start | sh
```

### Configurar Toolchain

```bash
# Instalar target ESP32
espup install --targets esp32

# Dependências (Arch Linux)
sudo pacman -Sy --noconfirm libxml2 lib32-libxml2
sudo ln -sf /usr/lib/libxml2.so.16 /usr/lib/libxml2.so.2
```

## 🚀 Quick Start

### 1. Clonar e Configurar

```bash
git clone https://github.com/jadsongmatos/esp32-wokwi-rust
cd esp32-wokwi-rust
source activate.sh
```

### 2. Build

```bash
./build.sh
# Ou: cargo build --release
```

### 3. Simular no Wokwi

```bash
# Simulação local
./build.sh --run

# Ou online: https://wokwi.com
# - Criar projeto ESP32
# - Copiar diagram.json
# - Upload do ELF
```

## 💻 Exemplo: Blink LED

```rust
use esp_idf_hal::{peripherals::Peripherals, gpio::*, delay::FreeRtos};

fn main() {
    esp_idf_sys::link_patches();
    let peripherals = Peripherals::take().unwrap();

    // Configurar GPIO 2 como output (LED interno)
    let mut led = PinDriver::output(peripherals.pins.gpio2).unwrap();

    println!("🚀 ESP32 Wokwi Rust - Blink LED");

    loop {
        led.set_high().unwrap();
        println!("💡 LED ON");
        FreeRtos::delay_ms(500);

        led.set_low().unwrap();
        println!("⚫ LED OFF");
        FreeRtos::delay_ms(500);
    }
}
```

### Diagrama Wokwi (`diagram.json`)

```json
{
  "version": 1,
  "author": "Jadson G Matos",
  "parts": [{ "type": "wokwi-esp32-devkit-v1", "id": "esp" }],
  "connections": [
    ["esp:TX", "$serialMonitor:RX", "", []],
    ["esp:RX", "$serialMonitor:TX", "", []]
  ]
}
```

### Saída Serial

```
🚀 ESP32 Wokwi Rust - Blink LED
💡 LED ON
⚫ LED OFF
💡 LED ON
⚫ LED OFF
```

## 📁 Estrutura do Projeto

```
esp32-wokwi-rust/
├── src/
│   └── bin/
│       └── main.rs         # Firmware principal
├── Cargo.toml              # Dependências Rust
├── build.rs                # Setup embuild
├── diagram.json            # Circuito Wokwi
├── build.sh                # Build + Run
├── activate.sh             # Setup ambiente
└── README.md               # Documentação
```

## 🔧 Comandos Úteis

```bash
# Build
./build.sh

# Simular
./build.sh --run

# Ver logs
tail -f serial_output.txt

# Limpar build
cargo clean
```

## 📊 ESP32 no Wokwi

### Periféricos Suportados

| Periférico | Status | Notas |
|------------|--------|-------|
| GPIO | ✅ | Input/Output, interrupt |
| UART | ✅ | Comunicação serial |
| SPI | ✅ | Master/Slave |
| I2C | ✅ | Master |
| ADC | 🟡 | Parcial |
| DAC | 🟡 | Parcial |
| PWM | ✅ | LEDC |
| TIMER | ✅ | Hardware timers |
| WiFi | ❌ | Não simulado |
| BLE | ❌ | Não simulado |

## 🐛 Troubleshooting

### `libxml2.so.2: cannot open shared object file`

```bash
sudo pacman -Sy --noconfirm libxml2 lib32-libxml2
sudo ln -sf /usr/lib/libxml2.so.16 /usr/lib/libxml2.so.2
```

### `linker ldproxy not found`

```bash
cargo install ldproxy --locked
```

### `can't find crate for core`

Use o cargo do rustup:

```bash
$HOME/.cargo/bin/cargo build
```

## 🌐 Wokwi Online

1. Acesse https://wokwi.com
2. **New Project** → ESP32
3. Cole o conteúdo de `diagram.json`
4. **Compile** → Upload do ELF de `target/xtensa-esp32-espidf/release/`
5. **Start Simulation**

## 📚 Recursos

- [📖 Rust on ESP Book](https://esp-rs.github.io/book/)
- [📖 esp-idf-hal Docs](https://esp-rs.github.io/esp-idf-hal/)
- [🔧 Wokwi ESP32](https://docs.wokwi.com/parts/wokwi-esp32-devkit-v1)
- [💬 Wokwi Discord](https://wokwi.com/discord)
- [🦀 Rust Embedded](https://rust-embedded.github.io/)

## 📄 Licença

MIT ou Apache-2.0, a seu critério.

## 👤 Autor

**Jadson G Matos**
- GitHub: [@jadsongmatos](https://github.com/jadsongmatos)
- Email: jadsongmatos@gmail.com

## 🤝 Contribuindo

1. Fork o projeto
2. `git checkout -b feature/minha-feature`
3. `git commit -m 'Adiciona minha feature'`
4. `git push origin feature/minha-feature`
5. Pull Request

---

<div align="center">

**Desenvolva firmware ESP32 em Rust sem hardware! 🚀**

[⬆️ Topo](#esp32-wokwi-rust-template)

</div>
