class_name Ausreisser
extends Node3D
## Paketroboter, der im Kreis durch die Datenbank rennt. Schneller als Nilo; steht er still, kann man ihn sich schnappen.
@export var gruppe := "ausreisser"
@export var pfad: Array[Vector3] = []
@export var tempo := 10.4
var sb: Standbild
var gefangen := false
var _i := 0
var _k: Node3D
var _t := 0.0
var _wut := 0.0
func _ready() -> void:
	var m := Ent.glb("paketbot"); _k = Node3D.new(); add_child(_k); m.rotation.y = 0.0; _k.add_child(m); sb = Standbild.an(self, Vector3.UP * 0.8, 1.0, func() -> bool: return gefangen); if not pfad.is_empty(): position = pfad[0]
	if Game.has_light(Game.world, "db3"): gefangen = true; _k.rotation.y = 0.6
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or pfad.size() < 2: return
	var d := p.global_position - global_position; if gefangen: _k.position.y = absf(sin(_t * 3.0)) * 0.05; _t += dt; return
	if sb.steht:
		if d.length() < 1.75 and absf(d.y) < 1.5 and Game.state == Game.State.PLAY: _schnapp()
		return
	_t += dt; _wut -= dt; var z := pfad[(_i + 1) % pfad.size()]; var a := global_position; var w := z - a; var s := tempo * dt; if w.length() < s + 0.05: _i = (_i + 1) % pfad.size()
	else: global_position = a + w.normalized() * s
	_k.rotation.y = lerp_angle(_k.rotation.y, atan2(w.x, w.z), 1.0 - exp(-dt * 9.0)); _k.position.y = absf(sin(_t * 15.0)) * 0.07; _k.rotation.z = sin(_t * 15.0) * 0.04
	if d.length() < 12.0 and fmod(_t, 0.24) < dt: Fx.burst("dust", global_position, 0.6)
	if d.length() < 1.25 and _wut <= 0.0 and Game.state == Game.State.PLAY and p.st == Nilo.S.NORMAL: _wut = 1.2; p.velocity = (Vector3(d.x, 0, d.z).normalized() + w.normalized() * 0.5) * 8.0 + Vector3.UP * 6.0; Sfx.at("ente", global_position, 0, 0.05, 1.4); Sfx.at("bounce", global_position, -4)
func _schnapp() -> void: gefangen = true; sb.frei(); Fx.burst("konfetti", global_position + Vector3.UP * 1.4, 1.2); Sfx.play("bereit"); Game.level.fertig(gruppe); Game.level.merk_text("bot")
