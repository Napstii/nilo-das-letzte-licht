class_name Pads
## Controller erkennen und die passenden Symbole liefern.
## Godot zaehlt nach Lage, nicht nach Aufdruck: JOY_BUTTON_A ist immer unten (Xbox A, PlayStation Kreuz, Nintendo B).

const KINDS := ["xbox", "ps", "nintendo"]
const NAMES := {"xbox": "Xbox", "ps": "PlayStation", "nintendo": "Nintendo"}
const VENDORS := {0x045e: "xbox", 0x054c: "ps", 0x057e: "nintendo"}
## Platzhalter im Text -> Bilddatei. {ok} und {back} sind bei Nintendo vertauscht: dort bestaetigt der rechte Knopf.
const GLYPHS := {"jump": "a", "throw": "x", "top": "y", "pound": "b", "pause": "start", "ok": "a", "back": "b", "slide": "rb", "map": "map", "lt": "lb", "rt": "rb", "gadget": "zr", "aim": "zl"}

## vendor kommt nur auf Windows, Linux und macOS; Android liefert nur den Namen
static func kind_of(name: String, vendor := 0) -> String:
	if VENDORS.has(vendor): return VENDORS[vendor]
	var n := name.to_lower().strip_edges()
	for w: String in ["xbox", "xinput", "x-box"]: if w in n: return "xbox"
	for w: String in ["dualsense", "dualshock", "playstation", "sony", "ps5", "ps4", "ps3"]: if w in n: return "ps"
	for w: String in ["nintendo", "switch", "joy-con", "joycon", "pro controller"]: if w in n: return "nintendo"
	return "ps" if n == "wireless controller" else "xbox"      # so melden sich Sony-Controller per Bluetooth
static func kind(id: int) -> String: return kind_of(Input.get_joy_name(id), int(Input.get_joy_info(id).get("vendor_id", 0)))

static func glyph(token: String, k: String) -> Texture2D:
	if token == "wechsel": token = "dpad"
	if token == "ziel": token = "r3"
	if token in ["ls", "rs", "dpad", "r3"]: return load("res://assets/ui/pads/%s.png" % token)
	if not GLYPHS.has(token): return null
	var g: String = GLYPHS[token]
	if k == "nintendo" and token in ["ok", "back"]: g = "b" if token == "ok" else "a"
	return load("res://assets/ui/pads/%s_%s.png" % [k, g])

## Menuetasten: Bestaetigen und Zurueck liegen bei Nintendo andersherum
static func bind_ui(k: String) -> void:
	var swap := k == "nintendo"
	for q: Array in [["ui_accept", JOY_BUTTON_B if swap else JOY_BUTTON_A], ["ui_cancel", JOY_BUTTON_A if swap else JOY_BUTTON_B]]:
		for e in InputMap.action_get_events(q[0]): if e is InputEventJoypadButton: InputMap.action_erase_event(q[0], e)
		var b := InputEventJoypadButton.new(); b.device = -1; b.button_index = q[1]; InputMap.action_add_event(q[0], b)
	for q: Array in [["ui_left", JOY_BUTTON_DPAD_LEFT, JOY_AXIS_LEFT_X, -1.0], ["ui_right", JOY_BUTTON_DPAD_RIGHT, JOY_AXIS_LEFT_X, 1.0], ["ui_up", JOY_BUTTON_DPAD_UP, JOY_AXIS_LEFT_Y, -1.0], ["ui_down", JOY_BUTTON_DPAD_DOWN, JOY_AXIS_LEFT_Y, 1.0]]:
		if InputMap.action_get_events(q[0]).any(func(e: InputEvent) -> bool: return e is InputEventJoypadButton): continue
		var b := InputEventJoypadButton.new(); b.device = -1; b.button_index = q[1]; InputMap.action_add_event(q[0], b)
		var m := InputEventJoypadMotion.new(); m.device = -1; m.axis = q[2]; m.axis_value = q[3]; InputMap.action_add_event(q[0], m)
