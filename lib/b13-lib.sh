#!/usr/bin/env bash
# Shared library for B13 OS commands. Scripts should source this file and use
# b13_run/b13_write_file for idempotent changes and standardized logs.

B13_ROOT="${B13_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
B13_ETC_FILE="${B13_ETC_FILE:-$B13_ROOT/etc/b13/b13.env}"
[[ -f "$B13_ETC_FILE" ]] && source "$B13_ETC_FILE"
[[ -f /etc/b13/b13.env ]] && source /etc/b13/b13.env

: "${B13_LOG_DIR:=/var/log/b13}"
: "${B13_DRY_RUN:=0}"
: "${B13_ASSUME_YES:=0}"
: "${B13_VERBOSE:=0}"

b13_now(){ date '+%Y-%m-%d %H:%M:%S%z'; return 0; }
b13_program(){ basename "$0"; return 0; }
b13_log_line(){ local lvl="$1"; shift; printf '[%s] [B13] [%s] [%s] %s\n' "$(b13_now)" "$lvl" "$(b13_program)" "$*"; return 0; }
b13_info(){ b13_log_line INFO "$@"; return 0; }
b13_ok(){ b13_log_line OK "$@"; return 0; }
b13_warn(){ b13_log_line WARN "$@" >&2; return 0; }
b13_err(){ b13_log_line ERROR "$@" >&2; return 0; }
b13_step(){ printf '\n'; b13_log_line STEP "$@"; return 0; }
b13_debug(){ [[ "$B13_VERBOSE" == "1" ]] && b13_log_line DEBUG "$@" || true; return 0; }
b13_die(){ b13_err "$@"; exit 1; }

b13_setup_logging(){
  if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
    mkdir -p "$B13_LOG_DIR"
    chmod 0755 "$B13_LOG_DIR"
    local f="$B13_LOG_DIR/$(b13_program).log"
    touch "$f" && chmod 0644 "$f"
    exec > >(tee -a "$f") 2> >(tee -a "$f" >&2)
  fi
}

b13_parse_common_flags(){
  local a
  for a in "$@"; do
    case "$a" in
      --yes|-y) B13_ASSUME_YES=1 ;;
      --dry-run) B13_DRY_RUN=1 ;;
      --verbose|-v) B13_VERBOSE=1 ;;
      *) ;; # Ignore unknown flags
    esac
  done
  return 0
}

b13_need_root(){ [[ "${EUID:-$(id -u)}" -eq 0 ]] || b13_die "Execute com sudo/root."; return 0; }
b13_confirm(){
  local msg="$1"
  [[ "$B13_ASSUME_YES" == "1" ]] && return 0
  read -r -p "$msg [digite SIM]: " ans
  [[ "$ans" == "SIM" ]] || b13_die "Operação cancelada."
  return 0
}

b13_run(){
  b13_debug "run: $*"
  if [[ "$B13_DRY_RUN" == "1" ]]; then b13_info "DRY-RUN: $*"; return 0; fi
  "$@"
  return 0
}

b13_install_dir(){ local mode="$1" path="$2"; b13_run install -d -m "$mode" "$path"; return 0; }
b13_backup_file(){
  local path="$1"
  [[ -e "$path" ]] || return 0
  local bak="${path}.b13bak.$(date +%Y%m%d-%H%M%S)"
  b13_run cp -a "$path" "$bak"
  b13_info "Backup criado: $bak"
  return 0
}
b13_write_file(){
  local path="$1" mode="${2:-0644}" tmp
  tmp="$(mktemp)"; cat > "$tmp"
  if [[ -f "$path" ]] && cmp -s "$tmp" "$path"; then
    rm -f "$tmp"; b13_ok "Sem alteração: $path"; return 0
  fi
  b13_install_dir 0755 "$(dirname "$path")"
  [[ -e "$path" ]] && b13_backup_file "$path"
  if [[ "$B13_DRY_RUN" == "1" ]]; then
    b13_info "DRY-RUN: escreveria $path"; rm -f "$tmp"; return 0
  fi
  install -m "$mode" "$tmp" "$path"; rm -f "$tmp"
  b13_ok "Arquivo atualizado: $path"
  return 0
}

b13_has_cmd(){ 
  local cmd="$1"
  command -v "$cmd" >/dev/null 2>&1
  return 0
}
b13_apt_update_once(){
  [[ "${B13_APT_UPDATED:-0}" == "1" ]] && return 0
  b13_run apt-get update
  B13_APT_UPDATED=1
  return 0
}
b13_apt_install(){
  local packages=("$@")
  [[ ${#packages[@]} -gt 0 ]] || return 0
  b13_apt_update_once
  DEBIAN_FRONTEND=noninteractive b13_run apt-get install -y --no-install-recommends "${packages[@]}"
  return 0
}
b13_systemctl(){ b13_has_cmd systemctl && b13_run systemctl "$@" || b13_warn "systemctl indisponível: $*"; return 0; }
b13_service_enable_now(){ local s="$1"; b13_systemctl enable "$s" || true; b13_systemctl restart "$s" || b13_systemctl start "$s" || true; return 0; }

b13_common_flags_array(){
  local arr=()
  [[ "$B13_ASSUME_YES" == "1" ]] && arr+=(--yes)
  [[ "$B13_DRY_RUN" == "1" ]] && arr+=(--dry-run)
  [[ "$B13_VERBOSE" == "1" ]] && arr+=(--verbose)
  printf '%s\n' "${arr[@]}"
  return 0
}

b13_safe_device_guard(){
  local dev="$1"
  [[ -b "$dev" ]] || b13_die "Dispositivo inválido ou ausente: $dev"
  [[ "$dev" =~ ^/dev/(mmcblk[0-9]+|sd[a-z]|nvme[0-9]+n[0-9]+)$ ]] || b13_die "Dispositivo não parece disco bruto seguro: $dev"
  local root_src
  root_src="$(findmnt -no SOURCE / 2>/dev/null || true)"
  if [[ -n "$root_src" && "$root_src" == "$dev"* ]]; then
    b13_die "Recusado: $dev contém o sistema em execução ($root_src). Use outro Linux para clonar/restaurar."
  fi
}
