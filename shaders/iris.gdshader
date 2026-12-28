shader_type canvas_item;
uniform float open = 1.0; uniform vec2 center = vec2(0.5); uniform float aspect = 2.2;
void fragment() { vec2 d = (UV - center) * vec2(aspect, 1.0); float r = open * (aspect * 0.5 + 0.75); COLOR = vec4(0.03, 0.035, 0.05, smoothstep(r - 0.004, r + 0.004, length(d))); }
