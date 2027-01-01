shader_type spatial;
render_mode blend_mix, cull_back, shadows_disabled, depth_draw_never;
// Kreide auf der Tafel: nimmt das gezeichnete Bild und macht es koernig. spiegel = 1 dreht die Schrift um
uniform sampler2D bild : source_color, filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D noise_t : filter_linear_mipmap; uniform float spiegel = 0.0;
void fragment() {
	vec2 u = UV; if (spiegel > 0.5) u.x = 1.0 - u.x; vec4 b = texture(bild, u); float px = fwidth(UV.x) * 1024.0;
	float k = texture(noise_t, UV * vec2(9.0, 5.2)).g * 0.55 + texture(noise_t, UV * vec2(31.0, 18.0) + 0.3).r * 0.55; float korn = mix(smoothstep(0.22, 0.56, k), 0.88, smoothstep(1.2, 3.5, px));
	ALBEDO = b.rgb / max(b.a, 0.02); ALPHA = b.a * mix(0.42, 1.0, korn); EMISSION = ALBEDO * 0.34; ROUGHNESS = 1.0; SPECULAR = 0.0;
}
