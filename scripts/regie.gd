class_name Regie
extends Node
## Werkzeug fuer Zwischensequenzen. Zweimal tippen ueberspringt eine Szene.

var l: Welt
var c: Cine
var p: Nilo
var mira: Node3D
var _ma: AnimationPlayer
var _all := false
var _tap_t := -9.0
var _run := false
var _oars: Array[Node3D] = []

func setup(lv: Welt) -> void:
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
## Die Welt steht still, nur Nilo, Kamera, Funken und alles in dabei bewegen sich weiter
var _still: Array[Node] = []
func anhalten(dabei: Array = []) -> void:
	for n: Variant in [self, c, p, p.funke, Game.cam, Fx] + dabei: if n is Node and is_instance_valid(n) and not n in _still: _still.append(n); (n as Node).process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
func weiterlaufen() -> void:
	if _still.is_empty(): return
	for n: Variant in _still: if is_instance_valid(n): (n as Node).process_mode = Node.PROCESS_MODE_INHERIT
	_still.clear(); get_tree().paused = false
## Sucht rund um Nilo einen Blickwinkel, aus dem ihn nichts verdeckt. orte sind Kameraorte relativ zu ihm, yaw der Wunschwinkel.
## Ist ringsum alles zu, rueckt die Kamera heran (k < 1).
func freier_winkel(g: Vector3, yaw: float, orte: Array) -> Dictionary:
	var sp := l.get_world_3d().direct_space_state; var ball := SphereShape3D.new(); ball.radius = 0.24; var q := PhysicsShapeQueryParameters3D.new(); q.shape = ball; q.collision_mask = 1; q.exclude = [p.get_rid()]; var kopf := g + Vector3.UP * 1.0; var best := {"yaw": yaw, "k": 0.0}
	for dy: float in [0.0, 0.4, -0.4, 0.8, -0.8, 1.2, -1.2, 1.7, -1.7, 2.3, -2.3, PI]:
		var r := Basis(Vector3.UP, yaw + dy); var k := 1.0; var vor := Vector3.INF
		for o: Vector3 in orte:
			var z := g + r * o; q.transform.origin = kopf; q.motion = z - kopf; k = minf(k, sp.cast_motion(q)[0]); if vor != Vector3.INF and k >= 0.999: q.transform.origin = vor; q.motion = z - vor; if sp.cast_motion(q)[0] < 0.999: k = minf(k, 0.8)
			vor = z
		if k >= 0.999: return {"yaw": yaw + dy, "k": 1.0}
		if k > float(best.k): best = {"yaw": yaw + dy, "k": k}
	best.k = clampf(float(best.k) * 0.92, 0.35, 1.0); return best
## Steht zwischen Film- und Spielkamera etwas im Weg?
func _bahn_frei() -> bool:
	var ball := SphereShape3D.new(); ball.radius = 0.2; var q := PhysicsShapeQueryParameters3D.new(); q.shape = ball; q.collision_mask = 1; q.exclude = [p.get_rid()]; q.transform.origin = c.global_position; q.motion = Game.cam.global_position - c.global_position; return l.get_world_3d().direct_space_state.cast_motion(q)[0] > 0.98
func finish(blend := 1.0) -> void:
	weiterlaufen(); p.release(); Game.hud.say(""); Game.hud.bars(false); _run = false; mira.visible = false
	if _all or blend <= 0.0: Game.cam.make_current(); Game.hud.black(0.0, 0.5)
	elif c.global_position.distance_to(Game.cam.global_position) > 18.0 or not _bahn_frei(): Game.cam.live = true; Game.cam.make_current(); Game.hud.black(1.0, 0.0); Game.hud.black(0.0, 0.55)      # weit weg: Schnitt statt Flug durch alles, was dazwischen steht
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

# ---------------------------------------------------------------- Reisen
## Nilo sitzt allein im Boot und faehrt von a nach b
func im_boot(a: Vector3, b: Vector3, sek: float) -> Tween:
	var d := b - a; var yaw := atan2(d.x, d.z); l.lantern(0.8, 0.10); p.stage(a, yaw); p.act("sit"); var t := create_tween()
	t.tween_method(func(k: float) -> void: l.boat_at(a.lerp(b, k), yaw); l.schaukeln(); p.global_position = l.boat.to_global(Vector3(0, 0.52, -0.35)), 0.0, 1.0, sek); return t
## Zur Wolke und ins Schlummerland geht es mit den Ballons, sonst uebers Wasser
static func fliegt(a: String, b: String) -> bool: return a in ["cyber", "traum"] or b in ["cyber", "traum"]
func abfahrt(w_: String) -> void:
	begin(); p.funke.visible = true; var flug := fliegt(w_, l.welt); var a := l.boat.position; a.y = l._boat_y if flug or l.welt == "insel" else -0.12; var f := l.boat.global_basis.z; f.y = 0; f = f.normalized(); await dip(1.0, 0.3); l.ballons(flug); var hoch := Vector3.UP * (9.0 if flug else 0.0); var t := im_boot(a + f * 5.0, a + f * 16.0 + hoch, 6.0); Game.hud.black(0.0, 0.4); p.funke.stage(a + f * 7.0 + Vector3.UP * 1.7 + hoch * 0.2, 4.0, true)
	var s := f.cross(Vector3.UP)
	if flug: c.shot(a + f * 13.0 + s * 6.0 + Vector3.UP * 2.6, a + f * 6.0 + Vector3.UP * 2.4, a + f * 11.5 + s * 7.4 + Vector3.UP * 3.0, a + f * 11.0 + Vector3.UP * 6.8, 3.4, 48, {"blur": 0.03, "hand": 1.4}); snd("whoosh", -8, 0.6)
	else: c.shot(a + f * 11.0 + s * 3.6 + Vector3.UP * 1.3, a + f * 6.0 + Vector3.UP * 1.1, a + f * 10.0 + s * 4.4 + Vector3.UP * 1.9, a + f * 12.0 + Vector3.UP * 1.3, 3.4, 42, {"blur": 0.05, "hand": 1.4}); snd("splash", -14, 0.8)
	await w(2.9); Game.hud.say(""); Sfx.music("", 0.6); await dip(1.0, 0.45); t.kill(); Game.travel(w_, "reise")

## Weiterspielen oder zum zweiten Mal hier: kurz, ohne grosse Szene
func landen(stimmung: String, musik: String) -> void:
	Game.state = Game.State.CUTSCENE; Game.hud.black(1.0, 0.0); if stimmung != "": l.look.mood(stimmung)
	var h := l.start; var y := l.start_yaw
	if Game.entry in ["weiter", ""]:
		for q: Checkpoint in l.laternen(): if str(q.name) == Game.last_lamp.get(l.welt, ""): h = q.platz(); y = q.face
	Game.entry = ""; p.release(); p.glow_k = 1.0; p.funke.visible = true; p.funke.release(); p.checkpoint = h; p.checkpoint_yaw = y; p.teleport(h + Vector3.UP * 0.1, y); p.schutz = h; Game.cam.make_current(); Game.cam.snap(y + PI); Sfx.music(musik, 0.8); await get_tree().create_timer(0.35).timeout; Game.hud.black(0.0, 0.8); Game.state = Game.State.PLAY

# ---------------------------------------------------------------- N0L1
## Neuer Aufsatz: Nilo hebt ihn hoch, N0L1 schnappt ihn sich und steckt ihn auf
func aufsatz_szene(f: AufsatzFund) -> void:
	begin(); var d: Dictionary = Aufsaetze.LISTE[f.id]; var g := p.floor_point(); var fw := freier_winkel(g, Game.cam.yaw + 0.35, [Vector3(1.0, 1.0, 4.3), Vector3(0.6, 0.95, 3.8)]); var yaw: float = fw.yaw; var nk: float = fw.k; var r := Basis(Vector3.UP, yaw); anhalten([f]); p.stage(g, yaw); p.act("freu_nass" if nass() else "win", 0.12); snd("appear", 0.0); Fx.burst("blasen", f.global_position + Vector3.UP * 0.6, 1.4); var m := f._m; m.top_level = true; var a := m.global_position
	var t := create_tween(); t.tween_method(func(k: float) -> void: m.global_position = a.lerp(g + Vector3.UP * 1.40, k) + Vector3.UP * sin(k * PI) * 0.4; m.rotation.y = yaw + PI + (1.0 - k) * 7.0; m.scale = Vector3.ONE * lerpf(1.7, 1.0, k), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	c.shot(g + r * (Vector3(1.0 * nk, 1.0, 4.3 * nk)), g + r * Vector3(-0.9, 1.15, 0), g + r * (Vector3(0.6 * nk, 0.95, 3.8 * nk)), g + r * Vector3(-0.85, 1.2, 0), 2.6, 42, {"blur": 0.09, "ease": "out", "fill": 0.35}); Game.hud.card(str(d.name).to_upper(), d.kurz); await w(0.5); snd("nilo_happy", -5); await w(1.7)
	if t: t.kill()
	var n := p.n0l1; fw = freier_winkel(g, yaw, [Vector3(1.2, 1.15, -2.0), Vector3(0.8, 1.0, -1.75)]); nk = fw.k; if absf(float(fw.yaw) - yaw) > 0.01: yaw = fw.yaw; r = Basis(Vector3.UP, yaw); p.stage(g, yaw)      # Schnitt: im neuen Bild darf er anders herum stehen
	c.shot(g + r * Vector3(1.2 * nk, 1.15, -2.0 * nk), g + r * Vector3(0.02, 0.62, 0), g + r * Vector3(0.8 * nk, 1.0, -1.75 * nk), g + r * Vector3(0.0, 0.60, 0), 3.4, 42, {"blur": 0.10, "fill": 0.5}); p.play("schwimm_ruhe" if nass() else "idle", 0.2); n.setze(""); var von := m.global_position; var mi := f._i.position; n.spiel("einrasten", 0.1, 0.9); snd("servo", -8)
	var t2 := create_tween(); t2.tween_method(func(k: float) -> void: m.global_position = von.lerp(g + r * Vector3(0, 0.325, -0.42), k) + r * Vector3(0, sin(k * PI) * 0.25, -sin(k * PI) * 0.3); m.rotation.y = yaw; m.scale = Vector3.ONE; f._i.position = mi * (1.0 - k), 0.0, 1.0, 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await w(0.76); t2.kill(); f.queue_free(); n.setze(f.id); snd("aufsatz"); Fx.burst("blasen", g + r * Vector3(0, 0.4, -0.35), 1.0); Game.buzz(40, 0.6); await w(0.45); n.schleife("huck", 0.3); await say(d.fund, 0.2, "n0l1")
	Game.cam.snap(yaw + PI); finish(0.9); n.schleife("huck", 0.2); Game.hud.gadget.zeige(4.0); await get_tree().create_timer(0.7).timeout; Game.hint.emit(d.hinweis); var los := Time.get_ticks_msec(); var fid := f_id(d)
	while Time.get_ticks_msec() - los < 14000 and not Game.kalt.has(fid) and not Game.vorrat.has(fid): await get_tree().process_frame
	if Game.hud._note_raw == d.hinweis: Game.hint.emit("")
func f_id(d: Dictionary) -> String: return Aufsaetze.LISTE.find_key(d)

# ---------------------------------------------------------------- Lichter
## Treibt Nilo gerade im Wasser?
func nass() -> bool: return l.schwimmbar and l.tauch(p.global_position + Vector3.UP * 0.6) > 0.1
## Kurzer Blick auf etwas, das gerade erschienen ist
func zeig(ziel: Vector3, sek := 2.0, laut := "", was: Node = null) -> void:
	if l.fast or _run: return
	begin(); anhalten([was]); var d := p.global_position - ziel; d.y = 0; d = d.normalized() if d.length() > 0.5 else Vector3.BACK; var s := d.cross(Vector3.UP); p.stage(p.global_position, p.yaw); p.play("schwimm_ruhe" if nass() else "idle", 0.2); if laut != "": snd(laut)
	var fw := freier_winkel(ziel - Vector3.UP, atan2(d.x, d.z), [Vector3(1.6, 3.2, 6.5), Vector3(1.0, 2.7, 5.0)]); var r := Basis(Vector3.UP, fw.yaw); var k: float = fw.k
	c.shot(ziel + r * Vector3(1.6 * k, 2.2 * k, 6.5 * k), ziel, ziel + r * Vector3(1.0 * k, 1.7 * k, 5.0 * k), ziel + Vector3.UP * 0.2, sek, 42, {"blur": 0.05}); await w(sek); finish(0.8)
## Birnchen gefunden: Nilo haelt es hoch, Name und Zaehler
func licht(b: Node3D, name_: String, zahl: String) -> void:
	begin(); Sfx.play("licht"); Game.buzz(120, 0.8); p.inv = 0; var fp := p.floor_point(); var luft := p.global_position.y - fp.y > 2.5; var g := p.global_position if luft or fp.y < -0.3 else fp; var fw := freier_winkel(g, Game.cam.yaw + 0.30, [Vector3(1.3, 1.0, 3.6), Vector3(0.7, 0.9, 2.9)]); var yaw: float = fw.yaw; var nk: float = fw.k; anhalten([b]); p.stage(g, yaw); p.act("freu_nass" if nass() else "win", 0.12); var r := Basis(Vector3.UP, yaw)
	b.top_level = true; var from := b.global_position; Fx.burst("glow", from, 1.4); Fx.ring(g, 3.0, 0.5); var t := create_tween(); t.tween_method(func(k: float) -> void: b.global_position = from.lerp(g + Vector3.UP * 1.92, k) + Vector3.UP * sin(k * PI) * 0.5; b.rotation.y = k * TAU * 1.5; b.scale = Vector3.ONE * lerpf(1.0, 0.72, k), 0.0, 1.0, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	c.shot(g + r * Vector3(1.3 * nk, 1.0, 3.6 * nk), g + r * Vector3(-1.05, 1.32, 0), g + r * Vector3(0.7 * nk, 0.9, 2.9 * nk), g + r * Vector3(-0.92, 1.36, 0), 2.6, 42, {"blur": 0.09, "ease": "out", "fill": 0.35}); Game.hud.lichtkarte(name_, zahl); await w(0.6); snd("nilo_happy", -4); await w(1.75)
	if t: t.kill()
	Fx.burst("glow", g + Vector3.UP * 1.9, 1.0); b.queue_free(); Game.hud.lichtkarte_weg(); Game.cam.snap(yaw - 0.30); finish(0.6); if luft and not nass(): p.velocity.y = Nilo.v0(2.4); p._hover = Nilo.HOVER
	l.nach_licht(Game.light_count(l.welt))

## Zwei bunte Eintrittskarten in Nilos rechter Hand
func karten() -> Node3D:
	var sk := p.model.find_child("Skeleton3D", true, false) as Skeleton3D; var n := BoneAttachment3D.new(); n.bone_name = "hand.R"; sk.add_child(n)
	for i in 2:
		var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(0.30, 0.15, 0.006); m.mesh = b; m.material_override = load("res://assets/materials/c_%s.tres" % ["gelb", "rot"][i]); m.position = Vector3(0.02 * i, 0.19, 0.012 * i); m.rotation.z = PI / 2 - 0.15 + 0.3 * i; n.add_child(m); var st := MeshInstance3D.new(); var b2 := BoxMesh.new(); b2.size = Vector3(0.21, 0.09, 0.009); st.mesh = b2; st.material_override = load("res://assets/materials/c_creme.tres"); m.add_child(st)
	return n
## Idas Postkarte in Nilos rechter Hand
func _postkarte() -> Node3D:
	var sk := p.model.find_child("Skeleton3D", true, false) as Skeleton3D; var n := BoneAttachment3D.new(); n.bone_name = "hand.R"; sk.add_child(n); var k := karte_ida(0.34); k.position = Vector3(0.02, 0.20, 0); k.rotation.z = PI / 2 - 0.1; n.add_child(k); return n
func karte_ida(breit: float) -> Node3D:
	var n := Node3D.new(); for i in 2: var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(breit, breit * 0.664); m.mesh = q; var mt := StandardMaterial3D.new(); mt.albedo_texture = load("res://assets/welt/postkarte_%s.webp" % ["vorn", "hinten"][i]); mt.roughness = 0.85; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; m.material_override = mt; m.rotation.y = PI * i; m.position.z = 0.002 - 0.004 * i; n.add_child(m)
	return n
