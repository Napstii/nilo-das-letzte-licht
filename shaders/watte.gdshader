shader_type spatial;
#include "safe.gdshaderinc"
#include "frei.gdshaderinc"
// Zuckerwatte: weicher Koerper mit gezogenen Faeden; zum Rand hin franst er aus, statt hart abzubrechen
uniform vec3 lo : source_color = vec3(0.90, 0.45, 0.60); uniform vec3 hi : source_color = vec3(1.0, 0.78, 0.86); uniform sampler2D noise_t : filter_linear_mipmap; uniform float dichte = 1.0;
varying vec3 op; varying vec3 on;
varying vec3 weltp;
void vertex() { op = VERTEX; on = NORMAL; vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float t = TIME * 0.8 + w.x * 0.35 + w.z * 0.3; VERTEX += vec3(sin(t), sin(t * 1.6) * 0.4, cos(t * 0.8)) * 0.018 * smoothstep(1.5, 3.0, VERTEX.y); weltp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (!IN_SHADOW_PASS && im_weg(weltp, FRAGCOORD.xy, CAMERA_POSITION_WORLD)) discard;
	vec3 b = pow(abs(safe_n(on, vec3(0.0, 1.0, 0.0))), vec3(4.0)); b /= b.x + b.y + b.z; vec3 q = op * dichte; vec2 sx = vec2(0.42, 1.9), sg = vec2(1.3, 5.7);
	vec4 g = texture(noise_t, q.zy * sx) * b.x + texture(noise_t, q.xz * sx.yx) * b.y + texture(noise_t, q.xy * sx) * b.z, f = texture(noise_t, q.zy * sg + g.rg * 0.35) * b.x + texture(noise_t, q.xz * sg.yx + g.rg * 0.35) * b.y + texture(noise_t, q.xy * sg + g.rg * 0.35) * b.z;
	vec3 N = safe_n(NORMAL, VIEW); float fr = clamp(dot(N, VIEW), 0.0, 1.0); if (fr < (f.g * 0.75 + g.b * 0.45 - 0.30) * 0.62) discard;
	float s = g.g * 0.55 + f.g * 0.45; vec3 c = mix(lo, hi, clamp(s * 1.5 - 0.25 + 0.30 * (1.0 - fr), 0.0, 1.0)) * mix(0.66, 1.04, COLOR.r); ALBEDO = c; BACKLIGHT = c * 0.55; ROUGHNESS = 1.0; SPECULAR = 0.05; NORMAL = safe_n(N + vec3(g.r - 0.5, f.r - 0.5, 0.0) * 0.45, VIEW); AO = COLOR.r; AO_LIGHT_AFFECT = 0.25; ALBEDO = rein3(ALBEDO); ROUGHNESS = rein1(ROUGHNESS, 0.04, 1.0); AO = rein1(AO, 0.0, 1.0); BACKLIGHT = rein3(BACKLIGHT);
}
