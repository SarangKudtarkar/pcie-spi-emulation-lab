#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

./scripts/run_sim.sh
./scripts/run_cocotb.sh

echo "Available local simulation checks completed."
