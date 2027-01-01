shader_type spatial;
// Bunter Aquarienkies, riesig: jeder Stein gewoelbt, mit dunklen Fugen. Auf den Wegen liegen flache Glasnuggets. Farbe.r = Verdeckung, b = Weg (0,5 = Rand)
#include "tri.gdshaderinc"
#include "wasser.gdshaderinc"
uniform sampler2D noise_t : filter_linear_mipmap; uniform sampler2D detail_n : filter_linear_mipmap;
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
vec2 h2(vec2 p) { vec3 a = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy); }
// naechster und zweitnaechster Stein: xy = Richtung zur Mitte, z = Abstand zur Fuge, w = Zufall
vec4 steine(vec2 p, float zer) {
	vec2 c = floor(p), f = fract(p), mr = vec2(0.0), mg = vec2(0.0); float a = 8.0, b = 8.0;
	for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) { vec2 g = vec2(float(i), float(j)); vec2 r = g + 0.5 + (h2(c + g) - 0.5) * zer - f; float d = dot(r, r); if (d < a) { b = a; a = d; mr = r; mg = g; } else if (d < b) b = d; }
	return vec4(mr, sqrt(b) - sqrt(a), h2(c + mg + 17.0).x);
}
vec3 kies(float h, float ort) {
	vec3 sand = vec3(0.60, 0.50, 0.36), hell = vec3(0.74, 0.69, 0.58), blau = vec3(0.13, 0.33, 0.55), tk = vec3(0.16, 0.52, 0.52), rosa = vec3(0.72, 0.36, 0.38), lila = vec3(0.36, 0.28, 0.56);
	vec3 a = h < 0.45 ? sand : (h < 0.66 ? hell : (h < 0.90 ? sand * 0.72 : rosa)); vec3 b = h < 0.40 ? blau : (h < 0.62 ? tk : (h < 0.74 ? hell * 0.9 : (h < 0.93 ? blau * 0.7 : lila))); return mix(a, b, ort);
}
void fragment() {
	vec3 n = normalize(wn); vec2 p = wp.xz - (wp.y - 4.0) * n.xz * 0.9; float px = 0.7 * (fwidth(p.x) + fwidth(p.y)); vec3 big = texture(noise_t, p * 0.0105).rgb, mi = texture(noise_t, p * 0.13).rgb; vec2 dn = texture(detail_n, p * 0.8).rg * 2.0 - 1.0;
	float nah = 1.0 - smoothstep(0.10, 0.42, px); float ort = smoothstep(0.40, 0.62, big.g + (mi.r - 0.5) * 0.05); vec3 alb = mix(vec3(0.52, 0.44, 0.34), vec3(0.22, 0.37, 0.45), ort) * (0.86 + 0.28 * mi.g); vec3 un = vec3(0.0); float ro = 0.55, sp = 0.45;
	if (nah > 0.01) {
		vec4 s = steine(p * 1.35, 0.78); float oz = smoothstep(0.40, 0.62, textureLod(noise_t, (p + s.xy / 1.35) * 0.0105, 1.0).g); float fu = smoothstep(0.02, 0.26, s.z); vec3 c = kies(s.w, step(fract(s.w * 31.7), oz)) * (0.80 + 0.38 * fract(s.w * 53.1)) * mix(0.30, 1.0, fu); c *= 0.9 + 0.2 * texture(noise_t, p * 1.9).g; c = mix(c, mix(vec3(0.50, 0.44, 0.35), vec3(0.24, 0.39, 0.46), ort) * mix(0.45, 1.0, fu), 0.26); alb = mix(alb, c, nah); vec2 w = -s.xy * 1.45 * (1.0 - 0.35 * fu); un = vec3(w.x, 0.0, w.y) * nah + vec3(dn.x, 0.0, dn.y) * 0.06; ro = mix(0.55, 0.34 + 0.3 * fract(s.w * 7.3), nah);
	}
	float we = smoothstep(0.44, 0.56, COLOR.b + (mi.r - 0.5) * 0.10); if (we > 0.0) {          // Glasnuggets: gross, flach, glatt, hell
		vec4 s = steine(p * 0.72 + 3.0, 0.62); float fu = smoothstep(0.03, 0.15, s.z); vec3 g = mix(vec3(0.66, 0.80, 0.74), vec3(0.78, 0.78, 0.66), s.w) * (0.88 + 0.20 * fract(s.w * 19.0)); float gl = 1.0 - smoothstep(0.0, 0.55, length(s.xy)); g *= 0.86 + 0.24 * gl; g = mix(vec3(0.20, 0.27, 0.27), g, fu); g = mix(vec3(0.62, 0.72, 0.66), g, nah); alb = mix(alb, g, we); un = mix(un, vec3(-s.x, 0.0, -s.y) * 0.55 * (1.0 - 0.6 * gl) * nah, we); ro = mix(ro, 0.16, we * nah); sp = mix(sp, 0.65, we);
	}
	alb *= 1.0 - 0.22 * (1.0 - smoothstep(0.34, 0.45, COLOR.b)) * smoothstep(0.18, 0.40, COLOR.b);
	float ao = COLOR.r; alb *= mix(vec3(0.50, 0.55, 0.62), vec3(1.0), ao); vec3 nn = normalize(n + un * smoothstep(0.35, 0.8, n.y)); ALBEDO = rein3(alb); AO = ao; AO_LIGHT_AFFECT = 0.25; ROUGHNESS = rein1(ro, 0.05, 1.0); SPECULAR = sp; EMISSION = rein3(alb * wellenlicht(wp, nn.y)); NORMAL = safe_n((VIEW_MATRIX * vec4(nn, 0.0)).xyz, VIEW);
}
