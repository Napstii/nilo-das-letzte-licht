"""Leuchtreklamen von Electri*CITY: 32 Pixelbilder zu 128 x 128 in einem Bogen (8 x 4) -> assets/ui/werbung.png"""
import os, math, random
from PIL import Image, ImageDraw
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
F = {" ": "00 00 00", "!": "00 5F 00", "*": "14 08 3E 08 14", "+": "08 08 3E 08 08", ",": "50 30", "-": "08 08 08 08 08", ".": "60 60", "/": "20 10 08 04 02", ":": "36 36", "?": "02 01 51 09 06", "%": "23 13 08 64 62", "=": "14 14 14 14 14", ">": "00 41 22 14 08",
     "0": "3E 51 49 45 3E", "1": "00 42 7F 40 00", "2": "42 61 51 49 46", "3": "21 41 45 4B 31", "4": "18 14 12 7F 10", "5": "27 45 45 45 39", "6": "3C 4A 49 49 30", "7": "01 71 09 05 03", "8": "36 49 49 49 36", "9": "06 49 49 29 1E",
     "A": "7E 11 11 11 7E", "B": "7F 49 49 49 36", "C": "3E 41 41 41 22", "D": "7F 41 41 22 1C", "E": "7F 49 49 49 41", "F": "7F 09 09 09 01", "G": "3E 41 49 49 7A", "H": "7F 08 08 08 7F", "I": "41 7F 41", "J": "20 40 41 3F 01", "K": "7F 08 14 22 41", "L": "7F 40 40 40 40", "M": "7F 02 0C 02 7F",
     "N": "7F 04 08 10 7F", "O": "3E 41 41 41 3E", "P": "7F 09 09 09 06", "Q": "3E 41 51 21 5E", "R": "7F 09 19 29 46", "S": "46 49 49 49 31", "T": "01 01 7F 01 01", "U": "3F 40 40 40 3F", "V": "1F 20 40 20 1F", "W": "3F 40 38 40 3F", "X": "63 14 08 14 63", "Y": "07 08 70 08 07", "Z": "61 51 49 45 43", "Ä": "7D 12 12 12 7D", "Ö": "3D 42 42 42 3D", "Ü": "3D 40 40 40 3D"}
F = {k: [int(b, 16) for b in v.split()] for k, v in F.items()}
N = 128; SCHW = (6, 6, 14); PINK, TUER, GELB, GRUEN, ORAN, WEISS, ROT, BLAU, LILA = (255, 40, 150), (30, 220, 255), (255, 214, 40), (60, 255, 130), (255, 130, 30), (245, 245, 255), (255, 50, 50), (50, 90, 255), (160, 70, 255)
class B:
    def __init__(s, bg=SCHW): s.i = Image.new("RGB", (N, N), bg); s.d = ImageDraw.Draw(s.i)
    def breite(s, t, k): return sum((len(F[c]) + 1) * k for c in t) - k
    def t(s, t, y, k, c, x=None, sch=None):
        t = t.upper(); x = (N - s.breite(t, k)) // 2 if x is None else x
        for ch in t:
            for a, sp in enumerate(F[ch]):
                for b in range(7):
                    if sp >> b & 1:
                        if sch: s.d.rectangle([x + a * k + 1, y + b * k + 1, x + a * k + k, y + b * k + k], fill=sch)
                        s.d.rectangle([x + a * k, y + b * k, x + a * k + k - 1, y + b * k + k - 1], fill=c)
            x += (len(F[ch]) + 1) * k
        return s
    def r(s, x, y, w, h, c): s.d.rectangle([x, y, x + w - 1, y + h - 1], fill=c); return s
    def bild(s, x, y, k, rows, pal):
        for j, z in enumerate(rows):
            for i, ch in enumerate(z):
                if ch in pal: s.r(x + i * k, y + j * k, k, k, pal[ch])
        return s
    def rahmen(s, c, d=3): s.d.rectangle([2, 2, N - 3, N - 3], outline=c, width=d); return s
    def verlauf(s, a, b):
        for y in range(0, N, 4): k = y / N; s.r(0, y, N, 4, tuple(int(a[q] + (b[q] - a[q]) * k) for q in range(3)))
        return s
V = ["..#....##....#..", "..##..####..##..", "..############..", ".##############.", ".##.##.##.##.##.", ".##############.", ".##.#.#..#.#.##.", "..##........##.."]
GEIST = ["..#..#..#..#..", "..##########..", ".############.", ".#WWW####WWW#.", ".#WBB####WBB#.", ".############.", ".##W#W#W#W###.", ".############.", "...##....##...", "..###....###.."]
HERZ = [".##...##.", "####.####", "#########", "#########", ".#######.", "..#####..", "...###...", "....#...."]
ROBO = ["......G......", "......G......", "..#########..", ".###########.", ".##WW###WW##.", ".##WB###WB##.", ".###########.", ".###.....###.", "..#########..", "...#######...", ".####RRR####.", ".####RRR####.", ".###########.", "...##...##...", "..###...###.."]
KRONE = ["#...#...#", "##.###.##", "#########", "#########"]
def grinsen(b, o, zunge=False):
    b.r(24, 26 + o, 26, 26, WEISS).r(78, 26 + o, 26, 26, WEISS).r(38, 36 + o, 12, 16, SCHW).r(92, 36 + o, 12, 16, SCHW)
    for i, y in enumerate((0, 8, 14, 16, 16, 16, 16, 14, 8, 0)): b.r(24 + i * 8, 70 + y, 8, 14, WEISS)
    for i in range(1, 9): b.r(24 + i * 8, 78, 1, 24, LILA)
    if zunge: b.r(64, 92, 24, 22, PINK).r(75, 92, 2, 18, (170, 10, 90))
    return b
def alle():
    o = []; r = random.Random(4)
    b = B().verlauf((90, 0, 30), (20, 0, 40)); b.r(50, 12, 28, 6, WEISS).r(46, 18, 36, 62, ROT).r(46, 36, 36, 22, WEISS).r(50, 22, 5, 52, (255, 140, 140)); b.bild(57, 39, 2, ["...##..", "..##...", ".#####.", "...##..", "..##...", ".##....", ".#....."], {"#": GELB}); b.t("VOLT-COLA", 86, 2, GELB, sch=(120, 0, 0)).t("MACHT WACH", 108, 1, WEISS); o.append(b)
    b = B().verlauf((30, 10, 60), (90, 30, 10)); b.bild(24, 14, 5, ["...##########...", "..############..", ".##############.", ".LLLLLLLLLLLLLL.", ".RRRRRRRRRRRRRR.", ".GGGG.GGGG.GGGG.", ".BBBBBBBBBBBBBB.", "..############.."], {"#": ORAN, "L": GRUEN, "R": ROT, "G": GELB, "B": (120, 60, 20)}); b.t("BIN-BIN", 66, 2, GELB).t("BURGER", 84, 3, WEISS, sch=ORAN).t("NUR 101 KNÖPFE", 112, 1, GELB); o.append(b)
    b = B((8, 24, 20))
    for i in range(9):
        c = (GRUEN, GELB, PINK, TUER, ORAN)[i % 5]; p = [(20 + 88 * (.5 + .5 * math.sin(q * .55 + i * 1.3)), 16 + 38 * (.5 + .5 * math.sin(q * .83 + i * .7))) for q in range(26)]; b.d.line(p, fill=c, width=3)
    b.r(14, 56, 100, 6, WEISS).r(24, 62, 80, 8, (200, 200, 220)); b.t("KABELSALAT", 78, 2, GRUEN).t("JEDEN TAG FRISCH", 104, 1, WEISS); o.append(b)
    b = B((10, 0, 0)).rahmen(ROT); b.t("KINO", 14, 3, ROT).t("404", 42, 6, WEISS, sch=ROT).t("FILM NICHT", 94, 1, GELB).t("GEFUNDEN", 106, 1, GELB); o.append(b)
    b = B().verlauf((40, 0, 80), (0, 30, 80)); b.bild(40, 12, 3, V, {"#": GRUEN}); b.t("SPIEL", 46, 4, PINK, sch=(90, 0, 60)).t("HALLE", 78, 4, TUER, sch=(0, 60, 90)).t("OFFEN", 112, 1, GELB); o.append(b)
    b = B().verlauf((60, 0, 70), (0, 40, 70)); b.t("ELECTRI", 22, 3, TUER, sch=(0, 60, 110)).bild(54, 46, 2, ["....#....", "....#....", "..#####..", "#########", "..#####..", ".###.###.", ".#.....#."], {"#": GELB}); b.t("CITY", 66, 5, PINK, sch=(110, 0, 60)); [b.r(4 + i * 10, 118 - h, 8, h + 6, BLAU) for i, h in enumerate((4, 9, 6, 12, 3, 10, 7, 13, 5, 8, 11, 4))]; o.append(b)
    b = B((24, 0, 20)); b.bild(19, 22, 10, HERZ, {"#": PINK}).r(39, 42, 10, 10, WEISS); o.append(b)
    b = B().verlauf((10, 30, 60), (10, 10, 30)); b.bild(38, 10, 4, ROBO, {"#": TUER, "G": GELB, "W": WEISS, "B": SCHW, "R": ORAN}); b.t("AUFZIEH-", 78, 2, WEISS).t("SERVICE", 96, 2, WEISS).t("WIR DREHEN GERN", 117, 1, GELB); o.append(b)
    b = B((14, 14, 30)); b.d.rectangle([22, 18, 98, 52], outline=WEISS, width=3); b.r(99, 28, 7, 14, WEISS).r(27, 23, 14, 25, ROT); b.t("AKKU LEER?", 66, 2, WEISS).t("STROM-IMBISS", 90, 1, GELB).t("GLEICH NEBENAN", 104, 1, GELB); o.append(b)
    for k in range(3):
        b = B((4, 14, 20))
        for i in range(3): c = TUER if i == k else (8, 60, 80); [b.r(16 + i * 34 + (j if j < 6 else 11 - j) * 4, 40 + j * 4, 14, 4, c) for j in range(12)]
        o.append(b)
    o.append(grinsen(B((62, 12, 110)), 0)); o.append(grinsen(B((62, 12, 110)), -4, True))
    b = B((30, 0, 0)); [b.d.polygon([(x, 0), (x + 16, 0), (x - 112, 128), (x - 128, 128)], fill=(70, 0, 0)) for x in range(0, 260, 32)]; b.d.ellipse([28, 12, 100, 84], fill=ROT); b.r(40, 40, 48, 16, WEISS).t("GESPERRT", 98, 2, WEISS); o.append(b)
    for k in range(5):
        b = B((6, 4, 18)); [b.r(8 + i * 14, 112 - j * 7, 11, 5, GRUEN if j < 8 else (GELB if j < 12 else ROT)) for i in range(8) for j in range(r.randint(3, 15))]; o.append(b)
    b = B().verlauf((90, 80, 0), (40, 20, 0)); b.bild(26, 18, 4, ["....########......", "...##WW##WWW##....", "..##WWW##WWWW##...", "###################", "####################", "##..###########..##", "...OO.........OO..."], {"#": GELB, "W": TUER, "O": WEISS}); b.t("MAUS-TAXI", 64, 2, GELB).t("KLICK UND WEG", 88, 1, WEISS); o.append(b)
    b = B((20, 6, 40)); [b.d.rounded_rectangle([10 + i * 28, 20 + j * 24, 32 + i * 28, 40 + j * 24], 4, fill=(230, 230, 245) if (i + j) % 3 else PINK) for i in range(4) for j in range(2)]; b.t("TASTEN", 76, 3, WEISS).t("FELD", 100, 3, LILA); o.append(b)
    b = B((8, 30, 46)); [b.d.pieslice([34, 8, 94, 68], a, a + 48, fill=TUER) for a in (0, 90, 180, 270)]; b.d.ellipse([56, 30, 72, 46], fill=WEISS); b.t("LÜFTERPARK", 80, 2, WEISS).t("HEUTE WINDIG", 104, 1, TUER); o.append(b)
    b = B((0, 10, 4)); b.t("00:01", 44, 4, GRUEN).t("GUTEN ABEND", 86, 1, GRUEN); o.append(b)
    b = B((0, 0, 30)); [b.d.line(q, fill=BLAU, width=3) for q in ([(10, 10), (118, 10), (118, 72), (10, 72), (10, 10)], [(34, 30), (94, 30)], [(34, 52), (64, 52)], [(94, 30), (94, 52)])]; [b.r(18 + i * 11, 19, 3, 3, WEISS) for i in range(9)]; b.r(64, 38, 20, 16, GELB).r(60, 34, 28, 4, ORAN).r(68, 30, 12, 4, ORAN).r(72, 26, 4, 4, ORAN).r(68, 43, 3, 6, SCHW).r(77, 43, 3, 6, SCHW); b.bild(14, 38, 1, GEIST, {"#": PINK, "W": WEISS, "B": SCHW}); b.t("PUNKTE", 80, 3, GELB).t("JAGD", 104, 3, WEISS); o.append(b)
    b = B((16, 4, 30)); q = [(2, 0, TUER), (3, 0, TUER), (2, 1, TUER), (3, 1, TUER), (5, 2, LILA), (5, 3, LILA), (4, 3, LILA), (6, 3, LILA), (0, 5, ORAN), (1, 5, ORAN), (2, 5, ORAN), (2, 4, ORAN), (4, 5, GRUEN), (5, 5, GRUEN), (5, 4, GRUEN), (6, 4, GRUEN), (7, 5, ROT), (8, 5, ROT), (8, 4, ROT)]
    for x, y, c in q: b.r(14 + x * 11, 6 + y * 11, 10, 10, c).r(14 + x * 11, 6 + y * 11, 10, 2, WEISS)
    b.t("KLÖTZCHEN", 80, 2, WEISS).t("REGEN", 100, 3, TUER); o.append(b)
    b = B((24, 2, 10)); [b.d.line([(10, 24 + i * 22 + (6 if i % 2 else 0)), (118, 24 + i * 22 + (0 if i % 2 else 6))], fill=ROT, width=5) for i in range(3)]; [b.d.ellipse([x, y, x + 12, y + 12], fill=(190, 200, 215), outline=WEISS) for x, y in ((30, 10), (84, 32), (50, 54))]; b.t("PLATTEN", 82, 2, WEISS).t("WERFER", 100, 3, ORAN); o.append(b)
    b = B((0, 0, 10)); [b.bild(12 + i * 36, 10 + j * 20, 2, V, {"#": (GRUEN, PINK)[j]}) for i in range(3) for j in range(2)]; b.r(58, 66, 14, 5, TUER).r(63, 60, 4, 6, TUER).r(64, 46, 2, 8, GELB); b.t("PIXEL", 78, 3, GRUEN).t("ALARM", 102, 3, ROT); o.append(b)
    b = B().verlauf((50, 10, 0), (30, 0, 50)); b.d.arc([34, 12, 94, 76], 180, 360, fill=WEISS, width=7); b.d.rounded_rectangle([28, 38, 46, 68], 6, fill=PINK); b.d.rounded_rectangle([82, 38, 100, 68], 6, fill=PINK); b.t("KOPFHÖRER", 82, 2, WEISS).t("BEI HERRN RAUSCH", 106, 1, GELB); o.append(b)
    b = B(); [b.r(i * 18, 0, 18, 90, c) for i, c in enumerate((WEISS, GELB, TUER, GRUEN, PINK, ROT, BLAU, SCHW))]; b.r(0, 90, 128, 38, (40, 40, 60)).t("KEIN SIGNAL", 104, 1, WEISS); o.append(b)
    b = B((0, 24, 12)); b.d.polygon([(64, 8), (102, 22), (98, 58), (64, 84), (30, 58), (26, 22)], fill=GRUEN); b.d.line([(46, 44), (60, 60), (84, 30)], fill=SCHW, width=8); b.t("SICHER", 96, 3, GRUEN); o.append(b)
    b = B((40, 0, 0)).rahmen(ROT, 5); b.d.polygon([(64, 14), (106, 80), (22, 80)], fill=GELB); b.r(60, 34, 8, 24, SCHW).r(60, 64, 8, 8, SCHW); b.t("VIRUS!", 92, 3, WEISS, sch=ROT); o.append(b)
    return o
# ---------------------------------------------------------------- Breite Bilder (2:1), 128 x 64 Punkte, Bogen 4 x 4 -> werbung_breit.png
class W(B):
    def __init__(s, bg=SCHW): s.i = Image.new("RGB", (128, 64), bg); s.d = ImageDraw.Draw(s.i)
    def g(s, t, y, k, c, cx=64, sch=None): return s.t(t, y, k, c, cx - s.breite(t.upper(), k) // 2, sch)
NILO = ["...OO...", "..OOOO..", ".OOOOOO.", "OOOOOOOO", ".YYYYYY.", ".YBYYBY.", ".YYYYYY.", ".OOOOOO."]; NP = {"O": ORAN, "Y": GELB, "B": SCHW}
KUGEL = [".AAA.", "AWAAA", "AAAAA", "AAAAD", ".ADD."]
def labyrinth(k):
    b = W((0, 0, 24)); w = BLAU
    for q in ((4, 9, 120, 2), (4, 60, 120, 2), (4, 9, 2, 53), (122, 9, 2, 53), (14, 19, 22, 9), (44, 19, 14, 9), (70, 19, 14, 9), (92, 19, 22, 9), (14, 42, 22, 10), (92, 42, 22, 10), (63, 9, 2, 10), (63, 52, 2, 10)): b.r(*q, w)
    for q in ((16, 21, 18, 5), (46, 21, 10, 5), (72, 21, 10, 5), (94, 21, 18, 5), (16, 44, 18, 6), (94, 44, 18, 6)): b.r(*q, (0, 0, 24))
    b.d.rectangle([48, 35, 79, 48], outline=w, width=2); b.r(58, 35, 12, 2, PINK)
    x = 52 + k * 8
    for i in range(29):
        px = 9 + i * 4
        if px > x + 8 or px < x - 40: b.r(px, 31, 1, 1, WEISS)
        if i % 2 and 60 <= px or px < 60 and i % 2 == 0: b.r(px, 56, 1, 1, WEISS); b.r(px, 14, 1, 1, WEISS)
    for y in range(18, 56, 5): b.r(9, y, 1, 1, WEISS).r(118, y, 1, 1, WEISS)
    b.r(8, 13, 3, 3, GELB).r(117, 13, 3, 3, GELB); b.bild(x, 28, 1, NILO, NP); [b.bild(x - 20 - i * 17, 27 if (i + k) % 2 else 28, 1, GEIST, {"#": c, "W": WEISS, "B": SCHW}) for i, c in enumerate((PINK, TUER))]; b.bild(55, 38, 1, GEIST, {"#": GRUEN, "W": WEISS, "B": SCHW}); b.t("4820", 1, 1, WEISS, 6).t("BESTE 9990", 1, 1, ROT, 63); return b
def kloetze(k):
    b = W((10, 4, 26)); f = {"I": TUER, "O": GELB, "T": LILA, "S": GRUEN, "Z": ROT, "L": ORAN, "J": BLAU}
    b.r(42, 0, 2, 64, WEISS).r(84, 0, 2, 64, WEISS)
    def st(x, y, c): b.r(44 + x * 5, 64 - (y + 1) * 5, 5, 5, tuple(v // 2 for v in f[c])).r(44 + x * 5, 64 - (y + 1) * 5, 4, 4, f[c]).r(44 + x * 5, 64 - (y + 1) * 5, 4, 1, WEISS)
    for y, z in enumerate(("IIIIOO.L", "JZZTOO.L", "JJJZZ.LL"[::1], "..T.SS..")):
        for x, c in enumerate(z):
            if c != ".": st(x, y, c)
    for x, y in ((6, 0), (6, 1), (6, 2), (6, 3)): st(x, y + (6 - k * 3), "I")
    b.t("REIHEN", 5, 1, WEISS, 4).t("38", 15, 2, GRUEN, 4).t("STUFE", 36, 1, WEISS, 4).t("4", 46, 2, GELB, 4).t("NEU", 5, 1, WEISS, 92)
    for x, y in ((0, 0), (1, 0), (2, 0), (1, 1)): b.r(96 + x * 6, 17 + y * 6, 5, 5, LILA).r(96 + x * 6, 17 + y * 6, 5, 1, WEISS)
    b.t("PUNKTE", 40, 1, WEISS, 90).t("7310", 50, 1, TUER, 90); return b
def platten(k):
    b = W((20, 3, 12))
    for i in range(3):
        y = 24 + i * 15; a, c = ((4, y), (100, y + 5)) if i % 2 == 0 else ((24, y + 5), (122, y))
        b.d.line([a, c], fill=ROT, width=3); b.d.line([(a[0], a[1] - 2), (c[0], c[1] - 2)], fill=(255, 150, 90))
        for q in range(a[0] + 4, c[0], 8): b.r(q, int(a[1] + (c[1] - a[1]) * (q - a[0]) / (c[0] - a[0])), 1, 1, SCHW)
    for x in (108, 114): b.r(x, 14, 1, 18, TUER)
    for y in range(15, 32, 3): b.r(108, y, 7, 1, TUER)
    for x in (12, 18): b.r(x, 30, 1, 17, TUER)
    for y in range(31, 47, 3): b.r(12, y, 7, 1, TUER)
    for x, y in ((38 + k * 7, 20 + k), (92 - k * 7, 35 + k), (64 + k * 7, 52 + k // 2)): b.d.ellipse([x - 4, y - 4 - (y > 45), x + 4, y + 4 - (y > 45)], fill=(200, 205, 220), outline=WEISS); b.r(x - 1, y - 1 - (y > 45), 2, 2, SCHW)
    b.bild(8 + k * 4, 49, 1, NILO, NP); b.bild(8, 8 + k, 1, V, {"#": LILA}); b.r(28, 18, 3, 3, GELB); b.t("1UP 3", 1, 1, WEISS, 6).t("12500", 1, 1, GELB, 88); return b
def alarm(k):
    b = W((0, 0, 10)); r = random.Random(3); [b.r(r.randint(0, 127), r.randint(8, 50), 1, 1, r.choice(((60, 60, 90), (120, 120, 160)))) for _ in range(40)]
    for j, c in enumerate((PINK, GRUEN)): [b.bild(8 + i * 20 + k * 3, 10 + j * 11, 1, V, {"#": c}) for i in range(5) if (i, j) != (3, 1)]
    b.bild(66 + k * 3, 19, 1, ["#..#..#", ".#...#.", "#.....#", ".#...#.", "#..#..#"], {"#": GELB})
    for x in (14, 46, 78, 110): b.r(x - 6, 44, 13, 5, TUER).r(x - 4, 42, 9, 2, TUER).r(x - 2, 47, 5, 2, (0, 0, 10))
    b.r(68, 38 - k * 8, 1, 5, WEISS).r(30, 30 + k * 6, 1, 4, ROT); b.r(62, 55, 13, 4, GELB).r(66, 52, 5, 3, GELB).r(68, 50, 1, 2, GELB); b.t("WELLE 6", 1, 1, WEISS, 6).t("08150", 1, 1, GRUEN, 92); b.r(0, 61, 128, 1, GRUEN); return b
def pfeile(hoch, k):
    b = W((4, 14, 20)); bb = 20; an = GRUEN if hoch else ORAN; aus_ = tuple(v // 6 for v in an)
    for s in (0, 1):
        for i in range(2):
            y = (30 - i * 15) if hoch else (8 + i * 15)
            for j in range(12): yy = y + (j if j < 6 else 11 - j) * (-1 if hoch else 1) + (10 if hoch else 0); b.r((3 + j) + s * 110, yy, 1, 5, an if i == k else aus_)
    if hoch: b.g("OBEN", 10, 2, WEISS).g("DRÜBER", 32, 2, GRUEN)
    else: b.g("BLEIB", 10, 2, WEISS).g("UNTEN", 30, 2, ORAN)
    return b
def breitgrins(o, z):
    b = W((62, 12, 110)); b.r(28, 8 + o, 16, 16, WEISS).r(84, 8 + o, 16, 16, WEISS).r(36, 14 + o, 8, 10, SCHW).r(92, 14 + o, 8, 10, SCHW)
    for i, y in enumerate((0, 5, 9, 11, 12, 12, 12, 12, 11, 9, 5, 0)): b.r(28 + i * 6, 32 + y, 6, 10, WEISS)
    for i in range(1, 12): b.r(28 + i * 6, 32, 1, 24, (62, 12, 110))
    if z: b.r(64, 50, 18, 13, PINK).r(72, 50, 2, 9, (170, 10, 90))
    return b
def rechner(k):
    b = W((8, 40, 90)); [b.r(0, y, 128, 1, (8, 44 + y // 2, 96 + y // 2)) for y in range(0, 64, 2)]
    b.r(10, 7, 108, 42, (225, 228, 240)).r(10, 7, 108, 9, LILA).r(110, 9, 6, 5, ROT); b.t("NEUES SPIEL.TXT", 8, 1, WEISS, 14)
    b.t("LIEBE BIN-BINS,", 20, 1, SCHW, 15).t("HEUTE IST TURNIER", 30, 1, SCHW, 15).t("AB 20 UHR", 40, 1, SCHW, 15)
    if k: b.r(75, 40, 5, 7, SCHW)
    b.r(0, 57, 128, 7, (20, 20, 40)).r(1, 58, 22, 5, GRUEN).t("20:01", 57, 1, WEISS, 100); return b
def breit(): return [labyrinth(0), kloetze(0), platten(0), alarm(0), labyrinth(1), kloetze(1), platten(1), alarm(1), pfeile(True, 0), pfeile(True, 1), pfeile(False, 0), pfeile(False, 1), breitgrins(0, False), breitgrins(-3, True), rechner(0), rechner(1)]
# ---------------------------------------------------------------- Bedruckte Leuchtkaesten ueber den Automaten (4:1), gemalte Schriftzuege -> automaten_titel.png
def titel():
    from PIL import ImageFont, ImageFilter
    im = Image.new("RGB", (2048, 2048)); BW, BH = 2048, 512
    def fnt(n, g): return ImageFont.truetype(os.path.join(R, "assets", "fonts", n + ".ttf"), g)
    def flaeche(a, b):
        q = Image.new("RGB", (BW, BH)); d = ImageDraw.Draw(q)
        for y in range(BH): d.line([(0, y), (BW, y)], fill=tuple(int(a[i] + (b[i] - a[i]) * y / BH) for i in range(3)))
        return q
    def zug(q, t, n, g, mitte, oben, unten, kante, schief=0., tief=16, dicke=9):
        """Schriftzug mit Verlauf, dunkler Kontur und gemalter Tiefe"""
        f = fnt(n, g); m = Image.new("L", (BW, BH)); ImageDraw.Draw(m).text(mitte, t, font=f, fill=255, anchor="mm"); s = Image.new("L", (BW, BH)); ImageDraw.Draw(s).text(mitte, t, font=f, fill=255, anchor="mm", stroke_width=dicke)
        if schief: k = (1, schief, -schief * mitte[1], 0, 1, 0); m = m.transform((BW, BH), Image.AFFINE, k, Image.BICUBIC); s = s.transform((BW, BH), Image.AFFINE, k, Image.BICUBIC)
        for i in range(tief, 0, -1): q.paste(kante, (i, i), s)
        q.paste(kante, (0, 0), s); q.paste(flaeche(oben, unten), (0, 0), m); gl = Image.new("L", (BW, BH)); ImageDraw.Draw(gl).rectangle([0, 0, BW, mitte[1] - g * .06], fill=90); q.paste((255, 255, 255), (0, 0), Image.composite(gl, Image.new("L", (BW, BH)), m)); return q
    # Punktejagd: gelbe Comicschrift, links Nilo als Laterne, rechts fliehende Virenkinder
    def figur(q, rows, pal, x, y, k):
        d = ImageDraw.Draw(q)
        for j, z in enumerate(rows):
            for i, c in enumerate(z):
                if c in pal: d.rectangle([x + i * k, y + j * k, x + i * k + k - 1, y + j * k + k - 1], fill=pal[c])
    q = flaeche((10, 14, 90), (4, 4, 30)); d = ImageDraw.Draw(q); [d.rounded_rectangle([14 + i * 14, 14 + i * 14, BW - 15 - i * 14, BH - 15 - i * 14], 60, outline=c, width=7) for i, c in ((0, (70, 110, 255)), (1, (30, 50, 170)))]
    figur(q, NILO, NP, 70, 130, 30); figur(q, GEIST, {"#": PINK, "W": WEISS, "B": SCHW}, 1745, 160, 17); zug(q, "Punktejagd", "LilitaOne", 280, (1030, 250), (255, 240, 90), (255, 150, 20), (90, 10, 10), .10); im.paste(q, (0, 0))
    # Kloetzchenregen: jeder Buchstabe steht auf seinem eigenen Stein
    q = flaeche((40, 6, 70), (10, 2, 30)); d = ImageDraw.Draw(q); r = random.Random(8); fa = (TUER, GELB, LILA, GRUEN, ROT, ORAN, (80, 120, 255))
    for i in range(46): x, y = r.randrange(0, 32) * 64, r.randrange(0, 8) * 64; c = tuple(v // 5 for v in r.choice(fa)); d.rectangle([x + 3, y + 3, x + 60, y + 60], fill=c)
    t = "KLÖTZCHENREGEN"; f = fnt("Bungee", 118)
    for i, ch in enumerate(t):
        x = 70 + i * 137; y = 190 + (0, 26, -14, 12, -30, 20, -6, 30, -20, 8, -26, 18, -10, 24)[i]; c = fa[i % 7]; hell = tuple(min(255, v + 80) for v in c); dun = tuple(v // 2 for v in c)
        d.rectangle([x + 8, y + 8, x + 136, y + 136], fill=(6, 0, 16)); d.rectangle([x, y, x + 128, y + 128], fill=c); d.polygon([(x, y), (x + 128, y), (x + 112, y + 16), (x + 16, y + 16), (x + 16, y + 112), (x, y + 128)], fill=hell); d.polygon([(x + 128, y), (x + 128, y + 128), (x, y + 128), (x + 16, y + 112), (x + 112, y + 112), (x + 112, y + 16)], fill=dun); d.text((x + 64, y + (62 if ch != "Ö" else 58)), ch, font=f, fill=WEISS, anchor="mm", stroke_width=5, stroke_fill=(20, 6, 30))
    im.paste(q, (0, 512))
    # Plattenwerfer: Blockbuchstaben im Stil alter Kinoplakate, Sonnenstrahlen, fliegende Platten
    q = flaeche((255, 176, 40), (226, 60, 20)); d = ImageDraw.Draw(q)
    for i in range(40): a = i * math.pi / 20; d.polygon([(1024, 330), (1024 + 1600 * math.cos(a), 330 + 1600 * math.sin(a)), (1024 + 1600 * math.cos(a + .078), 330 + 1600 * math.sin(a + .078))], fill=(255, 206, 80))
    for x, y, g in ((150, 130, 92), (1900, 370, 100), (1830, 96, 60), (96, 420, 60)): d.ellipse([x - g, y - g * .42 + 14, x + g, y + g * .42 + 14], fill=(70, 20, 20)); d.ellipse([x - g, y - g * .42, x + g, y + g * .42], fill=(214, 220, 232), outline=(70, 20, 20), width=7); d.ellipse([x - g * .3, y - g * .12, x + g * .3, y + g * .12], fill=(70, 20, 20))
    zug(q, "PLATTENWERFER", "BowlbyOneSC", 186, (1010, 252), (255, 255, 240), (255, 220, 120), (90, 12, 16), -.06, 22, 10); im.paste(q, (0, 1024))
    # Pixelalarm: weite Science-Fiction-Schrift vor Sternen und einer Welle Eindringlinge
    q = flaeche((2, 20, 26), (0, 60, 50)); d = ImageDraw.Draw(q); [d.ellipse([x, y, x + g, y + g], fill=(160, 255, 220)) for x, y, g in ((r.randrange(2048), r.randrange(512), r.choice((2, 3, 5))) for _ in range(130))]
    for i in range(9): figur(q, V, {"#": (20, 150, 110) if i % 2 else (20, 120, 130)}, 60 + i * 222, 40 + (i % 2) * 14, 8); figur(q, V, {"#": (14, 100, 80)}, 60 + i * 222, 410 - (i % 2) * 14, 8)
    zug(q, "PIXELALARM", "Audiowide", 236, (1024, 262), (190, 255, 120), (20, 220, 120), (0, 26, 30), .16, 18, 12); im.paste(q, (0, 1536)); return im.resize((1024, 1024), Image.LANCZOS)
if __name__ == "__main__":
    P = os.path.join(R, "assets", "ui"); q = alle(); im = Image.new("RGB", (8 * 256, 4 * 256)); [im.paste(b.i.resize((256, 256), 0), (i % 8 * 256, i // 8 * 256)) for i, b in enumerate(q)]; im.save(os.path.join(P, "werbung.png"))
    q = breit(); im = Image.new("RGB", (2048, 1024)); [im.paste(b.i.resize((512, 256), 0), (i % 4 * 512, i // 4 * 256)) for i, b in enumerate(q)]; im.save(os.path.join(P, "werbung_breit.png")); titel().save(os.path.join(P, "automaten_titel.png"))
