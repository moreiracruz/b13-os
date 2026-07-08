#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
exec sudo ./scripts/install-to-system.sh "$@"
