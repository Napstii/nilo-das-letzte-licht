extends Node
## Globaler Spielzustand, Eingabe-Belegung und Qualitaetsregelung.

signal changed
signal hint(text: String)
signal gespeichert
enum State { TITLE, PLAY, CUTSCENE, PAUSE }

const VERSION := "2.0.0"
## karte: Bild und Lage der Welt darauf (Bildpunkte 0..1 fuer x/z, siehe tools/karte.sh)
const WELTEN := {
	"insel": {"name": "Miras Inseln", "scene": "res://scenes/level_01.tscn", "karte": "res://assets/welt/karte_insel.webp"},
	"suess": {"name": "Süßes Paradies", "scene": "res://scenes/suess.scn", "karte": "res://assets/welt/karte_suess.webp"},
	"zirkus": {"name": "Zirkus Absurdio", "scene": "res://scenes/zirkus.scn", "karte": "res://assets/welt/karte_zirkus.webp"},
	"cyber": {"name": "Bin-Bin-Insel", "scene": "res://scenes/cyber.scn", "karte": "res://assets/welt/karte_cyber.webp"},
	"aqua": {"name": "Aquarialand", "scene": "res://scenes/aqua.scn", "karte": "res://assets/welt/karte_aqua.webp"},
	"traum": {"name": "Schlummerland", "scene": "res://scenes/traum.scn", "karte": "res://assets/welt/karte_traum.webp"},
}
const ITEM_NAMES: Array[String] = ["Miras Schraubenzieher", "Miras linker Handschuh", "Unser Sternenheft", "Ein Zettel aus der Küche", "Miras Thermoskanne"]
const ITEM_TEXTS: Array = [
	["Damit hat Mira mich gebaut. Sie hat zwei ganze Wochenenden dafür gebraucht.", "Den nehme ich mit, den braucht sie bestimmt noch."],
	["Als ich springen gelernt habe, bin ich ständig hingefallen.", "Mira hat mich dann immer aufgefangen."],
	["Da schreiben wir immer auf, wie viele Sterne wir gezählt haben. Einmal waren es 212!", "Danach ist Mira eingeschlafen, und ich habe sie zugedeckt."],
	["Mira vergisst in letzter Zeit oft Sachen. Deshalb schreibt sie sich alles auf.", "Auf dem Zettel hier steht mein Name."],
	["Die hat sie am Steg vergessen. Sie hat gesagt, sie will nach Hause fahren.", "Aber sie war doch schon zu Hause. Das habe ich nicht verstanden."],
]

var state: State = State.TITLE
var kam_von := ""                 ## Welt, aus der die letzte Reise kam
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
var mini := 0              ## Minimap: 0 dreht sich mit, 1 Norden oben, 2 aus
var _fps_t := 0.0
var _fps_n := 0
var _scale := 1.0
var device := "touch"      ## touch, key oder pad: was zuletzt benutzt wurde
var pad_id := 0
var pad_kind := "xbox"     ## xbox, ps oder nintendo: bestimmt die Symbole
var pad_pick := ""         ## feste Wahl aus dem Menue, leer = automatisch
var _lit := -1
var fullscreen := true
# ---- Reise und Spielstand ----
var world := "insel"
var intro_done := false
var lights := {}            ## Welt -> gefundene Birnchen
var tips := []              ## gekaufte Tipps, "welt:licht"
var rote := {}              ## Welt -> Nummern der gefundenen roten Muenzen
var herzen: Array = []      ## Welten, in deren Laden er das Extra-Leben gekauft hat
var gemerkt := []           ## Tipps, die auf der Minimap stehen sollen, "welt:licht"
var flags := {}             ## erledigte Kleinigkeiten in der Geschichte
var lamps := {}             ## Welt -> angezuendete Laternen
var last_lamp := {}         ## Welt -> Laterne, an der es weitergeht
var n0l1 := false           ## sitzt N0L1 schon auf seinem Ruecken?
var aufsaetze: Array = []   ## gefundene Aufsaetze, in der Reihenfolge des Findens
var aufsatz := ""           ## der eine, der gerade drauf ist
var vorrat := {}            ## Aufsatz -> was noch drin ist; steht einer nicht drin, ist er voll
var kalt := {}              ## Aufsatz -> Sekunden, bis er wieder geht (jeder fuer sich)
var entry := ""             ## wie die naechste Welt beginnt: "", neu, weiter, reise, heim
var has_save := false
var no_save := false        ## Tests und Filme ruehren den Spielstand nicht an
const STAENDE := 3
var stand := 1                                 ## welcher der drei Spielstaende gerade gespielt wird
var stand_name := "user://spielstand"          ## der erste heisst wie der einzige von vor 1.1
var eigener := "user://spielstand.cfg"
var teststand := "user://teststand.cfg"
var save_path := eigener
var test := false           ## Testmenue: gespielt wird auf dem Teststand
var alle_lampen := false
var alle_aufsaetze := false
var alle_roten := false
var unverwundbar := false
var mover := Callable()     ## Tests haengen die Welt selbst um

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
	_bind("throw", [KEY_E, KEY_F], [JOY_BUTTON_X, JOY_BUTTON_Y])
	_bind("pound", [KEY_SHIFT, KEY_Q, KEY_CTRL], [JOY_BUTTON_B, JOY_BUTTON_RIGHT_SHOULDER])
	_bind("gadget", [KEY_R, KEY_C], [], JOY_AXIS_TRIGGER_RIGHT, 1.0)
	_bind("aim", [KEY_V], [JOY_BUTTON_LEFT_SHOULDER], JOY_AXIS_TRIGGER_LEFT, 1.0)
	_bind("gadget_next", [KEY_X], [JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_UP])
	_bind("gadget_prev", [KEY_Y, KEY_Z], [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_DOWN])
	if desktop():
		for q: Array in [["throw", MOUSE_BUTTON_LEFT], ["aim", MOUSE_BUTTON_RIGHT], ["gadget", MOUSE_BUTTON_MIDDLE], ["pound", MOUSE_BUTTON_XBUTTON1], ["gadget_next", MOUSE_BUTTON_WHEEL_DOWN], ["gadget_prev", MOUSE_BUTTON_WHEEL_UP]]: var e := InputEventMouseButton.new(); e.button_index = q[1]; InputMap.action_add_event(q[0], e)
	_bind("ziel", [KEY_G, KEY_H], [JOY_BUTTON_RIGHT_STICK])
	_bind("pause", [KEY_ESCAPE, KEY_P], [JOY_BUTTON_START])
	_bind("map", [KEY_M, KEY_TAB], [JOY_BUTTON_BACK, JOY_BUTTON_TOUCHPAD])
	no_save = no_save or "--fast" in OS.get_cmdline_user_args() or Array(OS.get_cmdline_args()).any(func(q: String) -> bool: return q.begins_with("res://tests")); waehle_stand(maxi(neuester(), 1))
	_load_settings(); if Input.get_connected_joypads().size() > 0: pad_id = Input.get_connected_joypads()[0]
	pick_pad(); Input.joy_connection_changed.connect(_joy_changed); device = "touch" if not desktop() else "key"; if desktop(): set_fullscreen(fullscreen)
	apply_quality.call_deferred()

func _bind(action: String, keys: Array, joy: Array, axis := -1, dir := 0.0) -> void:
	InputMap.add_action(action, 0.2)
	for k: Key in keys:
		var e := InputEventKey.new(); e.physical_keycode = k
		InputMap.action_add_event(action, e)
	for b: JoyButton in joy:
		var e := InputEventJoypadButton.new(); e.device = -1; e.button_index = b
		InputMap.action_add_event(action, e)
	if axis >= 0:
		var e := InputEventJoypadMotion.new(); e.device = -1; e.axis = axis as JoyAxis; e.axis_value = dir
		InputMap.action_add_event(action, e)

func desktop() -> bool: return not OS.has_feature("mobile") and not "--touch" in OS.get_cmdline_user_args()
func _win() -> bool: return OS.has_feature("windows") or "--pc" in OS.get_cmdline_user_args()      # Tests duerfen den PC-Betrieb erzwingen
func q_max() -> int: return 3 if Look.plus() else 2
func set_fullscreen(on: bool) -> void:
	fullscreen = on; if DisplayServer.get_name() != "headless" and OS.has_feature("windows"): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)
const KEYS := {"jump": ["den gelben Knopf", "die Leertaste"], "throw": ["den orangen Knopf", "die linke Maustaste"], "pound": ["den blauen Knopf", "die Umschalttaste"], "map": ["den Kartenknopf oben rechts", "M"], "gadget": ["den türkisen Knopf", "R"], "aim": ["das kleine Fadenkreuz", "die rechte Maustaste"], "wechsel": ["die kleinen Pfeile", "das Mausrad"], "ziel": ["das Fähnchen oben rechts", "G"]}
const KEYS_MIT := {"jump": ["dem gelben Knopf", "der Leertaste"], "throw": ["dem orangen Knopf", "der linken Maustaste"], "pound": ["dem blauen Knopf", "der Umschalttaste"], "map": ["dem Kartenknopf oben rechts", "M"], "gadget": ["dem türkisen Knopf", "R"], "aim": ["dem kleinen Fadenkreuz", "der rechten Maustaste"], "wechsel": ["den kleinen Pfeilen", "dem Mausrad"], "ziel": ["dem Fähnchen oben rechts", "G"]}      ## hinter "mit"
## Texte je Eingabegeraet: "Touch|Tastatur|Gamepad", dazu {jump}, {throw}, {pound}.
## Beim Gamepad bleiben die Platzhalter stehen, PadText setzt dort die Symbole ein.
func tx(t: String) -> String:
	var i := ["touch", "key", "pad"].find(device); var a := t.split("|"); var r := a[mini(i, a.size() - 1)]
	if i < 2: for k: String in KEYS: r = r.replace("it {%s}" % k, "it " + KEYS_MIT[k][i]).replace("{%s}" % k, KEYS[k][i])
	return r
func _input(e: InputEvent) -> void:
	var d := device
	if e is InputEventKey or (e is InputEventMouseButton and desktop()): d = "key"
	elif e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value) > 0.5): d = "pad"
	elif e is InputEventScreenTouch and not desktop(): d = "touch"
	elif e is InputEventMouseMotion and desktop() and e.screen_relative.length() > 6.0: d = "key"
	if d == "pad" and e.device != pad_id and (e is InputEventJoypadButton or e is InputEventJoypadMotion): pad_id = e.device; _lit = -1; pick_pad()
	set_device(d)
	if not desktop(): return
	if e is InputEventKey and e.pressed and not e.echo and (e.keycode == KEY_F11 or (e.keycode == KEY_ENTER and e.alt_pressed)): set_fullscreen(not fullscreen); save_settings()
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and state == State.PLAY and cam: cam.drag(e.screen_relative * 0.55)
func set_device(d: String) -> void:
	if d == device: return
	device = d; if hud: hud.refresh_texts()
## Aufsatz wechseln: Steuerkreuz, Mausrad, Zifferntasten; das Handy ruft wechsle() selbst
func _unhandled_input(e: InputEvent) -> void:
	if state != State.PLAY or get_tree().paused: return
	if e.is_action_pressed("ziel") and not e.is_echo(): zeig_ziel(); return
	if not n0l1: return
	if e.is_action_pressed("gadget_next"): wechsle(1)
	elif e.is_action_pressed("gadget_prev"): wechsle(-1)
	elif e is InputEventKey and e.pressed and not e.echo and e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_9 and e.physical_keycode - KEY_1 < aufsaetze.size(): _ruesten(aufsaetze[e.physical_keycode - KEY_1])
## Zettel mit dem Ziel einblenden, Funke fliegt ein Stueck voraus
func zeig_ziel() -> void:
	if state != State.PLAY or player == null or player._dead: return
	var alle: Array[Dictionary] = []; var o := player.global_position                 # erst die gemerkten Tipps, der naechste zuerst, dann das Ziel der Geschichte; jeder weitere Druck geht eins weiter
	for b: Licht in (level as Welt).lichter(): if gemerkt.has(world + ":" + b.id) and not has_light(world, b.id): var i := Lichter.info(world, b.id); alle.append({"text": i.tipp, "wo": i.g, "ort": b.ort(), "titel": "Gemerkter Tipp", "weit": o.distance_to(b.ort())})
	alle.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.weit < b.weit); var z := Ziele.jetzt(); if not z.is_empty(): alle.append(z)
	if alle.is_empty(): return
	var t := Time.get_ticks_msec(); _weiser = (_weiser + 1) % alle.size() if t - _weiser_t < 9000 else 0; _weiser_t = t; z = alle[_weiser]; var tipp := z.has("titel")
	hud.zielzettel.zeige(z.text, 4.5, z.get("wo", ""), z.get("titel", "Nächstes Ziel")); if not tipp: hud.mini.hilfe(z.ort)
	if z.ort != Ziele.WEIT: player.funke.weise(z.ort)
var _weiser := 0
var _weiser_t := -99999
func wechsle(d: int) -> void:
	if aufsaetze.size() < 2:
		if hud: hud.gadget.ruckel(); hud.gadget.zeige(1.2)
		Sfx.play("leer", -8); if player and player.n0l1: player.n0l1.spiel("nein")
		return
	_ruesten(aufsaetze[posmod(aufsaetze.find(aufsatz) + d, aufsaetze.size())])
func _ruesten(id: String) -> void:
	if hud: hud.gadget.zeige()
	if id == aufsatz: return
	aufsatz = id; changed.emit(); Sfx.play("wechsel", -6); if player and player.n0l1: player.n0l1.stecke()
func neuer_aufsatz(id: String) -> void:
	if not id in aufsaetze: aufsaetze.append(id)
	aufsatz = id; kalt.erase(id); vorrat.erase(id); changed.emit(); save_game()
## Symbole passend zum Controller, der gerade benutzt wird (oder fest gewaehlt ist)
func pick_pad() -> void:
	pad_kind = pad_pick if pad_pick != "" else Pads.kind(pad_id); Pads.bind_ui(pad_kind); if hud: hud.refresh_texts()
func _joy_changed(id: int, on: bool) -> void:
	_lit = -1
	if on:
		if device != "pad": pad_id = id
		pick_pad()
	elif id == pad_id and device == "pad":
		set_device("key" if desktop() else "touch"); if hud and state == State.PLAY: hud.toggle_pause(); hud.pad_lost()
	elif hud: hud.refresh_texts()
## Lichtleiste (PS5, PS4): brennt wie Nilos Flamme und wird mit jedem Treffer dunkler
func _pad_light() -> void:
	var h := player.hp if player and state != State.TITLE else 3
	if device != "pad" or h == _lit: return
	_lit = h; if Input.has_joy_light(pad_id): Input.set_joy_light(pad_id, [Color(0.08, 0.02, 0.0), Color(0.55, 0.06, 0.0), Color(0.9, 0.28, 0.02), Color(1.0, 0.52, 0.10)][clampi(h, 0, 3)])
func _mouse() -> void:
	var want := Input.MOUSE_MODE_VISIBLE; if desktop() and DisplayServer.get_name() != "headless" and _win(): want = Input.MOUSE_MODE_CAPTURED if state == State.PLAY and not get_tree().paused else (Input.MOUSE_MODE_HIDDEN if state == State.CUTSCENE else Input.MOUSE_MODE_VISIBLE)
	if device == "pad" and want == Input.MOUSE_MODE_VISIBLE and desktop() and _win(): want = Input.MOUSE_MODE_HIDDEN
	if Input.mouse_mode != want: Input.mouse_mode = want
## Der Knopf, der ein Menue schliesst, soll im Spiel nichts ausloesen: Erst nach dem Loslassen gilt er wieder
var _alt := {}
func entprelle() -> void:
	for a: String in ["jump", "throw", "pound", "gadget", "aim"]: if Input.is_action_pressed(a) or Input.is_action_just_pressed(a): _alt[a] = Engine.get_physics_frames()
func _gilt(a: String) -> bool:
	if not _alt.has(a): return true
	if Input.is_action_pressed(a) or Engine.get_physics_frames() - int(_alt[a]) < 3: return false
	_alt.erase(a); return true
func gedrueckt(a: String) -> bool: return _gilt(a) and Input.is_action_pressed(a)
func frisch(a: String) -> bool: return _gilt(a) and Input.is_action_just_pressed(a)
func move_input() -> Vector2:
	if state != State.PLAY: return Vector2.ZERO
	var v := Input.get_vector("left", "right", "up", "down")
	return move_touch if move_touch.length() > v.length() else v

func _process(dt: float) -> void:
	_mouse(); _pad_light()
	if _bald > 0.0:
		_bald -= dt; if _bald <= 0.0: save_game()
	if state == State.PLAY and not get_tree().paused:
		play_time += dt
		_watch_fps(dt)

## Senkt die Renderaufloesung schrittweise, falls das Geraet 55 fps nicht haelt.
func _watch_fps(dt: float) -> void:
	if not auto_quality or DisplayServer.get_name() == "headless" or not (OS.has_feature("mobile") or OS.has_feature("windows")): return
	_fps_t += dt; _fps_n += 1
	if _fps_t < 3.0: return
	var fps := _fps_n / _fps_t
	_fps_t = 0.0; _fps_n = 0
	if fps < (54.0 if not desktop() else 50.0):
		if _scale > 0.62:
			_scale -= 0.1; get_viewport().scaling_3d_scale = _scale
		elif quality > 0:
			quality -= 1; apply_quality()

func apply_quality() -> void:
	var vp := get_viewport(); quality = mini(quality, q_max()); var m := mini(quality, 2)
	if Look.plus():
		_scale = [0.72, 0.88, 1.0, 1.0][quality]; vp.msaa_3d = [Viewport.MSAA_2X, Viewport.MSAA_4X, Viewport.MSAA_4X, Viewport.MSAA_4X][quality]; vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA
		RenderingServer.environment_set_ssao_quality(RenderingServer.ENV_SSAO_QUALITY_MEDIUM if m < 2 else RenderingServer.ENV_SSAO_QUALITY_HIGH, true, 0.5, 2, 50, 300); vp.mesh_lod_threshold = 0.7
		RenderingServer.camera_attributes_set_dof_blur_quality(RenderingServer.DOF_BLUR_QUALITY_HIGH, true); RenderingServer.camera_attributes_set_dof_blur_bokeh_shape(RenderingServer.DOF_BOKEH_HEXAGON)
	else:
		_scale = [0.66, 0.82, 1.0][m]; vp.msaa_3d = [Viewport.MSAA_2X, Viewport.MSAA_4X, Viewport.MSAA_4X][m]; vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED if m == 0 else Viewport.SCREEN_SPACE_AA_FXAA
		RenderingServer.camera_attributes_set_dof_blur_quality(RenderingServer.DOF_BLUR_QUALITY_LOW, false); vp.mesh_lod_threshold = [3.5, 2.5, 1.6][m]
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if _scale < 1.0 and Look.plus() else Viewport.SCALING_3D_MODE_BILINEAR; vp.scaling_3d_scale = _scale; vp.use_debanding = true
	if level and level.has_method("set_quality"): level.set_quality(quality)

func save_settings() -> void:
	var c := ConfigFile.new()
	c.set_value("s", "quality", quality); c.set_value("s", "auto", auto_quality); c.set_value("s", "invert", invert_y)
	c.set_value("s", "sens", sens); c.set_value("s", "haptics", haptics); c.set_value("s", "pad", pad_pick); c.set_value("s", "full", fullscreen); c.set_value("s", "mini", mini)
	c.save("user://settings.cfg")

func _load_settings() -> void:
	var c := ConfigFile.new()
	if c.load("user://settings.cfg") != OK: return
	quality = c.get_value("s", "quality", 2); auto_quality = c.get_value("s", "auto", true); invert_y = c.get_value("s", "invert", false)
	sens = c.get_value("s", "sens", 1.0); haptics = c.get_value("s", "haptics", true); pad_pick = c.get_value("s", "pad", ""); fullscreen = c.get_value("s", "full", true); mini = clampi(int(c.get_value("s", "mini", 0)), 0, 2)

func item_count() -> int: return items.count(true)

func add_button() -> void:
	buttons += 1
	if buttons % 25 == 0 and player: player.heal(1)
	changed.emit()

func buzz(ms: int, amp := 0.5) -> void:
	if not haptics: return
	if device == "pad": Input.start_joy_vibration(pad_id, clampf(amp * 0.8, 0.0, 1.0), amp if ms >= 30 else 0.0, maxf(ms * 0.001, 0.05))
	else: Input.vibrate_handheld(ms, amp)

func reset_run() -> void:
	buttons = 0; play_time = 0.0; falls = 0; items = [false, false, false, false, false]; move_touch = Vector2.ZERO; intro_done = false; world = "insel"; lights = {}; tips = []; gemerkt = []; rote = {}; herzen = []; flags = {}; lamps = {}; last_lamp = {}; buttons_total = 0; kleider = []; hut = ""; farbe = ""; n0l1 = false; aufsaetze = []; aufsatz = ""; kalt = {}; vorrat = {}

# ---------------------------------------------------------------- Lichter, Spielstand, Reise
## Alles auf Anfang, auch der gespeicherte Stand
func neu() -> void:
	reset_run(); entry = "neu"; has_save = false; if not no_save and FileAccess.file_exists(save_path): DirAccess.remove_absolute(save_path)
func stand_pfad(i: int) -> String: return stand_name + ("" if i == 1 else "_%d" % i) + ".cfg"
## Der zuletzt gespielte Stand, 0 = es gibt noch keinen
func neuester() -> int:
	var r := 0; var t := -1; if no_save: return 0
	for i in range(1, STAENDE + 1): var z := FileAccess.get_modified_time(stand_pfad(i)) if FileAccess.file_exists(stand_pfad(i)) else -1; r = i if z > t else r; t = maxi(t, z)
	return r
func waehle_stand(i: int) -> void:
	stand = i; eigener = stand_pfad(i); if not test: save_path = eigener
	reset_run(); load_game()
## Fuer die Auswahl: Welt, Lichter, Spielzeit, wann zuletzt. Leer, wenn dort nichts liegt
func stand_info(i: int) -> Dictionary:
	var c := ConfigFile.new(); if no_save or c.load(stand_pfad(i)) != OK: return {}
	var n := 0; var l: Variant = c.get_value("s", "lights", {}); if l is Dictionary: for w: Variant in l: n += (l[w] as Array).size() if l[w] is Array else 0
	var w := str(c.get_value("s", "world", "insel")); return {"welt": w if WELTEN.has(w) else "insel", "lichter": n, "zeit": float(c.get_value("s", "play_time", 0.0)), "wann": FileAccess.get_modified_time(stand_pfad(i))}
func loesche_stand(i: int) -> void:
	if not no_save and FileAccess.file_exists(stand_pfad(i)): DirAccess.remove_absolute(stand_pfad(i))
func light_count(w: String) -> int: return (lights.get(w, []) as Array).size()
func has_light(w: String, id: String) -> bool: return id in lights.get(w, [])
## Aufgabe geschafft, auch wenn das Licht dafuer noch nicht eingesammelt ist. Daran haengt alles, was geloest aussehen soll (Lampe an, Tuer offen, Gespraeche)
func erledigt(w: String, id: String) -> bool: return has_light(w, id) or (w + ":" + id) in flags.get("geloest", [])
## Dasselbe ueber die Angabe quelle am Licht, fuer die Welt, in der er gerade ist
func geloest(gruppe: String) -> bool: var id: String = Lichter.QUELLE.get(world, {}).get(gruppe, ""); return id != "" and erledigt(world, id)
func merke(w: String, id: String) -> void:
	if erledigt(w, id): return
	if not flags.has("geloest"): flags["geloest"] = []
	flags.geloest.append(w + ":" + id); save_game()
func add_light(w: String, id: String) -> void:
	if has_light(w, id): return
	if not lights.has(w): lights[w] = []
	lights[w].append(id); gemerkt.erase(w + ":" + id); changed.emit(); save_game()
## Rote Muenzen: eine gemeinsame Kasse aus allen Welten, jedes Extra-Leben kostet RoteOrte.PREIS
func rote_zahl(w: String) -> int: return (rote.get(w, []) as Array).size()
func hat_rote(w: String, nr: int) -> bool: return nr in rote.get(w, [])
func rote_dazu(w: String, nr: int) -> void:
	if hat_rote(w, nr): return
	if not rote.has(w): rote[w] = []
	rote[w].append(nr); changed.emit(); _bald = 1.2
func rote_kasse() -> int:
	var n := 0; for w: String in rote: n += rote_zahl(w)
	return n - herzen.size() * RoteOrte.PREIS
func kauf_leben(w: String) -> bool:
	if w in herzen or rote_kasse() < RoteOrte.PREIS: return false
	herzen.append(w); if player: player.hp = hp_max()
	changed.emit(); save_game(); return true
func hp_max() -> int: return Nilo.HP_MAX + herzen.size()
var _bald := 0.0            ## gleich speichern: mehrere Muenzen hintereinander schreiben den Spielstand nur einmal
func hat_tipp(w: String, id: String) -> bool: return w + ":" + id in tips
## Tipp auf die Minimap setzen oder wieder herunternehmen
func merk_tipp(w: String, id: String) -> bool:
	var k := w + ":" + id; if k in gemerkt: gemerkt.erase(k); return false
	gemerkt.append(k); return true
## Anziehsachen aus den Laeden: was ihm gehoert und was er gerade traegt
var kleider: Array = []
var hut := ""
var farbe := ""
func trage(id: String) -> void:
	var a: String = Kleider.WAREN[id].art; if a == "hut": hut = "" if hut == id else id
	else: farbe = "" if farbe == id else id
	if player: player.anziehen(hut, farbe)
func traegt(id: String) -> bool: return hut == id or farbe == id
func pay(n: int) -> bool:
	if buttons < n: return false
	buttons -= n; changed.emit(); return true
func save_game() -> void:
	if no_save: return
	var c := ConfigFile.new(); for k: String in SAVED: c.set_value("s", k, get(k))
	if c.save(save_path) == OK: has_save = true; gespeichert.emit()
## Beim Schliessen und wenn das Handy die App weglegt, sind auch die Muenzen seit der letzten Laterne sicher
func _notification(w: int) -> void: if w in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED] and state in [State.PLAY, State.PAUSE] and intro_done: save_game()
const SAVED := ["world", "intro_done", "lights", "tips", "gemerkt", "rote", "herzen", "flags", "lamps", "last_lamp", "buttons", "items", "play_time", "falls", "kleider", "hut", "farbe", "n0l1", "aufsaetze", "aufsatz"]
func load_game() -> void:
	has_save = false; var c := ConfigFile.new(); if no_save or c.load(save_path) != OK: return
	for k: String in SAVED:
		var v: Variant = c.get_value("s", k, get(k)); if typeof(v) != typeof(get(k)): continue
		if k == "items": items.assign(v)
		else: set(k, v)
	aufsaetze = aufsaetze.filter(func(a: Variant) -> bool: return Aufsaetze.LISTE.has(a)); if not aufsatz in aufsaetze: aufsatz = aufsaetze[0] if not aufsaetze.is_empty() else ""
	var alt := tips.filter(func(t: Variant) -> bool: return not ":" in str(t)); tips = tips.filter(func(t: Variant) -> bool: return ":" in str(t))      # Stand von vor 1.2: ohne Welt davor
	for t: Variant in alt: for w: String in ["suess", "zirkus", "cyber"]: if Lichter.alle(w).any(func(i: Dictionary) -> bool: return i.id == str(t)) and not hat_tipp(w, str(t)): tips.append(w + ":" + str(t))
	if flags.has("zehn") and not flags.has("hilferuf"): flags.erase("zehn"); flags["gezeigt"] = 0      # Stand von vor 0.8: Da hat noch niemand vom Zirkus erzaehlt
	rote = _saubere_rote(rote); herzen = herzen.filter(func(w: Variant) -> bool: return WELTEN.has(w))
	while herzen.size() > 0 and rote_kasse() < 0: herzen.pop_back()
	has_save = true; if not WELTEN.has(world): world = "insel"
func _saubere_rote(r: Dictionary) -> Dictionary:
	var o := {}
	for w: Variant in r:
		if not WELTEN.has(w) or not r[w] is Array: continue
		o[w] = []; for n: Variant in r[w]: if n is int and n >= 0 and n < RoteOrte.SOLL and not n in o[w]: o[w].append(n)
	return o
## Testmenue: ohne Ueberfahrt gleich in eine andere Welt. wie leer = Titelbild
func sprung(w: String, wie: String) -> void:
	entry = wie; if wie != "": world = w
	state = State.CUTSCENE if wie != "" else State.TITLE; get_tree().paused = false; Engine.time_scale = 1.0; Sfx.hover(false); Sfx.music("", 0.3); player = null; move_touch = Vector2.ZERO
	if mover.is_valid(): mover.call(w); return
	get_tree().change_scene_to_file(WELTEN[w].scene)
## Laedt eine andere Welt. Laeuft im Hintergrund, solange die Anzeige die Ueberfahrt zeigt
func travel(w: String, how := "") -> void:
	var von := world; kam_von = von; entry = how; world = w; state = State.CUTSCENE; get_tree().paused = false; Engine.time_scale = 1.0; Sfx.hover(false); save_game(); if mover.is_valid(): mover.call(w); return
	var path: String = WELTEN[w].scene; var bild := hud._fahrt; bild.zeige(von, w); ResourceLoader.load_threaded_request(path); var t := Time.get_ticks_msec(); var k := []
	while true:
		var st := ResourceLoader.load_threaded_get_status(path, k); bild.fortschritt((k[0] if not k.is_empty() else 0.0) * 0.9 if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS else 1.0)
		if st != ResourceLoader.THREAD_LOAD_IN_PROGRESS and bild.da() and Time.get_ticks_msec() - t > 2400: break
		await get_tree().process_frame
	player = null; move_touch = Vector2.ZERO; get_tree().change_scene_to_packed(ResourceLoader.load_threaded_get(path))
