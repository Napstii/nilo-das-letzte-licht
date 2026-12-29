class_name Klangtrommel
extends SpringPad
## Trommel mit eigenem Ton, gehoert zur Orgel.
@export var ton := 0
var orgel: Node3D
var _glanz := 0.0
var _licht: OmniLight3D
const TOENE := [1.0, 1.26, 1.5, 2.0]
const FARBE := [Color(1.0, 0.25, 0.2), Color(0.25, 0.55, 1.0), Color(1.0, 0.78, 0.15), Color(0.2, 0.9, 0.7)]
func _ready() -> void: model = "trommel%d" % ton; laut = "trommel"; super(); _licht = OmniLight3D.new(); _licht.position.y = 1.7 * gross; _licht.omni_range = 5.0; _licht.light_color = FARBE[ton]; _licht.light_energy = 0.0; add_child(_licht); _licht.visible = false
func _hit(b: Node3D) -> void:
	if not (b is Nilo and b.velocity.y <= 0.5 and Game.state == Game.State.PLAY): return
	super(b); klingt(); if orgel: orgel.getrommelt(ton)
func klingt() -> void: Sfx.at("orgelton", global_position, 3, 0.0, TOENE[ton]); _v = -7.0; _glanz = 1.0; Fx.burst("spark", global_position + Vector3.UP * 1.3 * gross, 1.3)
func _process(dt: float) -> void: super(dt); _glanz = maxf(0.0, _glanz - dt * 2.2); _licht.light_energy = _glanz * 5.0; _licht.visible = _glanz > 0.01
