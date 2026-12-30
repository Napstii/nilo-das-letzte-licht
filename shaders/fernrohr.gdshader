shader_type canvas_item;
render_mode unshaded;
// Blick durchs Fernrohr: runder Ausschnitt, zum Rand hin dunkler, dazu ein schmaler heller Saum vom Glas
void fragment() {
	vec2 gr = 1.0 / vec2(dFdx(UV.x), dFdy(UV.y)); vec2 p = (UV - 0.5) * vec2(gr.x / gr.y, 1.0);
	float r = length(p) / 0.44; float dunkel = smoothstep(0.72, 1.0, r) * 0.6; float saum = smoothstep(0.955, 0.985, r) * (1.0 - smoothstep(0.985, 1.0, r));
	COLOR = vec4(mix(vec3(0.0), vec3(0.75, 0.82, 0.95), saum * 0.5), max(max(dunkel * (1.0 - saum), saum * 0.55), smoothstep(0.995, 1.004, r)));
}
