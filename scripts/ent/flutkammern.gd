class_name Flutkammern
extends Node3D
## Drei Kammern im Schloss. Handraeder lassen das Wasser steigen und sinken; so hoch wie das Wasser kommt auch Nilo.
## K1: fuellen und hinauf. K2: bleibt nur kurz voll, man taucht unter einer Wand durch und ueber die naechste. L und R: zwei Schaechte, mal ist der eine voll, mal der andere.
const VOLL := 8.2
const LEER1 := 2.4
const LEER2 := 1.6
const HOCH := 15.0
const TIEF := 2.0
const ZEIT2 := 8.0
const ZEIT3 := 9.0
var k1: Trockenraum
var k2: Trockenraum
var l: Trockenraum
var r: Trockenraum
var _uhr2 := 0.0
var _uhr3 := 0.0
var _tor: AnimatableBody3D
var _schott: AnimatableBody3D
var _weg := 0.0
var _tick := 0
func _raum(x0: float, x1: float, z0: float, z1: float, h: float, st: float) -> Trockenraum:
	var t := Trockenraum.new(); t.halb = Vector3((x1 - x0) / 2, h, (z1 - z0) / 2); t.stand = st; t.position = Vector3((x0 + x1) / 2, 0, (z0 + z1) / 2); add_child(t); return t
func _rad(x: float, y: float, z: float, f: Callable) -> void: var v := Ventil.new(); v.position = Vector3(x, y, z); v.rotation.y = atan2(-x + 4.0, 1.0) * 0.3; add_child(v); v.gedreht.connect(f)
func _tuer(p: Vector3) -> AnimatableBody3D: var b := AnimatableBody3D.new(); b.sync_to_physics = false; b.collision_layer = 1; b.add_to_group("glatt"); b.position = p; b.set_meta("zu", p.y); add_child(b); b.add_child(Ent.glb("schott")); Ent.box(b, Vector3(2.9, 2.7, 0.3), Vector3(0, 1.35, 0)); return b
func _ready() -> void:
	k1 = _raum(-13.1, -3.7, -5.1, 4.6, 11.0, LEER1); k2 = _raum(-3.7, 12.1, -5.6, 4.1, 11.0, LEER2); l = _raum(3.7, 12.1, -14.1, -5.6, 20.0, TIEF); r = _raum(-6.6, 3.7, -14.1, -5.6, 20.0, HOCH)
	_tor = _tuer(Vector3(-8.7, -0.1, 4.5)); _schott = _tuer(Vector3(10.8, 8.5, -5.9))
	_rad(-11.6, 0, -3.4, _eins); _rad(-5.2, 8.6, 2.8, _eins)
	_rad(-2.3, 8.6, 2.8, _zwei); _rad(0.0, 0, -3.8, _zwei); _rad(4.2, 0, 2.8, _zwei); _rad(8.2, 0, -3.8, _zwei)
	_rad(9.5, 8.6, -7.7, _drei_an); _rad(5.2, 0, -12.8, _drei_an); _rad(2.6, 15.4, -11.2, _drei_um); _rad(2.4, 0, -7.4, _drei_um); _rad(-4.9, 0, -12.8, _drei_um)
func _eins() -> void: k1.soll = VOLL if k1.soll < 5.0 else LEER1; Sfx.at("flut", to_global(Vector3(-8, 3, 0)), -3)
func _zwei() -> void: k2.soll = VOLL; _uhr2 = ZEIT2 + (VOLL - k2.stand) / k2.tempo; Sfx.at("flut", to_global(Vector3(4, 3, 0)), -3); Game.hud.uhr(ZEIT2); _tick = 99
func _drei_an() -> void: _uhr3 = 0.0; l.soll = HOCH; r.soll = TIEF; Sfx.at("flut", to_global(Vector3(4, 8, -10)), -2)
func _drei_um() -> void: l.soll = TIEF; r.soll = HOCH; _uhr3 = ZEIT3 + (HOCH - r.stand) / r.tempo; Sfx.at("flut", to_global(Vector3(0, 8, -10)), -2); Game.hud.uhr(ZEIT3); _tick = 99
func drin(p: Vector3) -> bool: var q := to_local(p); return q.x > -14.0 and q.x < 13.0 and q.z > -14.8 and q.z < 5.0 and q.y > -1.0 and q.y < 21.0
func hinten(p: Vector3) -> bool: return drin(p) and to_local(p).z < -5.4
func _klapp(b: AnimatableBody3D, zu: bool, hoch: float, dt: float) -> void:
	var y: float = b.get_meta("zu") + (0.0 if zu else hoch); if absf(b.position.y - y) < 0.005: return
	if absf(b.position.y - y) > hoch - 0.05: Sfx.at("ventil", b.global_position, -3, 0.0, 0.7)
	b.position.y = move_toward(b.position.y, y, dt * 5.0)
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	_klapp(_tor, k1.stand > LEER1 + 0.15 or k1.soll > LEER1, 2.45, dt); _klapp(_schott, l.stand > VOLL or l.soll > VOLL, 2.5, dt); if Game.state != Game.State.PLAY: return
	var da := drin(p.global_position) and not p._dead; _weg = 0.0 if da else _weg + dt
	if _weg > 1.2: k1.soll = LEER1; k2.soll = LEER2; _uhr2 = 0.0; _uhr3 = 0.0                # niemand mehr da: alles zurueck auf Anfang
	if (_weg > 1.2 or not hinten(p.global_position)) and _uhr3 <= 0.0 and l.soll > TIEF: l.soll = TIEF; r.soll = HOCH
	var u := 0.0
	if _uhr2 > 0.0: _uhr2 -= dt; u = _uhr2; if _uhr2 <= 0.0: k2.soll = LEER2; Sfx.at("flut", to_global(Vector3(4, 3, 0)), -4, 0.0, 0.8)
	if _uhr3 > 0.0: _uhr3 = _uhr3 - dt if not Game.has_light("aqua", "burg1") else 0.0; u = _uhr3; if _uhr3 <= 0.0 and hinten(p.global_position) and not Game.has_light("aqua", "burg1"): l.soll = HOCH; r.soll = TIEF; Sfx.at("flut", to_global(Vector3(0, 8, -10)), -3, 0.0, 0.8)
	if _tick != 0:
		var s := ceili(u); Game.hud.uhr(minf(u, ZEIT3) if da else 0.0); if s != _tick: if s <= 5 and s > 0: Sfx.play("tick", -7 if s > 2 else -3, 0.0, 1.0 if s > 2 else 1.3)
		_tick = s
