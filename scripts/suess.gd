class_name Suess
extends Welt
## Das Suesse Paradies: Stimmung, Aufgaben, Gespraeche.

const PREIS := 50
var halme: Halme
var _zimt_an := false

func _ready() -> void:
	lied = "suess"; tagzeit = "suess"; grund("suess"); start_yaw = PI; look.mood("suess"); _boat_y = -0.12; boat_at(Vector3(8.6, -0.12, 108.4), -PI / 2)
	halme = Halme.new(); halme.boden = boden; var ld := get_node_or_null("Laden") as Laden
	if ld: halme.kahl = [Vector3(ld.global_position.x, 2.3, ld.global_position.z), Vector3(ld.matte().x, 1.35, ld.matte().z)]
	halme.mesh = _first_mesh(Ent.glb("tuft")); var gm := ShaderMaterial.new(); gm.shader = load("res://shaders/grass.gdshader"); gm.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); gm.set_shader_parameter("root", Color(0.10, 0.27, 0.17)); gm.set_shader_parameter("tip_a", Color(0.42, 0.72, 0.42)); gm.set_shader_parameter("tip_b", Color(0.80, 0.86, 0.60)); halme.mat = gm; add_child(halme)
	set_quality(Game.quality); story = StorySuess.new(); add_child(story); story.setup(self); ($Beisser as Grossbeisser).beaten.connect(_geschafft); ($Kasse as Schalter).gedrueckt.connect(_kauf)
	if fast: Game.state = Game.State.PLAY; Game.cam.make_current(); Game.hud.iris_in(0.1); Sfx.music(lied); return
	Game.hud.black(1.0, 0.0); await get_tree().process_frame
	if Game.entry == "reise" and not Game.flags.has("suess_da"): story.ankunft()
	elif Game.entry == "test": Game.hud.black(0.0, 0.0); Game.state = Game.State.PLAY; Game.cam.make_current()
	else:
		story.landen("suess", "suess"); if not Game.n0l1: story.n0l1_hinweis()
func set_quality(q: int) -> void:
	super(q); if halme == null: return
	var p := Look.plus(); halme.dichte = ([4.0, 8.0, 13.0, 16.0] if p else [1.5, 3.0, 5.0, 5.0])[q]; halme.weit = ([28.0, 38.0, 50.0, 60.0] if p else [16.0, 22.0, 28.0, 28.0])[q]; halme.neu()
func _process(dt: float) -> void:
	beat_time += dt; schaukeln(); if Game.state == Game.State.PLAY and player: Sfx.intensity(Vector2(player.velocity.x, player.velocity.z).length() > 2.5)
## Im Fluss spritzt Schokolade, draussen Erdbeermilch
func nass(p: Vector3) -> String: return "schoko" if Vector2(p.x, p.z).distance_to(Vector2(p.x, -10.0 + p.x * 0.05)) < 16.0 and absf(p.x) < 72.0 else "milch"

# ---------------------------------------------------------------- Aufgaben
func zeitlauf(gruppe: String, zeit: float) -> void:
	Game.hud.uhr(zeit); var n := get_tree().get_nodes_in_group("z_" + gruppe); for i in n.size(): (n[i] as Zeitkeks).an(zeit, 0.15 + i * 0.12)
func _kauf() -> void:
	var s := $Kasse as Schalter
	if Game.has_light(welt, "dorf2") or _zimt_an: ($Zimt as Volk).sag("Mehr als eine hab ich nicht. Wer hat schon zwei?"); return
	if Game.pay(PREIS): _zimt_an = true; Sfx.play("coin", 0, 0.0, 0.6); ($Zimt as Volk).sag("Stimmt genau. Tüte kostet extra. War ein Witz."); ($Zimt as Volk).jubel(); await get_tree().create_timer(1.4).timeout; fertig("zimt")
	else: ($Zimt as Volk).sag("Das sind %d Knöpfe zu wenig. Ich kann zählen, weißt du." % (PREIS - Game.buttons)); await get_tree().create_timer(0.8).timeout; s.an = false; create_tween().tween_property(s._s, "position:y", 0.0, 0.3).set_trans(Tween.TRANS_BACK)
func _geschafft() -> void:
	if fast: fertig("beisser_gross"); ($Beisser as Grossbeisser).zahm(); Sfx.music(lied)
	else: story.boss_down($Beisser)

# ---------------------------------------------------------------- Gespraeche
func _hat(id: String) -> bool: return Game.has_light(welt, id)
func rede(v: Volk) -> String:
	match v.rolle:
		"kruemel":
			var n := Game.light_count(welt)
			if not Game.n0l1: return "Da vorn am Weg liegt eine Maschine. Hat heute Morgen noch gequalmt.\nIch war das nicht."
			if n == 0: return "Suchst du die Glühdinger? Eins liegt da rechts, auf den Keksen.\nIch darf da nicht hoch. Wegen Brösel."
			if n < Lichter.HEIMWEG: return "%s hast du schon! Oma sagt, mit zehn kommt man über den Winter.\nOma sagt das aber über alles." % ("Eins" if n == 1 else str(n))
			return "%d Stück! Euer Leuchtturm muss ja brennen wie Weihnachten." % n
		"laden":
			if Kleider.von(welt).all(func(k: String) -> bool: return k in Game.kleider): return "Mehr hab ich nicht. Der nächste Hut dauert noch,\nder muss erst ziehen."
			return "Süßholz mein Name. Hüte und Güsse.\nStell dich auf die Matte, Kleiner. Gucken kostet nichts."
		"zimt": return "Die Birne? Hat mir das Dach eingeschlagen. Neues Dach kostet %d Knöpfe.\nStampf auf den roten Bonbon, wenn du sie haben willst." % PREIS if not _hat("dorf2") else "Das Dach ist wieder dicht. Jetzt tropft es bei Muskat."
		"opa": return "Verstecken spielen, haben sie gesagt. Das war Dienstag.\nDrei Enkel sind es. Glaub ich. Findest du sie?" if not _hat("dorf3") else "Alle drei wieder da. Jetzt ist es laut. War auch schön, vorher."
		"anis":
			if _hat("wald2"): return "Der Kuchen ist im Ofen. Frag nicht, aus wem."
			var m := 5 - int(_zahl.get("kirschen", 0)); return "Fünf Kirschen fehlen mir noch, und keine traut sich in den Wald.\nHat hier einer rotes Obst gesehen?" if m == 5 else "Noch %d, dann reicht es für einen Boden." % m
		"nelke": return "Die Flasche geht nicht mehr zu. Seit Sonntag.\nWenn du drüberspringst, bist du schneller oben als mir lieb ist." if not _hat("gelee3") else "Oben war eine Birne? Und ich hab gedacht, da oben ist nur Himmel."
		"muskat": return "Die Waffeln drehen sich von allein. Ich steh hier nur noch,\nweil mir keiner gesagt hat, dass ich gehen kann." if not _hat("werk1") else "Du warst oben? Dreht es sich da auch?"
		"ingwer": return "Der Berg ist noch warm. Wer in den Kakao fällt, kommt schneller\nwieder raus, als er reingefallen ist." if not _hat("berg1") else "Jetzt riechst du nach Kakao. Das geht nicht mehr weg."
		"kardamom": return "Da oben sitzt er. Schnappt nach allem, seit Wochen.\nFrüher hat er allen den Kandis klein gebissen. Irgendwas hat er." if not _hat("torte2") and "kugeln" in Game.aufsaetze else "Da oben sitzt er und schnappt nach allem.\nNur Kaugummi hasst er. Den kriegt er nicht mehr aus den Augen." if not _hat("torte2") else "Er beißt wieder Kandis! Ich hab ihm gleich drei Säcke gebracht."
	return v.text
