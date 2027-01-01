shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled;
// Scheiben des Beckens: in der Naehe fast unsichtbar, unter Wasser verschwindet die Welt dahinter in der Farbe der Ferne. Innen Algenhauch und Wischspuren
#include "safe.gdshaderinc"
#include "wasser.gdshaderinc"
uniform sampler2D noise_t : filter_linear_mipmap;
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	float d = length(CAMERA_POSITION_WORLD - wp); vec2 p = abs(wn.x) > 0.5 ? wp.zy : wp.xy; float fr = pow(1.0 - clamp(abs(dot(normalize(VIEW), normalize(NORMAL))), 0.0, 1.0), 4.0);
	float schlier = texture(noise_t, p * vec2(0.031, 0.012)).g; float algen = smoothstep(0.52, 0.80, texture(noise_t, p * 0.045).r * 0.7 + 0.35 * (1.0 - smoothstep(3.0, 16.0, wp.y)) + 0.10 * texture(noise_t, p * 0.5).g) * mix(1.0, 0.35, wasser.y);
	float fern = wasser.w * (1.0 - exp(-max(d - 2.0, 0.0) * wasser_trueb.a * 1.5)); vec3 c = mix(vec3(0.62, 0.86, 0.84), vec3(0.20, 0.42, 0.20), algen); float a = 0.05 + 0.05 * schlier + 0.30 * algen + 0.42 * fr;
	c = mix(c, wasser_trueb.rgb * 1.15, wasser.w * 0.9 * (1.0 - algen * 0.5)); a = mix(a, 0.60 + 0.25 * fr + 0.10 * schlier, wasser.w);      // von innen ist die Scheibe ein dunkler Spiegel, draussen ist alles nur zu ahnen
	// von aussen sieht man ins Becken hinein: dort steht das Wasser als Koerper, leicht gefaerbt
	float aussen = (1.0 - wasser.w) * (1.0 - smoothstep(wasser.x - 0.3, wasser.x + 0.1, wp.y)); c = mix(c, wasser_trueb.rgb * 1.25, aussen * 0.75); a = mix(a, 0.72 + 0.2 * fr, aussen * step(0.0, dot(wn, CAMERA_POSITION_WORLD - wp)));
	ALBEDO = mix(c * mix(0.55, 0.9, fr), wasser_trueb.rgb, fern); ALPHA = clamp(mix(a, 1.0, fern), 0.0, 1.0); FOG = vec4(0.0);
}
