import cocotb
from cocotb.triggers import Timer

async def tick(dut, cycles=1):
    for _ in range(cycles):
        dut.clk.value = 0
        await Timer(5, units="ns")
        dut.clk.value = 1
        await Timer(5, units="ns")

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
    await Timer(1, units="ns")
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
