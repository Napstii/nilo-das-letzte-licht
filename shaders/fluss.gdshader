shader_type spatial;
#include "safe.gdshaderinc"
// Fliessende Schokolade: Falten laufen nach unten
uniform sampler2D noise_t : filter_linear_mipmap; uniform sampler2D wn : filter_linear_mipmap; uniform vec3 col : source_color = vec3(0.10, 0.042, 0.019); uniform float tempo = 0.5;
varying vec3 op; varying float steil;
void vertex() { op = VERTEX; steil = 1.0 - abs(NORMAL.y); }
void fragment() {
	float a = atan(op.x, op.z); vec2 uv = mix(vec2(op.x, op.z) * 0.25, vec2(a * 1.6, op.y * 0.22 + TIME * tempo * 0.35), step(0.35, steil)); float s = texture(noise_t, uv).g, t = texture(noise_t, uv * vec2(2.3, 1.1) + 0.3).g;
	vec2 d = texture(wn, uv * 1.4).rg - 0.5; ALBEDO = col * (0.7 + 0.8 * s) + vec3(0.09, 0.04, 0.018) * smoothstep(0.60, 0.80, t); ROUGHNESS = 0.12 + 0.12 * t; SPECULAR = 0.55; NORMAL = safe_n(safe_n(NORMAL, VIEW) + vec3(d * 0.7, 0.0), VIEW);
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
	CLEARCOAT = 0.7; CLEARCOAT_ROUGHNESS = 0.08;
#endif
	ALBEDO = rein3(ALBEDO); ROUGHNESS = rein1(ROUGHNESS, 0.04, 1.0);
}
