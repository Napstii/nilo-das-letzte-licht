class_name Heissroehren
extends Node3D
## Der offene Teil des Lampenbalkens: achtzehn Leuchtroehren liegen quer im Rahmen. Kalt traegt jede, heiss verbrennt man sich.
## Jede glimmt erst auf, dann brennt sie. Abschnitt 1 wechselt sich ab, 2 laeuft nach Osten davon, 3 kommt entgegen. Gestrauchelt wird ab der letzten Querstrebe.
const L := 29.4
const TEIL := 6
const OBEN := 3.44                        ## Oberkante einer Roehre ueber dem Nullpunkt
const STREBE := 1.66
const PLAN := [[3.4, 1.45], [3.4, 1.45], [3.8, 1.35]]      ## Umlauf, davon heiss (Sekunden)
const WARNT := 0.65
class Roehre:
	var n: Node3D; var g: MeshInstance3D; var x := 0.0; var teil := 0; var nr := 0; var k := 0.0; var stop: Standbild; var t := 0.0; var heiss := false
var _r: Array[Roehre] = []
var _t := 0.0
var _zu := false
var _ab := -1.5 * L                       ## hier geht es nach einem Sturz weiter
var _an := false
var _licht: OmniLight3D
func _ready() -> void:
	var sh := ShaderMaterial.new(); sh.shader = load("res://shaders/heissglas.gdshader")
	for s in 3:
		for i in TEIL:
			var q := Roehre.new(); q.teil = s; q.nr = i; q.x = (s - 1) * L - 12.25 + 4.9 * i; q.n = Ent.glb("roehre_heiss"); q.n.position = Vector3(q.x, OBEN - 0.72, 0); add_child(q.n); q.g = q.n.find_child("glas*", true, false); q.g.material_override = sh; q.stop = Standbild.an(q.n, Vector3.ZERO, 1.6); _r.append(q)
	_licht = OmniLight3D.new(); _licht.light_color = Color(1.0, 0.86, 0.62); _licht.omni_range = 9.0; _licht.light_energy = 0.0; _licht.shadow_enabled = false; add_child(_licht)
## 0 kalt, bis 0.35 glimmt (Warnung), 1 heiss
func stand(q: Roehre, t: float) -> float:
	var u: float = PLAN[q.teil][0]; var h: float = PLAN[q.teil][1]; var v := u * 0.5 * (q.nr % 2) if q.teil == 0 else (q.nr * 0.80 if q.teil == 1 else -q.nr * 0.74); var w := fposmod(t - v, u)
	if w < h: return 1.0
	return smoothstep(u - WARNT, u - 0.1, w) * 0.40 if w > u - WARNT else 0.0
func heiss(i: int, in_sek := 0.0) -> bool: return stand(_r[i], _r[i].t + in_sek) >= 1.0
func _physics_process(dt: float) -> void:
	_t += dt; var p := Game.player; if p == null: return
	var l := to_local(p.global_position); var nah := absf(l.x) < 1.5 * L + 12.0 and absf(l.z) < 12.0 and l.y > -6.0 and l.y < 14.0; var hell := 99.0
	for q in _r:
		if not q.stop.steht: q.t = _t
		var z := stand(q, q.t); var war := q.heiss; q.heiss = z >= 1.0; q.k = lerpf(q.k, z, 1.0 - exp(-dt * (16.0 if z > q.k else 7.0))); q.g.set_instance_shader_parameter("glut", q.k)
		if q.heiss and not war and nah and absf(q.x - l.x) < 12.0: Sfx.at("switch", q.n.global_position, -11, 0.05, 1.5)
		if q.heiss and absf(q.x - l.x) < hell: hell = absf(q.x - l.x); _licht.position = Vector3(q.x, OBEN + 1.2, clampf(l.z, -3.5, 3.5))
	_licht.light_energy = move_toward(_licht.light_energy, 1.6 if nah and hell < 9.0 else 0.0, dt * 8.0)
	if not nah or _zu or p._dead: _an = _an and nah; return
	if p.is_on_floor():
		if l.y < 2.3 and l.y > 1.2 and absf(l.z) < 5.6: _ab = roundf(l.x / L + 0.5) * L - 0.5 * L; _an = true
		if l.y > OBEN - 0.45 and l.y < OBEN + 0.3 and absf(l.x) < 1.5 * L - 0.5:
			_an = true
			for q in _r:
				if absf(q.x - l.x) < 0.85 and q.heiss and p.inv <= 0.0: _brennt(p, q); break
		elif absf(l.x) >= 1.5 * L: _ab = signf(l.x) * 1.5 * L; _an = true
	if _an and l.y < 0.4 and absf(l.z) < 5.5 and absf(l.x) < 1.5 * L: _faellt(p)
func _brennt(p: Nilo, q: Roehre) -> void:
	p.hurt(p.global_position + Vector3(0, -1, 0), 2.0); if p._dead: return
	Sfx.play("brennt", -3, 0.05); Fx.burst("dust", p.global_position, 0.7); Game.cam.shake(0.25); p.velocity = Vector3(p.velocity.x * 0.2, Nilo.v0(1.5), 0); Game.level.merk_text("roehre_heiss") if not Game.hat_tipp("aqua", "roehre") else null; Game.merk_tipp("aqua", "roehre")
## Durch den Rahmen gefallen: gleich wieder auf die letzte Strebe, sonst muesste er den ganzen Weg an den Angeln noch einmal hinauf
func _faellt(p: Nilo) -> void:
	_zu = true; Sfx.play("daneben", -5); await Game.hud.iris_out(0.25); if not is_inside_tree(): return
	if p._dead or Game.state != Game.State.PLAY: _zu = false; Game.hud.iris_in(0.25); return
	var rand := absf(_ab) >= 1.5 * L - 0.1; p.st = Nilo.S.NORMAL; p.teleport(to_global(Vector3(_ab + (signf(_ab) * 1.6 if rand else 0.0), (3.52 if rand else STREBE) + 0.05, 0)), PI / 2); p.inv = 1.0; Game.cam.snap(-PI / 2); Game.hud.iris_in(0.3); _zu = false
