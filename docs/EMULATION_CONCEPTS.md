# Hardware Emulation and FPGA Prototyping — Technical Reference

Project: PCIe-to-SPI Controller Emulation Lab

Purpose:
Document the major hardware emulation, FPGA prototyping, verification,
debug, and acceleration concepts relevant to an Emulation DV Engineer.

---

# 1. Simulation, Emulation, and FPGA Prototyping

## RTL Simulation
RTL simulation executes a behavioral or RTL hardware model using a
software simulator.

Examples:
- Icarus Verilog
- Verilator
- Questa
- Xcelium
- VCS

Characteristics:
- Event-driven execution.
- Flexible signal-level debugging.
- Supports testbench constructs that are not synthesizable.
- Usually slower than hardware execution for large designs.

Project application:
Use Icarus Verilog and Cocotb to verify the SPI controller and register
interface.

## Hardware Emulation
Hardware emulation maps a design into specialized programmable hardware
so that the design can execute much faster than conventional RTL
simulation.

Typical commercial platforms:
- Cadence Palladium
- Siemens Veloce
- Synopsys ZeBu

Characteristics:
- Large designs are mapped onto emulator hardware.
- Software testbenches interact with the emulated DUT.
- Transactors connect software-side interfaces to hardware-side signals.
- Useful for long-running system-level workloads and software validation.
- Supports debugging and verification at system scale.

Project application:
The SPI controller RTL can be treated as the DUT. A host-side Python
testbench can issue register transactions and inspect results.

Important:
This project does not implement a commercial emulator. It demonstrates
emulation-oriented verification methodology using open-source tools.

## FPGA Prototyping
FPGA prototyping maps synthesizable RTL onto an FPGA board.

Characteristics:
- Executes actual synthesized hardware.
- Uses real FPGA clocks, pins, and external interfaces.
- Can connect to real peripherals and software.
- Has FPGA resource, timing, pin, and clock limitations.

Project application:
A future FPGA implementation can run the SPI controller and connect
to an external SPI peripheral.

## Key Differences

| Feature | RTL Simulation | Hardware Emulation | FPGA Prototype |
|---|---|---|---|
| Execution | Software | Specialized hardware | FPGA |
| Speed | Usually slower | Usually faster | Hardware speed |
| RTL debug | Very flexible | Platform dependent | More limited |
| Scale | Small to large | Very large designs | FPGA capacity limited |
| Physical I/O | Usually modeled | Through platform interfaces | Real FPGA pins |
| Main purpose | RTL verification | System validation | Hardware/software validation |

---

# 2. Typical Hardware Emulation Architecture

A simplified emulation environment contains:

1. Host workstation
2. Testbench or software workload
3. Host-to-emulator interface
4. Transaction transactors
5. Emulator hardware
6. DUT partitions
7. Clock and reset infrastructure
8. Debug and trace infrastructure

Typical transaction flow:

Host software
    |
    v
Python / C / SystemVerilog test
    |
    v
Host interface
    |
    v
Transaction transactor
    |
    v
Emulated DUT
    |
    v
Response transactor
    |
    v
Host software

Project application:

Python host test
    |
    v
Register transaction
    |
    v
SPI controller registers
    |
    v
SPI master
    |
    v
SPI peripheral model

---

# 3. Synthesizable and Non-Synthesizable Logic

## Synthesizable RTL
Synthesizable RTL describes hardware that synthesis tools can map into
gates, registers, memories, and other hardware resources.

Common constructs:
- always_ff
- always_comb
- assign
- logic and bit vectors
- synthesizable state machines
- supported memories and arrays

## Non-Synthesizable Testbench Code
Testbench code controls and observes the DUT but is not mapped into
hardware.

Examples:
- Cocotb Python tests
- SystemVerilog classes
- Random stimulus generators
- File operations
- Software reference models
- Simulation-only delays

Emulation methodology:
Separate the synthesizable DUT from the software testbench. Use
supported transactors or interfaces to connect them.

Project application:
- rtl/: synthesizable hardware
- tests/cocotb/: software verification environment
- scripts/: build and execution scripts

---

# 4. Design Partitioning

Large designs may need to be divided into partitions for mapping onto
multiple emulator resources or FPGA devices.

Important concepts:
- Partition boundaries
- Inter-partition communication
- Signal count
- Clock domains
- Reset domains
- Resource balancing
- Timing across boundaries
- Interface consistency

Poor partitioning can increase communication overhead and reduce
emulation performance.

Project application:
Possible logical partitions:
1. Register interface
2. SPI control and datapath
3. FIFO and interrupt logic
4. Peripheral interface
5. Host-side transaction interface

These are logical design blocks, not actual commercial emulator
partitions in this project.

---

# 5. Transactors

A transactor converts transactions between a high-level software
representation and lower-level hardware signals.

For example, software may issue:

WRITE(address=0x04, data=0xA5)

A register transactor converts that request into:
- Address
- Write enable
- Write data
- Valid or request
- Ready or response

A reverse transactor converts hardware responses into software-visible
transactions.

Types:
- Bus functional models (BFMs)
- Host-side transactors
- Memory transactors
- PCIe transactors
- AXI transactors
- UART and SPI transactors

Project application:
A Python register-access API can act as the software-side transaction
interface. The RTL register block receives the corresponding bus signals.

---

# 6. Bus Functional Models

A BFM models the behavior of a bus participant.

Examples:
- SPI master BFM
- SPI slave BFM
- AXI master BFM
- AXI slave BFM
- APB master BFM
- PCIe endpoint model

A BFM should define:
- Transaction format
- Timing
- Handshake
- Reset behavior
- Error behavior
- Protocol constraints

Project application:
The SPI peripheral model should drive MISO according to CPOL and CPHA
and capture MOSI at the correct sampling edge.

---

# 7. Clock and Reset Management

## Clock Domains
A clock domain is a group of logic elements operating under the same
clock or a defined related clock.

Multiple clock domains create clock-domain crossing (CDC) challenges.

## CDC
When a signal crosses between asynchronous clock domains, metastability
can occur.

Common CDC techniques:
- Two-flop synchronizers for single-bit control signals
- Handshake synchronizers
- Asynchronous FIFOs for multi-bit data
- Gray-coded pointers
- Reset synchronizers

Do not independently synchronize every bit of a multi-bit bus. Use an
appropriate coherent transfer mechanism.

## Reset
Important reset topics:
- Synchronous reset
- Asynchronous reset
- Reset assertion
- Reset deassertion
- Reset sequencing
- Reset-domain crossing
- Reset recovery and removal timing

Project application:
The FPGA board's MCU and FPGA may use different clocks. Their command
interface must use a proper CDC-safe handshake or asynchronous FIFO.

---

# 8. Performance and Acceleration

Hardware emulation performance depends on more than the clock frequency.

Important factors:
- DUT size
- Clock frequency
- Number of partitions
- Cross-partition communication
- Host-to-emulator transfer rate
- Transaction batching
- Testbench execution overhead
- Signal tracing
- Memory access patterns

## Host/Target Speed Mismatch
The host software and emulated hardware execute at different speeds.

A poorly designed testbench may spend most of its time waiting for
individual transactions.

Potential improvements:
- Batch transactions
- Reduce unnecessary host communication
- Use efficient transactors
- Avoid excessive signal-level interaction
- Collect only useful traces
- Use long-running workloads where appropriate

## Performance Metrics
Useful measurements:
- Transactions per second
- Emulated cycles per second
- Host-to-target latency
- Test execution time
- Compilation and mapping time
- Resource utilization

Do not compare raw simulator time and emulator time without defining
the workload and measurement method.

---

# 9. Verification Methodology

A useful verification environment contains:

1. Test generator
2. Driver or transaction interface
3. DUT
4. Monitor
5. Scoreboard
6. Reference model
7. Assertions and protocol checks
8. Functional coverage
9. Regression system

## Directed Testing
Tests known scenarios explicitly.

Examples:
- Register reset values
- Register read and write
- SPI Mode 0 transaction
- SPI Mode 1 transaction
- SPI Mode 2 transaction
- SPI Mode 3 transaction
- Invalid register access

## Constrained-Random Testing
Generates many legal combinations of inputs and transactions.

Useful randomized fields:
- SPI transmit data
- Clock divider
- CPOL
- CPHA
- Transfer spacing
- Reset timing

## Scoreboard
A scoreboard compares observed DUT behavior against expected behavior
from a reference model.

## Functional Coverage
Coverage measures whether important scenarios were exercised.

Potential SPI coverage:
- All four SPI modes
- Data patterns: 0x00, 0xFF, 0xAA, 0x55
- Random transmit values
- Divider values
- Back-to-back transfers
- Reset during idle
- Reset during transfer
- Complete and incomplete transactions

## Assertions
Assertions check required properties.

Examples:
- CS must remain asserted during a transfer.
- A transfer must contain eight data bits.
- Done must be a pulse.
- Busy must clear after completion.
- SCLK must return to the configured idle polarity.

---

# 10. Debug and Trace

Emulation debug may involve:
- Signal tracing
- Waveform capture
- Transaction logs
- Trigger-based capture
- Assertions
- Hardware trace buffers
- Host-side logs
- Reproducible test seeds

Debug strategy:
1. Reproduce the failure.
2. Record the random seed and configuration.
3. Identify the failing transaction.
4. Inspect the protocol handshake.
5. Inspect clock and reset behavior.
6. Inspect relevant signals around the failure.
7. Compare against the reference model.
8. Fix the root cause.
9. Add a regression test.

Avoid tracing every signal for every cycle in a large design. Select
signals and capture windows that help isolate the problem.

---

# 11. PCIe Concepts Relevant to This Project

PCIe is a packet-based high-speed serial interconnect.

Important concepts:
- Root Complex
- Endpoint
- Configuration Space
- BAR (Base Address Register)
- Memory-mapped I/O
- TLP (Transaction Layer Packet)
- Memory Read Request
- Memory Write Request
- Completion
- Link Training and Status State Machine (LTSSM)
- Data Link Layer
- Transaction Layer
- Physical Layer
- MSI and MSI-X interrupts

Conceptual project flow:

PC software
    |
    v
PCIe Root Complex
    |
    v
PCIe Endpoint
    |
    v
BAR-mapped register interface
    |
    v
SPI controller registers
    |
    v
SPI master
    |
    v
SPI peripheral

Project status:
The actual PCIe endpoint and physical PCIe link are not implemented.
The current project uses an abstract register interface for early
verification. PCIe integration is a future extension.

---

# 12. FPGA Prototyping Concepts

Important concepts:
- RTL synthesis
- Technology mapping
- Place and route
- Static timing analysis
- Clock constraints
- I/O constraints
- FPGA resource utilization
- LUTs
- Flip-flops
- Block RAM
- DSP resources
- Pin assignment
- Bitstream generation
- On-board debugging

## Timing Closure
A design must meet timing constraints for the target FPGA clock.

Important timing terms:
- Clock period
- Setup time
- Hold time
- Clock uncertainty
- Input delay
- Output delay
- Slack
- Critical path

## FPGA Bring-Up
Typical sequence:
1. Confirm board pin mapping.
2. Confirm clock source and frequency.
3. Validate reset.
4. Synthesize RTL.
5. Inspect resource usage.
6. Run timing analysis.
7. Generate bitstream.
8. Program the FPGA.
9. Verify basic I/O.
10. Run functional tests.

Project caution:
The current Shrike FPGA top-level design has not been validated for
CDC, timing, or complete functionality. Do not program the board with
the current unfinished top-level design.

---

# 13. Hardware/Software Co-Verification

Hardware and software can be verified together.

Typical elements:
- Firmware
- Device driver
- Register map
- Hardware DUT
- Interrupt handling
- DMA or data movement where applicable
- Error handling
- Reset and initialization sequence

Project application:
A future implementation can use:
- Python host application
- USB serial communication
- RP2040 firmware
- MCU-to-FPGA command interface
- FPGA SPI controller
- External SPI peripheral

This is a separate physical demonstration path from a real PCIe
endpoint.

---

# 14. Regression and Automation

A regression system executes a collection of tests automatically.

Good practices:
- Keep tests repeatable.
- Record tool versions.
- Preserve logs.
- Save failing seeds.
- Separate smoke tests from full regressions.
- Run tests after RTL changes.
- Track pass/fail status.
- Keep build artifacts out of source control where appropriate.

Current project commands:

    ./scripts/run_sim.sh
    ./scripts/run_cocotb.sh
    ./scripts/run_spi_tests.sh

Current known result:
The standalone SPI test suite has passed all four SPI mode smoke tests.

This does not yet establish full protocol correctness or complete
system-level emulation readiness.

---

# 15. Common Emulation Interview Questions

## What is hardware emulation?
It is the execution of a hardware design mapped onto specialized
programmable hardware to enable faster system-level validation than
conventional RTL simulation.

## What is the difference between emulation and FPGA prototyping?
Commercial emulation platforms are designed for large-scale design
validation with specialized host interfaces and debug capabilities.
FPGA prototyping maps a design onto FPGA devices and often connects to
real external hardware.

## What is a transactor?
A transactor converts high-level software transactions into hardware
interface activity and converts hardware responses back into
transactions.

## What is a BFM?
A bus functional model emulates the behavior of a bus participant.

## Why is partitioning important?
It allows a large design to be mapped across available hardware
resources. Poor partitioning can increase communication overhead.

## Why is CDC important?
Signals crossing asynchronous clock domains can become metastable.
Proper synchronizers, handshakes, or asynchronous FIFOs are required.

## What is a host/target interface?
It is the communication path between host software and the hardware
being emulated.

## What limits emulation performance?
DUT size, partitioning, host communication, transactor efficiency,
tracing overhead, and memory or interface bottlenecks.

## What is the difference between a scoreboard and coverage?
A scoreboard checks correctness. Coverage measures which scenarios
have been exercised.

## Why use FPGA prototyping?
It enables hardware execution with real I/O and supports software and
peripheral integration before final silicon.

---

# 16. Project Mapping: Concepts to Implementation

| Concept | Project location or status |
|---|---|
| RTL simulation | Icarus Verilog |
| Python verification | Cocotb |
| Register transactions | SPI register block |
| SPI protocol | spi_master.sv |
| Testbench | tests/cocotb |
| Regression automation | scripts |
| SPI modes | Four smoke tests pass |
| SPI peripheral BFM | Needs stronger implementation |
| Scoreboard | Future improvement |
| Functional coverage | Future improvement |
| Randomized testing | Future improvement |
| CDC-safe MCU/FPGA bridge | Not implemented |
| FPGA synthesis and timing | Not completed |
| Physical FPGA validation | Not completed |
| PCIe endpoint | Not implemented |
| Commercial emulator integration | Not implemented |

---

# 17. Recommended Learning Order

1. RTL design and SystemVerilog
2. Digital design fundamentals
3. Cocotb and Python verification
4. Bus protocols: APB, AXI, SPI, UART
5. Assertions and functional coverage
6. CDC and reset-domain crossing
7. FPGA synthesis and timing closure
8. Hardware emulation architecture
9. Transactors and host/target interfaces
10. Partitioning and performance optimization
11. PCIe architecture
12. Hardware/software co-verification

---

# 18. Honest Portfolio Description

Suggested resume description:

"Developed an emulation-oriented PCIe-to-SPI controller verification
project using SystemVerilog, Cocotb, and Icarus Verilog. Implemented
SPI controller and register-level verification, including initial
smoke tests across all four SPI modes. Documented hardware emulation
architecture, transactors, BFMs, partitioning, CDC, FPGA prototyping,
and host/target verification methodology."

Do not claim:
- Commercial Palladium, ZeBu, or Veloce experience.
- A completed PCIe endpoint.
- A validated Shrike FPGA implementation.
- Full system emulation.
- Complete functional coverage.

Those require additional implementation and validation.

---

# Final Status

The emulation concepts reference is documented.

The current project is an open-source emulation-oriented verification
and FPGA-prototyping learning project.

The four standalone SPI mode smoke tests pass.

The next engineering work belongs to implementation and validation,
not adding more conceptual documentation.
