# B13 OS

Repositório unificado para preparar TV Box B13 / X96 Max+ Ultra 100M com Amlogic S905X4/SC2 usando Ubuntu ARM64.

## Estado validado

- Ubuntu 26.04 LTS ARM64, kernel `6.18.38-meson64`.
- Boot pela eMMC em `/dev/mmcblk1`.
- Configuração `/boot/boot.config`: `box=x96maxplusultra`.
- DTB em uso: `meson-sc2-x96maxplusultra.dtb`.
- Wi-Fi funcionando.
- Bluetooth Realtek funcionando, inclusive controle remoto Bluetooth.
- HDMI vídeo funcionando em 1920x1080.
- GPU Mali/Panfrost detectada.
- XFCE + SDDM com autologin.
- Áudio via USB testado e funcionando com headset.
- HDMI áudio pendente: DTB atual não expõe nó `/proc/device-tree/sound`.

## Decisões incorporadas

1. Não alterar a primeira B13 funcional; ela fica como referência.
2. Preparar duas novas variantes a partir da mesma base:
   - `tvbox`: Kodi, MPV, yt-dlp, VLC e navegador como fallback.
   - `maintenance`: ferramentas de diagnóstico, rede, disco, backup e recuperação.
3. Padronizar logs em `/var/log/b13` com formato:
   `[data] [B13] [nível] [comando] mensagem`.
4. Manter scripts idempotentes: reexecutar não deve quebrar o sistema.
5. Fazer backup automático antes de sobrescrever arquivos críticos.
6. Proteger clonagem/restauração contra gravação acidental no disco do sistema em execução.

## Instalação

```bash
cd b13-os-final
sudo ./install.sh --yes
```

## Aplicar perfil TV Box

```bash
sudo b13-profile tvbox --with-apps --yes
```

## Aplicar perfil Manutenção

```bash
sudo b13-profile maintenance --with-apps --yes
```

## Diagnóstico

```bash
b13-info
sudo b13-check
sudo b13-network-reset
```

## Imagem mestre

Na B13 preparada:

```bash
sudo b13-backup-config
sudo b13-master-prepare --yes
sudo poweroff
```

Depois, a partir de outro Linux:

```bash
sudo ./tools/b13-clone-emmc.sh --device /dev/mmcblk1 --output b13-os-master.img.gz
```

## YouTube lento

Para a edição TV Box, o caminho recomendado é evitar o navegador completo como player principal. Use:

- Kodi para consumo de mídia em TV.
- MPV + yt-dlp para vídeos do YouTube.
- VLC para arquivos locais/rede.
- Chromium/Firefox apenas como fallback.

O motivo provável da lentidão no YouTube via navegador é decodificação de vídeo por software, alto consumo de RAM e ausência/limitação do pipeline V4L2/codec no navegador.

## Usuário padrão das novas B13

A partir da versão 0.5.0, as imagens preparadas para novas B13 usam o usuário Linux padronizado:

- login: `user`
- home: `/home/user`
- nome visível/GECOS: `Usuário B13`
- grupos/permissões: equivalentes ao usuário validado na primeira B13 (`pawloandre`) quando ele existir; caso contrário, usa os grupos padrão necessários para manutenção, áudio, vídeo, rede, Bluetooth, render/GPU e sudo.

O usuário legado `pawloandre` é migrado e removido por padrão durante `b13-profile`, com backup prévio da home em `/var/backups/b13/users/`. Para manter temporariamente o usuário legado:

```bash
sudo b13-configure-user --keep-legacy --yes
```

