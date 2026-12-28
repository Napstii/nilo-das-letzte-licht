shader_type spatial;
render_mode cull_disabled;
// Zuckerwatte und Wattewolken: weiche Faeden, von allen Seiten wie eine Wolke beleuchtet
uniform sampler2D leaf : source_color, filter_linear_mipmap; uniform vec3 lo : source_color = vec3(0.8, 0.4, 0.55); uniform vec3 hi : source_color = vec3(1.0, 0.8, 0.88);
void vertex() { vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float t = TIME * 0.9 + w.x * 0.4 + w.z * 0.3; VERTEX += vec3(sin(t), sin(t * 1.6) * 0.5, cos(t * 0.8)) * 0.03; }
void fragment() { vec4 c = texture(leaf, UV); if (c.a < 0.30) discard; ALBEDO = mix(0.86, 1.04, c.r) * mix(lo, hi, COLOR.g) * mix(0.72, 1.05, COLOR.r); BACKLIGHT = ALBEDO * 0.9; ROUGHNESS = 1.0; SPECULAR = 0.05; AO = mix(0.6, 1.0, COLOR.r); AO_LIGHT_AFFECT = 0.1; }
