class_name Kloetzchenregen
extends Arena
## Kloetzchenregen: auf fallenden Kloetzen bis zur Ziellinie klettern. Volle Reihen verschwinden, und unter einem Klotz wird man platt.
const M := 2.0
const B := 8
const ZIEL := 9                         ## so viele Reihen hoch
const FORM := [[[0, 0], [1, 0], [2, 0], [3, 0]], [[0, 0], [1, 0], [0, 1], [1, 1]], [[0, 0], [1, 0], [2, 0], [1, 1]], [[0, 0], [1, 0], [1, 1], [2, 1]], [[1, 0], [2, 0], [0, 1], [1, 1]], [[0, 0], [1, 0], [2, 0], [0, 1]], [[0, 0], [1, 0], [2, 0], [2, 1]]]
var feld := {}                         ## Zelle -> StaticBody3D
var _st: AnimatableBody3D
var _teile: Array = []                 ## Zellen des fallenden Steins, bezogen auf seinen Ursprung
var _x := 0
var _y := 0.0
var _art := 0
var _ziel_y := 0
var _pause := 0.0
var _n := 0
var _linie: MeshInstance3D
var _schatten: Array[MeshInstance3D] = []
var _sb: Standbild
func ort(x: int, y: int) -> Vector3: return Vector3((x - (B - 1) * 0.5) * M, y * M + 1.0, 0)
func start_ort() -> Vector3: return to_global(Vector3(-1.0, 0.05 + _hoch(3) * M, 0))
func grenze() -> float: return 46.0
func _bau() -> void:
	wand(Vector3(B * M + 6, 1, 4), Vector3(0, -0.5, 0)); flaeche(Vector3(B * M + 0.4, 1, 2.4), Vector3(0, -0.5, 0), Color(0.2, 0.9, 1.0)); for s: float in [-1.0, 1.0]: wand(Vector3(1, 60, 4), Vector3(s * (B * M * 0.5 + 0.5), 30, 0)); wand(Vector3(B * M + 4, 60, 1), Vector3(0, 30, s * 1.35)); flaeche(Vector3(0.5, 42, 2.2), Vector3(s * (B * M * 0.5 + 0.25), 20, 0), Color(1.0, 0.2, 0.7), 0.15, 1.3, 1.0)
	flaeche(Vector3(90, 80, 0.2), Vector3(0, 22, -9), Color(0.25, 0.2, 0.9), -0.12, 0.4, 3.0); _linie = flaeche(Vector3(B * M, 0.14, 0.2), Vector3(0, ZIEL * M, -1.1), Color(0.2, 1.0, 0.4)); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(0.3, 1.8, 0.7); _linie.material_override = m
	var z := Ziffernschirm.schrift("ZIEL", 120, Color(0.3, 1.2, 0.5), "PressStart2P"); z.position = Vector3(0, ZIEL * M + 1.0, -1.2); add_child(z)
	for i in 4: var q := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(1.7, 0.08, 1.7); q.mesh = b; var sm := StandardMaterial3D.new(); sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; sm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; sm.albedo_color = Color(1.0, 0.25, 0.2, 0.8); q.material_override = sm; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(q); _schatten.append(q)
	for y in 4: lampe(Vector3(-5 + 10 * (y % 2), 4 + 8 * y, 9), Color(0.9, 0.9, 1.0), 22.0, 5.0)
func _neu() -> void:
	for b: Node in feld.values(): b.queue_free()
	feld.clear(); if is_instance_valid(_st): _st.queue_free()
	_st = null; _pause = 0.6; _n = 0; for q in _schatten: q.visible = false
	for x: int in [0, 1, 5, 6, 7]: _setze(Vector2i(x, 0), x % 7)
func _setze(c: Vector2i, art: int) -> void: var b := StaticBody3D.new(); b.collision_layer = 1; b.add_to_group("glatt"); b.add_to_group("fluechtig"); b.position = ort(c.x, c.y); add_child(b); b.add_child(Ent.glb("klotz%d" % art)); Ent.box(b, Vector3(1.98, 1.98, 2.0)); feld[c] = b
func _hoch(x: int) -> int:
	for y in range(40, 0, -1): if feld.has(Vector2i(x, y - 1)): return y
	return 0
static func drehe(f: Array, r: int) -> Array:
	var o: Array = f.map(func(q: Array) -> Vector2i: return Vector2i(q[0], q[1]))
	for i in r: o = o.map(func(q: Vector2i) -> Vector2i: return Vector2i(-q.y, q.x))
	var mx := 99; var my := 99; for q: Vector2i in o: mx = mini(mx, q.x); my = mini(my, q.y)
	return o.map(func(q: Vector2i) -> Vector2i: return q - Vector2i(mx, my))
## Wohin der naechste Stein faellt: so, dass man immer eine Stufe findet und die Reihen nur ab und zu voll werden
func waehle(hoch: Array, volle: Callable) -> Array:
	var best := -1e9; var wahl: Array = []
	for art in 7:
		if art == _art and randf() < 0.8: continue
		var bonus := randf() * 2.2
		for r in 4:
			var t := drehe(FORM[art], r); var w := 0; for q: Vector2i in t: w = maxi(w, q.x)
			for x in B - w:
				var y := 0; for q: Vector2i in t: y = maxi(y, hoch[x + q.x] - q.y)
				var h := hoch.duplicate(); for q: Vector2i in t: h[x + q.x] = maxi(h[x + q.x], y + q.y + 1)
				var stufe := 0.0; for i in B - 1: var d := absi(h[i] - h[i + 1]); stufe += maxf(0.0, d - 1.0) * (1.0 if d < 3 else 2.4)
				var loch := 0; for q: Vector2i in t: if not t.has(q + Vector2i(0, -1)): loch += maxi(0, y + q.y - hoch[x + q.x])
				var e := bonus + randf() * 0.7 - stufe * 1.7 - 0.35 * loch - 0.30 * y - (1.3 * float(volle.call(t, x, y))); if e > best: best = e; wahl = [art, t, x, y]
	return wahl
func _voll_mit(t: Array, x: int, y: int) -> int:
	var n := 0
	for r in range(y, y + 4):
		var z := 0; for i in B: if feld.has(Vector2i(i, r)) or t.has(Vector2i(i - x, r - y)): z += 1
		if z == B: n += 1
	return n
func _stein() -> void:
	var h: Array = []; for x in B: h.append(_hoch(x))
	var w := waehle(h, _voll_mit); _art = w[0]; _teile = w[1]; _x = w[2]; _ziel_y = w[3]; var top := maxi(h.max(), int(to_local(Game.player.global_position).y / M)); _y = top + 7.0; _n += 1
	_st = AnimatableBody3D.new(); _st.collision_layer = 1; _st.sync_to_physics = true; _st.add_to_group("glatt"); _st.position = ort(_x, 0) + Vector3.UP * _y * M; add_child(_st)
	for q: Vector2i in _teile: var m := Ent.glb("klotz%d" % _art); m.position = Vector3(q.x, q.y, 0) * M; _st.add_child(m); Ent.box(_st, Vector3(1.96, 1.98, 2.0), m.position)
	_sb = Standbild.an(_st, Vector3(1, 1, 0), 2.4); _sb.weit = 30.0
	for i in 4: var q: Vector2i = _teile[i]; var unten := not _teile.has(q + Vector2i(0, -1)); _schatten[i].visible = unten; _schatten[i].position = ort(_x + q.x, h[_x + q.x]) - Vector3.UP * 0.94
func tempo() -> float: return minf(7.5, 4.0 + _n * 0.10) * milde()
func _lauf(dt: float) -> void:
	var p := Game.player; var l := to_local(p.global_position); if l.y > ZIEL * M - 0.1 and p.is_on_floor(): gewonnen(); return
	if _st == null: _pause -= dt; if _pause <= 0.0: _stein()
	if _st == null: return
	_y = maxf(float(_ziel_y), _y - _sb.dt(dt) * tempo() / M); _st.position = ort(_x, 0) + Vector3.UP * _y * M
	for q in _schatten: ((q.material_override) as StandardMaterial3D).albedo_color.a = 0.45 + 0.35 * sin(Time.get_ticks_msec() * 0.012)
	if not _sb.steht:
		for q: Vector2i in _teile:
			var c := _st.position + Vector3(q.x, q.y, 0) * M; var unter := c.y - 1.0; if absf(l.x - c.x) < 1.15 and l.y + 1.15 > unter and l.y < unter - 0.2 and p.is_on_floor(): treffer(); return
	if _y <= _ziel_y: _fest()
func _fest() -> void:
	for q: Vector2i in _teile: _setze(Vector2i(_x + q.x, _ziel_y + q.y), _art)
	_st.queue_free(); _st = null; _pause = 0.35; for q in _schatten: q.visible = false
	Sfx.play("kiste", -7, 0.05, 1.3); Game.cam.shake(0.10); var voll: Array = []; for y in 24: if range(B).all(func(x: int) -> bool: return feld.has(Vector2i(x, y))): voll.append(y)
	if voll.is_empty(): return
	Sfx.play("spiel_reihe"); _pause = 0.9
	for y: int in voll: for x in B: var c := Vector2i(x, y); Fx.burst("pixel", to_global(ort(x, y)), 0.7); (feld[c] as Node).queue_free(); feld.erase(c)
	voll.reverse()
	for y: int in voll: for yy in range(y + 1, 30): for x in B: var c := Vector2i(x, yy); if feld.has(c): var b: StaticBody3D = feld[c]; feld.erase(c); feld[c + Vector2i(0, -1)] = b; b.position = ort(x, yy - 1)
func _nach_treffer() -> void:
	if is_instance_valid(_st): _st.queue_free()
	_st = null; _pause = 1.2; for q in _schatten: q.visible = false
func _kamera(dt: float) -> void: var y := clampf(to_local(Game.player.global_position).y + 3.4, 7.0, 40.0); var z := to_global(Vector3(0, y, 0)); kam_z = z if dt >= 1.0 or kam_z == Vector3.ZERO else kam_z.lerp(z, 1.0 - exp(-dt * 4.0)); kam_o = kam_z + Vector3(0, 2.2, 23.0); kam_fov = 46.0
func _aufraeumen() -> void: _neu()
