class_name Rueckfeder
extends SpringPad
## Sprungfeder, die erst herausklappt, wenn Nilo den Ort oben einmal erreicht hat. Wer danach herunterfaellt, ist damit gleich wieder da.
@export var merke := ""
@export var oben := Vector3.ZERO         ## dieser Ort, im Umkreis von drei Metern
var _da := false
func _ready() -> void: super(); _da = Game.flags.has(merke); visible = _da; _stell()
func _stell() -> void: for c in find_children("*", "CollisionShape3D", true, false): (c as CollisionShape3D).disabled = not _da
func _physics_process(dt: float) -> void:
	if _da: super(dt); return
	var p := Game.player; if p == null or not p.is_on_floor() or p.global_position.distance_to(oben) > 3.0: return
	_da = true; Game.flags[merke] = true; Game.save_game(); visible = true; _stell(); _v = -14.0; Sfx.at("spring", global_position, 0, 0.0, 0.8); Fx.burst("dust", global_position + Vector3.UP * 0.3, 1.4); Game.level.merk_text("rueckfeder")
