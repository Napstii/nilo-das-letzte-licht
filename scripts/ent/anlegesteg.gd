class_name Anlegesteg
extends StaticBody3D
## Hier muss das Pixelfloss anlegen, erst dann springt das Licht an. Wer ohne Floss herkommt, erfaehrt, was fehlt.
const HALB := 2.6
@export var gruppe := "floss"
var angelegt := false
var _k: MeshInstance3D
var _an := 0.0
var _gesagt := 0.0
func _ready() -> void:
	collision_layer = 1; add_to_group("glatt"); add_to_group("stege"); var m := Ent.glb("anlegesteg"); add_child(m); _k = m.find_child("kontakt", true, false); Ent.box(self, Vector3(5.2, 1.2, 5.2), Vector3(0, -0.6, 0))
	for s: float in [-1.0, 1.0]: Ent.box(self, Vector3(0.5, 0.7, 0.5), Vector3(2.25 * s, 0.35, 1.6)); Ent.box(self, Vector3(0.18, 3.0, 0.18), Vector3(2.25 * s, 1.5, -2.2))
	Ent.box(self, Vector3(4.9, 0.95, 0.22), Vector3(0, 2.82, -2.2)); angelegt = Game.geloest(gruppe); _an = 1.0 if angelegt else 0.0; _k.set_instance_shader_parameter("an", 0.08 + 0.92 * _an)
## Das Floss darf bis an die Kante, aber nicht in den Steg hinein
func frei(q: Vector3) -> bool: return maxf(absf(q.x - global_position.x), absf(q.z - global_position.z)) > HALB * 2.0 + 0.06
func liegt_an(q: Vector3) -> bool: var d := q - global_position; return d.z > 0.0 and d.z < HALB * 2.0 + 0.45 and absf(d.x) < 3.4
func _physics_process(dt: float) -> void:
	_an = move_toward(_an, 1.0 if angelegt else 0.0, dt * 2.5); _k.set_instance_shader_parameter("an", 0.08 + 0.92 * _an); _gesagt -= dt
	var p := Game.player; if angelegt or p == null or p._dead or Game.state != Game.State.PLAY: return
	for f: Pixelfloss in get_tree().get_nodes_in_group("floesse"):
		if liegt_an(f.global_position) and f.drauf: angelegt = true; Sfx.at("klammer", global_position, 0); Sfx.play("bereit", -4); Game.cam.shake(0.25); Fx.burst("funken", to_global(Vector3(0, -0.2, 2.7)), 1.8); Game.level.fertig(gruppe); return
	var d := to_local(p.global_position); if _gesagt <= 0.0 and p.is_on_floor() and absf(d.x) < 2.6 and absf(d.z) < 2.6 and absf(d.y) < 0.4: _gesagt = 12.0; Game.level.merk_text("steg")
