shader_type spatial;
render_mode cull_disabled;
#include "safe.gdshaderinc"
#include "frei.gdshaderinc"
uniform sampler2D leaf : source_color, filter_linear_mipmap; uniform vec3 lo : source_color = vec3(0.45, 0.62, 0.35); uniform vec3 hi : source_color = vec3(1.25, 1.12, 0.62);
varying vec3 weltp;
void vertex() { vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float t = TIME * 1.5 + w.x * 0.5 + w.z * 0.4; VERTEX += vec3(sin(t), sin(t * 1.7) * 0.4, cos(t * 0.8)) * 0.045 + vec3(sin(TIME * 5.0 + w.x * 3.0 + w.y * 4.0)) * 0.012; weltp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (!IN_SHADOW_PASS && im_weg(weltp, FRAGCOORD.xy, CAMERA_POSITION_WORLD)) discard;
	vec4 c = texture(leaf, UV); if (c.a < 0.45) discard; if (!FRONT_FACING) NORMAL = -NORMAL;
	ALBEDO = c.rgb * mix(lo, hi, COLOR.g) * mix(0.40, 1.08, COLOR.r); BACKLIGHT = ALBEDO * 0.75; ROUGHNESS = 0.62; SPECULAR = 0.25; AO = COLOR.r; AO_LIGHT_AFFECT = 0.3; ALBEDO = rein3(ALBEDO); ROUGHNESS = rein1(ROUGHNESS, 0.04, 1.0); AO = rein1(AO, 0.0, 1.0); BACKLIGHT = rein3(BACKLIGHT);
}
