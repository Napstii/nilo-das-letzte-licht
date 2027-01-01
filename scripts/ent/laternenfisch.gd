class_name Laternenfisch
extends Wassertier
## Steht im Dunkeln und laesst sein Laempchen leuchten, damit man ihn fuer eine Lichtenergie haelt. Dann beisst er
enum L { LOCKT, MAUL, STOSS, MUEDE }
var st := L.LOCKT
var _z := 0.0
var _ki: Node3D
var _sw: Node3D
var _li: MeshInstance3D
var _o: OmniLight3D
var _gl: MeshInstance3D
var _ri := Vector3.FORWARD
func _ready() -> void:
	bau("laternenfisch", 0.85); _ki = teil("kiefer"); _sw = teil("schwanz"); _li = teil("neon_lampe") as MeshInstance3D; _o = OmniLight3D.new(); _o.light_color = Color(1.0, 0.72, 0.36); _o.light_energy = 1.3; _o.omni_range = 5.0; _li.add_child(_o)
	_gl = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(3.0, 3.0); _gl.mesh = q; var mt: StandardMaterial3D = Fx._mat("p_glow", true); mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; mt.albedo_color = Color(1.0, 0.70, 0.28, 0.55); _gl.material_override = mt; _gl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _li.add_child(_gl)
func _physics_process(d: float) -> void:
	if tot or not nah(): return
	var dt := stop.dt(d); if dt <= 0.0: return
	t += dt; _z += dt; var n := zu_nilo(); var ab := n.length() if n != Vector3.INF else 99.0; var ma := 0.05; var s := 3.0
	match st:
		L.LOCKT:
			fahre((heim - global_position).limit_length(1.0) * 1.5, dt, 2.0); schau(n if ab < 14.0 else Vector3(sin(t * 0.3), 0, cos(t * 0.3)), dt, 1.6)
			if ab < 5.5 and _z > 0.8 and frei_zu(global_position + n): st = L.MAUL; _z = 0.0; Sfx.at("alert", global_position, -2, 0.0, 0.5)
		L.MAUL: fahre(-n.normalized() * 1.2, dt); schau(n, dt, 9.0); ma = minf(0.85, _z * 2.0); if _z > 0.55: st = L.STOSS; _z = 0.0; _ri = n.normalized() if ab < 30.0 else m.basis.z; Sfx.at("stoss", global_position, -2, 0.05, 0.7); Fx.burst("blubber", global_position, 1.5)
		L.STOSS: fahre(_ri * 14.5, dt, 14.0); ma = 0.85 if _z < 0.45 else 0.0; s = 24.0; if _z > 0.62: st = L.MUEDE; _z = 0.0; Sfx.at("schnapp", global_position, -2, 0.05)
		L.MUEDE: fahre(Vector3.ZERO, dt, 3.0); s = 2.0; ma = 0.25; if _z > 1.5: st = L.LOCKT; _z = 0.0
	_ki.rotation.x = lerpf(_ki.rotation.x, ma, minf(1.0, dt * 14.0)); _sw.rotation.y = sin(t * s) * 0.45; var k := 0.35 if st == L.MUEDE else (1.0 + 0.10 * sin(t * 3.1)); _li.set_instance_shader_parameter("an", k); _o.light_energy = 1.3 * k; _gl.scale = Vector3.ONE * k
	if st in [L.STOSS, L.LOCKT] and beruehrt(0.80): Game.player.hurt(global_position, 9.0)
func hit(_kind: String, _by: Node3D) -> void: if not tot: stirb()
