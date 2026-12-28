shader_type spatial;
render_mode cull_back;
#include "safe.gdshaderinc"
// Erdbeermilch-Meer und Schokofluss. Karte: r = Abstand zur Kueste, g = Anteil Schokolade
uniform sampler2D wn : filter_linear_mipmap_anisotropic; uniform sampler2D shore : filter_linear, repeat_disable; uniform sampler2D noise_t : filter_linear_mipmap;
uniform vec3 tief : source_color = vec3(0.84, 0.47, 0.54); uniform vec3 flach : source_color = vec3(0.95, 0.74, 0.74); uniform vec3 schaum : source_color = vec3(0.98, 0.95, 0.93); uniform vec3 schoko : source_color = vec3(0.13, 0.055, 0.026); uniform vec4 feld = vec4(0.0, -8.0, 256.0, 0.0);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xz; float dist = length(CAMERA_POSITION_WORLD - wp); float far = smoothstep(25.0, 220.0, dist); vec2 suv = (p - feld.xy) / feld.z + 0.5; vec3 m = texture(shore, suv).rgb; float d = m.r * 24.0; if (any(lessThan(suv, vec2(0.004))) || any(greaterThan(suv, vec2(0.996)))) { d = 24.0; m.g = 0.0; }
	float ch = smoothstep(0.32, 0.68, m.g + (texture(noise_t, p * 0.07 - TIME * vec2(0.012, 0.0)).g - 0.5) * 0.55 * smoothstep(1.0, 0.4, m.g)); vec2 fl = vec2(0.030, 0.006);
	vec2 a = texture(wn, p * 0.045 + TIME * mix(vec2(0.010, 0.007), -fl, ch)).rg - 0.5, b = texture(wn, p * 0.019 - TIME * mix(vec2(0.005, 0.004), fl * 0.5, ch)).rg - 0.5; vec2 n = (a * 0.55 + b * 0.75) * mix(1.0, 0.75, ch); vec3 N = normalize(vec3(n.x * mix(0.46, 0.18, far), 1.0, n.y * mix(0.46, 0.18, far)));
	vec3 col = mix(flach, tief, smoothstep(0.5, 15.0, d)); col *= 0.94 + 0.35 * (n.x + n.y); float nz = texture(noise_t, p * 0.11 + n * 0.12).g; float wv = fract(d * 0.25 - TIME * 0.13 + nz * 0.35);
	float foam = smoothstep(0.80, 0.98, wv) * (1.0 - smoothstep(1.2, 6.0, d)) * smoothstep(0.30, 0.62, nz) + (1.0 - smoothstep(0.10, 0.85, d + nz * 0.9 - 0.35)); foam += smoothstep(0.70, 0.86, texture(noise_t, p * 0.030 + TIME * 0.004).g * 0.6 + texture(noise_t, p * 0.19).b * 0.45) * 0.35 * (1.0 - far); foam = clamp(foam, 0.0, 1.0) * (1.0 - ch);
	float sw = texture(noise_t, p * vec2(0.035, 0.12) - TIME * fl * 1.3 + n * 0.25).g; vec3 sc = schoko * (0.75 + 0.7 * sw) + vec3(0.10, 0.045, 0.02) * smoothstep(0.62, 0.80, sw);   // helle Schlieren im Kakao
	ALBEDO = mix(mix(col, schaum, foam), sc, ch); ROUGHNESS = mix(mix(mix(0.24, 0.40, far), 0.85, foam), 0.30, ch); SPECULAR = mix(0.4, 0.22, ch); NORMAL = normalize((VIEW_MATRIX * vec4(N, 0.0)).xyz); EMISSION = col * 0.07 * (1.0 - ch); ALBEDO = rein3(ALBEDO); ROUGHNESS = rein1(ROUGHNESS, 0.04, 1.0); EMISSION = max(EMISSION, vec3(0.0));
}
