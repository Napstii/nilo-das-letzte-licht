shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded, shadows_disabled;
// Hologramm: Rand hell, Zeilen wandern nach oben
uniform vec3 col : source_color = vec3(0.1, 0.8, 1.0); uniform float staerke = 1.0; instance uniform float an = 1.0; global uniform float strom;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() { float f = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 1.6); float z = 0.65 + 0.35 * step(0.5, fract(wp.y * 9.0 - TIME * 1.3)); float w = 0.9 + 0.1 * sin(TIME * 23.0 + wp.x); ALBEDO = col * (0.10 + 0.9 * f) * z * w * staerke * an * strom; }
