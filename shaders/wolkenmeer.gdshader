shader_type spatial;
// Wolkenmeer im Schlummerland: Haufenwolken von oben, die langsam ziehen und in der Ferne im Dunst verschwinden
render_mode specular_disabled, diffuse_lambert_wrap;
#include "safe.gdshaderinc"
#include "traumfarben.gdshaderinc"
uniform sampler2D wolken_n : filter_linear_mipmap_anisotropic; varying vec3 wp;
vec2 u1(vec2 p) { return p / 210.0 + TIME * vec2(0.0011, 0.0006); } vec2 u2(vec2 p) { return vec2(p.y, -p.x) / 640.0 + TIME * vec2(-0.0002, 0.0004); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float g = textureLod(wolken_n, u2(wp.xz), 3.0).b, f = textureLod(wolken_n, u1(wp.xz), 2.5).b; VERTEX.y += (g - 0.55) * 15.0 + (f - 0.55) * 13.0 * smoothstep(900.0, 200.0, length(VERTEX.xz)); wp.y = VERTEX.y + MODEL_MATRIX[3].y; }
void fragment() {
	vec4 a = texture(wolken_n, u1(wp.xz)), b = texture(wolken_n, u2(wp.xz)), c3 = texture(wolken_n, wp.xz / 47.0 + TIME * vec2(0.002, -0.001)); vec2 na = a.rg * 2.0 - 1.0, nb = b.rg * 2.0 - 1.0, nc = c3.rg * 2.0 - 1.0; nb = vec2(-nb.y, nb.x);
	float fern = length(CAMERA_POSITION_WORLD.xz - wp.xz); vec3 n = normalize(vec3(na.x + nb.x * 0.55 + nc.x * 0.30, 0.62, na.y + nb.y * 0.55 + nc.y * 0.30)); float h = clamp(a.a * 0.55 + b.a * 0.30 + c3.a * 0.15, 0.0, 1.0), o = smoothstep(0.26, 0.74, h);
	vec3 t = drei(vec3(0.36, 0.40, 0.84), vec3(0.30, 0.16, 0.42), vec3(0.09, 0.11, 0.30), abend), l = drei(vec3(0.95, 0.90, 0.93), vec3(0.98, 0.76, 0.70), vec3(0.46, 0.52, 0.80), abend), c = mix(t, l, o); vec3 s = drei(vec3(0.36, 0.36, 0.52), vec3(0.26, 0.15, 0.30), vec3(0.030, 0.040, 0.110), abend);
	float weg = smoothstep(130.0, 760.0, fern); vec3 fe = horizont(zur_sonne(wp.xz - CAMERA_POSITION_WORLD.xz), abend); ALBEDO = rein3(c * (1.0 - weg)); ROUGHNESS = 1.0; EMISSION = mix(s * c * (1.0 - 0.5 * o), fe, weg); AO = mix(0.55, 1.0, o); NORMAL = safe_n((VIEW_MATRIX * vec4(n, 0.0)).xyz, VIEW); FOG = vec4(0.0, 0.0, 0.0, 0.0);
}
