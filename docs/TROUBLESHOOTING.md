# Troubleshooting rápido

## Sem SSH

```bash
sudo b13-network-reset
ip -br addr
systemctl status ssh sshd NetworkManager --no-pager
```

## Tela gráfica não sobe

```bash
sudo b13-configure-xorg --yes
sudo systemctl restart sddm
```

## SDDM/autologin

```bash
sudo b13-configure-sddm user --yes
sudo systemctl restart sddm
```

## Bluetooth

```bash
sudo b13-configure-bluetooth --yes
bluetoothctl show
rfkill list
```

## Áudio

```bash
aplay -l
pactl info
ls /proc/device-tree/sound
```

Se headset USB aparece e HDMI não aparece, a pendência provável é DTB/Device Tree para HDMI áudio.


## Usuário legado ainda aparece

Execute:

```bash
sudo b13-configure-user --remove-legacy --yes
sudo b13-configure-sddm user --yes
```

O script cria backup de `/home/pawloandre` em `/var/backups/b13/users/` antes da remoção.
