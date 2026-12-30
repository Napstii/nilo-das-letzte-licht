class_name Aufzug
extends Node3D
## Leuchtendes Feld: wer sich daraufstellt, faehrt an einen anderen Ort.
@export var ziel := Vector3.ZERO
@export var ziel_yaw := 0.0
var _frei := true
var _an := 0.0
var _r: MeshInstance3D
func _ready() -> void:
	add_to_group("aufzuege"); _r = MeshInstance3D.new(); var q := TorusMesh.new(); q.inner_radius = 1.02; q.outer_radius = 1.14; q.rings = 40; q.ring_segments = 6; _r.mesh = q; _r.scale.y = 0.3; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(0.4, 1.6, 2.0); _r.material_override = m; add_child(_r); var o := OmniLight3D.new(); o.light_color = Color(0.3, 0.8, 1.0); o.omni_range = 5.0; o.light_energy = 1.6; o.position.y = 1.2; o.distance_fade_enabled = true; o.distance_fade_begin = 40.0; add_child(o)
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	var d := p.global_position - global_position; var l := Vector2(d.x, d.z).length(); if l > 6.0: _frei = true; return
	_r.position.y = 0.06 + 0.10 * (1.0 + sin(Time.get_ticks_msec() * 0.004)); if l > 1.7: _frei = true
	_an = _an + dt if l < 1.0 and absf(d.y) < 0.7 and _frei and p.is_on_floor() and Game.state == Game.State.PLAY and not p._dead else 0.0; if _an > 0.35: _an = 0.0; _fahrt(p)
func _fahrt(p: Nilo) -> void:
	_frei = false; p.stop_all(); p.st = Nilo.S.LOCK; Sfx.play("bahn", -4); await Game.hud.iris_out(0.45); for q: Aufzug in get_tree().get_nodes_in_group("aufzuege"): q._frei = false
	p.teleport(ziel + Vector3.UP * 0.05, ziel_yaw); p.st = Nilo.S.NORMAL; Game.cam.snap(ziel_yaw + PI); Game.hud.iris_in(0.5)
