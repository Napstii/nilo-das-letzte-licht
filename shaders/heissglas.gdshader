shader_type spatial;
#include "safe.gdshaderinc"
// Leuchtroehre: kalt milchiges Glas, beim Zuenden glimmt sie orange von den Enden her auf, heiss ist sie ganz hell
instance uniform float glut = 0.0;
varying float laengs;
void vertex() { laengs = clamp(abs(VERTEX.z) / 4.7, 0.0, 1.0); }
void fragment() {
	vec3 N = safe_n(NORMAL, VIEW); float d = clamp(dot(N, VIEW), 0.0, 1.0); float warn = smoothstep(0.0, 0.40, glut) * (1.0 - smoothstep(0.55, 0.95, glut)); float an = smoothstep(0.45, 1.0, glut);
	float enden = smoothstep(1.0 - glut * 2.6, 1.0, laengs); ALBEDO = mix(vec3(0.40, 0.48, 0.53) * mix(0.55, 1.0, d), vec3(1.0, 0.62, 0.26), an); ROUGHNESS = 0.16; METALLIC = 0.0; SPECULAR = 0.6;
	EMISSION = vec3(1.0, 0.16, 0.03) * warn * (0.15 + 1.5 * enden) + mix(vec3(1.0, 0.20, 0.03), vec3(1.0, 0.46, 0.12), d * d) * an * (0.75 + 0.55 * d);
}
