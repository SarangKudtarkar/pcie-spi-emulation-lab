import cocotb
from cocotb.triggers import Timer


async def tick(dut, cycles=1):
    for _ in range(cycles):
        dut.clk.value = 0
        await Timer(5, unit="ns")
        dut.clk.value = 1
        await Timer(5, unit="ns")


async def reset_dut(dut, cpol, cpha):
    dut.clk.value = 0
    dut.rst_n.value = 0
    dut.start.value = 0
    dut.tx_data.value = 0
    dut.clk_div.value = 1
    dut.cpol.value = cpol
    dut.cpha.value = cpha
    dut.miso.value = 1

    await tick(dut, 4)
    dut.rst_n.value = 1
    await tick(dut, 2)

    assert int(dut.cs_n.value) == 1


async def run_mode_test(dut, cpol, cpha):
    tx = 0xA5
    await reset_dut(dut, cpol, cpha)

    dut.tx_data.value = tx
    dut.start.value = 1
    await tick(dut)
    dut.start.value = 0

    assert int(dut.sclk.value) == cpol, "Incorrect SPI idle polarity"
    assert int(dut.busy.value) == 1
    assert int(dut.cs_n.value) == 0

    observed_mosi = []
    transitions = 0
    previous_sclk = int(dut.sclk.value)
    done_seen = False

    for _ in range(200):
        await tick(dut)
        current_sclk = int(dut.sclk.value)

        if current_sclk != previous_sclk:
            transitions += 1
            leading = current_sclk != cpol
            sample_edge = (not cpha and leading) or (cpha and not leading)
            if sample_edge:
                observed_mosi.append(int(dut.mosi.value))

        previous_sclk = current_sclk

        if int(dut.done.value):
            done_seen = True
            break

    expected = [(tx >> bit) & 1 for bit in range(7, -1, -1)]

    assert done_seen, "Transfer did not complete"
    assert transitions == 16, f"Expected 16 edges, got {transitions}"
    assert observed_mosi == expected, (
        f"Mode {2 * cpol + cpha}: MOSI={observed_mosi}, expected={expected}"
    )
    assert int(dut.rx_data.value) == 0xFF, (
        f"RX mismatch: {int(dut.rx_data.value):#04x}"
    )
    assert int(dut.busy.value) == 0
    assert int(dut.cs_n.value) == 1
    assert int(dut.sclk.value) == cpol


@cocotb.test()
async def spi_mode0(dut):
    await run_mode_test(dut, 0, 0)


@cocotb.test()
async def spi_mode1(dut):
    await run_mode_test(dut, 0, 1)


@cocotb.test()
async def spi_mode2(dut):
    await run_mode_test(dut, 1, 0)


@cocotb.test()
async def spi_mode3(dut):
    await run_mode_test(dut, 1, 1)
