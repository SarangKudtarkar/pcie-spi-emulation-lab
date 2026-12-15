# Emulation Readiness Plan

## Hardware / software boundary

Host software:
- Python test orchestration
- C firmware
- Test configuration
- Logging and result collection

Hardware:
- Synthesizable SPI master
- Register block
- Peripheral interface
- Interrupt generation

## Transactor principles

A transactor bridges a software testbench and hardware interface.

For an emulation implementation:
- Keep synthesizable protocol logic inside the DUT.
- Keep host-only APIs outside synthesizable RTL.
- Define clock-domain boundaries.
- Avoid unsynthesizable testbench constructs in the DUT.
- Use explicit reset sequencing.
- Keep debug/status visibility.
- Measure transfer latency and throughput.

## Clock and reset strategy

Document:
- Reference clock
- SPI clock divider
- Reset polarity
- Reset assertion and release
- Asynchronous input synchronization
- CDC assumptions

## Commercial platform preparation

Future platform-specific work:
- Cadence Palladium
- Siemens Veloce
- Synopsys ZeBu

No commercial emulator integration is included in this repository.
