class_name Glockenspiel
extends Node3D
## Glockenwand: Die Spieluhr spielt eine Melodie auf fuenf Glocken vor, mit dem Kugelspucker schiesst man sie nach. Drei Runden, jede laenger und schneller.
enum Z { WARTET, SPIELT, DRAN, PAUSE, FERTIG }
const ORT := [Vector3(-4.35, 7.0, 0), Vector3(0, 7.0, 0), Vector3(4.35, 7.0, 0), Vector3(-2.2, 14.0, 0), Vector3(2.2, 14.0, 0)]
const TON := [1.0, 1.122, 1.26, 1.498, 1.682]                        ## do re mi so la
const FARBE := [Color(0.35, 0.55, 1.0), Color(0.25, 0.95, 0.85), Color(1.0, 0.85, 0.30), Color(1.0, 0.60, 0.25), Color(1.0, 0.35, 0.30)]
const LIED := [[[2, 1, 0, 3], [0, 1, 2, 4], [3, 2, 4, 1], [2, 4, 3, 0]], [[0, 2, 3, 4, 3], [4, 3, 2, 0, 1], [3, 3, 4, 2, 0], [1, 2, 0, 4, 2]], [[2, 3, 4, 4, 1, 0], [0, 3, 2, 4, 1, 3], [4, 2, 0, 1, 3, 1], [3, 0, 4, 2, 2, 1]]]
const TAKT := [0.62, 0.50, 0.40]
@export var uhr := Vector3(0, 0, 13)            ## dort steht die Spieluhr
class Glocke extends Node3D:
	var nr := 0; var spiel: Glockenspiel; var v := 0.0; var a := 0.0; var l: OmniLight3D; var hell := 0.0
	func mitte() -> Vector3: return global_position + Vector3.DOWN * 1.0
	func radius() -> float: return 0.8
	func hit(art: String, _by: Node3D) -> void: spiel.getroffen(nr, art)
	func schlag(k := 1.0) -> void: v += 5.0 * k; hell = 1.0; Sfx.at("glocke", global_position, 2, 0.0, TON[nr]); Fx.ring(mitte(), 2.2, 0.5, FARBE[nr])
	func _process(dt: float) -> void: v += -a * 26.0 * dt; v *= exp(-dt * 1.1); a += v * dt; rotation.x = a * 0.5; hell = maxf(0.0, hell - dt * 1.7); l.light_energy = hell * 5.0
var z := Z.WARTET
var runde := 0
var _g: Array[Glocke] = []
var _folge: Array = []
var _n := 0
var _t := 0.0
var _an := 0.0
var _kasten: StaticBody3D
var _walze: Node3D
func _ready() -> void:
	for i in 5:
		var g := Glocke.new(); g.nr = i; g.spiel = self; g.position = ORT[i]; add_child(g); g.add_child(Ent.glb("glocke%d" % i)); g.add_to_group("hittable"); g.set_meta("dash_r", 1.6); g.l = OmniLight3D.new(); g.l.light_color = FARBE[i]; g.l.omni_range = 5.0; g.l.light_energy = 0.0; g.l.position = Vector3(0, -1.0, 1.4); g.add_child(g.l); _g.append(g)
	_kasten = StaticBody3D.new(); _kasten.position = uhr; _kasten.rotation.y = PI; add_child(_kasten); var m := Ent.glb("spieluhr_aqua"); _kasten.add_child(m); _walze = m.find_child("walze", true, false); Ent.box(_kasten, Vector3(2.3, 1.3, 1.5), Vector3(0, 0.65, 0))
	add_to_group("laeuft"); if Game.geloest("glocken"): z = Z.FERTIG
func laeuft() -> bool: return z in [Z.SPIELT, Z.DRAN, Z.PAUSE]
func _vorspiel() -> void: z = Z.SPIELT; _folge = (LIED[runde] as Array).pick_random(); _n = 0; _t = -0.9; Sfx.at("spieluhr", _kasten.global_position, -6)
func getroffen(nr: int, art: String) -> void:
	if art != "kugel":
		Sfx.at("glocke", _g[nr].global_position, -9, 0.0, 0.5); _g[nr].v += 1.2; if z == Z.DRAN: Game.level.merk_text("glocken_kugel")
	elif z != Z.DRAN: _g[nr].schlag(0.5)
	elif _folge[_n] == nr:
		_g[nr].schlag(); _n += 1; Game.hud.zaehler(_n, _folge.size()); _t = 0.0
		if _n >= _folge.size():
			z = Z.PAUSE; _t = 0.0; runde += 1; Sfx.play("richtig", -4)
			if runde >= LIED.size(): z = Z.FERTIG; _jubel(); Game.level.merk_text("glocken_fertig"); Game.level.fertig("glocken")
			else: Game.level.merk_text("glocken_weiter", LIED.size() - runde)
	else: _g[nr].schlag(0.6); Sfx.play("falsch", -4); z = Z.PAUSE; _t = 0.0; Game.level.merk_text("glocken_falsch")
func _jubel() -> void: for i: int in [0, 1, 2, 3, 4, 4, 3, 4]: _g[i].schlag(0.8); await get_tree().create_timer(0.16, false).timeout
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	var d := p.global_position.distance_to(_kasten.global_position); if d > 90.0: return
	if z == Z.SPIELT or z == Z.FERTIG and fmod(Time.get_ticks_msec() * 0.001, 9.0) < 2.0: _walze.rotation.x += dt * 1.6
	if Game.state != Game.State.PLAY: return
	if laeuft() and d > 42.0: z = Z.WARTET; runde = 0; _an = 0.0; Game.level.merk_text("glocken_weg"); return
	_t += dt
	match z:
		Z.WARTET: _an = _an + dt if d < 4.2 else 0.0; if _an > 0.5: runde = 0; Game.level.merk_text("glocken_los"); _vorspiel(); _t = -2.2
		Z.SPIELT:
			if _t >= TAKT[runde]:
				if _n >= _folge.size(): z = Z.DRAN; _n = 0; _t = 0.0; Game.level.merk_text("glocken_dran", _folge.size())
				else: _t = 0.0; _g[_folge[_n]].schlag(); _n += 1
		Z.PAUSE: if _t > 1.7: _vorspiel()
		Z.DRAN: if _t > 14.0: _vorspiel()                                  # lange nichts: er spielt es noch einmal vor
