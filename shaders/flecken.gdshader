shader_type spatial;
render_mode blend_mix, cull_back;
// Boden unter dem Riesenbett: staubige Dielen im Dunkeln, darauf die Lichtflecken aus dem Nachtlicht. Ein Fleck = (x, z, Halbmesser, Drehung), in Metern, oertlich
uniform vec4 fl[7]; uniform sampler2D noise_t : filter_linear_mipmap; uniform vec3 hell : source_color = vec3(1.0, 0.74, 0.36); uniform float an = 1.0; uniform float greif = 0.0; uniform vec2 nilo = vec2(0.0);
varying vec3 op;
void vertex() { op = VERTEX; }
float stern(vec2 p, float r) { float w = atan(p.y, p.x), l = length(p); float z = abs(mod(w / 1.2566371 + 20.0, 1.0) - 0.5) * 2.0; return l - r * mix(0.42, 1.0, z * z * 0.55 + z * 0.45); }
void fragment() {
	vec2 p = op.xz; float px = 0.7 * (fwidth(p.x) + fwidth(p.y)); float n = texture(noise_t, p * 0.11).r, n2 = texture(noise_t, p * 0.55).g, ma = texture(noise_t, p * vec2(0.09, 1.1)).b;
	float br = 1.25; float r = floor(p.y / br); float v = fract(p.y / br); float e = min(v, 1.0 - v) * br; float fuge = 1.0 - smoothstep(0.02, 0.035 + px, e); float vx = p.x + fract(sin(r * 12.9) * 43.7) * 7.0; float q = min(fract(vx / 6.0), 1.0 - fract(vx / 6.0)) * 6.0; fuge = max(fuge, 1.0 - smoothstep(0.02, 0.035 + px, q)); fuge *= 1.0 - 0.7 * smoothstep(0.1, 0.4, px);
	vec3 holz = mix(vec3(0.13, 0.085, 0.20), vec3(0.20, 0.135, 0.29), n * 0.6 + ma * 0.5) * mix(1.0, 0.35, fuge); holz = mix(holz, vec3(0.30, 0.27, 0.36), smoothstep(0.55, 0.80, n2) * 0.35);      // Staub
	float li = 0.0, ra = 0.0;
	for (int i = 0; i < 7; i++) {
		vec2 d = p - fl[i].xy; float l = length(d), R = fl[i].z; if (R < 0.05) continue;
		float c = cos(fl[i].w), s = sin(fl[i].w); vec2 m = vec2(c * d.x - s * d.y, s * d.x + c * d.y);
		float in_ = 1.0 - smoothstep(R * 0.80, R * 1.02, l); float st = 1.0 - smoothstep(-0.05, 0.05, stern(m, R * 0.56)); li = max(li, in_ * (0.74 + 0.26 * st)); ra = max(ra, (1.0 - smoothstep(0.0, 0.06 + px, abs(l - R * 0.93))) * 0.5); li = max(li, 0.13 * exp(-max(0.0, l - R) * 1.1));
	}
	li *= an; float zu = greif * (1.0 - smoothstep(0.2, 2.3, length(p - nilo)));       // wo die Haende kommen, wird es pechschwarz
	ALBEDO = holz * (1.0 - 0.75 * zu) + holz * hell * li * 1.6; EMISSION = hell * (li * li * 0.62 + ra * li * 0.25) * (0.55 + 0.9 * (n * 0.5 + ma * 0.5)) * mix(1.0, 0.55, fuge); ROUGHNESS = 0.8; SPECULAR = 0.2;
}
