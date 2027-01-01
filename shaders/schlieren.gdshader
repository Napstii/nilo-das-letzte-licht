shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_never, shadows_disabled;
// Algenfilm auf der Ostscheibe. maske: 1 = blank geputzt. Am Rand der Wischspuren bleibt ein wenig Schaum stehen
#include "wasser.gdshaderinc"
uniform sampler2D maske : filter_linear, repeat_disable;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
uniform vec2 halb = vec2(19.0, 10.0);
void fragment() {
	vec2 p = (UV - 0.5) * 2.0 * halb; vec2 zack = (texture(noise_t, p * 0.16).rg - 0.5) * 0.011; float m = 0.0; for (int i = 0; i < 5; i++) { m += texture(maske, UV + zack + vec2(float(i == 1) - float(i == 2), float(i == 3) - float(i == 4)) * 0.0045).r * 0.2; } float n = texture(noise_t, p * 0.045).r; float f = texture(noise_t, p * 0.21 + 0.3).g;
	vec2 r = smoothstep(vec2(1.0), vec2(0.80), abs(UV - 0.5) * 2.0 + (n - 0.5) * 0.24); float rand_ = r.x * r.y; float kante = smoothstep(0.25, 0.5, m) * (1.0 - smoothstep(0.5, 0.8, m));
	float dicht = (1.0 - smoothstep(0.35, 0.75, m)) * (0.34 + 0.52 * smoothstep(0.30, 0.72, n * 0.7 + f * 0.35));
	ALBEDO = mix(mix(vec3(0.12, 0.30, 0.10), vec3(0.34, 0.50, 0.16), f), vec3(0.82, 0.93, 0.95), kante * 0.8); EMISSION = ALBEDO * 0.16; ROUGHNESS = 0.55; SPECULAR = 0.35;
	ALPHA = rand_ * max(dicht, kante * 0.34 * step(0.42, f));
}
