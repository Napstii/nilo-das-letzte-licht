shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, cull_disabled, shadows_disabled, ambient_light_disabled;
// Gluehwuermchen: jede Instanz ein Punkt, der herumtaumelt und in eigenem Takt aufleuchtet. INSTANCE_CUSTOM = Zufall
varying float an; varying vec3 farbe;
void vertex() {
	vec4 z = INSTANCE_CUSTOM; float t = TIME * (0.35 + 0.35 * z.x) + z.y * 60.0; vec3 o = MODEL_MATRIX[3].xyz;
	o += vec3(sin(t * 1.3 + z.x * 9.0) + 0.5 * sin(t * 2.9), 0.45 * sin(t * 1.7 + z.z * 7.0), cos(t * 1.1 + z.y * 5.0) + 0.5 * cos(t * 2.3)) * (0.45 + 0.6 * z.w);
	float takt = fract(TIME * (0.16 + 0.12 * z.z) + z.x); an = smoothstep(0.0, 0.14, takt) * (1.0 - smoothstep(0.34, 0.72, takt)); float weit = length((VIEW_MATRIX * vec4(o, 1.0)).xyz); an *= 1.0 - smoothstep(30.0, 42.0, weit);
	float g = (0.075 + 0.055 * z.w) * (1.0 + weit * 0.035); vec3 r = INV_VIEW_MATRIX[0].xyz, u = INV_VIEW_MATRIX[1].xyz; VERTEX = (inverse(MODEL_MATRIX) * vec4(o + (r * VERTEX.x + u * VERTEX.y) * g * step(0.01, an), 1.0)).xyz; farbe = mix(vec3(0.75, 1.0, 0.25), vec3(1.0, 0.78, 0.28), z.w);
}
void fragment() { float d = length(UV - 0.5) * 2.0; float k = smoothstep(0.30, 0.0, d) * 1.6 + 0.55 * pow(max(0.0, 1.0 - d), 2.2); ALBEDO = farbe * k * an * 1.3; ALPHA = clamp(k * an, 0.0, 1.0); }
