shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
uniform vec3 col : source_color = vec3(1.0, 0.72, 0.38); uniform float power = 1.0; uniform float along = 1.0; uniform float scroll = 0.0; uniform float ende = 0.0; uniform sampler2D noise_t;
void fragment() {
	float f = pow(clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 1.6); float n = texture(noise_t, vec2(UV.x * 3.0, UV.y * 0.8 + TIME * scroll)).r;
	float v = pow(clamp(1.0 - UV.y, 0.0, 1.0), along); v *= 1.0 - ende * smoothstep(0.26, 0.5, UV.y); ALBEDO = col * f * v * power * (0.55 + 0.75 * n);
}
