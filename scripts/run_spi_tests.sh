#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if [ -f ".venv/bin/activate" ]; then
    source .venv/bin/activate
fi

if ! command -v cocotb-config >/dev/null 2>&1; then
    echo "ERROR: Cocotb is not installed."
    exit 1
fi

cd tests/cocotb

make SIM=icarus \
    TOPLEVEL=spi_master_tb \
    MODULE=test_spi_master \
    VERILOG_SOURCES="$(pwd)/../../rtl/common/spi_master.sv $(pwd)/../../rtl/common/spi_master_tb.sv"
