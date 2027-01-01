class_name Welt
extends Node3D
## Gemeinsamer Unterbau aller Welten: Bild, Anzeige, Kamera, Boot, Spuren, Lichter.

@export var boden: Boden
var welt := "insel"
var lied := "world"
var tagzeit := "insel"
var beat_time := 0.0
var look: Look
var story: Regie
var start := Vector3.ZERO
var start_yaw := PI
var player: Nilo
var boat: Node3D
var spuren: Spuren
var fern: Fernsicht
var fast := false                 ## Tests ueberspringen die Zwischensequenzen
var ended := false
var _boat_y := -0.12
var _boat_o: OmniLight3D
var _boat_l: MeshInstance3D
var _sun: DirectionalLight3D
var _grass: Array[MultiMeshInstance3D] = []
var fundorte: Array[Vector3] = []  ## hier hingen die in dieser Runde gefundenen Lichter
var _zahl := {}                   ## Gruppen: wie viel schon erledigt ist
var _soll := {}                   ## ... und wie viele Teile es von Anfang an waren (Eingesammeltes verschwindet aus der Welt)

func grund(name_: String) -> void:
	welt = name_; Game.level = self; Game.world = name_; _sun = $Sonne; look = Look.new(); add_child(look); look.setup($Umgebung, _sun); fast = "--fast" in OS.get_cmdline_user_args()
	add_child(Hud.new()); player = $Nilo; start = player.position; var cam := CamRig.new(); cam.target = player; add_child(cam); cam.snap(0.0); spuren = Spuren.new(); add_child(spuren); boat = $Boot; _setup_boat(); fern = {"cyber": FernCyber, "traum": FernTraum}.get(name_, Fernsicht).new(); add_child(fern); RoteMuenze.auslegen(self)
func set_quality(q: int) -> void:
	look.quality(q); var pc := Look.plus(); q = mini(q, 2)
	for g in _grass: g.multimesh.visible_instance_count = int(g.multimesh.instance_count * [0.35, 0.65, 1.0][q]); g.visibility_range_end = [22.0, 34.0, 46.0][q] * (1.7 if pc else 1.0); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if pc and q > 1 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; fern.stufe(q)
func schaukeln() -> void: if boat: boat.position.y = _boat_y + sin(beat_time * 0.9) * 0.08; boat.rotation.z = sin(beat_time * 0.7) * 0.05
func bodenart(p: Vector3) -> int: return boden.art(p.x, p.z) if boden else Boden.NICHTS
## Womit es spritzt, wenn jemand hineinfaellt
func nass(_p: Vector3) -> String: return "splash"
## Wer hier tiefer kommt, ist hineingefallen
func tief(_p: Vector3) -> float: return -0.55
## Hoehe der Oberflaeche, an der es spritzt, und ob man darin in Pixel zerfaellt
func spiegel(_p: Vector3) -> float: return 0.1
func pixelig(_p: Vector3) -> bool: return false
## Wasser zum Schwimmen gibt es nur im Aquarialand. tauch: wie tief der Punkt unter der naechsten Oberflaeche liegt (negativ = an der Luft), ober: wohin es dort hinausgeht
var schwimmbar := false
func tauch(_p: Vector3) -> float: return -99.0
func ober(_p: Vector3) -> Vector3: return Vector3.UP
func spiegel_ort(p: Vector3) -> Vector3: return p + ober(p) * tauch(p)
## Wo die Kamera stehen darf: nie genau auf der Wasserlinie
func kamera_ort(o: Vector3) -> Vector3: return o
static func netz_von(m: String) -> Mesh: var s := (load("res://assets/models/%s.glb" % m) as PackedScene).instantiate(); var q: Mesh = (s.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh; s.free(); return q
func rede(v: Volk) -> String: return v.text
## Wo Nilo auf der Karte steht
func karten_ort() -> Vector3: return player.global_position
func laternen() -> Array: return get_tree().get_nodes_in_group("laternen")

# ---------------------------------------------------------------- Lichter
func lichter() -> Array: return get_tree().get_nodes_in_group("lichter")
func licht_gefunden(b: Licht, mesh: Node3D) -> void:
	fundorte.append(b.ort()); Game.add_light(welt, b.id); var i: Dictionary = Lichter.info(welt, b.id)
	if fast: mesh.queue_free(); return
	(story as Regie).licht(mesh, i.name, licht_zahl())
func licht_zahl() -> String: var n := Game.light_count(welt); var soll := Lichter.noetig(welt); return "%d von %d für den Leuchtturm" % [n, soll] if n <= soll else "%d von %d" % [n, Lichter.zahl(welt)]
## Kurz nach einem Fund, wenn Nilo wieder laeuft
func nach_licht(_n: int) -> void: pass
## Eine Aufgabe zaehlt weiter; ist sie voll, erscheint das Licht, das daran haengt
func zaehl(gruppe: String) -> void:
	if Game.geloest(gruppe): return                 # laengst geschafft, da gibt es nichts mehr zu zaehlen
	if not _soll.has(gruppe): _soll[gruppe] = get_tree().get_nodes_in_group("g_" + gruppe).size()
	var soll: int = _soll[gruppe]; if _zahl.get(gruppe, 0) >= soll: return
	_zahl[gruppe] = _zahl.get(gruppe, 0) + 1; if soll > 1: Game.hud.zaehler(_zahl[gruppe], soll)
	if _zahl[gruppe] >= soll: fertig(gruppe)
func fertig(gruppe: String) -> void: for b: Licht in lichter(): if b.quelle == gruppe: Game.merke(welt, b.id); b.erscheine()
## Zwischenstand, wenn eine Aufgabe selbst weiss, wie viel noch fehlt (Virenkinder teilen sich)
func rest(gruppe: String, noch: int, weg: int) -> void:
	if Game.geloest(gruppe): return
	if not _soll.has(gruppe): _soll[gruppe] = noch + weg
	_zahl[gruppe] = int(_soll[gruppe]) - noch; Game.hud.zaehler(_zahl[gruppe], _soll[gruppe]); if noch <= 0: fertig(gruppe)
## Wie viele Teile einer Aufgabe noch fehlen, fuer die Gespraeche
func offen(gruppe: String) -> int: return (int(_soll[gruppe]) if _soll.has(gruppe) else get_tree().get_nodes_in_group("g_" + gruppe).size()) - int(_zahl.get(gruppe, 0))
static func wort(n: int) -> String: return ["null", "ein", "zwei", "drei", "vier", "fünf", "sechs", "sieben", "acht", "neun", "zehn", "elf", "zwölf"][n] if n >= 0 and n <= 12 else str(n)

# ---------------------------------------------------------------- Boot und Kleinkram
func _setup_boat() -> void:
	_boat_l = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(8, 8); _boat_l.mesh = q; var m: StandardMaterial3D = Fx._mat("p_glow", true); m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; m.albedo_color = Color(0, 0, 0); m.disable_fog = true; m.no_depth_test = true; _boat_l.material_override = m; _boat_l.position = Vector3(0, 2.05, 0.86); boat.add_child(_boat_l); _boat_o = OmniLight3D.new(); _boat_o.position = Vector3(0, 1.9, 0.6); _boat_o.omni_range = 5.0; _boat_o.light_color = Color(1.0, 0.62, 0.30); _boat_o.light_energy = 0.0; boat.add_child(_boat_o)

## Ballons vom Zirkusdirektor: Damit fliegt das Boot
func ballons(an: bool) -> void:
	var b := boat.get_node_or_null("Ballons") as Node3D; if b: b.visible = an; return
	if not an: return
	b = Node3D.new(); b.name = "Ballons"; boat.add_child(b); for i in 3: var q := Ent.glb("ballons%d" % [1, 0, 1][i]); q.position = [Vector3(0.0, 0.26, -1.30), Vector3(0.12, 0.34, 1.25), Vector3(-0.12, 0.34, 0.75)][i]; q.rotation = Vector3([0.10, -0.06, -0.08][i], i * 2.1, [0.0, -0.14, 0.14][i]); q.scale = Vector3.ONE * [1.15, 0.8, 0.75][i]; b.add_child(q)
	var tau := Ent.glb("ankerleine"); tau.position = Vector3(0.0, 0.62, -1.78); b.add_child(tau)
func boat_at(pos: Vector3, yaw: float) -> void: _boat_y = pos.y; boat.position = pos; boat.rotation.y = yaw
func lantern(k: float, glow := 1.0) -> void: (_boat_l.material_override as StandardMaterial3D).albedo_color = Color(1.0, 0.54, 0.19) * k * glow; _boat_o.light_energy = k * 1.6
func _first_mesh(s: Node) -> Mesh: var m: Mesh = (s.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh; s.free(); return m
func _multi(mesh: Mesh, xf: Array, o: Vector3, mat: Material, rng: RandomNumberGenerator) -> MultiMeshInstance3D:
	xf.shuffle(); var ce := Vector3.ZERO
	for x: Transform3D in xf: ce += x.origin / xf.size()
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = mesh; mm.instance_count = xf.size()
	for i in xf.size(): var x: Transform3D = xf[i]; x.origin -= ce; mm.set_instance_transform(i, x); mm.set_instance_custom_data(i, Color(rng.randf() * 0.7 + 0.3 * sin(x.origin.x * 0.5), 0, 0, 0))
	var m := MultiMeshInstance3D.new(); m.multimesh = mm; m.position = o + ce; m.material_override = mat; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED; m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; return m

