class_name Level
extends Welt
## Miras Inseln: Vorspann und Lehrgang, danach das Zuhause am Leuchtturm.

const TOWER := Vector3(-4, 15, -145)
const SUN_DIR := Vector3(-0.65, 0.60, 0.35)
var _lamp := 0.0
var _beam: Node3D
var _beam_m: ShaderMaterial
var _lens: StandardMaterial3D
var _lens_l: OmniLight3D
var _lift: Area3D
var _sails: Node3D
var _spin := 0.0
var _feder: SpringPad
var _feder_ort := Vector3.ZERO
var kette: Kette
var kette2: Kette                 ## die Birnen aus dem Zirkus
var _pf2: Array[Node3D] = []
var kette3: Kette                 ## die Birnen von der Bin-Bin-Insel
var _pf3: Array[Node3D] = []
var kette4: Kette                 ## die Birnen aus dem Schlummerland
var kette5: Kette                 ## die Birnen aus dem Aquarialand
var _besuch: Array[Volk] = []     ## Nummer 48 und Herr Gluck warten hier, bis ihre Welt dran ist
var wolke: Eckwolke
var rakete: Turmrakete            ## steckt im Turm; erst da, wenn sie gebraucht wird
var quer := 1.0                   ## wie hell die beiden waagerechten Strahlen sind
var mira_da: MiraDa
const LIEGEPLATZ := Vector3(21.5, -0.12, -133.4)
const HOF := Vector3(9.6, 15.2, -134.6)        ## hier steht Nilo, wenn er heimkommt

func _ready() -> void:
	grund("insel"); _sails = find_child("sails", true, false); _setup_tower(); _plant(); add_child(Inselnacht.new(), true); set_quality(Game.quality); _feder = $Feder1; _feder_ort = _feder.position; _feder_an(false)
	kette = Kette.new(); add_child(kette); var hof := Vector3(-4, 15, -132); kette.bauen([TOWER + Vector3(2.0, 12.5, 4.9), hof + Vector3(9.5, 6.4, 6.5), hof + Vector3(19.0, 5.05, -1.4)], Game.light_count("suess")); _pfosten(hof + Vector3(9.5, 0, 6.5), 6.5)
	kette2 = Kette.new(); add_child(kette2); kette2.bauen([TOWER + Vector3(-2.6, 12.0, 4.5), hof + Vector3(-10.8, 6.6, 4.2), hof + Vector3(-14.4, 5.4, -3.4)], Game.light_count("zirkus"), 30); for q: Vector3 in [Vector3(-10.8, 6.7, 4.2), Vector3(-14.4, 5.5, -3.4)]: _pf2.append_array(_pfosten(hof + Vector3(q.x, 0, q.z), q.y))
	kette2_an(Game.flags.has("zehn"))
	kette3 = Kette.new(); add_child(kette3); var vorn := [Vector3(-10.8, 6.7, 4.2), Vector3(-1.0, 7.2, 9.6), Vector3(9.5, 6.5, 6.5)]; kette3.bauen(vorn.map(func(q: Vector3) -> Vector3: return hof + q), Game.light_count("cyber"), 38, 0.52); _pf3 = _pfosten(hof + Vector3(-1.0, 0, 9.6), 7.3)
	kette4 = Kette.new(); add_child(kette4); kette4.bauen(_wendel(0.5), Game.light_count("traum"), 33); kette5 = Kette.new(); add_child(kette5); kette5.bauen(_wendel(0.5 + PI), Game.light_count("aqua"), 33)
	ketten(); kette3_an(Game.flags.has("fernrohr")); ballons(Game.flags.has("fernrohr")); if Game.flags.has("zirkus_fertig"): wolke_an()
	story = Story.new(); add_child(story); story.setup(self); ($Klingel as DeskBell).rung.connect(_bridge); ($Bommel as Bommel).beaten.connect(_boss_down); ($Knopf_Feder as Schalter).gedrueckt.connect(_feder_raus)
	if Game.flags.has("rakete"): raketenteile().baustelle()
	boot_heim(); if Game.flags.has("feder"): _feder_an(true); ($Knopf_Feder as Schalter).an = true
	if Game.flags.has("bruecke"): _bruecke(0.01)
	if Game.intro_done: zuhause()
	turmlicht(0.01)
	if fast: Game.state = Game.State.PLAY; Game.cam.make_current(); Game.hud.iris_in(0.1); Sfx.music("world"); return
	await get_tree().process_frame                                 # Funke haengt sich erst nach dem Aufbau ein
	match Game.entry:
		"neu": Game.entry = ""; story.von_vorn()
		"reise", "heim": Game.entry = ""; story.heimkehr()
		"weiter": Game.entry = ""; story.weiter()
		"test": pass
		_: story.title()
## Mit den Ballons schwebt das Boot ueber dem Wasser, ohne sie schwimmt es am Steg
func boot_heim() -> void: boat_at(LIEGEPLATZ + (Vector3.UP * 0.78 if Game.flags.has("fernrohr") else Vector3.ZERO), PI / 2)
func _process(dt: float) -> void:
	beat_time += dt; _spin += dt * 0.55
	if _sails: _sails.rotation.z = _spin
	if _beam: _beam.rotation.y = beat_time * 0.45; _beam_m.set_shader_parameter("power", _lamp * look.beam * quer)
	schaukeln()
	if Game.state == Game.State.PLAY and player: Sfx.intensity(Vector2(player.velocity.x, player.velocity.z).length() > 2.5)

# ---------------------------------------------------------------- Aufbau
func _beam_mesh(r0: float, r1: float, l: float) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.bottom_radius = r1; c.top_radius = r0; c.height = l; c.cap_top = false; c.cap_bottom = false; c.radial_segments = 28; c.rings = 1; m.mesh = c; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.extra_cull_margin = 200; return m
func _setup_tower() -> void:
	var g := $Turm.find_child("lens", true, false) as MeshInstance3D; _lens = (load("res://assets/materials/m_glass.tres") as StandardMaterial3D).duplicate(); g.material_override = _lens; _beam = Node3D.new(); _beam.position = TOWER + Vector3(0, 26.7, 0); add_child(_beam); _beam_m = ShaderMaterial.new(); _beam_m.shader = load("res://shaders/beam.gdshader"); _beam_m.set_shader_parameter("ende", 1.0); _beam_m.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); _beam_m.set_shader_parameter("power", 0.0)
	for i in 2: var b := _beam_mesh(0.7, 7.5, 95.0); b.rotation.x = -PI / 2 if i == 0 else PI / 2; b.position.z = (47.5 + 0.8) * (1 if i == 0 else -1); b.material_override = _beam_m; _beam.add_child(b)
	_lens_l = OmniLight3D.new(); _lens_l.omni_range = 22; _lens_l.light_color = Color(1, 0.68, 0.34); _lens_l.light_energy = 0; _beam.add_child(_lens_l); _beam.visible = false
## Sobald zehn Birnen an der Kette leuchten, brennt auch oben die Lampe wieder
func turmlicht(sec: float) -> void: light(1.0 if Game.flags.has("zehn") else 0.0, sec)
func light(power: float, sec: float) -> void:
	_beam.visible = true; var t := create_tween().set_parallel(); t.tween_property(self, "_lamp", power, sec); t.tween_property(_lens, "emission_energy_multiplier", 0.02 + power * 2.2, sec); t.tween_property(_lens_l, "light_energy", power * 3.2, sec); t.chain().tween_callback(func() -> void: _beam.visible = _lamp > 0.001)
## Gras und Blumen direkt auf die Grasflaechen der Inselmeshes streuen (deterministisch).
func _plant() -> void:
	var tuft := _first_mesh(Ent.glb("tuft")); var flower := _first_mesh(Ent.glb("flower")); var gm := ShaderMaterial.new(); gm.shader = load("res://shaders/grass.gdshader"); var rng := RandomNumberGenerator.new(); rng.seed = 7; gm.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); var dens := 17.0 if Look.plus() else 8.5
	for isl in $Inseln.get_children():
		var mi := isl.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D; var ar := mi.mesh.surface_get_arrays(0); var v: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]; var n: PackedVector3Array = ar[Mesh.ARRAY_NORMAL]; var c: PackedColorArray = ar[Mesh.ARRAY_COLOR]; var ix: PackedInt32Array = ar[Mesh.ARRAY_INDEX]; var cells: Dictionary = {}; var fl: Array[Transform3D] = []; var o := (isl as Node3D).position
		for t in range(0, ix.size(), 3):
			var a := ix[t]; var b := ix[t + 1]; var d := ix[t + 2]
			if n[a].y + n[b].y + n[d].y < 2.55 or v[a].y < -0.6: continue
			var ca := c[a]; if ca.g + ca.b > 0.5 and c[b].g + c[b].b > 0.5: continue
			var want := (v[b] - v[a]).cross(v[d] - v[a]).length() * 0.5 * dens; var k := int(want) + (1 if rng.randf() < fposmod(want, 1.0) else 0)
			for i in k:
				var r1 := sqrt(rng.randf()); var r2 := rng.randf(); var wa := 1.0 - r1; var wb := r1 * (1.0 - r2); var wc := r1 * r2; var col := ca * wa + c[b] * wb + c[d] * wc; if col.g + col.b > rng.randf_range(0.2, 0.6): continue
				var p := v[a] * wa + v[b] * wb + v[d] * wc; var s := rng.randf_range(0.7, 1.25); var x := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.8, 1.2), s)), p - Vector3.UP * 0.02); var key := Vector2i(floori(p.x / 9.0), floori(p.z / 9.0))
				if not cells.has(key): cells[key] = []
				cells[key].append(x); if rng.randf() < 0.12 / dens: fl.append(x)
		for key: Vector2i in cells: var g := _multi(tuft, cells[key], o, gm, rng); add_child(g); _grass.append(g)
		if fl.size() > 0: var f := _multi(flower, fl, o, null, rng); f.visibility_range_end = 40; add_child(f)
# ---------------------------------------------------------------- Handlung
func collect_item(i: int, mesh: Node3D) -> void: story.collect_item(i, mesh)
func _bruecke(ab: float) -> void: var a := find_children("Bruecke?", "", true, false); for i in a.size(): (a[i] as ButtonPlatform).show_up(ab + i * 0.24)
func _bridge() -> void:
	Game.flags["bruecke"] = true; Game.save_game(); _bruecke(0.35 if fast else 0.7)
	if not fast: story.bridge()
func _feder_an(on: bool) -> void: _feder.visible = on; _feder.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED; _feder.position = _feder_ort if on else _feder_ort + Vector3.DOWN * 30.0
## Der rote Knopf auf der Muehleninsel holt die Feder aus dem Boden
func _feder_raus() -> void:
	Game.flags["feder"] = true; Game.save_game(); await get_tree().create_timer(0.1 if fast else 0.55).timeout; _feder_an(true); _feder._v = -26.0; Sfx.play("spring", -2, 0.0, 0.8); Fx.burst("dust", _feder_ort + Vector3.UP * 0.3, 2.0); Fx.burst("wood", _feder_ort + Vector3.UP * 0.3); story.zeig(_feder_ort + Vector3.UP * 0.8, 1.7)
func kette2_an(on: bool) -> void:
	kette2.visible = on; for q in _pf2: q.visible = on; q.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
func kette3_an(on: bool) -> void:
	kette3.visible = on; for q in _pf3: q.visible = on; q.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
## Die Ketten fuer die beiden neuen Welten winden sich um den Turm, sobald die zwei Besucher da waren
func _wendel(ab: float) -> Array:
	var z: Array = []
	for i in 34: var k := i / 33.0; var y := lerpf(22.9, 5.2, k); var a := ab + k * TAU * 1.3; var r := 4.02 - y * 0.055 + 0.20; z.append(TOWER + Vector3(sin(a) * r, y, cos(a) * r))
	return z
func raketenteile() -> Turmrakete:
	if rakete == null: rakete = Turmrakete.new(); rakete.setup(self)
	return rakete
func ketten() -> void: var on := Game.flags.has("besucher"); kette4.visible = on; kette5.visible = on
## Nummer 48 und Herr Gluck trinken bei Mira Kakao, bis Nilo mit ihnen losfaehrt
func besuch_da(an: bool) -> void:
	for v in _besuch: v.queue_free()
	_besuch.clear(); if not an or not Game.flags.has("besucher"): return
	for q: Array in [["traum_da", 18, "Nummer 48", "nr48", 7.4, -139.0, 0.5, "schlaf"], ["aqua_da", 26, "Herr Gluck", "gluck", 5.4, -137.2, 0.8, "idle"]]:
		if Game.flags.has(q[0]): continue
		var v := Volk.new(); v.form = q[1]; v.wer = q[2]; v.rolle = q[3]; v.laune = q[7]; v.position = boden_an(Vector3(q[4], 15.2, q[5])); v.rotation.y = q[6]; add_child(v); _besuch.append(v)
func rede(v: Volk) -> String:
	if v.rolle == "nr48": return "Chrrr ... Was? Ich hab nicht geschlafen.\nSchön wär's. Fahren wir bald ins Schlummerland?"
	if v.rolle == "gluck": return "Der Kakao ist gut, der Kakao ist sehr gut, blubb!\nNur die Haut schwimmt mir jetzt immer vor den Augen."
	return v.text
## Die dicke Wolke bleibt da haengen, wo Mira sie zum ersten Mal gesehen hat
func wolke_an() -> void:
	if wolke: return
	var h := boden_an(HOF); var r := Vector3(-128, 0, 92) - h; r.y = 0; r = r.normalized(); wolke = Eckwolke.new(); add_child(wolke); wolke.global_position = h + r * 205.0 + r.cross(Vector3.UP) * 26.0; wolke.rotation.y = atan2(-r.x, -r.z); wolke.staerke = 0.35 if Game.flags.has("fernrohr") else 0.0
func _pfosten(fuss: Vector3, h: float) -> Array[Node3D]: var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.09; c.bottom_radius = 0.13; c.height = h + 1.0; m.mesh = c; m.position = fuss + Vector3.UP * (h - 1.0) * 0.5; m.material_override = load("res://assets/materials/m_wood.tres"); add_child(m); var b := StaticBody3D.new(); add_child(b); b.position = fuss; Ent.cyl(b, 0.16, h, h * 0.5); return [m, b]

# ---------------------------------------------------------------- Zuhause
## Nach dem Vorspann: Mira ist da, Bommel haelt die Tuer auf, die Kette zeigt die gefundenen Birnen
func zuhause() -> void:
	if mira_da: return
	var b := get_node_or_null("Bommel"); if b: b.name = "Weg"; b.queue_free()
	if _lift: _lift.queue_free(); _lift = null
	mira_da = MiraDa.new(); mira_da.position = boden_an(HOF + Vector3(1.6, 0, -2.4)); mira_da.rotation.y = -0.5; add_child(mira_da)
	var t := StaticBody3D.new(); t.name = "BommelDa"; t.position = boden_an(TOWER + Vector3(2.3, 0, 6.6)); t.rotation.y = 0.25; add_child(t); var m := Ent.glb("grummel"); m.scale = Vector3.ONE * 2.2; t.add_child(m); (m.find_child("AnimationPlayer", true, false) as AnimationPlayer).play("idle", -1, 0.55); Ent.cyl(t, 0.95, 1.6, 0.8)
	var a := Area3D.new(); a.collision_layer = 0; a.collision_mask = 2; t.add_child(a); Ent.sphere(a, 3.0, 0.6); a.body_entered.connect(func(n: Node3D) -> void: if n is Nilo and Game.state == Game.State.PLAY: Game.hint.emit("@Bommel@Hmpf.")); a.body_exited.connect(func(n: Node3D) -> void: if n is Nilo: Game.hint.emit(""))
	kette.zeige(Game.light_count("suess")); kette2.zeige(Game.light_count("zirkus")); kette3.zeige(Game.light_count("cyber")); kette4.zeige(Game.light_count("traum")); kette5.zeige(Game.light_count("aqua")); besuch_da(true)
func boden_an(p: Vector3) -> Vector3: var h := boden.hoehe(p.x, p.z) if boden else p.y; return Vector3(p.x, h if h > -50.0 else p.y, p.z)
func mira_sagt() -> String:
	var n := Game.light_count("suess"); var alle := Lichter.zahl("suess")
	if n == 0: return "Steig ruhig in den Eimer, der hält dich aus.\nIch lasse dich damit zum Boot runter."
	if n < Lichter.noetig("suess"): return "Toll, du hast schon %s gefunden!\nJetzt %s, dann ist es hell genug." % ["eine Birne" if n == 1 else "%d Birnen" % n, "fehlt nur noch eine" if Lichter.noetig("suess") - n == 1 else "fehlen noch %d" % (Lichter.noetig("suess") - n)]
	var z := Game.light_count("zirkus"); var rest := alle - n + Lichter.zahl("zirkus") - z + (Lichter.zahl("cyber") - Game.light_count("cyber") if Game.flags.has("cyber_da") else 0)
	for w_: String in ["traum", "aqua"]: if Game.flags.has(w_ + "_da"): rest += Lichter.zahl(w_) - Game.light_count(w_)
	if not Game.flags.has("zirkus_da"): return "Hast du das Blinken gesehen? Das kommt vom Zirkus Absurdio,\nund da ruft jemand um Hilfe. Fahr bitte mal hin."
	if not Game.flags.has("show"): return "Im Zirkus ist also der Strom weg? Die Armen!\nHoffentlich kannst du ihnen helfen."
	if not Game.flags.has("cyber_da"): return "Die Wolke hängt immer noch da. Mit den Ballons am Boot\nkommst du bestimmt rauf. Aber zieh dir einen Schal an!"
	if not Game.flags.has("bin_fest"): return "Eine ganze Stadt in einer Wolke? Das gibt es doch gar nicht!\nHilf den Leuten da oben ruhig, ich komme hier klar."
	if Game.flags.has("rakete"): return "Du hast wirklich jede einzelne Birne gefunden, Nilo!\nFehlt nur noch, dass der Turm endlich abhebt." if rest == 0 else "Ich bau schon mal weiter. Hast du meinen Schraubenschlüssel gesehen?\nUnd %s noch irgendwo rum." % ("eine Birne liegt" if rest == 1 else "%d Birnen liegen" % rest)
	var t := Game.flags.has("traum_fest"); var a := Game.flags.has("aqua_fest")
	if t and a: return "Da fehlen noch ein paar Birnen an den alten Ketten.\nSchau auf die Karte, dann findest du sie bestimmt."
	if t or a: return "%s ist gerettet, das hast du toll gemacht!\nJetzt wartet noch %s auf dich." % ["Das Schlummerland" if t else "Das Aquarialand", "das Aquarialand" if t else "das Schlummerland"]
	return "Hast du dich schon entschieden? Schlummerland oder Aquarialand?\nBeide sind auf deiner Karte, nimm einfach das Boot."
func _boss_down() -> void:
	if fast: make_lift(); Sfx.music("world", 2.0)
	else: story.boss_down()
func make_lift() -> void:
	if _lift: return
	_lift = Area3D.new(); _lift.collision_layer = 0; _lift.collision_mask = 2; _lift.position = TOWER + Vector3(0, 0, 7.4); add_child(_lift); Ent.cyl(_lift, 1.5, 26.0, 13.0); var b := _beam_mesh(1.4, 1.4, 27.0); b.position.y = 13.5; var m := _beam_m.duplicate() as ShaderMaterial; m.set_shader_parameter("ende", 0.0); m.set_shader_parameter("power", 0.55); m.set_shader_parameter("scroll", 0.5); m.set_shader_parameter("along", 0.6); b.material_override = m; _lift.add_child(b); Sfx.play("appear"); _lift.body_entered.connect(func(n: Node3D) -> void: if n is Nilo and n.st != Nilo.S.LIFT and not story.ending_started and not ended: n.st = Nilo.S.LIFT; n.play("hover"); Sfx.play("whoosh"))
func _physics_process(dt: float) -> void:
	if player and player.st == Nilo.S.LIFT and not ended:
		var c := _lift.position; player.velocity.x += (c.x - player.global_position.x) * dt * 14.0; player.velocity.z += (c.z - player.global_position.z) * dt * 14.0
		if player.global_position.y > TOWER.y + 25.5:
			player.st = Nilo.S.LOCK; _lift.set_deferred("monitoring", false)
			if fast: ended = true; player.set_physics_process(false)
			else: story.ending()

# ---------------------------------------------------------------- Requisiten
## Der Lichtkegel streicht einmal ueber das Boot
func sweep(pos: Vector3, sec: float) -> void:
	var o := OmniLight3D.new(); o.position = pos; o.omni_range = 13; o.light_color = Color(1, 0.80, 0.52); o.light_energy = 0.0; add_child(o); var t := create_tween(); t.tween_property(o, "light_energy", 5.0, sec * 0.45).set_trans(Tween.TRANS_SINE); t.tween_property(o, "light_energy", 1.5, sec); t.tween_interval(3.0); t.tween_callback(o.queue_free)
func seat(pos: Vector3, yaw: float) -> Node3D:
	var m := MeshInstance3D.new(); m.mesh = _first_mesh(Ent.glb("crate")); var b := m.mesh.get_aabb(); var k := 0.40 / b.size.y; m.scale = Vector3(k * 1.3, k, k * 0.95); m.position = pos + Vector3.UP * (-b.position.y * k); m.rotation.y = yaw; add_child(m); return m
