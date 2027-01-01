shader_type spatial;
// Glasierte Kacheln fuer runde Raeume: an der Wand im Verband rund um die Hochachse, am Boden in Ringen um die Mitte. Alles gerechnet, daher ohne Naht
#include "safe.gdshaderinc"
#include "wasser.gdshaderinc"
uniform sampler2D noise_t : repeat_enable, filter_linear_mipmap;
uniform vec3 farbe : source_color = vec3(0.10, 0.40, 0.42); uniform vec3 farbe2 : source_color = vec3(0.92, 0.84, 0.62); uniform vec3 fuge : source_color = vec3(0.30, 0.30, 0.27);
uniform vec2 gr = vec2(0.72, 0.36); uniform float rough = 0.16; uniform float band = 9.0; uniform float band_ab = 4.0;
varying vec3 op; varying vec3 on;
void vertex() { op = VERTEX; on = NORMAL; }
float h1(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec3 n = safe_n(on, vec3(0.0, 1.0, 0.0)); float r = length(op.xz), a = atan(op.x, op.z) / TAU; bool boden = abs(n.y) > 0.7;
	float v = (boden ? r : op.y) / gr.y, reihe = floor(v), rr = boden ? (reihe + 0.5) * gr.y : 27.0, zahl = max(6.0, floor(TAU * rr / gr.x + 0.5)), u = a * zahl + 0.5 * mod(reihe, 2.0);
	vec2 f = vec2(fract(u), fract(v)), id = vec2(mod(floor(u), zahl), reihe), b = vec2(TAU * r / zahl, gr.y), d = (0.5 - abs(f - 0.5)) * b;
	vec3 quer = boden ? normalize(vec3(op.z, 0.0, -op.x)) : normalize(cross(vec3(0.0, 1.0, 0.0), n) + vec3(1e-5)), hoch = boden ? normalize(vec3(op.x, 0.0, op.z)) : vec3(0.0, 1.0, 0.0);
	float px = length(fwidth(op)), fern = smoothstep(0.03, 0.14, px); float e = mix(smoothstep(0.008 - px, 0.018 + px, min(d.x, d.y)), 0.88, fern);
	float h = h1(id), h2 = h1(id + 17.3), h3 = h1(id + 41.9); float streif = mod(reihe - band_ab, band); bool zier = boden ? (streif < 0.5 || (streif > 1.5 && streif < 2.5 && mod(id.x, 4.0) < 1.5)) : streif < 0.5;
	vec3 c = mix(farbe, farbe2, zier ? 1.0 : 0.0) * mix(0.74, 1.16, mix(h, 0.5, fern * 0.7)); c = mix(c, c * vec3(0.82, 1.05, 1.18), h2 * 0.5);
	float g = texture(noise_t, (boden ? op.xz : vec2(a * 170.0, op.y)) * 0.09).g; c *= mix(0.66, 1.10, g); c = mix(fuge, c, e);
	vec2 k = (0.5 - f) * b; vec2 kante = vec2(smoothstep(0.045, 0.0, d.x) * -sign(k.x), smoothstep(0.045, 0.0, d.y) * -sign(k.y)) * 0.55 + (vec2(h2, h3) - 0.5) * 0.05 + k * -0.10; kante *= 1.0 - fern;
	n = safe_n(n + quer * kante.x + hoch * kante.y, n);
	ALBEDO = rein3(c * mix(vec3(0.46, 0.46, 0.52), vec3(1.0), COLOR.r)); AO = rein1(COLOR.r, 0.0, 1.0); AO_LIGHT_AFFECT = 0.35; ROUGHNESS = rein1(mix(0.85, rough + g * 0.14, e), 0.05, 1.0); METALLIC = 0.0; SPECULAR = 0.55;
	NORMAL = safe_n((VIEW_MATRIX * MODEL_MATRIX * vec4(n, 0.0)).xyz, VIEW);
	if (wasser.z > 0.01) EMISSION = rein3(ALBEDO * wellenlicht((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y));
}
