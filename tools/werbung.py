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
if __name__ == "__main__":
    q = alle(); print(len(q)); im = Image.new("RGB", (8 * 256, 4 * 256)); [im.paste(b.i.resize((256, 256), 0), (i % 8 * 256, i // 8 * 256)) for i, b in enumerate(q)]; im.save(os.path.join(R, "assets", "ui", "werbung.png"))
