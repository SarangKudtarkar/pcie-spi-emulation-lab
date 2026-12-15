#!/usr/bin/env bash
set -euo pipefail

sudo apt update
sudo apt install -y \
    git make gcc g++ python3 python3-pip \
    iverilog gtkwave verilator

python3 -m pip install --user cocotb pyserial

echo "Dependencies installed."
echo "Check: iverilog -V"
echo "Check: cocotb-config --version"
