shader_type spatial;
// Holz, Stein, Putz: Triplanar im Objektraum + gebackene Verdeckung (Vertexfarbe.r)
#include "tri.gdshaderinc"
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D nrm : filter_linear_mipmap; uniform sampler2D noise_t : filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0); uniform float scale = 0.4; uniform float bump = 0.7; uniform float rough = 0.8; uniform float metal = 0.0; uniform float grime = 0.4; uniform float moss = 0.0;
varying vec3 op; varying vec3 on;
void vertex() { op = VERTEX; on = NORMAL; }
void fragment() {
	vec3 n = normalize(on), w = tri_w(n); vec3 p = op * scale; vec3 c = tri_s(alb, p, w).rgb * tint;
	float g = tri_s(noise_t, op * 0.13, w).g; c *= mix(1.0, 0.55 + 0.75 * g, grime);
	c = mix(c, c * vec3(0.42, 0.62, 0.22) * 1.3, moss * smoothstep(0.45, 0.75, n.y * 0.6 + g * 0.7));
	ALBEDO = c * mix(vec3(0.48, 0.44, 0.48), vec3(1.0), COLOR.r); AO = COLOR.r; AO_LIGHT_AFFECT = 0.35;
	ROUGHNESS = clamp(rough + (g - 0.5) * 0.25, 0.05, 1.0); METALLIC = metal; SPECULAR = 0.4;
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(tri_n(nrm, p, w, n, bump), 0.0)).xyz);
}
