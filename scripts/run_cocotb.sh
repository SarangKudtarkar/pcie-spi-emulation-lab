#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../tests/cocotb"

if ! command -v cocotb-config >/dev/null 2>&1; then
    echo "Install cocotb first."
    exit 1
fi

make SIM=icarus
