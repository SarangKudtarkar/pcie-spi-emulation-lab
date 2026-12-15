# Real PCIe Endpoint Integration Track

The Shrike Lite does not implement a PCIe PHY or PCIe connector.
Do not synthesize a PCIe endpoint for this FPGA board.

This directory is reserved for a PC-based PCIe simulation target.

Recommended upstream projects:

- https://github.com/alexforencich/verilog-pcie
- https://github.com/alexforencich/cocotbext-pcie

Suggested architecture:

PCIe Root Complex
       |
PCIe transaction layer
       |
PCIe Endpoint
       |
BAR address decoder
       |
AXI-Lite or equivalent register bridge
       |
SPI register block

Tasks:

1. Clone and study verilog-pcie.
2. Select an endpoint example compatible with the chosen simulator.
3. Identify its BAR register interface.
4. Connect the SPI register block to the BAR interface.
5. Use cocotbext-pcie to enumerate the simulated endpoint.
6. Perform BAR reads and writes.
7. Verify SPI operation and interrupt behavior.

The current soc_sim_top is an abstract register-bus simulation,
not a PCIe endpoint.
