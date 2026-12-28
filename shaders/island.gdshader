shader_type spatial;
// Vertexfarbe: r = Umgebungsverdeckung, g = Sand, b = Trampelpfad
#include "tri.gdshaderinc"
#include "cloud.gdshaderinc"
uniform sampler2D grass_a : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D grass_n : filter_linear_mipmap;
uniform sampler2D rock_a : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D rock_n : filter_linear_mipmap;
uniform sampler2D sand_a : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D noise_t : filter_linear_mipmap;
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	vec3 n = safe_n(wn, vec3(0.0, 1.0, 0.0)); vec3 big = texture(noise_t, wp.xz * 0.021).rgb;
	float top = smoothstep(0.50, 0.68, n.y + (texture(noise_t, wp.xz * 0.23 + wp.y * 0.19).g - 0.5) * 0.30);
	vec3 rp = wp * vec3(0.17, 0.20, 0.17); vec3 w = vec3(n.x * n.x, 0.0, n.z * n.z); w /= max(w.x + w.z, 0.001);
	vec3 rock = texture(rock_a, rp.zy).rgb * w.x + texture(rock_a, rp.xy).rgb * w.z;
	vec3 rnx = unpack_n(texture(rock_n, rp.zy).rg), rnz = unpack_n(texture(rock_n, rp.xy).rg);
	vec3 rn = normalize(n + (vec3(0.0, rnx.y, rnx.x) * w.x + vec3(rnz.x, rnz.y, 0.0) * w.z) * 0.8);
	rock *= mix(vec3(0.62, 0.60, 0.66), vec3(1.12, 1.04, 0.95), smoothstep(-1.0, 9.0, wp.y));          // unten feucht/dunkel
	rock = mix(rock, rock * vec3(0.55, 0.72, 0.42) + vec3(0.01, 0.03, 0.0), smoothstep(0.30, 0.65, n.y) * 0.7); // Moos auf Absaetzen
	rock *= mix(0.45, 1.0, smoothstep(0.0, 0.9, wp.y));                                                 // Wasserlinie
	vec3 g = texture(grass_a, wp.xz * 0.30).rgb; g = mix(g * vec3(0.80, 0.92, 0.75), g * vec3(1.35, 1.12, 0.70), smoothstep(0.30, 0.75, big.r));
	vec3 s = texture(sand_a, wp.xz * 0.16).rgb; s *= mix(vec3(0.50, 0.47, 0.44), vec3(1.0), smoothstep(0.05, 0.55, wp.y));
	vec3 dirt = texture(sand_a, wp.xz * 0.27).rgb * vec3(0.66, 0.53, 0.42);
	float hgt = texture(noise_t, wp.xz * 0.40).g;
	float ps = smoothstep(0.35, 0.65, COLOR.b + (hgt - 0.5) * 0.6), ss = smoothstep(0.35, 0.65, COLOR.g + (hgt - 0.5) * 0.5);
	vec3 t = mix(mix(g, dirt, ps), s, ss); if (COLOR.g > 0.02) top = max(top, ss);
	vec3 gn = unpack_n(texture(grass_n, wp.xz * 0.30).rg); vec3 tn = normalize(n + vec3(gn.x, 0.0, -gn.y) * mix(0.55, 0.25, max(ps, ss)));
	ALBEDO = mix(rock, t, top); float ao = COLOR.r;
	ALBEDO *= mix(vec3(0.55, 0.50, 0.55), vec3(1.0), ao); ALBEDO *= cloud_shade(noise_t, wp.xz); AO = ao; AO_LIGHT_AFFECT = 0.35;
	ROUGHNESS = mix(0.88, 0.95, top) - 0.45 * (1.0 - smoothstep(0.0, 0.45, wp.y)); SPECULAR = 0.35;
	NORMAL = normalize((VIEW_MATRIX * vec4(mix(rn, tn, top), 0.0)).xyz); ALBEDO = rein3(ALBEDO); ROUGHNESS = rein1(ROUGHNESS, 0.04, 1.0); AO = rein1(AO, 0.0, 1.0);
}
