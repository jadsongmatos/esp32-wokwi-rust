use esp_idf_hal::peripherals::Peripherals;
use esp_idf_hal::delay::FreeRtos;
use esp_idf_sys as _;

fn main() {
    // Inicializa peripherals
    let _peripherals = Peripherals::take().unwrap();
    
    // Logging via UART
    println!("Hello world from ESP32!");
    println!("ESP32 initialized successfully!");
    println!("System is running...");

    loop {
        println!("Tick...");
        FreeRtos::delay_ms(1000);
    }
}
