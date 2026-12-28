shader_type spatial;
render_mode blend_mul, unshaded, depth_draw_never, cull_back, shadows_disabled, fog_disabled;
// Abdruck im Boden: malt nicht darueber, sondern dunkelt und hellt den Untergrund auf, mit Schattenkante zur Sonne.
// INSTANCE_CUSTOM: r = Geburt (s, laeuft bei 512 um), g = Bodenart, b = Form (0 Schuh, 1 Delle, 2 Rutschspur), a = Staerke
uniform float jetzt = 0.0; uniform vec3 sonne = vec3(0.5, 0.6, 0.4); uniform sampler2D noise_t : filter_linear_mipmap;
varying flat vec4 q; varying flat vec2 L; varying vec3 wp;
void vertex() { q = INSTANCE_CUSTOM; mat3 m = mat3(MODEL_MATRIX); L = vec2(dot(normalize(m[0]), sonne), dot(normalize(m[2]), sonne)); L = normalize(L + vec2(1e-4)); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float oval(vec2 p, vec2 c, vec2 r) { return 1.0 - length((p - c) / r); }
float glocke(float x) { return exp(-x * x); }
float tief(vec2 p) {                                    // 1 = eingedrueckt, 0 = Boden, negativ = aufgeworfener Rand
	if (q.b < 0.5) { float a = max(oval(p, vec2(0.0, 0.32), vec2(0.62, 0.50)), oval(p, vec2(0.0, -0.50), vec2(0.50, 0.36))); a = max(a, min(0.35, 1.0 - max(abs(p.x) / 0.42, abs(p.y + 0.1) / 0.5))); return smoothstep(0.0, 0.30, a) * (0.84 + 0.16 * step(0.0, sin(p.y * 26.0))) - 0.45 * glocke((a + 0.16) / 0.12); }
	if (q.b < 1.5) { float r = length(p); return smoothstep(0.74, 0.35, r) - 0.55 * glocke((r - 0.80) / 0.10); }
	return smoothstep(0.75, 0.40, abs(p.x)) - 0.5 * glocke((abs(p.x) - 0.82) / 0.10);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float n = texture(noise_t, wp.xz * 2.3).g - 0.5; p += n * 0.12; float h = tief(p), e = 0.07; vec2 g = vec2(tief(p + vec2(e, 0.0)) - h, tief(p + vec2(0.0, e)) - h) / e;
	float alter = mod(jetzt - q.r + 512.0, 512.0), life = q.g > 3.5 ? 26.0 : 18.0; float al = q.a * (1.0 - smoothstep(life * 0.45, life, alter)) * step(alter, life); al *= q.b > 1.5 ? 1.0 : 1.0 - smoothstep(0.90, 1.0, max(abs(p.x), abs(p.y)));
	vec3 tiefe = q.g > 4.5 ? vec3(0.80, 0.60, 0.64) : (q.g > 3.5 ? vec3(0.42, 0.36, 0.34) : vec3(0.40, 0.31, 0.25));
	vec3 f = mix(vec3(1.0), tiefe, clamp(h, 0.0, 1.0)) * (1.0 + 0.22 * clamp(-h * 2.0, 0.0, 1.0)); f *= clamp(1.0 + dot(g, L) * 0.12, 0.50, 1.45);      // Kante zur Sonne liegt im Schatten, die andere leuchtet
	ALBEDO = mix(vec3(1.0), f, al);
}
