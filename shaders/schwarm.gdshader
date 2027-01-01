shader_type spatial;
render_mode cull_disabled;
// Fischschwarm: jeder Fisch kreist auf seiner eigenen Bahn um die Mitte. schreck = eben gehupt, dann stieben alle auseinander
uniform vec3 farbe : source_color = vec3(1.0, 0.4, 0.1); uniform vec3 weit = vec3(5.0, 1.6, 4.0); uniform float tempo = 0.5; uniform float zahl = 24.0; uniform float eng = 1.9;
instance uniform float schreck = 0.0; instance uniform float zeit = 0.0;
#include "wasser.gdshaderinc"
varying vec3 v_w;
float h_(float n) { return fract(sin(n * 57.31) * 41758.5453); }
vec3 bahn(float t, float i) { float a = t + (h_(i) - 0.5) * eng; float r = 0.72 + 0.40 * h_(i + 3.0); return vec3(cos(a) * weit.x * r, (h_(i + 5.0) - 0.5) * 2.0 * weit.y + sin(t * 2.0 + i) * 0.35, sin(a) * weit.z * r) * (1.0 + schreck * (0.5 + h_(i + 8.0))); }
void vertex() {
	float i = float(INSTANCE_ID); float t = zeit * tempo; vec3 o = bahn(t, i); vec3 v = normalize(bahn(t + 0.05, i) - o); vec3 r = normalize(cross(vec3(0.0, 1.0, 0.0), v)); vec3 u = cross(v, r); float g = 0.8 + 0.5 * h_(i + 2.0);
	vec3 q = VERTEX; q.x += sin(zeit * (9.0 + 9.0 * schreck) + i * 2.0 + q.z * 5.0) * 0.09 * smoothstep(0.15, -0.45, q.z); VERTEX = o + (r * q.x + u * q.y + v * q.z) * g; NORMAL = r * NORMAL.x + u * NORMAL.y + v * NORMAL.z; v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() { ALBEDO = farbe; ROUGHNESS = 0.34; CLEARCOAT = 0.4; EMISSION = farbe * (wellenlicht(v_w, (mat3(INV_VIEW_MATRIX) * NORMAL).y) + 0.05); }
