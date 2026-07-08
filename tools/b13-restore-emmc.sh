#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; source "$ROOT/lib/b13-lib.sh"; b13_parse_common_flags "$@"; b13_setup_logging; b13_need_root
IMG=""; DEV="${B13_EMMC:-/dev/mmcblk1}"
while [[ $# -gt 0 ]]; do case "$1" in --image) IMG="$2"; shift 2;; --device) DEV="$2"; shift 2;; --yes|-y|--dry-run|--verbose|-v) shift;; --help|-h) echo "Uso: sudo $0 --image b13-os.img.gz --device /dev/mmcblk1"; exit 0;; *) b13_die "Argumento inválido: $1";; esac; done
[[ -f "$IMG" ]] || b13_die "Imagem ausente: $IMG"; b13_safe_device_guard "$DEV"; b13_confirm "RESTAURAR $IMG em $DEV? TODOS OS DADOS DO DISPOSITIVO SERÃO PERDIDOS."
b13_step "Restaurando imagem"; if [[ "$IMG" == *.gz ]]; then b13_run bash -c "gzip -dc '$IMG' | dd of='$DEV' bs=16M status=progress conv=fsync"; else b13_run dd if="$IMG" of="$DEV" bs=16M status=progress conv=fsync; fi; sync; b13_ok "Restauração concluída."
