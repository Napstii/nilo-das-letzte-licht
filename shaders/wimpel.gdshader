shader_type spatial;
render_mode cull_disabled;
#include "safe.gdshaderinc"
// Wimpel im Wind: unten schlagen sie weiter aus als oben an der Schnur
varying vec3 f;
void vertex() { vec3 w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz; float t = TIME * 2.4 + w.x * 0.8 + w.z * 0.6; float k = -VERTEX.y; VERTEX.z += k * (0.30 * sin(t) + 0.16 * sin(t * 2.7 + VERTEX.x * 6.0)); NORMAL = normalize(vec3(0.0, 0.30 * cos(t), 1.0)); f = COLOR.rgb; }
void fragment() { ALBEDO = f * (0.85 + 0.15 * step(0.0, UV.x)); ROUGHNESS = 0.8; SPECULAR = 0.2; BACKLIGHT = f * 0.45; NORMAL = safe_n(FRONT_FACING ? NORMAL : -NORMAL, VIEW); }
