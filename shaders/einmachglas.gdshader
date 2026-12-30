shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, specular_schlick_ggx;
// Glas, das man am Rand sieht: in der Mitte klar, zur Kante hin gruenlich und dichter
void fragment() {
	float k = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	ALBEDO = mix(vec3(0.90, 0.97, 0.95), vec3(0.62, 0.80, 0.76), k);
	ROUGHNESS = 0.05;
	SPECULAR = 0.9;
	EMISSION = vec3(0.55, 0.72, 0.68) * k * 0.10;
	ALPHA = mix(0.10, 0.72, k);
}
