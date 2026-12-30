class_name Aufwind
extends Node3D
## Luefter, der nach oben blaest. Wer hineinspringt, wird hochgetragen und kann von oben zum naechsten schweben.
@export var gross := 6.0
@export var hoch := 9.0
@export var model := "luefter0"
@export var takt := 0.0               ## > 0: blaest so viele Sekunden, macht dann ebenso lange Pause
@export var phase := 0.0
var sb: Standbild
var _r: Node3D
var _k: MeshInstance3D
var _t := 0.0
var _v := 1.0
func _ready() -> void:
	var m := Ent.glb(model); add_child(m); _r = m.find_child("rotor", true, false); _t = phase * takt * 2.0; _k = MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = gross * 0.44; c.bottom_radius = gross * 0.42; c.height = hoch; c.radial_segments = 26; c.rings = 1; c.cap_top = false; c.cap_bottom = false; _k.mesh = c; var mt := ShaderMaterial.new(); mt.shader = load("res://shaders/aufwind.gdshader"); mt.set_shader_parameter("col", {"luefter1": Color(1.0, 0.55, 0.2), "luefter2": Color(0.7, 0.4, 1.0)}.get(model, Color(0.3, 0.9, 1.0))); _k.material_override = mt; _k.position.y = 1.0 + hoch * 0.5; _k.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_k)
func blaest() -> bool: return takt <= 0.0 or fmod(_t, takt * 2.0) < takt
func _physics_process(dt: float) -> void:
	_t += dt; var an := blaest(); _v = move_toward(_v, 1.0 if an else 0.08, dt * 1.6); _r.rotation.y += dt * 17.0 * _v; _k.visible = _v > 0.5; var p := Game.player; if p == null or not an or _v < 0.5: return
	var l := to_local(p.global_position); if Vector2(l.x, l.z).length() > gross * 0.47 or l.y < 0.6 or l.y > hoch + 1.2 or p._dead or p.st in [Nilo.S.LOCK, Nilo.S.POUND, Nilo.S.POUND_UP, Nilo.S.ZUG]: return
	var ziel := clampf((hoch + 0.7 - l.y) * 3.2, -1.5, 9.5); if p.st != Nilo.S.HURT: p.st = Nilo.S.NORMAL
	p.velocity.y = move_toward(p.velocity.y, ziel, dt * 95.0); p._hover = Nilo.HOVER; p._cuttable = false; p.funke.bounce_ready = true; p._chain = 0; p._walls = 0
