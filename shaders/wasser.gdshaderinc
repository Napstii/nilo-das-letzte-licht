// Unter Wasser: Lichtkringel auf allem, was nach oben zeigt. wasser.x = Hoehe des Spiegels, y = Klarheit 0..1, z = Staerke (0 = Welt ohne Becken), w = 1, wenn die Kamera taucht
global uniform vec4 wasser;
global uniform vec4 wasser_trueb;          // rgb = Farbe der Ferne unter Wasser, a = Dichte
global uniform sampler2D kaust : filter_linear_mipmap, repeat_enable;
float wl_kringel(vec3 wl_p) {
	vec2 wl_q = wl_p.xz + wl_p.y * vec2(0.35, 0.22); vec2 wl_u = wl_q * 0.052 + vec2(0.011, 0.007) * TIME, wl_v = wl_q * 0.043 + vec2(-0.009, 0.012) * TIME + 0.37;
	return min(texture(kaust, wl_u).r, texture(kaust, wl_v.yx).r) * 1.6 + min(texture(kaust, wl_u * 2.3).r, texture(kaust, wl_v * 2.1).r) * 0.5;
}
vec3 wellenlicht(vec3 wl_p, float wl_oben) {
	if (wasser.z < 0.01 || wl_p.y > wasser.x + 0.1) return vec3(0.0);
	float wl_t = wasser.x - wl_p.y; return vec3(0.78, 1.0, 0.94) * wl_kringel(wl_p) * smoothstep(-0.1, 0.65, wl_oben) * wasser.z * exp(-wl_t * 0.020) * smoothstep(0.0, 1.5, wl_t) * mix(0.35, 1.0, wasser.y);
}
