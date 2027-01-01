shader_type spatial;
// Unter dem Riesenbett ist es finster. Kasten von innen, rechnet mit der Tiefe des Bildes; nur wo ein Fleck vom Nachtlicht liegt, bleibt es hell
render_mode unshaded, blend_mul, cull_front, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 halb = vec3(11.9, 5.9, 7.6); uniform vec4 fl[7]; uniform mat4 hin; uniform float k_ = 1.0;
uniform sampler2D tiefe : hint_depth_texture, repeat_disable, filter_nearest;
void fragment() {
	vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(tiefe, SCREEN_UV).r, 1.0); vec3 o = (hin * vec4((INV_VIEW_MATRIX * vec4(q.xyz / q.w, 1.0)).xyz, 1.0)).xyz;
	float innen = (1.0 - smoothstep(halb.y - 0.5, halb.y, o.y)) * smoothstep(-0.3, -0.1, o.y) * (1.0 - smoothstep(halb.z - 0.02, halb.z + 0.02, abs(o.z))) * smoothstep(-halb.x - 0.05, -halb.x, o.x) * (1.0 - smoothstep(halb.x - 4.2, halb.x - 0.2, o.x));
	float li = 0.0; for (int i = 0; i < 7; i++) { float l = length(o.xz - fl[i].xy); li = max(li, 1.0 - smoothstep(fl[i].z * 0.86, fl[i].z * 1.10 + 0.45 * o.y, l)); }
	li = max(li, (1.0 - smoothstep(0.7, 2.6, length(o - vec3(0.0, 2.3, 0.0)))) * 0.85); vec3 dunkel = mix(vec3(0.13, 0.12, 0.30), vec3(0.055, 0.050, 0.16), smoothstep(0.0, 4.5, o.y));
	ALBEDO = mix(vec3(1.0), mix(dunkel, vec3(1.0), li * (1.0 - 0.10 * o.y)), innen * k_);
}
