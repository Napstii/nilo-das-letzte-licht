shader_type canvas_item;
// Erinnerungsbild: ausgefranster Fotorand, sanfte Vignette
uniform sampler2D noise_t : repeat_enable; uniform float reveal = 0.0; uniform float zoom = 1.0;
void fragment() {
	vec2 u = (UV - 0.5) / zoom + 0.5; vec3 c = texture(TEXTURE, u).rgb; vec2 q = abs(UV - 0.5) * 2.0; float n = texture(noise_t, UV * vec2(1.6, 0.9)).g;
	float e = max(q.x, q.y) + (n - 0.5) * 0.05; float m = 1.0 - smoothstep(0.955, 0.970, e); float fr = 1.0 - smoothstep(0.915, 0.925, max(q.x, q.y));
	vec3 paper = vec3(0.91, 0.87, 0.77) * (0.9 + 0.14 * n); c *= 1.0 - 0.35 * dot(q * 0.7, q * 0.7); float r = smoothstep(0.0, 0.25, reveal * 1.25 - n * 0.9 * 0.25 - length(q) * 0.55);
	COLOR = vec4(mix(paper, mix(vec3(0.05), c, 1.0), fr), m * r);
}
