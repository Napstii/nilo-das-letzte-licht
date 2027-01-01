class_name Klapptreppe
extends Node3D
## Ein riesiges Metronom. Rundherum haengen Stufen, die im Takt auf- und zuklappen: erst die roten, dann die blauen. Die gelben bleiben stehen.
## Es laeuft erst, wenn man unten auf den Knopf stampft, und haelt an, sobald man wieder woanders steht.
const MASS := 0.60                       ## Sekunden je Schlag
const SCHLAEGE := 4                      ## so lange bleibt eine Farbe offen
const MUSTER := "GG RRG BBG RBG RBRBG BRG RBRBRB G"      # von unten nach oben
const UNTEN := 1.5
const OBEN := 23.2
const SCHRITT := 0.92
class Stufe:
	var b: AnimatableBody3D; var farbe := 2; var auf := 1.0; var ziel := 1.0; var a := 0.0; var y := 0.0; var r := 0.0
var stufen: Array[Stufe] = []
var laeuft := false
var _t := 0.0
var _schlag := -1
var _ruhe := 0.0
var _pendel: Node3D
var _w := 0.0
var _k: Schalter
func _ready() -> void:
	var m := Ent.glb("metronom"); add_child(m); _pendel = m.find_child("pendel", true, false); for b: StaticBody3D in find_children("*", "StaticBody3D", true, false): b.add_to_group("glatt")
	var a := 0.0; var y := 1.0; var v := false
	for c in MUSTER.replace(" ", ""):
		var s := Stufe.new(); s.farbe = "RBG".find(c); s.a = a; s.y = y; s.r = innen(y); s.b = AnimatableBody3D.new(); s.b.sync_to_physics = true; s.b.collision_layer = 1; s.b.add_to_group("glatt"); s.b.add_to_group("duenn"); add_child(s.b); var h := Ent.glb("klappstufe%d" % s.farbe); Ent.frei(h); s.b.add_child(h); Ent.box(s.b, Vector3(2.9, 0.24, 2.4), Vector3(0, -0.12, 1.25)); s.auf = 1.0 if s.farbe == 2 else 0.0; s.ziel = s.auf
		if v: var arm := Ent.glb("klapparm"); add_child(arm); arm.position = Vector3(sin(a), 0, cos(a)) * s.r + Vector3.UP * y; arm.rotation.y = a; arm.scale.z = maxf(0.2, s.r - wand(y, a) + 0.15) / 2.6
		v = true; stufen.append(s); _setz(s); a += 3.75 / (s.r + 1.25); y += SCHRITT
	_k = Schalter.new(); _k.model = "kissenknopf"; _k.gruppe = "-"; _k.position = Vector3(-4.4, 0, stufen[0].r + 2.0); add_child(_k); _k.gedrueckt.connect(los)
	# die unterste steht auf einem eigenen Pfosten am Boden
	var f := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 0.22; cm.bottom_radius = 0.34; cm.height = 0.95; f.mesh = cm; f.material_override = load("res://assets/materials/d_gold_satin.tres"); f.position = Vector3(0, 0.40, stufen[0].r + 1.2); add_child(f)
func hoch(y: float) -> float: return clampf((y - UNTEN) / (OBEN - UNTEN), 0.0, 1.0)
func innen(y: float) -> float: return lerpf(6.9, 3.5, hoch(y))
## Abstand der schraegen Wand von der Mitte in Richtung a
func wand(y: float, a: float) -> float: var k := hoch(y); return minf(lerpf(4.5, 1.7, k) / maxf(absf(sin(a)), 0.01), lerpf(4.0, 1.55, k) / maxf(absf(cos(a)), 0.01))
func _setz(s: Stufe) -> void:
	var w: float = (1.0 - s.auf) * 1.50; s.b.transform = Transform3D(Basis(Vector3.UP, s.a) * Basis(Vector3.RIGHT, w), Vector3(sin(s.a), 0, cos(s.a)) * s.r + Vector3.UP * s.y)
## Ziel: das Licht ueber der Platte
func los() -> void: laeuft = true; _t = 0.0; _schlag = -1; _ruhe = 0.0
func _auf_stufe(p: Nilo) -> bool:
	for i in p.get_slide_collision_count(): var c := p.get_slide_collision(i).get_collider(); for s in stufen: if s.b == c: return true
	return false
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or p.global_position.distance_to(global_position) > 110.0: return
	var l := to_local(p.global_position)
	if laeuft:
		_t += dt; var n := int(_t / MASS); var takt := n % (SCHLAEGE * 2); var rest := fmod(_t, MASS)
		if n != _schlag:
			_schlag = n; var wechsel := n % SCHLAEGE == 0; var letzter := n % SCHLAEGE == SCHLAEGE - 1; Sfx.at("tick", p.global_position, -5 if wechsel else -9, 0.0, 0.62 if wechsel else (1.5 if letzter else 1.0))
			if wechsel and n > 0: Sfx.at("klapper", p.global_position, -9, 0.06, 1.1)
		for s in stufen:
			if s.farbe == 2: continue
			var offen: bool = (takt < SCHLAEGE) == (s.farbe == 0); s.ziel = 1.0 if offen else 0.0
			if offen and n % SCHLAEGE == SCHLAEGE - 1: s.ziel = 1.0 - 0.05 * absf(sin(rest * 26.0))                # letzter Schlag: sie zittert
		# Steht er wieder auf dem Boden, ist Schluss
		var steht := p.is_on_floor() and not _auf_stufe(p) and l.y < 23.5; _ruhe = _ruhe + dt if steht else 0.0
		if (_ruhe > 0.5 and _t > 4.0) or p._dead or Vector2(l.x, l.z).length() > 26.0: _halt()
	else:
		for s in stufen: if s.farbe != 2: s.ziel = 0.0
	if laeuft: _w = lerpf(_w, 1.0, 1.0 - exp(-dt * 3.0))
	else: _w = lerpf(_w, 0.0, 1.0 - exp(-dt * 1.5))
	_pendel.rotation.z = sin(_t * PI / MASS) * 0.30 * _w
	for s in stufen: if absf(s.auf - s.ziel) > 0.0005: s.auf = move_toward(s.auf, s.ziel, dt * 6.0); _setz(s)
func _halt() -> void:
	laeuft = false; _t = 0.0; _k.loese(); Sfx.at("klapper", global_position, -8, 0.05, 0.9)
	if not Game.has_light(Game.world, "haus4") and to_local(Game.player.global_position).length() < 24.0: Game.level.merk_text("metronom_aus")
