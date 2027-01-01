shader_type spatial;
render_mode cull_back;
// Tinte in der grossen Wanne: fast schwarz, zaeh und blank
uniform sampler2D noise_t : filter_linear_mipmap; varying vec2 p;
void vertex() { p = VERTEX.xz; }
void fragment() {
	float a = texture(noise_t, p * 0.045 + vec2(TIME * 0.010, 0.0)).r, b = texture(noise_t, p * 0.045 + vec2(0.05, TIME * 0.010)).r, c = texture(noise_t, p * 0.045 + vec2(0.0, 0.05 - TIME * 0.008)).g;
	vec3 n = normalize(vec3((a - b) * 0.10, 1.0, (a - c) * 0.10)); ALBEDO = mix(vec3(0.020, 0.022, 0.075), vec3(0.050, 0.055, 0.17), smoothstep(0.35, 0.75, a * 0.6 + c * 0.4)); ROUGHNESS = 0.16; SPECULAR = 0.30; NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
