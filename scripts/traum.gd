class_name Traum
extends Welt
## Schlummerland: Decken und Matratzen auf Wolken. Miras Birnen leuchten ueberall, deshalb kann keiner mehr schlafen.
const NOETIG := 20
const TOR := 14                   ## so viele Lichter braucht der Weg zum Himmelbett

func _ready() -> void:
	lied = "traum"; tagzeit = "traum"; grund("traum"); start_yaw = PI; _boat_y = 4.6; ballons(true); stand(Game.light_count(welt), 0.0)
	story = StoryTraum.new(); add_child(story); story.setup(self)
	set_quality(Game.quality); Game.state = Game.State.PLAY; Game.cam.make_current(); Game.hud.iris_in(0.1)
func _process(dt: float) -> void: beat_time += dt; schaukeln(); if Game.state == Game.State.PLAY and player: Sfx.intensity(Vector2(player.velocity.x, player.velocity.z).length() > 2.5)

# ---------------------------------------------------------------- Es wird Abend
var abend := 0.0
## 0 = viel zu hell, 1 = Abendrot, 2 = Nacht. Jedes Licht macht es ein Stueck dunkler; Nacht wird es erst, wenn die Koenigin schlaeft
func abend_soll(n: int) -> float: return 2.0 if Game.flags.has("traum_fest") else clampf(n / float(NOETIG), 0.0, 1.0)
func stand(n: int, sek: float) -> void: abend_an(abend_soll(n), sek)
func abend_an(z: float, sek: float) -> void:
	if sek <= 0.0: _abend(z)
	else: create_tween().tween_method(_abend, abend, z, sek).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
func _abend(v: float) -> void:
	abend = v; RenderingServer.global_shader_parameter_set("abend", v); if v <= 1.0: look.misch("traum", "traum_abend", v)
	else: look.misch("traum_abend", "traum_nacht", v - 1.0)

func tief(p: Vector3) -> float: return -99999.0 if p.y < -60.0 else 0.0
func nass(_p: Vector3) -> String: return "wolke"
func spiegel(_p: Vector3) -> float: return 1.0
func licht_gefunden(b: Licht, mesh: Node3D) -> void: super(b, mesh); stand(Game.light_count(welt), 0.0 if fast else 3.0)

# ---------------------------------------------------------------- Hinweise
func _merk(t: String, sek := 3.5) -> void:
	if t == "": return
	Game.hint.emit(t); await get_tree().create_timer(sek, false).timeout; if Game.hud._note_raw == t: Game.hint.emit("")
func merk_text(was: String, a := 0, _b := 0) -> void:
	match was:
		"schlacht_los": _merk("Lauf über ein Kissen, dann hebst du es auf.\nMit {throw} wirfst du es. Die roten Ringe zeigen dir,\nwo gleich eins von denen landet." if a == 0 else "Jetzt werfen fünf auf einmal!\nDu darfst nur viermal getroffen werden.", 6.0)
		"schlacht_treffer": _merk("Getroffen! %s" % ("Noch einmal, dann bist du raus." if a == 1 else "Das darf dir noch %s Mal passieren." % wort(a)), 2.5)
		"schlacht_aus": _merk("Du bist raus! Stampf auf den Knopf,\ndann fängt eine neue Runde an.", 4.5)
		"schlacht_sieg": _merk("Gewonnen! Die schlafen jetzt erst mal." if a == 0 else "Alle fünf liegen flach! Das hat hier\nnoch nie jemand geschafft.", 4.5)
