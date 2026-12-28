shader_type spatial;
render_mode cull_disabled;
#include "safe.gdshaderinc"
#include "cloud.gdshaderinc"
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
// Grashalme: Wind + weichen dem Spieler aus. INSTANCE_CUSTOM.r = Farbvariation
global uniform vec3 player_pos;
uniform vec3 root : source_color = vec3(0.10, 0.20, 0.045); uniform vec3 tip_a : source_color = vec3(0.40, 0.56, 0.13); uniform vec3 tip_b : source_color = vec3(0.72, 0.66, 0.22);
varying vec3 tint;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; float h = COLOR.r; vec3 wv = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float g = sin(TIME * 1.3 + o.x * 0.22 + o.z * 0.31) * 0.5 + 0.5; vec2 wind = vec2(0.8, 0.35) * (g * g * 0.20 + 0.035 * sin(TIME * 4.7 + o.x * 2.1 + o.z * 1.7));
	vec3 d = o - player_pos; float near = (1.0 - smoothstep(0.25, 1.15, length(d.xz))) * step(abs(d.y), 1.3); vec2 push = normalize(d.xz + 0.0001) * near * 0.42;
	wv.xz += (wind + push) * h * h; wv.y -= near * h * 0.20;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wv, 1.0)).xyz; NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	tint = mix(root, mix(tip_a, tip_b, INSTANCE_CUSTOM.r), h * h * 0.7 + h * 0.3) * (0.85 + 0.45 * g * h) * cloud_shade(noise_t, o.xz);
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
	tint *= mix(0.50, 1.10, smoothstep(0.0, 0.6, h));                       // dichter Bestand: unten dunkel
#endif
}
void fragment() { ALBEDO = tint; ROUGHNESS = 0.85; SPECULAR = 0.15; BACKLIGHT = tint * 0.5; if (!FRONT_FACING) NORMAL = -NORMAL; ALBEDO = rein3(ALBEDO); ROUGHNESS = rein1(ROUGHNESS, 0.04, 1.0); BACKLIGHT = rein3(BACKLIGHT); }
