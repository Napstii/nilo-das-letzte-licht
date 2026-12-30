shader_type spatial;
// Glitch-Ecksee: ruhiges Wasser aus grossen Kloetzen. Dunkler als alles, worauf man stehen kann, damit Plattformen und Ufer sofort auffallen.
// Glitches sind selten, langsam und werden mit jedem Licht weniger (glitch_k). UV = Mitte der Zelle, COLOR.r = Abstand zum Ufer, COLOR.g = Unterkante
render_mode cull_disabled;
#include "safe.gdshaderinc"
uniform sampler2D zeichen : filter_nearest_mipmap; uniform sampler2D noise_t : filter_linear_mipmap; global uniform float glitch_k;
varying vec3 wp; varying flat vec2 mitte; varying float hub;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float welle(vec2 c, float t) { return (sin(c.x * 0.13 + t * 0.55) * sin(c.y * 0.11 - t * 0.42) + 0.5 * sin((c.x + c.y) * 0.07 + t * 0.35)) * 0.20; }
void vertex() { mitte = vec2(UV.x, 1.0 - UV.y); hub = welle(mitte, TIME); vec3 o = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; o.y += hub * (COLOR.r * 0.7 + 0.3); wp = o; VERTEX = (inverse(MODEL_MATRIX) * vec4(o, 1.0)).xyz; }
void fragment() {
	float t = TIME; vec2 p = wp.xz; float px = fwidth(p.x) + fwidth(p.y); vec3 n = normalize(cross(dFdx(wp), dFdy(wp)) + 1e-9); n = n.y < 0.0 && abs(n.y) > 0.6 ? -n : n; float oben = step(0.6, abs(n.y)); float nah = 1.0 - smoothstep(0.06, 0.30, px);
	float gross = texture(noise_t, mitte * 0.006 + vec2(t * 0.0012, -t * 0.0008)).g; float zelle = hash(mitte);
	vec3 c = mix(vec3(0.006, 0.018, 0.085), vec3(0.008, 0.048, 0.150), smoothstep(0.30, 0.70, gross)); c *= 0.94 + 0.12 * zelle * nah; c += vec3(0.004, 0.026, 0.055) * smoothstep(-0.05, 0.30, hub);      // Wellenkaemme etwas heller
	vec2 e = abs(p - mitte); c *= 1.0 - 0.22 * smoothstep(0.93, 0.97, max(e.x, e.y)) * oben * nah;                                             // feine Fugen, nur aus der Naehe
	vec2 g = floor(p * 3.0); float gl = step(0.988, hash(g)) * pow(max(0.0, sin(t * 0.7 + hash(g + 7.0) * 40.0)), 6.0) * nah; vec3 em = vec3(0.25, 0.75, 0.85) * gl * 0.55;      // Pixelglitzern
	vec2 f = floor(p / 6.0); float zeit = t * 0.12 + hash(f) * 9.0; float da = step(0.93, hash(f + floor(zeit) * 0.37)) * smoothstep(0.0, 0.25, fract(zeit)) * (1.0 - smoothstep(0.75, 1.0, fract(zeit))) * glitch_k; float r = hash(floor(p) + floor(zeit));      // seltene Fehlerfelder, blenden langsam ein und aus
	c = mix(c, mix(vec3(0.05, 0.03, 0.16), vec3(0.16, 0.05, 0.28), r), da * oben * 0.8);
	float ufer = 1.0 - COLOR.r; em += vec3(0.02, 0.22, 0.42) * ufer * ufer * (0.55 + 0.10 * sin(t * 0.8 + p.x * 0.05)); c = mix(c * 0.7, c, oben); c = mix(c, c * 0.6, (1.0 - oben) * COLOR.g);
	ALBEDO = rein3(c); EMISSION = c * 0.55 + em; ROUGHNESS = 0.32; METALLIC = 0.0; SPECULAR = 0.35; NORMAL = safe_n((VIEW_MATRIX * vec4(n, 0.0)).xyz, VIEW);
}
