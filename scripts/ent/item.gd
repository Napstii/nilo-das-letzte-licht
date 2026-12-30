class_name MemoryItem
extends Area3D
## Einer von Miras fuenf Gegenstaenden.

@export var index := 0
var _m: Node3D
var _t := 0.0

func _ready() -> void:
	collision_layer = 0; collision_mask = 2; Ent.sphere(self, 0.85); _m = Ent.glb("item%d" % (index + 1)); _m.scale = Vector3.ONE * 1.15; add_child(_m); body_entered.connect(_got)
	if Game.items[index] and Game.has_save and not Game.no_save: Ent.weg(self); return
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var g := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(2.6, 2.6); g.mesh = q; var mt: StandardMaterial3D = Fx._mat("p_glow", true); mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; mt.albedo_color = Color(1.0, 0.62, 0.25, 0.55); g.material_override = mt; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(g)

func _process(dt: float) -> void: _t += dt; _m.rotation.y = _t * 1.1; _m.rotation.z = 0.16; _m.position.y = sin(_t * 1.8) * 0.12
func _got(b: Node3D) -> void:
	if not b is Nilo or Game.items[index] or Game.state != Game.State.PLAY: return
	set_deferred("monitoring", false); var at := _m.global_transform; remove_child(_m); Game.level.add_child(_m); _m.global_transform = at; Game.level.collect_item(index, _m); queue_free()
