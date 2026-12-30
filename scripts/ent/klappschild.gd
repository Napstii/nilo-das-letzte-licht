class_name Klappschild
extends AnimatableBody3D
## Werbeschild, das sich alle paar Augenblicke um seine Achse dreht. Liegt es flach, kann man darauf stehen; der Zeitlupen-Knopf haelt es an.
@export var takt := 1.7                ## so lange von einer Drehung zur naechsten
@export var phase := 0.0
@export var bild := 0
@export var mast := true
var sb: Standbild
var _t := 0.0
var _w := 0.0
var _b0 := Basis.IDENTITY
func _ready() -> void:
	_b0 = basis; collision_layer = 1; sync_to_physics = true; add_to_group("glatt"); var k := Node3D.new(); k.rotation.x = -PI / 2; add_child(k); var m := Ent.glb("werbeschild"); k.add_child(m); Ent.box(self, Vector3(4.5, 0.36, 2.95)); _t = phase * takt * 2.0; sb = Standbild.an(self, Vector3.ZERO, 2.0); sb.weit = 26.0
	for i in 2: var s: MeshInstance3D = m.get_node("schirm%d" % i); s.set_instance_shader_parameter("bild", float(bild + i))
	if mast: var q := Ent.glb("schildmast"); add_child(q); q.top_level = true; q.global_position = to_global(Vector3(2.75, 0, 0)); q.global_rotation = Vector3(0, global_rotation.y, 0); var b := StaticBody3D.new(); b.collision_layer = 1; b.add_to_group("glatt"); q.add_child(b); Ent.cyl(b, 0.16, 32.0, -14.0)
func _physics_process(dt: float) -> void:
	_t += sb.dt(dt); var n := floorf(_t / takt); var u := fmod(_t, takt) / takt; var w := (n + smoothstep(0.62, 1.0, u)) * PI / 2; if int(w / (PI / 2)) != int(_w / (PI / 2)) and Game.player and Game.player.global_position.distance_to(global_position) < 14.0: Sfx.at("servo", global_position, -13, 0.05, 1.2)
	_w = w; basis = _b0 * Basis(Vector3.RIGHT, fmod(w, TAU))      # nicht ueber rotation.x: die Drehwinkel kippen bei 180 Grad um, und das schleudert einen weg
	# Beim Drehen traegt es nicht, sonst wuerde es einen wegschleudern. Wieder fest wird es erst, wenn niemand darin steckt
	if u > 0.64 and not sb.steht: collision_layer = 0
	elif collision_layer == 0: var l := to_local(Game.player.global_position + Vector3.UP * 0.5) if Game.player else Vector3.ONE * 99.0; if absf(l.x) > 2.6 or absf(l.z) > 1.9 or absf(l.y) > 0.75: collision_layer = 1
