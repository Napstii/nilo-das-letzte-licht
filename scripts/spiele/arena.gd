class_name Arena
extends Node3D
## Grundlage der Spiele aus der Spielhalle: hineinspringen, drei Versuche, feste Kamera, zurueck zum Automaten.
@export var gruppe := ""
@export var titel := ""
@export_multiline var regel := ""
const VERSUCHE := 3
var laeuft := false
var wartet := 0.0                     ## kurz vor dem Start steht alles still
var versuche := VERSUCHE
var a: Automat
var kam_o := Vector3.ZERO            ## feste Kamera: Ort und Blickpunkt (Welt)
var kam_z := Vector3.ZERO
var kam_fov := 50.0
var _zu := false
var _pech := 0                        ## verlorene Runden: danach laufen die Gegner jedes Mal ein bisschen langsamer
func milde() -> float: return 1.0 - 0.1 * mini(_pech, 3)
static var roehre: ColorRect
func start_ort() -> Vector3: return global_position
func start_yaw() -> float: return PI
func grenze() -> float: return 60.0
func springt() -> bool: return true    ## darf man hier springen?
func _bau() -> void: pass
func _neu() -> void: pass              ## alles auf Anfang
func _lauf(_dt: float) -> void: pass
func _nach_treffer() -> void: pass
func _aufraeumen() -> void: pass
var _gebaut := false
func rein(q: Automat) -> void:
	if laeuft or _zu: return
	_zu = true; a = q; var p := Game.player; p.stop_all(); p.st = Nilo.S.LOCK; Sfx.play("spiel_an");
	Fx.burst("pixel", p.global_position + Vector3.UP * 0.8, 1.6); await Game.hud.iris_out(0.45); if not _gebaut: _gebaut = true; _bau()
	versuche = VERSUCHE; _neu(); laeuft = true; _hin(); _kamera(1.0); if kam_z != Vector3.ZERO: Game.cam.fest = kamera
	else: Game.cam.snap(start_yaw() + PI)
	_schirm(1.0); Sfx.music("spiel"); Game.hud.boss(true, versuche, titel, VERSUCHE); Game.hud.iris_in(0.45); Game.hint.emit(regel); wartet = 1.6; _zu = false; await get_tree().create_timer(5.0, false).timeout; if Game.hud._note_raw == regel: Game.hint.emit("")
## Wer auf einer Leiter erwischt wird, haengt fest: vor jedem Neubeginn und beim Rauswurf wieder loslassen
func _los() -> void: var p := Game.player; p._still = false; p._anim_hold = 0.0; p.visual.rotation.z = 0.0; p.visual.visible = true
func _hin() -> void: _los(); var p := Game.player; p.teleport(start_ort(), start_yaw()); p.st = Nilo.S.NORMAL; p._sicher = Vector3.INF; p.kein_sprung = not springt(); Game.changed.emit()
func kamera() -> Array: return [kam_o, kam_z, kam_fov]
func _kamera(_dt: float) -> void: pass
func _physics_process(dt: float) -> void:
	if not laeuft or _zu: return
	var p := Game.player; if p.global_position.distance_to(global_position) > grenze() + 40.0: _weg(); return          # ueber die Karte weggereist
	_kamera(dt); if Game.state != Game.State.PLAY: return
	if wartet > 0.0: wartet -= dt; return
	_lauf(dt)
## Erwischt: ein Versuch weniger
func treffer() -> void:
	if _zu or not laeuft: return
	_zu = true; versuche -= 1; var p := Game.player; if Game.level.fast: print("    erwischt bei ", to_local(p.global_position).snapped(Vector3.ONE * 0.1))
	p.stop_all(); p.st = Nilo.S.LOCK; p.play("hurt", 0.03); Sfx.play("pixel"); Fx.burst("pixel", p.global_position + Vector3.UP * 0.7, 2.2); Game.cam.shake(0.5); Game.buzz(80, 0.9); Game.hud.boss(true, versuche, titel, VERSUCHE); p.visual.visible = false; await get_tree().create_timer(0.75, false).timeout
	if versuche <= 0: _pech += 1; Sfx.play("spiel_aus"); await _raus(false); return
	await Game.hud.iris_out(0.3); p.visual.visible = true; _nach_treffer(); _hin(); _kamera(1.0); Game.hud.iris_in(0.3); wartet = 0.8; _zu = false
func gewonnen() -> void:
	if _zu or not laeuft: return
	_zu = true; _pech = 0; var p := Game.player; Sfx.play("spiel_reihe"); Fx.burst("konfetti", p.global_position + Vector3.UP, 2.0); p.stop_all(); p.st = Nilo.S.LOCK; p.play("win", 0.1); Game.hud.flash(Color(0.3, 1.0, 0.8), 0.5); await get_tree().create_timer(1.5, false).timeout; await _raus(true)
func _raus(gut: bool) -> void:
	await Game.hud.iris_out(0.4); var p := Game.player; _weg(); a.frei = false; p.teleport(a.matte() + Vector3.UP * 0.05, a.global_rotation.y); p.st = Nilo.S.NORMAL; Game.cam.snap(a.global_rotation.y); Game.hud.iris_in(0.4); _zu = false
	if gut and not Game.has_light(Game.world, gruppe): Game.level.fertig(gruppe)
	elif not gut: Game.level.merk_text("spiel")
func _weg() -> void: laeuft = false; _los(); Game.player.kein_sprung = false; Game.changed.emit(); Game.cam.fest = Callable(); _schirm(0.0); Game.hud.boss(false, 0); Game.hud.uhr(0.0); Sfx.music(Game.level.lied); _aufraeumen()
func _schirm(k: float) -> void:
	if not is_instance_valid(roehre): roehre = ColorRect.new(); roehre.set_anchors_preset(Control.PRESET_FULL_RECT); roehre.mouse_filter = Control.MOUSE_FILTER_IGNORE; var m := ShaderMaterial.new(); m.shader = load("res://shaders/roehre.gdshader"); roehre.material = m; Game.hud.root.add_child(roehre); Game.hud.root.move_child(roehre, 0)
	(roehre.material as ShaderMaterial).set_shader_parameter("an", k); roehre.visible = k > 0.0
# ---------------------------------------------------------------- Bausteine
func flaeche(masse: Vector3, p: Vector3, col: Color, lauf := 0.0, hell := 0.9, mass := 2.0) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = masse; m.mesh = b; m.position = p; var s := ShaderMaterial.new(); s.shader = load("res://shaders/raster.gdshader"); s.set_shader_parameter("col", col); s.set_shader_parameter("lauf", lauf); s.set_shader_parameter("hell", hell); s.set_shader_parameter("mass", mass); m.material_override = s; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); return m
func wand(masse: Vector3, p: Vector3) -> StaticBody3D: var b := StaticBody3D.new(); b.collision_layer = 1; b.add_to_group("glatt"); b.position = p; add_child(b); Ent.box(b, masse); return b
func lampe(p: Vector3, col: Color, r := 18.0, e := 2.0) -> void: var o := OmniLight3D.new(); o.position = p; o.light_color = col; o.omni_range = r; o.light_energy = e; o.omni_attenuation = 1.1; add_child(o)
func eingabe() -> Vector2: return Game.move_input()
