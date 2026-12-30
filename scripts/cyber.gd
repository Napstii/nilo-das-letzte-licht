class_name Cyber
extends Welt
## Bin-Bin-Insel: eine Insel wie eine 1 und eine 0, dazwischen der Glitch-Ecksee, in der Null die Stadt Electri*CITY.

const FIREWALL := 10              ## so viele Lichter braucht der Serverturm
const NOETIG := 16

func _ready() -> void:
	lied = "cyber"; tagzeit = "cyber"; grund("cyber"); start_yaw = PI; _boat_y = 0.3; boat_at(Vector3(-86, 0.3, 101.0), -PI / 2); look.mood("cyber"); _bilder()
	set_quality(Game.quality); story = Regie.new(); add_child(story); story.setup(self)
	if fast: Game.state = Game.State.PLAY; Game.cam.make_current(); Game.hud.iris_in(0.1); Sfx.music(lied); return
	Game.hud.black(0.0, 0.0); Game.state = Game.State.PLAY; Game.cam.make_current()
func _process(dt: float) -> void: beat_time += dt; schaukeln(); if Game.state == Game.State.PLAY and player: Sfx.intensity(Vector2(player.velocity.x, player.velocity.z).length() > 2.5)
func im_see(p: Vector3) -> bool: return boden.art(p.x, p.z) == Boden.GLITCH
func tief(p: Vector3) -> float: return -99999.0 if p.y < -60.0 else (1.0 if im_see(p) else -2.6)
## Was auf den Bildschirmen laeuft, steht als Angabe am Haus: je Bildschirm [Feld, Takt, Anzahl]
func _bilder() -> void:
	for m: MeshInstance3D in find_children("schirm*", "MeshInstance3D", true, false):
		var q: Node = m.get_parent()
		while q != self and not q.has_meta("bilder"): q = q.get_parent()
		if q == self: continue
		var b: Array = q.get_meta("bilder"); var i := int(str(m.name).trim_prefix("schirm")); if i < b.size(): m.set_instance_shader_parameter("bild", float(b[i][0])); m.set_instance_shader_parameter("takt", float(b[i][1])); m.set_instance_shader_parameter("zahl", float(b[i][2]))
