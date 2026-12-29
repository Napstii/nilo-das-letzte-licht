shader_type spatial;
#include "safe.gdshaderinc"
// Gluehlampen. an = 0..1 schaltet die ganze Kette, lauf = Lauflicht
uniform vec3 col : source_color = vec3(1.0, 0.72, 0.34); uniform float staerke = 3.4; instance uniform float an = 0.0; instance uniform float lauf = 0.35;
varying float ph;
void vertex() { vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; ph = fract((w.x + w.z) * 0.16 + w.y * 0.11); if (an < 0.05) VERTEX -= NORMAL * 0.004; }
void fragment() {
	vec3 N = safe_n(NORMAL, VIEW); float f = pow(1.0 - clamp(dot(N, VIEW), 0.0, 1.0), 2.0); float t = 1.0 - lauf * (0.5 + 0.5 * sin((TIME * 0.9 - ph) * 6.28318)); vec3 aus = mix(col * 0.10 + 0.03, vec3(0.32, 0.30, 0.30), f * 0.6);
	ALBEDO = mix(aus, col * 0.6, an); ROUGHNESS = 0.10; SPECULAR = 0.6; EMISSION = max(vec3(0.0), mix(col, vec3(1.0, 0.95, 0.85), 0.45 * (1.0 - f)) * staerke * t * an * an);
}
