"""Rechnet die Sternbilder fuer die Mondwerft durch: Alles in einem Zug, keine Linie zweimal, manche nur in Pfeilrichtung.
Zaehlt die Loesungen und wie oft blindes Laufen ans Ziel kaeme, prueft Abstaende (keine Linie laeuft ueber einen fremden Stern) und schreibt level/sternbild.json"""
import json, math, random, sys
B = {
 "nikolaus": [
  dict(name="Das Haus vom Nikolaus", sterne=[(-2.6, 4.2), (2.6, 4.2), (-2.6, -.6), (2.6, -.6), (0, -4.4)],
       linien=[(0, 1), (0, 2), (1, 3), (2, 3), (0, 3), (1, 2), (2, 4), (3, 4)]),
  dict(name="Das Segelschiff", sterne=[(-4.6, 2.2), (4.6, 2.2), (-2.6, 5.0), (2.6, 5.0), (0, 2.2), (0, -5.2), (-3.9, -.6), (3.3, -1.0)],
       linien=[(0, 4), (4, 1), (0, 2), (2, 3), (3, 1), (4, 5), (5, 6), (6, 4), (5, 7), (7, 4), (2, 4)], ein=[(1, 3), (4, 0), (4, 7)]),
  dict(name="Die Eule", sterne=[(-3.0, -5.2), (3.0, -5.2), (0, -3.4), (-4.9, -1.2), (4.9, -1.2), (0, .2), (-3.3, 3.5), (3.3, 3.5), (0, 5.7)],
       linien=[(0, 2), (2, 1), (0, 3), (1, 4), (3, 5), (5, 4), (2, 5), (3, 6), (4, 7), (6, 5), (5, 7), (6, 8), (8, 7), (6, 7), (2, 3), (2, 4)], ein=[(5, 2), (5, 3), (5, 6), (7, 8)], mass=.95),
 ],
 "wal": [
  dict(name="Der große Wal", sterne=[(-7.4, 1.0), (-6.2, -2.4), (-3.0, -3.9), (.6, -3.2), (3.4, -1.2), (5.6, -3.6), (7.9, -4.9), (7.6, -1.6), (2.6, 2.2), (-.8, 4.6), (-5.0, 4.2), (-3.4, .6), (-.4, .4), (-4.6, -6.8), (-1.4, -7.2)],
       linien=[(0, 1), (1, 2), (2, 3), (3, 4), (4, 8), (8, 9), (9, 10), (10, 0), (4, 5), (5, 6), (6, 7), (7, 4), (2, 13), (13, 14), (14, 2), (2, 11), (11, 10), (10, 12), (12, 2), (1, 11), (11, 12), (12, 8)], ein=[(2, 13), (4, 3), (6, 7), (11, 1), (10, 0), (10, 9)], mass=.9),
 ],
}
def geht(l, ein, a, b):
    e = (a, b) if (a, b) in l else ((b, a) if (b, a) in l else None)
    if e is None: return None
    if (b, a) in ein: return None
    return tuple(sorted((a, b)))
def nachbarn(q):
    l = {tuple(e) for e in q["linien"]}; ein = {tuple(e) for e in q.get("ein", [])}; n = len(q["sterne"]); N = {i: [] for i in range(n)}
    for a in range(n):
        for b in range(n):
            if a != b:
                k = geht(l, ein, a, b)
                if k: N[a].append((b, k))
    return N
def zaehle(q, grenze=200000):
    N = nachbarn(q); m = len(q["linien"]); ges = {}; beispiel = None; knoten = [0]
    def rec(a, weg, benutzt):
        nonlocal beispiel
        knoten[0] += 1
        if len(benutzt) == m:
            if beispiel is None: beispiel = list(weg)
            return 1
        s = 0
        for b, k in N[a]:
            if k not in benutzt: benutzt.add(k); weg.append(b); s += rec(b, weg, benutzt); weg.pop(); benutzt.discard(k)
        return s
    for s in range(len(q["sterne"])): ges[s] = rec(s, [s], set())
    return ges, beispiel
def blind(q, n=40000):
    N = nachbarn(q); m = len(q["linien"]); ok = 0; r = random.Random(1)
    for _ in range(n):
        a = r.randrange(len(q["sterne"])); u = set()
        while True:
            w = [(b, k) for b, k in N[a] if k not in u]
            if not w: break
            a, k = r.choice(w); u.add(k)
        ok += len(u) == m
    return ok / n
def abstand(q):
    S = q["sterne"]; best = 9; wer = None
    for a, b in q["linien"]:
        A, B_ = S[a], S[b]; d = (B_[0] - A[0], B_[1] - A[1]); L = d[0] ** 2 + d[1] ** 2
        for i, p in enumerate(S):
            if i in (a, b): continue
            t = max(0, min(1, ((p[0] - A[0]) * d[0] + (p[1] - A[1]) * d[1]) / L)); e = math.dist(p, (A[0] + d[0] * t, A[1] + d[1] * t))
            if e < best: best = e; wer = (a, b, i)
    return best, wer, min(math.dist(S[a], S[b]) for a in range(len(S)) for b in range(a)), max(math.hypot(*p) for p in S)
if __name__ == "__main__":
    aus = {}
    for k, R in B.items():
        aus[k] = []
        for q in R:
            m = q.get("mass", 1.); q["sterne"] = [(round(x * m, 2), round(z * m, 2)) for x, z in q["sterne"]]
            g, bsp = zaehle(q); print(k, q["name"], "Linien", len(q["linien"]), "Loesungen", sum(g.values()), {a: b for a, b in g.items() if b}, "blind %.2f %%" % (100 * blind(q)), "Abstand Linie/Stern %.2f %s, Stern/Stern %.2f, aussen %.2f" % abstand(q)); print("   ", bsp)
            assert bsp, q["name"]
            aus[k].append(dict(name=q["name"], sterne=q["sterne"], linien=q["linien"], ein=q.get("ein", []), loesung=bsp))
    json.dump(aus, open("level/sternbild.json", "w"), ensure_ascii=False, separators=(",", ":"))
