# Validações incorporadas de conversas anteriores

- Offset U-Boot env validado: `/dev/mmcblk1 0x39400000 0x10000 0x200`.
- Instalação em eMMC validada com base `debian-on-amlogic/devmfc`.
- `aml-multiboot-setup` original falhava ao detectar U-Boot env; usar configuração fixa.
- Xorg/LightDM/SDDM falhava com `no screens found`; a correção validada é forçar `/dev/dri/card1` com modesetting.
- Wi-Fi voltou a funcionar; não deve ser removido em limpeza comum.
- Bluetooth funciona e deve permanecer habilitado.
- Áudio USB funciona; HDMI áudio segue como pendência de DTB, não como bug de PipeWire/PulseAudio.
- B13 funcional atual deve permanecer intacta como referência.
- Para imagem mestre, remover machine-id, chaves SSH host e conexões salvas do NetworkManager antes de clonar.


## Identidade de usuário

Validação incorporada em 0.5.0:

- `B13_USER=user` em `etc/b13/b13.env`;
- criação idempotente de `/home/user`;
- nome visível `Usuário B13`;
- herança de grupos de `pawloandre` quando presente;
- fallback para `sudo adm dialout cdrom audio video plugdev users netdev bluetooth input render`;
- migração de `authorized_keys`;
- backup da home legada antes de remover `pawloandre`;
- autologin SDDM passa a apontar para `user`.

