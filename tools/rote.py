#!/usr/bin/env python3
"""Sucht mit tools/rote.tscn Plaetze fuer die roten Muenzen und schreibt sie nach scripts/rote_orte.gd.
Aufruf: python3 tools/rote.py welt ...   Nur die genannten Welten werden neu ausgelegt, alle anderen bleiben, wie sie sind.
Achtung: Die Nummer einer Muenze steht im Spielstand. Eine Welt, die schon veroeffentlicht ist, nur neu auslegen, wenn es sein muss."""
import json, os, re, subprocess, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); Z = os.path.join(R, "scripts/rote_orte.gd"); A = os.path.join(R, "build/log"); os.makedirs(A, exist_ok=True)
s = open(Z).read(); laeuft = {}
for w in sys.argv[1:]:
    laeuft[w] = subprocess.Popen(["godot", "--headless", "--path", R, "--audio-driver", "Dummy", "res://tools/rote_aqua.tscn" if w == "aqua" else "res://tools/rote.tscn", "--", w, f"{A}/rot_{w}.json"], stdout=open(f"{A}/rot_{w}.log", "w"), stderr=subprocess.STDOUT)
for w, p in laeuft.items():
    p.wait(900); g = json.load(open(f"{A}/rot_{w}.json")); n = sum(len(q["p"]) for q in g); assert n == 100, f"{w}: {n} statt 100"
    neu = f'\t"{w}": [\n' + "".join("\t\t[" + ", ".join("Vector3(%g, %g, %g)" % tuple(p) for p in q["p"]) + f"],      # {i}: {q['art']}\n" for i, q in enumerate(g)) + "\t],\n"
    alt = re.search(r'\t"%s": \[\n.*?\n\t\],\n' % w, s, re.S); s = s.replace(alt.group(0), neu) if alt else s.replace("const ORTE := {\n", "const ORTE := {\n" + neu); print(w, n, "Muenzen in", len(g), "Gruppen")
open(Z, "w").write(s)
