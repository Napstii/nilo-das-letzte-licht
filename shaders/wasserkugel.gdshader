shader_type spatial;
render_mode cull_disabled, depth_draw_never, shadows_disabled;
// Kugel aus Wasser: wabbelt leicht, am Rand kraeftig, in der Mitte fast klar
#include "safe.gdshaderinc"
uniform sampler2D noise_t : filter_linear_mipmap; varying vec3 op;
void vertex() { op = VERTEX; float t = TIME * 1.7 + MODEL_MATRIX[3].x; VERTEX += NORMAL * 0.022 * (sin(VERTEX.x * 5.0 + t) + sin(VERTEX.y * 6.0 - t * 1.3) + sin(VERTEX.z * 5.5 + t * 0.8)); }
void fragment() {
	vec3 N = safe_n(FRONT_FACING ? NORMAL : -NORMAL, VIEW); vec3 w = vec3(texture(noise_t, op.xy * 0.5 + TIME * 0.03).rg - 0.5, 0.0) * 0.5; N = safe_n(N + w, VIEW); float r = pow(1.0 - clamp(dot(N, VIEW), 0.0, 1.0), 2.2);
	ALBEDO = mix(vec3(0.05, 0.42, 0.52), vec3(0.45, 0.85, 0.92), r); ALPHA = mix(0.20, 0.72, r) * (FRONT_FACING ? 1.0 : 0.5); ROUGHNESS = 0.04; SPECULAR = 0.8; EMISSION = vec3(0.02, 0.12, 0.15) * (0.4 + r); NORMAL = N;
}
