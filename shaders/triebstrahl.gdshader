shader_type spatial;
// Strahl aus dem Triebwerk: oben fast weiss, unten zerfasert er in warmes Orange
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
uniform vec3 innen : source_color = vec3(1.0, 0.93, 0.74); uniform vec3 aussen : source_color = vec3(1.0, 0.50, 0.15); uniform float kraft = 0.0; uniform sampler2D noise_t : repeat_enable;
void fragment() {
	float f = pow(clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 1.35); float v = clamp(UV.y * 2.0, 0.0, 1.0);
	float n = texture(noise_t, vec2(UV.x * 2.0, v * 0.55 - TIME * 1.7)).r * 0.6 + texture(noise_t, vec2(UV.x * 5.0 + 0.3, v * 1.3 - TIME * 2.7)).r * 0.4;
	float a = smoothstep(1.0, 0.2, v + (n - 0.5) * 0.7) * f; ALBEDO = mix(aussen, innen, clamp(f * 1.35 - v * 0.75, 0.0, 1.0)) * a * kraft * (0.65 + 0.9 * n);
}
