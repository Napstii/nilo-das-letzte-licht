shader_type canvas_item;
// Bildroehre ueber dem ganzen Bild, solange Nilo in einem Automaten steckt
uniform float an = 0.0;
void fragment() { vec2 u = UV - 0.5; float v = smoothstep(0.35, 0.78, length(u * vec2(1.0, 0.92))); float z = 0.5 + 0.5 * sin(FRAGCOORD.y * 2.1); COLOR = vec4(0.0, 0.0, 0.03, an * (v * 0.5 + z * 0.07)); }
