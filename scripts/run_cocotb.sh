#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if [ -f ".venv/bin/activate" ]; then
    source .venv/bin/activate
fi

if ! command -v cocotb-config >/dev/null 2>&1; then
    echo "ERROR: cocotb is not installed."
    echo "Run: python3 -m pip install cocotb"
    exit 1
fi

echo "Cocotb version:"
cocotb-config --version

echo ""
echo "Starting cocotb simulation..."

cd tests/cocotb
make SIM=icarus
