class_name Lasertor
extends Node3D
## Zwei Vorhaenge aus Laserstrahlen. Das Loch darin wandert so schnell auf und ab, dass man nur hindurchkommt, wenn man das Tor anhaelt. Solange es laeuft, trifft es immer, sonst hechtet man einfach durch.
@export var breit := 5.0
@export var hoch := 4.4
@export var takt := 0.9
@export var phase := 0.0
@export var tief := 1.5
@export var zu := 1.4                  ## so weit ist ueber den Strahlen noch dicht
const LOCH := 2.3
const ABSTAND := 0.34
var sb: Standbild
var _t := 0.0
var _s: Array = []                 ## [Strahl, Hoehe]
var _k: Array[CollisionShape3D] = []
func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; sb = Standbild.an(self, Vector3(0, 1.6, 0), 1.6); _t = phase * takt
	for z: float in [-tief * 0.5, tief * 0.5]:
		for x: float in [-breit * 0.5 - 0.3, breit * 0.5 + 0.3]: var p := Ent.glb("laser_pfosten"); p.position = Vector3(x, 0, z); add_child(p)
		var y := 0.25
		while y < hoch: var s := Strahl.neu(Vector3(-breit * 0.5, y, z), Vector3(breit * 0.5, y, z)); add_child(s); _s.append([s, y]); y += ABSTAND
	var b := StaticBody3D.new(); b.collision_layer = 1; b.add_to_group("glatt"); b.add_to_group("duenn"); add_child(b); for i in 2: _k.append(Ent.box(b, Vector3(breit, 1.0, tief + 0.2)))
func loch() -> float: return 1.15 + 0.7 * (1.0 - cos(_t / takt * TAU))
func unterkante() -> float: return loch() - LOCH * 0.5
func _physics_process(dt: float) -> void:
	_t += sb.dt(dt); var m := loch(); var unten := m - LOCH * 0.5; var oben := m + LOCH * 0.5; var p := Game.player
	for q: Array in _s: (q[0] as Strahl).visible = q[1] < unten or q[1] > oben
	(_k[0].shape as BoxShape3D).size.y = maxf(0.02, unten - 0.05); _k[0].position.y = maxf(0.01, (unten - 0.05) * 0.5); (_k[1].shape as BoxShape3D).size.y = maxf(0.1, hoch + zu - oben); _k[1].position.y = (oben + hoch + zu) * 0.5
	if p == null or p._dead or Game.state != Game.State.PLAY or global_position.distance_to(p.global_position) > breit + 6.0: return
	var l := to_local(p.global_position); if absf(l.x) > breit * 0.5 or absf(l.z) > tief * 0.5 + 0.42 or l.y > hoch + 1.0: return
	if not sb.steht or l.y < unten - 0.2 or l.y + (0.7 if p._low else 1.15) > oben + 0.1:
		var seite := signf(l.z) if absf(l.z) > 0.15 else 1.0; if p.inv <= 0.0: Sfx.at("kurzschluss", p.global_position, -2); Fx.burst("funken", p.global_position + Vector3.UP * 0.8, 1.4)
		p.hurt(to_global(Vector3(l.x, 0, 0)), 8.0); if absf(l.z) < tief * 0.5 + 0.35: p.global_position = to_global(Vector3(l.x, maxf(l.y, 0.05), seite * (tief * 0.5 + 0.55)))
