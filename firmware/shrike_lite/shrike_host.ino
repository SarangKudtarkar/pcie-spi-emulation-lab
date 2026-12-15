#include <Arduino.h>
#include <SPI.h>

// Shrike Lite RP2040-to-FPGA interconnect.
// Verify against your exact board revision.
static const int FPGA_SS = 1;
static const int FPGA_SCK = 2;
static const int FPGA_MISO = 0;
static const int FPGA_MOSI = 3;

SPISettings fpgaSettings(100000, MSBFIRST, SPI_MODE0);

void fpgaWrite(uint8_t reg, uint8_t value) {
    SPI.beginTransaction(fpgaSettings);
    digitalWrite(FPGA_SS, LOW);
    SPI.transfer(0x01);
    SPI.transfer(reg);
    SPI.transfer(value);
    digitalWrite(FPGA_SS, HIGH);
    SPI.endTransaction();
}

void setup() {
    Serial.begin(115200);

    pinMode(FPGA_SS, OUTPUT);
    digitalWrite(FPGA_SS, HIGH);

    // RP2040 SPI pin assignment: SCK=2, RX=0, TX=3.
    SPI.setSCK(FPGA_SCK);
    SPI.setRX(FPGA_MISO);
    SPI.setTX(FPGA_MOSI);
    SPI.begin();

    delay(500);
    Serial.println("SHRIKE_LITE_SPI_HOST_READY");
    Serial.println("Commands: W <address hex> <data hex>");
}

void loop() {
    if (Serial.available()) {
        String line = Serial.readStringUntil('\n');
        line.trim();

        if (line.startsWith("W ")) {
            unsigned int address = 0;
            unsigned int data = 0;

            int parsed = sscanf(line.c_str(), "W %x %x", &address, &data);

            if (parsed == 2) {
                fpgaWrite((uint8_t)address, (uint8_t)data);
                Serial.println("OK");
            } else {
                Serial.println("ERR FORMAT");
            }
        } else {
            Serial.println("ERR UNKNOWN_COMMAND");
        }
    }
}
