class_name Story
extends Node
## Regie: Titel, Vorspann, Fundstuecke, Bommel, Finale. Zweimal tippen ueberspringt eine Szene.

const KEY_LIE := Vector3(0, 0.74, -0.26)
const KEY_LOW := Vector3(0, 0.74, -0.46)
var l: Level
var c: Cine
var p: Nilo
var mira: Node3D
var _ma: AnimationPlayer
var _all := false
var _tap_t := -9.0
var _run := false
var ending_started := false
var _oars: Array[Node3D] = []

func setup(lv: Level) -> void:
	l = lv; p = lv.player; c = Cine.new(); l.add_child(c); Game.hud.tapped.connect(_tap)
	mira = Ent.glb("mira"); mira.visible = false; mira.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; l.add_child(mira); _ma = mira.find_child("AnimationPlayer", true, false)
func _process(_dt: float) -> void:
	if mira.visible and _ma.current_animation == "row":
		var a := _ma.current_animation_position / 2.4 * TAU; for i in _oars.size(): _oars[i].rotation = Vector3(0, (0.42 * cos(a)) * (1 if i == 0 else -1), (0.16 * sin(a) - 0.20) * (-1 if i == 0 else 1))

# ---------------------------------------------------------------- Werkzeug
func _tap() -> void:
	if not _run or Game.state != Game.State.CUTSCENE or _all: return
	var t := Time.get_ticks_msec() * 0.001
	if t - _tap_t < 2.5: _all = true; Game.hud.black(1.0, 0.12)
	else: _tap_t = t; Game.hud.skip_hint()
func begin() -> void: _run = true; _all = false; _tap_t = -9.0; Game.state = Game.State.CUTSCENE; Game.hud.pad.release_all(); Sfx.hover(false); Sfx.intensity(false); Game.hud.bars(true)
func finish(blend := 1.0) -> void:
	p.release(); Game.hud.say(""); Game.hud.bars(false); _run = false; mira.visible = false
	if _all or blend <= 0.0: Game.cam.make_current(); Game.hud.black(0.0, 0.5)
	else: c.give_back(blend)
	Game.state = Game.State.PLAY
func w(s: float) -> void:
	var t := 0.0
	while t < s and not _all: await get_tree().process_frame; t += get_process_delta_time()
func snd(n: String, vol := 0.0, pitch := 1.0) -> void: if not _all: Sfx.play(n, vol, 0.0, pitch)
func say(t: String, extra := 0.0, who := "nilo") -> void: Game.hud.say(t, who); await w(0.9 + t.length() * 0.058 + extra); Game.hud.say("")
func dip(k: float, sec: float) -> void: Game.hud.black(k, sec); await w(sec)
func clicks(first: float, step: float, n: int, vol := -4.0) -> void:
	await w(first)
	for i in n: snd("ratchet", vol, 1.0 + i * 0.035); await w(step)
func act(a: String, speed := 1.0, from := 0.0, blend := 0.25) -> void: mira.visible = true; _ma.play(a, blend, speed); _ma.seek(from, true)
func glow(k: float, sec: float) -> void: var t := create_tween(); t.tween_property(p, "glow_k", k, maxf(sec, 0.01))
func gal(a: float, r: float, up := 0.0) -> Vector3: return Level.TOWER + Vector3(sin(a) * r, 24.25 + up, cos(a) * r)
func tang(a: float) -> Vector3: return Vector3(cos(a), 0, -sin(a))
func out(a: float) -> Vector3: return Vector3(sin(a), 0, cos(a))
func boat(pos: Vector3, yaw: float, with_mira := true, back := false) -> void:
	l.boat_at(pos, yaw)
	if _oars.is_empty():
		for i in 2:
			var o := Node3D.new(); l.boat.add_child(o); o.position = Vector3(0.74 if i == 0 else -0.74, 0.62, -0.12); _oars.append(o)
			for q: Array in [[Vector3(0.05, 0.05, 2.5), 0.45], [Vector3(0.20, 0.03, 0.55), 1.55]]: var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(q[0].z, q[0].y, q[0].x); m.mesh = b; m.position.x = q[1] * (1 if i == 0 else -1); m.material_override = load("res://assets/materials/p_wood.tres"); o.add_child(m)
	if with_mira: mira.reparent(l.boat, false); mira.transform = Transform3D(Basis(Vector3.UP, PI if back else 0.0).scaled(Vector3.ONE * 0.60), Vector3(0, 0.02, -0.30 if back else -0.55)); mira.visible = true
func ashore(pos: Vector3, yaw: float) -> void:
	if mira.get_parent() != l: mira.reparent(l, false)
	mira.transform = Transform3D(Basis(Vector3.UP, yaw), pos); mira.visible = true

# ---------------------------------------------------------------- Titel und Vorspann
func title() -> void:
	Game.state = Game.State.TITLE; p.stage(p.global_position, PI); p.act("sleep"); p.glow_k = 0.0; p.funke.visible = false; l.look.mood("abend"); l.light(1.0, 0.1); Sfx.music("title"); Game.hud.title(true); Game.hud.black(1.0, 0.0); Game.hud.black(0.0, 1.6)
	c.shot(Vector3(38, 25, -98), Vector3(13, 30, -145), Vector3(28, 33, -88), Vector3(13, 31, -145), 45.0, 42.0, {"hand": 0.6}); await get_tree().create_timer(0.8).timeout; await Game.hud.tapped; Sfx.play("ui"); Game.hud.title(false); Game.hud.black(1.0, 0.7); await get_tree().create_timer(0.75).timeout; await intro()

func intro() -> void:
	begin(); p.funke.visible = false; l.look.mood("abend"); l.light(1.0, 0.01); var home := l.start
	# Abend auf der Galerie: Mira zieht Nilo auf
	var a := 0.62; var n := gal(a, 3.35); var t := tang(a); var o := out(a); p.stage(n, a + PI / 2); p.glow_k = 0.8; p.act("wound"); ashore(n - t * 0.98, a + PI / 2); act("wind", 1.0, 0.0, 0.0); clicks(1.42, 0.62, 7)
	c.shot(n + o * 11.0 + t * 7.0 + Vector3.UP * 3.4, n + Vector3.UP * 1.3, n + o * 4.6 + t * 3.2 + Vector3.UP * 1.5, n + Vector3.UP * 1.0 - t * 0.35, 4.6, 40, {"fov1": 36, "blur": 0.04}); Game.hud.black(0.0, 0.8); await w(0.7); await say("Abends macht Mira erst die Lampe an. Dann zieht sie mich auf.", 0.1)
	c.shot(n + t * 2.0 + o * 1.35 + Vector3.UP * 1.05, n + Vector3.UP * 1.12 - t * 0.30, n + t * 1.75 + o * 1.05 + Vector3.UP * 1.08, n + Vector3.UP * 1.16 - t * 0.30, 5.0, 42, {"blur": 0.10}); await say("Dreizehn Umdrehungen. Bei der vierzehnten klemmt was.", 0.5)
	# Mira faehrt hinaus
	var b := Vector3(24, -0.12, -112); var by := 1.15; var f := Vector3(sin(by), 0, cos(by)); var bs := f.cross(Vector3.UP); boat(b, by, true, true); l.lantern(0.8, 0.07); act("row", 1.0, 0.0, 0.0); var bt := create_tween(); bt.tween_method(func(k: float) -> void: l.boat_at(b + f * k * 6.0, by), 0.0, 1.0, 9.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	c.shot(b - f * 4.6 - bs * 2.6 + Vector3.UP * 1.7, b + f * 0.6 + Vector3.UP * 1.45, b - f * 3.4 - bs * 2.4 + Vector3.UP * 1.9, b + f * 5.4 + Vector3.UP * 1.65, 6.6, 36, {"blur": 0.06, "hand": 1.6}); await w(0.4); await say("Vorgestern ist sie mit dem Boot los.", 0.0); act("wave", 1.0, 0.0, 0.35); await w(0.2); await say("Zum Abendessen wollte sie wieder da sein.", 0.6)
	# Die Lampe geht aus
	mira.visible = false; l.look.mood("nacht"); p.visual.visible = false; c.shot(Vector3(16, 43.0, -127), Level.TOWER + Vector3(0, 26.3, 0), Vector3(12, 42.0, -130), Level.TOWER + Vector3(0, 26.4, 0), 7.0, 36); await w(1.4)
	for e: float in [0.25, 0.9, 0.1, 0.55, 0.05, 0.3, 0.0]: l.light(e, 0.06); snd("tick", -6, 0.7); await w(0.05 + randf() * 0.18)
	snd("flameout", -4, 0.8); Sfx.music("", 0.6); await w(0.5); await say("Und heute Nacht ist die Lampe ausgegangen.", 0.7); l.light(0.0, 0.01); await dip(1.0, 0.7)
	# Morgen am Strand: Funke zieht ihn wieder auf
	if bt: bt.kill()
	l.boat_at(Vector3(92, -0.12, -188), 1.05); l.look.mood("tag"); p.visual.visible = true; p.stage(home, PI); p.stage(p.floor_point(), PI); p.act("sleep"); p.glow_k = 0.0; var h := p.global_position; l.lantern(0.0); var fk := p.funke; fk.visible = true; fk.stage(h + Vector3(1.6, 1.5, 3.2), 9.0, true)
	c.shot(h + Vector3(2.9, 0.42, 1.5), h + Vector3(0, 0.36, -0.1), h + Vector3(2.3, 0.50, 1.0), h + Vector3(0, 0.42, -0.1), 5.6, 34, {"blur": 0.09}); await w(0.4); await dip(0.0, 1.2); await w(0.5); snd("funke", -6); fk.stage(h + Vector3(-0.5, 1.15, 0.6), 2.4); await w(1.1); fk.stage(h + Vector3(0.15, 0.95, -0.3), 5.0); await w(0.5)
	fk.stage(h + p.off(KEY_LIE), 10.0); await w(0.45); p.act("wound_lie", 0.05); clicks(0.16, 0.46, 5); fk.spin(2.4); glow(0.35, 2.2); await w(1.5)
	c.shot(h + Vector3(-1.05, 0.30, -1.75), h + Vector3(0.05, 0.34, -0.62), h + Vector3(-0.95, 0.42, -2.0), h + Vector3(0.0, 0.50, -0.55), 4.4, 38, {"blur": 0.12}); await w(1.0); p.act("wake", 0.1); fk.stage(h + Vector3(0.75, 1.0, -0.2), 4.0); glow(1.0, 1.0); snd("nilo_sad", -8); await w(2.5)
	c.shot(h + Vector3(-1.9, 0.75, -2.7), h + Vector3(0, 0.62, 0), h + Vector3(-1.5, 0.95, -2.5), h + Vector3(0, 0.82, 0), 4.8, 38, {"blur": 0.08}); Sfx.music("world", 2.5); await w(1.35); snd("shake", -5); await w(0.75); await say("Wie lange lag ich denn hier?", 0.3); await w(0.3)
	p.act("lookup", 0.2); c.shot(h + Vector3(0.95, 1.05, 2.5), h + Vector3(-0.4, 2.0, -10), h + Vector3(0.85, 1.12, 3.1), h + Vector3(-0.6, 3.1, -14), 4.6, 46); await w(0.8); await say("Ohne Licht findet Mira doch nie zurück.", 0.2)
	c.shot(h + Vector3(-0.75, 0.86, -2.15), h + Vector3(0.05, 0.92, 0), h + Vector3(-0.6, 0.94, -1.85), h + Vector3(0.04, 0.96, 0), 2.6, 38, {"blur": 0.12}); snd("nilo_happy", -5); await say("Dann mach ich das eben.", 0.2)
	fk.release(); p.stage(home, PI); p.glow_k = 1.0; p.visual.visible = true; fk.visible = true; l.light(0.0, 0.01); l.look.mood("tag"); Sfx.music("world", 0.5); Game.cam.snap(0.0); p.play("idle", 0.3); finish(1.5); Game.changed.emit()

# ---------------------------------------------------------------- Miras Sachen
func collect_item(i: int, mesh: Node3D) -> void:
	Game.items[i] = true; Game.changed.emit()
	if l.fast: mesh.queue_free(); return
	begin(); _calm(true); Sfx.play("shard"); Game.buzz(60, 0.6); p.inv = 0; var g := p.floor_point(); var yaw: float = Game.cam.yaw + 0.45; p.stage(g, yaw); var b := Basis(Vector3.UP, yaw); p.act("pickup", 0.12)
	mesh.scale = Vector3.ONE * 0.46; var from := mesh.global_position; var to := g + b * Vector3(0, 0.27, 0.62); Fx.burst("glow", from, 1.2); var t := create_tween(); t.tween_method(func(k: float) -> void: mesh.global_position = from.lerp(to, k) + Vector3.UP * sin(k * PI) * 0.35, 0.0, 1.0, 0.5)
	c.shot(g + b * Vector3(1.7, 0.95, 3.4), g + Vector3.UP * 0.62, g + b * Vector3(1.1, 1.0, 2.7), g + Vector3.UP * 0.78, 2.1, 40, {"blur": 0.06}); await w(0.74); t.kill(); p.hold(mesh, i); await w(1.2); Sfx.music("memory", 0.8)
	c.shot(g + b * Vector3(0.62, 1.02, 1.85), g + b * Vector3(0, 0.84, 0.15), g + b * Vector3(0.40, 1.0, 1.6), g + b * Vector3(0, 0.84, 0.15), 3.0, 38, {"blur": 0.13}); Game.hud.say(Game.ITEM_NAMES[i], "titel"); await w(1.9)
	var tx: Array = Game.ITEM_TEXTS[i]
	Game.hud.memory(i); await w(0.9); for q in tx.size() - 1: await say(tx[q], 0.4)
	p.act("pickup", 0.0, 3.5); Game.hud.memory_off(); c.shot(g + b * Vector3(-0.8, 0.9, 2.0), g + Vector3.UP * 0.84, g + b * Vector3(-0.55, 0.92, 1.75), g + Vector3.UP * 0.86, 4.5, 38, {"blur": 0.13}); await w(0.5); await say(tx[-1], 0.6)
	mesh.queue_free(); p.heal(3); Sfx.music("world", 1.5); Game.cam.snap(Game.cam.yaw); p.play("idle", 0.3); _calm(false); finish(1.0)
## Waehrend einer Erinnerung halten sich die Grummel aus dem Bild heraus.
func _calm(on: bool) -> void:
	for n in get_tree().get_nodes_in_group("hittable"):
		if n is Grummel: n.visible = not on; n.process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT; if not on: n.calm()

func bridge() -> void:
	begin(); p.stage(p.floor_point(), p.yaw); p.play("idle", 0.2); c.shot(Vector3(13, 13.0, -87.5), Vector3(5, 10.6, -92), Vector3(8.5, 14.6, -85), Vector3(-12, 12, -95), 2.9, 48, {"blur": 0.03}); await w(3.1); finish(0.9)

# ---------------------------------------------------------------- Bommel
func boss_intro(b: Bommel) -> void:
	begin(); p.stage(p.floor_point(), p.yaw); p.play("idle", 0.2); var o := b.global_position; var d := p.global_position - o; d.y = 0; d = d.normalized(); var s := d.cross(Vector3.UP); Sfx.music("", 0.3); p.yaw = atan2(-d.x, -d.z)
	c.shot(o + d * 6.4 + s * 1.2 + Vector3.UP * 0.6, o + Vector3.UP * 1.2, o + d * 5.2 + s * 0.8 + Vector3.UP * 0.7, o + Vector3.UP * 1.7, 1.7, 40, {"blur": 0.05}); await w(1.2); b.wake(); snd("alert", -2, 0.55); await w(0.5)
	snd("roar"); c.shot(o + d * 4.6 - s * 0.7 + Vector3.UP * 0.5, o + Vector3.UP * 2.0, o + d * 5.6 - s * 0.9 + Vector3.UP * 0.4, o + Vector3.UP * 2.2, 2.4, 46, {"ease": "out", "roll0": -3.0, "roll1": 2.0}); c.kick(0.9); Game.buzz(200, 0.8); Game.hud.card("BOMMEL", "Miras alter Türstopper"); Sfx.music("boss", 0.3); await w(2.5); finish(0.7)
func boss_down() -> void:
	begin(); p.stage(p.floor_point(), PI); p.act("win", 0.15); snd("nilo_happy", -4); var g := p.global_position; c.shot(g + Vector3(-1.3, 0.9, -3.0), g + Vector3.UP * 0.8, g + Vector3(-0.9, 1.0, -2.6), g + Vector3.UP * 0.85, 2.2, 40, {"blur": 0.08}); await w(2.1); Sfx.music("world", 2.0)
	c.shot(Level.TOWER + Vector3(4.6, 2.2, 13.5), Level.TOWER + Vector3(0, 2.2, 4), Level.TOWER + Vector3(4.0, 2.6, 12.5), Level.TOWER + Vector3(0, 2.4, 4), 2.6, 44); await say("Abgeschlossen. War ja klar.", 0.3)
	l.make_lift(); c.shot(Vector3(6, 18.6, -121), Level.TOWER + Vector3(0, 5, 5), Vector3(10, 22, -117), Level.TOWER + Vector3(0, 19, 0), 3.6, 50, {"blur": 0.02}); await w(0.5); await say("Aber der Wind da drüben, der könnte mich tragen.", 0.4); p.play("idle", 0.2); finish(1.1)

# ---------------------------------------------------------------- Finale
func ending() -> void:
	if ending_started: return
	ending_started = true; begin(); Sfx.music("", 0.8); await dip(1.0, 0.45); var fk := p.funke; l.look.mood("abend"); var a := 0.42; var n := gal(a, 3.75); var o := out(a); var t := tang(a); p.stage(n, a + PI); p.act("offer"); fk.stage(n + Vector3(0.6, 1.5, 0.2), 9.0, true); var lamp := Level.TOWER + Vector3(0, 26.7, 0)
	c.shot(n - o * 0.5 + t * 2.7 + Vector3.UP * 0.55, n + Vector3.UP * 1.45 - o * 1.3, n - o * 0.4 + t * 2.3 + Vector3.UP * 0.6, n + Vector3.UP * 1.6 - o * 1.3, 2.2, 56, {"fill": 0.35}); Game.hud.black(0.0, 0.6); await w(1.0); fk.stage(n - o * 0.42 + Vector3.UP * 0.72, 6.0); await w(0.9)
	c.shot(gal(a + 0.20, 2.25, 0.95), n + Vector3.UP * 0.86, gal(a + 0.10, 2.35, 0.98), n + Vector3.UP * 0.88, 2.6, 46, {"blur": 0.12}); await say("Eigentlich darf ich da gar nicht allein ran.", -0.6)
	c.shot(n + o * 0.1 - t * 1.6 + Vector3.UP * 0.40, lamp + Vector3.DOWN * 0.9 + o * 1.0, n + o * 0.05 - t * 1.9 + Vector3.UP * 0.35, lamp + Vector3.DOWN * 0.5 + o * 0.6, 2.6, 60, {"fill": 0.3}); await w(0.25); snd("throw"); fk.stage(lamp + o * 0.9, 5.0); await w(0.75); fk.stage(lamp, 9.0); await w(0.25)
	fk.visible = false; snd("light_on"); Fx.burst("glow", lamp + o * 0.9, 3.0); l.light(1.0, 1.2); Game.hud.flash(Color(1.0, 0.86, 0.60), 0.5); Game.buzz(150, 0.8); Sfx.music("finale", 0.4); await w(1.3)
	l.look.mood("nacht", 6.0); c.shot(Vector3(8, 41, -128), Level.TOWER + Vector3(0, 26.5, 0), Vector3(50, 33, -84), Level.TOWER + Vector3(0, 20, 0), 7.5, 46, {"fov1": 40}); await w(7.2)
	# Draussen auf dem Meer
	l.look.mood("nacht"); var bp := Vector3(74, -0.12, -172); var by := atan2(-78.0, 27.0); var f := Vector3(sin(by), 0, cos(by)); var s := f.cross(Vector3.UP); boat(bp, by); l.lantern(1.0, 0.07); act("idle", 1.0, 0.0, 0.0); var bt := create_tween(); bt.tween_method(func(k: float) -> void: l.boat_at(bp + f * k * 3.2, by), 0.0, 1.0, 8.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	c.shot(bp + f * 5.6 + s * 1.9 + Vector3.UP * 1.5, bp + Vector3.UP * 1.8, bp + f * 6.6 + s * 1.5 + Vector3.UP * 1.6, bp + f * 2.6 + Vector3.UP * 1.9, 5.8, 36, {"blur": 0.07, "hand": 1.8, "fill": 0.5}); await w(1.7); act("see", 1.15, 0.0, 0.3); l.sweep(bp + f * 5.0 + Vector3.UP * 4.0 + s, 1.1); await w(3.9)
	# Nilo wartet
	var ae := atan2(78.0, -27.0); var k0 := gal(ae, 3.70); var oe := out(ae); var te := tang(ae); var box := l.seat(k0 - oe * 0.16, ae); p.stage(k0 + Vector3.UP * 0.36, ae); p.act("sit", 0.0); l.lantern(1.0); c.shot(k0 + oe * 1.9 + te * 1.4 + Vector3.UP * 1.95, k0 + Vector3.UP * 0.92, k0 + oe * 1.6 + te * 1.2 + Vector3.UP * 1.85, k0 + Vector3.UP * 0.95, 5.0, 40, {"blur": 0.12, "fill": 0.45}); await w(0.6); await say("So. Jetzt muss sie nur noch herschauen.", 0.8)
	p.act("notice", 0.35); c.shot(k0 - oe * 1.9 + te * 0.75 + Vector3.UP * 1.45, k0 + oe * 30 + Vector3.UP * -7.6, k0 - oe * 1.6 + te * 0.68 + Vector3.UP * 1.42, k0 + oe * 30 + Vector3.UP * -8.0, 4.4, 42, {"fill": 0.4}); await w(1.35); l.lantern(2.4); snd("coin", -12, 0.5); await w(0.3); snd("nilo_happy", -3); await w(0.3); await say("Da! Das ist unser Boot!", 0.1)
	c.shot(k0 + oe * 1.9 - te * 1.0 + Vector3.UP * 1.95, k0 + Vector3.UP * 0.92, k0 + oe * 1.55 - te * 0.85 + Vector3.UP * 1.75, k0 + Vector3.UP * 0.86, 7.5, 40, {"blur": 0.12, "fill": 0.45}); await w(1.6)
	# Die Feder laeuft ab
	p.act("rundown_sit", 0.4, 4.1); Sfx.music("", 2.6); glow(0.0, 3.2); for d: float in [0.18, 0.22, 0.28, 0.36, 0.46, 0.60, 0.78]: snd("tick", -5, 1.1 - d * 0.55); await w(d)
	snd("flameout", -8, 0.7); await w(0.9); await dip(1.0, 1.0); await w(0.7)
	# Mira ist da
	box.queue_free(); bt.kill(); boat(Vector3(9, -0.12, -118), 2.6, false); var a2 := 0.95; var m := gal(a2, 3.35); var tm := tang(a2); var om := out(a2); ashore(m - tm * 0.98, a2 + PI / 2); act("wind", 2.06, 0.80, 0.0); _ma.pause(); p.stage(m, a2 + PI / 2); p.act("rewind", 0.0); p.anim.pause()
	for i in 3: snd("ratchet", -3, 0.9 + i * 0.04); await w(0.62)
	c.shot(m + tm * 1.95 + om * 0.4 + Vector3.UP * 0.62, m + Vector3.UP * 0.78, m + tm * 1.7 + om * 0.3 + Vector3.UP * 0.85, m + Vector3.UP * 0.98, 3.0, 40, {"blur": 0.13, "fill": 0.5}); Game.hud.black(0.0, 0.5); p.anim.play(); _ma.play(); clicks(0.2, 0.3, 4, -3.0); glow(1.0, 1.6); await w(1.45); act("bend", 1.0, 0.0, 0.4); snd("nilo_happy", -8); await w(1.15)
	Sfx.music("memory", 1.2); p.act("greet", 0.2); var y0 := p.yaw; var yt := create_tween(); yt.tween_method(func(k: float) -> void: p.yaw = y0 + PI * k, 0.0, 1.0, 0.55).set_trans(Tween.TRANS_SINE); act("meet", 1.0, 1.0, 0.4); mira.position -= tm * 0.35
	c.shot(m + tm * 1.45 + om * 1.02 + Vector3.UP * 1.05, m - tm * 0.95 + Vector3.UP * 1.45, m + tm * 1.3 + om * 1.02 + Vector3.UP * 1.08, m - tm * 1.0 + Vector3.UP * 1.6, 3.4, 46, {"blur": 0.05, "fill": 0.6}); await w(0.5); await say("Na, wen haben wir denn hier?", 0.0, "mira")
	p.act("greet", 0.3, 2.5, 0.8); c.shot(m - tm * 1.55 + om * 0.75 + Vector3.UP * 1.25, m + Vector3.UP * 0.95, m - tm * 1.35 + om * 0.65 + Vector3.UP * 1.22, m + Vector3.UP * 0.96, 2.4, 38, {"blur": 0.13, "fill": 0.5}); await w(1.5)
	act("meet", 1.0, 3.6, 0.2); c.shot(m + tm * 0.95 + om * 0.80 + Vector3.UP * 1.12, m - tm * 0.85 + Vector3.UP * 1.36, m + tm * 0.72 + om * 0.68 + Vector3.UP * 1.12, m - tm * 0.85 + Vector3.UP * 1.37, 3.6, 38, {"blur": 0.13, "fill": 0.6}); await w(0.8); await say("Nilo.", 1.7, "mira")
	p.act("win", 0.15); snd("nilo_happy", -2); act("bend", 1.0, 0.0, 0.5); c.shot(m + om * 4.2 + tm * 0.6 + Vector3.UP * 1.5, m - tm * 0.5 + Vector3.UP * 1.05, m + om * 26 + tm * 13 + Vector3.UP * 9.0, Level.TOWER + Vector3(0, 21.5, 0), 13.0, 42, {"hand": 0.7}); Sfx.music("title", 2.0)
	if _all: Game.hud.black(0.0, 0.8)
	await get_tree().create_timer(2.3).timeout; p.play("wave", 0.3); await get_tree().create_timer(1.4).timeout; Game.hud.say(""); Game.hud.bars(false, true); _run = false; l.ended = true; Game.hud.ending_card()
