shader_type spatial;
#include "safe.gdshaderinc"
// Hintergrund und Boden der Spielhallen-Spiele: dunkle Flaeche mit leuchtendem Gitter in Weltkoordinaten
uniform vec3 col : source_color = vec3(0.1, 0.5, 1.0); uniform vec3 grund : source_color = vec3(0.012, 0.012, 0.035); uniform float mass = 2.0; uniform float lauf = 0.0; uniform float hell = 0.9;
varying vec3 w; varying vec3 nn;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; nn = abs((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	vec2 p = nn.y > 0.6 ? w.xz : (nn.x > 0.6 ? w.zy : w.xy); p = p / mass + vec2(0.0, lauf * TIME); vec2 f = abs(fract(p - 0.5) - 0.5); vec2 d = fwidth(p); vec2 l = 1.0 - smoothstep(vec2(0.012), vec2(0.012) + d * 1.5, f);
	float g = max(l.x, l.y); vec2 z = floor(p); float h = fract(sin(dot(z, vec2(12.99, 78.23))) * 43758.5); float blk = step(0.93, h) * (0.5 + 0.5 * sin(TIME * (1.0 + h * 2.0) + h * 40.0));
	ALBEDO = grund; ROUGHNESS = 0.35; METALLIC = 0.2; EMISSION = col * (g * hell / (1.0 + max(d.x, d.y) * 9.0) + blk * 0.10);
}
