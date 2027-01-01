class_name Buehne
extends Regie
## Was Szenen mit Bewohnern brauchen: Leute holen, hinstellen, drehen und danach wieder heimschicken.
var _alt := {}                                ## Bewohner, die gerade mitspielen: Knoten -> [Ort, Blick, Modus]
var _da: Array[Node] = []                     ## nur fuer eine Szene aufgebaut
var _tw: Array[Tween] = []
var _fracht: Array = []                       ## faehrt im Boot mit: [Knoten, Platz im Boot, Blick]
var _fort: Array[Node3D] = []                 ## fuer die Szene weggeraeumt

func _an(k: Volk, ort: Vector3, yaw: float, a := "idle") -> Volk:
	if not _alt.has(k): _alt[k] = [k.global_position, k._heim, k.process_mode]
	k._m.visible = true; k.set_process(false); k.process_mode = Node.PROCESS_MODE_ALWAYS; k._a.active = true; k.global_position = ort; _dreh(k, yaw); k._cur = ""; k.play(a); return k
func _holen(n: String, ort: Vector3, yaw: float, a := "idle") -> Volk: return _an(l.get_node(n) as Volk, ort, yaw, a)
func _dreh(k: Volk, yaw: float) -> void: k._heim = yaw; k._yaw = yaw; k._m.rotation.y = yaw
func _heim() -> void:
	for k: Volk in _alt: var q: Array = _alt[k]; k.global_position = q[0]; _dreh(k, q[1]); k.process_mode = q[2]; k.set_process(true); k._cur = ""; k.play(k.laune)
	_alt.clear()
	for n in _fort: if is_instance_valid(n): n.visible = true
	_fort.clear()
func _gast(modell: String, ort: Vector3, yaw: float, gross := 1.0, an := "") -> Node3D:
	var n := Ent.glb(modell); l.add_child(n); n.global_position = ort; n.rotation.y = yaw; n.scale = Vector3.ONE * gross; _da.append(n); if an != "": _spiel(n, an)
	return n
func _spiel(n: Node3D, a: String, sp := 1.0, dann := "") -> void:
	var q := n.find_child("AnimationPlayer", true, false) as AnimationPlayer; if q == null or not q.has_animation(a): return
	q.stop(true); q.play(a, 0.1, sp); if dann != "": q.queue(dann)
func _abbau() -> void:
	for t in _tw: if t: t.kill()
	_fracht.clear(); _tw.clear(); for n in _da: if is_instance_valid(n): n.queue_free()
	_da.clear()
## Gegner in der Naehe verschwinden fuer die Dauer der Szene
func _weg(ort: Vector3, r: float) -> void:
	for n in get_tree().get_nodes_in_group("hittable"): if (n is Grummel or n is Albtraeumchen) and (n as Node3D).global_position.distance_to(ort) < r and (n as Node3D).visible: _fort.append(n); (n as Node3D).visible = false
	for n in l.get_children(): if (n is Coin or n is RoteMuenze) and (n as Node3D).global_position.distance_to(ort) < r and (n as Node3D).visible: _fort.append(n); (n as Node3D).visible = false
func _fest(v: Vector3) -> Vector3:
	var h := l.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(v + Vector3.UP * 1.6, v + Vector3.DOWN * 4.0, 1)); return Vector3(v.x, h.position.y, v.z) if h else v
func _licht(ort: Vector3, farbe: Color, e := 2.0, weit := 8.0) -> OmniLight3D: var o := OmniLight3D.new(); o.omni_range = weit; o.light_color = farbe; o.light_energy = e; l.add_child(o); o.global_position = ort; _da.append(o); return o
func _process(dt: float) -> void:
	super(dt); for f: Array in _fracht: if is_instance_valid(f[0]): (f[0] as Node3D).global_position = l.boat.to_global(f[1]); f[0]._m.rotation.y = l.boat.rotation.y + float(f[2])
## Jemand taucht in einer Wolke aus Traumsand auf
func _sand(ort: Vector3, k := 1.0) -> void: Fx.burst("traumsand", ort, k); snd("sand", -2)
static func _zu(a: Vector3, b: Vector3) -> float: return atan2(b.x - a.x, b.z - a.z)
func _lauf(k: Node3D, nach: Vector3, sek: float) -> Tween: var t := create_tween(); _tw.append(t); t.tween_property(k, "global_position", nach, sek); return t
