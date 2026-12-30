shader_type spatial;
#include "safe.gdshaderinc"
// Foerderband: UV.y in Metern laengs, lauf = zurueckgelegter Weg
uniform sampler2D noise_t : filter_linear_mipmap; instance uniform float lauf = 0.0;
void fragment() { float y = UV.y - lauf; float s = fract(y / 0.5); float r = smoothstep(0.0, 0.10, s) * (1.0 - smoothstep(0.88, 0.98, s)); float px = fwidth(UV.y); float pf = abs(UV.x - 0.5) * 1.6; float v = fract((y + pf) / 2.0); float pfeil = smoothstep(0.40, 0.42, v) * (1.0 - smoothstep(0.62, 0.64, v)) * step(abs(UV.x - 0.5), 0.36) * (1.0 - smoothstep(0.1, 0.5, px)); vec3 n = texture(noise_t, vec2(UV.x, y * 0.4)).rgb;
	ALBEDO = mix(vec3(0.030, 0.030, 0.036), vec3(0.07, 0.07, 0.08), r) * (0.75 + 0.5 * n.r); ALBEDO = mix(ALBEDO, vec3(0.9, 0.35, 0.02), pfeil); EMISSION = vec3(1.0, 0.28, 0.0) * pfeil * 0.9; ROUGHNESS = 0.55; }
