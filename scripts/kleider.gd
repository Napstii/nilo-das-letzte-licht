class_name Kleider
## Was es in den Laeden gibt. Jede Welt ausser Miras Inseln fuehrt einen Hut und eine Bemalung.
## teile: [Modell, Knochen], gebaut in Nilos Koerpermassen. anstrich: sein Material -> neues Material
const WAREN := {
	"lakritzhut": {"welt": "suess", "wo": "bei Herrn Süßholz im Lebkuchendorf", "art": "hut", "name": "Lakritz-Hütchen", "preis": 60, "teile": [["huetchen", "head"]],
		"dazu": "Der Hut ist aus echter Lakritze,\ndie rolle ich selbst.", "gekauft": "Der steht dir wirklich gut!\nViel Spaß damit."},
	"schoko": {"welt": "suess", "wo": "bei Herrn Süßholz im Lebkuchendorf", "art": "farbe", "name": "Schoko-Bemalung", "preis": 100, "schau": "farbtopf", "teile": [["schokoguss", "spine"]], "anstrich": {"n_coat": "z_milch", "n_tin2": "z_schoko", "n_cream": "z_sahne", "n_boot": "z_schoko"},
		"dazu": "Damit bekommst du einen Überzug\naus Vollmilchschokolade.", "gekauft": "Schick siehst du aus!\nLass es noch kurz trocknen."},
	"clownshut": {"welt": "zirkus", "wo": "bei Frau Flicken auf dem Festplatz", "art": "hut", "name": "Clownshut mit Bommeln", "preis": 80, "teile": [["clownshut", "head"]], "wippt": true,
		"dazu": "Die Bommeln habe ich dreimal angenäht.\nDie halten auch, wenn du rennst.", "gekauft": "Lauf mal ein Stück, dann wackeln\nalle vier Bommeln!"},
	"clown": {"welt": "zirkus", "wo": "bei Frau Flicken auf dem Festplatz", "art": "farbe", "name": "Clown-Bemalung", "preis": 120, "schau": "clownkrause", "teile": [["clownkrause", "spine"]], "anstrich": {"n_coat": "c_gelb", "n_tin2": "c_rot", "n_cream": "c_weiss", "n_boot": "c_tuerkis"},
		"dazu": "Das Gelb ist noch vom Karussell übrig.\nDie Halskrause gibt es dazu.", "gekauft": "Jetzt siehst du aus wie einer von uns!\nDas musst du unbedingt Firlefanz zeigen."},
	"kopfhoerer": {"welt": "cyber", "wo": "bei Herrn Rausch in Electri*CITY", "art": "hut", "name": "Leuchtende Kopfhörer", "preis": 100, "teile": [["kopfhoerer", "head"]],
		"dazu": "Hör mal rein, da ist mein altes Lieblingslied drauf!\nUnd leuchten tun sie auch.", "gekauft": "Aber nicht zu laut machen, hörst du?\nSonst bekommst du nichts mehr mit."},
	"pixel": {"welt": "cyber", "wo": "bei Herrn Rausch in Electri*CITY", "art": "farbe", "name": "Pixel-Bemalung", "preis": 140, "schau": "pixelteile", "teile": [["pixelteile", "spine"]], "anstrich": {"n_coat": "y_tief", "n_tin2": "y_tuerkis", "n_cream": "y_weiss", "n_boot": "y_pink"},
		"dazu": "Jedes Kästchen ist einzeln aufgeklebt.\nFrag nicht, wie lange ich dafür gebraucht habe.", "gekauft": "Das Herz vorne war Jojos Idee.\nSteht dir richtig gut!"},
	"schlafmuetze": {"welt": "traum", "wo": "bei Oma Plumeau am Kissenufer", "art": "hut", "name": "Lange Schlafmütze", "preis": 110, "teile": [["schlafmuetze", "head"]],
		"dazu": "Die geht über beide Ohren, Schätzchen.\nDer Zipfel war mal ein Strumpf von mir.", "gekauft": "Ach, wie niedlich! Und nicht\nauf den Zipfel treten, ja?"},
	"flicken": {"welt": "traum", "wo": "bei Oma Plumeau am Kissenufer", "art": "farbe", "name": "Flickendecken-Bemalung", "preis": 160, "schau": "flickenmantel", "teile": [["flickenmantel", "spine"]], "anstrich": {"n_coat": "d_blau_cord", "n_tin2": "d_gelb_cord", "n_cream": "d_creme", "n_boot": "d_koralle_cord"},
		"dazu": "Siebenundzwanzig Flicken, alle von Hand genäht.\nAn einem bin ich eingenickt, der ist schief.", "gekauft": "Jetzt bist du schön warm eingepackt.\nKomm mal her, der Kragen sitzt noch nicht."},
	"taucherhelm": {"welt": "aqua", "wo": "bei Perla im Kiesgarten", "art": "hut", "name": "Alter Taucherhelm", "preis": 130, "teile": [["taucherhelm", "head"]],
		"dazu": "Echtes Kupfer, mein Lieber. Mein dritter Mann\nhat ihn dreißig Jahre lang getragen.", "gekauft": "Entzückend! Aber nicht dagegenklopfen,\ndas dröhnt furchtbar."},
	"schuppen": {"welt": "aqua", "wo": "bei Perla im Kiesgarten", "art": "farbe", "name": "Fischschuppen-Bemalung", "preis": 180, "schau": "schuppenkleid", "teile": [["schuppenkleid", "spine"]], "anstrich": {"n_coat": "schuppe1", "n_tin2": "a_koralle", "n_cream": "a_perle", "n_boot": "schuppe0"},
		"dazu": "Fünfundsiebzig Schuppen, jede einzeln poliert.\nSo etwas trägt man zu einem Konzert!", "gekauft": "Dreh dich mal. Herrlich, wie das schimmert!\nDie Sardinen werden platzen vor Neid."},
}
## Teile an ein Nilo-Modell haengen und umlackieren; gibt die neuen Teile zurueck, alt wird abgenommen
static func anlegen(model: Node3D, h: String, f: String, alt: Array[Node3D]) -> Array[Node3D]:
	for n in alt: n.get_parent().remove_child(n); n.queue_free()
	var neu: Array[Node3D] = []; var sk := model.find_child("Skeleton3D", true, false) as Skeleton3D; var teile: Array = []; var anstrich: Dictionary = {}
	if WAREN.has(h): teile += WAREN[h].teile
	if WAREN.has(f): teile += WAREN[f].teile; anstrich = WAREN[f].anstrich
	for n: Node in model.find_children("*", "MeshInstance3D", true, false):
		var q := n as MeshInstance3D; if q.mesh == null: continue
		for i in q.mesh.get_surface_count():
			var m := q.mesh.surface_get_material(i); if m == null: continue
			var name_ := m.resource_path.get_file().get_basename()
			if name_.begins_with("n_") and name_ != "n_glow": q.set_surface_override_material(i, load("res://assets/materials/%s.tres" % anstrich[name_]) if anstrich.has(name_) else null)
	for t: Array in teile:                                            # Teile sind in Koerpermassen gebaut und haengen fest am Knochen
		var b := BoneAttachment3D.new(); b.bone_name = t[1]; sk.add_child(b); var m := Ent.glb(t[0]); if t[0] == "clownshut": m.set_script(preload("res://scripts/bommel_wippe.gd"))
		if t[0] == "schlafmuetze": m.set_script(preload("res://scripts/zipfel.gd"))
		b.add_child(m); m.transform = sk.get_bone_global_rest(sk.find_bone(t[1])).affine_inverse(); neu.append(b)
	return neu
## Modell fuer das Bildchen im Schrank
static func schau(id: String) -> String: return WAREN[id].get("schau", WAREN[id].teile[0][0])
static func alle(art: String) -> Array: return WAREN.keys().filter(func(k: String) -> bool: return WAREN[k].art == art)
static func von(w: String) -> Array: return WAREN.keys().filter(func(k: String) -> bool: return WAREN[k].welt == w)
