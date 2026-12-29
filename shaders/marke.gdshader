shader_type spatial;
// Fangkreis der Klatschhand: vier Bogenstuecke drehen sich um einen Punkt, immer zur Kamera und immer sichtbar
render_mode unshaded, depth_test_disabled, cull_disabled, shadows_disabled, fog_disabled, blend_mix;
uniform float an = 0.0;
uniform vec4 farbe : source_color = vec4(0.36, 0.95, 0.84, 1.0);
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; float d = distance(o, CAMERA_POSITION_WORLD); float s = clamp(d * 0.062, 0.34, 1.15) * mix(1.9, 1.0, an);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(o + INV_VIEW_MATRIX[0].xyz * VERTEX.x * s + INV_VIEW_MATRIX[1].xyz * VERTEX.y * s, 1.0)).xyz;
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float r = length(p); float a = atan(p.y, p.x) + TIME * 1.6; float w = fwidth(r) * 1.4;
	float bogen = smoothstep(0.0, 0.14, abs(fract(a / 6.2831853 * 4.0) - 0.5) - 0.10);
	float ring = smoothstep(0.62 - w, 0.62, r) * (1.0 - smoothstep(0.80, 0.80 + w, r)); float rand = smoothstep(0.55 - w, 0.55, r) * (1.0 - smoothstep(0.87, 0.87 + w, r));
	float punkt = 1.0 - smoothstep(0.13, 0.13 + w, r); float prand = 1.0 - smoothstep(0.20, 0.20 + w, r);
	float hell = max(ring * bogen, punkt); float dunkel = max(rand * smoothstep(0.0, 0.14, abs(fract(a / 6.2831853 * 4.0) - 0.5) - 0.06), prand) * 0.55;
	ALBEDO = mix(vec3(0.02, 0.05, 0.06), farbe.rgb, hell); ALPHA = max(hell, dunkel) * an;
}
