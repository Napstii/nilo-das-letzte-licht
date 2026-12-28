class_name HintSign
extends Area3D
@export_multiline var text := ""
func _ready() -> void: collision_layer = 0; collision_mask = 2; add_child(Ent.glb("sign")); Ent.sphere(self, 2.7, 0.6); body_entered.connect(func(b: Node3D) -> void: if b is Nilo: Game.hint.emit(text)); body_exited.connect(func(b: Node3D) -> void: if b is Nilo: Game.hint.emit("")); var s := StaticBody3D.new(); add_child(s); Ent.box(s, Vector3(0.9, 1.2, 0.2), Vector3(0.05, 0.6, 0))
