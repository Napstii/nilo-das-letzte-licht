class_name Schallring
extends MeshInstance3D
## Ring, der ueber den Boden laeuft. Wer ihn beruehrt, statt drueberzuspringen, bekommt etwas ab.
var weit := 7.5
var tempo := 6.6
var quelle: Node3D
var _w := 0.05
var _traf := false
var _mt: StandardMaterial3D
static func los(eltern: Node, pos: Vector3, weit_: float, tempo_: float, farbe := Color(1.0, 0.85, 0.35)) -> Schallring:
	var r := Schallring.new(); r.weit = weit_; r.tempo = tempo_; var t := TorusMesh.new(); t.inner_radius = 0.92; t.outer_radius = 1.0; t.rings = 56; t.ring_segments = 8; r.mesh = t; r._mt = StandardMaterial3D.new(); r._mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; r._mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; r._mt.albedo_color = Color(farbe, 0.9); r.material_override = r._mt; r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; eltern.add_child(r); r.global_position = pos + Vector3.UP * 0.25; r.scale = Vector3(0.05, 2.0, 0.05); r.reset_physics_interpolation(); return r
func _physics_process(dt: float) -> void:
	var alt := _w; _w += dt * tempo; var k := _w / weit; scale = Vector3(_w, 2.0 + _w * 0.5, _w); _mt.albedo_color.a = 0.95 * (1.0 - k * k); var p := Game.player; if p == null: return
	var q := p.global_position - global_position; var l := Vector2(q.x, q.z).length()
	if not _traf and l > alt - 0.35 and l < _w + 0.2 and q.y < 0.22 and q.y > -1.0 and k < 0.92 and Game.state == Game.State.PLAY: _traf = true; p.hurt(global_position)
	if _w > weit or Game.state == Game.State.CUTSCENE: queue_free()
