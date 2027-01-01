// Freie Sicht: Laub und Watte zwischen Kamera und Nilo loesen sich im Raster auf (freisicht.w = Staerke, in Filmszenen 0). Schatten bleiben ganz
// Die Namen hier sind absichtlich lang: Heisst eine Hilfsgroesse wie ein uniform des Shaders, der diese Datei einbindet, nimmt Godot still das uniform
global uniform vec4 freisicht;
global uniform vec3 player_pos;
bool im_weg(vec3 fs_ort, vec2 fs_bild, vec3 fs_linse) {
	if (freisicht.w < 0.01 || distance(fs_linse, freisicht.xyz) > 1.5) return false;          // nur fuers Bild selbst, nicht fuer Schatten und Spiegelungen
	vec3 fs_ab = fs_ort - freisicht.xyz, fs_hin = player_pos + vec3(0.0, 0.9, 0.0) - freisicht.xyz; float fs_lang = max(length(fs_hin), 0.01); vec3 fs_r = fs_hin / fs_lang; float fs_t = dot(fs_ab, fs_r); float fs_q = length(fs_ab - fs_r * fs_t);
	float fs_k = (1.0 - smoothstep(0.9, 1.9, fs_q)) * (1.0 - smoothstep(fs_lang - 1.6, fs_lang - 0.6, fs_t)); fs_k = max(fs_k, 1.0 - smoothstep(1.2, 2.6, length(fs_ab)));
	return fs_k * 0.88 * freisicht.w > fract(52.9829189 * fract(dot(floor(fs_bild), vec2(0.06711056, 0.00583715)))) + 0.001;
}
