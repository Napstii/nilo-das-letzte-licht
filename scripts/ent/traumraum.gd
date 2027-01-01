class_name Traumraum
extends Node3D
## Grundlage der Zimmer hinter den Traumtueren: hinein mit Blende, drinnen eine eigene Kamera, hinaus durch die kleine Tuer, ueber die Karte oder mit dem Licht.
@export var gruppe := ""
@export_multiline var regel := ""
var tuer: Traumtuer
var drin := false
var _zu := false                       ## mitten in der Blende
var _licht: Licht
var _hatte := false
var _fertig := -1.0                    ## Licht genommen: gleich geht es hinaus
var _gebaut := false
func start_ort() -> Vector3: return global_position
func start_yaw() -> float: return 0.0
func grenze() -> float: return 60.0
func tiefe() -> float: return -99999.0   ## darunter faellt man hinaus
func kamera() -> Array: return []      ## leer: normale Kamera
func _bau() -> void: pass
func _neu() -> void: pass
func _lauf(_dt: float) -> void: pass
func _stell(_dt: float) -> void: pass  ## Kamera nachfuehren
func _weg_() -> void: pass
func _ready() -> void: visible = false
func _find_licht() -> Licht:
	for b: Licht in Game.level.lichter(): if b.id == gruppe: return b
	return null
func rein(t: Traumtuer) -> void:
	if drin or _zu: return
	_zu = true; tuer = t; var p := Game.player; p.stop_all(); p.st = Nilo.S.LOCK; Sfx.play("whoosh", -5, 0.0, 0.7); await Game.hud.iris_out(0.4)
	visible = true; if not _gebaut: _gebaut = true; _bau()
	_licht = _find_licht(); _hatte = Game.has_light(Game.world, gruppe); _fertig = -1.0; _neu(); p.checkpoint = tuer.davor(); p.checkpoint_yaw = tuer.global_rotation.y; p.teleport(start_ort(), start_yaw()); p._sicher = start_ort(); p._sicher_yaw = start_yaw(); p.st = Nilo.S.NORMAL; drin = true; (Game.level as Traum).zimmer = self; _stell(100.0)
	if kamera().is_empty(): Game.cam.snap(start_yaw() + PI)
	else: Game.cam.fest = kamera
	Game.changed.emit(); Game.hud.iris_in(0.45); _zu = false; if regel != "": Game.level._merk(regel, 6.0)
func _physics_process(dt: float) -> void:
	if not drin or _zu: return
	var p := Game.player; if p.global_position.distance_to(global_position) > grenze(): _schluss(); return       # Karte, Laterne, letzte Feder
	_stell(dt); if Game.state != Game.State.PLAY or p._dead: return
	if _fertig < 0.0 and (Game.has_light(Game.world, gruppe) and not _hatte or _hatte and is_instance_valid(_licht) and _licht.global_position.distance_to(p.global_position + Vector3.UP * 0.6) < 1.0): _fertig = 0.9
	if _fertig >= 0.0:
		_fertig -= dt; if _fertig < 0.0: _fertig = 0.0; raus()
		return
	_lauf(dt)
func raus() -> void:
	if _zu or not drin: return
	_zu = true; var p := Game.player; p.stop_all(); p.st = Nilo.S.LOCK; Sfx.play("whoosh", -6, 0.0, 0.9); await Game.hud.iris_out(0.4); _schluss(); tuer._frei = false; var y := tuer.global_rotation.y; p.teleport(tuer.davor(), y); p.st = Nilo.S.NORMAL; Game.cam.snap(y); Game.hud.iris_in(0.4); _zu = false
func _schluss() -> void:
	drin = false; (Game.level as Traum).zimmer = null; visible = false; Game.cam.fest = Callable(); var p := Game.player; p.rotation.z = 0.0; p.spiegel = false
	if p.st == Nilo.S.LOCK and not _zu and Game.state == Game.State.PLAY: p.st = Nilo.S.NORMAL
	_weg_(); p._still = false; Game.changed.emit()
# ---------------------------------------------------------------- Bausteine
func glb(n: String, p: Vector3, y := 0.0, sc := 1.0, unter: Node3D = null) -> Node3D: var m := Ent.glb(n); m.position = p; m.rotation.y = y; m.scale = Vector3.ONE * sc; (unter if unter else self).add_child(m); return m
func wand(masse: Vector3, p: Vector3, unter: Node3D = null) -> StaticBody3D: var b := StaticBody3D.new(); b.collision_layer = 1; b.add_to_group("glatt"); b.position = p; (unter if unter else self).add_child(b); Ent.box(b, masse); return b
func lampe(p: Vector3, col := Color(1.0, 0.82, 0.60), r := 14.0, e := 2.0) -> OmniLight3D: var o := OmniLight3D.new(); o.position = p; o.light_color = col; o.omni_range = r; o.light_energy = e; o.omni_attenuation = 1.0; add_child(o); return o
