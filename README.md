# PCIe-to-SPI SoC: Emulation and FPGA Prototyping Lab

A learning project for RTL design, SoC verification,
hardware/software integration, PCIe simulation and FPGA prototyping.

## Architecture

### PC PCIe simulation

PCIe Root Complex
      |
PCIe Endpoint RTL
      |
BAR register bridge
      |
SPI controller
      |
SPI peripheral

### Shrike Lite physical hardware

PC Python host
      |
USB serial
      |
RP2040 firmware
      |
MCU-to-FPGA SPI
      |
Renesas Forge FPGA
      |
SPI master
      |
External SPI peripheral

## Tracks

1. Python/cocotb verification
2. C firmware and Python host
3. Real PCIe endpoint simulation
4. Shrike Lite FPGA prototyping
5. Emulation architecture and methodology

## Important scope

The repository creates:
- Shared SPI controller RTL
- Register interface
- Simulation top
- Cocotb starter tests
- RP2040 Arduino firmware starter
- Python serial host
- Shrike Lite board notes
- PCIe integration plan
- Emulation readiness plan

It does NOT yet contain:
- A completed PCIe endpoint
- A PCIe PHY
- A validated Shrike Lite bitstream
- A complete CDC-safe MCU-to-FPGA bridge
- Commercial emulator integration

These are staged engineering tasks, not completed features.

## Install dependencies

    ./scripts/install_linux_deps.sh

## Run RTL elaboration

    ./scripts/run_sim.sh

## Run cocotb

    ./scripts/run_cocotb.sh

## Run all local tests

    ./scripts/run_all.sh

## Hardware

Read board/SHRIKE_LITE.md.

Open rtl/shrike/shrike_top.sv in Go Configure Software Hub.
Create/select the SLG47910 Forge FPGA project.
Set the top-level module and assign physical pins using the
official Shrike Lite pinout and board project examples.

The supplied Shrike top is a starter, not a validated hardware design.
Complete CDC, readback and board-specific pin assignment before use.

## Firmware

Open firmware/shrike_lite/shrike_host.ino in Arduino IDE.
Select Vicharak Shrike Lite.
Build and flash the RP2040 firmware.

After the FPGA bridge is validated, use:

    python3 host/shrike_host.py --port /dev/ttyACM0 --address 0x0c --data 0x3c

Your serial device may instead be /dev/ttyUSB0 or another name.

## PCIe

See rtl/pcie/README.md and tests/pcie/README.md.

The PCIe endpoint track is simulated on the PC.
It is not implemented on Shrike Lite.

## Emulation

See docs/emulation_plan.md.
