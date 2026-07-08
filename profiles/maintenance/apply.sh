#!/usr/bin/env bash
set -euo pipefail
B13_ROOT="${B13_ROOT:-$(cd "$(dirname "$(readlink -f "$0")")/../.." && pwd)}"; source "$B13_ROOT/lib/b13-lib.sh"; b13_parse_common_flags "$@"; b13_setup_logging; b13_need_root
b13_step "Perfil Manutenção"
b13_write_file /usr/local/bin/b13-maintenance-menu 0755 <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
cat <<MENU
B13 OS Manutenção
1) b13-info
2) b13-check
3) ip -br addr
4) lsblk -f
5) journalctl -xb -p warning
MENU
read -rp 'Opção: ' op
case "$op" in 1) b13-info;; 2) b13-check;; 3) ip -br addr;; 4) lsblk -f;; 5) journalctl -xb -p warning;; *) exit 0;; esac
EOF
b13_ok "Perfil manutenção aplicado."
