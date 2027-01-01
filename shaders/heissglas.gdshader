shader_type spatial;
#include "safe.gdshaderinc"
// Leuchtroehre: kalt milchiges Glas, beim Zuenden glimmt sie orange von den Enden her auf, heiss ist sie ganz hell
instance uniform float glut = 0.0;
varying float laengs;
void vertex() { laengs = clamp(abs(VERTEX.z) / 4.7, 0.0, 1.0); }
void fragment() {
	vec3 N = safe_n(NORMAL, VIEW); float d = clamp(dot(N, VIEW), 0.0, 1.0); float warn = smoothstep(0.0, 0.40, glut) * (1.0 - smoothstep(0.55, 0.95, glut)); float an = smoothstep(0.45, 1.0, glut);
	float enden = smoothstep(1.0 - glut * 2.6, 1.0, laengs); ALBEDO = mix(vec3(0.60, 0.66, 0.69) * mix(0.55, 1.0, d), vec3(1.0, 0.94, 0.80), an); ROUGHNESS = 0.16; METALLIC = 0.0; SPECULAR = 0.6;
	EMISSION = vec3(1.0, 0.30, 0.06) * warn * (0.25 + 2.2 * enden) + vec3(1.0, 0.84, 0.58) * an * (1.6 + 1.3 * d);
}
