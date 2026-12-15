import cocotb
from cocotb.triggers import Timer

async def tick(dut, cycles=1):
    for _ in range(cycles):
        dut.clk.value = 0
        await Timer(5, unit="ns")
        dut.clk.value = 1
        await Timer(5, unit="ns")

async def write_reg(dut, address, value):
    dut.req.value = 1
    dut.wr_en.value = 1
    dut.addr.value = address
    dut.wdata.value = value
    await tick(dut)
    dut.req.value = 0
    dut.wr_en.value = 0
    await tick(dut)

async def read_reg(dut, address):
    dut.req.value = 1
    dut.wr_en.value = 0
    dut.addr.value = address
    await Timer(1, unit="ns")
    value = int(dut.rdata.value)
    dut.req.value = 0
    await tick(dut)
    return value

@cocotb.test()
async def register_write_read(dut):
    dut.rst_n.value = 0
    dut.req.value = 0
    dut.wr_en.value = 0
    dut.addr.value = 0
    dut.wdata.value = 0

    await tick(dut, 4)
    dut.rst_n.value = 1
    await tick(dut, 2)

    await write_reg(dut, 0x08, 4)
    result = await read_reg(dut, 0x08)
    assert result & 0xff == 4, f"CLKDIV mismatch: {result:#x}"

    await write_reg(dut, 0x0c, 0x3c)
    result = await read_reg(dut, 0x0c)
    assert result & 0xff == 0x3c

@cocotb.test()
async def reset_values(dut):
    dut.rst_n.value = 0
    dut.req.value = 0
    dut.wr_en.value = 0
    dut.addr.value = 0x08
    dut.wdata.value = 0
    await tick(dut, 3)
    dut.rst_n.value = 1
    await tick(dut, 2)

    result = await read_reg(dut, 0x08)
    assert result & 0xff == 2


@cocotb.test()
async def spi_mode0_transfer(dut):
    """Transmit 0xA5 and receive the peripheral's fixed response 0xA6."""

    # Reset
    dut.rst_n.value = 0
    dut.req.value = 0
    dut.wr_en.value = 0
    dut.addr.value = 0
    dut.wdata.value = 0

    await tick(dut, 4)
    dut.rst_n.value = 1
    await tick(dut, 2)

    # Configure SPI Mode 0 and clock divider.
    await write_reg(dut, 0x00, 0x00)  # CPOL=0, CPHA=0
    await write_reg(dut, 0x08, 1)     # Clock divider
    await write_reg(dut, 0x0C, 0xA5)  # Transmit data

    # Start transfer.
    await write_reg(dut, 0x14, 1)

    # Observe MOSI on each rising edge of SPI clock.
    observed_bits = []
    previous_sclk = int(dut.sclk.value)

    for _ in range(120):
        await tick(dut)
        current_sclk = int(dut.sclk.value)

        if previous_sclk == 0 and current_sclk == 1:
            observed_bits.append(int(dut.mosi.value))

        previous_sclk = current_sclk

    expected_bits = [
        (0xA5 >> bit) & 1 for bit in range(7, -1, -1)
    ]

    assert observed_bits[:8] == expected_bits, (
        f"MOSI mismatch: observed {observed_bits[:8]}, "
        f"expected {expected_bits}"
    )

    # Check received data.
    received = await read_reg(dut, 0x10)
    assert (received & 0xFF) == 0xA6, (
        f"RXDATA mismatch: got {received & 0xFF:#04x}, expected 0xA6"
    )

    # STATUS[1] = done, STATUS[0] = busy.
    status = await read_reg(dut, 0x04)

    assert (status & 0x2) != 0, "SPI done status was not set"
    assert (status & 0x1) == 0, "SPI busy remained set after transfer"

    dut._log.info("SPI Mode 0 transfer passed: TX=0xA5, RX=0xA6")
