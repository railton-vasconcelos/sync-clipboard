#!/usr/bin/env python3
"""Copia para a área de transferência cada print novo que chegar na pasta."""
import os
import sys
import tempfile
import time

import gi

gi.require_version("Gtk", "3.0")
gi.require_version("Gdk", "3.0")
from gi.repository import Gdk, GdkPixbuf, GLib, Gtk

FOTOS = GLib.get_user_special_dir(GLib.UserDirectory.DIRECTORY_PICTURES) or os.path.expanduser("~/Pictures")
PASTA = os.path.join(FOTOS, "PrintsCelular")
RECENTE = 300  # ignora prints antigos que chegam na primeira sincronização


def novos(pasta, vistos, agora):
    achados = []
    for nome in os.listdir(pasta):
        if nome.startswith((".", "~")) or not nome.lower().endswith((".jpg", ".jpeg", ".png")):
            continue
        caminho = os.path.join(pasta, nome)
        if nome not in vistos:
            vistos.add(nome)
            if agora - os.path.getmtime(caminho) < RECENTE:
                achados.append(caminho)
    return sorted(achados, key=os.path.getmtime)


def copiar(caminho):
    # pelo GTK (não xclip): o painel Super+V ignorava prints grandes vindos do xclip
    Gtk.Clipboard.get(Gdk.SELECTION_CLIPBOARD).set_image(GdkPixbuf.Pixbuf.new_from_file(caminho))


def teste():
    with tempfile.TemporaryDirectory() as d:
        for nome in ("a.jpg", "velho.jpg", ".syncthing.b.jpg.tmp", "c.txt"):
            open(os.path.join(d, nome), "w").close()
        os.utime(os.path.join(d, "velho.jpg"), (0, 0))
        vistos = set()
        assert [os.path.basename(p) for p in novos(d, vistos, time.time())] == ["a.jpg"]
        assert novos(d, vistos, time.time()) == []
    print("ok")


def main():
    os.makedirs(PASTA, exist_ok=True)
    vistos = set()

    def verificar():
        for caminho in novos(PASTA, vistos, time.time())[-1:]:
            try:
                copiar(caminho)
            except Exception as erro:  # arquivo incompleto/corrompido não derruba o serviço
                print(caminho, erro, file=sys.stderr)
        return True

    GLib.timeout_add_seconds(1, verificar)
    Gtk.main()


if __name__ == "__main__":
    teste() if "--teste" in sys.argv else main()
