class_name Sternregen
extends StaticBody3D
## Der Sterngong: Nach dem Schlag regnet es Sternschnuppen. Nilo muss darunter stehen, wenn sie landen. Dazwischen fallen Pantoffeln, denen man besser ausweicht.
@export var gruppe := "regen"
@export var mitte := Vector3.ZERO          ## Mitte des Platzes, von hier aus gesehen
@export var radius := 10.5
const SOLL := 16
const DAVON := 20
const FANG := 1.35
const HOCH := 24.0
class Faller:
	var m: Node3D; var ring: MeshInstance3D; var ziel: Vector3; var t := 0.0; var dauer := 1.8; var stern := true; var liegt := 0.0; var schraeg := Vector3.ZERO
var laeuft := false
var gefangen := 0
var verpasst := 0
var _plan: Array = []                     ## [Zeit der Landung, Falldauer, Ort oder INF = auf Nilo, Stern]
var _f: Array[Faller] = []
var _t := 0.0
var _g: Node3D
var _schwung := 0.0
var _gt := 0.0
func _ready() -> void:
	collision_layer = 1 | 4; var m := Ent.glb("sterngong"); for b: Node in m.find_children("*", "StaticBody3D", true, false): b.free()
	add_child(m); _g = m.find_child("gong", true, false); Ent.box(self, Vector3(1.9, 0.3, 1.1), Vector3(0, 0.15, 0)); Ent.box(self, Vector3(3.2, 4.4, 0.5), Vector3(-0.3, 2.3, 0)); add_to_group("hittable"); add_to_group("glatt"); set_meta("pound_r", 2.4)
## Alles kann ihn schlagen: Drehung, Dash, Stampfer, Kugel, Klatschhand
func hit(kind: String, _by: Node3D) -> void:
	if kind == "funke": return
	_schwung = 1.0; _gt = 0.0; Sfx.at("gong", global_position, 2, 0.02); Game.cam.shake(0.15); Fx.burst("spark", _g.global_position, 1.0); if not laeuft and Game.state == Game.State.PLAY: los()
func _mitte() -> Vector3: return to_global(mitte)
func _boden(q: Vector3) -> Vector3: q.y = (Game.level as Welt).boden.hoehe(q.x, q.z, global_position.y + 4.0); return q
func los() -> void:
	laeuft = true; gefangen = 0; verpasst = 0; _t = 0.0; _plan.clear(); var r := RandomNumberGenerator.new(); r.seed = Time.get_ticks_msec(); var c := _mitte(); var vor := Vector2.ZERO; var z := 3.0
	for i in DAVON:                                       # jede Landung liegt so, dass man sie von der vorigen aus gerade noch erreicht
		var k := i / float(DAVON - 1); var schritt := lerpf(2.25, 1.38, k); if i in [9, 14, 18]: schritt = 0.55      # zwei kurz nacheinander, dann nah beisammen
		z += schritt; var lauf := maxf(0.0, schritt * lerpf(4.6, 5.9, k)) + 0.9; var q := vor
		for versuch in 40: q = vor + Vector2.from_angle(r.randf() * TAU) * lauf * r.randf_range(0.72, 1.0); if q.length() < radius - 1.2: break
		if q.length() > radius - 1.2: q = vor.lerp(Vector2.ZERO, 0.5)
		_plan.append([z, lerpf(2.1, 1.45, k), _boden(c + Vector3(q.x, 0, q.y)), true]); vor = q; if i >= 4 and i % 2 == 0: _plan.append([z + 0.55, 1.5, Vector3.INF, false])
		if i >= 12 and i % 3 == 0: _plan.append([z + 0.25, 1.4, _boden(c + Vector3(-q.y, 0, q.x)), false])
	Game.level.merk_text("regen_los", SOLL); Game.hud.zaehler(0, SOLL)
func _ende(wie: String) -> void:
	laeuft = false; _plan.clear(); for f in _f: _weg(f)
	_f.clear()
	if wie == "sieg": Sfx.play("bereit"); Fx.burst("konfetti", Game.player.global_position + Vector3.UP, 1.5); Game.level.fertig(gruppe); Game.level.merk_text("regen_sieg", gefangen)
	else: Sfx.play("daneben", -3); Game.level.merk_text(wie, gefangen)
func _weg(f: Faller) -> void: f.m.queue_free(); if f.ring: f.ring.queue_free(); f.ring = null
func _wirf(a: Array) -> void:
	var f := Faller.new(); f.stern = a[3]; f.dauer = a[1]; f.ziel = a[2]; var p := Game.player; var c := _mitte()
	if f.ziel == Vector3.INF: var q := p.global_position + p.velocity * Vector3(1, 0, 1) * 0.55 - c; q.y = 0; f.ziel = _boden(c + q.limit_length(radius - 0.8))
	f.schraeg = Vector3(sin(f.ziel.x * 3.0), 0, cos(f.ziel.z * 2.0)) * 5.0; f.m = Ent.glb("sternschnuppe" if f.stern else "pantoffel"); f.m.top_level = true; add_child(f.m); f.m.global_position = f.ziel + Vector3.UP * HOCH + f.schraeg
	f.ring = MeshInstance3D.new(); var me := TorusMesh.new(); me.inner_radius = FANG - 0.16; me.outer_radius = FANG; me.rings = 36; me.ring_segments = 6; f.ring.mesh = me; f.ring.scale = Vector3(1, 0.3, 1); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(1.0, 0.76, 0.22) if f.stern else Color(0.90, 0.16, 0.20); f.ring.material_override = m; f.ring.top_level = true; f.ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(f.ring); f.ring.global_position = f.ziel + Vector3.UP * 0.07
	if not f.stern: f.ring.scale = Vector3(0.75, 0.3, 0.75)
	_f.append(f); if f.stern: Sfx.at("sternschnuppe", f.ziel, -4, 0.05)
func _physics_process(dt: float) -> void:
	_gt += dt; _schwung = maxf(0.0, _schwung - dt * 0.35); _g.rotation.x = sin(_gt * 6.0) * 0.42 * _schwung * _schwung; var p := Game.player; if p == null or not laeuft: return
	var d := p.global_position - _mitte(); if p._dead or Game.state == Game.State.CUTSCENE or Vector2(d.x, d.z).length() > radius + 9.0 or absf(d.y) > 14.0: _ende("regen_weg"); return
	_t += dt
	while not _plan.is_empty() and _t >= float(_plan[0][0]) - float(_plan[0][1]): _wirf(_plan.pop_front())
	for f: Faller in _f.duplicate():
		if f.liegt > 0.0:
			f.liegt -= dt; if f.liegt <= 0.0: Fx.burst("dust", f.m.global_position, 0.8); _weg(f); _f.erase(f)
		else: _falle(f, dt, p); if not laeuft: return
	if _plan.is_empty() and _f.is_empty() and laeuft: _ende("regen_aus")
func _falle(f: Faller, dt: float, p: Nilo) -> void:
	f.t += dt; var k := minf(f.t / f.dauer, 1.0); var o := f.ziel + (Vector3.UP * HOCH + f.schraeg) * (1.0 - k) + Vector3.UP * (0.75 if f.stern else 0.0); f.m.global_position = o; var eng := 1.0 + 0.10 * sin(_t * 9.0) * k; var gr := (1.0 if f.stern else 0.75) * eng; f.ring.scale = Vector3(gr, 0.3, gr)
	if f.stern:
		f.m.rotation.y += dt * 4.0; if Engine.get_physics_frames() % 4 == 0: Fx.burst("glow", o + Vector3.UP * 0.6, 0.5)
	else: f.m.rotation = Vector3(f.t * 5.0, f.t * 2.0, 0) * (1.0 - k)
	var h := o - p.global_position; var fl := Vector2(h.x, h.z).length()
	if h.y < 2.0 and h.y > -0.6:
		if f.stern and fl < FANG: _fang(f, p); return
		if not f.stern and fl < 0.85 and not p._dead: p.hurt(f.ziel, 6.0); Sfx.at("klopf", o, -2, 0.05, 0.8); f.t = f.dauer; k = 1.0
	if k < 1.0: return
	if f.stern:
		verpasst += 1; Sfx.at("plopp", o, -4, 0.08, 0.7); Fx.burst("dust", o, 1.0); _weg(f); _f.erase(f); var darf := DAVON - SOLL - verpasst
		if darf < 0: _ende("regen_aus")
		else: Game.level.merk_text("regen_daneben", darf)
	else: f.m.rotation = Vector3(0, f.m.rotation.y, 0); f.ring.queue_free(); f.ring = null; f.liegt = 0.7; Sfx.at("klopf", o, -7, 0.08, 0.7); Fx.burst("land", f.ziel, 0.7)
func _fang(f: Faller, p: Nilo) -> void:
	gefangen += 1; Sfx.play("spieluhr", -2, 0.0, pow(2.0, Sternbild.TON[(gefangen - 1) % 15] / 12.0)); Fx.burst("spark", p.global_position + Vector3.UP * 1.3, 1.3); Game.buzz(25, 0.5); _weg(f); _f.erase(f); Game.hud.zaehler(gefangen, SOLL); if gefangen >= SOLL: _ende("sieg")
