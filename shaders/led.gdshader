shader_type spatial;
#include "safe.gdshaderinc"
// Kleine Kontrolllampen, blinken je nach Ort verschieden
uniform vec3 a : source_color = vec3(0.05, 1.0, 0.4); uniform vec3 b : source_color = vec3(1.0, 0.45, 0.05); global uniform float strom;
varying flat vec3 z;
void vertex() { z = floor((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz * 2.2); }
void fragment() { float h = fract(sin(dot(z, vec3(12.9898, 78.233, 37.7))) * 43758.5453); float t = floor(TIME * (0.8 + 4.0 * fract(h * 7.0)) + h * 9.0); float an = step(0.38, fract(sin(t * 3.7 + h * 91.0) * 4375.85)); vec3 c = fract(h * 13.0) < 0.72 ? a : b; ALBEDO = c * 0.12; ROUGHNESS = 0.2; EMISSION = c * (0.06 + 2.2 * an) * strom; }
