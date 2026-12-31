"""Zeitplan des Trailers in Sekunden: Musik, Schnitt und Ton richten sich alle hiernach"""
A0, A_TAKT = 1.2, 60 / 66            # Spieldose; die letzten vier Schlaege wird die Feder langsamer
AUFZIEHEN = A0 + 12 * A_TAKT + 4 * 1.22          # Funke dreht den Schluessel
B0 = AUFZIEHEN + 3.6; T = 60 / 112               # Aufbruch
C1 = B0 + 16 * T; C2 = C1 + 16 * T; C3 = C2 + 16 * T          # Suesses Paradies, Zirkus, Bin-Bin-Insel
R0 = C3 + 16 * T; D0 = R0 + 4 * T; TD = 60 / 132              # Anlauf, dann der Sturm
STILLE = D0 + 32 * TD; E1 = STILLE + 1.5; TE1 = 60 / 72; E2 = E1 + 8 * TE1; TE = 60 / 88      # Ruhe, Lampe an, Schluss
SCHLUSS = E2 + 24 * TE; ENDE = SCHLUSS + 6.6
if __name__ == "__main__": print({k: round(v, 3) for k, v in globals().items() if isinstance(v, float)})
