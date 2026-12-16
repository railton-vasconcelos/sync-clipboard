#!/usr/bin/env bash
# Uso: ./scripts/parear.sh <ID do Syncthing do celular>  (menu do app > Mostrar ID do dispositivo)
set -euo pipefail
ID=${1:?informe o ID do celular}
PASTA=$(xdg-user-dir PICTURES)/PrintsCelular
mkdir -p "$PASTA"
syncthing cli config devices add --device-id "$ID" --name Celular
syncthing cli config folders add --id prints --label Prints --path "$PASTA" --type receiveonly
syncthing cli config folders prints devices add --device-id "$ID"
echo "ID deste notebook (cole no celular):"
syncthing cli show system | python3 -I -c 'import json,sys; print(json.load(sys.stdin)["myID"])'
