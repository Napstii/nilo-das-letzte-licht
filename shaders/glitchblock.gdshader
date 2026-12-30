shader_type spatial;
#include "safe.gdshaderinc"
// Schwebende Bloecke: oben eine helle, ruhige Flaeche mit leuchtendem Rand, damit man sie vor See und Himmel sofort erkennt. Pixel gibt es nur an den Seiten.
// Kurz vor dem Verschwinden (unruhe) blinkt der ganze Block und zerfaellt. boese = 1: rot, tut weh
uniform sampler2D noise_t; uniform sampler2D zeichen : filter_nearest_mipmap; uniform float boese = 0.0; instance uniform float unruhe = 0.0; instance uniform float weg = 0.0;
varying vec3 lp; varying vec3 ln; varying flat float z;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void vertex() { z = hash(MODEL_MATRIX[3].xz + 0.1); float s = floor(TIME * 12.0); float zeile = floor(VERTEX.y * 2.0 + 0.01); if (hash(vec2(s + z, zeile)) < unruhe * 0.5) VERTEX.x += (hash(vec2(zeile, s)) - 0.5) * 0.4 * unruhe; lp = VERTEX; ln = NORMAL; }
void fragment() {
	vec3 a = abs(ln); float oben = step(0.6, a.y) * step(0.0, ln.y); vec2 p = a.y > 0.6 ? lp.xz : (a.x > a.z ? lp.zy : lp.xy); vec2 c = floor(p / 0.325); float r = hash(c + z);
	if (hash(c * 1.7 + floor(TIME * 10.0)) < weg) discard;
	vec3 deck = mix(vec3(0.44, 0.52, 0.66), vec3(0.42, 0.05, 0.03), boese) * (0.94 + 0.12 * r); vec3 seite = mix(mix(vec3(0.07, 0.09, 0.20), vec3(0.09, 0.13, 0.27), step(0.55, r)), mix(vec3(0.10, 0.01, 0.01), vec3(0.38, 0.03, 0.02), step(0.55, r)), boese);
	vec3 k = mix(seite, deck, oben); vec2 e = 1.3 - abs(p); float rnd = 1.0 - smoothstep(0.09, 0.13, a.y > 0.6 ? min(e.x, e.y) : 9.0); vec3 licht = mix(vec3(0.10, 0.85, 1.0), vec3(1.0, 0.16, 0.03), boese);
	float blink = unruhe * (0.5 + 0.5 * sin(TIME * 12.0)); k = mix(k, vec3(1.0, 0.62, 0.15), blink * 0.7); licht = mix(licht, vec3(1.0, 0.55, 0.10), unruhe);
	ALBEDO = rein3(k); EMISSION = k * 0.22 + licht * rnd * 1.3 + vec3(0.9, 0.45, 0.08) * blink * 0.35; ROUGHNESS = 0.45; }
