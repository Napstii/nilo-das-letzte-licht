class_name Aqua
extends Welt
## Aquarialand: ein riesiges Aquarium mitten im Meer. Gespielt wird fast nur unter Wasser. Miras Birnen haben den Filter verstopft, deshalb ist alles trueb.
const NOETIG := 20
const TOR := 14                   ## so viele Lichter braucht das grosse Rad am Filterwerk
const WASSER := 40.0
const RAND := 47.0
const BX := 100.0
const BZ := 80.0
var spiegel_netz: MeshInstance3D
var kugeln: Array[Wasserkugel] = []      ## schwebendes Wasser im trockenen Turm
var trocken: Array[Trockenraum] = []     ## Luft unter Wasser, mit eigenem Wasserstand

func _ready() -> void:
	lied = "aqua"; tagzeit = "aqua"; schwimmbar = true; grund("aqua"); start_yaw = PI; _boat_y = WASSER - 0.15; boat_at(Vector3(6.5, _boat_y, 70.0), 0.4); stand(Game.light_count(welt), 0.0)
	set_quality(Game.quality)
	if fast: Game.state = Game.State.PLAY; Game.cam.make_current(); Game.hud.iris_in(0.1); Sfx.music(lied); return
	Game.hud.black(0.0, 0.0); Game.state = Game.State.PLAY; Game.cam.make_current()
func _exit_tree() -> void: RenderingServer.global_shader_parameter_set("wasser", Vector4(-500, 1, 0, 0)); Sfx.tauchen(false)
func _process(dt: float) -> void:
	beat_time += dt; schaukeln(); _bild(dt)
	if Game.state == Game.State.PLAY and player: Sfx.intensity(player.velocity.length() > 3.0)

# ---------------------------------------------------------------- Wasser
static func im_becken(p: Vector3) -> bool: return absf(p.x) < BX + 0.5 and absf(p.z) < BZ + 0.5
## Filterwerk und Orgelsaal haengen hinter der Nordwand und sind ganz voll
static func im_werk(p: Vector3) -> bool: return p.z <= -BZ - 0.5 and p.z > -215.0 and p.x > -80.0 and p.x < 62.0 and p.y < 38.0
## Hier kommt kein Tageslicht hin: Filterwerk und die Gaenge unter dem Kies
static func finster(p: Vector3) -> bool: return im_werk(p) or p.y < 1.5 and im_becken(p) and p.x < -38.0 and p.z > 46.0
var _oben := Vector3.UP
func tauch(p: Vector3) -> float:
	_oben = Vector3.UP; var t := WASSER - p.y if im_becken(p) else (maxf(4.0, WASSER - p.y) if im_werk(p) else -99.0)
	for r in trocken: if r.drin(p): t = r.pegel() - p.y; break
	for k in kugeln: var d := k.tiefe(p); if d > t: t = d; _oben = (p - k.global_position).normalized() if p.distance_to(k.global_position) > 0.05 else Vector3.UP
	return t
func ober(p: Vector3) -> Vector3: tauch(p); return _oben
func kamera_ort(o: Vector3) -> Vector3:
	if not im_becken(o) or player == null: return o
	var unten := tauch(player.global_position + Vector3.UP * 0.62) > 1.3; var d := o.y - WASSER; if absf(d) > 0.40: return o
	o.y = WASSER + (-0.40 if unten else 0.40); return o
func tief(p: Vector3) -> float: return -1.3 if not im_becken(p) and not im_werk(p) else -99999.0
func spiegel(p: Vector3) -> float: return WASSER if im_becken(p) else -1.0

# ---------------------------------------------------------------- Hinweise
func _merk(t: String, sek := 3.5) -> void:
	if t == "": return
	Game.hint.emit(t); await get_tree().create_timer(sek, false).timeout; if Game.hud._note_raw == t: Game.hint.emit("")
func merk_text(was: String, a := 0, b := 0) -> void:
	match was:
		"ring_fehlt": _merk("Du hast einen Ring ausgelassen!\nDer nächste leuchtet blau.", 2.5)
		"turbo_weg": _merk("@Turbo@Hey, wo willst du denn hin?\nDas Rennen geht da lang!", 3.0)
		"turbo_sieg": _merk("@Turbo@" + (["Okay, okay, du warst schneller. Aber ich hab mich\nauch nur halb aufgezogen!", "Das gibt's doch nicht! Ich war ganz aufgezogen!\nDu bist echt der Schnellste hier."][a] if b == 1 else "Schon wieder du! Ich muss dringend\nmehr trainieren."), 4.5)
		"turbo_verloren": _merk("@Turbo@" + ("Erster! Mach dir nichts draus,\ngegen mich verliert hier jeder." if a == 0 else "Tja, ganz aufgezogen schlägt mich keiner.\nNoch mal?"), 4.0)
func tarnung_auf(nr: int, n: int) -> void: _merk("@%s@%s" % [Tarnkrake.WER[nr], Tarnkrake.SPRUCH[nr]] if n < 5 else "@%s@Jetzt hast du uns alle! Wir gehen nach Hause,\nMama spielt bestimmt noch." % Tarnkrake.WER[nr], 3.6)

# ---------------------------------------------------------------- Sicht
var klar := 0.0
var _unter := -1.0
var _dunkel := 0.0
var _alt := Vector3(-9, -9, -9)
func klar_soll(n: int) -> float: return 1.0 if Game.flags.has("aqua_fest") else 0.92 * pow(clampf(n / float(NOETIG), 0.0, 1.0), 0.7)
func stand(n: int, sek: float) -> void:
	Sfx.wach(lied, clampf((n - 2) / 14.0, 0.0, 1.0)); if sek <= 0.0: klar = klar_soll(n); return
	create_tween().tween_property(self, "klar", klar_soll(n), sek).set_trans(Tween.TRANS_SINE)
## Je nachdem, wo die Kamera ist: ueber Wasser Mittag, unter Wasser die Farbe des Beckens, im Filterwerk dunkel
func _bild(dt: float) -> void:
	var c := get_viewport().get_camera_3d(); if c == null: return
	var o := c.global_position; var u := 1.0 if tauch(o) > 0.0 else 0.0; var werk := 1.0 if finster(o) else 0.0
	if u != _unter: Sfx.tauchen(u > 0.5)
	_dunkel = move_toward(_dunkel, werk, dt * 1.6) if _unter >= 0.0 else werk; _unter = u; var j := Vector3(u, klar, _dunkel); if j.is_equal_approx(_alt): return
	_alt = j; var z: Dictionary
	if u < 0.5: z = Look._voll("aqua")
	else: z = _misch(_misch(Look._voll("aqua_trueb"), Look._voll("aqua_klar"), klar), Look._voll("aqua_dunkel"), _dunkel)
	if look._tw: look._tw.kill()
	look._apply(z); var w := _misch(Look._voll("aqua_trueb"), Look._voll("aqua_klar"), klar) if u < 0.5 else z; var f: Color = w.fog; look.env.fog_aerial_perspective = 0.0 if u > 0.5 else 0.45; look.env.fog_sun_scatter = 0.0 if u > 0.5 else 0.18; look.env.volumetric_fog_albedo = f.lerp(Color.WHITE, 0.25) if u > 0.5 else Color.WHITE
	RenderingServer.global_shader_parameter_set("wasser", Vector4(WASSER, klar, 1.0 - _dunkel, u)); var l := f.srgb_to_linear(); RenderingServer.global_shader_parameter_set("wasser_trueb", Vector4(l.r, l.g, l.b, w.dens))
static func _misch(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var z := {}
	for q: String in b: z[q] = (a[q] as Vector3).slerp(b[q], k) if q == "dir" else lerp(a[q], b[q], k)
	return z
