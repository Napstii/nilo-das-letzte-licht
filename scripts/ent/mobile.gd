class_name Mobile
extends Node3D
## Riesiges Mobile ueber dem Teppich. Alles dreht sich und ist im Gleichgewicht: Wer auf einer Figur steht, zieht sie langsam nach unten, und gegenueber geht es hoch.
## Ring 1 aussen steigt wie eine Wendeltreppe, Ring 2 innen dreht andersherum, in der Mitte haengt der Mond.
@export var oben := 28.0
const RINGE := [{"r": 9.0, "n": 9, "y": 1.9, "dy": 1.55, "w": -0.155, "s": 1.0}, {"r": 4.9, "n": 5, "y": 15.7, "dy": 1.25, "w": 0.27, "s": -1.0}]
const FORM := ["mobile_wolke", "mobile_stern", "mobile_mond", "mobile_fisch"]
const SINK := 2.3
class Figur:
	var b: AnimatableBody3D; var ring := 0; var i := 0; var y := 0.0; var tief := 0.0; var neig := Vector2.ZERO; var schnur: MeshInstance3D; var steht := 0.0
var _f: Array[Figur] = []
var _dreh := [0.0, 0.0]
var _kreuz: Array[Node3D] = []
var _mond: AnimatableBody3D
func _ready() -> void:
	var g := Ent.glb("mobile_galgen"); add_child(g); g.position = Vector3(0, 0, -13.5)
	for k in RINGE.size():
		var q: Dictionary = RINGE[k]; var kr := Node3D.new(); add_child(kr); kr.position.y = oben - 0.9 - k * 1.5; _kreuz.append(kr); kr.add_child(Ent.glb("mobile_nabe"))
		for i: int in q.n:
			var a := Ent.glb("mobile_arm"); a.scale = Vector3(q.r / 7.05, 1, 1); a.rotation.y = TAU * i / q.n - PI / 2; kr.add_child(a)
			var f := Figur.new(); f.ring = k; f.i = i; f.y = q.y + q.dy * i; f.b = AnimatableBody3D.new(); f.b.sync_to_physics = true; f.b.collision_layer = 1; f.b.add_to_group("glatt"); add_child(f.b); f.b.add_child(Ent.glb(FORM[(i + k) % 4])); Ent.cyl(f.b, 1.62, 0.34, -0.17); f.schnur = _faden(); _f.append(f)
	_mond = AnimatableBody3D.new(); _mond.sync_to_physics = true; _mond.collision_layer = 1; _mond.add_to_group("glatt"); add_child(_mond); _mond.add_child(Ent.glb("mobile_mond")); Ent.cyl(_mond, 1.68, 0.34, -0.17); _mond.position.y = mitte(); var s := _faden(); _spann(s, Vector3(0, mitte() + 4.4, 0), oben - 2.9); var s2 := _faden(); _spann(s2, Vector3(0, oben - 2.6, 0), oben + 0.4)
	_setz(0.0)
func mitte() -> float: return 21.9
func _faden() -> MeshInstance3D: var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.035; c.bottom_radius = 0.035; c.height = 1.0; c.radial_segments = 6; c.rings = 0; m.mesh = c; m.material_override = load("res://assets/materials/d_rosa_satin.tres"); add_child(m); return m
func _spann(m: MeshInstance3D, a: Vector3, y1: float) -> void: var h := y1 - a.y; m.position = Vector3(a.x, a.y + h * 0.5, a.z); m.scale = Vector3(1, maxf(h, 0.01), 1)
func ort(f: Figur, vor := 0.0) -> Vector3: var q: Dictionary = RINGE[f.ring]; var a: float = _dreh[f.ring] + vor * q.w + q.s * TAU * f.i / q.n; return Vector3(sin(a) * q.r, f.y - f.tief, cos(a) * q.r)
func _setz(dt: float) -> void:
	for k in 2: _dreh[k] = fposmod(_dreh[k] + RINGE[k].w * dt, TAU); _kreuz[k].rotation.y = _dreh[k]
	for f in _f:
		var o := ort(f); f.b.transform = Transform3D(Basis(Vector3.UP, atan2(o.x, o.z)) if f.neig.length() < 0.001 else Basis(Vector3(f.neig.y, 0, -f.neig.x).normalized(), f.neig.length()) * Basis(Vector3.UP, atan2(o.x, o.z)), o); _spann(f.schnur, o + Vector3.UP * 4.4, _kreuz[f.ring].position.y)
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	if global_position.distance_to(p.global_position) > 90.0: return
	var auf: Figur = null
	for f in _f:
		var d := p.global_position - f.b.global_position; var steht := p.is_on_floor() and Vector2(d.x, d.z).length() < 1.95 and absf(d.y) < 0.8; var ziel := Vector2.ZERO
		if steht: auf = f; ziel = Vector2(d.x, d.z) * 0.20; f.steht += dt
		else: f.steht = 0.0
		f.neig = f.neig.lerp(ziel, 1.0 - exp(-dt * 4.0))
	for f in _f:
		var z := 0.0
		if f == auf: z = SINK if f.steht > 0.35 else 0.0
		elif auf != null and auf.ring == f.ring and posmod(f.i - auf.i, RINGE[f.ring].n) == RINGE[f.ring].n / 2: z = -0.9 if auf.steht > 0.35 else 0.0
		f.tief = move_toward(f.tief, z, dt * (0.85 if f == auf else 1.1))
	_setz(dt)
