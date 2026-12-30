shader_type spatial;
// Glitch-Ecksee: Kloetze, die springen, haengen bleiben und falsche Bilder zeigen. UV = Mitte der Zelle, COLOR.r = Abstand zum Ufer, COLOR.g = Unterkante
render_mode cull_disabled;
#include "safe.gdshaderinc"
uniform sampler2D zeichen : filter_nearest_mipmap; uniform sampler2D noise_t : filter_linear_mipmap; global uniform float glitch_k;
varying vec3 wp; varying flat vec2 mitte; varying float hub;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float welle(vec2 c, float t) { float s = floor(t * 3.0); float a = hash(floor(c / 6.0) + s * 0.37), b = hash(c * 0.5 + s * 1.7); float h = sin(c.x * 0.11 + t * 0.9) * sin(c.y * 0.13 - t * 0.7); h = floor(h * 3.0 + 0.5) / 3.0 * 0.30; if (a > 0.86) h += (b - 0.4) * 1.5; return h; }
void vertex() { mitte = vec2(UV.x, 1.0 - UV.y); float t = TIME; float r = COLOR.r * 0.8 + 0.2; float f = fract(t * 3.0); float h = mix(welle(mitte, t - 0.3333), welle(mitte, t), smoothstep(0.0, 0.25, f)); hub = h * r; vec3 o = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; o.y += hub; float s = floor(t * 7.0); if (hash(vec2(floor(mitte.y / 4.0), s)) > 0.965) o.x += (hash(vec2(s, 3.0)) - 0.5) * 2.4 * r; wp = o; VERTEX = (inverse(MODEL_MATRIX) * vec4(o, 1.0)).xyz; }
void fragment() {
	float t = TIME; float s = floor(t * 6.0); vec2 p = wp.xz; vec2 gr = floor(p / 8.0); float hg = hash(gr + floor(t * 0.8 + hash(gr) * 5.0)); vec3 n = normalize(cross(dFdx(wp), dFdy(wp)) + 1e-9); n = n.y < 0.0 && abs(n.y) > 0.6 ? -n : n; float oben = step(0.6, abs(n.y));
	float k = hg < 0.33 ? 0.25 : (hg < 0.66 ? 0.5 : 1.0); vec2 b = floor(p / k); float zeile = floor(p.y / 0.5); float ruck = step(0.90, hash(vec2(zeile, s))) * (hash(vec2(s, zeile)) - 0.5) * 6.0; b.x = floor((p.x + ruck) / k);
	float r = hash(b + floor(s * 0.5) * step(0.7, hash(b * 1.3)) * 0.13); vec3 c;
	float gross = texture(noise_t, floor(p) / 60.0 + vec2(t * 0.006, 0.0)).b;                         // grosse Farbfelder: Nachtblau, Magenta, Tuerkis
	vec3 mag = vec3(1.0, 0.02, 0.55), tue = vec3(0.0, 0.85, 1.0), dun = vec3(0.012, 0.010, 0.055);
	c = mix(dun, mix(vec3(0.05, 0.02, 0.30), vec3(0.35, 0.0, 0.42), step(0.5, fract(r * 5.0))), step(0.45, r) * 0.9); c = mix(c, tue * 0.65, step(0.66, gross) * step(0.55, r)); c = mix(c, mag * 0.85, step(gross, 0.42) * step(0.50, r)); c = mix(c, vec3(0.95, 0.90, 0.05), step(0.985, r)); c = mix(c, vec3(0.85), step(0.993, r));
	float feld = hash(floor(p / 6.0) + floor(t * 0.5 + hash(floor(p / 6.0)) * 3.0) * 0.71);
	if (feld > 0.93) { vec2 q = floor(p * 1.0); c = mix(vec3(0.0), vec3(1.0, 0.0, 0.85), mod(q.x + q.y, 2.0)); }                        // fehlendes Bild: Schachbrett
	else if (feld > 0.84) { vec2 q = p * vec2(1.4, 1.4) + vec2(0.0, -floor(t * 5.0) * 0.5); vec2 z = floor(q); float w = hash(z); vec2 uv = (vec2(floor(w * 16.0), floor(fract(w * 9.0) * 8.0)) + fract(q)) / vec2(16.0, 8.0); c = vec3(0.0, 0.03, 0.02) + vec3(0.05, 1.0, 0.45) * textureLod(zeichen, uv, 0.0).r; }
	else if (feld > 0.77) { float q = fract(floor((p.x + ruck) * 1.0) / 8.0); c = q < 0.125 ? vec3(0.8) : (q < 0.25 ? vec3(0.8, 0.8, 0.0) : (q < 0.375 ? vec3(0.0, 0.8, 0.8) : (q < 0.5 ? vec3(0.0, 0.8, 0.0) : (q < 0.625 ? vec3(0.8, 0.0, 0.8) : (q < 0.75 ? vec3(0.8, 0.0, 0.0) : (q < 0.875 ? vec3(0.0, 0.0, 0.8) : vec3(0.05))))))); c *= 0.6; }
	else if (feld > 0.70) c = vec3(hash(floor(p * 4.0) + s));                                        // Rauschen
	c *= 0.80 + 0.20 * step(0.5, fract(p.y * 4.0)); vec2 e = abs(p - mitte); float ka = smoothstep(0.90, 0.97, max(e.x, e.y)) * oben; c = mix(c, tue * 1.1, ka * 0.22); float ufer = 1.0 - COLOR.r; c += mag * ufer * 0.20 * (0.6 + 0.4 * sin(t * 2.0));
	float seite = 1.0 - oben; c = mix(c, mix(tue, mag, step(0.5, fract(wp.y * 3.0 + s * 0.2))) * 0.55 * (1.0 - COLOR.g), seite);
	c = max(vec3(0.0), mix(vec3(dot(c, vec3(0.3, 0.5, 0.2))), c, 1.35)); ALBEDO = rein3(c * 0.12); EMISSION = c * c * (0.62 + 0.15 * glitch_k + 0.7 * step(0.20, hub)) + c * 0.05; ROUGHNESS = 0.30; METALLIC = 0.0; SPECULAR = 0.25; NORMAL = safe_n((VIEW_MATRIX * vec4(FRONT_FACING ? n : n, 0.0)).xyz, VIEW);
}
