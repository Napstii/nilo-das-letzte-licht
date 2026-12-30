class_name Rotor
extends AnimatableBody3D
## Riesiger liegender Rotor mit vier Blaettern zum Mitfahren
@export var tempo := 0.55
@export var gross := 1.0
var sb: Standbild
func _ready() -> void:
	collision_layer = 1; sync_to_physics = true; var m := Ent.glb("rotor_gross"); m.scale = Vector3.ONE * gross; add_child(m); Ent.cyl(self, 1.65 * gross, 0.8 * gross, -0.10 * gross); sb = Standbild.an(self, Vector3.UP * 0.6, 8.0); sb.weit = 18.0
	for i in 4: var a := i * PI / 2; var c := Ent.box(self, Vector3(6.4, 0.32, 1.9) * gross, Vector3(cos(a), 0, -sin(a)) * 4.6 * gross + Vector3(0, 0.04, 0) * gross); c.rotation.y = a
func _physics_process(dt: float) -> void: rotation.y = fmod(rotation.y + tempo * sb.dt(dt), TAU)
