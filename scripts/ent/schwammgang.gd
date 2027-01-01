class_name Schwammgang
extends Node3D
## Der grosse Filterschwamm: ein Irrgarten. Alle paar Sekunden drueckt sich der Schwamm zusammen, dann kommen Blasen vom Ausgang her durch den richtigen Gang, und das Wasser
## schiebt einen zurueck. Ist das Licht geholt, spuelt er Nilo in einem Rutsch wieder hinaus. weg: vom Eingang bis zum Licht; tot: die Sackgassen
@export var weg: PackedVector3Array = []
@export var licht := "filter2"
const TAKT := 7.0
const LANG := 2.4                       ## so lange drueckt er
const ZAHL := 34
var laenge := 0.0
var _st: Stroemung
var _mm: MultiMeshInstance3D
var _t := 0.0
var _raus := 0.0
var _holte := false
var _war := false
func _ready() -> void:
	var u := weg.duplicate(); u.reverse(); _st = Stroemung.new(); _st.punkte = u; _st.radius = 2.2; _st.kraft = 13.0; _st.sammelt = 2.2; _st.an = false; _st.k = 0.0; add_child(_st); laenge = _st.laenge; _war = Game.has_light("aqua", licht)
	var s := SphereMesh.new(); s.radius = 0.5; s.height = 1.0; s.radial_segments = 14; s.rings = 7; s.material = load("res://assets/materials/a_seifenblase.tres"); var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = s; m.instance_count = ZAHL; m.custom_aabb = AABB(Vector3(-70, -5, -140), Vector3(70, 40, 60)); _mm = MultiMeshInstance3D.new(); _mm.multimesh = m; _mm.top_level = true; _mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_mm)
	for i in ZAHL: m.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 0.001), weg[0]))
func drin(p: Vector3) -> bool: return AABB(Vector3(-54, 0, -120), Vector3(28.5, 22, 20)).has_point(p)
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or Game.level == null or p.global_position.distance_to(weg[0]) > 70.0: return
	_t += dt; var o := p.schwimm.mitte(); var da := drin(o)
	if not _war and Game.has_light("aqua", licht): _war = true; _raus = 1.6; _holte = true
	if _raus > 0.0 and Game.state == Game.State.PLAY:
		_raus -= dt; if _raus <= 0.0: _st.an = true; Sfx.play("flut", 0); Game.cam.shake(0.3); Game.buzz(90, 0.8); Game.level.merk_text("schwamm_raus")
	if _st.an and not da: _st.an = false; Fx.burst("blubber", o, 2.0)
	# Druecken: Blasen laufen vom Licht zum Eingang, dazu ein sanfter Schub gegen die Schwimmrichtung
	var r := fmod(_t, TAKT); if da and not _holte:
		if r < dt: Sfx.play("quietsch", -12, 0.1, 0.5); Game.cam.shake(0.08)
		if r < LANG and p.st == Nilo.S.SWIM: var b := _st.bei(o); if b.d < 2.4: p.sog += (b.dir as Vector3) * 5.0 * sin(r / LANG * PI)
	for i in ZAHL:
		var ab := fmod(_t * 7.0 + i * 1.35, laenge); var g := 0.16 + 0.22 * fmod(i * 0.618, 1.0); var zug := fmod(_t - ab / 7.0 + 100.0 * TAKT, TAKT); var k := smoothstep(0.0, 0.3, zug) * (1.0 - smoothstep(LANG, LANG + 0.4, zug)); var q := _st.ort(ab); var w := _t * 2.0 + i * 2.4
		_mm.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * maxf(0.001, g * k)), q + Vector3(sin(w), cos(w * 0.8), sin(w * 1.3)) * 0.55))
