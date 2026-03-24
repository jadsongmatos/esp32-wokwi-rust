# ESP32 Wokwi Rust - Documentação Interna

> **Projeto:** `esp32-wokwi-rust`  
> **Foco:** Desenvolvimento e simulação de firmware ESP32 em Rust no Wokwi  
> **Repositório:** https://github.com/jadsongmatos/esp32-wokwi-rust

---

## Visão Geral

Template de firmware **ESP32** em **Rust** utilizando **esp-idf-hal** (wrappers seguros para ESP IDF SDK) com simulação no **Wokwi**.

### Funcionalidades

- ✅ **esp-idf-hal** - Wrappers seguros para drivers do ESP IDF SDK
- ✅ **embedded-hal traits** - V0.2 e V1.0 (blocking e async)
- ✅ **Periféricos ESP IDF** - GPIO, SPI, I2C, TIMER, PWM, I2S, UART, ADC, DAC
- ✅ **embuild** - Build system que gerencia ESP-IDF automaticamente
- ✅ **Wokwi Simulator** - Simulação local e online

## Stack Tecnológico

| Componente | Versão | Descrição |
|------------|--------|-----------|
| `esp-idf-hal` | 0.45 | Wrappers Rust para ESP IDF |
| `esp-idf-sys` | 0.36 | Bindings ESP IDF SDK |
| `esp-idf-svc` | 0.50 | Serviços ESP IDF (WiFi, NVS) |
| `embuild` | 0.32 | Build system + ESP-IDF manager |
| `embassy-executor` | 0.7 | Executor async (opcional) |
| `embassy-time` | 0.3 | Timer async |

## Target e Toolchain

| Item | Valor |
|------|-------|
| **Target** | `xtensa-esp32-espidf` |
| **Rust Edition** | 2021 |
| **Toolchain** | `esp` (via espup) |
| **ESP-IDF** | v5.2.3 (embuild) |
| **Build** | `build-std = ["std", "panic_abort"]` |

---

## Instalação

### 1. Ferramentas (Primeira Vez)

```bash
# espup - Gerenciador de toolchain ESP Rust
cargo install espup --locked

# ldproxy - Linker wrapper para ESP IDF
cargo install ldproxy --locked

# Wokwi CLI (opcional)
curl -d @/dev/null https://wokwi.com/start | sh
```

### 2. Toolchain ESP32

```bash
espup install --targets esp32
```

### 3. Dependências do Sistema (Arch Linux)

```bash
sudo pacman -Sy --noconfirm libxml2 lib32-libxml2
sudo ln -sf /usr/lib/libxml2.so.16 /usr/lib/libxml2.so.2
```

### 4. Configurar Ambiente

```bash
source $HOME/.config/espup/export-esp32s3.sh
```

---

## Build e Execução

### Build

```bash
# Ativar ambiente
source $HOME/.config/espup/export-esp32s3.sh

# Build release
cargo build --release

# Ou usar script
./build.sh
```

### Executar no Wokwi

```bash
# Script
./build.sh --run

# Manual
export PATH="$HOME/.wokwi/bin:$HOME/.cargo/bin:$PATH"
wokwi-cli --elf target/xtensa-esp32-espidf/release/esp32-wokwi-rust \
          --diagram-file diagram.json \
          --serial-log-file serial_output.txt .
```

### Ver Logs

```bash
cat serial_output.txt
# Ou
tail -f serial_output.txt
```

---

## Estrutura do Projeto

```
esp32-wokwi-rust/
├── .cargo/
│   └── config.toml         # Target e linker
├── .github/
│   └── workflows/
│       └── rust_ci.yml     # CI GitHub Actions
├── src/
│   ├── bin/
│   │   └── main.rs         # Firmware principal
│   └── lib.rs              # Biblioteca
├── Cargo.toml              # Dependências
├── build.rs                # embuild setup
├── diagram.json            # Circuito Wokwi
├── build.sh                # Build + Run script
├── activate.sh             # Setup ambiente
├── README.md               # Documentação pública
└── QWEN.md                 # Esta documentação
```

---

## Configurações

### `.cargo/config.toml`

```toml
[build]
target = "xtensa-esp32-espidf"

[target.xtensa-esp32-espidf]
linker = "ldproxy"
rustflags = [
  "-C", "link-arg=-nostartfiles",
]

[unstable]
build-std = ["std", "panic_abort"]
```

### `build.rs`

```rust
fn main() {
    embuild::espidf::sysenv::output();
}
```

### Perfis

| Perfil | Otimização | Uso |
|--------|------------|-----|
| `release` | `-Os` | Produção |
| `dev` | `-Os` | Desenvolvimento |

---

## Código Exemplo

### Main Básico

```rust
use esp_idf_hal::peripherals::Peripherals;
use esp_idf_hal::delay::FreeRtos;
use esp_idf_sys as _;

fn main() {
    // Inicializa sistema ESP IDF
    esp_idf_sys::link_patches();

    // Obtém peripherals
    let peripherals = Peripherals::take().unwrap();

    println!("🚀 ESP32 Wokwi Rust!");
    println!("✅ Sistema inicializado!");

    loop {
        println!("📍 Tick...");
        FreeRtos::delay_ms(1000);
    }
}
```

### Blink LED

```rust
use esp_idf_hal::{peripherals::Peripherals, gpio::*, delay::FreeRtos};

fn main() {
    esp_idf_sys::link_patches();
    let peripherals = Peripherals::take().unwrap();

    let mut led = PinDriver::output(peripherals.pins.gpio2).unwrap();

    println!("💡 Blink LED");

    loop {
        led.set_high().unwrap();
        println!("LED ON");
        FreeRtos::delay_ms(500);

        led.set_low().unwrap();
        println!("LED OFF");
        FreeRtos::delay_ms(500);
    }
}
```

### Saída Serial

```
🚀 ESP32 Wokwi Rust!
✅ Sistema inicializado!
📍 Tick...
📍 Tick...
📍 Tick...
```

---

## Troubleshooting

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

### `could not find espidf in embuild`

Verifique o `Cargo.toml`:

```toml
[build-dependencies]
embuild = { version = "0.32", features = ["espidf"] }
```

### `Firmware path must be a string`

Não use `wokwi.toml`. Use argumentos diretos:

```bash
wokwi-cli --elf path/to/elf --diagram-file diagram.json .
```

### `Unknown part type`

Use `wokwi-esp32-devkit-v1`:

```json
{
  "parts": [{ "type": "wokwi-esp32-devkit-v1", "id": "esp" }]
}
```

---

## Limitações

### Wokwi + ESP32

| Feature | Status |
|---------|--------|
| GPIO | ✅ |
| UART | ✅ |
| SPI | ✅ |
| I2C | ✅ |
| PWM | ✅ |
| TIMER | ✅ |
| ADC/DAC | 🟡 Parcial |
| WiFi/BLE | ❌ Não simulado |

### esp-idf-hal vs esp-hal

| Característica | esp-idf-hal | esp-hal |
|----------------|-------------|---------|
| Base | ESP IDF SDK | Rust puro |
| Maturidade | Alta | Em desenvolvimento |
| Tamanho | ~600KB | ~300KB |
| Drivers | Todos ESP IDF | Subconjunto |

---

## Wokwi Online

1. Acesse https://wokwi.com
2. **New Project** → ESP32
3. Cole o `diagram.json`
4. Upload do ELF: `target/xtensa-esp32-espidf/release/esp32-wokwi-rust`
5. **Start Simulation**

---

## Recursos

- [📖 esp-idf-hal Docs](https://esp-rs.github.io/esp-idf-hal/)
- [📖 ESP IDF SDK](https://docs.espressif.com/projects/esp-idf/en/latest/esp32/)
- [📖 Rust on ESP Book](https://esp-rs.github.io/book/)
- [🔧 Wokwi ESP32](https://docs.wokwi.com/parts/wokwi-esp32-devkit-v1)
- [📦 embuild](https://github.com/esp-rs/embuild)
- [🦀 Rust Embedded](https://rust-embedded.github.io/)

---

## Token Wokwi CLI

```bash
export WOKWI_CLI_TOKEN="wok_hrYqLR74Z6jtR42Qwtl0QZxveDzloRnq3f0ef2ce"
```

Obtenha em: https://wokwi.com/dashboard/ci

---

<div align="center">

**Feito com ❤️ e Rust**

[⬆️ Topo](#esp32-wokwi-rust---documentação-interna)

</div>
