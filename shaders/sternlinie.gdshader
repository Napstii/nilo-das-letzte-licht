shader_type spatial;
// Linie auf der Sternkarte: erst gepunktet, nach dem Ablaufen ein leuchtender Strich. nachts = 1: die Punkte sieht man nur unter dem Nachtschirm
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never;
global uniform vec4 nacht;
instance uniform float lang = 1.0;
instance uniform float voll = 0.0;
instance uniform float nachts = 0.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float s = UV.y * lang; float q = (UV.x - 0.5) * 0.44;
	float dun = 1.0 - smoothstep(nacht.w - 0.9, nacht.w, distance(wp, nacht.xyz));
	float n = max(1.0, round(lang / 0.42)); float w = lang / n;
	float punkt = 1.0 - smoothstep(0.055, 0.080, length(vec2(q, (fract(s / w) - 0.5) * w)));
	float da = punkt * mix(0.85, dun, nachts);
	float an = voll > 0.0 ? 1.0 - smoothstep(voll * lang - 0.02, voll * lang + 0.10, s) : 0.0;
	float kern = 1.0 - smoothstep(0.045, 0.075, abs(q)); float schein = exp(-q * q * 95.0) * 0.45 * smoothstep(0.22, 0.16, abs(q));
	ALBEDO = mix(vec3(0.72, 0.70, 0.60) * (1.0 + dun * 1.3), mix(vec3(1.0, 0.62, 0.16), vec3(1.7, 1.35, 0.72), kern), an);
	ALPHA = mix(da, max(kern, schein), an);
}
