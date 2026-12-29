class_name Boxkiste
extends Grummel
## Schachtelteufel mit Boxhandschuh. Der Deckel federt jeden Sprung ab; wer den Handschuh mit der Klatschhand packt, zieht die Feder heraus. Stampfen hilft auch.
var _r := Vector3.FORWARD
var _traf := false
var _lose := false
func _init() -> void: model = "boxkiste"; tempo = 2.6; sieht = 9.0; rest_fx = "konfetti"; benommen = 1.6; roam = 3.0
func _ready() -> void: super(); add_to_group("greifbar"); set_meta("pound_r", 1.15); _m.scale = Vector3.ONE * 1.25
func griff() -> Vector3: return global_position + _r * 2.2 + Vector3.UP * 0.75 if _lose else global_position + Vector3.UP * 0.7
func art_griff() -> String: return "ziehen"
func greif_bereit() -> bool: return st != G.DEAD
func gegriffen(p: Nilo) -> void:
	if st == G.DEAD: return
	if _lose: Sfx.at("spring", global_position, 0, 0.0, 1.5); var d := p.global_position - global_position; d.y = 0; velocity = d.normalized() * 7.0 + Vector3.UP * 5.0; _die()
	else: hit("hand", p)
func _will(d: float, to: Vector3) -> bool: return d < 3.6 and absf(to.y) < 1.3 and _t > 0.25
func _los(to: Vector3) -> void: to.y = 0; _r = to.normalized(); _traf = false; _lose = false; _cur = ""; _play("hieb"); Sfx.at("ratchet", global_position, -4, 0.05, 1.4)
func _angriff(dt: float, to: Vector3, _d: float) -> Vector3:
	if _t < 0.24: to.y = 0; _r = to.normalized(); _face(to, dt * 1.4)
	elif _t < 0.66:
		if not _lose: _lose = true; Sfx.at("spring", global_position, 1, 0.05, 1.2)
		var p := Game.player; var q := p.global_position - global_position; var vorn := Vector2(q.x, q.z).dot(Vector2(_r.x, _r.z)); var quer := absf(q.x * _r.z - q.z * _r.x)
		if not _traf and vorn > 0.2 and vorn < 3.0 and quer < 0.62 and q.y < 1.25 and q.y > -0.6 and not p._dead: _traf = true; Sfx.at("hand_klatsch", p.global_position, 2, 0.0, 0.7); p.hurt(global_position, 12.0)
	elif _t < 2.0: _play("lose")                                    # haengt draussen: jetzt kann man ihn packen
	else: _lose = false; st = G.CHASE; _t = -0.6
	return Vector3.ZERO
func _tritt(p: Nilo) -> void:
	if p.st == Nilo.S.POUND: _die(); return
	p.bounce(5.0, "spring", "jump3"); _cur = ""; _play("idle"); create_tween().tween_property(_m, "scale", Vector3.ONE * 1.25, 0.4).from(Vector3(1.5, 0.8, 1.5)).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
func hit(kind: String, by: Node3D) -> void:
	if kind in ["funke", "kugel", "hand"]: _lose = false
	super(kind, by)
func _die() -> void:
	if st != G.DEAD: remove_from_group("greifbar"); Sfx.at("spring", global_position, 0, 0.05, 0.7)
	super()
