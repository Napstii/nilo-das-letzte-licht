class_name Einheit
extends Volk
## Antivirus-Einheit, die haengt, bis genug Lichter eingesammelt sind. Danach dreht sie ihre Runde.
@export var ab := 1
@export var weg := Vector3.ZERO        ## Streife: von hier bis dorthin und zurueck
var heil := false
var _t := 0.0
var _o := Vector3.ZERO
var _s := 0.0
func _ready() -> void: form = 9; laune = "haenger"; super(); _o = position; add_to_group("einheiten")
func stand(n: int, zeigen: bool) -> void:
	if heil or n < ab: return
	heil = true; laune = "idle"; if not zeigen: play("idle"); return
	await get_tree().create_timer(0.6).timeout; Fx.burst("funken", global_position + Vector3.UP * 2.0, 1.2); Sfx.at("n0l1_an", global_position, -6); jubel(1.8)
func rede_text() -> String: return text if heil else ["Al-al-al-alles in Ordnung-nung-nung.", "Gu-gu-guten Tag-tag-tag-tag.", "Bitte wei-wei-wei-weitergehen."][ab % 3]
func _an() -> void:
	if Game.state == Game.State.PLAY: _nah = true; sag(rede_text())
func _process(dt: float) -> void:
	super(dt); if not heil or weg == Vector3.ZERO or _nah or _rede > 0.0 or _cur == "jubel": return
	var p := Game.player; if p == null or global_position.distance_to(p.global_position) > 40.0: return
	_t += dt; var l := weg.length(); var u := fmod(_t * 1.5, l * 2.0 + 8.0); var s := 0.0; var geht := true
	if u < l: s = u
	elif u < l + 4.0: s = l; geht = false
	elif u < l * 2.0 + 4.0: s = l - (u - l - 4.0)
	else: geht = false
	position = _o + weg * s / l; var d := weg if u < l + 4.0 else -weg; _heim = atan2(d.x, d.z); play("walk" if geht else "idle")
