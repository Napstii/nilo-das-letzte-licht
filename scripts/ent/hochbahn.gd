class_name Hochbahn
extends Node3D
## Zug auf einem Rundkurs. ecken = Eckpunkte des Gleises (Oberkante Schiene), an halt bleibt er kurz stehen.
@export var ecken: Array[Vector3] = []
@export var radius := 6.0
@export var tempo := 9.0
@export var halt := 0.0                ## Strecke in Metern, an der er haelt
@export var pause := 6.0
@export var wagen := 3
var sb: Standbild
var _p := PackedVector3Array()         ## Punkte alle halben Meter
var _w: Array[AnimatableBody3D] = []
var _s := 0.0
var _v := 0.0
var _steht := 0.0
const LANG := 10.2
## Punkte des Kurses mit runden Ecken, gleichmaessig verteilt
static func kurs(e: Array, r: float) -> PackedVector3Array:
	var roh := PackedVector3Array(); var n := e.size()
	for i in n:
		var a: Vector3 = e[(i + n - 1) % n]; var b: Vector3 = e[i]; var c: Vector3 = e[(i + 1) % n]; var u := (a - b).normalized(); var w := (c - b).normalized(); var m := b + (u + w) * r
		for k in 13: var q := float(k) / 12.0 * PI / 2; roh.append(m - u * r * sin(q) - w * r * cos(q))
	var o := PackedVector3Array(); var rest := 0.0; n = roh.size()
	for i in n:
		var a := roh[i]; var b := roh[(i + 1) % n]; var l := a.distance_to(b); var s := rest
		while s < l: o.append(a.lerp(b, s / l)); s += 0.5
		rest = s - l
	return o
func lang() -> float: return _p.size() * 0.5
func ort(s: float) -> Vector3: var k := fposmod(s, lang()) / 0.5; var i := int(k); return _p[i % _p.size()].lerp(_p[(i + 1) % _p.size()], k - i)
func _ready() -> void:
	_p = kurs(ecken, radius); _s = halt - 40.0
	for i in wagen + 1:
		var b := AnimatableBody3D.new(); b.collision_layer = 1; b.sync_to_physics = true; b.add_to_group("glatt"); add_child(b); b.add_child(Ent.glb("bahn_kopf" if i == 0 else "bahn_wagen")); Ent.box(b, Vector3(9.3, 2.85, 2.6), Vector3(0, 1.5, 0)); _w.append(b)
	_setz()
func _setz() -> void:
	for i in _w.size(): var m := _s - i * LANG; var a := ort(m + 3.2); var b := ort(m - 3.2); var f := (a - b).normalized(); _w[i].global_transform = Transform3D(Basis(-f, Vector3.UP, (-f).cross(Vector3.UP)), (a + b) * 0.5)
func wagen_ort(i: int) -> Vector3: return _w[i].global_position
func _physics_process(dt: float) -> void:
	var l := lang(); if _steht > 0.0: _steht -= dt; if _steht <= 0.0: Sfx.at("pfeif", _w[0].global_position, -4, 0.0, 1.2)
	if _steht > 0.0: return
	var bis := fposmod(halt - _s, l); var ziel := tempo; if bis < 14.0: ziel = clampf(bis * 0.75, 0.6, tempo)
	_v = move_toward(_v, ziel, dt * 4.0); _s += _v * dt; if bis < 0.08 or (bis > l - 0.5 and _v < 1.2): _s = _s + 0.6; _v = 0.0; _steht = pause; Sfx.at("tuer", _w[0].global_position, -6)
	_setz(); if _v > 2.0: _erwischt(Game.player)
## Auf den Schienen darf man laufen. Nur wer vorne vor den Zug geraet, wird getroffen und fliegt zur Seite hinunter
func _erwischt(p: Nilo) -> void:
	if p == null or p._dead or Game.state != Game.State.PLAY: return
	var w := _w[0].global_transform; var d := w.affine_inverse() * p.global_position; if d.x > -4.4 or d.x < -4.9 - _v * 0.06 or absf(d.z) > 1.75 or d.y < -0.8 or d.y > 2.5: return
	var quer := w.basis.z * (signf(d.z) if absf(d.z) > 0.1 else 1.0); if p.inv > 0.0 and p.st == Nilo.S.HURT: return
	p.hurt(p.global_position - quer, 12.0); p.velocity = quer * 12.5 - w.basis.x * minf(_v, 6.0) + Vector3.UP * 7.0; p.st = Nilo.S.HURT; p._t = 0.0; Sfx.at("slam", p.global_position, -3); Sfx.at("pfeif", w.origin, -5, 0.0, 1.2)
