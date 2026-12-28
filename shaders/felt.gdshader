shader_type spatial;
#include "safe.gdshaderinc"
// Filz/Wolle: faserige Oberflaeche, weicher Rand (Flaum)
uniform vec3 col : source_color = vec3(0.4, 0.27, 0.4); uniform vec3 fuzz : source_color = vec3(0.75, 0.6, 0.7); uniform float scale = 5.0; uniform float stripes = 0.0; uniform sampler2D noise_t : filter_linear_mipmap;
void fragment() {
	float a = texture(noise_t, UV * scale).g, b = texture(noise_t, UV * scale * vec2(4.1, 3.3) + 0.4).g, c = texture(noise_t, UV * 1.1).r;
	vec3 k = col * (0.62 + 0.45 * a + 0.35 * b) * (0.80 + 0.4 * c); k *= 1.0 - stripes * 0.35 * smoothstep(0.35, 0.65, abs(fract(UV.x * 26.0) - 0.5) * 2.0);
	k = mix(k, k * 1.35 + 0.02, smoothstep(0.35, 0.9, COLOR.g));                                         // abgewetzte Kanten
	NORMAL = safe_n(NORMAL, VIEW); float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.4); ALBEDO = mix(k, fuzz * (0.6 + 0.6 * b), f * 0.55) * mix(0.42, 1.0, COLOR.r);
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
	RIM = 0.12; RIM_TINT = 1.0;
#endif
	NORMAL = safe_n(NORMAL + vec3(a - 0.5, b - 0.5, 0.0) * 0.55, VIEW); ROUGHNESS = 1.0; SPECULAR = 0.12; AO = COLOR.r; AO_LIGHT_AFFECT = 0.4; ALBEDO = rein3(ALBEDO); ROUGHNESS = rein1(ROUGHNESS, 0.04, 1.0); AO = rein1(AO, 0.0, 1.0);
}
