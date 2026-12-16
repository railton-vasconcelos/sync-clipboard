#!/usr/bin/env bash
# Lista textos da tela do celular e as coordenadas do centro de cada um (precisa de adb).
adb shell uiautomator dump /sdcard/t.xml >/dev/null; adb shell cat /sdcard/t.xml | tr '>' '\n' | python3 -I -c '
import sys,re
for l in sys.stdin:
    a=dict(re.findall(r"([\w-]+)=\"([^\"]*)\"",l))
    t=a.get("text") or a.get("content-desc")
    if t or a.get("class","").endswith("EditText"):
        x1,y1,x2,y2=map(int,re.findall(r"\d+",a["bounds"]))
        print((x1+x2)//2,(y1+y2)//2,a["class"].split(".")[-1],repr(t[:60]))'
adb shell rm /sdcard/t.xml
