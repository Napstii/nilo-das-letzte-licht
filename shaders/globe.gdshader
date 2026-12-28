shader_type spatial;
#include "safe.gdshaderinc"
// Nilos Laternenglas. "glow" zeigt gleichzeitig seine Lebensenergie an.
uniform vec3 core : source_color = vec3(1.0, 0.72, 0.36); uniform vec3 rim : source_color = vec3(0.86, 0.33, 0.07); uniform float glow = 1.0; uniform sampler2D noise_t;
void fragment() {
	NORMAL = safe_n(NORMAL, VIEW); float f = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float flick = 0.95 + 0.05 * sin(TIME * 7.0) * sin(TIME * 4.3); float dirt = texture(noise_t, UV * 1.6).r;
	vec3 e = mix(rim * 0.62, core * 1.18, smoothstep(0.15, 0.95, f)) * mix(0.85, 1.05, dirt) * mix(0.80, 1.0, COLOR.r);
	ALBEDO = mix(vec3(0.34, 0.33, 0.29), core * 0.30, clamp(glow, 0.0, 1.0)); EMISSION = e * glow * flick * 0.92; ROUGHNESS = 0.16; SPECULAR = 0.6; AO = COLOR.r; ALBEDO = rein3(ALBEDO); ROUGHNESS = rein1(ROUGHNESS, 0.04, 1.0); AO = rein1(AO, 0.0, 1.0); EMISSION = max(EMISSION, vec3(0.0));
}
