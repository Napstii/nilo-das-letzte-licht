class_name Drehzimmer
extends Traumraum
## Ein Puppenhauszimmer, vorn offen. Wer auf einen Pfeilknopf stampft, dreht das ganze Zimmer um eine Vierteldrehung, und die Wand wird zum Boden.
## Grundriss aus level/drehzimmer.json (tools/drehzimmer.py): Seiten 0 unten, 1 rechts, 2 oben, 3 links; Knopfwert 1 dreht im Uhrzeigersinn, 3 dagegen.
@export var plan := 0
const S_ := [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)]
class Knopf extends Node3D:
	var z: Drehzimmer; var fach := Vector2i.ZERO; var seite := 0; var k := 1; var m: Node3D; var t := 0.0
	func hit(art: String, _wer: Node3D) -> void: if art == "pound": z.druck(self)
	func _process(dt: float) -> void: t = maxf(0.0, t - dt); m.position.y = lerpf(m.position.y, -0.24 if t > 0.0 else 0.0, 1.0 - exp(-dt * 18.0))
var n := 4
var g := 0                              ## diese Seite ist gerade unten
var kasten: AnimatableBody3D
var _ziel := Vector3.ZERO
var _stachel: Array = []
var _knopf: Array[Knopf] = []
var _merk_g := 0                        ## Stand vor dem letzten Druck: dorthin geht es nach den Nadeln zurueck
var _merk_ort := Vector3.ZERO
var _dreht := false
var _weit := 0.0                        ## so lange zeigt die Kamera noch das ganze Zimmer
var _kam := Vector3.ZERO
func _init() -> void: regel = "Stampf auf einen Pfeilknopf,\ndann dreht sich das ganze Zimmer."
func mitte(x: float, y: float) -> Vector2: return Vector2(x - (n - 1) * 0.5, y - (n - 1) * 0.5) * 4.0
func winkel(s: int) -> float: return -s * PI * 0.5
func grenze() -> float: return n * 4.0 + 20.0
func start_ort() -> Vector3: var c := mitte(0, 0); return global_position + Vector3(c.x, c.y - 1.95, 0.3)
func _bau() -> void:
	var d: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string("res://level/drehzimmer.json")) as Array)[plan]; n = int(d.n); var h := n * 2.0
	kasten = AnimatableBody3D.new(); kasten.sync_to_physics = false; kasten.collision_layer = 1; kasten.add_to_group("glatt"); add_child(kasten); kasten.add_child(Ent.glb("dreh%d" % n))
	for s in 4: var v: Vector2 = S_[s] * (h + 0.4); Ent.box(kasten, Vector3(h * 2.0 + 1.6, 0.8, 5.4) if s % 2 == 0 else Vector3(0.8, h * 2.0 + 1.6, 5.4), Vector3(v.x, v.y, 0))
	var bretter := {}
	for b: Array in d.bretter:
		var c := mitte(b[0], b[1]); var quer := int(b[2]) == 2; var p := Vector3(c.x, c.y + 2.0, 0) if quer else Vector3(c.x + 2.0, c.y, 0); bretter[[int(b[0]), int(b[1]), int(b[2])]] = true
		glb("dreh_brett%d" % (int(b[0] + b[1]) % 3), p, 0.0, 1.0, kasten).rotation.z = 0.0 if quer else PI * 0.5; Ent.box(kasten, Vector3(4.0, 0.3, 5.0) if quer else Vector3(0.3, 4.0, 5.0), p)
	var brett := func(x: int, y: int, s: int) -> bool: return bretter.has([x, y, 2]) if s == 2 else (bretter.has([x, y, 1]) if s == 1 else (bretter.has([x, y - 1, 2]) if s == 0 else bretter.has([x - 1, y, 1])))
	for q: Array in d.knoepfe:
		var x := int(q[0]); var y := int(q[1]); var s := int(q[2]); var k := Knopf.new(); k.z = self; k.fach = Vector2i(x, y); k.seite = s; k.k = int(q[3]); kasten.add_child(k); var c := mitte(x, y) + (S_[s] as Vector2) * (1.85 if brett.call(x, y, s) else 2.0)
		k.position = Vector3(c.x, c.y, 0); k.rotation.z = -winkel(s); var m := Ent.glb("dreh_knopf_r" if k.k == 1 else "dreh_knopf_l"); k.add_child(m); k.m = m.find_child("knopf", true, false); k.add_to_group("hittable"); k.set_meta("pound_r", 1.35); _knopf.append(k)
		var cs := CollisionShape3D.new(); var cy := CylinderShape3D.new(); cy.radius = 0.82; cy.height = 0.42; cs.shape = cy; kasten.add_child(cs); cs.transform = k.transform * Transform3D(Basis(), Vector3(0, 0.21, 0))
	for q: Array in d.stacheln:
		var c := mitte(q[0], q[1]); var s := int(q[2]); var o := c + (S_[s] as Vector2) * (1.85 if brett.call(int(q[0]), int(q[1]), s) else 2.0); var m := glb("dreh_nadeln", Vector3(o.x, o.y, 0), 0.0, 1.0, kasten); m.rotation.z = -winkel(s); _stachel.append([c, s, 1.85 if brett.call(int(q[0]), int(q[1]), s) else 2.0])
	var z := mitte(d.ziel[0], d.ziel[1]); _ziel = Vector3(z.x, z.y, 0)
	wand(Vector3(h * 3.0, h * 3.0, 0.5), Vector3(0, 0, 1.25)); wand(Vector3(h * 3.0, h * 3.0, 0.5), Vector3(0, 0, -1.25))      # schmale Gasse: vorn nicht hinaus, hinten nicht in die Moebel
	lampe(Vector3(0, h * 0.35, 9.0), Color(1.0, 0.90, 0.78), h * 5.0, 4.2); lampe(Vector3(-h * 0.6, -h * 0.4, 6.0), Color(1.0, 0.78, 0.55), h * 2.4, 1.6)
func _neu() -> void: g = 0; kasten.rotation.z = 0.0; _dreht = false; _weit = 2.2; _merk_g = 0; _merk_ort = start_ort() - global_position; _licht_mit()
func _licht_mit() -> void: if is_instance_valid(_licht): _licht.global_position = kasten.global_transform * _ziel
func kamera() -> Array: return [global_position + _kam, global_position + Vector3(_kam.x, _kam.y, 0) * 0.94, 38.0]
func _stell(dt: float) -> void:
	_weit = maxf(0.0, _weit - dt); var h := n * 2.0 + 0.9; var q := to_local(Game.player.global_position) + Vector3.UP * 0.8; var fern := h / tan(deg_to_rad(19.0)) + 2.6; var nah := fern * (0.62 if n == 4 else 0.54); var r := h - nah * tan(deg_to_rad(19.0)) * 0.94
	var z := Vector3(0, 0, fern) if _dreht or _weit > 0.0 else Vector3(clampf(q.x * 0.72, -r, r), clampf(q.y * 0.72 - 0.4, -r - 2.0, r), nah); _kam = _kam.lerp(z, 1.0 - exp(-dt * 3.2)); _licht_mit()
## Stampfer auf einen Knopf
func druck(k: Knopf) -> void:
	if _dreht or _zu or not drin or k.seite != g or _fertig >= 0.0: return
	k.t = 1.4; _dreht = true; _merk_g = g; _merk_ort = kasten.transform * (k.position + Vector3((S_[g] as Vector2).x, (S_[g] as Vector2).y, 0) * -0.5); _merk_ort.z = 0.0
	var p := Game.player; Sfx.play("switch", -2); Game.buzz(40, 0.7); await get_tree().create_timer(0.24, false).timeout
	if not drin: _dreht = false; return
	p.stop_all(); p.st = Nilo.S.LOCK; p._still = true; p.play("fall", 0.1); var von := kasten.rotation.z; var nach := von - (1 if k.k == 1 else -1) * PI * 0.5; var ort := kasten.to_local(p.global_position); Sfx.play("ratchet", -3, 0.0, 0.7); Sfx.play("whoosh", -10, 0.0, 0.6); var t := 0.0
	while t < 1.0:
		await get_tree().physics_frame
		if not drin: _dreht = false; p.rotation.z = 0.0; p._still = false; return
		t = minf(1.0, t + get_physics_process_delta_time() / 1.15); var w := lerpf(von, nach, smoothstep(0.0, 1.0, t)); kasten.rotation.z = w; p.global_position = kasten.to_global(ort); p.rotation.z = w - von
	g = posmod(g + k.k, 4); kasten.rotation.z = winkel(g); var hoch := Vector3(-sin(nach - von), cos(nach - von), 0); p.global_position = kasten.to_global(ort) + hoch * 0.6 + Vector3.DOWN * 0.6; p.rotation.z = 0.0; p.reset_physics_interpolation(); p._still = false; p.st = Nilo.S.NORMAL; p.velocity = Vector3.ZERO; _dreht = false
	Sfx.play("stomp", -6); Game.cam.shake(0.35); Game.buzz(60, 0.8)
func _lauf(_dt: float) -> void:
	if _dreht: return
	var p := Game.player; var q := kasten.to_local(p.global_position + Vector3.UP * 0.6)
	for s: Array in _stachel:
		var r := Vector2(q.x, q.y) - (s[0] as Vector2); var v: Vector2 = S_[s[1]]; var ab: float = s[2] - r.dot(v); if absf(r.dot(Vector2(v.y, -v.x))) < 1.95 and ab > -0.2 and ab < 0.92 + (0.6 if int(s[1]) % 2 == g % 2 else 0.3): _stich(); return
	var w := to_local(p.global_position); var c := mitte(0, 0); if g == 0 and absf(w.x - c.x) < 0.75 and w.y < c.y and w.z < -0.62 and p.is_on_floor() and Game.move_input().y < -0.3: raus()
## In die Nadeln gefallen: zurueck auf den letzten Knopf, das Zimmer dreht sich mit zurueck
func _stich() -> void:
	_zu = true; var p := Game.player; p.stop_all(); p.st = Nilo.S.LOCK; p._still = true; p.play("hurt", 0.03); Sfx.play("hurt"); Fx.burst("stuff", p.global_position + Vector3.UP * 0.6, 1.6); Game.cam.shake(0.5); Game.buzz(90, 1.0); await get_tree().create_timer(0.45, false).timeout; await Game.hud.iris_out(0.22)
	g = _merk_g; kasten.rotation.z = winkel(g); p._still = false; p.teleport(global_position + _merk_ort, 0.0); p.st = Nilo.S.NORMAL; _licht_mit(); _zu = false; _stell(100.0); Game.hud.iris_in(0.25)
func _weg_() -> void: _dreht = false
