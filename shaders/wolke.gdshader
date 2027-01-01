shader_type spatial;
// Wolkenballen: Haufenwolke mit weich ausgefranstem Rand, oben warm, unten fliederfarben
render_mode diffuse_lambert_wrap, specular_disabled;
#include "safe.gdshaderinc"
#include "traumfarben.gdshaderinc"
#include "frei.gdshaderinc"
uniform sampler2D noise_t : filter_linear_mipmap; uniform sampler2D wolken_n : filter_linear_mipmap; uniform vec3 hell : source_color = vec3(0.98, 0.95, 0.96); uniform vec3 dunkel : source_color = vec3(0.60, 0.60, 0.95); uniform float franse = 1.0;
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	if (!IN_SHADOW_PASS && im_weg(wp, FRAGCOORD.xy, CAMERA_POSITION_WORLD)) discard;
	vec3 b = pow(abs(normalize(wn)), vec3(4.0)); b /= b.x + b.y + b.z; vec3 q = wp / 27.0; vec4 a1 = texture(wolken_n, q.zy), a2 = texture(wolken_n, q.xz), a3 = texture(wolken_n, q.xy); vec3 dn = vec3(0.0, a1.g * 2.0 - 1.0, a1.r * 2.0 - 1.0) * b.x + vec3(a2.r * 2.0 - 1.0, 0.0, a2.g * 2.0 - 1.0) * b.y + vec3(a3.r * 2.0 - 1.0, a3.g * 2.0 - 1.0, 0.0) * b.z; float kn = a1.a * b.x + a2.a * b.y + a3.a * b.z; vec3 q2 = wp * 0.34; float f = texture(noise_t, q2.zy).g * b.x + texture(noise_t, q2.xz).g * b.y + texture(noise_t, q2.xy).g * b.z;
	vec3 N = safe_n(NORMAL, VIEW); float fr = clamp(dot(N, VIEW), 0.0, 1.0); if (fr < ((1.0 - kn) * 0.55 + f * 0.45 - 0.22) * 0.75 * franse) discard;
	vec3 n = normalize(wn + dn * 0.70); float oben = smoothstep(-0.55, 0.85, n.y), t = smoothstep(0.25, 0.70, kn); vec3 c = mix(dunkel, hell, oben) * mix(0.78, 1.0, t) * mix(0.70, 1.0, COLOR.r); ALBEDO = rein3(c); ROUGHNESS = 1.0; AO = COLOR.r * mix(0.7, 1.0, t); AO_LIGHT_AFFECT = 0.25;
	vec3 s = drei(vec3(0.36, 0.34, 0.50), vec3(0.34, 0.13, 0.20), vec3(0.035, 0.045, 0.130), abend); EMISSION = s * c * mix(1.0, 0.35, oben) * (0.75 + 0.5 * (1.0 - fr)); NORMAL = safe_n((VIEW_MATRIX * vec4(n, 0.0)).xyz, VIEW);
}
