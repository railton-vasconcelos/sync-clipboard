#!/usr/bin/env bash
# Instala os dois apps e dá as permissões. Celular no cabo, com Depuração USB ligada.
set -euo pipefail
RAIZ=$(cd "$(dirname "$0")/.." && pwd)
adb -d wait-for-device
adb -d install -r --user 0 "$RAIZ/arquivos/ClipCascade.apk"
adb -d install -r --user 0 "$RAIZ/arquivos/Syncthing-Fork.apk"
adb -d shell pm grant --user 0 com.clipcascade android.permission.READ_LOGS
adb -d shell appops set --user 0 com.clipcascade SYSTEM_ALERT_WINDOW allow
adb -d shell am force-stop --user 0 com.clipcascade
for p in com.clipcascade com.github.catfriend1.syncthingfork; do adb -d shell dumpsys deviceidle whitelist +"$p"; done
echo "No app ClipCascade: servidor http://$(hostname).local:8085, login, Start, Permitir logs."
echo "Depois siga a seção 'Prints' do GUIA.md e rode ./scripts/parear.sh <ID-do-celular>"
