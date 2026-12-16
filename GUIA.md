# Área de transferência sincronizada: Android (Samsung) ↔ Linux (Zorin)

Substitui o "Vincular ao Celular" do Windows e o Win+V. Montado em 16/12/2026.

## O que faz
| Função | Ferramenta |
|---|---|
| Histórico com painel no Super+V | Extensão GNOME All-in-One Clipboard v31 (remendada) |
| Texto e imagem copiados, nos dois sentidos | ClipCascade 3.5.1 (servidor Docker no notebook) |
| Print do celular direto no Ctrl+V do notebook | Syncthing + `scripts/prints_para_clipboard.py` |

Ambiente onde funcionou: Zorin OS 18.2, GNOME 46, **X11**; Samsung Galaxy A57 (SM-A576B), teclado Gboard.

## Instalação em outro aparelho
1. `./scripts/notebook.sh` (pede sudo; pausa para você trocar a senha `admin123`).
2. Reinicie o GNOME (Alt+F2, `r`) e `gnome-extensions enable all-in-one-clipboard@NiffirgkcaJ.github.com`.
3. No celular: ligue a Depuração USB (Configurações > Sobre > Informações do software > tocar 7x em "Número de compilação"; depois Opções do desenvolvedor). Se estiver cinza, desligue o **Bloqueador automático**.
4. `./scripts/celular.sh`
5. No ClipCascade do celular: `http://NOME-DO-PC.local:8085` (`hostname` mostra o nome), login, Start, Permitir logs.

### Prints (parte manual no celular)
1. Abra o Syncthing-Fork e libere acesso aos arquivos.
2. `./scripts/parear.sh <ID do celular>`
3. No celular: Dispositivos > + > escolha o notebook (aparece em "descobertos") > Criar. Confira se **Pausar dispositivo** está desligado.
4. Pastas > + : rótulo `Prints`, ID `prints` (tem de ser igual), diretório `DCIM/Screenshots`, marque o notebook, tipo **Somente enviar**.
5. Configurações do Syncthing-Fork: ligue o início automático. Tire um print e dê Ctrl+V no notebook.

## Problemas que apareceram e a solução
| Sintoma | Causa | Solução |
|---|---|---|
| Extensão Pano "OUT OF DATE" | não suporta GNOME 46 | usar All-in-One Clipboard |
| All-in-One em `ERROR: No property orientation on StBoxLayout` | código usa API do GNOME 48+ | trocar `orientation: Clutter.Orientation.VERTICAL` por `vertical: true` (e HORIZONTAL por `vertical: false`). O zip daqui **já está remendado**; atualização pela loja pode desfazer |
| Painel abre no canto/outra tela, cortado | gruda no ícone da barra | `hide-panel-icon true` + `hidden-icon-position-mode 'cursor'`. Segue o mouse, não o cursor de texto |
| Login: `Failed to fetch login page: 404` | porta 8080 era de outro programa | usar a 8085 |
| Notebook desloga ao recriar o contêiner | sessão não persistia | `CC_SESSION_PERSISTENCE_ENABLED=true` |
| Imagens grandes não passam | limite padrão de 1 MiB | `CC_MAX_MESSAGE_SIZE_IN_MiB=20` |
| `adb shell pm ...` dá SecurityException user 150 | Pasta Segura/Dual Messenger | sempre usar `--user 0` |
| `No UID for com.clipcascade` | app não instalado | instalar o APK antes das permissões |
| Celular não copia sozinho em segundo plano | restrição do Android 10+ | permissões READ_LOGS e SYSTEM_ALERT_WINDOW via adb (refazer se reinstalar) |
| Print "aparece copiado" no teclado mas não cola no PC | Gboard só olha a galeria; o print **não** vai para a área de transferência | Syncthing na pasta de prints + script |
| Print grande via `xclip` não entra no histórico do Super+V | a extensão ignora essa forma de cópia | o script usa o clipboard do GTK |
| `Requiring namespace 'Gdk' version '3.0', but '4.0' is already loaded` | faltava fixar a versão | `gi.require_version("Gdk", "3.0")` |
| `ensurepip` / `tkinter` ausentes | pacotes do sistema | `python3-venv`, `python3-tk` |
| Syncthing "Pausado" no celular | chave "Pausar dispositivo" ligada | desligar e salvar |
| Samsung mata o app | economia de bateria | `dumpsys deviceidle whitelist +pacote` (o script faz) ou Bateria > Irrestrito |

## Limites
- Celular e notebook no mesmo Wi-Fi (`.local`). Com Tailscale nos dois, use o nome Tailscale do PC no lugar de `NOME.local`; o Syncthing do app por padrão não roda em dados móveis.
- Depois de reiniciar o celular, o Android pode pedir de novo para permitir acesso aos logs.
- Wayland: não testado (o cliente e o script foram feitos para X11).
- Não testado: reinicialização dos dois aparelhos; imagem notebook → celular.
- Os scripts `notebook.sh`, `celular.sh` e `parear.sh` foram escritos a partir dos passos feitos à mão e **ainda não foram rodados do zero**.

## Segurança
- Nenhuma senha está neste repositório. Troque sempre `admin123` antes de abrir o servidor na rede.
- Tudo que você copia (inclusive tokens) fica no histórico do Super+V, mesmo após reiniciar.
- READ_LOGS dá ao ClipCascade acesso aos logs do celular.

## Links
- ClipCascade: https://github.com/Sathvik-Rao/ClipCascade
- All-in-One Clipboard: https://github.com/NiffirgkcaJ/all-in-one-clipboard · https://extensions.gnome.org/extension/8671/
- Syncthing: https://syncthing.net · Syncthing-Fork: https://f-droid.org/packages/com.github.catfriend1.syncthingfork/

## Desfazer
```bash
docker rm -f clipcascade
systemctl --user disable --now syncthing
rm ~/.config/autostart/{clipcascade,prints-clipboard}.desktop
gnome-extensions disable all-in-one-clipboard@NiffirgkcaJ.github.com
```
