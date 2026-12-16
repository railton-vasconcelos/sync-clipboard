# Para o Claude que for instalar isto

Leia `GUIA.md` inteiro antes. O usuário é leigo: responda em português simples, um passo por vez.

1. Confira o ambiente: `gnome-shell --version`, `echo $XDG_SESSION_TYPE`, `ss -ltn | grep 8085`, `docker ps`. O zip da extensão foi remendado para GNOME 46: em GNOME 47+ instale a versão da loja. Fora de X11/GNOME, avise que não foi testado.
2. Os scripts em `scripts/` ainda não rodaram do zero: leia antes de rodar e conserte o que falhar.
3. Senhas quem digita é o usuário. `notebook.sh` usa `read`, então peça para ele rodar no terminal.
4. No celular dá para tocar na interface pelo cabo: `bash scripts/ui-celular.sh` lista textos e coordenadas; `adb shell input tap X Y`, `adb shell input text ...`.
5. Teste de ponta a ponta: `adb shell input keyevent 120` tira um print; depois `xclip -selection clipboard -t TARGETS -o` deve mostrar `image/png`. Texto: copie com `xclip`, cole no celular com `adb shell input keyevent 279`.
6. `arquivos/` tem os instaladores (ClipCascade 3.5.1, Syncthing-Fork 2.2.0.0, extensão v31). Para versões novas, baixe das fontes em GUIA.md.
