class_name Reifenlauf
extends Node3D
## Sechs Reifen ueber dem Wasser, der Reihe nach hindurchspringen. Mit dem ersten laeuft die Zeit
@export var bojen: Array[Vector3] = []    ## x, z, Grad um y
@export var zeit := 21.0
const HOCH := [2.3, 2.7, 3.1, 2.7, 3.5, 3.9]
const R := 1.72
var dran := 0
var rest := 0.0
var laeuft_ := false
var _b: Array[Node3D] = []
var _l: Array[MeshInstance3D] = []
var _t := 0.0
var _alt := Vector3.ZERO
func _ready() -> void:
	var tm := TorusMesh.new(); tm.inner_radius = 1.34; tm.outer_radius = 1.47; tm.rings = 48; tm.ring_segments = 8
	for i in bojen.size():
		var n := Ent.glb("reifenboje%d" % (i + 1)); add_child(n); n.position = Vector3(bojen[i].x, 0, bojen[i].y); n.rotation.y = deg_to_rad(bojen[i].z); _b.append(n)
		var m := MeshInstance3D.new(); m.mesh = tm; m.material_override = load("res://assets/materials/neon_tuerkis.tres"); m.rotation.x = PI / 2; m.position.y = HOCH[i]; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(m); _l.append(m)
	add_to_group("laeuft"); _zeig()
func laeuft() -> bool: return laeuft_
func mitte(i: int) -> Vector3: return _b[i].global_transform * Vector3(0, HOCH[i], 0)
func _zeig() -> void: for i in _l.size(): _l[i].visible = i == dran
func _physics_process(dt: float) -> void:
	_t += dt; var p := Game.player; if p == null: return
	for i in _b.size(): _b[i].position.y = 0.05 * sin(_t * 1.3 + i * 1.9); _b[i].rotation.z = 0.018 * sin(_t * 1.1 + i * 2.3); _b[i].rotation.x = 0.015 * sin(_t * 0.9 + i)
	_l[dran].scale = Vector3.ONE * (1.0 + 0.05 * sin(_t * 5.0)); var m := p.schwimm.mitte()
	if laeuft_:
		var v := rest; rest -= dt; if fmod(v, 1.0 if rest > 5.0 else 0.5) < dt: Sfx.play("tick", -9 if rest > 5.0 else -5, 0.0, 1.0 if rest > 5.0 else 1.25)
		if rest <= 0.0 or p._dead or m.distance_to(mitte(dran)) > 75.0: _aus(rest <= 0.0); _alt = m; return
	var q := _b[dran].global_transform.affine_inverse(); var a := q * _alt; var b := q * m; _alt = m
	if p._dead or a.distance_to(b) > 3.0 or signf(a.z) == signf(b.z) or not Game.state == Game.State.PLAY: return
	var k := a.z / (a.z - b.z); var o := a.lerp(b, k); if Vector2(o.x, o.y - HOCH[dran]).length() > R: return
	Sfx.play("whoosh", -3); Sfx.play("coin", -2, 0.0, 0.72 + dran * 0.08); Game.buzz(25, 0.5); Fx.ring(mitte(dran), 2.2, 0.45, Color(0.5, 0.95, 1.0)); Fx.burst("splash", mitte(dran), 0.7)
	if dran == 0: laeuft_ = true; rest = zeit; Game.hud.uhr(zeit); Sfx.play("pfeif", -6)
	dran += 1; Game.hud.zaehler(dran, _b.size())
	if dran < _b.size(): _zeig(); return
	laeuft_ = false; dran = 0; _zeig(); Game.hud.uhr(0.0); Sfx.play("bereit"); Fx.burst("konfetti", m, 1.8); if not Game.geloest("reifen"): Game.level.fertig("reifen")
func _aus(spaet: bool) -> void: laeuft_ = false; var n := dran; dran = 0; _zeig(); Game.hud.uhr(0.0); Sfx.play("daneben", -4); if spaet: Game.level.merk_text("reifen_spaet", n, _b.size())
