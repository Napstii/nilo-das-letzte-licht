extends Node
## Soundpool und adaptive Musik.

var _s: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _i := 0
var _music: AudioStreamPlayer
var _sync := {}                 ## Lieder mit zweiter Ebene
var _cur := ""
var _layer := -60.0
var _layer_goal := -60.0
var _wach := 0.0
var _wach_goal := 0.0
var _coin_t := 0.0
var _coin_n := 0
var _loops: Dictionary = {}
var _letzte := {}
var _schief := 0.0
var _schief_soll := 0.0
var _eier := 0.0
const LEER := {"zirkus": 26.0, "cyber": 6.0, "traum": 5.0, "aqua": 6.0}      ## Lieder mit dritter Ebene, und wie viel leiser die zweite ohne sie ist

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for f in ResourceLoader.list_directory("res://assets/audio"):
		if f.ends_with(".ogg"): _s[f.get_basename()] = load("res://assets/audio/" + f)
	for i in 18:
		var p := AudioStreamPlayer.new(); add_child(p); _pool.append(p)
	for n: String in ["mus_world_a", "mus_world_b", "mus_suess_a", "mus_suess_b", "mus_title", "mus_memory", "mus_finale", "mus_boss", "mus_boss2", "mus_zirkus_a", "mus_zirkus_b", "mus_zirkus_c", "mus_cyber_a", "mus_cyber_b", "mus_cyber_c", "mus_traum_a", "mus_traum_b", "mus_traum_c", "mus_daunela", "mus_kopirr", "mus_spiel", "mus_aqua_a", "mus_aqua_b", "mus_aqua_c", "mus_oktavia", "mus_konzert", "mus_lichtinsel", "hover", "amb_sea", "amb_birds", "amb_unter"]:
		if _s.has(n): (_s[n] as AudioStreamOggVorbis).loop = true
	for n: String in ["world", "suess", "zirkus", "cyber", "traum", "aqua"]:
		var y := AudioStreamSynchronized.new(); var e: Array = ["a", "b", "c"].filter(func(k: String) -> bool: return _s.has("mus_%s_%s" % [n, k])); y.stream_count = e.size(); for i in e.size(): y.set_sync_stream(i, _s["mus_%s_%s" % [n, e[i]]])
		_sync[n] = y
	for a: Array in [["amb_sea", -13.0], ["amb_birds", -17.0], ["hover", -60.0], ["amb_unter", -60.0]]:
		var p := AudioStreamPlayer.new(); p.stream = _s[a[0]]; p.volume_db = a[1]; add_child(p); _loops[a[0]] = p
		if not a[0] in ["hover", "amb_unter"]: p.play()

## Oft gehoerte Geraeusche gibt es in mehreren Fassungen (name, name_2, name_3), nie zweimal dieselbe hintereinander
func _fassung(n: String) -> AudioStream:
	var k := 1; while _s.has("%s_%d" % [n, k + 1]): k += 1
	if k == 1: return _s[n]
	var w := randi() % k; if w == int(_letzte.get(n, -1)): w = (w + 1) % k
	_letzte[n] = w; return _s[n if w == 0 else "%s_%d" % [n, w + 1]]
func play(n: String, vol := 0.0, var_pitch := 0.06, pitch := 1.0) -> void:
	if not _s.has(n): push_warning("Sound fehlt: " + n); return
	var p := _pool[_i]; _i = (_i + 1) % _pool.size()
	p.stream = _fassung(n); p.volume_db = vol; p.pitch_scale = pitch * randf_range(1.0 - var_pitch, 1.0 + var_pitch); p.play()

func at(n: String, pos: Vector3, vol := 0.0, var_pitch := 0.06, pitch := 1.0) -> void:
	if Game.player == null: play(n, vol, var_pitch, pitch); return
	var d := pos.distance_to(Game.player.global_position)
	if d < 32.0: play(n, vol - maxf(0.0, d - 4.0) * 0.95, var_pitch, pitch)

## Knoepfe klingen in schneller Folge immer hoeher (D-Dur-Pentatonik, passend zur Musik).
func coin() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	_coin_n = mini(_coin_n + 1, 9) if now - _coin_t < 0.9 else 0
	_coin_t = now
	play("coin", -4.0, 0.0, pow(2.0, [0, 2, 4, 7, 9, 12, 14, 16, 19, 21][_coin_n] / 12.0) * 0.75)

## Rote Muenzen: dieselbe Leiter, eine eigene, dunklere Glocke dazu
func rot() -> void: coin(); play("bereit", -10.0, 0.0, pow(2.0, [0, 2, 4, 7, 9, 12, 14, 16, 19, 21][_coin_n] / 12.0) * 0.56)

func hover(on: bool) -> void:
	var p: AudioStreamPlayer = _loops["hover"]
	if on and not p.playing: p.volume_db = -9.0; p.play()
	elif not on and p.playing: p.stop()

func music(n: String, fade := 1.2) -> void:
	if n == _cur: return
	if n != "" and not _sync.has(n) and not _s.has("mus_" + n): push_warning("Musik fehlt: " + n); return
	_cur = n
	if _music:
		var old := _music; var t := create_tween(); t.tween_property(old, "volume_db", -50.0, fade); t.tween_callback(old.queue_free)
	_music = null
	if n == "": return
	_music = AudioStreamPlayer.new(); add_child(_music)
	_music.stream = _sync[n] if _sync.has(n) else _s["mus_" + n]
	_music.volume_db = -40.0; _music.play()
	create_tween().tween_property(_music, "volume_db", -7.0, fade)

## Zweite Musikebene (Marimba, Bass, Percussion) blendet ein, sobald sich Nilo bewegt.
func intensity(on: bool) -> void: _layer_goal = 0.0 if on else -34.0
func _process(dt: float) -> void:
	_layer = move_toward(_layer, _layer_goal, dt * (26.0 if _layer_goal > _layer else 9.0))
	for y: AudioStreamSynchronized in _sync.values(): y.set_sync_stream_volume(1, _layer)
	_wach = move_toward(_wach, _wach_goal, dt * 0.25)
	for n: String in LEER: if _sync[n].stream_count > 2: _sync[n].set_sync_stream_volume(2, linear_to_db(maxf(0.001, _wach))); _sync[n].set_sync_stream_volume(1, _layer - LEER[n] * (1.0 - _wach))
	_schief = move_toward(_schief, _schief_soll, dt * 0.4); _eier += dt
	if _music and _cur == "traum": _music.pitch_scale = 1.0 - _schief * (0.055 + 0.022 * sin(_eier * 1.7) + 0.012 * sin(_eier * 4.3))
## In der Albtraum-Ecke leiert die Spieluhr: 0 = gerade, 1 = ganz schief
func schief(k: float) -> void: _schief_soll = k
## Im Zirkus, auf der Bin-Bin-Insel und im Schlummerland kommen die Musiker erst nach und nach dazu: 0 = nur Spieluhr oder Chip, 1 = alle spielen
func wach(_lied: String, k: float) -> void: _wach_goal = k

## Unter Wasser klingt alles ein wenig dumpfer. Beim Eintauchen kurz sehr dumpf, dann so hell, dass man es lange hoeren mag
var _nass := false
var _filter: AudioEffectLowPassFilter
func tauchen(an: bool) -> void:
	if an == _nass: return
	_nass = an; if _filter == null: _filter = AudioEffectLowPassFilter.new(); _filter.resonance = 0.35; AudioServer.add_bus_effect(0, _filter)
	AudioServer.set_bus_effect_enabled(0, AudioServer.get_bus_effect_count(0) - 1, true); var t := create_tween().set_ignore_time_scale(true)
	if an: _filter.cutoff_hz = 700.0; t.tween_property(_filter, "cutoff_hz", 5200.0, 1.3).set_trans(Tween.TRANS_QUAD)
	_ufer(an)
	if not an: t.tween_property(_filter, "cutoff_hz", 20000.0, 0.25); t.tween_callback(func() -> void: AudioServer.set_bus_effect_enabled(0, AudioServer.get_bus_effect_count(0) - 1, _nass))
## Unter Wasser statt Moewen und Wellen das dumpfe Blubbern des Beckens
func _ufer(unten: bool) -> void:
	var t := create_tween().set_parallel().set_ignore_time_scale(true); var u: AudioStreamPlayer = _loops["amb_unter"]; if unten and not u.playing: u.volume_db = -40.0; u.play(randf() * 20.0)
	t.tween_property(u, "volume_db", -11.0 if unten else -60.0, 0.5 if unten else 0.3); for n: String in ["amb_sea", "amb_birds"]: t.tween_property(_loops[n], "volume_db", -60.0 if unten else {"amb_sea": -13.0, "amb_birds": -17.0}[n], 0.4)
	if not unten: t.chain().tween_callback(u.stop)
## Wo das Lied im Takt gerade ist, in Schlaegen (0 bis 4). -1, wenn es nicht laeuft oder die Tests schneller rechnen als die Uhr
func takt(n: String, spb: float) -> float:
	if _cur != n or _music == null or not _music.playing or Game.level == null or Game.level.fast: return -1.0
	return fposmod((_music.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()) / spb, 4.0)
## Oktavias Orgel geht die Luft aus: Das Lied sackt weg, laeuft aber im Takt weiter
func dumpf(an: bool) -> void:
	if _music and _cur == "oktavia": create_tween().tween_property(_music, "volume_db", -25.0 if an else -7.0, 0.5 if an else 0.25)
## Musik und Umgebung treten zurueck, wenn die Feder ablaeuft
func duck(on: bool) -> void:
	var t := create_tween().set_parallel().set_ignore_time_scale(true)
	if _music: t.tween_property(_music, "volume_db", -34.0 if on else -7.0, 0.9)
	if not _nass: for n: String in ["amb_sea", "amb_birds"]: t.tween_property(_loops[n], "volume_db", ({"amb_sea": -13.0, "amb_birds": -17.0}[n] as float) - (18.0 if on else 0.0), 0.9)
