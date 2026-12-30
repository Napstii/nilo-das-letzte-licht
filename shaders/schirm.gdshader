shader_type spatial;
#include "safe.gdshaderinc"
// Bildschirm aus Leuchtpunkten. bild = Feld im Bilderbogen (8 x 4), takt > 0 blaettert weiter
uniform sampler2D bogen : source_color, filter_linear_mipmap_anisotropic; uniform vec2 raster = vec2(8.0, 4.0); uniform vec2 punkte = vec2(96.0, 96.0); uniform float staerke = 1.5; instance uniform float bild = 0.0; instance uniform float takt = 0.0; instance uniform float zahl = 1.0; instance uniform float weit = 1.0; instance uniform float an = 1.0; global uniform float strom; global uniform float glitch_k;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
vec3 hol(vec2 u, float n, vec2 dx, vec2 dy) { n = floor(n + 0.5); vec2 f = vec2(mod(n, raster.x), floor(n / raster.x)); u = clamp(u, 0.004, 0.996); vec2 m = 1.0 / raster; return textureGrad(bogen, (f + u) * m, dx * m, dy * m).rgb; }
void fragment() {
	vec2 u = UV; vec2 dx = dFdx(u), dy = dFdy(u); vec2 q = u * punkte; float px = max(length(dx * punkte), length(dy * punkte)); vec2 e = (floor(q) + 0.5) / punkte; float nah = 1.0 - smoothstep(0.35, 0.9, px); u = mix(u, e, nah);
	float n = bild, t = TIME; if (takt > 0.0) { float s = t / takt; n += weit * mod(floor(s), zahl); float w = fract(s); float b = step(hash(vec2(floor(u.y * 24.0), floor(s))) * 0.06, w); if (b < 0.5) n = bild + weit * mod(floor(s) - 1.0, zahl); }
	float st = step(0.985, hash(vec2(floor(t * 8.0), floor(u.y * 14.0)))) * glitch_k; vec3 c = vec3(hol(u + vec2(st * 0.10, 0.0), n, dx, dy).r, hol(u, n, dx, dy).g, hol(u - vec2(st * 0.10, 0.0), n, dx, dy).b);
	vec2 m = fract(q) - 0.5; float p = mix(1.0, 1.35 * (1.0 - smoothstep(0.30, 0.50, max(abs(m.x), abs(m.y)))), nah); c = c * c * (0.6 + 0.4 * c); c *= p * (0.93 + 0.07 * sin(u.y * 9.0 - t * 5.0));
	ALBEDO = vec3(0.012); ROUGHNESS = 0.20; SPECULAR = 0.5; EMISSION = max(vec3(0.0), c * staerke * an * strom); }
