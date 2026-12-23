#!/usr/bin/env bash
# Starts the ALIF miner. Usage: bash start.sh [--pay-to 0x...] [--workers N]
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
python3 -c 'import sys; sys.exit(sys.version_info < (3, 9))' || { echo "Python 3.9 or newer is needed."; exit 1; }
if [ ! -f .venv/ready ]; then
  echo "Setting up. This happens once and takes a minute or two." >&2
  python3 -m venv .venv
  .venv/bin/python -m pip install -q --disable-pip-version-check -r requirements.txt
  touch .venv/ready
fi
exec .venv/bin/python alif_miner.py "$@"
