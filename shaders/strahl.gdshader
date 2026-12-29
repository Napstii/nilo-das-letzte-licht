shader_type spatial;
render_mode unshaded, blend_add, cull_back, shadows_disabled, depth_draw_never, fog_disabled;
// Lichtstrahl: in der Mitte hell, nach aussen weich
uniform vec3 farbe : source_color = vec3(1.0, 0.80, 0.42);
uniform float puls = 1.0;
instance uniform float ende = 0.0;      // 1: laeuft nach vorn aus, weil nichts im Weg steht
varying float laengs;
void vertex() { laengs = VERTEX.y + 0.5; }
void fragment() {
	float r = pow(clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6); ALBEDO = farbe * r * 1.7 * puls; ALPHA = r * mix(1.0, 1.0 - smoothstep(0.35, 1.0, laengs), ende);
}
