shader_type canvas_item;
// Runder Ausschnitt aus dem Plan der Welt. mitte in Metern, rechts/vor = Blickrichtung der Kamera auf dem Boden, lage = x, z, Breite, Tiefe des Plans in Metern
uniform sampler2D plan : source_color, filter_linear_mipmap, repeat_disable;
uniform vec2 mitte; uniform vec2 rechts = vec2(1.0, 0.0); uniform vec2 vor = vec2(0.0, -1.0);
uniform float weite = 34.0; uniform vec4 lage = vec4(0.0, 0.0, 100.0, 100.0);
void fragment() {
	vec2 q = UV * 2.0 - 1.0; float d = length(q); vec2 p = mitte + (rechts * q.x - vor * q.y) * weite; vec2 uv = (p - lage.xy) / lage.zw;
	vec3 c = texture(plan, uv).rgb; c *= 1.0 - 0.42 * smoothstep(0.80, 1.0, d);
	c += 0.10 * smoothstep(0.9, 0.2, length(q - vec2(-0.45, -0.55))) * smoothstep(1.0, 0.9, d);
	COLOR = vec4(c, (1.0 - smoothstep(0.985, 1.0, d)) * COLOR.a);
}
