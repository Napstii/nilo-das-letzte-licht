shader_type spatial;
render_mode cull_back, shadows_disabled, depth_draw_never, blend_mix, specular_schlick_ggx;
// Ein Ton aus Oktavias Orgel: ein Blasenring, wie ihn Delfine pusten. Das Wasser darin dreht sich um sich selbst. reif: 0 violett, 1 golden
uniform sampler2D noise_t : repeat_enable, filter_linear_mipmap;
uniform vec3 farbe : source_color = vec3(0.78, 0.22, 0.95);
uniform float reif = 0.0;
uniform float k = 1.0;
uniform float weg = 0.0;
void vertex() {
	float a = UV.x * 6.2832; VERTEX += NORMAL * (sin(a * 5.0 + weg * 9.0) * 0.035 + sin(a * 3.0 - weg * 6.0) * 0.045) * (1.0 - 0.6 * reif);
}
void fragment() {
	float f = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))); float n = texture(noise_t, vec2(UV.x * 6.0 + weg * 0.10, UV.y * 1.0 - weg * 0.9)).r; float m = texture(noise_t, vec2(UV.x * 14.0 - weg * 0.05, UV.y * 2.0 - weg * 1.6)).r;
	vec3 gold = vec3(1.0, 0.58, 0.06); vec3 c = mix(farbe, gold, reif); float s = smoothstep(0.45, 0.78, n * 0.6 + m * 0.5);
	ALBEDO = mix(c, vec3(1.0), (s * 0.35 + pow(f, 4.0) * 0.4) * (1.0 - 0.6 * reif)); ROUGHNESS = 0.08; SPECULAR = 0.7;
	EMISSION = c * (0.30 + 1.1 * pow(f, 1.6) + 0.55 * s) * mix(0.9, 1.25, reif); ALPHA = clamp(0.30 + 0.62 * pow(f, 1.3) + 0.35 * s + 0.30 * reif, 0.0, 0.96) * k;
}
