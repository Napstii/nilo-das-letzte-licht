class_name Tastatur
extends Node3D
## Riesige Tastatur. Jede Taste, auf der Nilo nach einem Sprung landet, tippt ihren Buchstaben auf den Bildschirm.
const REIHEN := ["QWERTZUIOPÜ", "ASDFGHJKLÖÄ", "YXCVBNM"]
const MASS := 3.5
const FRAGEN := [["Was hat vier Beine und kann\ntrotzdem nicht laufen?", "TISCH"], ["Es hängt draußen am Haken und\nwird nass, damit du trocken bleibst.", "SCHIRM"], ["Je mehr man davon wegnimmt,\ndesto größer wird es.", "LOCH"]]
const WOERTER := ["LICHT", "NACHT", "ROBOT"]
var tasten: Array[Taste] = []
var wort := "LICHT"
var getippt := ""
var stufe := 0                         ## 0 = das Wort, 1..3 = Tippis Fragen, 4 = alles fertig, nur noch zum Spielen
var _l: Label3D
var _o: Label3D
var _sperre := 0.0
var _letzte: Taste
var _war := true
func _ready() -> void:
	for r in REIHEN.size(): for i in REIHEN[r].length(): _taste(REIHEN[r][i], Vector3((i - 5) * MASS + r * 0.9, 0, r * MASS), "taste")
	_taste("ESC", Vector3(-6.45 * MASS, 0, 0), "taste_mittel"); _taste("ENTER", Vector3(4.2 * MASS + 1.8, 0, 2 * MASS), "taste_breit")
	var m := Ent.glb("monitor"); m.position = Vector3(0, 0, -9.0); add_child(m); m.name = "Monitor"; for s: MeshInstance3D in m.find_children("schirm*", "MeshInstance3D", true, false): s.set_instance_shader_parameter("an", 0.0)
	_o = Ziffernschirm.schrift("", 138, Color(0.55, 0.8, 1.0), "VT323"); _o.pixel_size = 0.0085; _o.position = Vector3(0, 9.3, -8.45); add_child(_o); _l = Ziffernschirm.schrift("", 390, Color(0.25, 1.0, 0.75), "VT323"); _l.pixel_size = 0.0085; _l.position = Vector3(0, 6.3, -8.35); add_child(_l); _stand.call_deferred()
func _taste(t: String, p: Vector3, m: String) -> void: var q := Taste.new(); q.zeichen = t; q.model = m; q.position = p; add_child(q); tasten.append(q)
func _stand() -> void:
	stufe = 0 if not Game.erledigt(Game.world, "taste1") else (4 if Game.erledigt(Game.world, "taste2") else maxi(1, stufe)); if stufe == 1 and not Game.flags.has("tippi_da"): stufe = 4
	_aufgabe()
func fragen() -> void: Game.flags["tippi_da"] = true; if stufe == 4 and not Game.erledigt(Game.world, "taste2"): stufe = 1; _aufgabe()
func _aufgabe() -> void:
	getippt = ""; if stufe == 0: wort = WOERTER[0]; _o.text = "Schreib das hier:  " + wort
	elif stufe < 4: wort = FRAGEN[stufe - 1][1]; _o.text = "Frage %d von 3:  %s" % [stufe, FRAGEN[stufe - 1][0]]
	else: wort = ""; _o.text = "Freies Tippen"
	_zeig()
func _zeig() -> void: _l.modulate = Color(0.4, 1.6, 1.2); _l.text = getippt if wort == "" else " ".join(range(wort.length()).map(func(i: int) -> String: return getippt[i] if i < getippt.length() else "_"))
func tippt(t: Taste) -> void:
	Sfx.at("tippen", t.global_position, 0, 0.05); t.druck(); if _sperre > 0.0: return
	if wort == "":
		if t.zeichen == "ESC": getippt = ""
		elif t.zeichen != "ENTER": getippt = (getippt + t.zeichen).right(9)
		_zeig(); return
	if t.zeichen == "ESC" or t.zeichen == "ENTER": getippt = ""; _zeig(); return
	if t.zeichen == wort[getippt.length()]:
		getippt += t.zeichen; t.leuchte(true); Sfx.play("coin", -3, 0.0, 0.7 + 0.07 * getippt.length()); _zeig(); if getippt == wort: _voll()
		return
	_sperre = 0.9; t.leuchte(false); _l.text = getippt + t.zeichen; _l.modulate = Color(2.0, 0.25, 0.2); Sfx.play("daneben", -5); Game.cam.shake(0.15); await get_tree().create_timer(0.9, false).timeout; getippt = ""; _zeig()
func _voll() -> void:
	_sperre = 2.4; Sfx.play("bereit"); Fx.burst("konfetti", Game.player.global_position + Vector3.UP, 1.4); if stufe == 0: Game.level.fertig("wort")
	elif stufe == 3: Game.level.fertig("raetsel")
	await get_tree().create_timer(2.2, false).timeout; stufe = 4 if stufe in [0, 3] else stufe + 1; if stufe == 4 and Game.flags.has("tippi_da") and not Game.erledigt(Game.world, "taste2") and wort != FRAGEN[2][1]: stufe = 1
	_aufgabe()
func _physics_process(dt: float) -> void:
	_sperre -= dt; var p := Game.player; if p == null or global_position.distance_to(p.global_position) > 45.0: return
	var on := p.is_on_floor(); if on and not _war and Game.state == Game.State.PLAY and not p._dead: for t in tasten: if t.drauf(p.global_position): tippt(t); break
	_war = on
class Taste extends StaticBody3D:
	var zeichen := "A"
	var model := "taste"
	var _m: Node3D
	var _b := 3.3
	func _ready() -> void:
		collision_layer = 1; _m = Ent.glb(model); add_child(_m); _b = {"taste_breit": 10.5, "taste_mittel": 5.1}.get(model, 3.3); Ent.box(self, Vector3(_b + 0.12, 0.9, 3.42), Vector3(0, 0.45, 0)); var b := Ent.glb("buchst_" + {"Ä": "AE", "Ö": "OE", "Ü": "UE"}.get(zeichen, zeichen)); b.position.y = 0.905; _m.add_child(b)
	func drauf(p: Vector3) -> bool: var d := p - global_position; return absf(d.x) < _b * 0.5 - 0.05 and absf(d.z) < 1.6 and absf(d.y - 0.9) < 0.4
	func druck() -> void: var t := create_tween(); t.tween_property(_m, "position:y", -0.28, 0.06); t.tween_property(_m, "position:y", 0.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Fx.burst("dust", global_position + Vector3.UP * 0.9, 0.6)
	func leuchte(gut: bool) -> void: Fx.ring(global_position + Vector3.UP * 0.95, 2.2, 0.5, Color(0.2, 1.0, 0.5) if gut else Color(1.0, 0.15, 0.1))
