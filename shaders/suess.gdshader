shader_type spatial;
// Boden im Suessen Paradies. Vertexfarbe: r = Verdeckung, g = brauner Zucker, b = Keksweg, a = 1 - Schokolade
#include "tri.gdshaderinc"
#include "cloud.gdshaderinc"
uniform sampler2D grass_a : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D grass_n : filter_linear_mipmap; uniform sampler2D krume_a : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D krume_n : filter_linear_mipmap;
uniform sampler2D sand_a : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D sand_n : filter_linear_mipmap; uniform sampler2D noise_t : filter_linear_mipmap;
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	vec3 n = safe_n(wn, vec3(0.0, 1.0, 0.0)); vec3 big = texture(noise_t, wp.xz * 0.019).rgb; vec3 md = texture(noise_t, wp.xz * 0.23).rgb; vec3 fi = texture(noise_t, wp.xz * 1.9).rgb; float choc = 1.0 - COLOR.a;
	float top = smoothstep(0.52, 0.70, n.y + (md.g - 0.5) * 0.22);
	// Klippe: Tortenboeden und Creme, oben laeuft Guss herunter
	vec3 w = vec3(n.x * n.x, 0.0, n.z * n.z); w /= max(w.x + w.z, 0.001); vec3 p = wp * 0.36; float cr = texture(krume_a, p.zy).r * w.x + texture(krume_a, p.xy).r * w.z; vec3 cnx = unpack_n(texture(krume_n, p.zy).rg), cnz = unpack_n(texture(krume_n, p.xy).rg);
	float warp = (texture(noise_t, wp.xz * 0.035).r - 0.5) * 1.1; float y = fract((wp.y + warp) / 1.9); float cream = smoothstep(0.60, 0.66, y) * (1.0 - smoothstep(0.92, 0.98, y)); float jam = smoothstep(0.76, 0.79, y) * (1.0 - smoothstep(0.84, 0.87, y));
	vec3 sponge = mix(vec3(0.86, 0.56, 0.24), vec3(0.92, 0.70, 0.38), md.r) * cr * 1.25; vec3 cs = mix(sponge, vec3(0.90, 0.83, 0.72), cream); cs = mix(cs, vec3(0.50, 0.045, 0.09), jam);
	vec3 ck = mix(vec3(0.115, 0.048, 0.022), vec3(0.20, 0.09, 0.04), smoothstep(0.45, 0.55, fract((wp.y + warp * 0.4) / 1.1))) * (0.75 + 0.4 * cr); cs = mix(cs, ck, smoothstep(0.35, 0.65, choc)); cs *= mix(0.62, 1.0, smoothstep(0.0, 1.0, wp.y));
	vec3 rn = normalize(n + (vec3(0.0, cnx.y, cnx.x) * w.x + vec3(cnz.x, cnz.y, 0.0) * w.z) * (0.7 * (1.0 - cream)));
	// Wiese: heller, minzig, mit Puderzucker-Flecken
	vec3 g = texture(grass_a, wp.xz * 0.30).rgb; g = mix(g * vec3(0.92, 1.12, 1.35), g * vec3(1.35, 1.12, 1.05), smoothstep(0.30, 0.75, big.r)) + vec3(0.015, 0.03, 0.025); float puder = smoothstep(0.60, 0.80, big.g * 0.7 + md.g * 0.45); g = mix(g, vec3(0.80, 0.80, 0.78), puder * 0.45 * (0.5 + 0.5 * fi.g));
	vec3 s = texture(sand_a, wp.xz * 0.17).rgb * vec3(1.02, 0.80, 0.56); s *= mix(vec3(0.62, 0.52, 0.46), vec3(1.0), smoothstep(0.02, 0.50, wp.y)); s += vec3(0.45) * smoothstep(0.80, 0.90, fi.b) * smoothstep(0.55, 0.75, fi.g);   // Zuckerkristalle
	// Weg: gebackene Kekse als Pflaster mit Schokostuecken
	vec2 kp = wp.xz * 0.62 + (md.rg - 0.5) * 0.35; vec2 ci = floor(kp), cf = fract(kp) - 0.5; ci.x += 0.0; float kr = length(cf) + (md.b - 0.5) * 0.10; float stein = 1.0 - smoothstep(0.40, 0.47, kr); float kc = texture(krume_a, wp.xz * 0.5).r;
	vec3 path = mix(vec3(0.42, 0.24, 0.10), mix(vec3(0.70, 0.42, 0.18), vec3(0.82, 0.55, 0.27), fract(sin(dot(ci, vec2(12.9, 78.2))) * 43758.5)), stein) * (0.55 + 0.7 * kc); path = mix(path, vec3(0.11, 0.045, 0.02), smoothstep(0.74, 0.80, texture(noise_t, wp.xz * 0.85).b) * stein * 0.9);
	float hgt = texture(noise_t, wp.xz * 0.40).g; float ps = smoothstep(0.35, 0.65, COLOR.b + (hgt - 0.5) * 0.6), ss = smoothstep(0.35, 0.65, COLOR.g + (hgt - 0.5) * 0.5), hs = smoothstep(0.35, 0.65, choc + (hgt - 0.5) * 0.4);
	vec3 schok = mix(vec3(0.12, 0.05, 0.023), vec3(0.24, 0.11, 0.05), md.r) * (0.85 + 0.3 * fi.g); vec3 t = mix(mix(g, s, ss), schok, hs); t = mix(t, path, ps); if (COLOR.g > 0.02) top = max(top, ss);
	vec3 gn = unpack_n(texture(grass_n, wp.xz * 0.30).rg), sn = unpack_n(texture(sand_n, wp.xz * 0.17).rg), kn = unpack_n(texture(krume_n, wp.xz * 0.5).rg); vec3 un = mix(mix(gn * 0.5, sn * 0.45, ss), kn * 0.55, max(ps, hs * 0.6)); un.xy += cf * stein * ps * 0.9 * smoothstep(0.25, 0.45, kr); vec3 tn = normalize(n + vec3(un.x, 0.0, -un.y));
	ALBEDO = mix(cs, t, top); float ao = COLOR.r; ALBEDO *= mix(vec3(0.58, 0.48, 0.52), vec3(1.0), ao); ALBEDO *= cloud_shade(noise_t, wp.xz); AO = ao; AO_LIGHT_AFFECT = 0.35;
	ROUGHNESS = mix(mix(0.86, 0.42, max(cream, choc)), mix(0.92, 0.48, hs * (1.0 - ps)), top) - 0.35 * ss * (1.0 - smoothstep(0.0, 0.40, wp.y)); SPECULAR = 0.4; NORMAL = safe_n((VIEW_MATRIX * vec4(mix(rn, tn, top), 0.0)).xyz, VIEW); ALBEDO = rein3(ALBEDO); ROUGHNESS = rein1(ROUGHNESS, 0.04, 1.0); AO = rein1(AO, 0.0, 1.0);
}
