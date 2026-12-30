class_name Suess
extends Welt
## Das Suesse Paradies: Stimmung, Aufgaben, Gespraeche.

const PREIS := 50
var halme: Halme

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

func nach_licht(n: int) -> void:
	if n != Lichter.noetig(welt) or Game.flags.has("zehn"): return
	await get_tree().create_timer(0.9).timeout; Sfx.play("checkpoint", -3); Game.hint.emit("Zehn Lichter! Das reicht für den Leuchtturm.\nDu kannst jetzt mit dem Boot nach Hause fahren\noder noch weitersuchen."); await get_tree().create_timer(7.0).timeout; if Game.hud._note_raw.begins_with("Zehn Lichter"): Game.hud.note("")

# ---------------------------------------------------------------- Aufgaben
func zeitlauf(gruppe: String, zeit: float) -> void:
	Game.hud.uhr(zeit); var n := get_tree().get_nodes_in_group("z_" + gruppe); for i in n.size(): (n[i] as Zeitkeks).an(zeit, 0.15 + i * 0.12)
func _kauf() -> void:
	var s := $Kasse as Schalter
	if _hat("dorf2"): ($Zimt as Volk).sag("Das war leider meine einzige Birne.\nMehr habe ich nicht."); return
	if Game.pay(PREIS): Game.merke(welt, "dorf2"); Sfx.play("coin", 0, 0.0, 0.6); ($Zimt as Volk).sag("Vielen Dank! Hier ist deine Birne."); ($Zimt as Volk).jubel(); await get_tree().create_timer(1.4).timeout; fertig("zimt")
	else: ($Zimt as Volk).sag("Dir fehlt noch ein Knopf.\nKomm wieder, wenn du genug hast." if PREIS - Game.buttons == 1 else "Dir fehlen noch %d Knöpfe.\nKomm wieder, wenn du genug hast." % (PREIS - Game.buttons)); await get_tree().create_timer(0.8).timeout; s.an = false; create_tween().tween_property(s._s, "position:y", 0.0, 0.3).set_trans(Tween.TRANS_BACK)
func _geschafft() -> void:
	if fast: fertig("beisser_gross"); ($Beisser as Grossbeisser).zahm(); Sfx.music(lied)
	else: story.boss_down($Beisser)

# ---------------------------------------------------------------- Gespraeche
## Aufgabe erledigt; das Licht darf noch daliegen
func _hat(id: String) -> bool: return Game.erledigt(welt, id)
func rede(v: Volk) -> String:
	match v.rolle:
		"kruemel":
			var n := Game.light_count(welt)
			if not Game.n0l1: return "Hast du die Maschine da vorne am Weg gesehen?\nIch glaube, die ist kaputt."
			if n == 0: return "Da rechts auf den großen Keksen liegt eine Glühbirne!\nIch komme da leider nicht hoch."
			if n < Lichter.noetig(welt): return "Du hast schon %s gefunden? Das ist ja super!\nAuf der Insel liegen bestimmt noch mehr." % ("eine" if n == 1 else str(n))
			return "Wow, du hast schon %d Stück!\nDa wird euer Leuchtturm ja richtig hell." % n
		"laden":
			if Kleider.von(welt).all(func(k: String) -> bool: return k in Game.kleider): return "Im Moment habe ich leider nichts Neues.\nSchau doch später noch mal vorbei."
			return "Guten Tag! Ich bin Herr Süßholz und verkaufe Hüte und Farben.\nStell dich auf die Matte, wenn du etwas anprobieren möchtest."
		"zimt": return "Die Birne ist mir durchs Dach gefallen!\nFür %d Knöpfe gebe ich sie dir, dann kann ich es reparieren.\nStampf einfach auf den roten Bonbon." % PREIS if not _hat("dorf2") else "Danke noch mal für die Knöpfe!\nMein Dach ist schon repariert."
		"opa":
			var k := offen("kinder"); if not _hat("dorf3") and k < 3: return "Da ist ja schon jemand! Vielen Dank.\nJetzt %s." % ("fehlt nur noch eins" if k == 1 else "fehlen noch %s" % wort(k))
			return "Ich spiele mit meinen drei Enkeln Verstecken,\naber ich finde sie einfach nicht.\nKannst du mir beim Suchen helfen?" if not _hat("dorf3") else "Danke, dass du die Kinder gefunden hast!\nIch habe mir schon Sorgen gemacht."
		"anis":
			if _hat("wald2"): return "Danke für die Kirschen!\nDer Kuchen ist schon im Ofen."
			var m := offen("kirschen"); return "Ich möchte einen Kirschkuchen backen,\naber mir fehlen fünf Kirschen.\nIm Wald liegen welche. Bringst du sie mir?" if m == 5 else "Danke! Jetzt brauche ich nur noch %s." % ("eine Kirsche" if m == 1 else "%d Kirschen" % m)
		"nelke": return "Ich kriege die Brauseflasche nicht mehr zu!\nAber wenn du in den Strahl springst,\nträgt er dich ganz weit nach oben." if not _hat("gelee3") else "Da oben war eine Glühbirne?\nDie habe ich von hier unten gar nicht gesehen!"
		"muskat": return "Willkommen im Waffelwerk!\nOben über den Waffeln hängt eine Glühbirne.\nAber pass auf, die Waffeln drehen sich ziemlich schnell." if not _hat("werk1") else "Du hast es bis nach oben geschafft? Respekt!\nMir wird da immer schwindelig."
		"ingwer": return "Vorsicht, der Kakao oben im Krater ist richtig heiß!\nUnd bleib nicht zu lange auf den Keksen stehen,\ndie gehen unter." if not _hat("berg1") else "Du warst wirklich oben im Krater?\nDas würde ich mich nie trauen!"
		"kardamom": return "Der Beißer ist mein Freund, aber seit ein paar Wochen\nschnappt er nach jedem.\nIch glaube, ihm tut etwas weh. Kannst du mal nach ihm sehen?" if not _hat("torte2") and "kugeln" in Game.aufsaetze else "Da oben sitzt der Beißer, und der schnappt gerade nach jedem!\nGeh lieber nicht ohne Kaugummi hoch. Damit kannst du dich wehren." if not _hat("torte2") else "Dem Beißer geht es endlich wieder gut!\nVielen, vielen Dank!"
	return v.text
