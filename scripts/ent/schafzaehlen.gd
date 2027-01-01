class_name Schafzaehlen
extends Node3D
## Schafe zaehlen. Nilo steht in der Zaehlbude, die Schafe springen ueber den Zaun. Danach stellen sich vier Schafe mit Zahlen auf, er huepft auf das richtige.
## Stufe 1: drei Runden. Stufe 2: alle achtundvierzig, und zwei Dinge auf einmal zaehlen.
const ZAUN := Vector3(0, 0, 9.0)
const ENDE := 12.5
const FRAGEN := {"alle": "alle Schafe, die über den Zaun springen", "schwarz": "nur die schwarzen Schafe", "muetze": "nur die Schafe mit Mütze", "brille": "nur die Schafe mit Brille"}
const WER := {"alle": "Schafe sind gesprungen", "schwarz": "schwarze Schafe", "muetze": "Schafe mit Mütze", "brille": "Schafe mit Brille"}
enum Z { AUS, ANSAGE, LAUF, FRAGE, WARTE }
class Schaf:
	var m: Node3D; var a: AnimationPlayer; var x := 0.0; var v := 0.0; var spur := 0.0; var da := false; var schwarz := false; var muetze := false; var brille := false; var kehrt := -1.0; var an := ""; var gezaehlt := false
var z := Z.AUS
var runde := 0
var stufe := 0
var zahl := {}                         ## was wirklich gesprungen ist
var _plan: Array = []                  ## [Zeit, Richtung, Spur, schwarz, muetze, brille, kehrt um]
var _herde: Array[Schaf] = []
var _t := 0.0
var _tempo := 4.2
var _frage := ""
var _offen: Array = []                 ## was in dieser Runde noch gefragt wird
var _tafeln: Array[Node3D] = []
var _k: Schalter
func _ready() -> void:
	add_child(Ent.glb("zaehlbude")); var f := Ent.glb("sprungzaun"); f.position = ZAUN; f.rotation.y = 1.25; add_child(f)
	for s in [-1, 1]:
		var b := Ent.glb("barrikade"); b.position = _auf(ZAUN + Vector3(s * (ENDE + 0.6), 0, 1.4)); b.rotation.y = s * 1.3; b.scale = Vector3.ONE * 1.35; add_child(b); var c := Ent.glb("barrikade"); c.position = _auf(ZAUN + Vector3(s * (ENDE + 0.9), 0, -2.2)); c.rotation.y = s * 1.75; c.scale = Vector3.ONE * 1.3; add_child(c)
	_k = Schalter.new(); _k.model = "kissenknopf"; _k.gruppe = "-"; _k.scale = Vector3.ONE * 0.62; _k.position = Vector3(-1.15, 0.67, -0.7); add_child(_k); _k.gedrueckt.connect(los); stufe = 1 if gewonnen(0) else 0
## auf den Boden gestellt, der Hang geht mit
func _auf(q: Vector3, h := 0.0) -> Vector3: var w := to_global(q); var y: float = (get_parent() as Welt).boden.hoehe(w.x, w.z, 3.0); q.y = (y - global_position.y if y > -50.0 else 0.0) + h; return q
func gewonnen(i: int) -> bool: return Game.erledigt("traum", ["schaf1", "schaf4"][i])
func drin() -> bool: var l := to_local(Game.player.global_position); return absf(l.x) < 2.4 and absf(l.z) < 2.0 and l.y > 0.2
func kamera() -> Array: return [to_global(Vector3(-1.2, 5.4, -6.2)), to_global(Vector3(0.6, 1.0, 9.0)), 58.0]
func los() -> void:
	if z != Z.AUS: return
	stufe = 1 if gewonnen(0) else 0; runde = 0; _starte()
func _starte() -> void:
	z = Z.ANSAGE; _t = 0.0; zahl = {"alle": 0, "schwarz": 0, "muetze": 0, "brille": 0}; _plane(); Game.cam.fest = kamera
	Game.level.merk_text("schaf_ansage", stufe, runde); Sfx.play("bell", -4)
func _plane() -> void:
	_plan.clear(); var n: int = [14, 20, 22][runde] + randi_range(0, 4) if stufe == 0 else 48; var quote: float = 0.42; _tempo = [3.9, 4.7, 4.9][runde] if stufe == 0 else 5.2
	var ab: float = [1.25, 0.95, 0.95][runde] if stufe == 0 else 0.80; var t := 0.4; var beide := stufe == 1 or runde == 2
	for i in n:
		var ri := -1 if beide and randf() < 0.45 else 1; _plan.append([t, ri, randf_range(-1.1, 1.1), randf() < quote and (stufe == 1 or runde == 1 or randf() < 0.4), randf() < (0.45 if stufe == 1 or runde == 2 else 0.25), randf() < 0.4, (stufe == 1 or runde == 0) and randf() < 0.16]); t += ab * randf_range(0.35, 1.65)
	_offen = [["alle"], ["schwarz"], ["muetze"]][runde].duplicate() if stufe == 0 else ["schwarz", "muetze"]
func _ende(text := "") -> void:
	z = Z.AUS; _raeume(); _k.loese(); if Game.cam.fest == kamera: Game.cam.fest = Callable(); Game.cam.snap(global_rotation.y + PI)
	if text != "": Game.level.merk_text(text)
func _raeume() -> void:
	for s in _herde: s.da = false; s.m.visible = false
	for q in _tafeln: q.queue_free()
	_tafeln.clear()
func _hol() -> Schaf:
	for s in _herde: if not s.da: return s
	var s := Schaf.new(); s.m = Ent.glb("schaf"); add_child(s.m); s.a = s.m.find_child("AnimationPlayer", true, false); _herde.append(s); return s
static var _stoff := {}
## Aus dem weissen Schaf wird mit anderen Stoffen das schwarze
func _farbe(s: Schaf) -> void:
	var m := s.m.find_child("schaf", true, false) as MeshInstance3D
	if _stoff.is_empty():
		var q := Ent.glb("schaf_schwarz"); var w := q.find_child("schaf_schwarz", true, false) as MeshInstance3D; if w == null: w = q.find_children("*", "MeshInstance3D", true, false)[0]
		for i in w.mesh.get_surface_count(): _stoff[i] = w.mesh.surface_get_material(i)
		q.free()
	for i in m.mesh.get_surface_count(): m.set_surface_override_material(i, _stoff.get(i) if s.schwarz else null)
	for t: String in ["muetze", "brille", "schleife", "socke1", "socke2", "socke3", "socke4"]: var n := s.m.find_child(t, true, false) as Node3D; if n: n.visible = (t == "muetze" and s.muetze) or (t == "brille" and s.brille) or (t == "schleife" and hash(s.spur) % 3 == 0) or (t.begins_with("socke") and hash(s.spur) % 4 == 0)
func _spiel(s: Schaf, a: String, tempo := 1.0) -> void:
	if s.an == a: return
	s.an = a; s.a.play(a, 0.12, tempo)
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or z == Z.AUS: return
	_t += dt
	if p._dead or (z in [Z.ANSAGE, Z.LAUF] and not drin()) or (z in [Z.FRAGE, Z.WARTE] and to_local(p.global_position).length() > 22.0): _ende("schaf_weg" if not p._dead else ""); return
	match z:
		Z.ANSAGE: if _t > 3.4: z = Z.LAUF; _t = 0.0; Game.hint.emit("")
		Z.LAUF:
			while not _plan.is_empty() and _plan[0][0] <= _t: _rein(_plan.pop_front())
			var noch := false; for s in _herde: if s.da: noch = true; _lauf(s, dt)
			if not noch and _plan.is_empty(): _frag()
		Z.FRAGE: _antworten(p, dt)
func _rein(q: Array) -> void:
	var s := _hol(); s.da = true; s.v = _tempo * q[1] * randf_range(0.92, 1.10); s.x = -ENDE * q[1]; s.spur = q[2]; s.schwarz = q[3]; s.muetze = q[4]; s.brille = q[5]; s.kehrt = 1.0 if q[6] else -1.0; s.gezaehlt = false; s.an = ""; s.m.visible = true; s.m.scale = Vector3.ONE * 1.25; s.m.rotation = Vector3(0, PI / 2 * signf(s.v), 0); _farbe(s); _spiel(s, "lauf", 1.0); s.a.advance(randf()); _lauf(s, 0.0); s.m.reset_physics_interpolation()
func _lauf(s: Schaf, dt: float) -> void:
	var r := signf(s.v); var rel := s.x * r
	if s.kehrt > 0.0 and rel > -2.1:                                   # bleibt vor dem Zaun stehen, ueberlegt und laeuft zurueck
		s.kehrt -= dt; _spiel(s, "idle"); if s.kehrt > 0.0: _setz(s, 0.0); return
		s.kehrt = -2.0; s.v = -s.v; _spiel(s, "lauf"); r = -r
	s.x += s.v * dt; rel = s.x * r; var h := 0.0; var weit := 2.0
	if s.kehrt > -1.5 and absf(rel) < weit:
		h = 1.75 * (1.0 - (rel / weit) * (rel / weit)); if s.an != "sprung": _spiel(s, "sprung"); Sfx.at("hoppla", s.m.global_position, -8, 0.15, 1.2)
	elif s.an == "sprung": _spiel(s, "lauf"); Sfx.at("stomp", s.m.global_position, -12, 0.1, 1.3); Fx.burst("dust", s.m.global_position, 0.4)
	if s.kehrt > -1.5 and not s.gezaehlt and rel > 0.0:
		s.gezaehlt = true; zahl.alle += 1; zahl.schwarz += 1 if s.schwarz else 0; zahl.muetze += 1 if s.muetze else 0; zahl.brille += 1 if s.brille else 0
	_setz(s, h); s.m.rotation.y = lerp_angle(s.m.rotation.y, PI / 2 * r, 1.0 - exp(-dt * 9.0)); if s.x * r > ENDE: s.da = false; s.m.visible = false
func _setz(s: Schaf, h: float) -> void: s.m.position = _auf(ZAUN + Vector3(s.x, 0, s.spur * 2.0), h)
func _frag() -> void:
	z = Z.FRAGE; _t = 0.0; _frage = _offen.pop_front(); Game.cam.fest = Callable(); Game.cam.snap(global_rotation.y + PI); var r: int = zahl[_frage]; var v := randi_range(0, 3); var w: Array = [r - v, r - v + 1, r - v + 2, r - v + 3]; if w[0] < 0: w = w.map(func(q: int) -> int: return q - int(w[0]))
	Game.level.merk_text("schaf_frage_" + _frage)
	for i in 4:
		var s := Ent.glb("schaf"); s.scale = Vector3.ONE * 1.35; s.position = _auf(Vector3(-4.8 + i * 3.2, 0, 6.6)); s.rotation.y = 0.0; add_child(s); s.rotation.y = PI; s.set_meta("zahl", w[i]); _tafeln.append(s); var a := s.find_child("AnimationPlayer", true, false) as AnimationPlayer; a.play("idle"); a.advance(i * 0.37)
		for t: String in ["muetze", "brille", "schleife", "socke1", "socke2", "socke3", "socke4"]: (s.find_child(t, true, false) as Node3D).visible = false
		var ta := Ent.glb("zahltafel"); ta.position = Vector3(0, 0.34, 0.62); s.add_child(ta); var l := Label3D.new(); l.text = str(w[i]); l.font = load("res://assets/fonts/CaveatBrush.ttf"); l.font_size = 200; l.pixel_size = 0.0021; l.modulate = Color(0.95, 0.94, 0.88); l.outline_size = 0; l.shaded = true; l.position = Vector3(0, 0.27, 0.050); ta.add_child(l)
		s.scale = Vector3.ONE * 0.05; var tw := create_tween(); tw.tween_interval(i * 0.10); tw.tween_property(s, "scale", Vector3.ONE * 1.35, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func _antworten(p: Nilo, _dt: float) -> void:
	if _t < 0.9: return
	for s in _tafeln:
		var d := to_local(p.global_position) - s.position; if Vector2(d.x, d.z).length() < 1.05 and d.y > 0.7 and d.y < 2.1 and p.velocity.y < 0.5 and not p.is_on_floor(): p.bounce(2.2); _wahl(s); return
func _wahl(s: Node3D) -> void:
	z = Z.WARTE; var w: int = s.get_meta("zahl"); var gut: bool = w == int(zahl[_frage]); Sfx.at("stomp", s.global_position, -4, 0.05, 1.2); (s.find_child("AnimationPlayer", true, false) as AnimationPlayer).play("sprung")
	if gut: Sfx.play("bereit", -2); Fx.burst("konfetti", s.global_position + Vector3.UP * 1.5, 1.3)
	else: Sfx.play("daneben", -2)
	if not gut: Game.level.merk_text("schaf_falsch_" + _frage, zahl[_frage])
	elif not _offen.is_empty(): Game.level.merk_text("schaf_richtig", 0)
	elif stufe == 0 and runde < 2: Game.level.merk_text("schaf_richtig", 1)
	else: Game.level.merk_text("schaf_fertig", stufe)
	await get_tree().create_timer(2.6, false).timeout
	if z != Z.WARTE or not is_inside_tree(): return
	_raeume()
	if gut and not _offen.is_empty(): _frag(); return
	if gut and (stufe == 1 or runde == 2): z = Z.AUS; _k.loese(); Game.level.fertig(["schafe", "schafe_alle"][stufe]); return
	if gut: runde += 1
	# Zurueck an das Pult: erst wenn er wieder in der Bude steht, geht es weiter
	Game.level.merk_text("schaf_zurueck"); while is_inside_tree() and not p_drin(): await get_tree().physics_frame; if z != Z.WARTE: return
	if is_inside_tree() and z == Z.WARTE: _starte()
func p_drin() -> bool: return Game.player != null and drin() and Game.player.is_on_floor()
