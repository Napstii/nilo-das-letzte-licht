"""Listet alle Bau-Funktionen der Modell-Skripte als datei:funktion, fuer build_all.sh"""
import ast, glob, os
A = {}
for f in sorted(glob.glob(os.path.join(os.path.dirname(os.path.abspath(__file__)), "*.py"))):
    s = open(f).read(); A[os.path.basename(f)] = (("globals()[" in s), {d.name: d for d in ast.parse(s).body if isinstance(d, ast.FunctionDef)})
def ruft(d): return {getattr(c.func, "id", getattr(c.func, "attr", "")) for c in ast.walk(d) if isinstance(c, ast.Call)}
baut = {"export"}                                                      # Namen aller Helfer, die am Ende etwas exportieren
while True:
    neu = {n for _, fn in A.values() for n, d in fn.items() if ruft(d) & baut} - baut
    if not neu: break
    baut |= neu
for f, (los, fn) in A.items():
    if not los or f == "gruppen.py": continue
    innen = set().union(*[ruft(d) for d in fn.values()]) if fn else set()
    for n, d in fn.items():                                            # nur was niemand sonst aufruft und ohne Angaben auskommt
        if n in baut and n not in innen and len(d.args.args) == len(d.args.defaults): print("%s:%s" % (f, n))
