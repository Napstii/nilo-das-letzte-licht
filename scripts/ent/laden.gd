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
var frei := true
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
	var li := OmniLight3D.new(); li.position = lampe; li.light_color = Color(1.0, 0.86, 0.66); li.light_energy = hell; li.omni_range = 4.6; li.omni_attenuation = 1.1; li.shadow_enabled = false; add_child(li)
	if sperre.size != Vector3.ZERO: var sk := StaticBody3D.new(); sk.collision_layer = 1; sk.add_to_group("glatt"); add_child(sk); Ent.box(sk, sperre.size, sperre.get_center())
	var t := Ent.glb(topf); t.position = theke + Vector3(0.8, 0, 0.05); t.rotation.y = 0.5; if puppe: t.scale = Vector3.ONE * 1.15
	add_child(t)
func matte() -> Vector3: return global_transform * MATTE
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	_hut.rotation.y += dt * 0.7; var d := p.global_position - matte(); var drauf := Vector2(d.x, d.z).length() < 0.95 and absf(d.y) < 0.8
	if not drauf and Vector2(d.x, d.z).length() > 1.5: frei = true
	_an = _an + dt if drauf and frei and Game.state == Game.State.PLAY and p.is_on_floor() and not p._dead and Vector2(p.velocity.x, p.velocity.z).length() < 3.0 else 0.0
	if _an > 0.22: _an = 0.0; frei = false; bedienen()
func bedienen() -> void:
	var p := Game.player; var r: Regie = Game.level.story; r.begin(); r._run = false; volk._ab(); p.stop_all(); var f := global_basis.z; f.y = 0; f = f.normalized(); var s := f.cross(Vector3.UP); var b := matte(); b.y = p.floor_point().y
	p.stage(b, atan2(f.x, f.z) + 0.25); p.act("idle"); p.funke.stage(b + s * 0.9 + Vector3.UP * 1.5, 4.0)
	# Nilo steht links im Bild, rechts bleibt Platz fuer den Zettel; hinter ihm die Bude
	var ziel := b - s * 0.62 + Vector3.UP * 0.92; Game.level.story.c.shot(b + f * 4.6 - s * 0.5 + Vector3.UP * 1.9, ziel, b + f * 3.3 - s * 0.35 + Vector3.UP * 1.30, ziel, 0.9, 40, {"ease": "out", "blur": 0.05, "fill": 0.4, "hand": 0.4})
	var n := Game.kleider.size(); Game.hud.laden.oeffne(self); await Game.hud.laden.zu; p.anziehen(Game.hut, Game.farbe); p.funke.release(); r.finish(0.7)
	if Game.kleider.size() > n: Game.hud.note(Game.tx("Du kannst dich jederzeit umziehen.\nDer Kleiderschrank ist auf der Karte {map}." if Game.device == "pad" else "Du kannst dich jederzeit umziehen.\nDer Kleiderschrank ist auf der Karte.")); await get_tree().create_timer(6.0).timeout; if Game.state == Game.State.PLAY: Game.hud.note("")
