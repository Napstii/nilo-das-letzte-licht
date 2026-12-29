shader_type spatial;
render_mode cull_back;
#include "safe.gdshaderinc"
// Meer: Tiefe und Brandung kommen aus einer Kuesten-Distanzkarte, daher ohne teuren Tiefenpuffer
uniform sampler2D wn : filter_linear_mipmap_anisotropic; uniform vec2 mitte = vec2(10.0, -66.0); uniform sampler2D shore : filter_linear, repeat_disable; uniform sampler2D noise_t : filter_linear_mipmap;
uniform vec3 deep : source_color = vec3(0.008, 0.085, 0.145); uniform vec3 mid : source_color = vec3(0.015, 0.27, 0.32); uniform vec3 shallow : source_color = vec3(0.26, 0.62, 0.54); uniform vec3 foam_c : source_color = vec3(0.93, 0.95, 0.92);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xz; float dist = length(CAMERA_POSITION_WORLD - wp); float far = smoothstep(25.0, 220.0, dist);
	vec2 a = texture(wn, p * 0.055 + TIME * vec2(0.012, 0.008)).rg - 0.5, b = texture(wn, p * 0.021 - TIME * vec2(0.006, 0.0045)).rg - 0.5, c = texture(wn, p * 0.17 + TIME * vec2(-0.02, 0.025)).rg - 0.5;
	vec2 n = a * 0.55 + b * 0.75 + c * 0.35 * (1.0 - far); vec3 N = normalize(vec3(n.x * mix(0.62, 0.22, far), 1.0, n.y * mix(0.62, 0.22, far)));
	vec2 suv = (p - mitte) / 256.0 + 0.5; float d = texture(shore, suv + n * 0.004).r * 24.0; if (any(lessThan(suv, vec2(0.0))) || any(greaterThan(suv, vec2(1.0)))) d = 24.0;
	vec3 col = mix(shallow, mid, smoothstep(0.2, 4.0, d)); col = mix(col, deep, smoothstep(3.0, 17.0, d)); col *= 0.9 + 0.5 * (n.x + n.y);
	float nz = texture(noise_t, p * 0.11 + n * 0.12).g; float wv = fract(d * 0.27 - TIME * 0.16 + nz * 0.35);
	float foam = smoothstep(0.80, 0.98, wv) * (1.0 - smoothstep(1.2, 5.5, d)) * smoothstep(0.30, 0.62, nz) + (1.0 - smoothstep(0.15, 0.95, d + nz * 0.9 - 0.35));
	foam += smoothstep(0.70, 0.86, texture(noise_t, p * 0.030 + TIME * 0.004).g * 0.6 + texture(noise_t, p * 0.19).b * 0.45) * 0.30 * (1.0 - far); foam = clamp(foam, 0.0, 1.0);
	ALBEDO = mix(col, foam_c, foam); ROUGHNESS = mix(mix(0.10, 0.30, far), 0.85, foam); SPECULAR = 0.55; METALLIC = 0.0; NORMAL = normalize((VIEW_MATRIX * vec4(N, 0.0)).xyz);
	EMISSION = col * 0.10 * (1.0 - foam); ALBEDO = rein3(ALBEDO); ROUGHNESS = rein1(ROUGHNESS, 0.04, 1.0); EMISSION = max(EMISSION, vec3(0.0));
}
