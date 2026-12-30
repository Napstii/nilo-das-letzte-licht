shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded, shadows_disabled;
// Lichtkegel eines Scheinwerfers: vorn hell, am Rand weich
void fragment() { float f = pow(abs(dot(normalize(NORMAL), VIEW)), 1.8); float l = 1.0 - UV.y * 2.0; ALBEDO = vec3(0.65, 0.85, 1.0) * f * (0.05 + 0.10 * clamp(1.0 - UV.y * 1.6, 0.0, 1.0)); }
