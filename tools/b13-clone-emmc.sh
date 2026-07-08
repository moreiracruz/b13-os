#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; source "$ROOT/lib/b13-lib.sh"; b13_parse_common_flags "$@"; b13_setup_logging; b13_need_root
DEV="${B13_EMMC:-/dev/mmcblk1}"; OUT=""
while [[ $# -gt 0 ]]; do case "$1" in --device) DEV="$2"; shift 2;; --output) OUT="$2"; shift 2;; --yes|-y|--dry-run|--verbose|-v) shift;; --help|-h) echo "Uso: sudo $0 --device /dev/mmcblk1 --output b13-os.img.gz"; exit 0;; *) b13_die "Argumento inválido: $1";; esac; done
[[ -n "$OUT" ]] || b13_die "Informe --output"; b13_safe_device_guard "$DEV"; b13_confirm "Clonar $DEV para $OUT?"
b13_step "Clonando eMMC"; if [[ "$OUT" == *.gz ]]; then b13_run bash -c "dd if='$DEV' bs=16M status=progress conv=fsync | gzip -1 > '$OUT'"; else b13_run dd if="$DEV" of="$OUT" bs=16M status=progress conv=fsync; fi; b13_ok "Imagem criada: $OUT"
