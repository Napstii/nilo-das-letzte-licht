shader_type canvas_item;
// Objektiv: Randabdunkelung, feines Filmkorn, Warnschein. Liegt ueber dem Bild und liest es nicht (billig auf Handys).
uniform float vignette = 0.34; uniform float dark = 0.0; uniform vec4 pulse : source_color = vec4(1.0, 0.35, 0.10, 0.0); uniform vec2 focus = vec2(0.5); uniform float grain = 0.022; uniform float aspect = 1.8;
float h(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
void fragment() {
	vec2 d = UV - 0.5; float v = smoothstep(0.35, 1.05, length(d * vec2(1.35, 1.25)) * 1.25) * vignette; float r = length((UV - focus) * vec2(aspect, 1.0));
	float k = max(v, dark * smoothstep(0.16, 0.95 - dark * 0.35, r)); float g = (h(floor(FRAGCOORD.xy / 1.5) + fract(TIME * 7.13) * 419.0) - 0.5) * grain;
	vec3 c = mix(vec3(0.010, 0.014, 0.028), vec3(0.5 + sign(g) * 0.5), step(k, abs(g)) * step(0.0001, abs(g))); float a = max(k, abs(g)); float p = pulse.a * smoothstep(0.30, 0.75, length(d));
	COLOR = vec4(mix(c, pulse.rgb, p), max(a, p * 0.6));
}
