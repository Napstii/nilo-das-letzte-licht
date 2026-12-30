shader_type sky;
// Himmelsbild + Tageszeit. sky_mood: rgb = Toenung, a = Nacht (Sterne). sky_glut: rgb = Abendrot am Horizont, a = Staerke; dann steht auch der Mond am Himmel. Global, damit die Umgebungskarte nicht neu gerechnet wird.
uniform sampler2D pano : filter_linear, hint_default_black; global uniform vec4 sky_mood; global uniform vec4 sky_glut;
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
	if (sky_glut.a > 0.01) {
		float y = max(EYEDIR.y, 0.0), w = 0.5 + 0.5 * dot(normalize(EYEDIR.xz + vec2(1e-5)), normalize(vec2(-0.72, 0.52)));
		vec3 rot = sky_glut.rgb * exp(-y * 9.0) * (0.10 + 1.9 * pow(w, 3.0)) + vec3(0.62, 0.20, 0.42) * exp(-y * 4.0) * pow(w, 2.0) * 0.45 + vec3(0.05, 0.16, 0.34) * exp(-y * 2.2) * 0.55;
		float wolke = AT_CUBEMAP_PASS ? 0.5 : smoothstep(0.25, 1.1, dot(texture(pano, SKY_COORDS).rgb, vec3(0.3, 0.6, 0.1))); c += rot * sky_glut.a * mix(1.7, 3.6, wolke);
		if (!AT_CUBEMAP_PASS && LIGHT0_ENABLED) {
			vec3 m = LIGHT0_DIRECTION, u = normalize(cross(vec3(0.0, 1.0, 0.0), m)), v = cross(m, u); vec2 q = vec2(dot(EYEDIR, u), dot(EYEDIR, v)) / 0.046; float vorn = step(0.0, dot(EYEDIR, m)), r = length(q);
			float scheibe = smoothstep(1.0, 0.94, r) * vorn, flecken = 0.0; vec2 k[7] = {vec2(-0.32, 0.38), vec2(0.18, 0.52), vec2(-0.05, 0.05), vec2(0.42, 0.10), vec2(-0.50, -0.12), vec2(0.12, -0.48), vec2(-0.22, -0.58)}; float g[7] = {0.30, 0.20, 0.24, 0.17, 0.16, 0.22, 0.10};
			for (int i = 0; i < 7; i++) flecken = max(flecken, smoothstep(g[i], g[i] * 0.55, length(q - k[i] + 0.04 * sin(q.yx * 17.0 + float(i)))));
			vec3 mond = vec3(1.0, 0.95, 0.82) * (1.0 - 0.20 * flecken) * (1.0 - 0.28 * r * r) * 4.6; c = mix(c, mond, scheibe * sky_glut.a); c += vec3(0.70, 0.88, 1.35) * vorn * (0.42 * exp(-max(r - 1.0, 0.0) * 0.9) + 0.10 * exp(-max(r - 1.0, 0.0) * 0.16)) * (1.0 - scheibe) * sky_glut.a; }
	}
	COLOR = c;
}
