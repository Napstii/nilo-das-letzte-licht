shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, shadows_disabled;
#include "safe.gdshaderinc"
// Abdruck im Boden: eingedrueckte Form mit hellem Rand. INSTANCE_CUSTOM: r = Geburt (s, laeuft bei 512 um), g = Bodenart, b = Form (0 Schuh, 1 Delle, 2 Rutschspur), a = Staerke
uniform float jetzt = 0.0; uniform sampler2D noise_t : filter_linear_mipmap;
varying flat vec4 q; varying vec3 T; varying vec3 B; varying vec3 wp;
void vertex() { q = INSTANCE_CUSTOM; mat3 m = mat3(MODEL_MATRIX); T = normalize(m * vec3(1.0, 0.0, 0.0)); B = normalize(m * vec3(0.0, 0.0, 1.0)); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float oval(vec2 p, vec2 c, vec2 r) { return 1.0 - length((p - c) / r); }
float tief(vec2 p) {                                    // 1 = eingedrueckt, 0 = Boden
	if (q.b < 0.5) { float a = max(oval(p, vec2(0.0, 0.32), vec2(0.62, 0.52)), oval(p, vec2(0.0, -0.52), vec2(0.50, 0.38))); a = max(a, min(0.35, 1.0 - max(abs(p.x) / 0.42, abs(p.y + 0.1) / 0.5))); return smoothstep(0.0, 0.28, a) * (0.80 + 0.20 * step(0.0, sin(p.y * 26.0))); }
	if (q.b < 1.5) { float r = length(p); return smoothstep(0.72, 0.30, r) - 0.55 * exp(-pow((r - 0.80) / 0.10, 2.0)); }
	return smoothstep(0.75, 0.35, abs(p.x)) - 0.5 * exp(-pow((abs(p.x) - 0.82) / 0.10, 2.0));
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float n = texture(noise_t, wp.xz * 2.3).g - 0.5; p += n * 0.10; float h = tief(p); vec2 g = vec2(tief(p + vec2(0.05, 0.0)) - h, tief(p + vec2(0.0, 0.05)) - h) * 9.0;
	float alter = mod(jetzt - q.r + 512.0, 512.0); float life = q.g > 3.5 ? 24.0 : 16.0; float al = q.a * (1.0 - smoothstep(life * 0.45, life, alter)) * step(alter, life);
	vec3 innen = vec3(0.30, 0.20, 0.12), rand = vec3(0.92, 0.80, 0.60); if (q.g > 3.5) { innen = vec3(0.045, 0.018, 0.008); rand = vec3(0.25, 0.12, 0.06); } if (q.g > 4.5) { innen = vec3(0.60, 0.30, 0.34); rand = vec3(0.95, 0.88, 0.84); }
	float ein = clamp(h, 0.0, 1.0), aus = clamp(-h, 0.0, 1.0); ALBEDO = mix(innen, rand, step(h, 0.0)); float ende = q.b > 1.5 ? 1.0 : 1.0 - smoothstep(0.90, 1.0, max(abs(p.x), abs(p.y))); ALPHA = al * ende * max(ein * 0.50, aus * 0.55 + clamp(length(g) - 0.4, 0.0, 1.0) * 0.30);
	ROUGHNESS = q.g > 3.5 ? 0.35 : 0.95; vec3 N = normalize(NORMAL); vec3 t = normalize((VIEW_MATRIX * vec4(T, 0.0)).xyz), b = normalize((VIEW_MATRIX * vec4(B, 0.0)).xyz); NORMAL = normalize(N + (t * g.x + b * g.y) * 0.55); ALBEDO = rein3(ALBEDO); ROUGHNESS = rein1(ROUGHNESS, 0.04, 1.0);
}
