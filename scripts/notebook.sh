#!/usr/bin/env bash
# Instala tudo no notebook (Zorin/Ubuntu com GNOME). Rode como usuário comum: ./scripts/notebook.sh
set -euo pipefail
[ "$EUID" -ne 0 ] || { echo "Rode sem sudo."; exit 1; }
RAIZ=$(cd "$(dirname "$0")/.." && pwd)
CC=$HOME/.local/share/clipcascade
PR=$HOME/.local/share/prints-clipboard
UUID=all-in-one-clipboard@NiffirgkcaJ.github.com
EXT=$HOME/.local/share/gnome-shell/extensions/$UUID
AUTO=$HOME/.config/autostart

echo "== 1/5 pacotes"
sudo apt-get update
sudo apt-get install -y xclip dunst python3-venv python3-tk python3-gi python3-gi-cairo \
  gir1.2-gtk-3.0 gir1.2-ayatanaappindicator3-0.1 syncthing adb curl
command -v docker >/dev/null || sudo apt-get install -y docker.io
docker info >/dev/null 2>&1 || { echo "Docker sem permissão: sudo usermod -aG docker \$USER, reinicie a sessão e rode de novo."; exit 1; }

echo "== 2/5 painel Super+V"
mkdir -p "$EXT" "$AUTO"
python3 -I -m zipfile -e "$RAIZ/arquivos/all-in-one-clipboard-v31-gnome46.zip" "$EXT"
[ -f "$EXT/schemas/gschemas.compiled" ] || glib-compile-schemas "$EXT/schemas"
S() { gsettings --schemadir "$EXT/schemas" set org.gnome.shell.extensions.all-in-one-clipboard "$@"; }
S shortcut-toggle-main "['<Super>v']"
S enable-auto-paste true
S clear-clipboard-history-at-login false
S default-tab 'Clipboard'
S hide-panel-icon true          # assim o painel abre onde está o mouse
S hidden-icon-position-mode 'cursor'
# o GNOME usa Super+V para as notificações: deixa só Super+M
gsettings set org.gnome.shell.keybindings toggle-message-tray "['<Super>m']"

echo "== 3/5 servidor (primeiro só neste PC, até trocar a senha)"
mkdir -p "$CC/server-data"
servidor() {
  docker rm -f clipcascade >/dev/null 2>&1 || true
  docker run -d --name clipcascade --restart unless-stopped -p "$1" \
    -e CC_MAX_MESSAGE_SIZE_IN_MiB=20 -e CC_SESSION_PERSISTENCE_ENABLED=true \
    -v "$CC/server-data:/database" sathvikrao/clipcascade:latest >/dev/null
  for _ in $(seq 40); do curl -sf http://localhost:8085/health >/dev/null && return; sleep 3; done
  echo "Servidor não respondeu: docker logs clipcascade"; exit 1
}
servidor 127.0.0.1:8085:8080
echo "Abra http://localhost:8085 (admin / admin123) e TROQUE A SENHA."
read -rp "Digite 'troquei' quando terminar: " ok
[ "$ok" = troquei ] || { echo "Servidor ficou só local. Rode de novo depois de trocar."; exit 1; }
servidor 8085:8080

echo "== 4/5 cliente ClipCascade"
rm -rf "$CC/app"; mkdir -p "$CC/app"
python3 -I -m zipfile -e "$RAIZ/arquivos/ClipCascade_Linux.zip" "$CC/app"
python3 -m venv --system-site-packages "$CC/venv"
"$CC/venv/bin/pip" install -q -r "$CC/app/ClipCascade/requirements.txt"
mkdir -p "$HOME/.local/share/applications"
for f in "$AUTO/clipcascade.desktop" "$HOME/.local/share/applications/clipcascade.desktop"; do
  printf '[Desktop Entry]\nType=Application\nName=ClipCascade\nExec=%s/venv/bin/python %s/app/ClipCascade/main.py --gui true --xmode true\nPath=%s/app/ClipCascade\nIcon=edit-paste\nTerminal=false\n' "$CC" "$CC" "$CC" > "$f"
done
( cd "$CC/app/ClipCascade" && setsid -f "$CC/venv/bin/python" main.py --gui true --xmode true >"$CC/client.log" 2>&1 )

echo "== 5/5 prints"
mkdir -p "$PR"; cp "$RAIZ/scripts/prints_para_clipboard.py" "$PR/"
python3 "$PR/prints_para_clipboard.py" --teste
printf '[Desktop Entry]\nType=Application\nName=Prints para a área de transferência\nExec=/usr/bin/python3 %s/prints_para_clipboard.py\nTerminal=false\n' "$PR" > "$AUTO/prints-clipboard.desktop"
pkill -f "$PR/prints_para_clipboard.py" || true
setsid -f /usr/bin/python3 "$PR/prints_para_clipboard.py" >"$PR/log" 2>&1
systemctl --user enable --now syncthing

echo
echo "Pronto. Na janela do ClipCascade: servidor http://localhost:8085 + sua senha."
echo "Para o painel aparecer: Alt+F2, r, Enter (X11) ou saia e entre na sessão; depois: gnome-extensions enable $UUID"
echo "Agora: ./scripts/celular.sh"
