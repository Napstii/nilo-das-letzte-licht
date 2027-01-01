class_name Aufklappbuch
extends Node3D
## Riesiges Aufklappbuch mit vier Seiten. Wer oben an die rote Lasche springt, blaettert um: Die alte Seite klappt flach, das Blatt schwingt herueber, die neue richtet sich auf.
## Vorn (+z) liest man. Jedes Teil: [Modell, x, Hoehe ueber der Seite, z, Art, Werte]. Arten: fest, klapp (legt sich hin), hub (taucht ab), fahr (gleitet hin und her), bild (nur Kulisse)
const OBEN := 0.84
const SEITEN := [
	{"text": "Das ist das Schloss.\nWer ganz oben\nan der Lasche zieht,\nblättert um.", "teile": [["pop_schloss", 0, 0, -4.4, "bild"], ["pop_turm0", -7.4, 0, 1.6, "fest"], ["pop_turm1", -4.0, 0, -0.2, "fest"], ["pop_turm2", -0.2, 0, -1.8, "hub", {"h": 2.4, "zeit": 4.2, "phase": 0.0}], ["pop_turm3", 4.0, 0, -1.4, "fest"]], "lasche": [4.0, 5.67, -1.9]},
	{"text": "Im Wald legen sich die Bäume hin,\nwenn sie müde sind.\nLange schlafen sie nicht.", "teile": [["pop_wald", 0, 0, -4.6, "bild"], ["pop_baum0", 7.2, 0, 1.8, "klapp", {"zeit": 4.6, "phase": 0.0}], ["pop_baum1", 3.9, 0, 0.2, "klapp", {"zeit": 4.6, "phase": 3.35}], ["pop_baum2", 0.4, 0, -1.6, "klapp", {"zeit": 4.6, "phase": 2.1}], ["pop_baum1", -3.2, 0, 0.6, "klapp", {"zeit": 4.6, "phase": 0.85}], ["pop_baum3", -5.6, 0, -2.0, "klapp", {"zeit": 4.6, "phase": 2.95, "weg": 1.0}], ["pop_baum2", -7.6, 0, 1.0, "klapp", {"zeit": 4.6, "phase": 4.2}]], "lasche": [-5.6, 0, -2.0, 5]},
	{"text": "Das Meer ist nass.\nWer hineinfällt,\nfängt vorne wieder an.", "wasser": true, "teile": [["pop_meer", 0, 0, -4.6, "bild"], ["pop_welle", -6.0, 0, 3.9, "fahr", {"dx": 3.4, "zeit": 6.0, "phase": 0.0}], ["pop_schiff", 2.0, 0, 1.3, "fahr", {"dx": 4.8, "zeit": 8.0, "phase": 1.0}], ["pop_wal", -3.4, 0, -1.3, "hub", {"h": 1.9, "zeit": 4.6, "phase": 0.6, "dx": 1.8}], ["pop_planet2", 3.9, 0, -2.3, "fahr", {"dx": 1.6, "zeit": 5.0, "phase": 2.0}], ["pop_planet3", 7.9, 0, -1.2, "fest"]], "lasche": [7.9, 5.97, -1.2]},
	{"text": "Und das ist die Rakete.\nSie steht schon seit Jahren hier\nund wartet, dass jemand mitfliegt.", "teile": [["pop_all", 0, 0, -5.0, "bild"], ["pop_rakete", 0, 0, -1.6, "fest"], ["pop_planet0", -3.2, 0, 2.6, "fahr", {"dx": 1.6, "zeit": 4.0, "phase": 0.0}], ["pop_planet1", -7.0, 0, 0.0, "klapp", {"zeit": 4.4, "phase": 0.6}], ["pop_planet2", -4.4, 0, -3.3, "hub", {"h": 2.2, "zeit": 4.4, "phase": 0.0}], ["pop_planet3", 4.6, 0, -3.2, "fahr", {"dz": 2.0, "zeit": 4.2, "phase": 0.5}]], "lasche": [6.9, 0, 0.0, -1]},
]
class Teil:
	var n: AnimatableBody3D; var art := "fest"; var o := Vector3.ZERO; var w := {}; var auf := 0.0; var h := 0.0; var bild := false
var seite := 0
var _teile: Array[Teil] = []
var _alt: Array[Teil] = []
var _lasche: Node3D
var _schild: Label3D
var _blatt: Node3D
var _t := 0.0
var _um := -1.0                       ## laeuft gerade das Umblaettern? Zeit seit dem Ziehen
var _von := Vector3.ZERO
var _meer: MeshInstance3D
var _rakete := -1.0
func _ready() -> void:
	add_child(Ent.glb("buch")); _blatt = Node3D.new(); _blatt.position.y = OBEN + 0.03; add_child(_blatt); _blatt.add_child(Ent.glb("buchseite")); _blatt.visible = false
	_schild = Label3D.new(); var fv := FontVariation.new(); fv.base_font = load("res://assets/fonts/PatrickHand.ttf"); fv.variation_embolden = 0.55; _schild.font = fv; _schild.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; _schild.font_size = 96; _schild.pixel_size = 0.0068; _schild.modulate = Color(0.20, 0.13, 0.10); _schild.outline_size = 0; _schild.shaded = true; _schild.rotation = Vector3(-PI / 2, 0, 0); _schild.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; _schild.double_sided = false; add_child(_schild)
	_meer = MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(19.6, 11.6); _meer.mesh = q; _meer.material_override = load("res://assets/materials/d_pappeblau.tres"); _meer.position.y = OBEN + 0.02; _meer.visible = false; add_child(_meer)
	_lasche = Ent.glb("pop_lasche"); add_child(_lasche); seite = 3 if Game.erledigt("traum", "kind6") else 0; _teile = _baue(seite); for t in _teile: t.auf = 1.0
	if seite == 3: _lasche.visible = false
	_zeig(seite); _setz(0.0)
func _baue(i: int) -> Array[Teil]:
	var r: Array[Teil] = []
	for q: Array in SEITEN[i].teile:
		var t := Teil.new(); t.n = AnimatableBody3D.new(); t.n.sync_to_physics = false; t.n.collision_layer = 1; t.n.add_to_group("glatt"); t.n.add_to_group("duenn"); add_child(t.n); var m := Ent.glb(q[0]); Ent.frei(m); t.n.add_child(m); t.art = q[4]; t.bild = t.art == "bild"; t.o = Vector3(q[1], OBEN + q[2], q[3]); t.w = q[5] if q.size() > 5 else {}
		for b: StaticBody3D in m.find_children("*", "StaticBody3D", true, false):                     # Kollision gehoert zum bewegten Koerper
			for c in b.get_children(): if c is CollisionShape3D: var g := t.n.global_transform.affine_inverse() * (c as Node3D).global_transform; c.owner = null; b.remove_child(c); t.n.add_child(c); (c as Node3D).transform = g
			b.queue_free()
		r.append(t)
	return r
func _zeig(i: int) -> void: _schild.text = SEITEN[i].text; _schild.position = Vector3(2.9 if i != 1 else -6.6, OBEN + 0.045, 4.2); _meer.visible = SEITEN[i].has("wasser"); _schild.modulate = Color(0.95, 0.93, 0.85) if _meer.visible else Color(0.20, 0.13, 0.10)
## Lage eines Teils zur Zeit t: Winkel zum Liegen (0 steht), Versatz
func lage(t: Teil, zeit: float) -> Array:
	var v := Vector3.ZERO; var w := 0.0
	if t.art != "fest" and not t.bild:
		var ph: float = fposmod(zeit + t.w.phase, t.w.zeit) / t.w.zeit; var s := 0.5 - 0.5 * cos(ph * TAU)
		if t.art == "fahr": v = Vector3(t.w.get("dx", 0.0), 0, t.w.get("dz", 0.0)) * (s * 2.0 - 1.0)
		if t.art == "hub": v = Vector3(t.w.get("dx", 0.0) * sin(ph * TAU), -t.w.h * smoothstep(0.35, 0.65, s), 0)
		if t.art == "klapp":
			var weg: float = t.w.get("weg", 1.3); var steht: float = t.w.zeit - weg - 0.7; var x: float = ph * t.w.zeit
			if x > steht + 0.35 and x < steht + 0.35 + weg: w = 1.0
			elif x > steht: w = smoothstep(0.0, 0.35, x - steht) if x < steht + 0.36 else 1.0 - smoothstep(0.0, 0.35, x - steht - 0.35 - weg)
			elif x > steht - 0.55: w = absf(sin((x - steht) * 34.0)) * 0.05
	return [w, v]
func _setz(dt: float) -> void:
	_t += dt
	for t in _teile:
		var q := lage(t, _t); var w: float = maxf(q[0], 1.0 - t.auf); var d := (q[1] as Vector3) * t.auf; t.n.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2 * w * 0.985).scaled(Vector3(1, 1, 1)), t.o + d + Vector3.UP * 0.02 * w)
	for t in _alt: t.n.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2 * (1.0 - t.auf) * 0.985), t.o + Vector3.UP * 0.02)
	if _um >= 0.0 and _um < 3.0: return                      # beim Umblaettern ist keine Lasche da
	var l: Array = SEITEN[seite].lasche
	if l.size() > 3 and l[3] >= 0: var t := _teile[l[3]]; _lasche.transform = t.n.transform * Transform3D(Basis(), Vector3(0, 5.87, -0.3))
	elif l.size() > 3: _lasche.transform = Transform3D(Basis(Vector3.UP, 0.0), Vector3(0.0, OBEN + 6.95, -1.6))
	else: _lasche.position = Vector3(l[0], OBEN + l[1], l[2] - 0.35); _lasche.rotation = Vector3.ZERO
func vorn() -> Vector3: return to_global(Vector3(0, 0.1, 8.6))
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or global_position.distance_to(p.global_position) > 80.0: return
	if _um >= 0.0: _blaettern(dt, p); _setz(dt); return
	for t in _teile: t.auf = minf(1.0, t.auf + dt * 1.8)
	_setz(dt); var l := to_local(p.global_position)
	if _rakete >= 0.0: _start(dt)
	if Game.state != Game.State.PLAY: return
	if SEITEN[seite].has("wasser") and p.is_on_floor() and absf(l.x) < 9.9 and absf(l.z) < 5.9 and l.y < OBEN + 0.25: _nass(p, l)
	if seite == 3: 
		if _rakete < 0.0 and not Game.erledigt("traum", "kind6") and _an_lasche(p): _rakete = 0.0; Sfx.at("bereit", _lasche.global_position); _lasche.visible = false; p.bounce(3.0); Game.level.merk_text("buch_ende")
		return
	if _an_lasche(p): _um = 0.0; _von = p.global_position; p.st = Nilo.S.LOCK; p.velocity = Vector3.ZERO; Sfx.at("switch", _lasche.global_position, 0, 0.0, 0.8); Game.cam.fest = kamera; _alt = _teile.duplicate(); _teile = []
func _an_lasche(p: Nilo) -> bool: var d := _lasche.global_transform.affine_inverse() * p.global_position; return absf(d.x) < 1.35 and absf(d.z) < 1.15 and d.y > -1.3 and d.y < 1.9
func kamera() -> Array: return [to_global(Vector3(3.5, 9.5, 20.0)), to_global(Vector3(0, 2.2, -0.5)), 52.0]
func _blaettern(dt: float, p: Nilo) -> void:
	var vor := _um; _um += dt; var s := clampf(_um / 1.15, 0.0, 1.0); var o := _von.lerp(vorn(), s * s * (3.0 - 2.0 * s)); o.y += sin(s * PI) * 4.5; p.global_position = o; p.velocity = Vector3.ZERO; p.yaw = lerp_angle(p.yaw, global_rotation.y + PI, 1.0 - exp(-dt * 6.0))
	if vor < 0.01: p.act("jump3"); _lasche.visible = false
	if vor < 1.15 and _um >= 1.15: p.act("land"); Sfx.at("land", p.global_position, -4)
	for t in _alt: t.auf = maxf(0.0, 1.0 - maxf(0.0, _um - 0.35) * 2.2)
	if vor < 0.35 and _um >= 0.35: Sfx.at("crate_2", global_position, -6, 0.1, 1.6)
	if vor < 0.95 and _um >= 0.95:
		for t in _alt: t.n.queue_free()
		_alt.clear(); _blatt.visible = true; _blatt.rotation.z = 0.0; _schild.visible = false; _meer.visible = false; Sfx.at("karte", global_position, 2, 0.0, 0.7); seite += 1; _teile = _baue(seite)
	if _um > 0.95:
		var k := clampf((_um - 0.95) / 1.0, 0.0, 1.0); k = k * k * (3.0 - 2.0 * k); _blatt.rotation.z = PI * k
		if vor < 1.45 and _um >= 1.45: _zeig(seite)
		_schild.visible = _um > 1.7
	for i in _teile.size(): _teile[i].auf = clampf((_um - 1.75 - i * 0.09) * 2.4, 0.0, 1.0); _teile[i].n.visible = _um > 1.7
	if vor < 1.9 and _um >= 1.9: _blatt.visible = false; Sfx.at("crate_2", global_position, -4, 0.1, 1.3)
	if _um > 3.0: _um = -1.0; _lasche.visible = true; p.st = Nilo.S.NORMAL; Game.cam.fest = Callable(); Game.cam.snap(global_rotation.y + PI)
func _nass(p: Nilo, l: Vector3) -> void:
	Sfx.play("splash", -3); Fx.burst("splash", p.global_position, 0.9); var z := to_global(Vector3(clampf(l.x, -6, 6), 1.0, 7.4)); p.velocity = Vector3.ZERO; p.st = Nilo.S.LOCK; var von := p.global_position; var t := create_tween(); t.tween_method(func(s: float) -> void: var o := von.lerp(z, s); o.y += sin(s * PI) * 2.6; p.global_position = o, 0.0, 1.0, 0.55); t.tween_callback(func() -> void: p.st = Nilo.S.NORMAL)
	Game.level.merk_text("buch_nass")
## Auf der letzten Seite hebt die Papprakete ab
func _start(dt: float) -> void:
	_rakete += dt; var r: Teil = _teile.filter(func(t: Teil) -> bool: return t.n.get_child(0).name.begins_with("pop_rakete"))[0]
	if _rakete < 1.0:
		r.n.position.x += sin(_rakete * 60.0) * 0.05; if int(_rakete * 10) != int((_rakete - dt) * 10): Fx.burst("dust", to_global(Vector3(0, OBEN + 0.3, -1.6)), 1.2)
	elif _rakete < 4.5:
		r.o.y += (_rakete - 1.0) * 9.0 * dt; if int(_rakete * 12) != int((_rakete - dt) * 12): Fx.burst("spark", r.n.global_position, 0.7)
	else: r.n.visible = false; r.n.process_mode = Node.PROCESS_MODE_DISABLED
	if _rakete - dt < 1.6 and _rakete >= 1.6: Game.level.fertig("buch"); Sfx.at("whoosh", global_position, 2, 0.0, 0.5)
