class_name Schatztruhe
extends Node3D
## Die grosse Truhe klappt auf und zu, wie es sich im Aquarium gehoert. Fuenf Juwelen an den Innenwaenden leuchten nur, solange es dunkel ist:
## alle fuenf muessen an sein, bevor der Deckel wieder aufgeht. Wer beim Zuklappen im Spalt haengt, wird eingeklemmt
const AUF := 3.4
const ZU := 5.6
const WEIT := 0.98
const WO := [[Vector3(-7.45, 4.6, -1.6), PI / 2], [Vector3(-3.4, 5.5, -4.45), 0.0], [Vector3(4.4, 4.9, -4.45), 0.0], [Vector3(7.45, 3.5, 1.9), -PI / 2], [Vector3(1.0, 3.4, 4.45), PI]]
var auf := 1.0
var _z := 0.0
var _offen := true
var _an: Array[bool] = [false, false, false, false, false]
var _ju: Array[Node3D] = []
var _mt: Array[StandardMaterial3D] = []
var _li: Array[OmniLight3D] = []
var _gl: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]
var _d: AnimatableBody3D
var fertig := false
var _hell := 0.0
const FARBE := [Color(1.0, 0.16, 0.12), Color(0.15, 1.0, 0.40), Color(0.22, 0.50, 1.0), Color(1.0, 0.78, 0.15), Color(0.72, 0.30, 1.0)]
class Juwel extends Node3D:
	var nr := 0
	var tr: Schatztruhe
	func _ready() -> void: add_to_group("hittable"); set_meta("dash_r", 1.45)
	func mitte() -> Vector3: return global_position
	func hit(art: String, _wer: Node3D) -> void: if art == "dash": tr.treffer(nr)
func _ready() -> void:
	add_child(Ent.glb("schatztruhe")); _d = Ent.beweglich("truhendeckel", self); _d.position = Vector3(0, 7, -5); add_to_group("finster"); add_to_group("laeuft"); fertig = Game.geloest("juwelen")
	for i in 5:
		var j := Juwel.new(); j.nr = i; j.tr = self; var m := Ent.glb("juwel%d" % i); m.scale = Vector3.ONE * 1.35; j.add_child(m); add_child(j); j.position = WO[i][0]; j.rotation.y = WO[i][1]; _ju.append(j)
		var mt := StandardMaterial3D.new(); mt.albedo_color = FARBE[i].darkened(0.45); mt.roughness = 0.08; mt.metallic_specular = 0.9; mt.rim_enabled = true; mt.rim = 0.6; mt.emission_enabled = true; mt.emission = FARBE[i]; mt.emission_energy_multiplier = 0.0; (m.find_child("juwel", true, false) as MeshInstance3D).material_override = mt; _mt.append(mt)
		var l := OmniLight3D.new(); l.light_color = FARBE[i]; l.omni_range = 6.0; l.light_energy = 0.0; l.visible = false; l.position = Vector3(0, 0, 0.9); j.add_child(l); _li.append(l)
func laeuft() -> bool: return _an.has(true) and not fertig
## Kamera im geschlossenen Kasten: dann ist es dort stockdunkel
func finster(o: Vector3) -> bool: var q := to_local(o); return auf < 0.5 and absf(q.x) < 7.6 and absf(q.z) < 4.6 and q.y > 0.0 and q.y < 10.0
func drin(o: Vector3) -> bool: var q := to_local(o); return absf(q.x) < 7.6 and absf(q.z) < 4.6 and q.y > 0.0 and q.y < 7.2
func treffer(i: int) -> void:
	if fertig or _an[i]: return
	if auf > 0.12: Sfx.at("tick", _ju[i].global_position, -4, 0.0, 0.7); Game.level.merk_text("juwel_hell"); return
	_an[i] = true; var n := _an.count(true); Sfx.at("perle", _ju[i].global_position, 0, 0.0, 0.8 + n * 0.12); Fx.burst("glow", _ju[i].global_position, 1.0); Game.buzz(20, 0.5); Game.hud.zaehler(n, 5)
	if n < 5: return
	fertig = true; Sfx.play("bereit"); Fx.burst("konfetti", global_position + Vector3.UP * 4.0, 1.6); Game.level.fertig("juwelen"); _offen = true; _z = -1.2
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or p.global_position.distance_to(global_position) > 85.0: return
	_z += dt
	if _offen and _z > AUF and not fertig: _offen = false; _z = 0.0; Sfx.at("knarz", global_position + Vector3.UP * 7.0, -3, 0.05, 0.8)
	elif not _offen and _z > ZU: _offen = true; _z = 0.0; Sfx.at("knarz", global_position + Vector3.UP * 7.0, -3, 0.05, 1.0); _blasen()
	var v := auf; auf = move_toward(auf, 1.0 if _offen else 0.0, dt * (1.5 if _offen else 1.25)); _d.rotation.x = -WEIT * smoothstep(0.0, 1.0, auf)
	if v > 0.0 and auf == 0.0: Sfx.at("truhe_zu", global_position + Vector3.UP * 7.0, 0, 0.04); Fx.burst("blubber", global_position + Vector3(0, 7, 5), 1.6); if p.global_position.distance_to(global_position) < 24.0: Game.cam.shake(0.22)
	if not _offen and auf < 0.55 and auf > 0.02: _klemmt(p)
	if auf > 0.12 and _an.has(true) and not fertig: for i in 5: _an[i] = false
	if auf > 0.12 and v <= 0.12 and not fertig and laeuft_war: Sfx.at("daneben", global_position, -6); laeuft_war = false
	laeuft_war = laeuft_war or _an.has(true)
	for i in 5:
		var z := 1.0 if _an[i] or fertig else (0.16 + 0.05 * sin(_z * 3.0 + i) if auf < 0.12 else 0.0); _gl[i] = move_toward(_gl[i], z, dt * 4.0); _mt[i].emission_energy_multiplier = _gl[i] * 2.6; _li[i].visible = _gl[i] > 0.01; _li[i].light_energy = _gl[i] * 2.4
var laeuft_war := false
func _klemmt(p: Nilo) -> void:
	var q := to_local(p.schwimm.mitte()); if p.inv > 0.0 or absf(q.x) > 8.3 or q.y < 6.0 or q.y > 8.6 + auf * 2.0 or absf(absf(q.z) - 4.8) > 1.0 and absf(q.x) < 7.3: return
	if q.z < -3.0 and absf(q.x) < 7.3: return                                     # hinten sitzt das Scharnier, da kommt keiner durch
	var innen := Vector3(clampf(q.x, -6.2, 6.2), 5.2, clampf(q.z, -3.2, 3.2)); var nach := innen if absf(q.z) < 4.9 and absf(q.x) < 7.8 else Vector3(clampf(q.x, -6.2, 6.2) if absf(q.z) > 4.0 else signf(q.x) * 9.6, 6.0, 6.6 if absf(q.z) > 4.0 else q.z)
	p.hurt(to_global(Vector3(q.x, 7.4, q.z * 0.9)), 5.0); p.global_position = to_global(nach) - Vector3.UP * Schwimmen.MITTE; Sfx.play("gummi", -2, 0.0, 0.8); Game.level.merk_text("truhe_klemmt")
func _blasen() -> void:
	for i in 4: Fx.burst("blubber", to_global(Vector3(-5.0 + i * 3.3, 7.4, 3.0)), 2.6)
