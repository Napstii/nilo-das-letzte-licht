shader_type spatial;
// Boden von Zirkus Absurdio. Vertexfarbe: r = Verdeckung, g = Konfettisand, b = Saegemehl, a = 1 - roter Teppich. UV = Mitte der Rundung (x, 1 - z), UV2.x = ihr Radius
#include "tri.gdshaderinc"
#include "cloud.gdshaderinc"
uniform sampler2D sand_a : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D sand_n : filter_linear_mipmap; uniform sampler2D detail_n : filter_linear_mipmap; uniform sampler2D noise_t : filter_linear_mipmap;
global uniform float wach;
varying vec3 wp; varying vec3 wn; varying flat vec3 rund;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); rund = vec3(UV.x, 1.0 - UV.y, UV2.x); }
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
vec3 flicken(float h) {                                   // Stoffreste: Petrol, Pflaume, Nachtblau, Himbeer, Ocker
	if (h < 0.46) return vec3(0.018, 0.120, 0.125); if (h < 0.72) return vec3(0.016, 0.058, 0.125); if (h < 0.89) return vec3(0.066, 0.032, 0.110); if (h < 0.97) return vec3(0.150, 0.024, 0.060); return vec3(0.300, 0.150, 0.025);
}
// Konfetti: runde Schnipsel in zufaelligen Farben, eine Lage je Raster
vec4 schnipsel(vec2 p, float dichte) {
	vec2 c = floor(p), q = fract(p) - 0.5; float h = hash(c); vec2 o = (vec2(hash(c + 3.1), hash(c + 7.7)) - 0.5) * 0.5; float a = h * 40.0; q = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * (q - o);
	float m = (1.0 - smoothstep(0.15, 0.19, length(q * vec2(1.0, 1.0 + h)))) * step(1.0 - dichte, hash(c + 1.7)); float f = hash(c + 9.3); vec3 k = f < 0.25 ? vec3(0.80, 0.07, 0.08) : (f < 0.5 ? vec3(0.90, 0.58, 0.07) : (f < 0.75 ? vec3(0.05, 0.40, 0.62) : vec3(0.10, 0.52, 0.28))); return vec4(k, m);
}
void fragment() {
	vec3 n = safe_n(wn, vec3(0.0, 1.0, 0.0)); vec3 md = texture(noise_t, wp.xz * 0.23).rgb; vec3 fi = texture(noise_t, wp.xz * 1.9).rgb; vec3 big = texture(noise_t, wp.xz * 0.021).rgb; float tep = 1.0 - COLOR.a;
	vec3 fl = abs(normalize(cross(dFdx(wp), dFdy(wp)) + 1e-9)); float top = smoothstep(0.50, 0.62, min(n.y + 0.22, fl.y));
	// Klippe: gespannter Zeltstoff, rot und creme gestreift, oben eine goldene Borte
	vec2 d = wp.xz - rund.xy; float an = max(2.0, floor(rund.z * 6.28318 / 3.4 + 0.5)); float u = (atan(d.y, d.x) / 6.28318 + 0.5) * an; float s = fract(u); float w = max(fwidth(u) * 1.2, 0.012); w = min(w, 0.25);
	float str = smoothstep(0.5 - w, 0.5 + w, s) * (1.0 - smoothstep(1.0 - w, 1.0, s)); float falte = sin(u * 6.28318 * 3.0 + md.r * 1.6); float web = texture(noise_t, vec2(u * 2.6, wp.y * 1.7)).g;
	vec3 cs = mix(vec3(0.420, 0.030, 0.035), vec3(0.760, 0.640, 0.450), str) * (0.80 + 0.22 * web) * (0.82 + 0.20 * falte); cs *= mix(0.45, 1.0, smoothstep(-0.2, 1.6, wp.y));
	float kante = smoothstep(0.52, 0.66, n.y) * (1.0 - top); cs = mix(cs, vec3(0.72, 0.42, 0.09) * (0.7 + 0.5 * step(0.5, fract(u * 6.0))), kante * 0.85);
	vec3 seit = normalize(vec3(-d.y, 0.0, d.x) + 1e-4); vec3 rn = normalize(n + seit * cos(u * 6.28318 * 3.0 + md.r * 1.6) * 0.34);
	// Wiese: Flickendecke aus Filz, Rauten mit heller Steppnaht
	vec2 p = mat2(vec2(0.7071, 0.7071), vec2(-0.7071, 0.7071)) * (wp.xz + (texture(noise_t, wp.xz * 0.045).rg - 0.5) * 1.5) / 4.4; vec2 c = floor(p), q = fract(p); float h = hash(c); vec3 g = flicken(h);
	vec2 e = min(q, 1.0 - q); float r = min(e.x, e.y); float along = e.x < e.y ? q.y : q.x; float px = fwidth(p.x) + fwidth(p.y); float nah = 1.0 - smoothstep(0.03, 0.12, px); float naht = (1.0 - smoothstep(0.007, 0.007 + max(0.006, px), abs(r - 0.070))) * smoothstep(0.30, 0.36, fract(along * 9.0)) * (1.0 - smoothstep(0.94, 1.0, fract(along * 9.0))) * (1.0 - smoothstep(0.012, 0.045, px));
	float muster = h > 0.62 ? step(0.5, fract((q.x + q.y) * 5.0)) * 0.22 : (h < 0.17 ? (1.0 - smoothstep(0.10, 0.13, length(fract(q * 5.0) - 0.5) * 0.5)) * 0.55 : 0.0);        // Streifen und Tupfen auf manchen Flicken
	g *= (0.70 + 0.42 * fi.g + 0.25 * md.b) * (0.80 + 0.45 * big.r); g = mix(g, g * 2.2 + 0.03, muster * nah); g *= mix(0.42, 1.0, smoothstep(0.0, 0.05, r)); g = mix(g, vec3(0.60, 0.48, 0.29), naht * 0.80);
	vec3 gn = normalize(vec3((step(e.x, e.y) * sign(q.x - 0.5)) * (1.0 - smoothstep(0.0, 0.10, r)) * 0.55, 1.0, (step(e.y, e.x) * sign(q.y - 0.5)) * (1.0 - smoothstep(0.0, 0.10, r)) * 0.55)); gn.xz = mat2(vec2(0.7071, -0.7071), vec2(0.7071, 0.7071)) * gn.xz;
	// Sand und Saegemehl mit Konfetti
	vec3 sa = texture(sand_a, wp.xz * 0.17).rgb; vec3 sn = sa * vec3(0.98, 0.84, 0.66); sn *= mix(vec3(0.55, 0.50, 0.52), vec3(1.0), smoothstep(0.02, 0.50, wp.y)); vec3 sm = sa * vec3(0.86, 0.56, 0.30) * (0.72 + 0.5 * fi.r);
	vec4 k1 = schnipsel(wp.xz * 5.2, 0.16 + 0.22 * smoothstep(0.55, 0.75, big.g)), k2 = schnipsel(wp.xz * 4.1 + 17.3, 0.12); float kn = 1.0 - smoothstep(0.12, 0.40, fwidth(wp.x * 5.2) + fwidth(wp.z * 5.2)); vec3 los = mix(sm, sn, smoothstep(0.35, 0.65, COLOR.g)); los = mix(los, k1.rgb, k1.a * kn * 0.9); los = mix(los, k2.rgb, k2.a * kn * 0.9);
	float hgt = texture(noise_t, wp.xz * 0.40).g; float ps = smoothstep(0.35, 0.65, max(COLOR.b, COLOR.g) + (hgt - 0.5) * 0.35); vec3 t = mix(g, los, ps);
	// Teppich: roter Velours mit Goldkante
	float tx = abs(wp.x); vec3 tp = vec3(0.330, 0.014, 0.022) * (0.72 + 0.5 * fi.g) * (0.9 + 0.2 * step(0.5, fract(wp.z * 0.9))); float gold = smoothstep(1.52, 1.56, tx) * (1.0 - smoothstep(1.72, 1.76, tx)); tp = mix(tp, vec3(0.80, 0.50, 0.12), gold); float ts = step(tx, 1.92) * step(0.5, tep + 0.001); t = mix(t, tp, ts);
	vec3 un = mix(gn, normalize(vec3(0.0, 1.0, 0.0) + (texture(sand_n, wp.xz * 0.17).rgb - 0.5).xzy * vec3(0.8, 0.0, 0.8)), ps); un = mix(un, vec3(0.0, 1.0, 0.0), ts); vec3 dn = texture(detail_n, wp.xz * 0.9).rgb - 0.5; vec3 tn = normalize(n + vec3(un.x + dn.x * 0.35, 0.0, un.z + dn.y * 0.35));
	if (COLOR.g > 0.02) top = max(top, smoothstep(0.35, 0.65, COLOR.g));
	ALBEDO = mix(cs, t, top); float ao = COLOR.r; ALBEDO *= mix(vec3(0.42, 0.38, 0.50), vec3(1.0), ao); ALBEDO *= mix(1.0, cloud_shade(noise_t, wp.xz), 0.6); AO = ao; AO_LIGHT_AFFECT = 0.35; ROUGHNESS = mix(0.86, mix(0.95, 0.55, ts * gold), top) - 0.35 * smoothstep(0.35, 0.65, COLOR.g) * (1.0 - smoothstep(0.0, 0.40, wp.y)); SPECULAR = 0.3;
	EMISSION = cs * (1.0 - top) * (1.0 - smoothstep(1.0, 7.0, wp.y)) * wach * 0.10 * vec3(1.0, 0.75, 0.45);
	NORMAL = safe_n((VIEW_MATRIX * vec4(mix(rn, tn, top), 0.0)).xyz, VIEW); ALBEDO = rein3(ALBEDO); ROUGHNESS = rein1(ROUGHNESS, 0.04, 1.0); AO = rein1(AO, 0.0, 1.0); EMISSION = max(EMISSION, vec3(0.0));
}
