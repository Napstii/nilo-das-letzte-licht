extends Node
## Sucht in einer Welt die Plaetze fuer die 100 roten Muenzen. Erst wird abgetastet, wo Nilo mit einfachen Spruengen wirklich hinkommt, dann werden dort kleine
## Anordnungen gesucht: Reihen auf Daechern, Ringe um Baeume und Pfosten, Sprungboegen ueber Luecken, Tuermchen und einzelne in Winkeln.
## Aufruf: godot --headless --path . res://tools/rote.tscn -- welt ziel.json
const F := 0.5
const SOLL := 100
var l: Welt
var raum: PhysicsDirectSpaceState3D
var x0 := 0.0
var z0 := 0.0
var w := 0
var d := 0
var lagen := {}                 ## Zelle -> [Hoehen]
var da := {}                    ## Vector3i(i, j, lage) -> true: dort kommt er hin
var beweglich: Array[RID] = []
var kein_stand := {}            ## Koerper, auf denen nichts liegen darf (gehen kaputt, drehen sich, sind unsichtbar)
var meiden: Array[Vector3] = []
var kampf: Array[Vector3] = []
var rng := RandomNumberGenerator.new()
var gruppen: Array = []
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var name_ := a[0]; rng.seed = hash(name_) + 5; Game.no_save = true; Game.world = name_; Game.entry = "test"; Game.intro_done = true; for q in ["feder", "bruecke", "firewall", "fernrohr", "zehn"]: Game.flags[q] = true
	l = (load(Game.WELTEN[name_].scene) as PackedScene).instantiate(); add_child(l); for i in 30: await get_tree().physics_frame
	raum = l.get_world_3d().direct_space_state; x0 = l.boden.x0; z0 = l.boden.z0; w = int(l.boden.w * l.boden.cell / F); d = int(l.boden.d * l.boden.cell / F); var stumm := {}
	for n: CollisionObject3D in l.find_children("*", "CollisionObject3D", true, false):
		if n is Area3D or n.collision_layer & 1 == 0: continue
		var q: Node = n; var s := ""
		while q != l: if q.get_script(): s = (q.get_script() as Script).resource_path.get_file().get_basename(); break
		else: q = q.get_parent()
		if not n is StaticBody3D or n is AnimatableBody3D: beweglich.append(n.get_rid()); meiden.append(n.global_position); continue
		if s in ["lantern", "sign", "mira_da", "volk", "laden", "crate", "murmel", "sammel", "zielscheibe", "schalter", "spring", "kanone"]: meiden.append(n.global_position)
		var bild := n.get_parent() != l and not n.get_parent().find_children("*", "MeshInstance3D", true, false).is_empty() or n.get_parent() is MeshInstance3D or not n.find_children("*", "MeshInstance3D", true, false).is_empty()
		if s != "" or not bild or n.is_in_group("fluechtig"): kein_stand[n.get_instance_id()] = true; stumm[(s if s != "" else String(n.name))] = true
	for n: Node3D in l.find_children("*", "Area3D", true, false): if not n is Coin and not n is RoteMuenze: meiden.append(n.global_position)
	for n: Node3D in l.find_children("*", "Node3D", true, false): if n is Arena: meiden.append(n.global_position)
	for n: Node3D in get_tree().get_nodes_in_group("hittable"): meiden.append(n.global_position)
	for n: Node3D in l.find_children("*", "CharacterBody3D", true, false): if n is Grossbeisser or n is Kasimir or n is Kopirr or n is Daunela: kampf.append(n.global_position)
	print("kein Stand: ", stumm.keys()); _tasten(); _fluten(); var n_ := 0
	print(name_, " Zellen ", lagen.size(), " erreichbar ", da.size()); _suche()
	var aus := []; for g: Dictionary in gruppen: n_ += g.p.size(); aus.append({"art": g.art, "p": g.p.map(func(v: Vector3) -> Array: return [snappedf(v.x, 0.01), snappedf(v.y, 0.01), snappedf(v.z, 0.01)])})
	FileAccess.open(a[1], FileAccess.WRITE).store_string(JSON.stringify(aus)); print("ROT ", name_, " ", n_, " in ", gruppen.size(), " Gruppen ", gruppen.map(func(g: Dictionary) -> String: return "%s%d" % [g.art, g.p.size()])); get_tree().quit()
func ort(i: int, j: int) -> Vector2: return Vector2(x0 + (i + 0.5) * F, z0 + (j + 0.5) * F)
func strahl(a: Vector3, b: Vector3) -> Dictionary: var s := PhysicsRayQueryParameters3D.create(a, b, 1, beweglich); return raum.intersect_ray(s)
## Alle Flaechen uebereinander, auf denen man stehen kann
func _tasten() -> void:
	var kap := CapsuleShape3D.new(); kap.radius = 0.24; kap.height = 1.05; var s := PhysicsShapeQueryParameters3D.new(); s.shape = kap; s.collision_mask = 1; s.exclude = beweglich
	for j in d: for i in w:
		var o := ort(i, j); var y := 150.0; var r: Array[float] = []
		for k in 14:
			var t := strahl(Vector3(o.x, y, o.y), Vector3(o.x, -8.0, o.y)); if t.is_empty(): break
			y = t.position.y - 0.06; if t.normal.y < 0.80 or kein_stand.has(t.collider_id) or t.position.y < l.tief(t.position) + 0.75: continue
			s.transform = Transform3D(Basis(), t.position + Vector3.UP * 0.80); if raum.intersect_shape(s, 1).is_empty(): r.append(t.position.y)
		if not r.is_empty(): lagen[Vector2i(i, j)] = r
func naechste(p: Vector3, hoch := 1.2) -> Vector3i:
	var c := Vector2i(floori((p.x - x0) / F), floori((p.z - z0) / F))
	for dj in [0, 1, -1]: for di in [0, 1, -1]:
		var q: Vector2i = c + Vector2i(di, dj); if lagen.has(q): for k in (lagen[q] as Array).size(): if absf(lagen[q][k] - p.y) < hoch: return Vector3i(q.x, q.y, k)
	return Vector3i(-1, -1, -1)
func _fluten() -> void:
	var offen: Array[Vector3i] = []; var saat: Array[Vector3] = [l.start]
	for q: Checkpoint in l.laternen(): saat.append(q.platz())
	for b: Licht in l.lichter(): if b.quelle == "": saat.append(b.global_position + Vector3.DOWN * 1.2)
	if l.has_meta("wege"): for k: String in l.get_meta("wege"): for q: Array in l.get_meta("wege")[k]: saat.append(Vector3(q[0], q[1], q[2]))
	for p in saat: var n := naechste(p); if n.x >= 0 and not da.has(n): da[n] = true; offen.append(n)
	var weit: Array[Vector2i] = []; for r in [3, 5, 8]: for q in 16: var v := Vector2i((Vector2.from_angle(TAU * q / 16) * r).round()); if not v in weit: weit.append(v)
	while not offen.is_empty():
		var c: Vector3i = offen.pop_back(); var y: float = lagen[Vector2i(c.x, c.y)][c.z]; var rand := false
		for q: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n := Vector2i(c.x, c.y) + q; var gut := false; if lagen.has(n): for k in (lagen[n] as Array).size(): if absf(lagen[n][k] - y) < 0.42: gut = true; _dazu(Vector3i(n.x, n.y, k), offen)
			if not gut: rand = true
		if not rand: continue
		var von := Vector3(ort(c.x, c.y).x, y, ort(c.x, c.y).y)
		for q in weit:
			var n := Vector2i(c.x, c.y) + q; if not lagen.has(n): continue
			for k in (lagen[n] as Array).size():
				var z := Vector3i(n.x, n.y, k); if da.has(z): continue
				var yy: float = lagen[n][k]; var h := yy - y; var e := q.length() * F; if h > (1.9 if e < 2.0 else (1.5 if e < 3.0 else 0.9)) or h < -9.0: continue
				var nach := Vector3(ort(n.x, n.y).x, yy, ort(n.x, n.y).y); var o := maxf(y, yy) + 1.0; if strahl(Vector3(von.x, o, von.z), Vector3(nach.x, o, nach.z)).is_empty() and strahl(Vector3(nach.x, o, nach.z), Vector3(von.x, o, von.z)).is_empty() and strahl(von + Vector3.UP * 0.5, Vector3(von.x, o + 0.5, von.z)).is_empty() and strahl(Vector3(nach.x, o, nach.z), nach + Vector3.UP * 0.3).is_empty(): _dazu(z, offen)
func _dazu(z: Vector3i, offen: Array[Vector3i]) -> void: if not da.has(z): da[z] = true; offen.append(z)

## Hoehe unter p, wenn man dort stehen kann, sonst -99
func stand(x: float, z: float, y: float, sp := 0.9) -> float:
	var c := Vector2i(floori((x - x0) / F), floori((z - z0) / F)); if lagen.has(c): for k in (lagen[c] as Array).size(): if da.has(Vector3i(c.x, c.y, k)) and absf(lagen[c][k] - y) < sp: return lagen[c][k]
	return -99.0
var _kugel := SphereShape3D.new()
func frei(p: Vector3, r := 0.42) -> bool:
	_kugel.radius = r; var s := PhysicsShapeQueryParameters3D.new(); s.shape = _kugel; s.collision_mask = 1; s.transform = Transform3D(Basis(), p); if not raum.intersect_shape(s, 1).is_empty(): return false
	if l.welt == "traum" and p.y > 43.0 and p.z < -100.0: return false                 # auf den Baldachin kommt man nur mit allen Aufsaetzen
	if l.welt == "cyber" and p.y > 52.0: return false                # ganz oben wohnt Kopirr
	if p.y < l.tief(p) + 0.9 or l.welt == "suess" and p.y < 19.4 and p.y > 12.0 and Vector2(p.x + 80.0, p.z + 64.0).length() < 9.0: return false      # im Krater steht heisser Kakao
	for q: Node3D in get_tree().get_nodes_in_group("muenzen_alt"): if q.global_position.distance_to(p) < 1.4: return false
	for q in kampf: if absf(q.y - p.y) < 12.0 and Vector2(q.x - p.x, q.z - p.z).length() < (40.0 if l.welt == "zirkus" else 17.0): return false      # nicht dort, wo gegen einen Boss gekaempft wird
	for q in meiden: if absf(q.y - p.y) < 5.0 and Vector2(q.x - p.x, q.z - p.z).length() < 2.3: return false
	return true
func genau(x: float, z: float, y: float) -> float: var t := strahl(Vector3(x, y + 0.7, z), Vector3(x, y - 0.8, z)); return t.position.y if t and t.normal.y > 0.75 else -99.0
func auf(x: float, z: float, y: float, h := 0.8) -> Vector3:
	for v: Vector2 in [Vector2(0.45, 0), Vector2(-0.45, 0), Vector2(0, 0.45), Vector2(0, -0.45)]: if genau(x + v.x, z + v.y, y) < -50.0: return Vector3.INF      # nicht halb ueber der Kante
	# Muenze ueber dem Boden an dieser Stelle, Vector3.INF wenn es nicht geht
	if stand(x, z, y) < -50.0: return Vector3.INF
	var g := genau(x, z, y); if g < -50.0: return Vector3.INF
	var p := Vector3(x, g + h, z); return p if frei(p) else Vector3.INF
## Steckt der Punkt in einem hohlen Koerper (Torte, Fels)? Von innen sieht man durch die Waende hinaus, von aussen trifft man sie
func _innen(p: Vector3) -> bool:
	var n := 0; var z := 0
	for q in 12: for h: float in [0.0, 0.5, 1.4]:
		var o := p + Vector3(sin(TAU * q / 12), h, cos(TAU * q / 12)).normalized() * 45.0; z += 1; if strahl(p, o).is_empty() and not strahl(o, p).is_empty(): n += 1
	return n * 4 > z
## Aus mindestens vier Richtungen muss man die ganze Gruppe sehen koennen, sonst sucht man sie vergeblich
func _zu_sehen(p: Array) -> bool:
	var m := Vector3.ZERO; for q: Vector3 in p: m += q / p.size()
	var n := 0
	for q in 24: for h: float in [1.8, 3.4]:
		var o := m + Vector3(sin(TAU * q / 24) * 5.6, h, cos(TAU * q / 24) * 5.6); if not strahl(m, o + (o - m) * 0.12).is_empty() or not strahl(o, m).is_empty(): continue
		if p.all(func(e: Vector3) -> bool: return strahl(e, o).is_empty() and strahl(o, e).is_empty()): n += 1
	return n >= 4
func _suche() -> void:
	for n in l.find_children("*", "", true, false): if n is Coin: n.add_to_group("muenzen_alt")
	var alle: Array[Vector3] = []; var wert: Array[float] = []; var arten: Array[String] = []; var pp: Array = []; var k_ := da.keys(); k_.sort()
	for i in range(k_.size() - 1, 0, -1): var j := rng.randi_range(0, i); var t: Variant = k_[i]; k_[i] = k_[j]; k_[j] = t
	var schritt := maxi(1, k_.size() / 9000)
	for i in range(0, k_.size(), schritt):
		var c: Vector3i = k_[i]; var o := ort(c.x, c.y); var y: float = lagen[Vector2i(c.x, c.y)][c.z]; var grund_ := l.boden.hoehe(o.x, o.y); var hoch := clampf(y - grund_, 0.0, 14.0) if grund_ > -50.0 else 3.0
		var eng := 0; for q in 12: var v := Vector2.from_angle(TAU * q / 12) * 4.5; if strahl(Vector3(o.x, y + 0.9, o.y), Vector3(o.x + v.x, y + 0.9, o.y + v.y)): eng += 1
		for v: Dictionary in [_reihe(o, y), _ring(o, y), _bogen(o, y), _turm(o, y, hoch), _winkel(o, y, eng)]:
			if v.is_empty(): continue
			var s := 0.0
			match v.art:
				"reihe": s = 2.0 + minf(hoch, 8.0) * 0.55 + v.gut
				"ring": s = 4.2 + v.gut
				"bogen": s = 5.0 + v.gut
				"turm": s = 1.6 + minf(hoch, 6.0) * 0.3
				"winkel": s = 1.0 + eng * 0.55
			alle.append(v.p[0]); wert.append(s + rng.randf() * 1.6); arten.append(v.art); pp.append(v.p)
	print("Vorschlaege ", alle.size(), " ", ["reihe", "ring", "bogen", "turm", "winkel"].map(func(a: String) -> int: return arten.count(a)))
	var zahl := 0; var je := {}; var anteil := {"reihe": 7, "ring": 5, "bogen": 6, "turm": 4, "winkel": 7}; var abstand := 26.0
	while zahl < SOLL and abstand > 4.0:
		var best := -1; var bw := 0.0
		for i in alle.size():
			if wert[i] < -50.0: continue
			var a_: String = arten[i]; var n: int = (pp[i] as Array).size(); if zahl + n > SOLL or zahl + n in [SOLL - 1, SOLL - 2]: continue
			var nah := 999.0; for g: Dictionary in gruppen: nah = minf(nah, (g.p[0] as Vector3).distance_to(alle[i])); if nah < abstand: break
			if nah < abstand: continue
			var s: float = wert[i] * (1.0 - 0.75 * float(je.get(a_, 0)) / anteil[a_]) + minf(nah, 40.0) * 0.03; if s > bw: bw = s; best = i
		if best < 0: abstand *= 0.86; continue
		var gut := true; for q: Vector3 in pp[best]: for g: Dictionary in gruppen: for e: Vector3 in g.p: if q.distance_to(e) < 2.2: gut = false
		wert[best] = -99.0; if not gut or not _zu_sehen(pp[best]) or _innen(pp[best][0]) or _innen(pp[best][-1]): continue
		gruppen.append({"art": arten[best], "p": pp[best]}); zahl += pp[best].size(); je[arten[best]] = int(je.get(arten[best], 0)) + 1
	print("letzter Abstand ", abstand)
## 3 bis 5 in einer Reihe, mittig auf der Flaeche und entlang ihrer laengsten Seite
func _reihe(o: Vector2, y: float) -> Dictionary:
	var best := 0.0; var br := Vector2.RIGHT; var lang := []
	for q in 8:
		var r := Vector2.from_angle(PI * q / 8); var e := [0.0, 0.0]
		for s in 2:
			var h := y
			for k in range(1, 9): var p := o + r * (k * F * (1 if s == 0 else -1)); var b := stand(p.x, p.y, h, 0.4); if b < -50.0: break
			else: h = b; e[s] = k * F
		lang.append(e); if e[0] + e[1] > best: best = e[0] + e[1]; br = r
	if best < 2.4: return {}
	var qu: Array = lang[(lang.find(lang.filter(func(e: Array) -> bool: return e[0] + e[1] == best)[0]) + 4) % 8]; var la: Array = lang.filter(func(e: Array) -> bool: return e[0] + e[1] == best)[0]
	var schief := absf(qu[0] - qu[1]) + absf(la[0] - la[1]); if schief > 1.1: return {}
	var n := 5 if best > 6.4 else (4 if best > 4.4 else 3); var ab := minf(1.45, best / n); var p := []; var h := y
	for i in n: var u := o + br * ((i - (n - 1) / 2.0) * ab); var m := auf(u.x, u.y, h); if m == Vector3.INF: return {}
	else: p.append(m); h = m.y - 0.8
	return {"art": "reihe", "p": p, "gut": (1.6 if best < 7.5 else 0.0) - schief * 0.5}
## Ring um etwas Schmales, um das man herumlaufen kann
func _ring(o: Vector2, y: float) -> Dictionary:
	var t := {}; for q in 8: var v := Vector2.from_angle(TAU * q / 8); t = strahl(Vector3(o.x, y + 0.9, o.y), Vector3(o.x + v.x * 3.0, y + 0.9, o.y + v.y * 3.0)); if t: break
	if t.is_empty(): return {}
	var hin := Vector2(t.position.x, t.position.z); var n_ := -Vector2(t.normal.x, t.normal.z).normalized(); var g := strahl(Vector3(hin.x + n_.x * 4.0, y + 0.9, hin.y + n_.y * 4.0), t.position + Vector3(n_.x, 0, n_.y) * 0.05); if g.is_empty(): return {}
	var ruck := Vector2(g.position.x, g.position.z); var dick := hin.distance_to(ruck); if dick > 3.4 or g.collider_id != t.collider_id: return {}
	var m := (hin + ruck) / 2; var r := dick / 2 + 1.15; var n := 5 if r < 1.7 else (6 if r < 2.3 else 8); var p := []
	for i in n: var u := m + Vector2.from_angle(TAU * i / n) * r; var q := auf(u.x, u.y, y); if q == Vector3.INF: return {}
	else: p.append(q)
	return {"art": "ring", "p": p, "gut": 0.6 if n < 7 else 0.0}
## Sprungbogen von hier zu einer anderen Flaeche: ueber eine Luecke oder auf etwas Hoeheres
func _bogen(o: Vector2, y: float) -> Dictionary:
	for v_ in 4:
		var r := Vector2.from_angle(rng.randf() * TAU); var e := rng.randf_range(2.6, 4.4); var z := o + r * e; var c := Vector2i(floori((z.x - x0) / F), floori((z.y - z0) / F)); if not lagen.has(c): continue
		for k in (lagen[c] as Array).size():
			var yy: float = lagen[c][k]; var h := yy - y; if not da.has(Vector3i(c.x, c.y, k)) or h > 1.7 or h < -0.6: continue
			var luecke := 0; for i in range(1, 6): var u := o.lerp(z, i / 6.0); if stand(u.x, u.y, lerpf(y, yy, i / 6.0), 0.9) < -50.0: luecke += 1
			if luecke < 3 and h < 1.1: continue
			if stand(o.x + r.x * -1.0, o.y + r.y * -1.0, y, 0.5) < -50.0 or stand(z.x + r.x * 0.6, z.y + r.y * 0.6, yy, 0.5) < -50.0: continue
			var gip := maxf(1.5, h + 0.9); var p := []; var gut := true; var n := 4 if e < 3.6 else 5
			for i in n: var t := (i + 0.5) / n; var q := Vector3(o.x + r.x * e * t, lerpf(y, yy, t) + 4.0 * (gip - h * 0.5) * t * (1.0 - t) + 0.75, o.y + r.y * e * t); p.append(q); if not frei(q, 0.5): gut = false; break
			if gut: return {"art": "bogen", "p": p, "gut": luecke * 0.5}
	return {}
## Drei uebereinander, die oberste erst mit Doppelsprung oder Schweben
func _turm(o: Vector2, y: float, hoch: float) -> Dictionary:
	var u := strahl(Vector3(o.x, y + 0.5, o.y), Vector3(o.x, y - 0.5, o.y)); if u and (u.collider as Node).is_in_group("glatt"): return {}      # Gleise: da faehrt ein Zug
	if hoch < 0.7: return {}                                         # nur auf Kisten, Daechern, Felsen: mitten auf der Wiese waere es bloss ein Pfahl
	for q in 8: var v := Vector2.from_angle(TAU * q / 8) * 0.75; if stand(o.x + v.x, o.y + v.y, y, 0.4) < -50.0: return {}
	var p := [auf(o.x, o.y, y), auf(o.x, o.y, y, 1.9), auf(o.x, o.y, y, 3.0)]; return {"art": "turm", "p": p} if not Vector3.INF in p and strahl(p[0], p[2] + Vector3.UP).is_empty() else {}
## Zwei oder drei dicht beisammen in einer Ecke, wo sonst niemand hinschaut
func _winkel(o: Vector2, y: float, eng: int) -> Dictionary:
	if eng < 6 or eng > 11: return {}
	var a := rng.randf() * TAU; var p := []; for i in 3: var u := o + Vector2.from_angle(a + TAU * i / 3) * 0.62; var m := auf(u.x, u.y, y); if m == Vector3.INF: return {}
	else: p.append(m)
	return {"art": "winkel", "p": p}
