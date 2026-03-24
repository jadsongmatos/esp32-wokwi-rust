# ESP32 Wokwi Rust Template - Documentação Interna

## Visão Geral

Projeto embedded Rust para **ESP32** (Xtensa) utilizando **esp-idf-hal** (wrappers seguros para ESP IDF SDK). O firmware é executado no simulador **Wokwi**.

> **Nome do Projeto:** `esp32-wokwi-rust`
> **Foco:** Desenvolvimento e simulação de firmware ESP32 em Rust no Wokwi

### Funcionalidades

- **esp-idf-hal** - Wrappers seguros para drivers do ESP IDF SDK
- **embedded-hal** traits (V0.2 e V1.0) - blocking e async
- Suporte a quase todos drivers ESP IDF: GPIO, SPI, I2C, TIMER, PWM, I2S, UART, etc.
- **embuild** - Build system que gerencia ESP-IDF automaticamente
- Simulação no **Wokwi CLI**

## Tecnologias Principais

| Componente | Versão | Descrição |
|------------|--------|-----------|
| `esp-idf-hal` | 0.45 | Wrappers seguros para ESP IDF |
| `esp-idf-sys` | 0.36 | Bindings para ESP IDF SDK |
| `esp-idf-svc` | 0.50 | Serviços ESP IDF (WiFi, etc.) |
| `embuild` | 0.32 | Build system para ESP IDF |
| `embassy-executor` | 0.7 | Executor async (opcional) |
| `embassy-time` | 0.3 | Timer async |

## Target e Toolchain

- **Target:** `xtensa-esp32-espidf`
- **Rust Edition:** 2021
- **Toolchain:** `esp` (via espup)
- **ESP-IDF:** v5.2.3 (gerenciado pelo embuild)
- **Build:** `build-std = ["std", "panic_abort"]`

## Instalação da Toolchain

### 1. Instalar espup (uma única vez)

```bash
cargo install espup --locked
```

### 2. Instalar toolchain ESP32

```bash
espup install --targets esp32
```

Isso cria automaticamente `~/.config/espup/export-esp32s3.sh`.

### 3. Instalar dependências do sistema (Arch Linux/CachyOS)

```bash
sudo pacman -Sy --noconfirm libxml2 lib32-libxml2
sudo ln -sf /usr/lib/libxml2.so.16 /usr/lib/libxml2.so.2
```

### 4. Instalar ldproxy (linker wrapper)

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

# Build release (recomendado)
$HOME/.cargo/bin/cargo build --release

# Ou usar o script
./build.sh
```

### 2. Executar no Wokwi

```bash
# Usando o script
./build.sh --run

# Ou manualmente
export PATH="$HOME/.wokwi/bin:$HOME/.cargo/bin:$PATH"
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
│   └── config.toml     # Configuração do target e linker
├── src/
│   └── bin/
│       └── main.rs     # Código principal
├── Cargo.toml          # Dependências e perfis
├── build.rs            # embuild setup
├── diagram.json        # Diagrama Wokwi
├── build.sh            # Script de build/run
└── README_WOKWI.md     # Documentação detalhada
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
- `FreeRtos::delay_ms()` para delays blocking
- Sem necessidade de `#![no_std]` ou `#![no_main]`

### Código Exemplo

```rust
use esp_idf_hal::peripherals::Peripherals;
use esp_idf_hal::delay::FreeRtos;
use esp_idf_sys as _;

fn main() {
    let peripherals = Peripherals::take().unwrap();
    
    println!("Hello world from ESP32!");
    println!("ESP32 initialized successfully!");

    loop {
        println!("Tick...");
        FreeRtos::delay_ms(1000);
    }
}
```

## Troubleshooting

### Erro: `libxml2.so.2: cannot open shared object file`

O esp-clang requer libxml2.so.2. Instale e crie symlink:

```bash
sudo pacman -Sy --noconfirm libxml2 lib32-libxml2
sudo ln -sf /usr/lib/libxml2.so.16 /usr/lib/libxml2.so.2
```

### Erro: `linker ldproxy not found`

Instale o ldproxy:

```bash
cargo install ldproxy --locked
```

### Erro: `could not find espidf in embuild`

Habilite a feature `espidf` no Cargo.toml:

```toml
[build-dependencies]
embuild = { version = "0.32", features = ["espidf"] }
```

### Erro: `can't find crate for core`

Certifique-se de usar o cargo correto:
```bash
$HOME/.cargo/bin/cargo build
```

### Erro: `Firmware path must be a string`

Não use `wokwi.toml` - use argumentos diretamente:
```bash
wokwi-cli --elf path/to/elf --diagram-file diagram.json .
```

### Erro: `Unknown part type`

Use `wokwi-esp32-devkit-v1` no diagram.json:
```json
{
  "parts": [{ "type": "wokwi-esp32-devkit-v1", "id": "esp" }]
}
```

## Limitações

### Wokwi + ESP32

- **ESP32-S3 não é suportado** no Wokwi - use ESP32 clássico
- Wi-Fi/BLE podem não estar disponíveis na simulação
- Nem todos os periféricos são simulados

### esp-idf-hal vs esp-hal

- **esp-idf-hal**: Usa ESP IDF SDK, mais maduro, requer mais recursos (~600KB)
- **esp-hal**: Rust puro, mais leve, em desenvolvimento

## Wokwi Online

1. Acesse https://wokwi.com
2. Crie novo projeto ESP32
3. Substitua `diagram.json`
4. Faça upload do ELF

## Recursos Úteis

- [esp-idf-hal documentation](https://esp-rs.github.io/esp-idf-hal/)
- [ESP IDF SDK](https://docs.espressif.com/projects/esp-idf/en/latest/esp32/)
- [The Rust on ESP Book](https://esp-rs.github.io/book/)
- [Wokwi ESP32](https://docs.wokwi.com/parts/wokwi-esp32-devkit-v1)
- [esp-idf-template](https://github.com/esp-rs/esp-idf-template)
- [embuild](https://github.com/esp-rs/embuild)

## Token Wokwi CLI


Obtenha seu token em: https://wokwi.com/dashboard/ci

# Configuração da Toolchain ESP32-S3

## Visão Geral

Este projeto utiliza a ferramenta **`espup`** para gerenciar a toolchain Rust para ESP32, seguindo as melhores práticas do ecossistema `esp-rs`.

## Instalação (Primeira Vez)

### 1. Instalar espup

```bash
cargo install espup --locked
```

### 2. Instalar toolchain para ESP32-S3

```bash
espup install --targets esp32s3
```

Isso irá:
- Baixar e instalar o GCC para Xtensa (`xtensa-esp-elf-gcc`)
- Baixar e instalar o LLVM/Clang para ESP32
- Instalar a toolchain Rust para Xtensa
- Configurar automaticamente o ambiente

### 3. Verificar instalação

```bash
espup --version
rustup toolchain list  # Deve mostrar "esp (active)"
```

## Uso Diário

### Ativar o Ambiente

```bash
cd /home/jadson/Documentos/espcam/code
source activate.sh
```

### Build e Flash

```bash
# Build
cargo build --release

# Flash e monitor
cargo run --release
```

### Desativar o Ambiente

```bash
source deactivate.sh
```

## Estrutura de Arquivos

```
~/.config/espup/export-esp32s3.sh   # Variáveis de ambiente (gerado pelo espup)
~/.rustup/toolchains/esp/           # Toolchain Rust ESP
~/.espup/                           # Ferramentas do espup (LLVM, GCC, etc.)
```

## rust-toolchain.toml

O arquivo `rust-toolchain.toml` na raiz do projeto define:

```toml
[toolchain]
channel = "esp"
components = ["rustfmt", "clippy"]
profile = "minimal"
```

Isso garante que:
- O Cargo use automaticamente a toolchain `esp`
- Os componentes `rustfmt` e `clippy` estejam disponíveis
- A instalação seja mínima (apenas o necessário)

## Integração com Conda (Opcional)

Se você usa Conda, pode integrar a toolchain ESP nos ambientes:

### Criar hooks de ativação

```bash
mkdir -p "$CONDA_PREFIX/etc/conda/activate.d"
mkdir -p "$CONDA_PREFIX/etc/conda/deactivate.d"
```

**`$CONDA_PREFIX/etc/conda/activate.d/esp-rs.sh`:**
```bash
#!/bin/sh
export _ESP_OLD_PATH="$PATH"
. "$HOME/.config/espup/export-esp32s3.sh"
```

**`$CONDA_PREFIX/etc/conda/deactivate.d/esp-rs.sh`:**
```bash
#!/bin/sh
export PATH="${_ESP_OLD_PATH:-$PATH}"
unset _ESP_OLD_PATH
```

### Variáveis no environment Conda

```bash
conda env config vars set XTENSA_ELF_ROOT="$HOME/.espup/xtensa-esp-elf"
```

## Atualização

### Atualizar espup

```bash
cargo install espup --locked --force
```

### Atualizar toolchain

```bash
espup update
```

## Troubleshooting

### "rustup: toolchain 'esp' is not installed"

```bash
espup install --targets esp32s3
```

### "xtensa-esp32s3-elf-gcc: command not found"

Verifique se o arquivo de export foi gerado:
```bash
ls -la ~/.config/espup/export-esp32s3.sh
```

Se não existir, gere manualmente:
```bash
espup install --targets esp32s3
```

### Conflito de toolchains

Se houver múltiplas toolchains:
```bash
rustup default esp
rustup override set esp
```

## Recursos

- [The Rust on ESP Book - Toolchain](https://docs.espressif.com/projects/rust/book/getting-started/toolchain.html)
- [espup GitHub](https://github.com/esp-rs/espup)
- [rustup Documentation](https://rust-lang.github.io/rustup/)
