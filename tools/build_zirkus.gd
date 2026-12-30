extends "res://tools/build_suess.gd"
## Baut scenes/zirkus.scn. Aufruf: godot --headless --fixed-fps 60 --path . res://tools/build_zirkus.tscn

const ZELT := Vector3(0, 8.0, -18)
const PLATZ := Vector3(0, 3.2, 50)
const RAD := Vector3(-82, 4.6, 26)
const SPIEGEL := Vector3(80, 5.6, 24)
const WAGEN := Vector3(0, 4.0, -94)
const K1 := Vector3(-72, 7.0, -62)
const K2 := Vector3(-75, 12.0, -66)
const K3 := Vector3(-78, 17.0, -69)
const FELS_A := Vector3(52, 9.0, -58)
const FELS_B := Vector3(98, 15.0, -82)
var ringe := {}                                 ## Ringstrecken fuer den Test: Start, Ringe, Ziel

func feld(m: String) -> float: return 24.0 if m.begins_with("ballons") else 40.0
func ab(n: Node3D, lichter_: int) -> Node3D: n.set_meta("ab", lichter_); return n
func auf(c: Vector3, dx: float, dz: float, up := 0.0) -> Vector3: return Vector3(c.x + dx, c.y + up, c.z + dz)
func pol(c: Vector3, grad: float, r: float, up := 0.0) -> Vector3: var w := deg_to_rad(grad); return Vector3(c.x + sin(w) * r, c.y + up, c.z + cos(w) * r)
func schein(p: Vector3, lichter_: int, r := 10.0, e := 2.2, col := Color(1.0, 0.74, 0.42)) -> void:
	var o := OmniLight3D.new(); o.name = "Schein"; o.position = p; o.omni_range = r; o.light_energy = e; o.light_color = col; o.omni_attenuation = 1.3; o.distance_fade_enabled = true; o.distance_fade_begin = 46.0; o.distance_fade_length = 14.0; o.set_meta("ab", lichter_); o.add_to_group("schein", true); own(o)
func laternenmast(x: float, z: float, yaw := 0.0, lichter_ := -1) -> void:
	var p := g(x, z); var m := glb("laterne_mast", p, yaw); var n := lichter_ if lichter_ > 0 else clampi(int(1.0 + p.distance_to(Vector3(0, 3, 66)) / 13.0), 1, 12); ab(m, n); schein(p + Vector3.UP * 3.2, n, 9.0, 1.8)
	var b := StaticBody3D.new(); b.name = "Mast"; b.position = p; b.add_to_group("duenn", true); own(b); var c := CollisionShape3D.new(); var sh := CylinderShape3D.new(); sh.radius = 0.16; sh.height = 3.4; c.shape = sh; c.position.y = 1.7; own(c, b)
## Stange in Zuckerstangenstreifen gibt es hier nicht: alles steht auf rot-weissen Masten
func pfosten(p: Vector3, r := 0.17, unten := -99.0) -> void:
	var u := unten; if u < -50.0: u = bo.hoehe(p.x, p.z, 99.0); if u < -50.0 or u < -1.5: u = -1.5
	var h := p.y - u; if h < 0.5: return
	var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r * 1.25; c.height = h; c.radial_segments = 14; c.rings = 1; m.mesh = c; m.position = p - Vector3.UP * h * 0.5; m.material_override = load("res://assets/materials/c_stab.tres"); m.name = "Stab"; own(m)
	var k := Vector2i(floori(p.x / 40.0), floori(p.z / 40.0)); if not stuetzen.has(k): stuetzen[k] = []
	stuetzen[k].append([p - Vector3.UP * h, r, h])
func tritt(m: String, p: Vector3, yaw := 0.0, sc := 1.0, unten := -99.0) -> void: glb(m, p, yaw, sc); pfosten(p - Vector3.UP * (0.35 if m == "scheibe" else 0.16) * sc, 0.17 * sqrt(sc), unten)
## Stapel aus Podesten; gibt die Hoehe der Oberseite zurueck
func stapel(x: float, z: float, teile: Array, unten := -99.0) -> float:
	var h := {"podest0": 1.0, "podest1": 1.6, "podest2": 1.2, "podest3": 2.6, "koffer0": 1.95, "koffer1": 1.0, "trommelturm": 2.6}; var yy := y(x, z) if unten < -50.0 else unten
	for t: String in teile: glb(t, Vector3(x, yy, z), rng.randf() * 360.0); yy += float(h[t])
	return yy
func ring(p: Vector3, i := 0, extra := {}) -> Vector3: ent(s(Griffring.new(), {"model": "ballonring%d" % (i % 4)}.merged(extra, true)), "Ring", p); return p
func galgen(p: Vector3, yaw: float) -> Vector3: ent(s(Griffring.new(), {"model": "galgenring"}), "Galgen", p, yaw); return p
func kette(n: String, start: Vector3, pts: Array, ziel: Vector3) -> void:
	ringe[n] = [start] + pts + [ziel]; for i in pts.size(): ring(pts[i], i)
	for i in range(0, pts.size()): var a: Vector3 = start if i == 0 else pts[i - 1]; var d := a.distance_to(pts[i]); if d > 13.2: print("RING %s %d: %.1f m" % [n, i, d])
	var e: Vector3 = pts[-1]; if Vector2(e.x - ziel.x, e.z - ziel.z).length() > 10.5 or ziel.y > e.y + 3.2: print("RING %s Ziel: %s" % [n, ziel - e])
func gegner(art: String, p: Vector3, gruppe := "", roam := -1.0) -> void:
	var n: Node3D = {"kegler": Kegler, "boxkiste": Boxkiste, "affe": Beckenaffe, "hund": Ballonhund}[art].new(); n.gruppe = gruppe; if roam > 0.0: n.roam = roam
	ent(n, "Gegner_" + art, p + Vector3.UP * 0.1)
func kiste(x: float, z: float) -> void: ent(s(Crate.new(), {"loot": 4}), "Kiste", g(x, z), rng.randf() * 90)
func seil(a: Vector3, b: Vector3, r: float, mat: String, fest := false) -> void:
	var d := b - a; var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = d.length(); c.radial_segments = 10; c.rings = 1; m.mesh = c; m.name = "Seil"; m.transform = Transform3D(Basis(Quaternion(Vector3.UP, d.normalized())), (a + b) * 0.5); m.material_override = load("res://assets/materials/%s.tres" % mat); own(m)
	if not fest: return
	var k := StaticBody3D.new(); k.name = "Seilkoerper"; var z := d.normalized(); var x := Vector3.UP.cross(z).normalized(); k.transform = Transform3D(Basis(x, z.cross(x), z), (a + b) * 0.5); own(k); kasten(k, Vector3(0.85, 0.3, d.length()), Vector3(0, r - 0.15, 0))
func wimpel(a: Vector3, b: Vector3) -> void: ent(s(Wimpelkette.new(), {"bis": b - a}), "Wimpelkette", a)
## Maste im Kreis oder in einer Reihe, dazwischen Wimpel
func maste(pts: Array, zu: bool) -> void:
	for q: Vector3 in pts: glb("mast", q, 0, 1.1); belegt.append(Vector3(q.x, 1.0, q.z)); pfosten(q + Vector3.UP * 5.0, 0.12)
	for i in pts.size() - (0 if zu else 1): wimpel(pts[i] + Vector3.UP * 5.9, pts[(i + 1) % pts.size()] + Vector3.UP * 5.9)

func build() -> void:
	rng.seed = 41; lvl = Node3D.new(); lvl.name = "Zirkus"; lvl.set_script(load("res://scripts/zirkus.gd")); umgebung()
	var gl := super.glb("gelaende_zirkus", Vector3.ZERO); gl.name = "Gelaende"; belegt.clear(); var ms: Array = []
	for m: MeshInstance3D in gl.find_children("*", "MeshInstance3D", true, false): ms.append([m, m.position])
	bo = Boden.aus(ms, -128, -136, 128, 120); print("boden ", ResourceSaver.save(bo, "res://assets/welt/boden_zirkus.res", ResourceSaver.FLAG_COMPRESS)); lvl.set("boden", load("res://assets/welt/boden_zirkus.res"))
	var sea := MeshInstance3D.new(); sea.name = "Meer"; var pl := PlaneMesh.new(); pl.size = Vector2(1800, 1800); pl.subdivide_depth = 24; pl.subdivide_width = 24; sea.mesh = pl; sea.position = Vector3(0, 0, -8); sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var wm := ShaderMaterial.new(); wm.shader = load("res://shaders/water.gdshader"); wm.set_shader_parameter("wn", load("res://assets/textures/water_n.png")); wm.set_shader_parameter("shore", load("res://assets/textures/kueste_zirkus.png")); wm.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); wm.set_shader_parameter("mitte", Vector2(0, -8)); sea.material_override = wm; own(sea)
	ent(Nilo.new(), "Nilo", g(1.0, 96.0, 0.05))
	strand(); festplatz(); riesenrad(); spiegelgarten(); kartenberg(); wagenlager(); trapez(); zelt(); verstreut(); pflanzen()
	lvl.set_meta("wege", wege); lvl.set_meta("ringe", ringe); var ps := PackedScene.new(); var er := ps.pack(lvl); print("pack ", er); print("save ", ResourceSaver.save(ps, "res://scenes/zirkus.scn", ResourceSaver.FLAG_COMPRESS)); get_tree().quit()

# ---------------------------------------------------------------- Strand und Zirkustor
func strand() -> void:
	glb("steg", Vector3(7.0, 0.42, 104.2), 0); glb("steg", Vector3(7.0, 0.42, 107.6), 0); glb("boat", Vector3(8.6, -0.12, 108.4), -90, 1.6).name = "Boot"; ent(s(Abreise.new(), {"raus": Vector3(-1.6, 1.0, -4.5), "radius": 1.5, "hoch": 1.6}), "Abreise", Vector3(9.4, 0.1, 108.4))
	laterne("Strand", "Konfettistrand", g(3.8, 89.0), PI); volk("Firlefanz", 4, "Direktor Firlefanz", "firlefanz", -3.4, 71.6, 20, 1.0, "wave")
	var t := g(0, 66, -0.1); ab(glb("eingang", t), 1).name = "Eingang"; for q: float in [-5.4, 5.4]: belegt.append(Vector3(q, 3.0, 66)); schein(t + Vector3(q * 0.6, 6.5, 1.8), 1, 13.0, 2.6)
	ab(glb("kasse", g(10.4, 70.0), -30), 1); schein(g(9.6, 71.6, 3.0), 1, 7.0, 1.6); schein(g(10.4, 70.0, 2.3), 0, 2.6, 1.3, Color(1.0, 0.86, 0.66))
	# Der neue Aufsatz liegt gleich hinter dem Tor auf einem Podest
	var o := g(4.8, 58.0); glb("podest0", o, 20); ent(s(AufsatzFund.new(), {"id": "hand"}), "Aufsatz_hand", o + Vector3.UP * 1.0)
	# 1: Podestturm mit Ring
	var h := stapel(-13.0, 57.5, ["podest2", "trommelturm", "podest3"]); var a := g(-9.4, 66.6, 0.85); kette("tor1", a, [Vector3(-9.4, h + 1.0, 60.6)], Vector3(-13.0, h + 0.4, 57.5)); licht("tor1", Vector3(-13.0, h + 1.3, 57.5))
	# 2: ueber den Clown auf dem Tor
	var top := t.y + 13.4; kette("tor2", g(17.6, 63.6, 0.85), [Vector3(11.4, t.y + 6.2, 63.0), Vector3(5.4, t.y + 11.4, 63.6)], Vector3(0.0, top, 66.0)); licht("tor2", Vector3(0.0, top + 0.5, 66.0))
	line(Vector2(1.5, 92), Vector2(1.5, 80), 6); line(Vector2(0, 76), Vector2(0, 62), 6); line(Vector2(-8, 88), Vector2(-24, 82), 6)
	ent(s(HintSign.new(), {"text": "ZIRKUS ABSURDIO\nHeute Abend große Vorstellung!\nFällt leider aus."}), "Schild", g(-4.6, 80.0), 15)
	for q: Array in [[-16, 90, 0], [15, 93, 1], [-31, 82, 2], [27, 84, 0]]: glb("ballons%d" % q[2], g(q[0], q[1]), q[0] * 20)
	for q: Array in [[-9, 97.0], [18, 88], [-24, 88.4]]: ent(Gull.new(), "Moewe", g(q[0], q[1]), rng.randf() * 360)
	for q: Array in [[-20, 86.5], [22, 80]]: kiste(q[0], q[1])
	gegner("kegler", g(-24, 78)); gegner("hund", g(24, 74))

# ---------------------------------------------------------------- Festplatz
func festplatz() -> void:
	var p := PLATZ; laterne("Platz", "Festplatz", g(4.2, 53.4), PI); for q: Array in [[-6.4, 57, 90], [6.6, 44, -90], [-5.2, 30, 90], [4.6, 21.4, -90], [6.4, 74, -90], [-6.6, 84, 90]]: laternenmast(q[0], q[1], q[2])
	# Karussell mit Pferdejungen
	var k := g(-13.0, 45.5); ab(ent(Karussell.new(), "Karussell", k), 3); belegt.append(Vector3(k.x, 8.0, k.z)); schein(k + Vector3.UP * 4.0, 3, 13.0, 3.2, Color(1.0, 0.66, 0.42)); volk("Pferdejunge", 7, "Pepe", "pferdejunge", -6.2, 40.0, -40, 0.72, "sorge")
	kette("platz4", g(-1.6, 54.4, 0.85), [Vector3(-7.0, k.y + 9.0, 49.6)], k + Vector3.UP * 9.3); licht("platz4", k + Vector3.UP * 10.3)
	licht("platz6", g(-13.0, 54.6, 1.3), "pferde"); for q: Array in [[-60, 12, 40], [36, -72, 200], [-20, -112, 80], [58, 44, 300]]: sammel("pferde", "pferd", "nimm", 0.95, g(q[0], q[1], 0.05), q[2])
	# Hau den Lukas, daneben ein Turm zum Abspringen
	var l := g(13.4, 38.6); ent(Lukas.new(), "Lukas", l, -40); belegt.append(Vector3(l.x, 4.0, l.z)); ab(lvl.get_node("Lukas"), 5); var lp := l + Basis(Vector3.UP, deg_to_rad(-40)) * Vector3(0, 0, 2.4); belegt.append(Vector3(lp.x, 2.2, lp.z)); volk("Bruno", 5, "Bruno", "bruno", 16.6, 42.6, -110, 1.1)
	stapel(8.4, 36.2, ["podest2", "trommelturm"]); stapel(5.2, 34.6, ["koffer0"]); weg("lukas", [[3.0, y(3.0, 37.0), 37.0], [5.2, y(5.2, 34.6) + 1.95, 34.6], [8.4, y(8.4, 36.2) + 3.8, 36.2]]); licht("platz1", lp + Vector3(-2.6, 1.3, 2.4), "lukas")
	# Dosenwerfen
	var d := g(16.6, 53.0); var db := Basis(Vector3.UP, deg_to_rad(-105)); ab(glb("bude0", d, -105, 1.15), 4); belegt.append(Vector3(d.x, 3.6, d.z)); ent(Dosenwand.new(), "Dosenwand", d + db * Vector3(0, 1.17 * 1.15, -0.62 * 1.15), -105); licht("platz2", d + db * Vector3(0, 1.4, 4.4), "dosen"); schein(d + db * Vector3(0, 2.6, 1.8), 4, 7.0, 1.8)
	ent(s(HintSign.new(), {"text": "Dosenwerfen\nMit {aim} zielen und mit {gadget} schießen.\nAlles, was umfällt, zählt."}), "Schild", d + db * Vector3(-3.6, 0, 3.4), -105)
	# Ententeich und Tilli
	var e := g(-15.6, 29.6); ent(Ententeich.new(), "Ententeich", e); belegt.append(Vector3(e.x, 6.4, e.z)); volk("Tilli", 7, "Tilli", "tilli", -8.6, 32.2, 110); licht("platz3", e + Vector3(5.2, 1.4, 5.0), "enten"); schein(e + Vector3.UP * 4.0, 4, 9.0, 1.5, Color(0.5, 0.85, 1.0))
	# Drehorgel mit vier Trommeln
	var r := g(13.6, 25.8); var tr: Array[NodePath] = []; ab(ent(Orgel.new(), "Orgel", r, -115), 5); belegt.append(Vector3(r.x, 3.4, r.z)); var rb := Basis(Vector3.UP, deg_to_rad(-115))
	for i in 4: var tp_ := r + rb * Vector3(-4.8 + i * 3.2, 0, 5.8 + (0.9 if i in [1, 2] else 0.0)); tp_.y = y(tp_.x, tp_.z); ent(s(Klangtrommel.new(), {"ton": i, "height": 3.6}), "Trommel%d" % i, tp_); tr.append(NodePath("../Trommel%d" % i))
	(lvl.get_node("Orgel") as Orgel).trommeln = tr; licht("platz5", r + rb * Vector3(0, 1.4, 3.2), "orgel")
	# Kostuemwagen, Popcorn
	var w := g(-24.0, 57.0); ent(s(Laden.new(), {"bude": "kostuemwagen", "form": 8, "wer": "Frau Flicken", "hut": "clownshut", "hut_y": 1.02, "topf": "clownkrause", "theke": Vector3(0.45, 1.18, 0.30), "platz": Vector3(-0.62, 0.62, -0.62), "stoff": "f_pink", "puppe": true, "lampe": Vector3(0.1, 2.45, -0.75), "hell": 3.0, "sperre": AABB(Vector3(-1.8, 1.1, -0.1), Vector3(3.6, 1.7, 0.1))}), "Laden", w, 120); ab(lvl.get_node("Laden"), 2); for q: Vector2 in [Vector2(0, 0), Vector2(2.2, -0.9), Vector2(2.6, -1.8)]: belegt.append(Vector3(w.x + q.x, 3.0, w.z + q.y))
	var pc := g(20.4, 46.2); schein(pc + Basis(Vector3.UP, deg_to_rad(-100)) * Vector3(0.2, 2.6, -0.35), 0, 4.6, 2.6, Color(1.0, 0.86, 0.66)); schein(d + db * Vector3(0, 2.9, -0.35), 0, 5.0, 2.4, Color(1.0, 0.86, 0.66)); ab(glb("bude1", pc, -100, 1.0), 6); belegt.append(Vector3(20.4, 3.4, 46.2))
	# Wimpelketten von Mast zu Mast
	var ma := [g(-21.0, 49.0), g(-20.0, 36.6), g(-7.6, 24.6), g(14.0, 32.6), g(21.6, 49.6), g(13.4, 61.0), g(-8.4, 62.6)]
	maste([ma[5], ma[4], ma[3]], false); maste([ma[6], ma[0], ma[1], ma[2]], false); wimpel(ma[3] + Vector3.UP * 5.9, ma[2] + Vector3.UP * 5.9)
	for i in 10: coins([k + Vector3(sin(TAU * i / 10) * 7.6, 0.8, cos(TAU * i / 10) * 7.6)])
	line(Vector2(0, 40), Vector2(0, 26), 6); line(Vector2(-22, 42), Vector2(-52, 31), 8); line(Vector2(22, 41), Vector2(50, 28), 8)
	for q: Array in [[-3.6, 60], [18.6, 57.6], [-19.6, 43.0]]: kiste(q[0], q[1])
	for q: Array in [["Ein Besucher", 0, "Ich warte hier seit drei Wochen auf die Vorstellung.\nDas Popcorn ist aber lecker!", 17.6, 48.6, 250], ["Eine Besucherin", 1, "Hast du das große Zelt gesehen?\nDa drin poltert es die ganze Zeit.", -3.2, 21.6, 160]]: pass
	gegner("affe", g(-28, 38)); gegner("affe", g(30, 36))

# ---------------------------------------------------------------- Riesenrad
func riesenrad() -> void:
	laterne("Rad", "Riesenrad", g(-59.0, 33.4), -PI / 2); var r := RAD + Vector3(-3.0, 0, -4.0); ab(ent(Riesenrad.new(), "Riesenrad", r, 0.0), 6); belegt.append(Vector3(r.x, 9.5, r.z)); schein(r + Vector3(0, 5, 5), 6, 18.0, 3.2, Color(1.0, 0.6, 0.5)); licht("rad1", r + Vector3(0, Riesenrad.HOCH + 12.0 - 2.55 + 1.15, 1.75)); var rs := g(r.x, r.z + 2.75); glb("radsteg", rs)
	for i in 5: coins([r + Vector3(sin(0.5 + i * 0.45) * 12.0, Riesenrad.HOCH - 2.55 + 1.0 - cos(0.5 + i * 0.45) * 12.0, 0)])
	var q := RAD + Vector3(12.5, 0, 10.0); ab(ent(Schiffschaukel.new(), "Schaukel", q, 60.0), 6); belegt.append(Vector3(q.x, 7.4, q.z)); var qb := Basis(Vector3.UP, deg_to_rad(60)); licht("rad2", q + qb * Vector3(8.6, 7.7, 0)); schein(q + Vector3.UP * 4.0, 6, 11.0, 2.0)
	ent(s(HintSign.new(), {"text": "Schiffschaukel\nBitte erst abspringen, wenn sie ganz oben ist."}), "Schild", q + qb * Vector3(0, 0, 4.6), 60)
	# Rollen zur kleinen Insel
	var a := Vector3(-94.6, 0, 56.6); a.y = y(a.x, a.z); var b := Vector3(-105.6, 0, 79.4); b.y = y(b.x, b.z); var d := (b - a); d.y = 0; var n := 5; var yaw := rad_to_deg(atan2(d.x, d.z)); var w := [[a.x, a.y, a.z]]
	for i in n: var m := a.lerp(b, (i + 0.72) / (n + 0.44)); var hh := lerpf(a.y, b.y, i / (n - 1.0)) + 0.25; ent(s(Drehwalze.new(), {"tempo": 1.5 if i % 2 == 0 else -1.2, "r": 1.25, "lang": 5.0}), "Walze", Vector3(m.x, hh - 1.25, m.z), yaw); w.append([m.x, hh, m.z]); coins([Vector3(m.x, hh + 1.0, m.z)]); for sx: float in [-1.0, 1.0]: var hx := Basis(Vector3.UP, deg_to_rad(yaw)) * Vector3(sx * 2.75, 0, 0); pfosten(Vector3(m.x, hh - 0.9, m.z) + hx, 0.14)
	w.append([b.x, b.y, b.z]); weg("rollen", w); licht("rad3", g(-108.6, 86.6, 1.3)); for i in 6: coins([g(-108 + sin(i * TAU / 6) * 3.6, 86 + cos(i * TAU / 6) * 3.6, 0.8)])
	glb("ballons0", g(-111, 89.4)); glb("zylinder", g(-104.6, 88.6), 200)
	for z: Array in [["kegler", -98.0, 10.0], ["boxkiste", -91.0, 6.6], ["boxkiste", -86.0, 9.4]]: gegner(z[0], g(z[1], z[2]), "", 3.0)
	# Drehturm: fuenf Stockwerke aus drehenden Brettern
	var tu := Vector3(-66.0, 0, -3.0); for i in 8: tu.y = maxf(tu.y, y(tu.x + sin(i * TAU / 8) * 2.4, tu.z + cos(i * TAU / 8) * 2.4));
	tu.y -= 0.35; ab(ent(Drehturm.new(), "Drehturm", tu), 6); belegt.append(Vector3(tu.x, 6.2, tu.z)); licht("rad4", tu + Vector3.UP * (Drehturm.OBEN + 1.35)); schein(tu + Vector3.UP * 5.0, 6, 15.0, 2.2)
	ent(s(HintSign.new(), {"text": "Der Drehturm\nJedes Stockwerk dreht sich andersherum.\nPass auf die Boxhandschuhe auf!"}), "Schild", g(tu.x + 4.6, tu.z + 6.0), 35)
	for z: Array in [[-66.5, 16.0], [-99, 30], [-74, 42.5]]: laternenmast(z[0], z[1], z[0] * 3)
	for z: Array in [[-60, 20], [-101, 41], [-70, 48]]: kiste(z[0], z[1])
	gegner("hund", g(-64, 47)); gegner("affe", g(-52, 18)); for i in 8: coins([g(RAD.x + sin(i * TAU / 8) * 18.5, RAD.z + cos(i * TAU / 8) * 18.5, 0.8)])

# ---------------------------------------------------------------- Spiegelgarten
func spiegelgarten() -> void:
	laterne("Spiegel", "Spiegelgarten", g(61.8, 31.0), PI / 2); var c := SPIEGEL
	# 1: Lichtstrahl auf der Holzbuehne, 5 x 3 Plaetze. Sieben Spiegel in vier Farben, es gibt genau eine Loesung (Zahl der Zuege: rot 2, blau 3, gelb 3, violett 1)
	var o := c + Vector3(-1.0, 0, -11.0); o.y = -9.0; for i in 7: for k in 4: o.y = maxf(o.y, y(o.x - 12.6 + i * 4.2, o.z - 6.3 + k * 4.2))
	o.y -= 0.10; var sp: Array[Vector4] = []; for q: Array in [[2, 2, 3, 0], [3, 0, 2, 0], [1, 1, 1, 1], [3, 2, 3, 1], [2, 1, 0, 2], [1, 2, 3, 2], [4, 0, 2, 3]]: sp.append(Vector4(q[0] * 5.0 - 10.0, q[1] * 4.5 - 4.5, q[2], q[3]))
	ab(glb("spiegelbuehne", o), 2); ent(s(Spiegelstrahl.new(), {"spiegel": sp, "kugel": Vector2(10.0, 4.5), "quelle": Vector2(-12.0, 4.5), "sperren": PackedVector3Array([Vector3(-5.0, -4.5, 90), Vector3(-10.0, -4.5, 90)]), "boden": 0.36}), "Strahl", o); for i in 8: for k in 3: belegt.append(Vector3(o.x - 12.3 + i * 3.5, 3.4, o.z - 4.6 + k * 4.6))
	schein(o + Vector3(0, 5, 0), 2, 16.0, 1.6); licht("haus1", o + Vector3(7.5, 0.36 + 1.3, 2.25), "strahl"); ent(s(HintSign.new(), {"text": "Zieh mit der Klatschhand an einem Spiegel,\ndann dreht er sich. Gleiche Farben drehen sich mit.\nDer Strahl muss die Discokugel treffen."}), "Schild", o + Vector3(3.2, 0, 8.6), 0)
	# 2: drei Tueren, nur ein Schild sagt die Wahrheit
	var t := c + Vector3(15.6, 0, 6.0); var tx := [["Rot", "Hinter mir ist die Glühbirne!"], ["Blau", "Hinter der roten Tür ist sie nicht!"], ["Gelb", "Hinter mir ist sie nicht!"]]
	for i in 3: ent(s(Quiztuer.new(), {"farbe": i, "richtig": i == 2, "schild": "Auf dem Schild steht:\n„%s“" % tx[i][1]}), "Tuer%d" % i, t + Vector3(0, 0, (i - 1) * 4.4), -90); belegt.append(Vector3(t.x, 2.6, t.z + (i - 1) * 4.4))
	ent(s(HintSign.new(), {"text": "Hinter einer Tür ist eine Glühbirne.\nNur eins der drei Schilder sagt die Wahrheit!\nZieh mit der Klatschhand an der richtigen Tür."}), "Schild", t + Vector3(-6.4, 0, 6.2), -60); licht("haus2", t + Vector3(-3.4, 1.4, 4.4), "tueren")
	# 3: Kisten auf Platten. Felder von 2 m, x -5..5 und z -4..4 um die Mitte
	var m := c + Vector3(-9.0, 0, 9.0); var feld_ := Rect2(m.x - 6.2, m.z - 5.2, 12.4, 10.4)
	for q: Array in [[-4, 0], [2, 4]]: ent(s(Ziehkiste.new(), {"feld": feld_}), "Ziehkiste", m + Vector3(q[0], 0, q[1]))
	for q: Array in [[4, -4], [-2, -2]]: ent(s(Druckplatte.new(), {"gruppe": "kisten"}), "Platte", m + Vector3(q[0], 0, q[1]))
	for q: Array in [[0, 0], [2, -2], [-4, -4]]: glb("podest0", m + Vector3(q[0], 0, q[1]), 0, 0.78)
	for i in 4: for k in 3: belegt.append(Vector3(m.x - 5 + i * 3.4, 2.6, m.z - 4 + k * 4.0))
	for q: Array in [[-6.9, -5.9], [6.9, -5.9], [-6.9, 5.9], [6.9, 5.9]]: glb("mast", m + Vector3(q[0], 0, q[1]), 0, 0.5)
	for q: Array in [[-6.9, -5.9, 6.9, -5.9], [6.9, -5.9, 6.9, 5.9], [6.9, 5.9, -6.9, 5.9], [-6.9, 5.9, -6.9, -5.9]]: seil(m + Vector3(q[0], 0.9, q[1]), m + Vector3(q[2], 0.9, q[3]), 0.07, "c_rot")
	var u := m + Vector3(-8.2, 0, 0); ent(s(Quaste.new(), {"einmal": false, "seil": 1.6}), "Quaste_Kisten", u + Vector3.UP * 1.9); glb("mast", u + Vector3(-0.5, 0, 0), 0, 0.72); seil(u + Vector3(-0.5, 3.9, 0), u + Vector3(0.05, 3.9, 0), 0.05, "c_gelb"); licht("haus3", m + Vector3(0, 1.4, 7.2), "kisten")
	ent(s(HintSign.new(), {"text": "Zieh beide Kisten auf die Platten.\nWenn etwas feststeckt, zieh an der Quaste,\ndann stehen sie wieder wie am Anfang."}), "Schild", m + Vector3(-8.4, 0, 3.2), 60)
	# 4: Ringe zur kleinen Insel
	var a := g(95.2, 55.0, 0.85); kette("haus4", a, [Vector3(98.2, 9.4, 62.2), Vector3(103.4, 10.8, 73.0)], g(107.6, 80.6, 0.5)); licht("haus4", g(111.4, 88.4, 1.3)); for i in 6: coins([g(110 + sin(i * TAU / 6) * 3.8, 86 + cos(i * TAU / 6) * 3.8, 0.8)])
	ringe["haus4zurueck"] = [g(107.0, 80.6, 0.85), Vector3(103.4, 10.8, 73.0), Vector3(98.2, 9.4, 62.2), g(94.4, 54.6, 0.5)]; glb("ballons1", g(113.6, 84.4)); glb("seeloewe", g(109, 91), 150); gegner("hund", g(88, 48)); gegner("boxkiste", g(62, 44)); gegner("affe", g(72, 50))
	for q: Array in [[63, 20.6], [98.6, 36], [76, 45.4]]: laternenmast(q[0], q[1], q[0] * 7)
	for q: Array in [[60, 12], [100, 42], [82, 52]]: kiste(q[0], q[1])
	line(Vector2(66, 26), Vector2(90, 24), 6)

# ---------------------------------------------------------------- Kartenberg
func takt(m: String, p: Vector3, b: int, yaw: float) -> Array: ent(s(ButtonPlatform.new(), {"beat": b, "model": m, "masse": Vector3(2.9, 0.3, 4.1)}), "Taktkarte", p, yaw); return [p.x, p.y, p.z]
func kartenberg() -> void:
	laterne("Karten", "Kartenberg", g(-57.8, -45.4), -2.4)
	# 1: im Takt zwei Stufen hoch
	var w: Array = [[pol(K2, 62, 24.4).x, 7.0, pol(K2, 62, 24.4).z]]; var hh := [8.8, 10.5, 12.2]
	for i in 3: var p := pol(K2, 54.0 - i * 13.0, 21.4); w.append(takt("karte_rot" if i % 2 == 0 else "karte_schwarz", Vector3(p.x, hh[i], p.z), i % 2, 54.0 - i * 13.0 + 90))
	var e := pol(K2, 18, 17.2); w.append([e.x, 12.0, e.z]); weg("takt1", w); w = [[pol(K3, -8, 15.0).x, 12.0, pol(K3, -8, 15.0).z]]
	for i in 3: var p := pol(K3, -26.0 - i * 21.0, 13.4); w.append(takt("karte_schwarz" if i % 2 == 0 else "karte_rot", Vector3(p.x, [13.8, 15.5, 17.2][i], p.z), 1 - i % 2, -26.0 - i * 21.0 + 90))
	e = pol(K3, -84, 8.6); w.append([e.x, 17.0, e.z]); weg("takt2", w); licht("karten1", Vector3(e.x, 18.3, e.z)); ent(s(HintSign.new(), {"text": "Die roten und die schwarzen Karten wechseln sich ab.\nWenn eine wackelt, verschwindet sie gleich."}), "Schild", pol(K1, 44, 23.5), 30)
	# 2: Kartenpaare auf dem Gipfel
	ent(Memory.new(), "Memory", K3 + Vector3(1.6, 0, 0.2)); for i in 4: for k in 3: belegt.append(Vector3(K3.x + 1.6 + (i - 1.5) * 2.45, 2.2, K3.z + 0.2 + (k - 1) * 2.95))
	licht("karten2", K3 + Vector3(1.6, 1.4, 6.6), "memory"); ent(s(HintSign.new(), {"text": "Stampf auf eine Karte, dann dreht sie sich um.\nFinde alle sechs Paare! Aber Achtung:\nNach jedem Paar tauschen zwei Karten den Platz."}), "Schild", K3 + Vector3(-1.8, 0, 8.0), 20)
	# 3: fuenfundzwanzig Sekunden, hinaus ueber das Wasser und dabei immer hoeher
	var s0 := pol(K1, 168, 22.6); ent(s(Schalter.new(), {"gruppe": "karten", "zeit": 25.0, "model": "druckplatte"}), "Karten25", s0); ent(s(HintSign.new(), {"text": "Stampf auf die Platte.\nDanach hast du 25 Sekunden Zeit."}), "Schild", pol(K1, 160, 21.0), 200); var z := pol(K1, 181, 25.6); w = [[z.x, 7.0, z.z]]
	for i in 9: var p := pol(K1, 189.0 + i * 7.4, 29.2 + i * 1.8, 1.2 + i * 1.25); ent(s(Zeitkeks.new(), {"gruppe": "karten", "model": ["karte_rot", "karte_karo", "karte_schwarz", "karte_kreuz"][i % 4], "masse": Vector3(2.9, 0.3, 4.1), "rest_fx": "konfetti"}), "Zeitkarte", p, 189.0 + i * 7.4 + 90); w.append([p.x, p.y, p.z]); coins([p + Vector3.UP * 0.9]) if i % 2 == 0 else null
	var zz := pol(K1, 254.4, 45.0, 12.3); w.append(st("scheibe", zz.x, zz.y, zz.z)); weg("karten25", w); licht("karten3", zz + Vector3.UP * 1.3)
	# 4: das Kartenhaus
	var kh := pol(K1, 104, 21.0); glb("kartenhaus", kh, 104 + 0); var hb := Basis(Vector3.UP, deg_to_rad(104)); for i in 5: belegt.append(Vector3(kh.x + (hb * Vector3(i * 2.0 - 4.0, 0, 0)).x, 2.6, kh.z + (hb * Vector3(i * 2.0 - 4.0, 0, 0)).z))
	kette("karten4", kh + Vector3(-4.4, 0.85, 3.4), [kh + hb * Vector3(4.6, 8.0, -3.4), kh + hb * Vector3(-3.6, 12.4, -3.0)], kh + Vector3.UP * 12.6); licht("karten4", kh + Vector3.UP * 13.3); for q: float in [-2.0, 2.0]: coins([kh + hb * Vector3(q, 5.0, 0)])
	for q: Array in [[-92, -47, "karte_kreuz", 30], [-52, -84, "karte_rot", -20], [-99, -72, "karte_schwarz", 70]]: var p := g(q[0], q[1]); var n := glb(q[2], p + Vector3.UP * 1.9, q[3]); n.rotation = Vector3(deg_to_rad(68), deg_to_rad(q[3]), 0); belegt.append(Vector3(q[0], 3.2, q[1]))
	gegner("boxkiste", g(-62, -44)); gegner("kegler", g(-86, -44)); gegner("kegler", pol(K1, 128, 22.0)); gegner("boxkiste", pol(K2, 100, 15.6)); gegner("affe", pol(K1, 78, 23.6))
	for q: Array in [[-44, -58], [-96, -40], [-104, -64]]: kiste(q[0], q[1])
	for q: Array in [[pol(K1, 30, 24.0).x, pol(K1, 30, 24.0).z], [pol(K1, 140, 24.4).x, pol(K1, 140, 24.4).z], [-44, -44]]: laternenmast(q[0], q[1], q[0] * 5)

# ---------------------------------------------------------------- Wagenlager
func wagenlager() -> void:
	laterne("Wagen", "Wagenlager", g(-4.6, -76.0), PI); var c := WAGEN
	# 1: Kegelbahn
	var k := Vector3(0.0, 4.0, -113.0); for i in 9: k.y = maxf(k.y, bo.hoehe(-10.0 + i * 2.6, -113.0, 99.0)); 
	k.y += 0.58; ab(glb("kegelbahn", k), 7); ent(Bowling.new(), "Bowling", k + Vector3(0, 0.0, 0)); for i in 9: belegt.append(Vector3(k.x - 13 + i * 3.0, 4.2, k.z))
	licht("wagen1", g(k.x - 11.0, k.z + 4.8, 1.4), "bowling"); schein(k + Vector3(6, 4.5, 0), 7, 10.0, 2.0); ent(s(HintSign.new(), {"text": "Rutsch von hinten in die Kugel ({pound} beim Laufen).\nSie rollt genau dahin, wohin du rutschst.\nMit zwei Würfen müssen alle zehn Kegel fallen."}), "Schild", g(k.x - 13.4, k.z + 5.4), 20)
	# 2: ueber die Wagendaecher
	var wa := [[-14.0, -90.0, 0, 20.0], [-16.6, -95.8, 1, -15.0], [13.6, -103.4, 2, 80.0], [16.0, -86.0, 0, 110.0]]; var w := []
	for q: Array in wa: var p := g(q[0], q[1], -0.05); ab(glb("wagen%d" % q[2], p, q[3]), 7); for i in 3: belegt.append(Vector3(p.x + cos(deg_to_rad(q[3])) * (i * 3.0 - 3.0), 2.8, p.z - sin(deg_to_rad(q[3])) * (i * 3.0 - 3.0)))
	var p0 := g(-14.0, -90.0); var p1 := g(-16.6, -95.8); var h0 := stapel(-9.6, -86.6, ["koffer0"]); w = [[-6.4, y(-6.4, -86.4), -86.4], [-9.6, h0, -86.6], [-13.0, p0.y + 3.7, -90.0], [-16.4, p1.y + 3.7, -96.8]]; weg("daecher", w)
	var fe := stapel(-20.6, -104.0, ["podest2"]); ent(s(SpringPad.new(), {"height": 9.0, "model": "trommel1", "laut": "trommel", "gross": 1.1}), "Sprungtrommel", Vector3(-20.6, fe, -104.0)); var hoch := st("scheibe", -27.6, fe + 7.4, -107.6, 0, 1.15); licht("wagen2", Vector3(hoch[0], hoch[1] + 1.3, hoch[2])); wege["trommel"] = [[-17.0, p1.y + 3.7, -95.8], [-20.6, fe + 1.0, -104.0], hoch]
	# 3: das Farbenrad
	var fr := g(3.2, -93.4); ab(ent(Farbenrad.new(), "Farbenrad", fr), 5); belegt.append(Vector3(fr.x, 9.4, fr.z)); glb("koffer1", g(fr.x - 5.4, fr.z + 6.2), 40); schein(fr + Vector3.UP * 6.0, 5, 14.0, 2.4); licht("wagen3", fr + Vector3(0, 3.6, 4.4), "farben")
	ent(s(HintSign.new(), {"text": "Hau auf die Trommel in der Mitte!\nDann stell dich schnell auf die Farbe, die der Würfel zeigt.\nAlle anderen Felder fallen runter."}), "Schild", g(fr.x - 8.0, fr.z + 7.0), 0)
	for q: Array in [[15, -97], [-6, -88]]: gegner("kegler", g(q[0], q[1]), "", 3.0)
	for q: Array in [[-8, -106.6], [10, -107], [20, -94], [-22, -92]]: laternenmast(q[0], q[1], q[0] * 11)
	for q: Array in [[22, -100], [-24, -98], [-6, -101]]: kiste(q[0], q[1])
	gegner("affe", g(-26, -84)); gegner("hund", g(24, -80)); line(Vector2(0, -80), Vector2(0, -92), 4)

# ---------------------------------------------------------------- Trapezschlucht
func trapez() -> void:
	laterne("Trapez", "Trapezschlucht", g(37.0, -46.6), PI / 2); volk("Mimi", 6, "Mimi", "mimi", 33.0, -57.0, -20)
	# Hinauf auf den ersten Felsen
	var h1 := stapel(38.6, -53.6, ["koffer1", "koffer1"]); var h2 := stapel(37.4, -58.4, ["podest3", "podest0"], y(37.4, -58.4)); weg("felsa", [[36.6, y(36.6, -50.6), -50.6], [38.6, h1, -53.6], [37.4, h2, -58.4], [41.6, 9.0, -59.6]])
	# 1: drei Galgenringe ueber den Kanal
	var a := FELS_A; var b := FELS_B; var ga := [Vector3(67.0, 14.0, -65.6), Vector3(75.4, 16.6, -70.0), Vector3(83.4, 18.6, -74.0)]; ringe["trapez1"] = [Vector3(61.6, 9.85, -62.6)] + ga + [Vector3(89.4, 15.4, -77.6)]; for q: Vector3 in ga: galgen(q, 62.0); pfosten(q + Basis(Vector3.UP, deg_to_rad(62)) * Vector3(0, -4.6, -1.7), 0.15)
	licht("trapez1", auf(b, -3.0, 1.0, 1.4)); laterne("Fels", "Hoher Felsen", auf(b, -5.0, 6.0), PI)
	# 2: wandernde Ringe immer hoeher
	var m := [Vector3(101.0, 21.4, -92.0), Vector3(108.6, 25.4, -98.0), Vector3(115.6, 29.4, -92.0), Vector3(113.0, 33.4, -83.0)]; for i in m.size(): ring(m[i], i, {"fahrt": [Vector3(0, 0, -3.4), Vector3(3.4, 0, 0), Vector3(0, 2.6, 2.4), Vector3(-3.4, 0, 0)][i], "dauer": 5.0 + i * 0.6})
	ringe["trapez2"] = [auf(b, 1.4, -5.6, 0.85)] + m + [Vector3(104.6, 33.4, -78.6)]; tritt("scheibe", Vector3(104.0, 33.2, -78.2), 0, 1.3, 14.0); licht("trapez2", Vector3(104.0, 34.6, -78.2))
	# 3: Seil hinauf zum Mast auf dem Felsen
	var u := Vector3(23.6, 0, -73.0); u.y = y(u.x, u.z) - 0.1; var o := Vector3(47.0, 9.0, -66.0); var tw := stapel(18.4, -70.0, ["koffer0"]); var tx := stapel(19.4, -74.6, ["podest2", "podest1"]); glb("seilmast", u); glb("seilmast", o); weg("seilauf", [[15.6, y(15.6, -68.6), -68.6], [18.4, tw, -70.0], [19.4, tx, -74.6], [u.x, u.y + 5.0, u.z]])
	var s0 := u + Vector3.UP * 4.96; var s1 := o + Vector3.UP * 4.96; var d := (s1 - s0).normalized(); var eben := Vector3(d.x, 0, d.z).normalized() * 1.22; var sa := s0 + eben - Vector3.UP * 0.05; var sb := s1 - eben - Vector3.UP * 0.05; seil(sa, sb, 0.09, "c_creme", true); wege["seil"] = [[s0.x, s0.y, s0.z], [s1.x, s1.y, s1.z, "seil"]]
	var oben := Vector3.UP * 7.4; for q: Vector3 in [u, o]: pfosten(q + Vector3.UP * 5.0 + oben + Vector3(0, 0, -1.15), 0.10, q.y + 4.9)
	seil(s0 + oben + Vector3(0, -0.3, -1.15), s1 + oben + Vector3(0, -0.3, -1.15), 0.05, "c_schwarz"); var yaw := rad_to_deg(atan2(d.x, d.z))
	for i in 3: var q := s0.lerp(s1, 0.27 + i * 0.23) + oben + Vector3(0, -0.3, -1.15); ent(s(Pendel.new(), {"seil": 6.3, "weit": 0.62, "tempo": 1.55 + i * 0.12, "phase": i * 0.33}), "Pendel", q, yaw + 90.0)
	for i in 4: coins([s0.lerp(s1, 0.18 + i * 0.22) + Vector3.UP * 0.9]); 
	licht("trapez3", s1 + Vector3.UP * 1.3)
	# 4: Feuerreifen auf Zeit, vom Gong aus einmal um den Felsen und hinauf
	var f: Array[Dictionary] = []
	for q: Array in [[31.0, -40.0, 0.0, 60.0, Vector3.ZERO], [45.6, -38.4, 1.0, 100.0, Vector3(0, 0, 2.4)], [57.0, -40.0, 0.0, 95.0, Vector3.ZERO], [67.0, -46.0, 0.9, 40.0, Vector3(0, 1.0, 0)]]: f.append({"pos": g(q[0], q[1], q[2] - 0.05), "yaw": q[3], "fahrt": q[4], "dauer": 4.2}); belegt.append(Vector3(q[0], 3.6, q[1]))
	f.append({"pos": auf(a, 7.6, 1.6, 1.0), "yaw": 60.0}); f.append({"pos": auf(a, -3.6, -3.4, 0.2), "yaw": 60.0, "fahrt": Vector3(-1.4, 0, 2.2), "dauer": 3.4})
	ent(s(Feuerlauf.new(), {"reifen": f, "zeit": 26.0, "gong": Transform3D(Basis(Vector3.UP, deg_to_rad(-60)), g(25.0, -42.4))}), "Feuerlauf", Vector3.ZERO); belegt.append(Vector3(25.0, 3.0, -42.4)); ent(s(HintSign.new(), {"text": "Schlag auf den Gong und spring durch sechs Feuerreifen!\nEs brennt immer der, der als Nächstes dran ist."}), "Schild", g(23.6, -39.0), -30)
	licht("trapez4", auf(a, 3.4, 4.6, 1.4), "feuer"); gegner("hund", g(58, -36)); gegner("boxkiste", auf(a, 5.0, -4.0)); gegner("affe", auf(b, 3.0, 5.0)); gegner("kegler", g(30, -64)); gegner("kegler", g(76, -42))
	ent(s(SpringPad.new(), {"height": 7.4, "model": "trommel2", "laut": "trommel", "gross": 1.1}), "Sprungtrommel", g(66.6, -52.6)); wege["felshoch"] = [[69.0, y(69, -50), -50.0], [66.6, y(66.6, -52.6) + 1.0, -52.6], [63.4, 9.0, -54.4]]
	for q: Array in [[46, -30], [72, -38], [28, -50]]: laternenmast(q[0], q[1], q[0] * 9)
	for q: Array in [[62, -34], [24, -62], [80, -46]]: kiste(q[0], q[1])

# ---------------------------------------------------------------- Das grosse Zelt
func zelt() -> void:
	var c := ZELT; ab(glb("zelt", c), 8).name = "Zelt"; ab(glb("zelt_innen", c), 8); belegt.append(Vector3(c.x, 26.5, c.z)); ent(Vorhang.new(), "Vorhang", Vector3(0, 8.0, 6.3)); laterne("Zelt", "Großes Zelt", Vector3(6.4, 8.0, 12.2), PI)
	var q := Vector3(-9.4, 8.0, 9.6); glb("mast", q + Vector3(-0.6, 0, 0), 0, 0.86); seil(q + Vector3(-0.6, 4.7, 0), q + Vector3(0.05, 4.7, 0), 0.05, "c_gelb"); ent(s(Quaste.new(), {"einmal": true, "seil": 2.0}), "Quaste", q + Vector3.UP * 2.3)
	ent(Kasimir.new(), "Kasimir", c + Vector3(0, 0.05, -5.0)); licht("zelt1", c + Vector3(3.4, 1.4, -1.0), "kasimir"); laterne("Manege", "Manege", c + Vector3(3.4, 0.0, 14.0), PI)
	schein(c + Vector3(0, 9.5, 0), 1, 24.0, 2.6, Color(1.0, 0.80, 0.56)); schein(c + Vector3(0, 6.0, 13), 8, 12.0, 2.0); schein(Vector3(0, 13.5, 11.0), 8, 14.0, 2.6); schein(Vector3(-14, 12.0, 9.0), 8, 12.0, 1.8, Color(1.0, 0.6, 0.45)); schein(Vector3(14, 12.0, 9.0), 8, 12.0, 1.8, Color(1.0, 0.6, 0.45))
	# Zeltspitze: Ringe auf der Westseite
	var r := [Vector3(-28.4, 15.0, -20.0), Vector3(-25.6, 21.6, -15.6), Vector3(-19.6, 27.8, -19.6), Vector3(-12.4, 33.2, -15.8), Vector3(-6.6, 37.6, -18.6)]; kette("zelt2", Vector3(-29.6, 8.85, -14.0), r, Vector3(0, 37.2, -18)); licht("zelt2", Vector3(0, 38.2, -18))
	# Unter der Kuppel
	var i := [c + Vector3(13.4, 8.8, 8.4), c + Vector3(12.0, 11.6, 0.4), c + Vector3(7.0, 13.4, -7.4)]; ring(i[0], 1); ring(i[1], 2); ring(i[2], 3); ringe["zelt3"] = [c + Vector3(15.6, 3.0, 15.6)] + i + [c + Vector3(0.6, 14.6, -5.0)]; licht("zelt3", c + Vector3(0.6, 15.0, -5.0))
	for w: float in [35, 62, 90, 118, 145, 215, 242, 270, 298, 325]: var p := pol(c, w, 29.6); if absf(p.x) > 5.0: laternenmast(p.x, p.z, w + 90, 8)
	for w: Array in [["kegler", 60.0], ["boxkiste", 112.0], ["affe", 250.0], ["kegler", 200.0], ["hund", 165.0]]: gegner(w[0], pol(c, w[1], 28.6))
	for w: float in [80, 100, 260, 280, 160, 200]: coins([pol(c, w, 28.8, 0.8)])
	kiste(pol(c, 135, 29).x, pol(c, 135, 29).z); kiste(pol(c, 230, 29).x, pol(c, 230, 29).z)

# ---------------------------------------------------------------- Alles, was so herumsteht
func verstreut() -> void:
	maste([g(-63, 35), g(-73, 45.4), g(-86, 45.6), g(-99, 36.4)], false); maste([g(60, 35), g(66, 44), g(78, 47), g(91, 45), g(101, 33)], false); maste([g(-20, -86), g(-23.6, -97), g(-18, -112)], false); maste([g(20, -100), g(21.6, -88), g(13, -79)], false)
	var w := [Boden.WIESE]; streu(["ballons0", "ballons1", "ballons2"], 20, Vector2(0, -8), 118.0, w, Vector2(0.85, 1.25), 2.3, 0.10); streu(["popcorn0", "popcorn1"], 16, Vector2(0, -8), 118.0, w, Vector2(0.7, 1.2), 1.7); streu(["windrad0", "windrad1", "windrad2"], 34, Vector2(0, -8), 118.0, w, Vector2(0.8, 1.3), 0.9, 0.09)
	streu(["elefant", "seeloewe"], 9, Vector2(0, -8), 116.0, w, Vector2(0.95, 1.25), 2.6); streu(["zylinder", "zuckerwatte", "hantel"], 18, Vector2(0, -8), 116.0, w, Vector2(0.85, 1.1), 2.2); streu(["koffer0", "koffer1", "trommelturm"], 20, Vector2(0, -8), 116.0, w, Vector2(0.8, 1.1), 1.8)
	streu(["einrad", "keulen"], 26, Vector2(0, -8), 116.0, w, Vector2(0.95, 1.25), 1.1); streu(["bank", "plakat"], 14, Vector2(0, -8), 116.0, w, Vector2(1.0, 1.1), 2.0); streu(["flaum"], 200, Vector2(0, -8), 118.0, w, Vector2(0.8, 1.4), 0.5)
