class_name Drehturm
extends Node3D
## Saeule mit Stockwerken aus drehenden Brettern, jedes Stockwerk andersherum. Dazwischen fegen Boxhandschuhe entlang. Oben eine feste Krone.
const STOCK := [{"y": 2.0, "arme": 3, "v": 0.42, "m": 0}, {"y": 4.0, "arme": 3, "v": -0.52, "m": 1}, {"y": 6.0, "arme": 2, "v": 0.58, "m": 2}, {"y": 8.0, "arme": 3, "v": -0.66, "m": 0}, {"y": 10.0, "arme": 2, "v": 0.72, "m": 1}]
const FEGER := [{"y": 6.75, "v": -0.95, "n": 1}, {"y": 10.75, "v": -1.15, "n": 1}]
const OBEN := 12.0
const R := 3.9
var _b: Array[AnimatableBody3D] = []
var _fg: Array[Node3D] = []
var _zu := 0.0
func _ready() -> void:
	add_child(Ent.glb("turmfuss")); for i in 6: var s := Ent.glb("turmsaeule"); s.position.y = 0.6 + i * 1.92; s.scale.y = 1.92 / 2.2; add_child(s)
	var k := Ent.glb("turmkrone"); k.position.y = OBEN - 0.07; add_child(k); var c := StaticBody3D.new(); c.add_to_group("duenn"); add_child(c); Ent.cyl(c, 0.95, OBEN, OBEN * 0.5)
	for q: Dictionary in STOCK:
		var b := AnimatableBody3D.new(); b.sync_to_physics = true; b.collision_layer = 1; b.position.y = q.y; b.rotation.y = q.y; b.name = "Stock%d" % int(q.y)
		for i: int in q.arme: var h := Node3D.new(); h.rotation.y = TAU * i / q.arme; h.add_child(Ent.glb("turmarm%d" % q.m)); b.add_child(h); var e := Ent.cyl(b, 1.23, 0.30, -0.16); e.position = h.basis * Vector3(R, -0.16, 0); var t := Ent.box(b, Vector3(1.9, 0.16, 0.95), h.basis * Vector3(1.85, -0.22, 0)); t.rotation.y = h.rotation.y
		add_child(b); _b.append(b)
	for q: Dictionary in FEGER: var h := Node3D.new(); h.position.y = q.y; for i: int in q.n: var m := Ent.glb("turmhandschuh"); m.rotation.y = TAU * i / q.n; m.scale = Vector3.ONE * 1.08; h.add_child(m); add_child(h); _fg.append(h)
## Brett i im Stockwerk s, Weltpunkt der Oberseite
func brett(s: int, i: int) -> Vector3: return _b[s].to_global(Basis(Vector3.UP, TAU * i / STOCK[s].arme) * Vector3(R, 0, 0))
func _physics_process(dt: float) -> void:
	for i in STOCK.size(): _b[i].rotation.y = fmod(_b[i].rotation.y + float(STOCK[i].v) * dt, TAU)
	_zu -= dt; var p := Game.player
	for i in FEGER.size():
		_fg[i].rotation.y = fmod(_fg[i].rotation.y + float(FEGER[i].v) * dt, TAU); if p == null or _zu > 0.0 or Game.state != Game.State.PLAY: continue
		for n: int in FEGER[i].n:
			var o := _fg[i].to_global(Basis(Vector3.UP, TAU * n / FEGER[i].n) * Vector3(3.75, 0, 0)); var d := p.global_position + Vector3.UP * 0.5 - o
			if d.length() < 0.98:
				_zu = 0.8; var aus := (o - _fg[i].global_position).normalized(); var quer := Vector3.UP.cross(aus) * signf(float(FEGER[i].v)); Sfx.at("hand_klatsch", o, 0, 0.0, 0.6); Game.cam.shake(0.4); Game.buzz(70, 0.8); p.bounce(4.0, "bounce", "hurt"); p.velocity += (quer * 0.8 + aus * 0.5) * 10.0; p._lock_air = 0.4
