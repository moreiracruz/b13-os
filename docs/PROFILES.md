# Perfis B13 OS

## tvbox

Uso: consumo de mídia e interface de TV.

Inclui: Kodi, VLC, MPV, yt-dlp, navegador como fallback e scripts auxiliares para abrir vídeo via MPV.

Diretriz: YouTube pelo navegador não é o caminho principal por causa de RAM limitada e aceleração de vídeo incompleta no pipeline de browser em ARM.

## maintenance

Uso: dispositivo de manutenção para recuperar outras B13, clonar eMMC, diagnosticar rede/disco/boot e validar imagem.

Inclui: ferramentas de disco, rede, SSH, shell, diagnóstico e menus simples.

## desktop

Uso: XFCE comum com base mínima, SSH, Bluetooth, Wi-Fi e correções críticas.


## Usuário padrão

Todos os perfis assumem `B13_USER=user`, home `/home/user` e nome visível `Usuário B13`. A primeira aplicação do perfil executa `b13-configure-user`, migra permissões do usuário legado `pawloandre`, atualiza autologin e remove o legado com backup.
