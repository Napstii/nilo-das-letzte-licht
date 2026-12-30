shader_type spatial;
// Hausfassade: Fensterraster in Modellkoordinaten, dahinter gerechnete Zimmer. COLOR.r = Verdeckung
#include "tri.gdshaderinc"
uniform vec3 wand : source_color = vec3(0.05, 0.05, 0.08); uniform vec3 licht_a : source_color = vec3(1.0, 0.62, 0.28); uniform vec3 licht_b : source_color = vec3(0.1, 0.7, 1.0); uniform vec2 feld = vec2(1.5, 2.0); uniform vec2 glas = vec2(0.78, 0.66); uniform float an = 0.55; uniform float rund = 0.0;
uniform sampler2D noise_t : filter_linear_mipmap; uniform sampler2D detail_n : filter_linear_mipmap; global uniform float strom; global uniform float glitch_k;
varying vec3 lp; varying vec3 ln; varying vec3 lk; varying flat vec3 o;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void vertex() { lp = VERTEX; ln = NORMAL; lk = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; o = MODEL_MATRIX[3].xyz; }
void fragment() {
	vec3 a = abs(ln); float seite = step(a.y, 0.6); vec3 v = normalize(lp - lk); vec2 p; vec3 r; float x;           // r = Blick in Wandkoordinaten (quer, hoch, hinein)
	if (rund > 0.5) { x = atan(lp.x, lp.z) * rund; vec3 n = normalize(vec3(ln.x, 0.0, ln.z) + 1e-5); r = vec3(dot(v, vec3(n.z, 0.0, -n.x)), v.y, -dot(v, n)); }
	else if (a.x > a.z) { x = -lp.z * sign(ln.x); r = vec3(-v.z * sign(ln.x), v.y, -v.x * sign(ln.x)); } else { x = lp.x * sign(ln.z); r = vec3(v.x * sign(ln.z), v.y, -v.z * sign(ln.z)); }
	p = vec2(x, lp.y); vec2 c = floor(p / feld), q = fract(p / feld); vec2 g = (q - 0.5) / glas + 0.5; float px = fwidth(p.x) + fwidth(p.y); vec2 rand_ = min(g, 1.0 - g) * feld * glas; float d = min(rand_.x, rand_.y); float f = smoothstep(0.0, max(0.02, px * 0.7), d) * seite; f *= 1.0 - smoothstep(0.35, 1.4, px) * 0.0;
	float h = hash(c + o.xz + sign(ln.x) * 3.0 + sign(ln.z) * 7.0 + (a.x > a.z ? 31.0 : 0.0)); float hell = step(1.0 - an, h); float band = step(0.93, hash(vec2(c.y, o.x))); hell = max(hell, band);
	vec3 fi = texture(noise_t, lp.xz * 0.6 + lp.y * 0.37).rgb; vec3 alb = wand * (0.72 + 0.55 * fi.r); float ro = 0.42, me = 0.25; vec3 em = vec3(0.0);
	float fuge = 1.0 - smoothstep(0.012, 0.03 + px, abs(q.y - 0.02) * feld.y); alb *= 1.0 - 0.7 * fuge * seite;
	if (f > 0.0) {
		vec3 lf = h * 7.0 - floor(h * 7.0) < 0.62 ? licht_a : licht_b; vec3 zi;
		if (px < 0.5) {                                      // Zimmer: Strahl gegen Waende, Boden, Decke, Rueckwand
			vec3 s = vec3(g.x, g.y, 0.0), e = r / vec3(feld * glas, 1.7); e.z = max(e.z, 0.02); vec3 t3 = vec3((e.x > 0.0 ? 1.0 - s.x : -s.x) / (abs(e.x) < 1e-4 ? 1e-4 : e.x), (e.y > 0.0 ? 1.0 - s.y : -s.y) / (abs(e.y) < 1e-4 ? 1e-4 : e.y), 1.0 / e.z); float t = min(t3.x, min(t3.y, t3.z)); vec3 z = s + e * t;
			float decke = step(t3.y, min(t3.x, t3.z)) * step(0.0, e.y), hinten = step(t3.z, min(t3.x, t3.y)); zi = lf * (0.30 + 0.5 * z.y) * (1.0 - 0.35 * z.z); zi = mix(zi, zi * 0.35, step(t3.y, min(t3.x, t3.z)) * step(e.y, 0.0)); zi += lf * decke * 1.8 * step(abs(z.x - 0.5), 0.32) * step(abs(z.z - 0.5), 0.16);
			float moe = hinten * step(z.y, 0.30 + 0.35 * hash(c + floor(z.x * 5.0))) * step(0.35, hash(c * 1.7 + floor(z.x * 5.0))); zi = mix(zi, vec3(0.02, 0.02, 0.04), moe * 0.85); float tv = hinten * step(0.75, fract(h * 23.0)) * step(abs(z.x - 0.5), 0.22) * step(abs(z.y - 0.55), 0.17); zi = mix(zi, licht_b * (0.8 + 0.5 * hash(vec2(floor(TIME * 6.0), h))), tv);
		} else zi = lf * 0.62;
		float fl = mix(1.0, step(0.3, hash(vec2(floor(TIME * 11.0), h * 91.0))), glitch_k * step(0.975, fract(h * 57.0))); em = zi * hell * 0.75 * strom * fl * f; alb = mix(alb, vec3(0.012, 0.014, 0.022), f); ro = mix(ro, 0.07, f); me = mix(me, 0.0, f); float kr = 1.0 - smoothstep(0.015, 0.03 + px, abs(g.x - 0.5) * feld.x * glas.x); em *= 1.0 - 0.85 * kr * step(0.5, fract(h * 11.0)); alb = mix(alb, wand * 0.6, kr * f * step(0.5, fract(h * 11.0)));
	}
	float ao = COLOR.r; ALBEDO = rein3(alb * mix(0.4, 1.0, ao)); AO = ao; ROUGHNESS = ro; METALLIC = me; SPECULAR = 0.6; EMISSION = max(em, vec3(0.0)); NORMAL = safe_n(NORMAL, VIEW); }
