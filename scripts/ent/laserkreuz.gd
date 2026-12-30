class_name Laserkreuz
extends Node3D
## Drehende Nabe mit Strahlen knapp ueber dem Boden: drueberspringen oder anhalten
@export var arme := 2
@export var lang := 5.0
@export var tempo := 1.6
@export var hoehen: Array[float] = [0.55]
var sb: Standbild
var _n: Node3D
var _s: Array[Strahl] = []
func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(Ent.glb("laser_nabe")); sb = Standbild.an(self, Vector3.UP * 1.3, 0.9); _n = Node3D.new(); add_child(_n); var b := StaticBody3D.new(); add_child(b); Ent.cyl(b, 0.62, 1.7, 0.85)
	for h in hoehen: for i in arme: var a := TAU * i / arme; var d := Vector3(cos(a), 0, sin(a)); var s := Strahl.neu(d * 0.4 + Vector3.UP * h, d * lang + Vector3.UP * h, 0.06); _n.add_child(s); _s.append(s)
func _physics_process(dt: float) -> void:
	_n.rotation.y += tempo * sb.dt(dt); var p := Game.player; if p == null or global_position.distance_to(p.global_position) > lang + 3.0: return
	for s in _s: if s.trifft(p) and p.inv <= 0.0: Sfx.at("kurzschluss", p.global_position, -2); Fx.burst("funken", p.global_position + Vector3.UP * 0.6, 1.2); p.hurt(s.global_position + (p.global_position - s.global_position) * 0.6, 8.0)
