shader_type spatial;
render_mode blend_mul, unshaded, depth_draw_never, cull_back, shadows_disabled, fog_disabled;
#include "spur.gdshaderinc"
void fragment() { ALBEDO = abdruck(UV); }
