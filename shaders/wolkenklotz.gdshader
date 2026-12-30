shader_type spatial;
// Datenwolke: Kloetze im MultiMesh, die langsam auf und ab gehen; tief unten glimmt es
#include "safe.gdshaderinc"
uniform sampler2D noise_t : filter_linear_mipmap;
varying float h; varying vec3 wp; varying float ferne;
void vertex() { vec3 o = MODEL_MATRIX[3].xyz; float a = textureLod(noise_t, o.xz * 0.0045 + vec2(TIME * 0.0022, TIME * 0.0013), 0.0).g, b = textureLod(noise_t, o.xz * 0.017 - vec2(TIME * 0.004, 0.0), 0.0).r; h = (a - 0.5) * 9.0 + (b - 0.5) * 3.0; VERTEX.y += h / length(MODEL_MATRIX[1].xyz); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; ferne = length(o - CAMERA_POSITION_WORLD); }
void fragment() {
	vec3 N = safe_n(NORMAL, VIEW); float k = smoothstep(-7.0, 1.5, wp.y); vec3 c = mix(vec3(0.030, 0.030, 0.090), vec3(0.20, 0.21, 0.40), k); ALBEDO = c; ROUGHNESS = 0.9; SPECULAR = 0.1;
	float puls = smoothstep(0.62, 0.80, texture(noise_t, floor(wp.xz / 6.0) * 0.031 + TIME * 0.011).g); EMISSION = mix(vec3(0.30, 0.05, 0.55), vec3(0.02, 0.30, 0.55), texture(noise_t, wp.xz * 0.006).r) * (0.55 * (1.0 - k) + 0.08 + 0.16 * puls);
}
