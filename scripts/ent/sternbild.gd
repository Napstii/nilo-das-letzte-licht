class_name Sternbild
extends Node3D
## Sternkarte zum Darueberlaufen: alle Linien in einem Zug, keine zweimal, manche nur in Pfeilrichtung. Danach steht das Sternbild am Himmel.
## Die Bilder rechnet tools/sternbild.py durch, sie liegen in level/sternbild.json
@export var gruppe := "nikolaus"
@export var karte := "sternkarte0"
@export var weit := 7.2
@export var nachts := false              ## die Linien leuchten nur unter dem Nachtschirm
@export var bild_ort := Vector3(0, 14, -8)
@export var bild_yaw := 0.0
@export var bild_gross := 0.6
@export var bild_abst := 8.0
const H := 0.135
const FANG := 0.68
const TON := [0, 2, 4, 5, 7, 9, 11, 12, 14, 16, 17, 19, 21, 23, 24]
static var _mat: ShaderMaterial
static var _gold: StandardMaterial3D
var _runden: Array = []
var runde := 0
var bei := -1                            ## auf diesem Stern haengt der Faden
var weg := {}                            ## schon gezogene Linien
var fertig := false
var _drauf := -1
var _pause := 0.0
var _r: Node3D
var _sterne: Array[Node3D] = []
var _linien: Array[MeshInstance3D] = []
var _faden: MeshInstance3D
var _t := 0.0
func _ready() -> void:
	if _mat == null: _mat = ShaderMaterial.new(); _mat.shader = load("res://shaders/sternlinie.gdshader"); _mat.render_priority = 1
	if _gold == null: _gold = StandardMaterial3D.new(); _gold.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; _gold.albedo_color = Color(1.0, 0.80, 0.42) * 1.5; _gold.disable_receive_shadows = true
	_runden = (JSON.parse_string(FileAccess.get_file_as_string("res://level/sternbild.json")) as Dictionary)[gruppe]; add_child(Ent.glb(karte)); _faden = _strich(); add_child(_faden); _faden.visible = false
	fertig = Game.geloest(gruppe); runde = _runden.size() - 1 if fertig else 0; _leg()
	if fertig:
		for i in _runden.size(): _himmel(i, false)
		for i in _linien.size(): _linien[i].set_instance_shader_parameter("voll", 1.0)
		for s in _sterne: _leucht(s, true)
func q() -> Dictionary: return _runden[runde]
func stern(i: int) -> Vector3: var a: Array = q().sterne[i]; return Vector3(a[0], H, a[1])
static func _strich() -> MeshInstance3D: var m := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(0.44, 1.0); m.mesh = p; m.material_override = _mat; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return m
## Strich von a nach b (Ebene), voll laeuft in dieser Richtung
func _zieh(m: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var d := b - a; var l := maxf(d.length(), 0.01); m.position = (a + b) * 0.5; m.rotation = Vector3(0, atan2(d.x, d.z), 0); m.scale = Vector3(1, 1, l); m.set_instance_shader_parameter("lang", l)
func _leg() -> void:
	if _r: _r.queue_free()
	_r = Node3D.new(); add_child(_r); _sterne.clear(); _linien.clear(); weg.clear(); bei = -1; _faden.visible = false
	for i in q().sterne.size(): var s := Ent.glb("sternnagel"); s.position = stern(i) - Vector3.UP * (H - 0.10); s.rotation.y = i * 0.7; _r.add_child(s); _sterne.append(s.get_node("stern"))
	for e: Array in q().linien: var m := _strich(); _r.add_child(m); _zieh(m, stern(e[0]), stern(e[1])); m.set_instance_shader_parameter("nachts", 1.0 if nachts else 0.0); _linien.append(m)
	for e: Array in q().ein: var a := stern(e[0]); var b := stern(e[1]); var p := Ent.glb("sternpfeil"); p.position = a.lerp(b, 0.5); p.position.y = 0.11; p.rotation.y = atan2(b.x - a.x, b.z - a.z); _r.add_child(p)
func _leucht(s: Node3D, an: bool) -> void:
	for m: MeshInstance3D in ([s] if s is MeshInstance3D else s.find_children("*", "MeshInstance3D", true, false)): m.material_override = _gold if an else null
## Nummer der Linie zwischen zwei Sternen, sonst -1
func linie(a: int, b: int) -> int:
	for i in q().linien.size(): var e: Array = q().linien[i]; if (e[0] == a and e[1] == b) or (e[0] == b and e[1] == a): return i
	return -1
func falschrum(a: int, b: int) -> bool: return q().ein.any(func(e: Array) -> bool: return e[0] == b and e[1] == a)
func geht(a: int, b: int) -> bool: var i := linie(a, b); return i >= 0 and not weg.has(i) and not falschrum(a, b)
func _physics_process(dt: float) -> void:
	_t += dt; var p := Game.player; if p == null or fertig: return
	var l := to_local(p.global_position); var aus := Vector2(l.x, l.z).length(); if aus > 40.0: return
	if bei >= 0: _sterne[bei].position.y = 0.22 + 0.10 * absf(sin(_t * 5.0)); _sterne[bei].rotation.y += dt * 2.4
	_pause = maxf(0.0, _pause - dt); if _pause > 0.0: return
	if bei >= 0 and (aus > weit + 0.9 or l.y > 7.0 or l.y < -1.5 or p._dead): _reisst("stern_weg"); return
	if bei >= 0: _faden.visible = true; _zieh(_faden, stern(bei), Vector3(l.x, H + 0.01, l.z)); _faden.set_instance_shader_parameter("voll", 1.0)
	var n := -1
	if absf(l.y) < 0.9 and p.is_on_floor():
		for i in _sterne.size(): var o := stern(i); if Vector2(l.x - o.x, l.z - o.z).length() < FANG: n = i
	if n < 0: if absf(l.y) < 0.9 and p.is_on_floor(): _drauf = -1
	if n < 0 or n == _drauf: return
	_drauf = n; if n == bei: return
	if bei < 0: bei = n; _leucht(_sterne[n], true); _ton(0); Game.level.merk_text("stern_los", q().linien.size()); return
	var i := linie(bei, n)
	if weg.is_empty() and not geht(bei, n): _leucht(_sterne[bei], false); _sterne[bei].position.y = 0.20; bei = n; _leucht(_sterne[n], true); _ton(0); return      # noch nichts gezogen: er faengt einfach hier an
	if i < 0: _reisst("stern_keine"); return
	if weg.has(i): _reisst("stern_doppelt"); return
	if falschrum(bei, n): _reisst("stern_pfeil"); return
	weg[i] = true; var m := _linien[i]; _zieh(m, stern(bei), stern(n)); m.set_instance_shader_parameter("nachts", 0.0); create_tween().tween_method(func(k: float) -> void: m.set_instance_shader_parameter("voll", k), 0.3, 1.0, 0.18)
	_sterne[bei].position.y = 0.20; bei = n; _leucht(_sterne[n], true); _ton(weg.size()); Fx.burst("spark", to_global(stern(n)) + Vector3.UP * 0.3, 0.8); Game.buzz(18, 0.4); Game.hud.zaehler(weg.size(), q().linien.size())
	if weg.size() == q().linien.size(): _geschafft(); return
	for j in _sterne.size(): if geht(n, j): return
	_reisst("stern_ende")
func _ton(n: int) -> void: Sfx.play("spieluhr", -3, 0.0, pow(2.0, (TON[n % 15] + 12 * int(n / 15.0) - 5) / 12.0))
## Faden gerissen: alle Linien dieser Runde von vorn. Der Stern, auf dem man steht, zaehlt erst wieder nach dem Herunterlaufen
func _reisst(warum: String) -> void:
	var noch: int = q().linien.size() - weg.size(); Sfx.play("daneben", -4); Game.buzz(40, 0.6); Game.level.merk_text(warum, noch); _faden.visible = false; _pause = 0.5; bei = -1; weg.clear()
	for s in _sterne: _leucht(s, false); s.position.y = 0.20
	for i in _linien.size():
		var m := _linien[i]; var e: Array = q().linien[i]; var t := create_tween(); t.tween_method(func(k: float) -> void: m.set_instance_shader_parameter("voll", k), float(m.get_instance_shader_parameter("voll") if m.get_instance_shader_parameter("voll") != null else 0.0), 0.0, 0.35)
		t.tween_callback(func() -> void: _zieh(m, stern(e[0]), stern(e[1])); m.set_instance_shader_parameter("nachts", 1.0 if nachts else 0.0))
func _geschafft() -> void:
	_pause = 9999.0; _faden.visible = false; Sfx.play("bereit", -2); Game.cam.shake(0.15); for s in _sterne: s.position.y = 0.20; Fx.burst("glow", to_global(s.get_parent().position) + Vector3.UP * 0.4, 1.0)
	_himmel(runde, true); var letzte := runde == _runden.size() - 1; var nr := runde
	if letzte: fertig = true; Game.level.fertig(gruppe); Game.level.merk_text("stern_fertig" if gruppe == "nikolaus" else "wal_fertig"); return
	Game.level.merk_text("stern_runde", _runden.size() - 1 - nr); await get_tree().create_timer(2.2, false).timeout
	if is_inside_tree(): runde = nr + 1; _leg(); _pause = 0.3; _drauf = -1; Sfx.at("sternplatte", global_position, -4)
## Das fertige Bild steigt von der Karte auf und bleibt als Sternbild stehen
func _himmel(nr: int, steigt: bool) -> void:
	var b := Node3D.new(); add_child(b); var s: Array = _runden[nr].sterne; var kugel := SphereMesh.new(); kugel.radius = 0.24; kugel.height = 0.48; kugel.radial_segments = 12; kugel.rings = 6; var stab := CylinderMesh.new(); stab.top_radius = 0.055; stab.bottom_radius = 0.055; stab.height = 1.0; stab.radial_segments = 6; stab.rings = 1; var P := func(i: int) -> Vector3: return Vector3(s[i][0], 0, s[i][1])
	for i in s.size(): var m := MeshInstance3D.new(); m.mesh = kugel; m.material_override = _gold; m.position = P.call(i); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; b.add_child(m)
	for e: Array in _runden[nr].linien:
		var m := MeshInstance3D.new(); m.mesh = stab; m.material_override = _gold; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var a: Vector3 = P.call(int(e[0])); var c: Vector3 = P.call(int(e[1])); var d := c - a; m.basis = Basis(Quaternion(Vector3.UP, d.normalized())) * Basis.from_scale(Vector3(1, d.length(), 1)); m.position = (a + c) * 0.5; b.add_child(m)
	var ziel := Transform3D(Basis(Vector3.UP, bild_yaw) * Basis(Vector3.RIGHT, PI / 2) * Basis.from_scale(Vector3.ONE * bild_gross), bild_ort + Basis(Vector3.UP, bild_yaw) * Vector3((nr - (_runden.size() - 1) * 0.5) * bild_abst, 0, 0))
	if not steigt: b.transform = ziel; return
	var von := Transform3D(Basis.IDENTITY, Vector3.UP * 0.2); var k_ := func(k: float) -> void: b.transform = von.interpolate_with(ziel, k); b.position = von.origin.lerp(ziel.origin, k) + Vector3.UP * sin(k * PI) * 2.0
	k_.call(0.0); create_tween().tween_method(k_, 0.0, 1.0, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
