// Freie Sicht: Was zwischen Kamera und Nilo steht, loest sich im Raster auf. freisicht.w: 1 = im Spiel, 0.95 = in einer Filmszene, 0 = aus. Schatten bleiben ganz
// Die Namen hier sind absichtlich lang: Heisst eine Hilfsgroesse wie ein uniform des Shaders, der diese Datei einbindet, nimmt Godot still das uniform
global uniform vec4 freisicht;
global uniform vec3 player_pos;
bool fs_raster(float fs_k, vec2 fs_bild) { return fs_k * 0.88 * freisicht.w > fract(52.9829189 * fract(dot(floor(fs_bild), vec2(0.06711056, 0.00583715)))) + 0.001; }
// Boden unter der Sichtlinie zaehlt als weiter weg, sonst bekommt jede Matratze vor der Kamera ein Loch
float fs_weite(vec3 fs_v) { float fs_l = length(fs_v); return fs_l * (1.0 + 1.6 * clamp(-fs_v.y / max(fs_l, 0.01), 0.0, 1.0)); }
bool im_weg(vec3 fs_ort, vec2 fs_bild, vec3 fs_linse) {
	if (freisicht.w < 0.01 || distance(fs_linse, freisicht.xyz) > 1.5) return false;          // nur fuers Bild selbst, nicht fuer Schatten und Spiegelungen
	vec3 fs_ab = fs_ort - freisicht.xyz, fs_hin = player_pos + vec3(0.0, 0.9, 0.0) - freisicht.xyz; float fs_lang = max(length(fs_hin), 0.01); vec3 fs_r = fs_hin / fs_lang; float fs_t = dot(fs_ab, fs_r); float fs_q = fs_weite(fs_ab - fs_r * fs_t);
	float fs_k = (1.0 - smoothstep(0.9, 1.9, fs_q)) * (1.0 - smoothstep(fs_lang - 1.6, fs_lang - 0.6, fs_t)) * smoothstep(-0.3, 0.2, fs_t); fs_k = max(fs_k, 1.0 - smoothstep(1.2, 2.6, fs_weite(fs_ab)));
	return fs_raster(fs_k, fs_bild);
}
// Feste Sachen und Leute: In Filmszenen stehen sie mit Absicht da, dort verschwindet nur, was direkt an der Linse klebt
bool im_weg_fest(vec3 fs_ort, vec2 fs_bild, vec3 fs_linse) {
	if (freisicht.w > 0.97) return im_weg(fs_ort, fs_bild, fs_linse);
	if (freisicht.w < 0.01 || distance(fs_linse, freisicht.xyz) > 1.5) return false;
	return fs_raster(1.0 - smoothstep(0.35, 0.8, fs_weite(fs_ort - freisicht.xyz)), fs_bild);
}
