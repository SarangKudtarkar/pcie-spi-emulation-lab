TOPLEVEL_LANG = verilog
SIM ?= icarus
VERILOG_SOURCES = \
  $(abspath ../../rtl/common/spi_master.sv) \
  $(abspath ../../rtl/common/spi_registers.sv) \
  $(abspath ../../rtl/common/soc_sim_top.sv)

TOPLEVEL = soc_sim_top
MODULE = test_registers

include $(shell cocotb-config --makefiles)/Makefile.sim
