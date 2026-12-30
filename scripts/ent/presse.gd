class_name Presse
extends AnimatableBody3D
## Schrottpresse: saust herunter, geht langsam wieder hoch. Angehalten kann man in Ruhe darunter durch.
@export var hub := 3.5
@export var takt := 2.1
@export var phase := 0.0
var sb: Standbild
var _o := Vector3.ZERO
var _t := 0.0
var _war := 1.0
func _ready() -> void:
	collision_layer = 1; sync_to_physics = true; add_child(Ent.glb("presse")); Ent.box(self, Vector3(3.6, 1.8, 3.6), Vector3(0, 0.9, 0)); Ent.box(self, Vector3(1.4, 7.0, 1.4), Vector3(0, 5.0, 0)); add_to_group("glatt"); _o = position; _t = phase * takt
	sb = Standbild.an(self, Vector3(0, 0.6, 1.9), 2.6)
	var r := Ent.glb("presse_rahmen"); r.top_level = true; add_child(r); r.global_transform = global_transform; r.position.y = _o.y
## 1 = oben, 0 = unten
func _k() -> float: var t := fmod(_t, takt) / takt; return 1.0 - smoothstep(0.0, 1.0, t / 0.07) if t < 0.07 else (0.0 if t < 0.34 else smoothstep(0.34, 0.80, t))
func _physics_process(dt: float) -> void:
	_t += sb.dt(dt); var k := _k(); position.y = _o.y + hub * k; var p := Game.player; if p == null: return
	var l := p.global_position - Vector3(global_position.x, _o.y, global_position.z); l = l.rotated(Vector3.UP, -rotation.y); if l.length() < 24.0 and _war > 0.0 and k <= 0.0: Sfx.at("presse", global_position, -3, 0.08); Fx.burst("land", Vector3(global_position.x, _o.y, global_position.z), 1.3); if l.length() < 9.0: Game.cam.shake(0.25)
	if not sb.steht and k < _war and absf(l.x) < 2.0 and absf(l.z) < 2.0 and l.y > -0.6 and l.y < hub * k + 0.2 and hub * k < 1.35 + l.y and Game.state == Game.State.PLAY and not p._dead:
		p.inv = 0.0; p.global_position = Vector3(global_position.x, _o.y + 0.1, global_position.z) + Vector3(l.x * 0.5, 0, 2.7).rotated(Vector3.UP, rotation.y); p.hurt(Vector3(global_position.x, _o.y, global_position.z), 7.0); p._squash = -0.5
	_war = k
