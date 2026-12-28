class_name Kleider
## Was es in den Laeden gibt. Jede Welt ausser Miras Inseln fuehrt einen Hut und eine Bemalung.
## teile: [Modell, Knochen], gebaut in Nilos Koerpermassen. anstrich: sein Material -> neues Material
const WAREN := {
	"lakritzhut": {"welt": "suess", "art": "hut", "name": "Lakritz-Hütchen", "preis": 60, "teile": [["huetchen", "head"]],
		"dazu": "Echte Lakritze, von Hand gerollt.\nNicht dran knabbern. Tun alle.", "gekauft": "Steht dir. Sag ich nicht jedem.\nDoch, eigentlich schon."},
	"schoko": {"welt": "suess", "art": "farbe", "name": "Schoko-Bemalung", "preis": 100, "teile": [["schokoguss", "spine"]], "anstrich": {"n_coat": "z_milch", "n_tin2": "z_schoko", "n_cream": "z_sahne", "n_boot": "z_schoko"},
		"dazu": "Vollmilch, zweimal getaucht. Guss ist gratis.\nNur nicht in die Sonne stellen.", "gekauft": "Fünf Minuten nichts anfassen.\nDu hast schon was angefasst, oder?"},
}
static func von(w: String) -> Array: return WAREN.keys().filter(func(k: String) -> bool: return WAREN[k].welt == w)
