shader_type spatial;
render_mode blend_mix, unshaded, depth_draw_never, cull_back, shadows_disabled, fog_disabled;
// Der Handy-Renderer skaliert Farben vor dem Mischen, Multiplizieren ergaebe dort dunkle Kaesten. Darum hier nur abdunkeln, ueber die Deckkraft
#include "spur.gdshaderinc"
void fragment() { vec3 f = abdruck(UV); ALBEDO = vec3(0.10, 0.055, 0.03); ALPHA = clamp(1.0 - dot(f, vec3(0.34)), 0.0, 0.85); }
