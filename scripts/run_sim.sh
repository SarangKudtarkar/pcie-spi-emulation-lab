#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

mkdir -p sim

iverilog -g2012 -s soc_sim_top \
  -o sim/soc_sim \
  rtl/common/spi_master.sv \
  rtl/common/spi_registers.sv \
  rtl/common/soc_sim_top.sv

echo "RTL elaboration successful."
