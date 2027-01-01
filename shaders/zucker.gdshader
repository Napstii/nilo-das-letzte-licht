shader_type spatial;
#include "safe.gdshaderinc"
#include "wasser.gdshaderinc"
// Bonbon, Guss, Gelee, Schokolade: durchscheinender Rand, Lackglanz, wahlweise mit Zucker bestreut (grain) oder wabbelnd (wob)
uniform vec3 col : source_color = vec3(0.8, 0.2, 0.3); uniform float rough = 0.16; uniform float trans = 0.4; uniform float grain = 0.0; uniform float coat = 0.8; uniform float wob = 0.0; uniform float wieg = 0.0;
uniform sampler2D noise_t : filter_linear_mipmap; uniform sampler2D detail_n : filter_linear_mipmap;
void vertex() { if (wob > 0.0) { vec3 o = MODEL_MATRIX[3].xyz; float h = max(VERTEX.y, 0.0); VERTEX.xz += vec2(sin(TIME * 3.1 + o.x), cos(TIME * 2.7 + o.z)) * h * h * 0.035 * wob; VERTEX.xz *= 1.0 + 0.02 * wob * sin(TIME * 4.3 + o.x * 2.0 + h * 3.0); }
	if (wieg > 0.0) { vec3 o = MODEL_MATRIX[3].xyz; float h = max(VERTEX.y, 0.0); float a = TIME * 0.85 + o.x * 0.31 + o.z * 0.23; VERTEX.xz += vec2(sin(a + h * 0.50), cos(a * 0.77 + h * 0.42)) * (h * h / (h + 3.0)) * 0.085 * wieg; VERTEX += NORMAL * sin(TIME * 2.3 + h * 2.1 + VERTEX.x * 3.0) * 0.012 * wieg * min(h, 1.0); } }
void fragment() {
	vec3 n = texture(noise_t, UV * 0.9).rgb; vec3 f = texture(noise_t, UV * 9.0).rgb; vec3 N = safe_n(NORMAL, VIEW); float r = pow(1.0 - clamp(dot(N, VIEW), 0.0, 1.0), 1.8);
	vec3 k = col * (0.86 + 0.26 * n.r); vec3 inner = k * k * 0.55 + k * 0.42; vec3 lit = k * 1.22 + 0.035;             // innen satt, am Rand leuchtet das Licht durch
	vec3 c = mix(k, mix(inner, lit, r), trans); float sug = smoothstep(0.52, 0.72, f.g) * grain; c = mix(c, c * 0.7 + vec3(0.30), sug * 0.55);
	ALBEDO = c * mix(vec3(0.50, 0.42, 0.45), vec3(1.0), COLOR.r); AO = COLOR.r; AO_LIGHT_AFFECT = 0.3; SPECULAR = 0.5;
	ROUGHNESS = clamp(rough + (n.g - 0.5) * 0.10 + sug * 0.4 + (1.0 - COLOR.r) * 0.2, 0.05, 1.0); BACKLIGHT = k * trans * 0.55;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
	CLEARCOAT = coat * (1.0 - sug); CLEARCOAT_ROUGHNESS = 0.10 + n.b * 0.10; RIM = 0.18 * trans; RIM_TINT = 0.7;
#endif
	vec2 d = texture(detail_n, UV * (1.4 + grain * 7.0)).rg * 2.0 - 1.0; NORMAL = safe_n(N + vec3(d * (0.05 + 0.40 * grain), 0.0), VIEW); ALBEDO = rein3(ALBEDO); ROUGHNESS = rein1(ROUGHNESS, 0.04, 1.0); AO = rein1(AO, 0.0, 1.0); BACKLIGHT = rein3(BACKLIGHT);
	if (wasser.z > 0.01) EMISSION += rein3(ALBEDO * wellenlicht((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y));
}
