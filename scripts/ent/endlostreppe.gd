class_name Endlostreppe
extends Traumraum
## Ein Flur, hinter dem immer wieder derselbe Flur kommt. Ist alles wie beim ersten Mal, geht es hinauf; stimmt etwas nicht, geht es hinunter. Sechsmal richtig, dann ist man oben.
const ZIEL := 6
const HIN := -2.16                       ## Rueckwand
const LEICHT := ["schaf", "loeffel", "lampen", "teppich", "ohne", "stuhl", "schirme", "tausch", "nacht"]
const SCHWER := ["mond", "uhr", "klinke", "vase", "haus", "schild", "nacht", "steil"]
var stock := 0
var falsch := ""
var _rest: Array = []                    ## Fehler, die noch nicht dran waren
var _sachen: Node3D
var _zeiger: Array[Node3D] = []
var _tick := 0.0
var _lampen: Array[OmniLight3D] = []
var _kam := Vector3.ZERO
var _letzte := 0                         ## wie oft hintereinander alles stimmte oder nicht
var oben := false
func _init() -> void: regel = "Schau dir den Flur genau an.\nIst im nächsten alles genauso, geh die Treppe hinauf.\nHat sich etwas verändert, geh hinunter."
func grenze() -> float: return 40.0
func start_ort() -> Vector3: return global_position + Vector3(1.4, 0.1, -0.5)
func _bau() -> void:
	add_child(Ent.glb("flur")); for b: StaticBody3D in find_children("*", "StaticBody3D", true, false): b.add_to_group("glatt")
	wand(Vector3(30, 20, 0.5), Vector3(0, 2, 1.95)); wand(Vector3(30, 20, 0.5), Vector3(0, 2, -1.25)); wand(Vector3(0.5, 20, 5), Vector3(12.6, 2, 0)); wand(Vector3(0.5, 20, 5), Vector3(-12.6, 2, 0)); wand(Vector3(13, 0.5, 5), Vector3(0, 6.2, 0))
	for x in [-3.1, 3.1]: _lampen.append(lampe(Vector3(x, 3.9, 0.6), Color(1.0, 0.80, 0.55), 9.0, 2.6))
	lampe(Vector3(0, 4.0, 9.0), Color(0.80, 0.84, 1.0), 26.0, 1.1); lampe(Vector3(9.0, 6.4, 1.4), Color(1.0, 0.8, 0.6), 7.0, 1.2); lampe(Vector3(-9.0, 1.0, 1.4), Color(1.0, 0.8, 0.6), 7.0, 1.2)
func _neu() -> void: oben = Game.geloest("treppe"); stock = ZIEL if oben else 0; falsch = ""; _rest = []; _letzte = 0; _stell_auf()
func _sach(n: String, p: Vector3, y := 0.0) -> Node3D: return glb(n, p, y, 1.0, _sachen)
func _stell_auf() -> void:
	if _sachen: _sachen.free()
	_sachen = Node3D.new(); add_child(_sachen); var f := falsch
	_sach("flur_bild0x" if f == "schaf" else ("flur_bild2" if f == "tausch" else "flur_bild0"), Vector3(-4.7, 3.1, HIN)); var mo := _sach("flur_bild1", Vector3(-0.75, 3.15, HIN)); if f == "mond": mo.rotation.z = PI
	_sach("flur_bild3" if f == "haus" else ("flur_bild0" if f == "tausch" else "flur_bild2"), Vector3(5.3, 3.1, HIN)); _sach("flur_kommode", Vector3(-2.7, 0, -1.72)); _sach("flur_loeffel" if f == "loeffel" else "flur_blumen", Vector3(-3.25 if f == "vase" else -2.15, 1.63, -1.75))
	if f != "schirme": _sach("flur_schirme", Vector3(-4.75, 0, -1.75))
	var st := _sach("flur_stuhl", Vector3(3.3, 0, -1.72)); if f == "stuhl": st.position = Vector3(3.3, 5.45, -1.6); st.rotation.z = PI
	_sach("flur_fensterx" if f == "nacht" else "flur_fenster", Vector3(3.4, 3.25, HIN)).scale = Vector3.ONE * 0.78; _sach("flur_tuerx" if f == "klinke" else "flur_tuer", Vector3(1.3, 0, HIN)); if f != "ohne": _sach("flur_teppichx" if f == "teppich" else "flur_teppich", Vector3(0, 0.005, 0.35), 0.0)
	for x in [-3.1, 3.1]: _sach("flur_lampex" if f == "lampen" else "flur_lampe", Vector3(x, 5.76, 0.2))
	for o in _lampen: o.light_color = Color(0.55, 1.0, 0.62) if f == "lampen" else Color(1.0, 0.80, 0.55)
	var u := _sach("flur_uhr", Vector3(-2.7, 3.55, HIN)); _zeiger = [u.find_child("gross", true, false), u.find_child("klein", true, false)]; _zeiger[0].rotation.z = -1.2; _zeiger[1].rotation.z = 2.3
	var s := _sach("flur_schild", Vector3(1.3, 4.35, HIN)); if f == "schild": s.rotation.z = PI
	var l := Label3D.new(); l.font = load("res://assets/fonts/LilitaOne.ttf"); l.text = "Ganz oben" if oben else "Stock %d" % stock; l.font_size = 84; l.pixel_size = 0.0045; l.modulate = Color(0.96, 0.92, 0.82); l.outline_size = 0; l.shaded = true; l.position = Vector3(0, 0, 0.145); s.add_child(l)
	if f == "steil": _sachen.get_child(0).rotation.z = 0.20
func _lauf(dt: float) -> void:
	var p := Game.player; var q := to_local(p.global_position); _tick += dt
	if _tick > 0.5: _tick = 0.0; var v := 1.0 if falsch == "uhr" else -1.0; _zeiger[0].rotation.z += v * TAU / 30.0; _zeiger[1].rotation.z += v * TAU / 360.0; Sfx.at("tick", _zeiger[0].global_position, -19, 0.0)
	if oben: p.global_position.x = global_position.x + clampf(q.x, -11.0, 11.0)
	elif q.x > 11.0: _weiter(true)
	elif q.x < -11.0: _weiter(false)
	if absf(q.x - 1.3) < 0.7 and q.z < -0.62 and absf(q.y) < 0.5 and Game.move_input().y < -0.3: raus()
func richtig(hoch: bool) -> bool: return hoch == (falsch == "")
func _weiter(hoch: bool) -> void:
	_zu = true; var p := Game.player; var gut := richtig(hoch); var v := p.velocity; p.st = Nilo.S.LOCK; p._still = true; Game.hud.black(1.0, 0.13); await get_tree().create_timer(0.2, false).timeout
	if gut: stock += 1
	else: stock = 0
	if stock >= ZIEL: oben = true; falsch = ""
	elif stock == 0: falsch = ""
	else: _wuerfel()
	_stell_auf(); var y := -PI * 0.5 if not hoch else PI * 0.5; p._still = false; p.teleport(global_position + (Vector3(-10.4, -3.0, 0) if hoch else Vector3(10.4, 3.5, 0)) + Vector3.UP * 0.25, y); p.velocity = Vector3(v.x, 0, 0); p.st = Nilo.S.NORMAL; _stell(100.0); _zu = false; Sfx.play("bereit" if gut else "daneben", -9); Game.hud.black(0.0, 0.25)
	if oben: Game.level.fertig("treppe")
	elif not gut: Game.level.merk_text("treppe_null")
	elif stock == ZIEL - 1: Game.level.merk_text("treppe_noch")
## Kommt jetzt ein Fehler, und welcher? Nie dreimal hintereinander dasselbe Ergebnis, kein Fehler doppelt
func _wuerfel() -> void:
	var fehler := randf() < 0.62
	if _letzte >= 2: fehler = false
	elif _letzte <= -2: fehler = true
	_letzte = (maxi(_letzte, 0) + 1) if fehler else (mini(_letzte, 0) - 1); if not fehler: falsch = ""; return
	var liste: Array = (LEICHT if stock < 3 else SCHWER).filter(func(s: String) -> bool: return not s in _rest); falsch = liste.pick_random(); _rest.append(falsch); if _rest.size() > 5: _rest.pop_front()
func kamera() -> Array: return [global_position + _kam, global_position + Vector3(_kam.x, _kam.y - 0.55, 0), 38.0]
func _stell(dt: float) -> void: var q := to_local(Game.player.global_position); _kam = _kam.lerp(Vector3(clampf(q.x * 0.72, -7.6, 7.6), 3.05 + (clampf((absf(q.x) - 6.0) / 5.76, 0.0, 1.0) * 4.0 * signf(q.x)) * 0.8, 13.4), 1.0 - exp(-dt * 5.0))
