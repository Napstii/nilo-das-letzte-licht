class_name Halme
extends Node3D
## Gras rund um Nilo: Felder von 12 m werden nebenher aus dem Bodenraster gestreut und hinter ihm wieder abgeraeumt.

const F := 12.0
var boden: Boden
var dichte := 8.0
var weit := 40.0
var mesh: Mesh
var mat: Material
var kahl: Array[Vector3] = []     ## x, Umkreis, z: hier waechst nichts (vor dem Start setzen)
var _da := {}
var _fertig: Array = []
var _m := Mutex.new()
var _t := 0.0
var _arbeit: Array[int] = []

func _process(dt: float) -> void:
	_t -= dt; while not _arbeit.is_empty() and WorkerThreadPool.is_task_completed(_arbeit[0]): WorkerThreadPool.wait_for_task_completion(_arbeit.pop_front())
	_m.lock(); var f := _fertig; _fertig = []; _m.unlock()
	for q: Array in f:
		if not _da.has(q[0]): continue
		if (q[1] as PackedFloat32Array).is_empty(): continue
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = mesh; mm.instance_count = q[1].size() / 16; mm.buffer = q[1]
		var i := MultiMeshInstance3D.new(); i.multimesh = mm; i.position = q[2]; i.material_override = mat; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.visibility_range_end = weit; i.visibility_range_end_margin = 6.0; i.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF if Look.plus() else GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED; add_child(i); _da[q[0]] = i
	if _t > 0.0 or boden == null: return
	_t = 0.25; var cam := get_viewport().get_camera_3d(); if cam == null: return
	var o := cam.global_position; var r := ceili(weit / F) + 1; var c := Vector2i(floori(o.x / F), floori(o.z / F))
	for x in range(-r, r + 1):
		for z in range(-r, r + 1):
			var k := c + Vector2i(x, z); if _da.has(k) or Vector2((k.x + 0.5) * F - o.x, (k.y + 0.5) * F - o.z).length() > weit + F: continue
			_da[k] = null; _arbeit.append(WorkerThreadPool.add_task(_streu.bind(k, dichte)))
	for k: Vector2i in _da.keys():
		if Vector2((k.x + 0.5) * F - o.x, (k.y + 0.5) * F - o.z).length() < weit + F * 2.5: continue
		if _da[k]: _da[k].queue_free()
		_da.erase(k)
func neu() -> void:
	for k: Vector2i in _da: if _da[k]: _da[k].queue_free()
	_da.clear()
func _exit_tree() -> void:
	boden = null; for i in _arbeit: WorkerThreadPool.wait_for_task_completion(i)
	_arbeit.clear()
func _streu(k: Vector2i, d: float) -> void:
	var b := boden; if b == null: return
	var g := RandomNumberGenerator.new(); g.seed = hash(k); var o := Vector3((k.x + 0.5) * F, 0, (k.y + 0.5) * F); var y0 := b.hoehe(o.x, o.z); o.y = y0 if y0 > -50 else 3.0; var a: PackedFloat32Array = []
	for i in int(F * F * d):
		var x := o.x + (g.randf() - 0.5) * F; var z := o.z + (g.randf() - 0.5) * F; var s := g.randf_range(0.7, 1.25); var w := g.randf() * TAU; var v := g.randf()
		if b.art(x, z) != Boden.WIESE or b.art(x + 0.45, z) != Boden.WIESE or b.art(x, z + 0.45) != Boden.WIESE or b.art(x - 0.45, z) != Boden.WIESE: continue
		if b.besetzt(x, z): continue
		if kahl.any(func(q: Vector3) -> bool: return Vector2(q.x - x, q.z - z).length() < q.y): continue
		var y := b.hoehe(x, z, 0.9); if y < 0.4: continue
		var sy := s * lerpf(0.8, 1.2, v); a.append_array([cos(w) * s, 0, sin(w) * s, x - o.x, 0, sy, 0, y - o.y - 0.02, -sin(w) * s, 0, cos(w) * s, z - o.z, clampf(v * 0.7 + 0.3 * sin(x * 0.5), 0.0, 1.0), 0, 0, 0])
	_m.lock(); _fertig.append([k, a, o]); _m.unlock()
