extends Node
## Dasselbe wie tools/rote.gd, aber fuer das Aquarialand, wo man schwimmt: Das Wasser wird in Wuerfel geteilt, von den Laternen aus geflutet, und dann werden
## Anordnungen gesucht, die zum Schwimmen passen: Reihen durch Oeffnungen, Spiralen um Staengel und Pfosten, Bahnen ueber Kanten, Verstecke in Nischen, Reihen auf der Futterinsel.
## Aufruf: godot --headless --path . res://tools/rote_aqua.tscn -- aqua ziel.json
const F := 1.0
const SOLL := 100
const X0 := -99.0
const Y0 := -12.0
const Z0 := -136.0
const W := 198
const H := 51
const D := 214
## So weit weg von Dingen, die sich bewegen, stechen, ziehen oder ein Spiel sind
const ABSTAND := {"seeigel": 3.0, "muraene": 5.0, "qualle": 4.0, "kugelfisch": 5.0, "zwickkrabbe": 4.5, "laternenfisch": 3.0, "ventil": 2.5, "rennen": 7.0, "wasserball": 12.0, "billard": 7.0, "glockenspiel": 6.0, "reifenlauf": 7.0, "hauklotz": 9.0, "zahnradpaar": 7.0, "filterrad": 8.0, "schrubb": 7.0, "flutkammern": 7.0, "heissroehren": 6.0, "angelhaken": 5.0, "rutsche": 5.0, "gegenstrom": 5.0, "rohrpost": 5.0, "wartung": 5.0, "perle": 2.2, "muschel": 2.5, "licht": 2.5, "coin": 1.4, "lantern": 2.5, "volk": 2.5, "tarnkrake": 3.0, "laden": 4.0, "schatztruhe": 4.0, "bullauge": 3.0, "schwammgang": 3.0, "welsritt": 6.0, "griffring": 2.5, "pose": 4.0, "leine": 2.0, "haengeding": 4.0, "wasserkugel": 4.5, "abreise": 4.0, "anemone": 2.2, "blasen": 2.0}
var l: Aqua
var raum: PhysicsDirectSpaceState3D
var beweglich: Array[RID] = []
var frei_: PackedByteArray = []
var da: PackedByteArray = []
var meiden: Array = []              ## [Ort, Abstand]
var stroeme: Array[Stroemung] = []
var rng := RandomNumberGenerator.new()
var gruppen: Array = []
var _kugel := SphereShape3D.new()
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); rng.seed = 77; Game.no_save = true; Game.world = "aqua"; Game.entry = "test"; Game.intro_done = true
	l = (load(Game.WELTEN.aqua.scene) as PackedScene).instantiate(); add_child(l); for i in 30: await get_tree().physics_frame
	raum = l.get_world_3d().direct_space_state
	for n: CollisionObject3D in l.find_children("*", "CollisionObject3D", true, false):
		if n is Area3D or n.collision_layer & 1 == 0: continue
		if not n is StaticBody3D or n is AnimatableBody3D: beweglich.append(n.get_rid()); if n != l.player: meiden.append([n.global_position, 4.0])
	for n: Node in l.find_children("*", "", true, false):
		if n is Stroemung: if (n as Stroemung).zieht: stroeme.append(n)
		if n is Node3D and n.get_script(): var s := (n.get_script() as Script).resource_path.get_file().get_basename(); if ABSTAND.has(s): meiden.append([(n as Node3D).global_position, ABSTAND[s]])
	_fuellen(); _fluten(); _suche(); var n_ := 0
	var aus := []; for g: Dictionary in gruppen: n_ += g.p.size(); aus.append({"art": g.art, "p": g.p.map(func(v: Vector3) -> Array: return [snappedf(v.x, 0.01), snappedf(v.y, 0.01), snappedf(v.z, 0.01)])})
	FileAccess.open(a[1], FileAccess.WRITE).store_string(JSON.stringify(aus)); print("ROT aqua ", n_, " in ", gruppen.size(), " Gruppen ", gruppen.map(func(g: Dictionary) -> String: return "%s%d" % [g.art, g.p.size()])); get_tree().quit()
func nr(i: int, j: int, k: int) -> int: return (k * H + j) * W + i if i >= 0 and j >= 0 and k >= 0 and i < W and j < H and k < D else -1
func zelle(p: Vector3) -> int: return nr(floori((p.x - X0) / F), floori((p.y - Y0) / F), floori((p.z - Z0) / F))
func mitte(n: int) -> Vector3: var i := n % W; var j := (n / W) % H; var k := n / (W * H); return Vector3(X0 + (i + 0.5) * F, Y0 + (j + 0.5) * F, Z0 + (k + 0.5) * F)
func strahl(a: Vector3, b: Vector3) -> Dictionary: return raum.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1, beweglich))
func luft(p: Vector3, r: float) -> bool:
	_kugel.radius = r; var s := PhysicsShapeQueryParameters3D.new(); s.shape = _kugel; s.collision_mask = 1; s.exclude = beweglich; s.transform = Transform3D(Basis(), p); return raum.intersect_shape(s, 1).is_empty()
func _fuellen() -> void:
	frei_.resize(W * H * D); var n_ := 0
	for n in W * H * D:
		var p := mitte(n); if p.y > Aqua.WASSER - 1.0 or not (Aqua.im_becken(p) or Aqua.im_werk(p)) or l.tauch(p) < 1.0: continue
		if luft(p, 0.52): frei_[n] = 1; n_ += 1
	print("frei ", n_)
func _fluten() -> void:
	da.resize(W * H * D); var offen: PackedInt32Array = []; var saat: Array[Vector3] = [Vector3(2, 30, 66)]; for q: Checkpoint in l.laternen(): saat.append(q.platz() + Vector3.UP * 1.5)
	for p in saat: var n := zelle(p); if n >= 0 and frei_[n] and not da[n]: da[n] = 1; offen.append(n)
	var n_ := 0; var st := [1, -1, W, -W, W * H, -W * H]
	while not offen.is_empty():
		var c := offen[offen.size() - 1]; offen.resize(offen.size() - 1); n_ += 1
		for s: int in st: var q := c + s; if q >= 0 and q < da.size() and frei_[q] and not da[q] and mitte(q).distance_to(mitte(c)) < 1.5 and strahl(mitte(c), mitte(q)).is_empty(): da[q] = 1; offen.append(q)
	print("erreichbar ", n_)
func gut(p: Vector3, r := 0.5) -> bool:
	if Aqua.im_werk(p) and p.y > 21.0: return false                 # unter der Hallendecke ist es stockfinster
	if Aqua.im_becken(p) and (absf(p.x) > 90.0 or p.z > 72.0 or p.z < -72.0) and p.y > 12.0: return false      # oben an der kahlen Scheibe sucht niemand
	var n := zelle(p); if n < 0 or not da[n] or p.y > Aqua.WASSER - 1.4 or l.tauch(p) < 1.2 or not luft(p, r): return false
	for q: Array in meiden: if (q[0] as Vector3).distance_to(p) < q[1]: return false
	for s in stroeme: if s.bei(p).d < s.radius + 1.3: return false
	return true
func wand(p: Vector3, d: Vector3, weit: float) -> float: var t := strahl(p, p + d * weit); return p.distance_to(t.position) if t else 99.0
func _zu_sehen(p: Array) -> bool:
	var m := Vector3.ZERO; for q: Vector3 in p: m += q / p.size()
	var n := 0
	for q in 16: for h: float in [-1.5, 1.8, 4.0]:
		var o := m + Vector3(sin(TAU * q / 16) * 6.0, h, cos(TAU * q / 16) * 6.0); if not strahl(m, o).is_empty() or not strahl(o, m).is_empty(): continue
		if p.all(func(e: Vector3) -> bool: return strahl(e, o).is_empty()): n += 1
	return n >= (3 if m.y < 1.0 and m.z > 40.0 else 8)               # in den Gaengen unter dem Kies ist es eng
func _suche() -> void:
	var k_: PackedInt32Array = []; for n in da.size(): if da[n]: k_.append(n)
	var pp: Array = []; var wert: PackedFloat32Array = []; var arten: Array[String] = []; var wege := ["durch", "spirale", "bahn", "winkel"]
	for i in 260000:
		var c := mitte(k_[rng.randi_range(0, k_.size() - 1)]) + Vector3(rng.randf() - 0.5, rng.randf() - 0.5, rng.randf() - 0.5) * 0.8; var nah := 99.0
		for d: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD, Vector3.DOWN, Vector3.UP]: nah = minf(nah, wand(c, d, 4.5))
		if nah > 4.5 or i > 30000 and nah > 2.6 or not gut(c): continue
		for v: Dictionary in [_durch(c), _spirale(c), _bahn(c), _winkel(c)]: if not v.is_empty(): pp.append(v.p); arten.append(v.art); wert.append({"durch": 7.0, "spirale": 6.0, "bahn": 3.6, "winkel": 4.0}[v.art] + v.gut + rng.randf() * 1.6)
	print("Vorschlaege ", pp.size(), " ", wege.map(func(a: String) -> int: return arten.count(a)))
	for q: Dictionary in _insel(): gruppen.append(q)
	var zahl := 0; for g: Dictionary in gruppen: zahl += g.p.size()
	var je := {}; var anteil := {"durch": 7, "spirale": 5, "bahn": 7, "winkel": 6}; var abstand := 34.0
	while zahl < SOLL and abstand > 5.0:
		var best := -1; var bw := 0.0
		for i in pp.size():
			if wert[i] < -50.0: continue
			var n: int = (pp[i] as Array).size(); if zahl + n > SOLL or zahl + n in [SOLL - 1, SOLL - 2]: continue
			var nah := 999.0
			for g: Dictionary in gruppen:
				nah = minf(nah, (g.p[0] as Vector3).distance_to(pp[i][0])); if nah < abstand: break
			if nah < abstand: continue
			var s: float = wert[i] * (1.0 - 0.75 * float(je.get(arten[i], 0)) / anteil[arten[i]]) + minf(nah, 40.0) * 0.03; if s > bw: bw = s; best = i
		if best < 0: abstand *= 0.86; continue
		wert[best] = -99.0; if not _zu_sehen(pp[best]): continue
		gruppen.append({"art": arten[best], "p": pp[best]}); zahl += pp[best].size(); je[arten[best]] = int(je.get(arten[best], 0)) + 1
	print("letzter Abstand ", abstand)
## Vier hintereinander mitten durch ein Fenster, ein Rohr oder einen Spalt
func _durch(c: Vector3) -> Dictionary:
	for q in 8:
		var a := PI * q / 8; var d := Vector3(sin(a), 0, cos(a)); if wand(c, d, 4.5) < 5.0 or wand(c, -d, 4.5) < 5.0: continue
		var s := d.cross(Vector3.UP); var hit := 0; var m := Vector3.ZERO; var eng := 0.0
		for w in 12: var v := s * cos(TAU * w / 12) + Vector3.UP * sin(TAU * w / 12); var e := wand(c, v, 4.2); if e < 90.0: hit += 1; m += v * e; eng = maxf(eng, e)
		if hit < 11: continue
		var o := c + m / 12.0 * 1.6; var p := []
		for i in 4: var u := o + d * ((i - 1.5) * 1.5); if not gut(u, 0.55): p = []; break
		else: p.append(u)
		if p.size() == 4: return {"art": "durch", "p": p, "gut": 2.0 if eng < 3.0 else 0.0}
	return {}
## Sechs in einer steigenden Spirale um etwas Schmales
func _spirale(c: Vector3) -> Dictionary:
	for q in 8:
		var v := Vector3(sin(TAU * q / 8), 0, cos(TAU * q / 8)); var t := strahl(c, c + v * 3.2); if t.is_empty(): continue
		var hin: Vector3 = t.position; var g := strahl(hin + v * 4.0, hin + v * 0.05); if g.is_empty() or g.collider_id != t.collider_id: continue
		var dick := hin.distance_to(g.position); if dick > 3.0: continue
		var m: Vector3 = (hin + g.position) / 2; if strahl(m + v * -4.0 + Vector3.UP * 2.6, m + Vector3.UP * 2.6 + v * 0.2).is_empty(): continue
		var r := dick / 2 + 1.25; var p := []; var a0 := rng.randf() * TAU
		for i in 6: var a := a0 + TAU * i / 6.5; var u := Vector3(m.x + sin(a) * r, c.y - 0.6 + i * 0.62, m.z + cos(a) * r); if not gut(u, 0.45): p = []; break
		else: p.append(u)
		if p.size() == 6: return {"art": "spirale", "p": p, "gut": 0.6}
	return {}
## Fuenf auf einer weichen Bahn, die dicht ueber oder neben etwas entlangfuehrt
func _bahn(c: Vector3) -> Dictionary:
	var a := rng.randf() * TAU; var dreh := rng.randf_range(-0.32, 0.32); var p := []; var o := c; var summe := 0.0; var hoch := rng.randf_range(0.5, 1.3)
	for i in 5:
		var u := o + Vector3.UP * (sin(PI * i / 4.0) * hoch); if not gut(u): return {}
		var nah := 9.0; for d: Vector3 in [Vector3.DOWN, Vector3(sin(a + PI / 2), 0, cos(a + PI / 2)), Vector3(-sin(a + PI / 2), 0, -cos(a + PI / 2)), Vector3.UP]: nah = minf(nah, wand(u, d, 5.0))
		summe += nah; p.append(u); o += Vector3(sin(a), 0, cos(a)) * 1.55; a += dreh
	if summe / 5.0 > 2.8: return {}
	for i in 4: if strahl(p[i], p[i + 1]): return {}
	return {"art": "bahn", "p": p, "gut": (0.9 if absf(dreh) > 0.12 else 0.0) + clampf((c.y - 9.0) * 0.06, 0.0, 1.2)}
## Drei dicht beisammen in einer Nische
func _winkel(c: Vector3) -> Dictionary:
	var n := 0; for q in 12: for h: float in [-0.5, 0.15, 0.8]: if wand(c, Vector3(sin(TAU * q / 12), h, cos(TAU * q / 12)).normalized(), 3.6) < 90.0: n += 1
	if n < 22 or n > 33: return {}
	var a := rng.randf() * TAU; var p := []
	for i in 3: var u := c + Vector3(sin(a + TAU * i / 3), 0, cos(a + TAU * i / 3)) * 0.62; if not gut(u, 0.42): return {}
	else: p.append(u)
	return {"art": "winkel", "p": p, "gut": (n - 22) * 0.12}
## Zwei Gruppen an Land, auf der Futterinsel
func _insel() -> Array:
	var aus: Array = []
	for versuch in 4000:
		if aus.size() >= 2: break
		var c := Vector2(rng.randf_range(-24, 24), rng.randf_range(40, 78)); var a := rng.randf() * TAU; var p := []; var h0 := 0.0
		for i in 4:
			var u := c + Vector2.from_angle(a) * (i * 1.4); var t := strahl(Vector3(u.x, 46.0, u.y), Vector3(u.x, 39.0, u.y)); if t.is_empty() or t.normal.y < 0.9 or t.position.y < 40.35 or i > 0 and absf(t.position.y - h0) > 0.35: break
			h0 = t.position.y; var o: Vector3 = t.position + Vector3.UP * 0.8; if not luft(o, 0.45) or meiden.any(func(q: Array) -> bool: return (q[0] as Vector3).distance_to(o) < maxf(2.6, q[1])): break
			p.append(o)
		if p.size() == 4 and aus.all(func(g: Dictionary) -> bool: return (g.p[0] as Vector3).distance_to(p[0]) > 14.0): aus.append({"art": "reihe", "p": p})
	return aus
