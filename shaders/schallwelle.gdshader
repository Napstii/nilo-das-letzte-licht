shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_add, fog_disabled;
// Schallring der Blubberhupe: eine duenne Kugelschale, nur am Umriss und an zwei Ringen zu sehen
uniform float k = 0.0;
uniform float nass = 1.0;
void fragment() {
	float f = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	float rand_ = pow(f, 5.0) * 0.55 + pow(f, 16.0) * 0.9;
	float ring = smoothstep(0.035, 0.0, abs(UV.y - 0.5)) * 0.55 * (0.6 + 0.4 * sin(UV.x * 120.0));
	float a = (rand_ + ring) * pow(1.0 - k, 1.3);
	ALBEDO = mix(vec3(1.0, 0.86, 0.55), vec3(0.72, 0.95, 1.0), nass) * a * 0.55;
	ALPHA = clamp(a, 0.0, 1.0);
}
