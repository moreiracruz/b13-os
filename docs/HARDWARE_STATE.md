# Estado de hardware — B13 / X96 Max+ Ultra 100M

- SoC: Amlogic Meson SC2 / S905X4.
- Arquitetura: ARM64.
- RAM: cerca de 2 GB na unidade de referência.
- eMMC: `/dev/mmcblk1`.
- Wi-Fi: funcionando.
- Bluetooth: funcionando; Realtek, `hci0`, Bluetooth 5.1.
- Controle remoto: Bluetooth reconhecido/configurado.
- HDMI vídeo: funcionando em 1920x1080.
- HDMI áudio: pendente por ausência de nó `sound/audio` no DTB atual.
- Áudio USB: funcionando com headset.
- GPU: Mali/Panfrost detectada.

## Correção U-Boot env

`/etc/fw_env.config` deve conter:

```text
/dev/mmcblk1 0x39400000 0x10000 0x200
```

## Correção Xorg

Forçar Xorg para `/dev/dri/card1`:

```conf
Section "Device"
    Identifier "Amlogic VPU"
    Driver "modesetting"
    Option "kmsdev" "/dev/dri/card1"
    Option "AccelMethod" "none"
EndSection
```
