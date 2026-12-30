shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded, shadows_disabled;
// Aufwind: helle Streifen ziehen nach oben und verblassen
uniform vec3 col : source_color = vec3(0.3, 0.9, 1.0);
float hash(float p) { return fract(sin(p * 91.7) * 43758.5453); }
void fragment() { float n = 26.0; float s = floor(UV.x * n); float r = hash(s); float l = fract(UV.y * 1.5 + TIME * (0.7 + 0.8 * r) + r * 7.0); float st = smoothstep(0.0, 0.5, l) * (1.0 - smoothstep(0.5, 0.56, l)) * step(0.45, hash(s + 3.0)); float q = 1.0 - abs(fract(UV.x * n) - 0.5) * 2.0; float h = smoothstep(0.0, 0.35, UV.y) * (1.0 - smoothstep(0.93, 1.0, UV.y)); ALBEDO = col * st * q * h * 0.55; }
