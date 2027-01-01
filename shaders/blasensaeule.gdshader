shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Aufsteigende Luftblasen: Jedes Viereck ist eine Blase. Ort und Tempo kommen aus der laufenden Nummer, die CPU rechnet nichts
uniform float radius = 1.2; uniform float hoch = 20.0; uniform float tempo = 5.0; uniform float gross = 0.16; uniform vec3 schub = vec3(0.0); uniform float k = 1.0; global uniform vec4 wasser_trueb;
varying float v_d; varying float v_a;
float h_(float n) { return fract(sin(n * 91.3458) * 47453.5453); }
void vertex() {
	float i = float(INSTANCE_ID); float a = h_(i) * 6.2832; float r = sqrt(h_(i + 7.1)) * radius; float v = tempo * (0.75 + 0.5 * h_(i + 3.3)); float y = mod(h_(i + 11.7) * hoch + TIME * v, hoch);
	float u = y / hoch; float w = 0.16 * sin(TIME * 2.3 + i) * (0.4 + u); vec3 o = vec3(cos(a + u * 2.0) * r * (0.65 + 0.35 * u) + w, y, sin(a + u * 2.0) * r * (0.65 + 0.35 * u) + w * cos(i)) + schub * u;
	float g = gross * (0.35 + 1.1 * h_(i + 5.9) * h_(i + 2.2)) * (0.6 + 0.6 * u) * smoothstep(0.0, 0.04, u) * smoothstep(1.0, 0.985, u) * step(h_(i + 1.7), k);
	vec4 c = MODEL_MATRIX * vec4(o, 1.0); vec3 re = INV_VIEW_MATRIX[0].xyz; vec3 ob = INV_VIEW_MATRIX[1].xyz; vec3 wp = c.xyz + (re * VERTEX.x + ob * VERTEX.y * (1.0 + 0.10 * sin(TIME * 5.0 + i))) * g * 2.0;
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wp, 1.0)); v_d = length((VIEW_MATRIX * vec4(wp, 1.0)).xyz); v_a = 0.55 + 0.45 * h_(i + 9.0);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float r = length(p); if (r > 1.0) discard; float rand_ = smoothstep(0.62, 0.95, r) * smoothstep(1.0, 0.95, r); float gl = smoothstep(0.30, 0.0, length(p - vec2(-0.34, -0.38))) + 0.5 * smoothstep(0.16, 0.0, length(p - vec2(0.38, 0.42)));
	float n = exp(-v_d * wasser_trueb.w * 0.55); ALBEDO = mix(vec3(0.72, 0.94, 1.0), vec3(1.0), gl); ALPHA = clamp(rand_ * 0.75 + gl * 0.95 + 0.07, 0.0, 1.0) * v_a * n;
}
