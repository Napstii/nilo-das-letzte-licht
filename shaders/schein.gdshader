shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_add, fog_disabled;
// Leuchten tief in einem Trichter: in der Mitte am hellsten, zum Rand weich aus
uniform vec3 farbe : source_color = vec3(1.0, 0.55, 0.95);
uniform float k = 0.0;
void fragment() { float r = length(UV - 0.5) * 2.0; float a = pow(clamp(1.0 - r, 0.0, 1.0), 1.5); ALBEDO = farbe * a * k * 1.6; ALPHA = clamp(a * k, 0.0, 1.0); }
