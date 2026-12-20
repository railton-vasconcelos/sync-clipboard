# sync-clipboard

Área de transferência sincronizada entre **Android (Samsung)** e **Linux (Zorin/GNOME X11)** — alternativa local ao *Vincular ao Celular* / `Win+V`.

## O que compõe a solução

| Função | Ferramenta |
| :--- | :--- |
| Histórico com painel no `Super+V` | Extensão GNOME All-in-One Clipboard v31 |
| Texto e imagem bidirecionais | ClipCascade (servidor Docker local) |
| Prints do celular direto no `Ctrl+V` | Syncthing + `scripts/prints_para_clipboard.py` |

## Como começar

Siga o passo a passo completo em [GUIA.md](GUIA.md).

## Nota de Manutenção

Os instaladores pesados em `arquivos/` (`.apk` e `.zip`) estão versionados no Git por praticidade inicial (~102 MB no histórico). Em uma limpeza futura, recomenda-se movê-los para **GitHub Releases** e manter apenas os scripts e guias na árvore principal.

## Licença

Distribuído sob a licença **MIT**. Consulte [LICENSE](LICENSE).
