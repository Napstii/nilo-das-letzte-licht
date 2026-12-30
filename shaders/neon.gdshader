shader_type spatial;
#include "safe.gdshaderinc"
// Neonroehre: heller Kern, farbiger Rand. an = 0..1, wackel = kaputter Starter
uniform vec3 col : source_color = vec3(1.0, 0.1, 0.5); uniform float staerke = 2.6; instance uniform float an = 1.0; instance uniform float wackel = 0.0; global uniform float strom; global uniform float glitch_k;
float hash(float p) { return fract(sin(p * 78.233) * 43758.5453); }
void fragment() { vec3 N = safe_n(NORMAL, VIEW); float k = pow(clamp(dot(N, VIEW), 0.0, 1.0), 1.6); float f = mix(1.0, step(0.45, hash(floor(TIME * 13.0) + wackel * 31.0)) * 0.9 + 0.1, step(0.01, wackel) * step(0.5, hash(floor(TIME * 0.7) + wackel * 7.0))); float s = an * strom * f; ALBEDO = col * 0.25 + 0.03; ROUGHNESS = 0.18; EMISSION = max(vec3(0.0), mix(col, vec3(1.0), 0.30 * k * k) * staerke * (0.55 + 0.45 * k) * s); }
