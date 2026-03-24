use esp_idf_hal::peripherals::Peripherals;
use esp_idf_hal::delay::FreeRtos;
use esp_idf_sys as _;

fn main() {
    // Inicializa sistema ESP IDF
    esp_idf_sys::link_patches();

    // Obtém peripherals
    let _peripherals = Peripherals::take().unwrap();

    // Logging via UART
    println!("🚀 ESP32 Embedded Rust!");
    println!("✅ Sistema inicializado com sucesso!");
    println!("📍 System running...");

    loop {
        println!("📍 Tick...");
        FreeRtos::delay_ms(1000);
    }
}
