shader_type spatial;
render_mode unshaded, blend_add, cull_front, shadows_disabled, fog_disabled, depth_draw_never;
uniform float k = 0.0;
void fragment() { float r = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 3.0); ALBEDO = vec3(0.35, 0.80, 1.0); ALPHA = r * (1.0 - k) * (1.0 - k) * 0.9; }
