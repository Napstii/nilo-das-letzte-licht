class_name RoteMuenze
extends Area3D
## Rote Sammelmuenze: 100 in jeder Welt, sie bleiben fuer immer eingesammelt. In den Laeden gibt es dafuer ein Extra-Leben. Wo sie liegen, steht in RoteOrte.
var nr := 0
var gruppe := 0
var _m: Node3D
var _t := 0.0
var _weg := false
var _zug := 0.0
func _ready() -> void:
	collision_layer = 0; collision_mask = 2; Ent.sphere(self, 0.6); _m = Ent.glb("muenze_rot"); _m.scale = Vector3.ONE * 1.12; add_child(_m); body_entered.connect(_nimm); _t = nr * 0.45; add_to_group("rote"); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
func _process(dt: float) -> void:
	_t += dt; var p := Game.player; if p == null or _weg: return
	var o := p.global_position + Vector3.UP * 0.6; var d := global_position.distance_to(o); _m.visible = d < 70.0 and not (Game.level and Game.level.story and Game.level.story._run); if d > 50.0: return      # in Szenen stehen sie nicht im Bild
	_m.rotation.y = _t * 2.1; _m.position.y = sin(_t * 1.8) * 0.06
	if p._dead or Game.state != Game.State.PLAY: return
	if _zug <= 0.0 and d < 1.7 and get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position, o, 1)): return      # nicht durch die Wand
	if d < 1.7 or _zug > 0.0: _zug += dt * 26.0; global_position = global_position.move_toward(o, _zug * dt)
func _nimm(b: Node3D) -> void:
	if _weg or not b is Nilo or (b as Nilo)._dead or Game.state == Game.State.CUTSCENE: return
	_weg = true; Game.rote_dazu(Game.world, nr); var n := Game.rote_zahl(Game.world); Sfx.rot(); Fx.burst("spark", global_position, 0.9); Fx.ring(global_position, 1.1, 0.35, Color(1.0, 0.16, 0.10, 0.9)); Game.buzz(18, 0.35)
	var rest := get_tree().get_nodes_in_group("rote").filter(func(q: RoteMuenze) -> bool: return q != self and not q._weg and q.gruppe == gruppe).size()
	if n >= RoteOrte.SOLL: Sfx.play("shard", -2); Game.hud.note("Du hast alle 100 roten Münzen\nauf dieser Karte gefunden!" if Game.world == "insel" else "Du hast alle 100 roten Münzen\nhier gefunden!"); _still(6.0)
	elif not Game.flags.has("rot_erklaert"): Game.flags["rot_erklaert"] = true; Game.hud.note("Rote Münzen! In jeder Welt gibt es 100 davon.\nIn den Läden bekommst du dafür ein Extra-Leben."); _still(7.0)
	elif rest == 0: Sfx.play("bereit", -9)
	queue_free()
func _still(sek: float) -> void: var h := Game.hud; var t := h._note_raw; h.get_tree().create_timer(sek, false).timeout.connect(func() -> void: if is_instance_valid(h) and h._note_raw == t: h.note(""))
## Legt in die Welt, was noch nicht eingesammelt ist
static func auslegen(l: Welt) -> void:
	var n := 0; var g := 0
	for gr: Array in RoteOrte.ORTE.get(l.welt, []):
		for p: Vector3 in gr:
			if not Game.hat_rote(l.welt, n): var m := RoteMuenze.new(); m.nr = n; m.gruppe = g; m.name = "Rot%d" % n; m.position = p; l.add_child(m)
			n += 1
		g += 1
