class_name Standbild
extends Node3D
## Macht ein Ding anhaltbar: haengt als Kind daran, der Zeitlupen-Knopf sucht danach. Das Ding fragt in jedem Schritt dt(), angehalten kommt 0 zurueck.
const DAUER := 5.0
signal los
signal weiter
var steht := false
var rest := 0.0
var sperre: Callable              ## liefert true, solange man es gerade nicht anhalten kann
var dicke := 1.0
var weit := 24.0
var faktor := 1.0
var _wer: Node
var _netze: Array[MeshInstance3D] = []
var _ring: MeshInstance3D
static var _lack: ShaderMaterial
static func an(wer: Node3D, p := Vector3.UP, dicke_ := 1.0, sperre_ := Callable()) -> Standbild:
	var s := Standbild.new(); s.position = p; s._wer = wer; s.dicke = dicke_; s.sperre = sperre_; s.name = "Standbild"; wer.add_child(s); return s
func _ready() -> void: add_to_group("anhaltbar")
func dt(d: float) -> float: return 0.0 if steht else d
func bereit() -> bool: return not steht and is_visible_in_tree() and not (sperre.is_valid() and sperre.call())
func halt(sek := DAUER) -> void:
	if steht: rest = sek; return
	steht = true; rest = sek; _netze.clear(); if _lack == null: _lack = ShaderMaterial.new(); _lack.shader = load("res://shaders/standbild.gdshader")
	for m: MeshInstance3D in _wer.find_children("*", "MeshInstance3D", true, false): if m.material_overlay == null and not m.has_meta("kein_lack"): m.material_overlay = _lack; _netze.append(m)
	if _wer is MeshInstance3D and (_wer as MeshInstance3D).material_overlay == null: (_wer as MeshInstance3D).material_overlay = _lack; _netze.append(_wer)
	_ring = MeshInstance3D.new(); _ring.set_meta("kein_lack", true); var q := QuadMesh.new(); q.size = Vector2(1.6, 1.6); _ring.mesh = q; var mt := ShaderMaterial.new(); mt.shader = load("res://shaders/standuhr.gdshader"); mt.render_priority = 6; _ring.material_override = mt; _ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _ring.extra_cull_margin = 4.0; add_child(_ring); los.emit()
func frei() -> void:
	if not steht: return
	steht = false; rest = 0.0; for m in _netze: if is_instance_valid(m): m.material_overlay = null
	_netze.clear(); if _ring: _ring.queue_free(); _ring = null
	weiter.emit()
func _physics_process(d: float) -> void:
	if not steht or Game.state != Game.State.PLAY: return
	var vor := rest; rest -= d * faktor; if _ring: (_ring.material_override as ShaderMaterial).set_shader_parameter("rest", clampf(rest / DAUER, 0.0, 1.0))
	if rest < 1.4: for m in _netze: if is_instance_valid(m): m.material_overlay = _lack if fmod(rest, 0.28) > 0.10 else null      # kurz vorher flackert es
	if ceilf(vor) != ceilf(rest) and rest > 0.0: Sfx.at("tick", global_position, -6 if rest > 2.0 else -1, 0.0, 1.0 if rest > 2.0 else 1.35)
	if rest <= 0.0: frei(); Sfx.at("zeit_weiter", global_position, -4, 0.04)
