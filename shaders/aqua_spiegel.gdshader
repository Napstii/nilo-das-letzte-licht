shader_type spatial;
render_mode cull_disabled, depth_draw_never, shadows_disabled;
// Wasserspiegel im Becken. Von oben: ruhige Wellen, man schaut ein Stueck hinein. Von unten: das runde helle Fenster nach oben, aussen herum spiegelt es
#include "safe.gdshaderinc"
#include "wasser.gdshaderinc"
uniform sampler2D wn : filter_linear_mipmap_anisotropic; uniform sampler2D noise_t : filter_linear_mipmap;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xz; vec3 zu = CAMERA_POSITION_WORLD - wp; float d = length(zu); vec3 v = zu / max(d, 0.001); float weit = smoothstep(15.0, 110.0, d);
	vec2 a = texture(wn, p * 0.075 + TIME * vec2(0.014, 0.010)).rg - 0.5, b = texture(wn, p * 0.028 - TIME * vec2(0.008, 0.006)).rg - 0.5, c = texture(wn, p * 0.21 + TIME * vec2(-0.02, 0.025)).rg - 0.5; vec2 n = a * 0.5 + b * 0.7 + c * 0.3 * (1.0 - weit);
	FOG = vec4(0.0);
	if (CAMERA_POSITION_WORLD.y > wasser.x) {
		vec3 N = normalize(vec3(n.x * 0.55, 1.0, n.y * 0.55)); float fr = pow(1.0 - clamp(dot(v, N), 0.0, 1.0), 4.0); vec3 tief = mix(vec3(0.10, 0.17, 0.10), vec3(0.010, 0.20, 0.25), wasser.y); vec3 col = tief * (0.9 + 0.8 * (n.x + n.y));
		float rand = min(100.0 - abs(p.x), 80.0 - abs(p.y)); float nz = texture(noise_t, p * 0.13 + n * 0.15).g; float s = (1.0 - smoothstep(0.1, 0.9, rand + nz * 0.8 - 0.3)) * 0.7;
		ALBEDO = mix(col, vec3(0.90, 0.95, 0.94), s); ALPHA = clamp(mix(mix(0.90, 0.74, wasser.y), 0.97, fr) + s, 0.0, 1.0); ROUGHNESS = mix(0.07, 0.22, weit); SPECULAR = 0.6; NORMAL = normalize((VIEW_MATRIX * vec4(N, 0.0)).xyz); EMISSION = col * 0.22;
	} else {
		vec3 N = normalize(vec3(n.x * 1.1, -1.0, n.y * 1.1)); float co = clamp(-dot(v, vec3(0.0, 1.0, 0.0)) + dot(n, v.xz) * 0.55, 0.0, 1.0); float fen = smoothstep(0.60, 0.72, co); float gl = texture(kaust, p * 0.045 + n * 0.2 + TIME * 0.006).r;
		vec3 wt = wasser_trueb.rgb * 1.35; vec3 spie = wt * (0.95 + 1.0 * (n.x + n.y)) * 1.15; vec3 hell = mix(vec3(0.50, 0.70, 0.50), vec3(0.46, 0.88, 0.95), wasser.y); vec3 col = mix(spie, hell * (0.95 + 0.9 * (n.x - n.y)), fen) + vec3(0.8, 1.0, 0.95) * gl * 0.35 * (0.3 + fen);
		float fern = 1.0 - exp(-max(d - 2.0, 0.0) * wasser_trueb.a); ALBEDO = vec3(0.0); EMISSION = max(mix(col, wt, fern), vec3(0.0)); ALPHA = clamp(mix(0.90, 1.0, max(fern, 1.0 - fen)), 0.0, 1.0);
		if (wasser.w < 0.5) { float w2 = texture(kaust, p * 0.022 + n * 0.25 + TIME * 0.004).r; EMISSION = mix(wasser_trueb.rgb * 2.1, vec3(0.34, 0.62, 0.62), 0.45) * (0.72 + 0.9 * (n.x - n.y)) + vec3(0.7, 0.95, 0.9) * w2 * 0.28; ALPHA = 0.90; }      // von draussen durch die Scheibe: ein heller Deckel aus Wasser ROUGHNESS = 1.0; SPECULAR = 0.0; NORMAL = normalize((VIEW_MATRIX * vec4(N, 0.0)).xyz);
	}
	ALBEDO = rein3(ALBEDO);
}
