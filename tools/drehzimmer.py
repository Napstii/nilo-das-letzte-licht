"""Sucht Grundrisse fuers Drehzimmer: Das Zimmer hat n x n Faecher, Stampfer drehen es um 90 Grad, Nilo faellt dann auf die neue Seite.
Geprueft wird: loesbar, nirgends Sackgassen, und auch wer bei jedem Sprung ein Fach hoeher kommt, braucht mindestens so viele Drehungen.
python3 drehzimmer.py n stacheln bretter knoepfe sekunden saat  ->  beste Funde als JSON"""
import sys, random, time, json
from collections import deque
V = [(0, -1), (1, 0), (0, 1), (-1, 0)]          # Schwerkraft im Zimmer: 0 unten, 1 rechts, 2 oben, 3 links
def nachbar(n, c, d): x, y = c[0] + V[d][0], c[1] + V[d][1]; return (x, y) if 0 <= x < n and 0 <= y < n else None
def kante(c, d): x, y = c; return (x, y, 1) if d == 1 else (x, y, 2) if d == 2 else (x - 1, y, 1) if d == 3 else (x, y - 1, 2)   # Brett zwischen zwei Faechern
def zu(n, B, c, d): return nachbar(n, c, d) is None or kante(c, d) in B
def flug(n, B, c, g, lenkt):
    """Nilo ist in der Luft in Fach c: wo kann er landen, durch welche Faecher kommt er? lenkt: er kann dabei seitlich ausweichen"""
    L = set(); da = {c}; Q = [c]
    while Q:
        q = Q.pop()
        if zu(n, B, q, g): L.add(q); continue
        for s in ((g, (g + 1) % 4, (g + 3) % 4) if lenkt else (g,)):
            if not zu(n, B, q, s):
                m = nachbar(n, q, s)
                if m not in da: da.add(m); Q.append(m)
    return L, da
def zuege(n, B, K, S, c, g, hoch, ziel):
    """Folgezustaende aus dem Stand: (Fach, g, gedreht?); Fach == ziel heisst: unterwegs am Licht vorbeigekommen"""
    o = []; r = (g + 1) % 4; l = (g + 3) % 4; h = (g + 2) % 4
    def los(c_, g_, w, neben=None):          # neben: die Wand, an der er beim Fallen entlangrutscht. Nadeln daran waeren kaum zu vermeiden, der Loesungsweg darf dort nicht entlang
        if not hoch and neben is not None:
            q = c_
            while q != c or w == 0:
                if (q, neben) in S: return
                if zu(n, B, q, g_): break
                q = nachbar(n, q, g_)
            if w:
                while not zu(n, B, q, g_):
                    q = nachbar(n, q, g_)
                    if (q, neben) in S: return
        L, da = flug(n, B, c_, g_, hoch); o.extend((q, g_, w) for q in L if (q, g_) not in S)
        if ziel in da: o.append((ziel, g_, w))
    for s in (r, l):
        if not zu(n, B, c, s): los(nachbar(n, c, s), g, 0, (s + 2) % 4)
    if hoch and not zu(n, B, c, h):
        u = nachbar(n, c, h)
        if u == ziel: o.append((ziel, g, 0))
        for s in (r, l):
            if not zu(n, B, u, s): los(nachbar(n, u, s), g, 0)
    k = K.get((c, g))
    if k: los(c, (g + k) % 4, 1, g)     # k = 1: Zimmer dreht im Uhrzeigersinn (unten -> rechts), 3: dagegen
    return o
def weite(n, B, K, S, start, ziel, hoch):
    """0-1-Breitensuche: wenigste Drehungen; dazu alle erreichbaren Zustaende"""
    D = {start: 0}; Q = deque([start]); P = {start: None}
    while Q:
        s = Q.popleft()
        if s[0] == ziel: continue
        for c, g, w in zuege(n, B, K, S, *s, hoch, ziel):
            t = (c, g)
            if D[s] + w < D.get(t, 99): D[t] = D[s] + w; P[t] = s; (Q.append if w else Q.appendleft)(t)
    z = [s for s in D if s[0] == ziel]
    return (min((D[s] for s in z), default=None), D, P, min(z, key=lambda s: D[s]) if z else None)
def sackgasse(n, B, K, S, D, ziel, hoch):
    R = {}
    for s in D:
        if s[0] != ziel:
            for c, g, w in zuege(n, B, K, S, *s, hoch, ziel): R.setdefault((c, g), []).append(s)
    gut = {s for s in D if s[0] == ziel}; Q = list(gut)
    while Q:
        for p in R.get(Q.pop(), []):
            if p not in gut: gut.add(p); Q.append(p)
    return len(D) - len(gut)
def note(n, B, K, S, ziel):
    """Wert eines Grundrisses oder None, wenn er nicht taugt"""
    start = ((0, 0), 0); d2, D2, P2, e2 = weite(n, B, K, S, start, ziel, False)
    if d2 is None: return (len(D2) * .05, None)
    d, D, P, e = weite(n, B, K, S, start, ziel, True); f = sackgasse(n, B, K, S, D2, ziel, False) + sackgasse(n, B, K, S, D, ziel, True); s = e2; weg = []
    while s: weg.append(s); s = P2[s]
    weg = weg[::-1]; benutzt = {a for a, b in zip(weg, weg[1:]) if a[1] != b[1]}; seiten = len({g for _, g in weg})
    return (d * 3 + d2 * .6 + min(len(D2), 24) * .1 + len(benutzt) * .8 + seiten * .5 - (len(K) - len(benutzt)) * .2 - f * 1.5 - len(B) * .03, (d, d2, weg, f))
def suche(n, ns, nb, nk, sek, saat):
    """Bergsteigen: kleine Aenderungen, die nichts verschlechtern, von vielen Anfaengen aus"""
    r = random.Random(saat); alle = [(x, y, d) for x in range(n) for y in range(n) for d in (1, 2) if not (d == 1 and x == n - 1) and not (d == 2 and y == n - 1)]; best = []; t0 = time.time(); seiten = [((x, y), g) for x in range(n) for y in range(n) for g in range(4)]
    def heil(B, K, S):
        K_ = {}
        for q, k in K.items():
            if zu(n, B, *q) and q[0] != (0, 0) and all(w[0] != q[0] for w in K_): K_[q] = k
        K = K_; S = {q for q in S if zu(n, B, *q) and q not in K and q != ((0, 0), 0)}; fest = [q for q in seiten if zu(n, B, *q)]
        for _ in range(90):              # hoechstens ein Knopf je Fach, sonst stuenden die Schilder ineinander; keiner im ersten Fach vor der Tuer
            if len(K) >= nk: break
            q = r.choice(fest)
            if q[0] != (0, 0) and all(w[0] != q[0] for w in K): K[q] = r.choice((1, 3))
        kf = {q[0] for q in K}; S = {q for q in S if q[0] not in kf}          # keine Nadeln im selben Fach wie ein Knopf: dort muss man springen
        for _ in range(60):
            if len(S) >= ns: break
            q = r.choice(fest)
            if q[0] not in kf and q[0] != (0, 0): S.add(q)
        return K, S
    while time.time() - t0 < sek:
        B = set(r.sample(alle, nb)); K, S = heil(B, {}, set()); ziel = (r.randrange(n), r.randrange(1, n)); w, q = note(n, B, K, S, ziel); ruhe = 0
        while ruhe < 900 and time.time() - t0 < sek:
            B2, K2, S2, z2 = set(B), dict(K), set(S), ziel
            for _ in range(r.choice((1, 1, 2, 3))):
                a = r.random()
                if a < .35: B2.remove(r.choice(sorted(B2))); B2.add(r.choice([e for e in alle if e not in B2]))
                elif a < .45 and len(B2) < nb + 3: B2.add(r.choice([e for e in alle if e not in B2]))
                elif a < .55 and len(B2) > nb - 3: B2.remove(r.choice(sorted(B2)))
                elif a < .75: K2.pop(r.choice(sorted(K2)), None)
                elif a < .82: k = r.choice(sorted(K2)); K2[k] = 4 - K2[k]
                elif a < .92 and S2: S2.discard(r.choice(sorted(S2)))
                else: z2 = (r.randrange(n), r.randrange(n))
                if not K2: K2 = dict(K)
            if z2[1] == 0 or z2 == (0, 1): continue
            K2, S2 = heil(B2, K2, S2); w2, q2 = note(n, B2, K2, S2, z2); ruhe += 1
            if w2 >= w:
                if w2 > w + 1e-6: ruhe = 0
                B, K, S, ziel, w, q = B2, K2, S2, z2, w2, q2
        if q and q[3] == 0: best.append((w, q[0], q[1], dict(n=n, bretter=sorted(B), knoepfe=[[*c, g, k] for (c, g), k in sorted(K.items())], stacheln=[[*c, g] for c, g in sorted(S)], ziel=ziel, weg=[[*c, g] for c, g in q[2]]))); best = sorted(best, key=lambda q: -q[0])[:3]
    return best
if __name__ == "__main__":
    a = list(map(int, sys.argv[1:7]))
    for w, d, d2, q in suche(*a): print(json.dumps([round(w, 2), d, d2, q]))
