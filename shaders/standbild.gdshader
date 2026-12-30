shader_type spatial;
#include "safe.gdshaderinc"
// Ueberzug fuer Angehaltenes: Zeilen wie bei einem Videorekorder auf Pause, helle Kante
render_mode unshaded, blend_add, shadows_disabled, fog_disabled, depth_draw_never;
varying vec3 wp;
void vertex() { VERTEX += NORMAL * 0.006; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float r = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 2.2); float z = step(0.5, fract(wp.y * 7.0)); float b = smoothstep(0.94, 1.0, sin(wp.y * 1.7 - TIME * 3.0));
	ALBEDO = mix(vec3(0.10, 0.55, 0.95), vec3(0.75, 0.95, 1.0), r) ; ALPHA = 0.05 + 0.10 * z + 0.60 * r + 0.30 * b; }
