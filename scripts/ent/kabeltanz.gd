class_name Kabeltanz
extends Node3D
## Zwei Stromkabel kreisen ueber die Platte. Drueberspringen, bis die Zeit um ist. Der Mast in der Mitte laeuft oben spitz zu und steht waehrenddessen unter Strom, dort kann man nicht abwarten.
@export var gruppe := "kabel"
@export var zeit := 40.0
@export var radius := 8.5
var laeuft := false
var _rest := 0.0
var _a: Array[Node3D] = []
var _w := [0.0, PI]
var _k: Schalter
var _t := 0.0
func _ready() -> void:
	add_child(Ent.glb("kabelmast")); var b := StaticBody3D.new(); b.add_to_group("glatt"); add_child(b); Ent.cyl(b, 0.95, 5.0, 2.5); _spitze(b); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for i in 2: var n := Node3D.new(); n.position.y = [0.5, 0.62][i]; var m := Ent.glb("kabelarm"); m.scale = Vector3.ONE * (radius / 9.4); n.add_child(m); add_child(n); _a.append(n)
	_k = Schalter.new(); _k.model = "schalter_neon"; _k.gruppe = "-"; _k.position = Vector3(0, 0, radius * 0.62); add_child(_k); _k.gedrueckt.connect(los); _setz(0.0)
## Steiler Kegel obendrauf: Wer dort landet, rutscht ab
func _spitze(b: StaticBody3D) -> void:
	var c := CollisionShape3D.new(); var h := ConvexPolygonShape3D.new(); var q := PackedVector3Array([Vector3(0, 8.4, 0)]); for i in 16: q.append(Vector3(cos(TAU * i / 16.0) * 1.25, 4.6, sin(TAU * i / 16.0) * 1.25))
	h.points = q; c.shape = h; b.add_child(c)
func los() -> void: if not laeuft: laeuft = true; _rest = zeit; _t = 0.0; Game.hud.uhr(zeit); Sfx.play("pfeif", -3); var t := create_tween(); t.tween_property(_k, "position:y", -0.62, 0.4)
func _setz(k: float) -> void: _a[1].visible = laeuft and _t > zeit * 0.38; _a[0].rotation.y = _w[0]; _a[1].rotation.y = _w[1]; if k > 0.0 and Engine.get_physics_frames() % 9 == 0: for q in _a: if q.visible: Fx.burst("funken", q.to_global(Vector3(radius * 0.98, 0, 0)), 0.5)
func _physics_process(dt: float) -> void:
	if not laeuft: _w[0] += dt * 0.35; _setz(0.0); return
	_t += dt; var v := _rest; _rest -= dt; var f := _t / zeit; _w[0] += dt * (1.5 + 0.95 * f); if _t > zeit * 0.38: _w[1] -= dt * (1.0 + 0.6 * f)
	_setz(1.0); if fmod(v, 1.0 if _rest > 5.0 else 0.5) < dt: Sfx.play("tick", -9 if _rest > 5.0 else -4, 0.0, 1.0 if _rest > 5.0 else 1.25)
	var p := Game.player; var l := to_local(p.global_position)
	for q in _a:
		if not q.visible: continue
		var x := q.to_local(p.global_position); if x.x > 0.4 and x.x < radius + 0.3 and absf(x.z) < 0.36 and x.y < 0.12 and x.y > -1.0 and p.inv <= 0.0 and not p._dead: Sfx.at("kurzschluss", p.global_position, -1); Fx.burst("funken", p.global_position + Vector3.UP * 0.5, 1.6); p.hurt(q.to_global(Vector3(x.x, 0, -signf(x.z) if x.z != 0.0 else 1.0)), 5.0)
	if Vector2(l.x, l.z).length() < 1.75 and l.y > 0.9 and p.inv <= 0.0 and not p._dead: Sfx.at("kurzschluss", p.global_position, -1); Fx.burst("funken", p.global_position + Vector3.UP * 0.5, 1.6); p.hurt(global_position, 9.0)
	if l.y < -1.0 or Vector2(l.x, l.z).length() > radius + 3.0 or p._dead: _aus(); if l.length() > 40.0: return      # ueber die Karte weggereist
	if not laeuft: Sfx.play("daneben", -4); Game.level.merk_text("kabel"); return
	if _rest <= 0.0: _aus(); Sfx.play("bereit"); Fx.burst("konfetti", p.global_position + Vector3.UP, 1.6); Game.level.fertig(gruppe)
func _aus() -> void: laeuft = false; Game.hud.uhr(0.0); _k.loese(); create_tween().tween_property(_k, "position:y", 0.0, 0.4)
