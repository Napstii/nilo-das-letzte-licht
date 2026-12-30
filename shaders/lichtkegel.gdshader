shader_type spatial;
render_mode blend_add, depth_draw_never, cull_back, unshaded, shadows_disabled;
// Lichtkegel eines Scheinwerfers: an der Linse hell, zum Rand und zum Ende hin weich, darin schwebt Staub
uniform sampler2D rauschen : repeat_enable, filter_linear_mipmap; uniform vec3 farbe : source_color = vec3(1.0, 0.93, 0.80); uniform float staerke = 0.30;
varying vec3 ort;
void vertex() { ort = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float l = clamp(UV.y * 2.0, 0.0, 1.0); float rand = smoothstep(0.0, 1.0, abs(dot(normalize(NORMAL), VIEW))); rand *= rand * rand;
	float ab = 1.0 / (1.0 + 14.0 * l) + 0.05 * (1.0 - l); ab *= smoothstep(1.0, 0.55, l); float nah = smoothstep(1.0, 5.0, length(VERTEX));
	float s = texture(rauschen, ort.xy * 0.045 + vec2(TIME * 0.008, -TIME * 0.012)).r * texture(rauschen, ort.zy * 0.10 - vec2(TIME * 0.014, 0.0)).r;
	ALBEDO = farbe * rand * ab * nah * staerke * (0.65 + 1.4 * s);
}
