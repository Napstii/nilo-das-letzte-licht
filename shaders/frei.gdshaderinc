// Freie Sicht: Laub und Watte zwischen Kamera und Nilo loesen sich im Raster auf (freisicht.w = Staerke, in Filmszenen 0). Schatten bleiben ganz
global uniform vec4 freisicht;
global uniform vec3 player_pos;
bool im_weg(vec3 w, vec2 frag) {
	if (freisicht.w < 0.01) return false;
	vec3 a = freisicht.xyz, z = player_pos + vec3(0.0, 0.9, 0.0) - a; float l = max(length(z), 0.01); vec3 d = z / l; float t = dot(w - a, d); float r = length(w - a - d * t);
	float k = (1.0 - smoothstep(0.9, 1.9, r)) * (1.0 - smoothstep(l - 1.6, l - 0.6, t)); k = max(k, 1.0 - smoothstep(1.2, 2.6, length(w - a)));
	return k * 0.88 * freisicht.w > fract(52.9829189 * fract(dot(floor(frag), vec2(0.06711056, 0.00583715)))) + 0.001;
}
