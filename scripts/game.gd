extends Node
## Globaler Spielzustand, Eingabe-Belegung und Qualitaetsregelung.

signal changed
signal hint(text: String)
enum State { TITLE, PLAY, CUTSCENE, PAUSE }

const ITEM_NAMES: Array[String] = ["Miras Schraubenzieher", "Miras linker Handschuh", "Das Sternenheft", "Der Zettel von der Tasse", "Miras Thermoskanne"]
const ITEM_TEXTS: Array = [
	["Vierzehn Schrauben hat sie bei mir gebraucht.", "Eine ist übrig geblieben. Sie sagt, das muss so."],
	["Damit hat sie mich immer aufgefangen.", "Meistens."],
	["Wir waren bei 212, da ist sie eingeschlafen.", "Ich hab nicht allein weitergezählt. Das wäre geschummelt."],
	["Da steht: „Der Kleine mit der Lampe heißt Nilo.“", "Erst hing nur der eine Zettel. Dann stand auf einem, wie man Tee macht."],
	["Noch halb voll.", "Sie hat gesagt, sie fährt nur kurz nach Hause.", "Wir waren zu Hause."],
]

var state: State = State.TITLE
var buttons := 0
var buttons_total := 0
var items: Array[bool] = [false, false, false, false, false]
var play_time := 0.0
var falls := 0
var move_touch := Vector2.ZERO
var player: Nilo
var cam: CamRig
var level: Node
var hud: Hud
var quality := 2            ## 0 niedrig, 1 mittel, 2 hoch
var auto_quality := true
var invert_y := false
var sens := 1.0
var haptics := true
var _fps_t := 0.0
var _fps_n := 0
var _scale := 1.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bind("left", [KEY_A, KEY_LEFT], [], JOY_AXIS_LEFT_X, -1.0)
	_bind("right", [KEY_D, KEY_RIGHT], [], JOY_AXIS_LEFT_X, 1.0)
	_bind("up", [KEY_W, KEY_UP], [], JOY_AXIS_LEFT_Y, -1.0)
	_bind("down", [KEY_S, KEY_DOWN], [], JOY_AXIS_LEFT_Y, 1.0)
	_bind("cam_left", [KEY_J], [], JOY_AXIS_RIGHT_X, -1.0)
	_bind("cam_right", [KEY_L], [], JOY_AXIS_RIGHT_X, 1.0)
	_bind("cam_up", [KEY_I], [], JOY_AXIS_RIGHT_Y, -1.0)
	_bind("cam_down", [KEY_K], [], JOY_AXIS_RIGHT_Y, 1.0)
	_bind("jump", [KEY_SPACE], [JOY_BUTTON_A])
	_bind("throw", [KEY_E], [JOY_BUTTON_X, JOY_BUTTON_Y])
	_bind("pound", [KEY_SHIFT, KEY_Q], [JOY_BUTTON_B, JOY_BUTTON_RIGHT_SHOULDER])
	_bind("pause", [KEY_ESCAPE, KEY_P], [JOY_BUTTON_START])
	_load_settings()
	apply_quality.call_deferred()

func _bind(action: String, keys: Array, joy: Array, axis := -1, dir := 0.0) -> void:
	InputMap.add_action(action, 0.2)
	for k: Key in keys:
		var e := InputEventKey.new(); e.physical_keycode = k
		InputMap.action_add_event(action, e)
	for b: JoyButton in joy:
		var e := InputEventJoypadButton.new(); e.button_index = b
		InputMap.action_add_event(action, e)
	if axis >= 0:
		var e := InputEventJoypadMotion.new(); e.axis = axis as JoyAxis; e.axis_value = dir
		InputMap.action_add_event(action, e)

func move_input() -> Vector2:
	if state != State.PLAY: return Vector2.ZERO
	var v := Input.get_vector("left", "right", "up", "down")
	return move_touch if move_touch.length() > v.length() else v

func _process(dt: float) -> void:
	if state == State.PLAY and not get_tree().paused:
		play_time += dt
		_watch_fps(dt)

## Senkt die Renderaufloesung schrittweise, falls das Geraet 55 fps nicht haelt.
func _watch_fps(dt: float) -> void:
	if not auto_quality or OS.get_name() != "Android": return
	_fps_t += dt; _fps_n += 1
	if _fps_t < 3.0: return
	var fps := _fps_n / _fps_t
	_fps_t = 0.0; _fps_n = 0
	if fps < 54.0:
		if _scale > 0.62:
			_scale -= 0.1; get_viewport().scaling_3d_scale = _scale
		elif quality > 0:
			quality -= 1; apply_quality()

func apply_quality() -> void:
	var vp := get_viewport()
	_scale = [0.62, 0.78, 0.92][quality]
	vp.scaling_3d_scale = _scale
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_2X][quality]
	if level and level.has_method("set_quality"): level.set_quality(quality)

func save_settings() -> void:
	var c := ConfigFile.new()
	c.set_value("s", "quality", quality); c.set_value("s", "auto", auto_quality); c.set_value("s", "invert", invert_y)
	c.set_value("s", "sens", sens); c.set_value("s", "haptics", haptics)
	c.save("user://settings.cfg")

func _load_settings() -> void:
	var c := ConfigFile.new()
	if c.load("user://settings.cfg") != OK: return
	quality = c.get_value("s", "quality", 2); auto_quality = c.get_value("s", "auto", true); invert_y = c.get_value("s", "invert", false)
	sens = c.get_value("s", "sens", 1.0); haptics = c.get_value("s", "haptics", true)

func item_count() -> int: return items.count(true)

func add_button() -> void:
	buttons += 1
	if buttons % 25 == 0 and player: player.heal(1)
	changed.emit()

func buzz(ms: int, amp := 0.5) -> void:
	if haptics: Input.vibrate_handheld(ms, amp)

func reset_run() -> void:
	buttons = 0; play_time = 0.0; falls = 0; items = [false, false, false, false, false]; move_touch = Vector2.ZERO
