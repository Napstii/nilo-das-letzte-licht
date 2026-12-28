class_name SpringPad
extends StaticBody3D
## Sprungkissen auf Matratzenfeder.

@export var height := 6.0
@export var model := "spring"
@export var gross := 1.0
@export var laut := "spring"
var _cap: Node3D
var _stem: Node3D
var _a := 0.0
var _v := 0.0
var _area: Area3D

func _ready() -> void:
	collision_layer = 1; var m := Ent.glb(model); m.scale = Vector3.ONE * gross; add_child(m); _cap = m.get_node("cap"); _stem = m.get_node("stem"); var f := 0.95 if model == "spring" else 1.12; Ent.cyl(self, f * gross, 0.85 * gross, 0.43 * gross)
	_area = Area3D.new(); _area.collision_layer = 0; _area.collision_mask = 2; add_child(_area); Ent.cyl(_area, f * gross, 0.5, 0.85 * gross + 0.30)

func _physics_process(_dt: float) -> void:
	for b in _area.get_overlapping_bodies(): _hit(b)

func _hit(b: Node3D) -> void:
	if b is Nilo and b.velocity.y <= 0.5 and Game.state == Game.State.PLAY:
		b.bounce(height * (1.12 if b.st == Nilo.S.POUND else 1.0), laut, "jump3"); _v = -9.0; Game.cam.shake(0.18)

func _process(dt: float) -> void:
	_v += (-_a * 380.0 - _v * 9.0) * dt; _a += _v * dt; _cap.position.y = _a * 0.8; _stem.scale.y = 1.0 + _a * 0.9
