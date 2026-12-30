class_name Automat
extends Node3D
## Spielautomat. Wer sich davorstellt, wird hineingezogen; danach steht er wieder davor.
@export var nr := 0
@export var spiel := ""                ## Name der Arena in der Welt
var frei := true
var _an := 0.0
var _r: MeshInstance3D
func _ready() -> void:
	add_child(Ent.glb("automat%d" % nr)); var b := StaticBody3D.new(); b.add_to_group("glatt"); add_child(b); Ent.box(b, Vector3(2.0, 3.2, 2.2), Vector3(0, 1.6, 0.3)); set_meta("bilder", [[24 + nr, 0, 1], [28 + nr, 0, 1]])
	_r = MeshInstance3D.new(); var q := TorusMesh.new(); q.inner_radius = 0.82; q.outer_radius = 0.92; q.rings = 40; q.ring_segments = 6; _r.mesh = q; _r.scale.y = 0.25; _r.position = Vector3(0, 0.05, 2.7); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = [Color(1.3, 1.1, 0.2), Color(0.2, 1.1, 1.5), Color(1.5, 0.5, 0.15), Color(0.3, 1.5, 0.5)][nr % 4]; _r.material_override = m; add_child(_r)
func matte() -> Vector3: return global_transform * Vector3(0, 0, 2.7)
func arena() -> Arena: return Game.level.get_node(spiel) as Arena
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	var d := p.global_position - matte(); var l := Vector2(d.x, d.z).length(); if l > 8.0: return
	_r.rotation.y += dt; var drauf := l < 0.85 and absf(d.y) < 0.8; if not drauf and l > 1.4: frei = true
	_an = _an + dt if drauf and frei and Game.state == Game.State.PLAY and p.is_on_floor() and not p._dead and Vector2(p.velocity.x, p.velocity.z).length() < 3.0 else 0.0
	if _an > 0.25: _an = 0.0; frei = false; arena().rein(self)
