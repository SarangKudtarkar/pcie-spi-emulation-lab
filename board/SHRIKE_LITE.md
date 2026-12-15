# Vicharak Shrike Lite Hardware Notes

FPGA:
Renesas Forge SLG47910

MCU:
RP2040

MCU-to-FPGA internal connection:

| Function | RP2040 GPIO | FPGA pin |
|---|---:|---:|
| FPGA enable | 13 | EN |
| FPGA power | 12 | PWR |
| MCU SPI SCLK | 2 | 3 |
| MCU SPI SS | 1 | 4 |
| MCU SPI MOSI | 3 | 5 |
| MCU SPI MISO | 0 | 6 |

Important:
FPGA pin 6 is also associated with configuration.
Consult the board documentation before changing the interface.

The board has a limited number of FPGA LUTs and GPIOs.
Do not attempt to fit a PCIe PHY or full PCIe endpoint into this board.

Go Configure Software Hub is used for FPGA design and bitstream generation.
The RP2040 can be programmed using the Arduino RP2040 core or
the Raspberry Pi Pico SDK.

Useful resources:
https://vicharak-in.github.io/shrike/
https://github.com/vicharak-in/shrike
https://www.renesas.com/en/software-tool/go-configure-software-hub
