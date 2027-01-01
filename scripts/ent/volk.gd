class_name Volk
extends StaticBody3D
## Lebkuchenleute. Reden, wenn Nilo stehen bleibt; was sie sagen, entscheidet die Welt ueber rolle.

@export var form := 0
@export var modell := ""              ## sonst volk<form>
@export var gross := 1.0
@export var wer := ""
@export var rolle := ""
@export_multiline var text := ""
@export var laune := "idle"
const TON := [0.95, 1.05, 0.7, 1.15, 0.82, 0.55, 1.22, 1.32, 0.92, 0.78, 0.88, 1.45, 0.62, 1.30, 1.12, 1.00, 0.86, 1.26, 0.92, 1.18, 0.86, 1.34, 0.52, 1.40, 1.30, 0.72, 1.36, 1.02, 0.90, 0.98, 1.12, 1.52, 0.70, 0.84, 1.28]
var _m: Node3D
var _a: AnimationPlayer
var _cur := ""
var _yaw := 0.0
var _heim := 0.0
var _nah := false
var _rede := 0.0

func _ready() -> void:
	add_to_group("volk"); collision_layer = 1; _m = Ent.glb(modell if modell != "" else "volk%d" % form); _m.scale = Vector3.ONE * gross; add_child(_m); _a = _m.find_child("AnimationPlayer", true, false); Ent.cyl(self, 0.42, 1.6, 0.8); _heim = rotation.y; rotation.y = 0.0; _yaw = _heim; _m.rotation.y = _yaw; play(laune); _a.advance(fmod(absf(position.x) * 1.37, 1.0))
	var a := Area3D.new(); a.collision_layer = 0; a.collision_mask = 2; add_child(a); Ent.sphere(a, 3.3 / maxf(scale.x, 0.5), 0.6); a.body_entered.connect(func(b: Node3D) -> void: if b is Nilo: _an()); a.body_exited.connect(func(b: Node3D) -> void: if b is Nilo: _ab())
func play(n: String, sp := 1.0) -> void: if _cur != n: _cur = n; _a.play(n, 0.2, sp)
func _an() -> void:
	if Game.state != Game.State.PLAY: return
	_nah = true; sag(Game.level.rede(self))
func sag(t: String) -> void:
	if t == "": return
	Game.hint.emit("@%s@%s" % [wer, t]); _rede = clampf(t.length() * 0.05, 1.2, 4.0)
	for i in clampi(t.length() / 9, 2, 8): get_tree().create_timer(i * 0.12).timeout.connect(func() -> void: Sfx.at("blip", global_position, -9, 0.14, TON[form % TON.size()] / clampf(scale.x, 0.6, 1.2)))
func _ab() -> void: if _nah: _nah = false; _rede = 0.0; Game.hint.emit("")
func _process(dt: float) -> void:
	var p := Game.player; if p == null or global_position.distance_to(p.global_position) > 40.0: return
	var nachts := Game.world == "traum" and Nacht.drin(global_position)      # unter dem Nachtschirm nicken alle ein
	_rede -= dt; var ziel := _heim; if _nah: var d := p.global_position - global_position; ziel = atan2(d.x, d.z)
	_yaw = lerp_angle(_yaw, ziel, 1.0 - exp(-dt * 6.0)); _m.rotation.y = _yaw; if _cur != "jubel": play("schlaf" if nachts else ("talk" if _rede > 0.0 else laune))
func jubel(sek := 3.0) -> void: play("jubel"); await get_tree().create_timer(sek).timeout; play(laune)
