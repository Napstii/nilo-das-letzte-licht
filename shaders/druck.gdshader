shader_type spatial;
// Bedruckter Stoff fuer Kissen, Decken und Figuren im Schlummerland. UV = Ruhepose in Metern, Farbe.r = Verdeckung, .g = Kante
#include "safe.gdshaderinc"
#include "frei.gdshaderinc"
uniform float art = 0.0;          // 0 uni, 1 Punkte, 2 Streifen, 3 Karo, 4 Bluemchen, 5 Cord, 6 Sterne, 7 Strick, 8 Satin, 9 Locken
uniform vec3 a : source_color = vec3(0.5); uniform vec3 b : source_color = vec3(0.9); uniform float mass = 0.3; uniform float glanz = 0.0; uniform sampler2D noise_t : filter_linear_mipmap;
uniform float nachtglanz = 0.0;     // leuchtet unter dem Nachtschirm nach
global uniform vec4 nacht;
uniform float nur_nacht = 0.0;      // Rodelbahn: 1 = nur unter dem Nachtschirm da, -1 = nur ausserhalb
float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 q = UV / mass; float px = 0.7 * (fwidth(q.x) + fwidth(q.y)) + 1e-4; float nah = 1.0 - smoothstep(0.25, 0.9, px); vec3 c = a; vec2 un = vec2(0.0); float ro = 0.95; vec3 n1 = texture(noise_t, UV * 1.3).rgb, n2 = texture(noise_t, UV * 7.0).rgb;
	if (art < 0.5) { }
	else if (art < 1.5) { vec2 g = fract(q) - 0.5, h = fract(q + 0.5) - 0.5; float m = max(1.0 - smoothstep(0.23 - px, 0.23 + px, length(g)), 1.0 - smoothstep(0.23 - px, 0.23 + px, length(h))); c = mix(a, b, mix(0.33, m, nah)); }
	else if (art < 2.5) { float s = abs(fract(q.x) - 0.5); float m = max(smoothstep(0.30 - px, 0.30 + px, s), (1.0 - smoothstep(0.03 - px, 0.03 + px, abs(s - 0.18)))); c = mix(b, a, mix(0.45, m, nah)); }
	else if (art < 3.5) { vec2 s = smoothstep(vec2(0.25 - px), vec2(0.25 + px), abs(fract(q) - 0.5)); c = mix(b, a, mix(0.5, 0.5 * (s.x + s.y), nah)); }
	else if (art < 4.5) { vec2 z = floor(q), g = fract(q) - 0.5; float r = hash(z + 3.0) * 6.283; g -= vec2(sin(r), cos(r)) * 0.12; float w = atan(g.y, g.x) + r, l = length(g); float bl = 1.0 - smoothstep(-px, px, l - 0.19 - 0.08 * cos(w * 5.0)); c = mix(a, b, bl * nah + 0.2 * (1.0 - nah)); c = mix(c, vec3(0.86, 0.50, 0.12), (1.0 - smoothstep(0.075 - px, 0.075 + px, l)) * nah); }
	else if (art < 5.5) { float s = sin(q.x * 6.283); c = a * (0.88 + 0.16 * s * nah); un.x += cos(q.x * 6.283) * 0.55 * nah; }
	else if (art < 6.5) { vec2 z = floor(q), g = fract(q) - 0.5; float r = hash(z + 1.0) * 6.283; g -= vec2(sin(r), cos(r)) * 0.13; float w = atan(g.y, g.x) + r, l = length(g), z5 = abs(mod(w / 1.2566371 + 20.0, 1.0) - 0.5) * 2.0; c = mix(a, b, (1.0 - smoothstep(-px, px, l - mix(0.12, 0.28, z5 * z5 * 0.6 + z5 * 0.4))) * nah + 0.12 * (1.0 - nah)); }
	else if (art < 7.5) { vec2 z = q; float r = fract(z.x); float si = r < 0.5 ? 1.0 : -1.0; float s = abs(fract(z.x * 2.0) - 0.5) * 2.0; float v = fract(z.y + si * (r - 0.5) * 1.6); float m = (1.0 - s * s) * (0.55 + 0.45 * sin(v * 6.283)); c = mix(a * 0.45, a * 1.12, mix(0.7, m, nah)); c = mix(c, b, 0.12 * n2.r); un += vec2((fract(z.x * 2.0) - 0.5) * 1.1, cos(v * 6.283) * 0.4) * nah; }
	else if (art < 8.5) { float s = texture(noise_t, UV * vec2(0.45, 0.12)).g; c = a * (0.78 + 0.5 * s); ro = 0.36; }
	else { float l = texture(noise_t, UV / mass * 0.9).g, k = texture(noise_t, UV / mass * 2.3 + 0.3).r; float m = smoothstep(0.28, 0.72, l * 0.6 + k * 0.45); c = mix(a * 0.62, b, m); un += vec2(l - 0.5, k - 0.5) * 1.5; ro = 1.0; }
	float web = (sin(UV.x * 900.0) * sin(UV.y * 900.0)) * (1.0 - smoothstep(0.001, 0.0035, fwidth(UV.x))); c *= (0.86 + 0.20 * n1.g + 0.08 * n2.g) * (1.0 + web * 0.10); c = mix(c, c * 1.22 + 0.015, smoothstep(0.3, 0.9, COLOR.g) * 0.7);
	vec3 N = safe_n(NORMAL, VIEW); float f = pow(1.0 - clamp(dot(N, VIEW), 0.0, 1.0), 3.0); vec3 flaum = mix(c * 1.5 + 0.06, vec3(1.0, 0.96, 0.95), 0.25); c = mix(c, flaum, f * (art > 7.5 && art < 8.5 ? 0.12 : 0.42)); ALBEDO = rein3(c * mix(vec3(0.42, 0.34, 0.50), vec3(1.0), COLOR.r));
	NORMAL = safe_n(N + vec3(un * 0.30 + (n1.rg - 0.5) * 0.22 + (n2.rg - 0.5) * 0.12, 0.0), VIEW); ROUGHNESS = rein1(ro - glanz * 0.4, 0.05, 1.0); SPECULAR = 0.2 + glanz * 0.4; AO = rein1(COLOR.r, 0.0, 1.0); AO_LIGHT_AFFECT = 0.35;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
	RIM = 0.10; RIM_TINT = 0.8;
#endif
	if (nachtglanz > 0.0) EMISSION = c * nachtglanz * (1.0 - smoothstep(nacht.w - 0.9, nacht.w, distance(wp, nacht.xyz)));
	if (nur_nacht != 0.0) { float saum = (nacht.w - distance(wp, nacht.xyz)) * nur_nacht - 0.35 + 0.22 * sin(wp.x * 5.0 + wp.z * 3.0) * sin(wp.z * 6.0 + wp.y * 4.0); if (saum < 0.0) discard; EMISSION += vec3(1.0, 0.72, 0.30) * 2.2 * (1.0 - smoothstep(0.0, 0.28, saum)) * step(0.6, nacht.w) + c * 0.35 * step(0.0, nur_nacht); }
	if (!IN_SHADOW_PASS && im_weg_fest(wp, FRAGCOORD.xy, CAMERA_POSITION_WORLD)) discard;
}
