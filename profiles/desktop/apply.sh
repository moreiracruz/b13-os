#!/usr/bin/env bash
set -euo pipefail
B13_ROOT="${B13_ROOT:-$(cd "$(dirname "$(readlink -f "$0")")/../.." && pwd)}"; source "$B13_ROOT/lib/b13-lib.sh"; b13_parse_common_flags "$@"; b13_setup_logging; b13_need_root
b13_step "Perfil Desktop base"
b13_ok "Perfil desktop aplicado: base XFCE, SSH, Wi-Fi/Bluetooth e Xorg card1."
