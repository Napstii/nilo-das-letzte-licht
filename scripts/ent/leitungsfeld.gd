class_name Leitungsfeld
extends Node3D
## Platine mit drehbaren Leitungen. Ein Stampfer dreht die Kachel um ein Viertel. Der Strom kommt links oben herein und muss rechts unten hinaus.
@export var gruppe := "strom"
@export var breite := 4
@export var plan := ""                 ## je Kachel ein Zeichen: g gerade, e Ecke, t T-Stueck
@export var dreh := ""                 ## Anfangsstellung 0..3
@export var ein := 0                   ## Zeile, in die der Strom von links kommt
@export var raus := 3                  ## Zeile, aus der er rechts hinausmuss
const MASS := 3.0
var _k: Array[Kachel] = []
var fertig := false
func _ready() -> void:
	for i in plan.length(): var q := Kachel.new(); q.feld = self; q.art = plan[i]; q.dreh = int(dreh[i]); q.position = ort(i); add_child(q); _k.append(q)
	if Game.has_light(Game.world, "wald1"): fertig = true
	fluss.call_deferred()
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
	var e: int = raus * breite + breite - 1; if fertig or not an.has(e) or not 0 in seiten(_k[e].art, _k[e].dreh): return
	fertig = true; Sfx.play("bereit"); Game.level.fertig(gruppe); Fx.burst("funken", _k[e].global_position + Vector3.UP, 2.0)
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
