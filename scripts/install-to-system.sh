#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; source "$ROOT/lib/b13-lib.sh"; b13_parse_common_flags "$@"; b13_setup_logging; b13_need_root
DEST="/opt/b13"
b13_step "Instalando B13 OS em $DEST"
b13_install_dir 0755 "$DEST"; rsync -a --delete --exclude='.git' --exclude='dist' "$ROOT/" "$DEST/"
b13_install_dir 0755 /etc/b13; install -m 0644 "$ROOT/etc/b13/b13.env" /etc/b13/b13.env
for f in "$DEST/bin"/b13-*; do ln -sf "$f" "/usr/local/sbin/$(basename "$f")"; done
install -m 0644 "$ROOT/systemd/b13-firstboot.service" /etc/systemd/system/b13-firstboot.service
systemctl daemon-reload 2>/dev/null || true
b13_ok "Instalação concluída. Comandos disponíveis: b13-info, b13-check, b13-profile."
