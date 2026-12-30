shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D zeichen : filter_nearest_mipmap;
varying flat vec2 z;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void vertex() { z = INSTANCE_CUSTOM.rg; vec3 o = MODEL_MATRIX[3].xyz; float s = length(MODEL_MATRIX[1].xyz); vec3 k = CAMERA_POSITION_WORLD - o; k.y = 0.0; k = normalize(k); vec3 r = vec3(k.z, 0.0, -k.x); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(o + r * VERTEX.x * s + vec3(0.0, VERTEX.y * s, 0.0), 1.0); }
void fragment() { float n = 13.0; float y = UV.y * n - 0.0; float zl = floor(y); float t = TIME * (0.35 + z.x * 0.5) + z.y * 9.0; float kopf = fract(t) * 1.6 * n; float hell = (y < kopf) ? exp(-(kopf - y) * 0.35) : 0.0; float w = hash(vec2(zl + z.x * 90.0, floor(TIME * 2.0 + z.y * 5.0 + zl))); vec2 uv = (vec2(floor(w * 16.0), floor(fract(w * 7.0) * 4.0)) + vec2(UV.x, fract(y))) / vec2(16.0, 8.0); float g = textureLod(zeichen, uv, 1.0).r; ALBEDO = mix(vec3(0.05, 0.9, 0.7), vec3(0.8, 0.2, 1.0), step(0.6, z.x)) * g * hell * 0.55; }
