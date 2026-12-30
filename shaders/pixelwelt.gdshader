shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "safe.gdshaderinc"
// Flaches Pixelspiel: jedes Rechteck zeigt seinen Ausschnitt aus dem Bilderbogen (INSTANCE_CUSTOM = Ecke und Groesse)
uniform sampler2D bogen : source_color, filter_nearest; uniform float hell = 1.35; varying flat vec4 aus;
void vertex() { aus = INSTANCE_CUSTOM; }
void fragment() { vec2 u = clamp(UV, 0.001, 0.999); if (aus.z < 0.0) u.x = u.x; vec4 c = texture(bogen, aus.xy + u * aus.zw); if (c.a < 0.5) discard; ALBEDO = max(vec3(0.0), c.rgb * c.rgb * hell + c.rgb * 0.12); }
