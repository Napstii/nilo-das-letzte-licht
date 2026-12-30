shader_type spatial;
#include "safe.gdshaderinc"
// Rennspiel auf Nilos kleinem Geraet: 46 x 36 dicke Punkte. zeit laeuft mit der Warte-Animation mit (9 Sekunden, Ziel bei 6,3)
instance uniform float zeit = 0.0;
float kasten(vec2 p, vec2 a, vec2 b) { vec2 s = step(a, p) * step(p, b); return s.x * s.y; }
void fragment() {
	vec2 q = floor(UV * vec2(46.0, 36.0)); float t = zeit;
	float kurve = t < 5.9 ? sin(t * 1.55 - 0.45) * 1.1 : 0.0; float f = clamp((q.y - 12.0) / 24.0, 0.0, 1.0); float tief = 1.0 / max(f, 0.03);
	vec3 c = mix(vec3(0.10, 0.03, 0.30), vec3(0.95, 0.25, 0.50), step(8.0, q.y)); c = mix(c, vec3(1.0, 0.80, 0.25), step(length(q - vec2(30.0 - kurve * 6.0, 9.0)), 4.0) * (1.0 - step(9.0, q.y) * step(1.0, mod(q.y, 2.0))));
	float fahrt = t < 6.6 ? t * 5.0 : 33.0;
	if (q.y >= 12.0) {
		float mitte = 23.0 + kurve * 11.0 * (1.0 - f) * (1.0 - f); float halb = 2.0 + f * 15.0; float x = (q.x - mitte) / halb; float streif = step(0.5, fract(tief * 0.55 + fahrt));
		c = mix(vec3(0.02, 0.30, 0.24), vec3(0.03, 0.42, 0.30), streif); if (abs(x) < 1.18) c = mix(vec3(0.95), vec3(0.85, 0.05, 0.12), streif); if (abs(x) < 1.0) c = vec3(0.10, 0.10, 0.17); if (abs(x) < 0.07 && streif > 0.5) c = vec3(0.9);
		float ziel = clamp((t - 5.7) * 1.3, 0.0, 1.0); if (t > 5.7 && t < 7.0 && abs(x) < 1.0 && abs(f - ziel) < 0.07) c = vec3(mod(q.x + q.y, 2.0)); }
	vec2 a = q - vec2(floor(23.0 - kurve * 3.0), 29.0); float gegner = fract(t * 0.42); vec2 g = q - vec2(floor(23.0 + kurve * 11.0 * (1.0 - gegner) * (1.0 - gegner) + 6.0 * gegner * sign(sin(t * 0.9) + 0.01)), floor(12.0 + gegner * 26.0)); float gr = max(1.0, floor(gegner * 4.0));
	if (t < 5.5 && kasten(g, vec2(-gr, -gr * 0.5), vec2(gr, gr * 0.5)) > 0.5) c = vec3(0.15, 0.85, 0.80);
	if (kasten(a, vec2(-4.0, 0.0), vec2(4.0, 3.0)) > 0.5) c = vec3(0.98, 0.20, 0.10); if (kasten(a, vec2(-2.0, -2.0), vec2(2.0, 0.0)) > 0.5) c = vec3(0.25, 0.75, 1.0); if (kasten(abs(a), vec2(3.0, 2.0), vec2(5.0, 4.0)) > 0.5 && a.y > 0.0) c = vec3(0.02);
	if (t > 6.4 && t < 8.4) { vec2 r = q - vec2(23.0, 9.0); float an = step(0.4, fract(t * 1.6)); float pokal = max(max(kasten(r, vec2(-5.0, -6.0), vec2(5.0, 0.0)) * step(abs(r.x), 5.0 - max(r.y + 2.0, 0.0)), kasten(r, vec2(-1.0, 0.0), vec2(1.0, 4.0))), kasten(r, vec2(-4.0, 4.0), vec2(4.0, 5.0))); c = mix(c, vec3(1.0, 0.75, 0.10) * (0.7 + 0.5 * an), pokal); }
	vec2 m = fract(UV * vec2(46.0, 36.0)) - 0.5; float px = fwidth(UV.x) * 46.0; c *= mix(1.0, 1.15 * (1.0 - smoothstep(0.36, 0.52, max(abs(m.x), abs(m.y)))), 1.0 - smoothstep(0.3, 0.8, px));
	ALBEDO = vec3(0.01); ROUGHNESS = 0.15; EMISSION = c * c * 1.7;
}
