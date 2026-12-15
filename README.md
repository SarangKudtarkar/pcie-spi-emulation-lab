# PCIe-to-SPI Controller Emulation Lab

An emulation-oriented RTL verification and FPGA-prototyping learning
project. The project explores a register-controlled SPI master,
Python-based verification with Cocotb, and the architecture of a future
PCIe-to-SPI system.

> **Status:** The current work includes an abstract register interface
> and initial SPI verification. A real PCIe endpoint, PCIe physical
> link, and validated Shrike FPGA implementation are not yet complete.

## Architecture Diagrams

### 1. Intended PCIe-to-SPI System Architecture

The diagram below shows the planned end-to-end architecture. The PCIe
path is an architectural target, not a currently implemented PCIe
endpoint.

``` mermaid
flowchart LR
    A["PC Application<br/>Python / C"] --> B["PCIe Root Complex"]
    B --> C["PCIe Link"]
    C --> D["PCIe Endpoint"]
    D --> E["BAR / Register Interface"]
    E --> F["SPI Controller Registers"]
    F --> G["SPI Master"]
    G --> H["SPI Signals<br/>SCLK / MOSI / MISO / CS_N"]
    H --> I["SPI Peripheral"]

    G --> J["TX / RX Data"]
    J --> K["FIFO / Status / Interrupt"]
    K --> F
```

**Block descriptions**

-   **PC application:** Issues commands and accesses device registers.
-   **PCIe Root Complex:** Initiates PCIe transactions.
-   **PCIe Endpoint:** Receives PCIe transactions.
-   **BAR:** Exposes device register space to host software.
-   **SPI controller registers:** Configure SPI transfers and expose
    status/data.
-   **SPI master:** Generates the SPI clock and controls serial
    transfers.
-   **SPI peripheral:** Receives commands and returns serial data.
-   **FIFO/status/interrupt logic:** Intended buffering and completion
    reporting.

**Current implementation note:** Early RTL and Cocotb verification use
an abstract register interface. PCIe endpoint, BAR integration, and
physical PCIe link functionality remain future work.

### 2. SPI Master Architecture

``` mermaid
flowchart TD
    A["Register Interface"] --> B["SPI Configuration"]
    B --> C["SPI Master Control"]
    C --> D["Clock Divider"]
    C --> E["TX Shift Register"]
    C --> F["RX Shift Register"]
    D --> G["SCLK Generator"]
    E --> H["MOSI Output"]
    F --> I["MISO Input"]
    G --> J["SPI Peripheral"]
    H --> J
    J --> I
    F --> K["RX Data Register"]
    K --> A
    C --> L["Busy / Done Status"]
    L --> A
    C --> M["Chip Select Control"]
    M --> J
```

### 3. SPI Transaction Sequence

``` mermaid
sequenceDiagram
    participant Host as Host / Testbench
    participant Reg as SPI Registers
    participant Master as SPI Master
    participant Slave as SPI Peripheral

    Host->>Reg: Write TX_DATA
    Host->>Reg: Configure CPOL, CPHA, divider
    Host->>Reg: Set START
    Reg->>Master: Start transfer
    Master->>Slave: Assert CS_N
    loop 8 bits
        Master->>Slave: SCLK and MOSI
        Slave->>Master: MISO
    end
    Master->>Slave: Deassert CS_N
    Master->>Reg: RX_DATA and DONE
    Host->>Reg: Read RX_DATA and STATUS
```

### 4. SPI Operating Modes

  Mode       CPOL   CPHA Clock idle   Sampling edge
  -------- ------ ------ ------------ ---------------
  Mode 0        0      0 Low          Rising
  Mode 1        0      1 Low          Falling
  Mode 2        1      0 High         Falling
  Mode 3        1      1 High         Rising

The standalone Cocotb suite currently has initial smoke tests for all
four SPI modes. These tests are not yet comprehensive protocol
verification.

### 5. Verification Environment

``` mermaid
flowchart TD
    A["Python Test Cases"] --> B["Cocotb Testbench"]
    B --> C["Icarus Verilog"]
    C --> D["SystemVerilog RTL"]
    D --> E["SPI Controller"]
    E --> F["Test Results"]
    F --> G["Pass / Fail Reports"]
```

## Verification

Python-based tests are implemented with **Cocotb** and run using
**Icarus Verilog**.

Current test files:

-   `tests/cocotb/test_registers.py`
    -   `register_write_read`
    -   `reset_values`
    -   `spi_mode0_transfer`
-   `tests/cocotb/test_spi_master.py`
    -   `spi_mode0`
    -   `spi_mode1`
    -   `spi_mode2`
    -   `spi_mode3`

Run the register-level Cocotb tests:

``` bash
./scripts/run_cocotb.sh
```

Run the standalone SPI mode tests:

``` bash
./scripts/run_spi_tests.sh
```

**Last reported results:** 3/3 register tests passed and 4/4 standalone
SPI mode tests passed. The standalone tests used a constant-high MISO
input, so changing-data MISO verification, a realistic SPI slave BFM,
randomized testing, scoreboard checking, and functional coverage are
still future improvements.

## Repository Areas

  Path              Purpose
  ----------------- --------------------------------------------------
  `rtl/common/`     Shared SystemVerilog RTL
  `rtl/shrike/`     FPGA-oriented top-level work
  `tests/cocotb/`   Python/Cocotb verification
  `scripts/`        Simulation and test scripts
  `docs/`           Architecture and emulation concept documentation

## Emulation and FPGA-Prototyping Concepts

The accompanying `docs/EMULATION_CONCEPTS.md` reference covers:

-   RTL simulation vs. hardware emulation vs. FPGA prototyping
-   Emulation architecture and host/target interfaces
-   Transactors and bus functional models (BFMs)
-   Synthesizable RTL and testbench separation
-   Design partitioning
-   Clock-domain crossing (CDC) and reset management
-   Performance, acceleration, debug, and trace
-   Scoreboards, assertions, functional coverage, and regression
-   PCIe architecture and FPGA timing closure
-   Hardware/software co-verification

This repository is an open-source emulation-oriented learning project.
It does not claim experience with commercial emulators such as
Palladium, ZeBu, or Veloce.

## Planned Work

1.  Strengthen the SPI slave BFM and verify changing MISO data.
2.  Add randomized transactions, a reference model, and scoreboard
    checks.
3.  Add functional coverage for SPI modes, data patterns, divider
    values, and reset scenarios.
4.  Develop a CDC-safe MCU-to-FPGA command interface for the Shrike Lite
    board.
5.  Synthesize and validate a safe FPGA implementation, including timing
    and pin constraints.
6.  Integrate and verify a real PCIe endpoint as a separate future
    milestone.

## Portfolio Description

> Developed an emulation-oriented PCIe-to-SPI controller verification
> project using SystemVerilog, Cocotb, and Icarus Verilog. Implemented
> register-level tests and initial SPI master smoke tests across all
> four SPI modes. Documented hardware emulation architecture,
> transactors, BFMs, partitioning, CDC, FPGA prototyping, and
> host/target verification methodology.

Only describe PCIe endpoint integration or FPGA hardware validation as
completed after those features have actually been implemented and
tested.

