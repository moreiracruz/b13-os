#!/usr/bin/env bash
set -euo pipefail
B13_ROOT="${B13_ROOT:-$(cd "$(dirname "$(readlink -f "$0")")/../.." && pwd)}"; source "$B13_ROOT/lib/b13-lib.sh"; b13_parse_common_flags "$@"; b13_setup_logging; b13_need_root
b13_step "Perfil TV Box"
# Sessão kiosk simples: comandos e atalhos. Evita depender de YouTube pesado em navegador completo.
b13_write_file /usr/local/bin/b13-youtube-mpv 0755 <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
url="${1:-}"
[[ -n "$url" ]] || { echo "Uso: b13-youtube-mpv URL"; exit 2; }
exec mpv --ytdl-format='bestvideo[height<=1080]+bestaudio/best[height<=1080]' "$url"
EOF
b13_write_file /usr/local/bin/b13-tv-launcher 0755 <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
while true; do
  choice=$(printf 'Kodi\nYouTube no MPV\nVLC\nFirefox\nTerminal\nDesligar\n' | rofi -dmenu -p 'B13 OS TV' 2>/dev/null || true)
  case "$choice" in
    Kodi) kodi & ;;
    "YouTube no MPV") x-terminal-emulator -e bash -lc 'read -rp "URL YouTube: " u; mpv "$u"' & ;;
    VLC) vlc & ;;
    Firefox) firefox & ;;
    Terminal) x-terminal-emulator & ;;
    Desligar) systemctl poweroff ;;
    *) exit 0 ;;
  esac
done
EOF
b13_ok "Perfil TV Box aplicado. Recomendação: usar Kodi/MPV/yt-dlp para vídeo; navegador apenas como fallback."
