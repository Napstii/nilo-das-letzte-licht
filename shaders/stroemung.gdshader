shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_mix;
// Stroemung im Wasser: weiche helle Streifen, die in Richtung des Sogs laufen. UV.x rundherum, UV.y in Metern entlang
uniform sampler2D noise_t : repeat_enable, filter_linear_mipmap; uniform float tempo = 8.0; uniform float k = 1.0; uniform float weg = 0.0; uniform vec3 farbe : source_color = vec3(0.80, 0.97, 1.0); global uniform vec4 wasser_trueb;
varying float v_d;
void vertex() { v_d = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz); }
void fragment() {
	float a = texture(noise_t, vec2(UV.x * 2.0, UV.y * 0.035 - (TIME * tempo + weg) * 0.035)).r; float b = texture(noise_t, vec2(UV.x * 5.0 + 0.3, UV.y * 0.06 - (TIME * tempo + weg) * 0.07)).r; float s = smoothstep(0.52, 0.80, a * 0.62 + b * 0.46);
	float f = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.8); ALBEDO = farbe; ALPHA = s * f * 0.34 * k * exp(-v_d * wasser_trueb.w * 0.6) * smoothstep(1.0, 4.0, v_d);
}
