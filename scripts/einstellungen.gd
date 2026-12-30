class_name Einstellungen
extends VBoxContainer
## Die Knoepfe fuer Grafik, Kamera und so weiter. Es gibt sie zweimal: auf dem Titelbild und in der Pause, beide zeigen immer denselben Stand
var _alle: Array = []           ## [Knopf, was draufsteht, wann er zu sehen ist]

func bauen(hud: Hud) -> void:
	add_theme_constant_override("separation", 9)
	_knopf(hud, func() -> String: return "Grafik: " + ("Automatisch" if Game.auto_quality else ["Niedrig", "Mittel", "Hoch", "Ultra"][Game.quality]), _grafik)
	_knopf(hud, func() -> String: return "Kamera-Tempo: %d %%" % roundi(Game.sens * 100), func() -> void: Game.sens = 0.6 if Game.sens > 1.7 else Game.sens + 0.2)
	_knopf(hud, func() -> String: return "Kamera hoch/runter: " + ("umgekehrt" if Game.invert_y else "normal"), func() -> void: Game.invert_y = not Game.invert_y)
	_knopf(hud, func() -> String: return "Minimap: " + ["dreht sich mit", "Norden oben", "aus"][Game.mini], func() -> void: Game.mini = (Game.mini + 1) % 3)
	if Game.desktop(): _knopf(hud, func() -> String: return "Vollbild: " + ("an" if Game.fullscreen else "aus"), func() -> void: Game.set_fullscreen(not Game.fullscreen))
	_knopf(hud, func() -> String: return "Vibration: " + ("an" if Game.haptics else "aus"), func() -> void: Game.haptics = not Game.haptics)
	_knopf(hud, hud._sym_text, _symbole, func() -> bool: return Game.device == "pad" or Input.get_connected_joypads().size() > 0)
	texte()
func _knopf(hud: Hud, text: Callable, um: Callable, wann := Callable()) -> void:
	var b := hud._btn("", func(_b: Button) -> void: _um(um)); add_child(b); _alle.append([b, text, wann])
func _um(um: Callable) -> void: um.call(); Game.save_settings(); texte()
func _grafik() -> void:
	if Game.auto_quality: Game.auto_quality = false; Game.quality = 0
	elif Game.quality < Game.q_max(): Game.quality += 1
	else: Game.auto_quality = true
	Game.apply_quality()
func _symbole() -> void: Game.pad_pick = {"": "xbox", "xbox": "ps", "ps": "nintendo", "nintendo": ""}[Game.pad_pick]; Game.pick_pad()
func texte() -> void:
	for q: Array in _alle: (q[0] as Button).text = q[1].call(); (q[0] as Button).visible = not (q[2] as Callable).is_valid() or q[2].call()
