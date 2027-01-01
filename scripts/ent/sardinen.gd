class_name Sardinen
extends Node3D
## Acht Oelsardinen schwimmen kreuz und quer und hauen vor jedem Hupen ab. Ziel ist die offene Dose: Wer ueber der Oeffnung landet, rutscht hinein.
const INNEN := Vector2(3.5, 2.2)          ## halbe Oeffnung der Dose
const OBEN := 2.3
@export var gruppe := "sardinen"
@export var zahl := 8
@export var weit := 15.0
@export var hoch := 13.0
class Fisch:
	extends Node3D
	var v := Vector3.ZERO
	var drin := false
	var t := 0.0
	var ziel := Vector3.ZERO
	var zt := 0.0
	var m: Node3D
	var sw: Node3D
	var schreck := 0.0
	var besitzer: Sardinen
	var nr := 0
	func mitte() -> Vector3: return global_position
	func hupe(von: Vector3, d: float) -> void: besitzer.scheuch(self, von, d)
var _f: Array[Fisch] = []
var _warnt := 0.0
func _ready() -> void:
	var da := Game.geloest(gruppe)
	for i in zahl:
		var f := Fisch.new(); f.besitzer = self; f.nr = i; f.m = Ent.glb("sardine%d" % (i % 2)); f.add_child(f.m); f.sw = f.m.find_child("schwanz", true, false); add_child(f); f.t = i * 0.7; var a := TAU * i / zahl; f.position = Vector3(cos(a) * (8.0 + 2.5 * (i % 3)), 4.5 + 1.6 * (i % 4), sin(a) * (7.0 + 2.0 * (i % 2))); f.ziel = f.position; f.add_to_group("hupbar"); _f.append(f)
		if da: _rein(f, false)
func drin() -> int: return _f.filter(func(f: Fisch) -> bool: return f.drin).size()
func platz(i: int) -> Vector3: return Vector3(-3.0 + (i % 4) * 2.0, 0.85 + 0.55 * (i / 4), 0.35 - 0.7 * (i % 2))
func scheuch(f: Fisch, von: Vector3, d: float) -> void:
	if f.drin: return
	var w := f.global_position - von; if w.length() < 0.1: w = Vector3.UP
	f.v = global_basis.inverse() * w.normalized() * lerpf(13.5, 6.5, d / Blubberhupe.WEIT); f.schreck = 1.15; f.ziel = f.position + f.v * 0.6; f.zt = 2.0; Fx.burst("blubber", f.global_position, 0.7)
func _rein(f: Fisch, laut := true) -> void:
	f.drin = true; f.remove_from_group("hupbar"); var z := platz(f.nr)
	if not laut: f.position = z; f.m.rotation = Vector3(0, PI if f.nr % 2 else 0.0, 0); return
	var t := create_tween(); t.tween_property(f, "position", z + Vector3.UP * 1.0, 0.28); t.tween_property(f, "position", z, 0.25).set_trans(Tween.TRANS_BOUNCE); f.m.rotation.x = 0.0; var t2 := create_tween(); t2.tween_property(f.m, "rotation:y", PI if f.nr % 2 else 0.0, 0.5)
	Sfx.at("dose", f.global_position, -6, 0.05, 1.3); Sfx.play("coin", -2, 0.0, 0.6 + drin() * 0.05); Fx.burst("blubber", f.global_position, 1.4); Game.hud.zaehler(drin(), zahl)
	if drin() >= zahl: Game.level.fertig(gruppe)
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or p.global_position.distance_to(global_position) > 75.0: return
	_warnt -= dt; var np := to_local(p.schwimm.mitte())
	for f in _f:
		f.t += dt
		if f.drin: f.sw.rotation.y = 0.18 * sin(f.t * 2.0); continue
		f.schreck = maxf(0.0, f.schreck - dt); f.zt -= dt; var o := f.position
		if f.schreck <= 0.0:
			if f.zt <= 0.0 or o.distance_to(f.ziel) < 0.8: f.zt = randf_range(2.5, 5.0); var a := randf() * TAU; var r := randf_range(5.0, weit); f.ziel = Vector3(cos(a) * r, randf_range(maxf(3.6, OBEN + 0.8), hoch), sin(a) * r)
			var w := (f.ziel - o).normalized() * 1.9; var n := o - np; if n.length() < 2.6: w += n.normalized() * 2.6
			if Vector2(o.x, o.z).length() < 5.6 and o.y < 6.0: w += Vector3(o.x, 1.5, o.z).normalized() * 1.0     # freiwillig geht da keiner hinein
			f.v = f.v.lerp(w, 1.0 - exp(-dt * 2.2))
		else:
			f.v *= exp(-dt * 0.75); var zu := Vector3(0, OBEN - 0.4, 0) - o
			if zu.length() < 7.0 and o.y > OBEN and f.v.normalized().dot(zu.normalized()) > 0.45: f.v = f.v.slerp(zu.normalized() * f.v.length(), 1.0 - exp(-dt * 5.0))      # stimmt die Richtung, rutscht er auch hinein
		o += f.v * dt
		# Rand des Gebiets: weich zurueck, am Kies entlang
		var h := Vector2(o.x, o.z); if h.length() > weit + 4.0: h = h.normalized() * (weit + 4.0); o.x = h.x; o.z = h.y
		o.y = clampf(o.y, 0.6, hoch + 3.0); var g := to_global(o); var bo: float = Game.level.boden.hoehe(g.x, g.z); if bo > -50.0 and g.y < bo + 0.7: o.y += bo + 0.7 - g.y; f.v.y = maxf(f.v.y, 0.0)
		# In die Dose geht es nur von oben, seitlich ist Blech im Weg
		if o.y < OBEN + 0.35 and absf(o.x) < INNEN.x + 1.0 and absf(o.z) < INNEN.y + 0.9:
			if f.position.y > OBEN - 0.2 and absf(o.x) < INNEN.x + 0.25 and absf(o.z) < INNEN.y + 0.25 and f.v.y < 0.5: _rein(f); continue
			if f.position.y > OBEN - 0.2: o.y = OBEN + 0.35; f.v.y = absf(f.v.y) * 0.4
			elif INNEN.x + 1.0 - absf(o.x) < INNEN.y + 0.9 - absf(o.z): var sx := 1.0 if o.x >= 0.0 else -1.0; o.x = sx * (INNEN.x + 1.0); f.v.x = sx * maxf(0.8, absf(f.v.x) * 0.5)      # an die naechste Seite hinaus, sonst bliebe er im Blech haengen
			else: var sz := 1.0 if o.z >= 0.0 else -1.0; o.z = sz * (INNEN.y + 0.9); f.v.z = sz * maxf(0.8, absf(f.v.z) * 0.5)
		f.position = o; var s := f.v.length(); f.sw.rotation.y = 0.5 * sin(f.t * (7.0 + s * 1.6))
		if s > 0.2: var yw := atan2(f.v.x, f.v.z); f.m.rotation.y = lerp_angle(f.m.rotation.y, yw, 1.0 - exp(-dt * 7.0)); f.m.rotation.x = lerpf(f.m.rotation.x, -asin(clampf(f.v.y / s, -1, 1)) * 0.8, 1.0 - exp(-dt * 7.0))
