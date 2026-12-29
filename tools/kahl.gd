extends Node
## Traegt in das Bodenraster ein, wo Dinge flach auf der Wiese stehen, damit dort kein Gras hindurchwaechst.
## Aufruf nach dem Bau einer Welt: godot --headless --path . res://tools/kahl.tscn -- zirkus --fast
const HALM := 0.80                 ## so hoch werden die Halme
var bo: Boden
var n := 0
func _ready() -> void:
	Game.no_save = true; var w := OS.get_cmdline_user_args()[0]; Game.world = w; Game.entry = "test"; Game.n0l1 = true; Game.aufsaetze = ["kugeln", "hand"]; var l := (load(Game.WELTEN[w].scene) as PackedScene).instantiate() as Node3D; bo = l.get("boden"); bo.leer = PackedByteArray(); add_child(l); for i in 4: await get_tree().physics_frame
	for m: MeshInstance3D in l.find_children("*", "MeshInstance3D", true, false):
		if m.mesh and _zaehlt(m, l): _netz(m.mesh, m.global_transform)
	for q: Node in l.get_children():                                            # Gestreutes in Paketen
		if not q is Deko or str(q.name).begins_with("Deko_flaum") or str(q.name).begins_with("Deko_watte") or str(q.name).begins_with("Deko_streusel") or str(q.name).begins_with("Deko_windrad"): continue
		var d := q as Deko; for i in range(0, d.lagen.size(), 12): var e := d.lagen.slice(i, i + 12); _netz(d.form, d.global_transform * Transform3D(Basis(Vector3(e[0], e[4], e[8]), Vector3(e[1], e[5], e[9]), Vector3(e[2], e[6], e[10])), Vector3(e[3], e[7], e[11])))
	for r: Node in l.get_children():                                            # Bewegliches: jede Stelle, an der es tief genug kommt
		if r is Riesenrad:
			var q := AABB(Vector3(-1.5, -0.4, -1.5), Vector3(3.0, 0.6, 3.0)); for i in 90: var a := TAU * i / 90.0; _kasten(r.global_position + Vector3(cos(a) * r.R, r.HOCH + sin(a) * r.R - r.HAENGT, 0), q)
		elif r is Schiffschaukel: for i in 41: var a := (i / 20.0 - 1.0) * 0.9; for z in [-0.8, 0.0, 0.8]: _kasten(r.global_position + r.global_basis * (Vector3(0, r.HOCH, 0) + Vector3(sin(a) * 6.5, -cos(a) * 6.5, z)), AABB(Vector3(-0.6, -0.3, -0.6), Vector3(1.2, 0.6, 1.2)))
		elif r is Ziehkiste: var f: Rect2 = r.feld; for x in int(f.size.x / 0.2): for z in int(f.size.y / 0.2): bo.besetze(f.position.x + x * 0.2, f.position.y + z * 0.2)
	print("kahl ", w, ": ", n, " Dreiecke, Bits ", Array(bo.leer).reduce(func(s: int, b: int) -> int: return s + _bits(b), 0), " save ", ResourceSaver.save(bo, "res://assets/welt/boden_%s.res" % w, ResourceSaver.FLAG_COMPRESS)); get_tree().quit()
func _bits(b: int) -> int: return 0 if b == 0 else (b & 1) + _bits(b >> 1)
## Alles ausser Gelaende, Meer, Gras und dem, was herumlaeuft oder schwebt
func _zaehlt(m: MeshInstance3D, l: Node3D) -> bool:
	var q: Node = m
	while q != l and q != null:
		if q is CharacterBody3D or q is Area3D or q is Halme or q is Fernsicht or q is Boxkiste or q is Griffring or q.name in ["Gelaende", "Meer"] or str(q.name).begins_with("Deko_flaum") or str(q.name).begins_with("Deko_watte") or str(q.name).begins_with("Deko_streusel"): return false
		q = q.get_parent()
	return q == l
func _kasten(o: Vector3, a: AABB) -> void:
	var h := bo.hoehe(o.x, o.z, 99.0); if h < -50.0 or o.y + a.position.y > h + HALM: return
	for x in int(a.size.x / 0.2) + 1: for z in int(a.size.z / 0.2) + 1: bo.besetze(o.x + a.position.x + x * 0.2, o.z + a.position.z + z * 0.2)
func _netz(me: Mesh, t: Transform3D) -> void:
	var ab := t * me.get_aabb(); var c := ab.get_center(); var h := -99.0; for x in 3: for z in 3: h = maxf(h, bo.hoehe(ab.position.x + ab.size.x * x * 0.5, ab.position.z + ab.size.z * z * 0.5, 99.0))
	if h < -50.0 and maxf(ab.size.x, ab.size.z) < 30.0 or ab.position.y > maxf(h, bo.hoehe(c.x, c.z, 99.0)) + 2.5 and maxf(ab.size.x, ab.size.z) < 30.0: return
	var f := me.get_faces()
	for i in range(0, f.size(), 3):
		var a := t * f[i]; var b := t * f[i + 1]; var e := t * f[i + 2]; var g := bo.hoehe((a.x + b.x + e.x) / 3.0, (a.z + b.z + e.z) / 3.0, 99.0); if g < -50.0: g = bo.hoehe(a.x, a.z, 99.0)
		if g < -50.0 or minf(a.y, minf(b.y, e.y)) > g + HALM or maxf(a.y, maxf(b.y, e.y)) < g - 0.25: continue
		n += 1; var k := ceili(maxf(a.distance_to(b), maxf(b.distance_to(e), e.distance_to(a))) / 0.16) + 1
		for u in k + 1:
			for v in k + 1 - u:
				var q := (a * float(k - u - v) + b * float(u) + e * float(v)) / float(k); if q.y < g + HALM + 0.4: bo.besetze(q.x, q.z)
