class_name Laden
extends Node3D
## Kaufbude mit Verkaeufer. Wer sich auf die Matte stellt, darf anprobieren.
const MATTE := Vector3(0, 0, 3.1)
@export var bude := "kaufladen"
@export var form := 2
@export var wer := "Herr Süßholz"
@export var hut := "huetchen"
@export var hut_y := 1.13            ## so hoch sitzt der Hut im Modell
@export var topf := "farbtopf"
@export var theke := Vector3(0.75, 1.12, 0.55)
@export var platz := Vector3(-0.55, 0.34, -0.25)
@export var stoff := "z_rosa"
@export var matte_modell := "matte"
@export var staender := "hutstaender"
@export var puppe := false             ## was zur Bemalung gehoert, haengt an einer Schneiderpuppe
@export var lampe := Vector3(0, 2.45, -0.4)      ## hier haengt drinnen das Licht
@export var hell := 2.2
@export var sperre := AABB()          ## unsichtbar zu, damit niemand ueber den Tresen in den Laden springt
## Hier steht das Glas mit der Ersatzflamme, bis er sie gekauft hat
const GLAS := {"kaufladen": Vector3(-1.85, 0, 0.12), "kostuemwagen": Vector3(-1.66, 0, 0.14), "musikladen": Vector3(-2.3, 0, 0.10), "laden_traum": Vector3(-1.75, 0, 0.06), "uboot": Vector3(-2.6, 0, 0.02)}
var frei := true
var _glas: Node3D
var _flamme: Node3D
var _docht: OmniLight3D
var _tz := 0.0
var volk: Volk
var _an := 0.0
var _hut: Node3D

func _ready() -> void:
	add_child(Ent.glb(bude)); var m := Ent.glb(matte_modell); m.position = MATTE + Vector3.UP * 0.02; add_child(m)
	volk = Volk.new(); volk.form = form; volk.wer = wer; volk.rolle = "laden"; volk.position = platz; volk.scale = Vector3.ONE * 1.12; add_child(volk)
	_hut = Node3D.new(); _hut.position = theke; add_child(_hut); var h := Ent.glb(hut); h.scale = Vector3.ONE * 1.5; h.position.y = -hut_y * 1.5 + 0.21; _hut.add_child(h)
	var st := Ent.glb(staender); _hut.add_child(st)
	for m_: MeshInstance3D in st.find_children("*", "MeshInstance3D", true, false): for i in m_.mesh.get_surface_count(): if m_.mesh.surface_get_material(i).resource_path.get_file().begins_with("f_"): m_.set_surface_override_material(i, load("res://assets/materials/%s.tres" % stoff))
	if puppe: var pu := Ent.glb("schneiderpuppe"); pu.position = theke + Vector3(0.8, 0, 0.05); pu.rotation.y = 0.5; pu.scale = Vector3.ONE * 1.15; add_child(pu)
	if Game.world not in Game.herzen: _stell_glas()
	var li := OmniLight3D.new(); li.position = lampe; li.light_color = Color(1.0, 0.86, 0.66); li.light_energy = hell; li.omni_range = 4.6; li.omni_attenuation = 1.1; li.shadow_enabled = false; add_child(li)
	if sperre.size != Vector3.ZERO: var sk := StaticBody3D.new(); sk.collision_layer = 1; sk.add_to_group("glatt"); add_child(sk); Ent.box(sk, sperre.size, sperre.get_center())
	var t := Ent.glb(topf); t.position = theke + Vector3(0.8, 0, 0.05); t.rotation.y = 0.5; if puppe: t.scale = Vector3.ONE * 1.15
	add_child(t)
func _stell_glas() -> void:
	_glas = Node3D.new(); _glas.position = theke + (GLAS[bude] as Vector3); add_child(_glas); var g := Ent.glb("flammenglas"); g.scale = Vector3.ONE * 1.25; _glas.add_child(g); _flamme = g.find_child("flamme", true, false)
	_docht = OmniLight3D.new(); _docht.position.y = 0.2; _docht.light_color = Color(1.0, 0.62, 0.26); _docht.omni_range = 1.3; _docht.light_energy = 0.5; _docht.shadow_enabled = false; _glas.add_child(_docht)
## Verkauft: Das Glas hebt ab, fliegt im Bogen zu Nilo, und die Flamme springt auf ihn ueber
func gib_glas() -> void:
	if _glas == null: return
	var g := _glas; _glas = null; _flamme = null; _docht = null; var von := g.global_position; var p := Game.player; var t := g.create_tween()
	t.tween_method(func(k: float) -> void: var nach := p.global_position + Vector3.UP * 1.25; g.global_position = von.lerp(nach, k) + Vector3.UP * sin(k * PI) * 0.7; g.scale = Vector3.ONE * (1.0 - 0.55 * k * k); g.rotation.y = k * TAU, 0.0, 1.0, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_callback(func() -> void: Fx.burst("spark", g.global_position, 1.2); Fx.ring(g.global_position, 1.0, 0.4, Color(1.0, 0.62, 0.22, 0.9)); Sfx.play("bereit", -4); p.glow_k = 1.0; p._squash_v = 3.0; g.queue_free())
func matte() -> Vector3: return global_transform * MATTE
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	if _flamme:
		_tz += dt; var fl := sin(_tz * 9.0) * 0.5 + sin(_tz * 5.3 + 1.0) * 0.5; _flamme.scale = Vector3(1.0 - fl * 0.05, 1.0 + fl * 0.09, 1.0 - fl * 0.05); _docht.light_energy = 0.5 + fl * 0.08
	_hut.rotation.y += dt * 0.7; var d := p.global_position - matte(); var drauf := Vector2(d.x, d.z).length() < 0.95 and absf(d.y) < 0.8
	if not drauf and Vector2(d.x, d.z).length() > 1.5: frei = true
	_an = _an + dt if drauf and frei and Game.state == Game.State.PLAY and p.is_on_floor() and not p._dead and Vector2(p.velocity.x, p.velocity.z).length() < 3.0 else 0.0
	if _an > 0.22: _an = 0.0; frei = false; bedienen()
func bedienen() -> void:
	var p := Game.player; var r: Regie = Game.level.story; r.begin(); r._run = false; volk._ab(); p.stop_all(); var f := global_basis.z; f.y = 0; f = f.normalized(); var s := f.cross(Vector3.UP); var b := matte(); b.y = p.floor_point().y
	p.stage(b, atan2(f.x, f.z) + 0.25); p.act("idle"); p.funke.stage(b + s * 0.9 + Vector3.UP * 1.5, 4.0)
	# Nilo steht links im Bild, rechts bleibt Platz fuer den Zettel; hinter ihm die Bude
	var ziel := b - s * 0.62 + Vector3.UP * 0.92; Game.level.story.c.shot(b + f * 4.6 - s * 0.5 + Vector3.UP * 1.9, ziel, b + f * 3.3 - s * 0.35 + Vector3.UP * 1.30, ziel, 0.9, 40, {"ease": "out", "blur": 0.05, "fill": 0.4, "hand": 0.4})
	var n := Game.kleider.size(); var hz := Game.herzen.size(); Game.hud.laden.oeffne(self); await Game.hud.laden.zu; p.anziehen(Game.hut, Game.farbe); p.funke.release(); r.finish(0.7)
	if Game.herzen.size() > hz: Game.hud.note("Du hast jetzt %d Flammen statt %d." % [Game.hp_max(), Game.hp_max() - 1]); await get_tree().create_timer(5.0, false).timeout; if Game.state == Game.State.PLAY: Game.hud.note("")
	if Game.kleider.size() > n: Game.hud.note(Game.tx("Du kannst dich jederzeit umziehen.\nDer Kleiderschrank ist auf der Karte {map}." if Game.device == "pad" else "Du kannst dich jederzeit umziehen.\nDer Kleiderschrank ist auf der Karte.")); await get_tree().create_timer(6.0).timeout; if Game.state == Game.State.PLAY: Game.hud.note("")
