shader_type sky;
// Himmelsbild + Tageszeit. sky_mood: rgb = Toenung, a = Nacht (Sterne). Global, damit die Umgebungskarte nicht neu gerechnet wird.
uniform sampler2D pano : filter_linear, hint_default_black; global uniform vec4 sky_mood;
float h31(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
void sky() {
	vec3 c = texture(pano, SKY_COORDS).rgb;
	if (!AT_CUBEMAP_PASS) {
		float n = sky_mood.a, l = dot(c, vec3(0.25, 0.6, 0.15)); c *= mix(1.0, min(1.0, 1.05 / max(l, 0.001)), smoothstep(0.02, 0.30, n)); l = min(l, mix(1e3, 1.05, smoothstep(0.02, 0.30, n))); c = mix(c, vec3(min(l, 1.6)), n * 0.75) * sky_mood.rgb;
		if (n > 0.01) {
			vec3 q = EYEDIR * 150.0, id = floor(q), f = fract(q) - 0.5; float r = h31(id); vec3 o = (vec3(h31(id + 7.0), h31(id + 13.0), h31(id + 29.0)) - 0.5) * 0.5;
			float s = step(0.985, r) * smoothstep(0.20, 0.02, length(f - o)) * (0.4 + 8.0 * pow(fract(r * 311.0), 5.0)); c += vec3(0.85, 0.92, 1.1) * s * n * smoothstep(0.03, 0.30, EYEDIR.y) * (1.0 - smoothstep(0.55, 1.1, l)) * 2.4;
		}
	}
	COLOR = c;
}
