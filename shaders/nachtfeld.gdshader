shader_type spatial;
// Unter dem Nachtschirm: Alles, was im Umkreis liegt, wird in Nachtblau getaucht. Kugel von innen, rechnet mit der Tiefe des Bildes
render_mode unshaded, blend_mul, cull_front, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
global uniform vec4 nacht;
uniform sampler2D tiefe : hint_depth_texture, repeat_disable, filter_nearest;
void fragment() {
	vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(tiefe, SCREEN_UV).r, 1.0); vec3 wp = (INV_VIEW_MATRIX * vec4(q.xyz / q.w, 1.0)).xyz; float l = distance(wp, nacht.xyz);
	float k = 1.0 - smoothstep(nacht.w - 0.55, nacht.w, l); vec3 dunkel = mix(vec3(0.44, 0.44, 0.74), vec3(0.085, 0.11, 0.34), smoothstep(0.5, 5.5, l)); ALBEDO = mix(vec3(1.0), dunkel, k);
}
