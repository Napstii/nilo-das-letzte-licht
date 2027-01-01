"""Findet eine Falle von GDScript: Steht in einer Zeile "if a: x; if b: y" und darunter ein else, dann gehoert das else zum inneren if b, nicht zu a."""
import glob, os, re, sys
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")); n = 0
for f in sorted(glob.glob("scripts/**/*.gd", recursive=True) + glob.glob("tests/*.gd") + glob.glob("tools/*.gd")):
    L = open(f).read().split("\n")
    for i, (a, b) in enumerate(zip(L, L[1:])):
        if len(a) - len(a.lstrip("\t")) != len(b) - len(b.lstrip("\t")) or not re.match(r"(elif|else)\b", b.strip()): continue
        q = re.sub(r"#.*", "", re.sub(r'"(\\.|[^"\\])*"', '""', a.strip()))
        if re.match(r"(if|elif|else)\b", q) and re.search(r"[:;]\s*if\s[^;]*:\s", re.sub(r"^(if|elif|else)\b", "", q)): n += 1; print("FEHLER FALLE %s:%d  das %s darunter gehoert zum inneren if" % (f, i + 1, b.strip().split()[0].rstrip(":")))
sys.exit(1 if n else 0)
