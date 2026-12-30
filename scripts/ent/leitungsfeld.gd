class_name Leitungsfeld
extends Node3D
## Platine mit drehbaren Leitungen. Ein Stampfer dreht die Kachel um ein Viertel. Der Strom kommt links oben herein und muss rechts unten hinaus.
@export var gruppe := "strom"
@export var breite := 4
@export var plan := ""                 ## je Kachel ein Zeichen: g gerade, e Ecke, t T-Stueck
@export var dreh := ""                 ## Anfangsstellung 0..3
@export var ein := 0                   ## Zeile, in die der Strom von links kommt
@export var raus := 3                  ## Zeile, aus der er rechts hinausmuss
@export var akku := Vector3(-7.6, 0, 0)  ## hier steht der Akku, vom Feld aus gesehen
@export var lampe := Vector3(7.6, 0, 9)  ## und hier die Lampe, die am Ende angeht
const MASS := 3.0
var _draht: Array[Strahl] = []
var _lampe: MeshInstance3D
var _schein: OmniLight3D
var _k: Array[Kachel] = []
var fertig := false
func _ready() -> void:
	fertig = Game.geloest(gruppe); var loes := loesung() if fertig else {}
	for i in plan.length(): var q := Kachel.new(); q.feld = self; q.art = plan[i]; q.dreh = int(loes.get(i, int(dreh[i]))); q.position = ort(i); add_child(q); _k.append(q)
	var l := Ent.glb("grosse_lampe"); l.position = lampe; add_child(l); _lampe = l.get_node("lampen"); _lampe.set_instance_shader_parameter("an", 0.0); var lk := StaticBody3D.new(); lk.add_to_group("glatt"); l.add_child(lk); Ent.box(lk, Vector3(1.4, 2.6, 1.4), Vector3(0, 1.3, 0))
	_schein = OmniLight3D.new(); _schein.light_color = Color(1.0, 0.80, 0.46); _schein.omni_range = 13.0; _schein.light_energy = 0.0; _schein.visible = false; _schein.position = lampe + Vector3(0, 3.4, 0); add_child(_schein)
	_kabel([akku + Vector3(0.7, 0.16, 0), ort(ein * breite) + Vector3(-1.5, 0.16, 0)]); _kabel([ort(raus * breite + breite - 1) + Vector3(1.5, 0.16, 0), Vector3(lampe.x - 0.7, lampe.y + 0.16, lampe.z)])
	fluss.call_deferred()
func _kabel(p: Array) -> void: var s := Strahl.neu(p[0], p[1], 0.10, "gruen"); add_child(s); _draht.append(s)
func _leuchten(ruck: bool) -> void:
	_lampe.set_instance_shader_parameter("an", 1.0); _draht[1].set_instance_shader_parameter("an", 1.0); _schein.visible = true; if not ruck: _schein.light_energy = 3.0; return
	create_tween().tween_property(_schein, "light_energy", 3.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Sfx.at("light_on", _lampe.global_position, 3); Fx.burst("glow", _lampe.global_position + Vector3.UP * 2.0, 2.0)
## Kachel -> Stellung fuer einen Weg vom Akku bis zur Lampe
func loesung() -> Dictionary: return _such(ein * breite, 2, {})
func _such(i: int, her: int, da: Dictionary) -> Dictionary:
	if da.has(i): return {}
	for d in 4:
		var s := seiten(plan[i], d); if not her in s: continue
		for r: int in s:
			if r == her: continue
			var weg := da.duplicate(); weg[i] = d; if r == 0 and i == raus * breite + breite - 1: return weg
			var x: int = i % breite + [1, 0, -1, 0][r]; var z: int = i / breite + [0, -1, 0, 1][r]; if x < 0 or z < 0 or x >= breite or z * breite + x >= plan.length(): continue
			var e := _such(z * breite + x, (r + 2) % 4, weg); if not e.is_empty(): return e
	return {}
func ort(i: int) -> Vector3: return Vector3((i % breite - (breite - 1) * 0.5) * MASS, 0, (i / breite) * MASS)
## Offene Seiten: 0 = rechts, 1 = oben (-z), 2 = links, 3 = unten (+z)
static func seiten(art: String, d: int) -> Array: return ({"g": [1, 3], "e": [3, 0], "t": [0, 2, 3]}[art] as Array).map(func(s: int) -> int: return (s + d) % 4)
func fluss() -> void:
	var an := {}; var los: Array = [ein * breite]; var n := _k.size(); if not 2 in seiten(_k[los[0]].art, _k[los[0]].dreh): los = []
	while not los.is_empty():
		var i: int = los.pop_back(); if an.has(i): continue
		an[i] = true
		for s: int in seiten(_k[i].art, _k[i].dreh):
			var x: int = i % breite + [1, 0, -1, 0][s]; var z: int = i / breite + [0, -1, 0, 1][s]; if x < 0 or z < 0 or x >= breite or z * breite + x >= n: continue
			var j: int = z * breite + x; if (s + 2) % 4 in seiten(_k[j].art, _k[j].dreh): los.append(j)
	for i in n: _k[i].strom(an.has(i))
	_draht[0].set_instance_shader_parameter("an", 1.0); if fertig: _leuchten(false); return
	_draht[1].set_instance_shader_parameter("an", 0.05); var e: int = raus * breite + breite - 1; if not an.has(e) or not 0 in seiten(_k[e].art, _k[e].dreh): return
	fertig = true; Sfx.play("bereit"); _leuchten(true); Game.level.fertig(gruppe); Fx.burst("funken", _k[e].global_position + Vector3.UP, 2.0)
class Kachel extends StaticBody3D:
	var feld: Leitungsfeld
	var art := "g"
	var dreh := 0
	var _m: Node3D
	var _b: MeshInstance3D
	var _an := -1
	var _w := 0.0
	func _ready() -> void: collision_layer = 1 | 4; _m = Ent.glb("leitung_" + {"g": "gerade", "e": "ecke", "t": "tee"}[art]); add_child(_m); _b = _m.get_node("bahn"); Ent.box(self, Vector3(2.9, 0.4, 2.9), Vector3(0, 0.2, 0)); add_to_group("hittable"); set_meta("pound_r", 1.62); set_meta("dash_r", 0.0); set_meta("kein_ziel", true); _w = dreh * PI / 2; _m.rotation.y = _w
	func strom(an: bool) -> void:
		if int(an) == _an: return
		_an = int(an); _b.set_instance_shader_parameter("an", 1.0 if an else 0.06); if an and Game.state == Game.State.PLAY: Fx.burst("funken", global_position + Vector3.UP * 0.5, 0.7)
	func hit(kind: String, _by: Node3D) -> void:
		if kind != "pound" or feld.fertig: return
		dreh = (dreh + 1) % 4; _w += PI / 2; create_tween().tween_property(_m, "rotation:y", _w, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Sfx.at("ratchet", global_position, 0, 0.05); Sfx.at("switch", global_position, -6); feld.fluss()
