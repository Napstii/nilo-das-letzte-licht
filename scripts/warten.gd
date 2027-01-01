class_name Warten
extends Node3D
## Was Nilo macht, wenn man ihn stehen laesst. Ohne Bemalung setzt er sich hin; mit Bemalung hat er etwas Eigenes vor:
## Schokolade probiert von sich selbst und wird weich, der Clown jongliert, das Pixelkostuem spielt auf einem kleinen Geraet,
## in der Flickendecke schuettelt er sein Kissen auf und nickt im Stehen ein, und im Schuppenkleid pustet er eine Seifenblase.
const ANIM := {"": "sit_floor", "schoko": "warte_schoko", "clown": "warte_clown", "pixel": "warte_pixel", "flicken": "warte_flicken", "schuppen": "warte_schuppen"}
const DING := {"warte_clown": "jonglierbaelle", "warte_pixel": "spielgeraet", "warte_flicken": "kuschelkissen", "warte_schuppen": "pusterohr"}
var p: Nilo
var _ding: Node3D
var _spiel: AnimationPlayer
var _bild: GeometryInstance3D
var _an := ""
var _t := 0.0
var _gross := 0.0
static func fuer(farbe: String) -> String: return ANIM.get(farbe, "sit_floor")
func _init(n: Nilo) -> void: p = n; name = "Warten"
func _process(dt: float) -> void:
	var a: String = p.anim.current_animation if p.anim else ""
	if not a.begins_with("warte_"): a = ""
	if a != _an:
		_an = a; _t = 0.0
		if a in DING: _hole(DING[a])
	_gross = move_toward(_gross, 1.0 if a in DING else 0.0, dt * (3.0 if a in DING else 9.0))
	if _ding:
		_ding.visible = _gross > 0.01; _ding.scale = Vector3.ONE * maxf(_gross, 0.01)
		if _gross <= 0.0 and a == "": _ding.queue_free(); _ding = null; _spiel = null; _bild = null
		elif a in DING and _spiel: _spiel.seek(p.anim.current_animation_position, true); if _bild: _bild.set_instance_shader_parameter("zeit", p.anim.current_animation_position)
	if a == "warte_clown" and _ding and Game.hut in ["lakritzhut", "clownshut"]: _um_den_hut()
	if a == "warte_schuppen" and _ding and Game.hut in ["taucherhelm", "lakritzhut", "clownshut"]: var sk := _ding.find_child("Skeleton3D", true, false) as Skeleton3D; var b := sk.find_bone("b"); var o := sk.get_bone_pose_position(b); o.z += 0.24 * smoothstep(0.85, 1.2, o.y); sk.set_bone_pose_position(b, o)
	if a != "": _klang(a, p.anim.current_animation_position)
## Mit Hut fliegen die Baelle weiter vorn, sonst streifen sie die Krempe
func _um_den_hut() -> void:
	var sk := _ding.find_child("Skeleton3D", true, false) as Skeleton3D
	for i in 3: var b := sk.find_bone("b%d" % i); var o := sk.get_bone_pose_position(b); o.z += 0.19 * smoothstep(0.72, 1.12, o.y); sk.set_bone_pose_position(b, o)
func _hole(m: String) -> void:
	if _ding: _ding.queue_free()
	_ding = Ent.glb(m); add_child(_ding); _spiel = _ding.find_child("AnimationPlayer", true, false); _spiel.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL; _spiel.play("lauf"); _bild = _ding.find_child("Spielgeraet", true, false); _gross = 0.0
## Geraeusche und Kleinigkeiten zu festen Stellen der Bewegung
const TOENE := {"warte_schoko": [[2.30, "gelee", -26, 1.5], [3.25, "plopp", -24, 1.5], [3.75, "plopp", -24, 1.7], [4.6, "nilo_happy", -16, 1.0], [8.2, "gelee", -24, 0.8], [10.70, "jump", -16, 1.25], [11.22, "shake", -20, 1.1]],
	"warte_clown": [[1.38, "plopp", -30, 1.2], [2.40, "plopp", -30, 1.3], [3.42, "plopp", -30, 1.2], [5.09, "bounce", -18, 1.3], [5.35, "nilo_happy", -18, 1.1], [6.46, "plopp", -30, 1.3], [7.48, "plopp", -30, 1.2]],
	"warte_pixel": [[0.1, "spiel_an", -28, 1.0], [1.25, "pixel", -30, 1.0], [2.2, "pixel", -30, 1.1], [3.70, "spiel_aus", -28, 1.0], [5.0, "pixel", -30, 1.2], [6.40, "spiel_reihe", -26, 1.0], [6.55, "nilo_happy", -14, 1.0]],
	"warte_flicken": [[1.95, "kissen", -22, 1.5], [2.43, "kissen", -22, 1.6], [2.91, "kissen", -22, 1.55], [3.35, "kissen", -24, 1.7], [3.7, "nilo_happy", -18, 1.0], [5.0, "gaehn", -20, 1.25], [9.60, "jump", -18, 1.25]],
	"warte_schuppen": [[1.6, "zisch", -34, 0.6], [3.42, "plopp", -26, 1.4], [3.6, "nilo_happy", -18, 1.1], [8.66, "plopp", -18, 1.8], [8.72, "jump", -20, 1.25], [10.0, "nilo_happy", -18, 1.0]]}
func _klang(a: String, t: float) -> void:
	for k: Array in TOENE[a]:
		if _t <= k[0] and t > k[0]: Sfx.at(k[1], p.global_position, k[2], 0.04, k[3])
	_t = t
