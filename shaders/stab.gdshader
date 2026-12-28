shader_type spatial;
#include "safe.gdshaderinc"
// Zuckerstange als Stuetze: rote und weisse Streifen in echten Metern, egal wie lang
uniform sampler2D noise_t : filter_linear_mipmap; uniform vec3 a : source_color = vec3(0.96, 0.92, 0.88); uniform vec3 b : source_color = vec3(0.80, 0.10, 0.14);
varying vec3 op;
void vertex() { op = VERTEX; }
void fragment() { float w = atan(op.x, op.z) / 6.2831853; float s = fract(op.y * 0.95 + w); float f = fwidth(op.y * 0.95) + 0.02; float k = smoothstep(0.0, f, s) * (1.0 - smoothstep(0.42, 0.42 + f, s)); ALBEDO = mix(a, b, k) * (0.93 + 0.12 * texture(noise_t, vec2(w * 2.0, op.y * 0.3)).g); ROUGHNESS = 0.18; SPECULAR = 0.55; BACKLIGHT = ALBEDO * 0.12; ALBEDO = rein3(ALBEDO); ROUGHNESS = rein1(ROUGHNESS, 0.04, 1.0); BACKLIGHT = rein3(BACKLIGHT); }
