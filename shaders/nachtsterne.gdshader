shader_type spatial;
// Die Kuppel der Nacht: ein durchsichtiger Sternenhimmel und ein feiner heller Saum, wo sie den Boden trifft
render_mode unshaded, blend_mix, cull_front, depth_draw_never, shadows_disabled, fog_disabled;
global uniform vec4 nacht;
uniform sampler2D tiefe : hint_depth_texture, repeat_disable, filter_nearest;
varying vec3 o;
float h1(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
void vertex() { o = VERTEX; }
float schicht(vec2 uv, float n, float gr) { vec2 z = floor(uv * n), g = fract(uv * n) - 0.5; float r = h1(z + n); g -= (vec2(h1(z + 3.1), h1(z + 7.7)) - 0.5) * 0.6; float l = length(g * vec2(1.0, 1.0)); float an = step(0.62, r); float zack = 0.5 + 0.5 * cos(4.0 * atan(g.y, g.x)); return an * (1.0 - smoothstep(0.0, gr * (0.45 + 0.55 * zack), l)) * (0.75 + 0.25 * sin(TIME * (0.8 + r) + r * 40.0)); }
void fragment() {
	vec3 d = normalize(o); vec2 uv = vec2(atan(d.z, d.x) / 6.2831853, 0.5 * d.y + 0.5) * vec2(3.0, 1.0); float s = schicht(uv, 9.0, 0.20) + schicht(uv + 0.37, 17.0, 0.16) * 0.7; float hoch = smoothstep(-0.05, 0.75, d.y);
	vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(tiefe, SCREEN_UV).r, 1.0); vec3 wp = (INV_VIEW_MATRIX * vec4(q.xyz / q.w, 1.0)).xyz; float saum = 1.0 - smoothstep(0.0, 0.16, abs(distance(wp, nacht.xyz) - nacht.w + 0.10));
	vec3 himmel = mix(vec3(0.10, 0.12, 0.34), vec3(0.020, 0.028, 0.11), hoch); ALBEDO = himmel + vec3(1.0, 0.93, 0.74) * s * 1.6 * smoothstep(-0.15, 0.15, d.y) + vec3(0.55, 0.62, 1.2) * saum * 0.8; ALPHA = clamp(mix(0.16, 0.80, hoch) + s * 0.8 + saum * 0.55, 0.0, 1.0);
}
