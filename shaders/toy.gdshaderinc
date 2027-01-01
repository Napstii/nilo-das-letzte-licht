#include "safe.gdshaderinc"
#include "wasser.gdshaderinc"
// Bemaltes Blech/Holz mit Abplatzern an den Kanten. Vertexfarbe: r = Verdeckung, g = Kante. UV = Ruhepose in Metern
uniform vec3 paint : source_color = vec3(0.2, 0.4, 0.5); uniform vec3 under : source_color = vec3(0.46, 0.44, 0.42); uniform float under_metal = 1.0;
uniform float rough = 0.38; uniform float metal = 0.0; uniform float chips = 0.5; uniform float lack = 1.0; uniform float scale = 3.0; uniform sampler2D noise_t : filter_linear_mipmap; uniform sampler2D detail_n : filter_linear_mipmap;
#ifdef FREI
#include "frei.gdshaderinc"
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
#endif
void fragment() {
#ifdef FREI
	if (!IN_SHADOW_PASS && im_weg_fest(wp, FRAGCOORD.xy, CAMERA_POSITION_WORLD)) discard;      // steht zwischen Kamera und Nilo
#endif
	vec3 n1 = texture(noise_t, UV * scale).rgb; vec3 n2 = texture(noise_t, UV * scale * 3.7 + 0.31).rgb;
	float c = COLOR.g * 1.25 + (n1.g - 0.5) * 0.95 + (n2.g - 0.5) * 0.55; float chip = smoothstep(0.98 - chips * 0.42, 1.02 - chips * 0.42, c);
	float halo = smoothstep(0.90 - chips * 0.42, 0.98 - chips * 0.42, c) - chip;
	vec3 col = paint * (0.86 + 0.28 * n1.r); col = mix(col, col * 1.45 + 0.03, halo * 0.6); vec3 u = under * (0.55 + 0.7 * n2.g); u = mix(u, vec3(0.28, 0.12, 0.05), smoothstep(0.55, 0.85, n1.r) * 0.6 * under_metal);
	float dust = (1.0 - COLOR.r) * 0.75;
	ALBEDO = mix(mix(col, u, chip), vec3(0.16, 0.13, 0.11) * paint + 0.012, dust); METALLIC = mix(metal, under_metal * 0.9, chip) * (1.0 - dust * 0.6);
	ROUGHNESS = clamp(mix(rough + (n2.r - 0.5) * 0.30 + dust * 0.35, 0.42 + n2.g * 0.25, chip), 0.08, 1.0); AO = COLOR.r; AO_LIGHT_AFFECT = 0.3; SPECULAR = 0.5;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
	CLEARCOAT = 0.65 * lack * (1.0 - chip) * (1.0 - dust); CLEARCOAT_ROUGHNESS = 0.16 + n1.b * 0.14; RIM = 0.16; RIM_TINT = 0.85;      // Lackschicht und Randlicht (PC)
#endif
	vec2 d = texture(detail_n, UV * scale * 0.7).rg * 2.0 - 1.0; NORMAL = safe_n(safe_n(NORMAL, VIEW) + vec3(d * 0.06, 0.0), VIEW); ALBEDO = rein3(ALBEDO); ROUGHNESS = rein1(ROUGHNESS, 0.04, 1.0); AO = rein1(AO, 0.0, 1.0);
	if (wasser.z > 0.01) EMISSION += rein3(ALBEDO * wellenlicht((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y));
}
