class_name Traumtuer
extends Node3D
## Eine Tuer, die einfach so dasteht. Kommt Nilo heran, geht sie auf; dahinter liegt ein Zimmer, das hier gar nicht hineinpasst.
@export var nr := 0
@export var raum := ""                 ## Name des Traumraums in der Welt
@export var heim := Vector3.INF         ## statt in ein Zimmer fuehrt sie an eine andere Stelle der Insel zurueck
@export var heim_yaw := 0.0
var _blatt: Node3D
var _auf := 0.0
var _frei := true                      ## erst wieder weggehen, bevor sie noch einmal hineinlaesst
var _war := false
func _ready() -> void:
	add_child(Ent.glb("traumtuer%d" % nr)); _blatt = find_child("blatt", true, false); for b: StaticBody3D in find_children("*", "StaticBody3D", true, false): b.add_to_group("glatt")
	var o := OmniLight3D.new(); o.position = Vector3(0, 2.0, 1.1); o.light_color = Color(0.65, 0.75, 1.0); o.omni_range = 5.0; o.light_energy = 0.0; o.name = "Schein"; add_child(o)
func zimmer() -> Traumraum: return Game.level.get_node_or_null(raum) as Traumraum
## hier steht Nilo, wenn er wieder herauskommt
func davor() -> Vector3: return global_transform * Vector3(0, 0.05, 2.5)
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	var q := global_transform.affine_inverse() * p.global_position; var l := Vector2(q.x, q.z).length(); if l > 30.0: return
	var nah := l < 5.0 and q.z > -0.6 and absf(q.y) < 3.0 and Game.state == Game.State.PLAY; if l > 2.2: _frei = true
	if nah != _war: _war = nah; Sfx.at("klapper" if nah else "klopf", global_position, -9, 0.1, 0.8)
	_auf = move_toward(_auf, 1.0 if nah else 0.0, dt * (2.6 if nah else 1.8)); _blatt.rotation.y = -1.92 * smoothstep(0.0, 1.0, _auf); (get_node("Schein") as OmniLight3D).light_energy = 1.6 * _auf; (get_node("Schein") as OmniLight3D).visible = _auf > 0.01
	if nah and _frei and _auf > 0.8 and absf(q.x) < 0.95 and q.z < 0.62 and q.z > -0.4 and q.y > 0.1 and q.y < 1.6 and not p._dead and p.st in [Nilo.S.NORMAL, Nilo.S.DASH]:
		_frei = false
		if heim == Vector3.INF: zimmer().rein(self)
		else: _heim(p)
func _heim(p: Nilo) -> void:
	p.stop_all(); p.st = Nilo.S.LOCK; Sfx.play("whoosh", -5, 0.0, 0.8); await Game.hud.iris_out(0.35); p.teleport(heim, heim_yaw); p.st = Nilo.S.NORMAL; Game.cam.snap(heim_yaw + PI); Game.hud.iris_in(0.4)
