shader_type sky;
// Nachthimmel im Inneren der Datenwolke: ohne TIME, damit die Umgebungskarte nur einmal gerechnet wird
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
float h31(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
void sky() {
	vec3 d = EYEDIR; float h = d.y; float a = atan(d.x, d.z) / 6.28318;
	vec3 c = mix(vec3(0.075, 0.035, 0.150), vec3(0.008, 0.012, 0.048), smoothstep(0.0, 0.75, h)); c += vec3(0.30, 0.055, 0.32) * exp(-abs(h) * 6.0) * (0.55 + 0.45 * sin(a * 6.28318 + 0.6)); c += vec3(0.02, 0.26, 0.38) * exp(-abs(h) * 5.0) * (0.55 + 0.45 * sin(a * 6.28318 + 3.9));
	vec2 q = floor(vec2(a * 72.0, h * 26.0)) / vec2(72.0, 26.0); float n = textureLod(noise_t, vec2(q.x * 3.0, q.y * 0.9), 2.0).g * 0.6 + textureLod(noise_t, vec2(q.x * 9.0, q.y * 2.6 + 0.3), 2.0).r * 0.4;       // Wolkenwand aus Kloetzen
	float w = smoothstep(0.0, 0.14, n - 0.36 - max(q.y, 0.0) * 0.75); vec3 wc = mix(vec3(0.045, 0.040, 0.120), vec3(0.115, 0.085, 0.235), clamp((n - 0.35) * 2.0, 0.0, 0.55)); wc += vec3(0.0, 0.03, 0.05) * smoothstep(0.55, 0.72, n); c = mix(c, wc, w * 0.42 * smoothstep(-0.2, 0.0, h + 0.1));
	if (!AT_CUBEMAP_PASS) { vec3 p = d * 150.0, id = floor(p), f = fract(p) - 0.5; float r = h31(id); float s = step(0.988, r) * step(max(abs(f.x), max(abs(f.y), abs(f.z))), 0.16) * (0.3 + 3.0 * pow(fract(r * 311.0), 5.0)); c += vec3(0.65, 0.85, 1.2) * s * (1.0 - w) * smoothstep(0.08, 0.4, h); }
	COLOR = AT_CUBEMAP_PASS ? c : c * c * vec3(1.5, 1.35, 1.25) + c * 0.16;
}
