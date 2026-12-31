class_name FernTraum
extends Fernsicht
## Rund um das Schlummerland: ein Meer aus Wolken, das mit der Kamera mitwandert.
var _meer: MeshInstance3D

func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; _meer = MeshInstance3D.new(); _meer.mesh = scheibe(72, 120, 1500.0); _meer.material_override = load("res://assets/materials/wolkenmeer.tres"); _meer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _meer.custom_aabb = AABB(Vector3(-1600, -30, -1600), Vector3(3200, 60, 3200)); add_child(_meer)
## Runde Flaeche, innen fein und nach aussen immer groeber
static func scheibe(ringe: int, teile: int, weit: float) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_normal(Vector3.UP); st.add_vertex(Vector3.ZERO)
	for i in ringe:
		var k := (i + 1.0) / ringe; var r := 150.0 * k + (weit - 150.0) * pow(k, 6.0)
		for j in teile: var a := TAU * (j + 0.5 * (i % 2)) / teile; st.set_normal(Vector3.UP); st.add_vertex(Vector3(sin(a) * r, 0, cos(a) * r))
	for j in teile: st.add_index(0); st.add_index(1 + (j + 1) % teile); st.add_index(1 + j)
	for i in ringe - 1:
		var a := 1 + i * teile; var b := a + teile; var v := i % 2
		for j in teile:
			var j1 := (j + 1) % teile; var q := [a + j, a + j1, b + j, b + j1]; for n: int in ([q[0], q[1], q[2], q[1], q[3], q[2]] if v == 1 else [q[0], q[3], q[2], q[0], q[1], q[3]]): st.add_index(n)
	return st.commit()
func stufe(_q: int) -> void: pass
func _process(dt: float) -> void:
	_t += dt; var cam := get_viewport().get_camera_3d(); if cam == null: return
	_meer.position = Vector3(snappedf(cam.global_position.x, 4.0), -2.0, snappedf(cam.global_position.z, 4.0)); visible = cam.global_position.y > -60.0
