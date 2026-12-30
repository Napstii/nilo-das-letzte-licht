class_name Ringlauf
extends Node3D
## Auf den Knopf stampfen, dann der Reihe nach durch alle Ringe, bevor die Zeit um ist
@export var gruppe := "windringe"
@export var zeit := 34.0
@export var ringe: Array[Vector3] = []       ## Welt, Mitte des Rings
@export var drehung: Array[float] = []       ## Grad um y
@export var liegend: Array[int] = []         ## diese Ringe liegen flach (von unten hindurch)
const R := 2.05
var laeuft := false
var geschafft := false
var dran := 0
var _r: Array[Node3D] = []
var _netz: Array = []
var _rest := 0.0
var _alt := 0.0
var _t := 0.0
var _k: Schalter
func _ready() -> void:
	for i in ringe.size(): var n := Node3D.new(); var g := Ent.glb("neonring"); g.rotation.x = PI / 2; n.add_child(g); n.scale = Vector3.ONE * 1.25; add_child(n); n.global_position = ringe[i]; n.rotation = Vector3(-PI / 2 if i in liegend else 0.0, deg_to_rad(drehung[i]) if i < drehung.size() else 0.0, 0); _r.append(n); _netz.append(n.find_children("*", "MeshInstance3D", true, false))
	_k = Schalter.new(); _k.model = "schalter_neon"; _k.gruppe = "-"; add_child(_k); _k.gedrueckt.connect(los); _zeig()
func _hell(i: int, k: float) -> void: for m: MeshInstance3D in _netz[i]: m.set_instance_shader_parameter("an", k)
func _zeig() -> void: for i in _r.size(): _r[i].visible = not laeuft or i >= dran; _hell(i, 1.0 if laeuft and i == dran else 0.10)
func los() -> void:
	if laeuft: return
	laeuft = true; dran = 0; _alt = 0.0; _rest = zeit; Game.hud.uhr(zeit); Game.hud.zaehler(0, _r.size()); _zeig(); Sfx.play("pfeif", -3)
func _physics_process(dt: float) -> void:
	_t += dt; if not laeuft: return
	_r[dran].scale = Vector3.ONE * (1.25 + 0.05 * sin(_t * 8.0)); var v := _rest; _rest -= dt; if fmod(v, 1.0 if _rest > 5.0 else 0.5) < dt: Sfx.play("tick", -8 if _rest > 5.0 else -4, 0.0, 1.0 if _rest > 5.0 else 1.25)
	var p := Game.player; var l := _r[dran].global_basis.orthonormalized().inverse() * (p.global_position + Vector3.UP * 0.55 - _r[dran].global_position)
	if _alt != 0.0 and signf(l.z) != signf(_alt) and absf(l.z - _alt) < 2.0 and Vector2(l.x, l.y).length() < R:
		Sfx.play("whoosh", -3); Sfx.play("coin", -2, 0.0, 0.7 + dran * 0.06); Game.buzz(25, 0.5); Fx.ring(_r[dran].global_position, 2.4, 0.4, Color(1.0, 0.5, 0.2)); dran += 1; _alt = 0.0; Game.hud.zaehler(dran, _r.size())
		if dran >= _r.size(): laeuft = false; Game.hud.uhr(0.0); Sfx.play("bereit"); Fx.burst("konfetti", p.global_position + Vector3.UP, 1.6); if not geschafft: Game.level.fertig(gruppe)
		if dran >= _r.size(): geschafft = true; dran = 0; _zeig(); _knopf(); return
		_zeig(); return
	_alt = l.z; if p.global_position.distance_to(_r[dran].global_position) > 110.0: laeuft = false; Game.hud.uhr(0.0); _zeig(); _knopf(); return      # ueber die Karte weggereist
	if _rest > 0.0: return
	laeuft = false; Game.hud.uhr(0.0); Sfx.play("daneben", -4); Game.level.merk_text("ringe", dran, _r.size()); _zeig(); _knopf()
func _knopf() -> void: _k.loese()
