class_name Schafreihe
extends Node3D
## Eine Reihe Schafe huepft von Wolke zu Wolke quer durch die Schlucht. Auf ihren Ruecken kann man stehen. Laeuft entlang der eigenen x-Achse.
@export var weite := 13.0                 ## halbe Strecke
@export var tempo := 4.0                  ## negativ: andersherum
@export var abstand := 8.0
@export var huepf := 4.0                  ## so weit ist ein Hopser
@export var hoch := 1.3
@export var schwarz := 0                  ## jedes wievielte ist schwarz und wirft ab
var _s: Array[AnimatableBody3D] = []
var _a: Array[AnimationPlayer] = []
var _t := 0.0
const GR := 1.75
const RUECKEN := 1.02 * GR
func _ready() -> void:
	var n := int(2.0 * weite / abstand)
	for i in n:
		var b := AnimatableBody3D.new(); b.sync_to_physics = true; b.collision_layer = 1; b.add_to_group("glatt"); add_child(b); var dunkel := schwarz > 0 and i % schwarz == 0; var m := Ent.glb("schaf_schwarz" if dunkel else "schaf"); m.scale = Vector3.ONE * GR; m.position.y = -RUECKEN; m.rotation.y = PI / 2 * signf(tempo); b.add_child(m); Ent.box(b, Vector3(2.0, 0.9, 1.35), Vector3(0, -0.45, 0)); b.set_meta("dunkel", dunkel)
		var a := m.find_child("AnimationPlayer", true, false) as AnimationPlayer; a.play("sprung"); a.pause(); _s.append(b); _a.append(a)
		for t: String in ["muetze", "brille", "schleife", "socke1", "socke2", "socke3", "socke4"]: var q := m.find_child(t, true, false) as Node3D; if q: q.visible = hash(t + str(i) + str(position.z)) % 3 == 0
	_setz(0.0)
func ort(i: int, zeit: float) -> Vector4:
	var x := fposmod(i * abstand + zeit * tempo, _s.size() * abstand) - _s.size() * abstand * 0.5; var k := fposmod(x, huepf) / huepf; return Vector4(x, hoch * 4.0 * k * (1.0 - k), k, 0.0)
func _setz(dt: float) -> void:
	_t += dt
	for i in _s.size():
		var o := ort(i, _t); var b := _s[i]; var rand_ := clampf((_s.size() * abstand * 0.5 - absf(o.x)) / 1.6, 0.0, 1.0); var alt := b.position; b.position = Vector3(o.x, RUECKEN + o.y - (1.0 - rand_) * 4.0, 0.0); if absf(alt.x - o.x) > 3.0: b.reset_physics_interpolation()
		b.visible = rand_ > 0.02; var k := o.z if tempo > 0.0 else 1.0 - o.z; _a[i].seek(lerpf(0.0, _a[i].current_animation_length * 0.999, k), true)
func _physics_process(dt: float) -> void:
	_setz(dt); var p := Game.player; if p == null or not p.is_on_floor(): return
	for b in _s:
		if not b.get_meta("dunkel"): continue
		var d := to_local(p.global_position) - b.position; if absf(d.x) < 1.3 and absf(d.z) < 1.0 and absf(d.y) < 0.4: p.velocity = global_basis * Vector3(signf(tempo) * -5.0, 7.5, 0); p._lock_air = 0.3; Sfx.at("bounce", b.global_position, -3, 0.05, 0.8); Game.buzz(30, 0.6)
