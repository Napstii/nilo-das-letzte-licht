shader_type spatial;
render_mode cull_back, shadows_disabled, depth_draw_never;
// Seifenblase: fast unsichtbar, am Rand schimmern die Farben, oben links ein Fenster im Glanz
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6); vec3 c = 0.5 + 0.5 * cos(vec3(0.0, 2.1, 4.2) + f * 9.0 + NORMAL.y * 3.0 + TIME * 0.9);
	float g = smoothstep(0.90, 0.97, dot(NORMAL, normalize(vec3(-0.45, 0.55, 0.72)))); ALBEDO = mix(c, vec3(1.0), 0.35); ROUGHNESS = 0.05; SPECULAR = 0.9; EMISSION = c * f * 0.35 + vec3(g) * 0.8; ALPHA = clamp(0.06 + f * 0.62 + g * 0.8, 0.0, 0.95);
}
