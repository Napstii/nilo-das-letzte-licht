shader_type spatial;
// Pausenzeichen mit Restzeit-Ring, steht immer zur Kamera
render_mode unshaded, depth_test_disabled, cull_disabled, shadows_disabled, fog_disabled, blend_mix;
uniform float rest = 1.0;
void vertex() { vec3 o = MODEL_MATRIX[3].xyz; float d = distance(o, CAMERA_POSITION_WORLD); float s = clamp(d * 0.060, 0.30, 1.4); VERTEX = (inverse(MODEL_MATRIX) * vec4(o + INV_VIEW_MATRIX[0].xyz * VERTEX.x * s + INV_VIEW_MATRIX[1].xyz * VERTEX.y * s, 1.0)).xyz; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float r = length(p); float w = fwidth(r) * 1.4; float a = fract(atan(p.x, -p.y) / 6.2831853 + 1.0); vec3 hell = mix(vec3(1.0, 0.25, 0.25), vec3(0.55, 0.92, 1.0), smoothstep(0.20, 0.35, rest));
	float grund = 1.0 - smoothstep(0.90 - w, 0.90, r); float ring = smoothstep(0.66 - w, 0.66, r) * (1.0 - smoothstep(0.82 - w, 0.82, r)); float voll = step(a, rest); vec2 q = abs(abs(p) - vec2(0.18, 0.0)); float balken = step(q.x, 0.095) * step(abs(p.y), 0.32);
	ALBEDO = mix(vec3(0.02, 0.04, 0.09), hell, max(ring * mix(0.22, 1.0, voll), balken)); ALPHA = grund * mix(0.62, 1.0, max(ring, balken)); }
