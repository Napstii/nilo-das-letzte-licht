class_name N0l1
extends Node3D
## Die Maschine auf Nilos Ruecken. Gebaut in seinen Koerpermassen, haengt fest am Rumpf und spielt eigene Animationen.
var m: Node3D
var anim: AnimationPlayer
var p: Nilo                       ## sitzt auf seinem Ruecken; null = liegt noch herum
var ruhe := "kaputt"              ## Schleife, in die er nach jeder Bewegung zurueckfaellt
var _halter: BoneAttachment3D
var _auf: Node3D
var _id := ""
var _lauf: Node3D
var _kugeln: Array[Node3D] = []
var _rueck := 0.0
var _lz := 0.0
var _nick := 0.0
var _lampe: StandardMaterial3D
var _auge: StandardMaterial3D
var auge_an := 1.0
var _t := 0.0
var _um := 8.0
var _tausch := -1.0
var _war := 1.0

func _init() -> void:
	name = "N0L1"; m = Ent.glb("n0l1"); add_child(m); anim = m.find_child("AnimationPlayer", true, false); var sk := m.find_child("Skeleton3D", true, false) as Skeleton3D
	_halter = BoneAttachment3D.new(); _halter.bone_name = "halter"; sk.add_child(_halter)
	for q: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false): for i in q.mesh.get_surface_count():
		var mt := q.mesh.surface_get_material(i); if mt == null: continue
		match mt.resource_path.get_file():
			"r_bereit.tres": _lampe = mt.duplicate(); q.set_surface_override_material(i, _lampe)
			"r_auge.tres": _auge = mt.duplicate(); q.set_surface_override_material(i, _auge)
	anim.animation_finished.connect(func(_a: String) -> void: anim.play(ruhe, 0.18)); anim.play(ruhe)
## Einmal spielen, danach weiter mit der Ruheschleife
func spiel(a: String, blend := 0.1, tempo := 1.0) -> void: anim.stop(blend > 0.0); anim.play(a, blend, tempo); anim.seek(0.0, true)
func schleife(a: String, blend := 0.25) -> void: ruhe = a; anim.play(a, blend)
func anbauen(n: Nilo) -> void:
	p = n; var sk := n.model.find_child("Skeleton3D", true, false) as Skeleton3D; var b := BoneAttachment3D.new(); b.bone_name = "spine"; sk.add_child(b)
	if get_parent(): reparent(b, false)
	else: b.add_child(self)
	transform = sk.get_bone_global_rest(sk.find_bone("spine")).affine_inverse(); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT; auge_an = 1.0; schleife("huck", 0.0); setze(Game.aufsatz)
func setze(id: String) -> void:
	if _auf: _auf.queue_free(); _auf = null
	_lauf = null; _kugeln.clear()
	_id = id; if id == "": return
	_auf = Aufsaetze.modell(id); _halter.add_child(_auf); var sk := _halter.get_parent() as Skeleton3D; _auf.position = sk.get_bone_global_rest(sk.find_bone("halter")).affine_inverse().basis * Vector3.ZERO; _lauf = _auf.get_node_or_null("lauf"); _lz = _lauf.position.z if _lauf else 0.0; for i in 12: var q := _auf.get_node_or_null("kugel%d" % i) as Node3D; if q: _kugeln.append(q)
## Neuen Aufsatz aufstecken: das Auge taucht weg, es ruckt, der alte ist ab
func stecke(tempo := 1.9) -> void: spiel("einrasten", 0.1, tempo); _tausch = 0.70 / tempo
## Kugelspucker: wo die Kugel herauskommt, und der Ruck dabei
func muendung() -> Vector3: return _lauf.to_global(Vector3(0, 0, 0.27)) if _lauf else p.global_position + Vector3.UP * 0.75
## Klatschhand: solange sie unterwegs ist, fehlt sie vorn am Automaten
func hand(da: bool) -> void:
	var h := _auf.get_node_or_null("hand") as Node3D if _auf else null; if h: h.visible = da
## Nachtschirm: solange er ueber Nilo steht, fehlt der zusammengeklappte
func schirm_offen(da: bool) -> void: if _lauf and _id == "schirm": _lauf.visible = not da
func schuss() -> void: _rueck = 1.0; if anim.current_animation == ruhe: spiel("druck", 0.04, 1.3)
func _process(dt: float) -> void:
	_t += dt; _rueck = maxf(0.0, _rueck - dt * 7.0); if _lauf: _lauf.position.z = _lz - 0.075 * _rueck; _lauf.scale = Vector3(1.0 + 0.22 * _rueck, 1.0 + 0.22 * _rueck, 1.0 - 0.16 * _rueck)
	if not _kugeln.is_empty() and _id == Game.aufsatz: var v := Aufsaetze.rest(_id); for i in _kugeln.size(): _kugeln[i].visible = i < int(v)
	if _auf and p: _nick = lerpf(_nick, p._dreh.nick * 0.6 if p.zielt else 0.0, 1.0 - exp(-dt * 16.0)); _auf.rotation.x = _nick
	if _tausch > 0.0:
		_tausch -= dt
		if _tausch <= 0.0: setze(Game.aufsatz); Sfx.play("aufsatz", -5); Game.buzz(16, 0.4)
	if _auge: _auge.emission_energy_multiplier = 1.5 * auge_an
	if p == null: _lampe.emission_energy_multiplier = 2.2 * auge_an; return
	var k := Aufsaetze.bereit(Game.aufsatz) if Game.aufsatz != "" else 0.0; _lampe.emission_energy_multiplier = 2.4 if k >= 1.0 else (0.0 if fmod(_t, 0.32) > 0.10 + 0.2 * k or Game.aufsatz == "" else 0.9)
	if k >= 1.0 and _war < 1.0: _lampe.emission_energy_multiplier = 6.0
	_war = k; if Game.state != Game.State.PLAY: return
	var angst := p.st == Nilo.S.HURT or p._dead or p.velocity.y < -17.0
	if angst != (ruhe == "angst"): schleife("angst" if angst else "huck", 0.12)
	_um -= dt; if _um <= 0.0 and ruhe == "huck" and anim.current_animation == "huck": _um = randf_range(9.0, 17.0); spiel("umschau", 0.2)
