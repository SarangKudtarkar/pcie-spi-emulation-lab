# Test Plan

## Register tests
- Reset values
- CLKDIV write/read
- TXDATA write/read
- CONTROL write/read
- Unknown address read

## SPI tests
- Mode 0 transfer
- Mode 3 transfer
- Divider values
- TX and RX patterns
- Chip-select behavior
- Reset during transfer
- Back-to-back transfer

## Interrupt tests
- Enable interrupt
- Completion assertion
- Status clear
- Disabled interrupt

## PCIe tests
See tests/pcie/README.md.

## Hardware tests
- FPGA configuration
- MCU-to-FPGA communication
- FPGA SPI output
- PMOD peripheral response
- Reset and repeated transfer
