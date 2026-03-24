# ESP32 Embedded Rust Project - ESP-IDF HAL

## Visão Geral

Projeto embedded Rust para **ESP32** utilizando **esp-idf-hal** (wrapper seguro para ESP IDF SDK).

### Funcionalidades

- **esp-idf-hal** - Wrappers seguros para drivers do ESP IDF SDK
- **embedded-hal** traits (V0.2 e V1.0) - blocking e async
- Suporte a quase todos drivers ESP IDF: GPIO, SPI, I2C, TIMER, PWM, I2S, UART, etc.
- Simulação no **Wokwi CLI**

### Tecnologias Principais

| Componente | Versão | Descrição |
|------------|--------|-----------|
| `esp-idf-hal` | 0.45 | Wrappers seguros para ESP IDF |
| `esp-idf-sys` | 0.36 | Bindings para ESP IDF SDK |
| `esp-idf-svc` | 0.50 | Serviços ESP IDF (WiFi, etc.) |
| `embuild` | 0.32 | Build system para ESP IDF |
| `embassy-executor` | 0.7 | Executor async (opcional) |

## Target e Toolchain

- **Target:** `xtensa-esp32-espidf`
- **Rust Edition:** 2021
- **Toolchain:** `esp` (via espup)
- **ESP-IDF:** v5.2.3 (gerenciado pelo embuild)

## Instalação da Toolchain

### 1. Instalar espup (uma única vez)

```bash
cargo install espup --locked
```

### 2. Instalar toolchain ESP32

```bash
espup install --targets esp32
```

### 3. Instalar dependências do sistema (Arch Linux)

```bash
sudo pacman -Sy --noconfirm libxml2 lib32-libxml2
sudo ln -sf /usr/lib/libxml2.so.16 /usr/lib/libxml2.so.2
```

### 4. Instalar ldproxy

```bash
cargo install ldproxy --locked
```

### 5. Configurar Ambiente

```bash
source $HOME/.config/espup/export-esp32s3.sh
```

## Build e Execução

### 1. Build

```bash
# Ativar ambiente
source $HOME/.config/espup/export-esp32s3.sh

# Build release
cargo build --release

# Ou usar o script
./build.sh
```

### 2. Executar no Wokwi

```bash
# Usando o script
./build.sh --run

# Ou manualmente
wokwi-cli --elf target/xtensa-esp32-espidf/release/hello-wokwi \
          --diagram-file diagram.json \
          --serial-log-file serial_output.txt .
```

### 3. Ver Saída Serial

```bash
cat serial_output.txt
```

## Estrutura do Projeto

```
hello-idf/
├── .cargo/
│   └── config.toml     # Configuração do target
├── src/
│   └── bin/
│       └── main.rs     # Código principal
├── Cargo.toml          # Dependências e perfis
├── build.rs            # embuild setup
├── diagram.json        # Diagrama Wokwi
├── build.sh            # Script de build/run
└── README_WOKWI.md     # Esta documentação
```

## Configurações Importantes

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

### Perfil de Release

- **Optimization:** `-Os` (tamanho)

## Logging

Logging via **UART** com `println!`:

```rust
println!("Hello world from ESP32!");
```

Os logs aparecem no terminal serial do Wokwi (115200 baud).

## Exemplo de Saída

```
Hello world from ESP32!
ESP32 initialized successfully!
System is running...
Tick...
Tick...
Tick...
```

## Desenvolvimento

### Convenções de Código

- Uso de `esp_idf_sys as _` para inicialização
- `Peripherals::take()` para acessar periféricos
- `FreeRtos::delay_ms()` para delays

### Código Exemplo

```rust
use esp_idf_hal::peripherals::Peripherals;
use esp_idf_hal::delay::FreeRtos;

fn main() {
    let peripherals = Peripherals::take().unwrap();
    
    println!("Hello from ESP32!");

    loop {
        println!("Tick...");
        FreeRtos::delay_ms(1000);
    }
}
```

## Troubleshooting

### Erro: `libxml2.so.2: cannot open shared object file`

Instale a libxml2 e crie o symlink:

```bash
sudo pacman -Sy --noconfirm libxml2 lib32-libxml2
sudo ln -sf /usr/lib/libxml2.so.16 /usr/lib/libxml2.so.2
```

### Erro: `linker ldproxy not found`

Instale o ldproxy:

```bash
cargo install ldproxy --locked
```

### Erro: `xtensa-esp32-espidf target not found`

O target é gerenciado pelo embuild automaticamente. Certifique-se de que o build.rs está correto:

```rust
fn main() {
    embuild::espidf::sysenv::output();
}
```

### Erro: `could not find espidf in embuild`

Habilite a feature `espidf` no Cargo.toml:

```toml
[build-dependencies]
embuild = { version = "0.32", features = ["espidf"] }
```

## Limitações

### Wokwi + ESP32

- Wi-Fi/BLE podem não estar disponíveis na simulação
- Nem todos os periféricos são simulados

### esp-idf-hal vs esp-hal

- **esp-idf-hal**: Usa ESP IDF SDK, mais maduro, requer mais recursos
- **esp-hal**: Rust puro, mais leve, em desenvolvimento

## Recursos Úteis

- [esp-idf-hal documentation](https://esp-rs.github.io/esp-idf-hal/)
- [ESP IDF SDK](https://docs.espressif.com/projects/esp-idf/en/latest/esp32/)
- [The Rust on ESP Book](https://esp-rs.github.io/book/)
- [Wokwi ESP32](https://docs.wokwi.com/parts/wokwi-esp32-devkit-v1)
- [esp-idf-template](https://github.com/esp-rs/esp-idf-template)

## Wokwi Online

1. Acesse https://wokwi.com
2. Crie novo projeto ESP32
3. Substitua `diagram.json`
4. Faça upload do ELF

## Token Wokwi CLI


Obtenha seu token em: https://wokwi.com/dashboard/ci
