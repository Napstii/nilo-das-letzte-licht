shader_type spatial;
render_mode cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
#include "safe.gdshaderinc"
uniform sampler2D noise_t : filter_linear_mipmap; uniform vec3 col : source_color = vec3(0.80, 0.98, 0.84);
void fragment() { vec2 uv = vec2(UV.x * 3.0, UV.y * 1.6 + TIME * 1.3); float a = texture(noise_t, uv).g, b = texture(noise_t, uv * vec2(1.7, 0.8) + vec2(0.3, TIME * 0.7)).b; float f = smoothstep(0.40, 0.78, a * 0.6 + b * 0.5); float e = smoothstep(0.0, 0.25, UV.y) * smoothstep(1.0, 0.92, UV.y); ALBEDO = mix(col, vec3(1.0), f); ALPHA = (0.16 + 0.42 * f) * e; ROUGHNESS = 0.2; EMISSION = col * 0.12; ALBEDO = rein3(ALBEDO); ROUGHNESS = rein1(ROUGHNESS, 0.04, 1.0); EMISSION = max(EMISSION, vec3(0.0)); }
