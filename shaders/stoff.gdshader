shader_type spatial;
render_mode cull_disabled;
#include "safe.gdshaderinc"
// Zeltstoff: grobes Gewebe, verwaschen, leuchtet von innen, wenn der Zirkus wach wird
uniform vec3 col : source_color = vec3(0.6, 0.06, 0.05); uniform float glut = 0.55; uniform float weht = 0.0; uniform sampler2D noise_t : filter_linear_mipmap; uniform sampler2D detail_n : filter_linear_mipmap;
global uniform float wach;
void vertex() { if (weht > 0.0) VERTEX += NORMAL * sin(TIME * 2.3 + VERTEX.x * 2.0 + VERTEX.y * 1.3) * 0.05 * weht; }
void fragment() {
	vec3 a = texture(noise_t, UV * 0.35).rgb, b = texture(noise_t, UV * vec2(5.0, 6.3)).rgb; float nah = 1.0 - smoothstep(0.02, 0.10, fwidth(UV.x) + fwidth(UV.y)); float web = 0.5 + 0.25 * nah * (sin(UV.x * 190.0) + sin(UV.y * 190.0));
	vec3 c = col * (0.70 + 0.28 * a.g + 0.20 * b.g) * (0.86 + 0.28 * web); c = mix(c, c * 1.25 + 0.025, smoothstep(0.55, 0.85, a.r)); c = mix(c * vec3(0.62, 0.56, 0.62), c, COLOR.r);
	vec2 d = texture(detail_n, UV * 1.6).rg * 2.0 - 1.0; NORMAL = safe_n(safe_n(NORMAL, VIEW) + vec3(d * 0.16, 0.0), VIEW); ALBEDO = rein3(c); ROUGHNESS = 0.93; SPECULAR = 0.15; AO = rein1(COLOR.r, 0.0, 1.0); AO_LIGHT_AFFECT = 0.4;
	EMISSION = rein3(c * vec3(1.0, 0.74, 0.46) * glut * wach * (0.55 + 0.45 * COLOR.r) * (0.8 + 0.4 * a.r)); BACKLIGHT = rein3(c * 0.35);
}
