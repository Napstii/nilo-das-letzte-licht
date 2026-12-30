shader_type spatial;
#include "safe.gdshaderinc"
// Feste Bloecke aus Glitch: Farbfelder springen, kurz vor dem Verschwinden wird es hektisch (unruhe)
uniform sampler2D noise_t; uniform sampler2D zeichen : filter_nearest_mipmap; uniform float boese = 0.0; instance uniform float unruhe = 0.0; instance uniform float weg = 0.0;
varying vec3 lp; varying vec3 ln; varying flat float z;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void vertex() { z = hash(MODEL_MATRIX[3].xz + 0.1); float s = floor(TIME * 14.0); float zeile = floor(VERTEX.y * 2.0 + 0.01); if (hash(vec2(s + z, zeile)) < 0.03 + unruhe * 0.6) VERTEX.x += (hash(vec2(zeile, s)) - 0.5) * (0.12 + 0.5 * unruhe); lp = VERTEX; ln = NORMAL; }
void fragment() {
	vec3 a = abs(ln); vec2 p = a.y > 0.6 ? lp.xz : (a.x > a.z ? lp.zy : lp.xy); float s = floor(TIME * (3.0 + 14.0 * unruhe) + z * 9.0); vec2 c = floor(p / 0.325); float r = hash(c + floor(s * hash(c)) * 0.31 + z);
	if (hash(c * 1.7 + s) < weg) discard;
	vec3 k = r < 0.45 ? vec3(0.02, 0.015, 0.09) : (r < 0.66 ? vec3(0.0, 0.55, 0.9) : (r < 0.84 ? vec3(0.75, 0.0, 0.5) : (r < 0.95 ? vec3(0.20, 0.02, 0.60) : vec3(1.0, 0.85, 0.05)))); vec3 b = r < 0.5 ? vec3(0.05, 0.0, 0.0) : (r < 0.85 ? vec3(0.95, 0.02, 0.05) : vec3(1.0, 0.35, 0.0)); k = mix(k, b, boese);
	vec2 e = 1.3 - abs(p); float rnd = 1.0 - smoothstep(0.05, 0.12, min(e.x, a.y > 0.6 ? e.y : 9.0)); k = mix(k, mix(vec3(0.1, 0.9, 1.0), vec3(1.0, 0.1, 0.05), boese), rnd * 0.8 * step(boese, 0.5)); k = mix(k, vec3(1.0), unruhe * step(0.5, hash(vec2(s, z))) * 0.35);
	ALBEDO = k * 0.25; EMISSION = k * k * 1.1 + k * 0.08; ROUGHNESS = 0.25; }
