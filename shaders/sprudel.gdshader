shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Wo eine Blasensaeule oben ankommt: heller Schaum, der sich nach aussen verteilt
uniform sampler2D noise_t : repeat_enable, filter_linear_mipmap;
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float r = length(p); float a = atan(p.y, p.x); float n = texture(noise_t, vec2(a * 0.48, r * 0.55 - TIME * 0.34)).r; float m = texture(noise_t, p * 0.9 + vec2(TIME * 0.11, -TIME * 0.07)).r;
	float s = smoothstep(0.50, 0.72, n * 0.55 + m * 0.5 + (0.45 - r) * 0.65); ALBEDO = vec3(0.90, 0.985, 1.0); ALPHA = s * smoothstep(1.0, 0.55, r) * 0.78;
}
