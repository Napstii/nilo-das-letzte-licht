// Holz, Stein, Putz: Triplanar im Objektraum + gebackene Verdeckung (Vertexfarbe.r)
#include "tri.gdshaderinc"
#include "wasser.gdshaderinc"
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D nrm : filter_linear_mipmap; uniform sampler2D noise_t : filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0); uniform float scale = 0.4; uniform float bump = 0.7; uniform float rough = 0.8; uniform float metal = 0.0; uniform float grime = 0.4; uniform float moss = 0.0;
varying vec3 op; varying vec3 on;
#ifdef FREI
#include "frei.gdshaderinc"
varying vec3 wp;
#endif
void vertex() {
	op = VERTEX; on = NORMAL;
#ifdef FREI
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
#endif
}
void fragment() {
#ifdef FREI
	if (!IN_SHADOW_PASS && im_weg_fest(wp, FRAGCOORD.xy, CAMERA_POSITION_WORLD)) discard;
#endif
	vec3 n = safe_n(on, vec3(0.0, 1.0, 0.0)), w = tri_w(n); vec3 p = op * scale; vec3 c = tri_s(alb, p, w).rgb * tint;
	float g = tri_s(noise_t, op * 0.13, w).g; c *= mix(1.0, 0.55 + 0.75 * g, grime);
	c = mix(c, c * vec3(0.42, 0.62, 0.22) * 1.3, moss * smoothstep(0.45, 0.75, n.y * 0.6 + g * 0.7));
	ALBEDO = c * mix(vec3(0.48, 0.44, 0.48), vec3(1.0), COLOR.r); AO = COLOR.r; AO_LIGHT_AFFECT = 0.35;
	ROUGHNESS = clamp(rough + (g - 0.5) * 0.25, 0.05, 1.0); METALLIC = metal; SPECULAR = 0.4;
	NORMAL = safe_n((VIEW_MATRIX * MODEL_MATRIX * vec4(tri_n(nrm, p, w, n, bump), 0.0)).xyz, VIEW);
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
	ALBEDO *= mix(vec3(1.0), vec3(0.94, 1.10, 1.0), METALLIC);      // Messing bleibt auch im grossen Farbraum golden
#endif
	ALBEDO = rein3(ALBEDO); ROUGHNESS = rein1(ROUGHNESS, 0.04, 1.0); AO = rein1(AO, 0.0, 1.0);
	if (wasser.z > 0.01) EMISSION += rein3(ALBEDO * wellenlicht((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y));
}
