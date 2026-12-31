shader_type sky;
// Himmel vom Schlummerland mit gerechneten Wolkentuermen (tools/himmel_traum.py)
#include "traumfarben.gdshaderinc"
uniform sampler2D wolken_t : filter_linear, repeat_disable; uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
float h31(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
void sky() {
	vec3 d = EYEDIR; float h = d.y, k = abend; float w = zur_sonne(d.xz);
	vec3 oben = drei(vec3(0.11, 0.25, 0.88), vec3(0.075, 0.055, 0.26), vec3(0.006, 0.010, 0.050), k), mitte = drei(vec3(0.34, 0.48, 0.98), vec3(0.44, 0.19, 0.42), vec3(0.022, 0.034, 0.130), k), unten = horizont(w, k);
	vec3 c = mix(mix(unten, mitte, smoothstep(-0.02, 0.24, h)), oben, smoothstep(0.12, 0.80, h)); vec3 s = normalize(vec3(-0.55, 0.50, 0.55)); float m = max(dot(d, s), 0.0); c += drei(vec3(0.75, 0.62, 0.40), vec3(0.9, 0.35, 0.12), vec3(0.05, 0.06, 0.12), k) * (pow(m, 14.0) * 0.45 + pow(m, 260.0) * 1.2);
	vec2 uv = vec2(atan(d.x, d.z) / 6.2831853 + 0.5, 1.0 - (degrees(asin(clamp(h, -1.0, 1.0))) + 4.0) / 82.0); vec4 t = textureLod(wolken_t, clamp(uv, vec2(0.0002, 0.001), vec2(0.9998, 0.999)), 0.0); t.rgb = t.rgb * t.rgb;
	vec3 licht = drei(vec3(1.55, 1.36, 1.16), vec3(1.55, 0.66, 0.36), vec3(0.30, 0.34, 0.60), k), schatten = drei(vec3(0.62, 0.58, 0.98), vec3(0.36, 0.17, 0.42), vec3(0.050, 0.060, 0.170), k); float a = t.r;
	vec3 wo = licht * t.g * 1.35 + schatten * t.b * 1.25; wo = mix(wo, unten * a, 0.55 * smoothstep(0.10, -0.02, h)); 
	if (!AT_CUBEMAP_PASS && k > 0.6) { float s_ = smoothstep(0.6, 1.8, k); vec3 p = d * 140.0, id = floor(p), g = fract(p) - 0.5; float r = h31(id); vec3 o = (vec3(h31(id + 7.0), h31(id + 13.0), h31(id + 29.0)) - 0.5) * 0.5; float st = step(0.981, r) * smoothstep(0.22, 0.02, length(g - o)) * (0.4 + 7.0 * pow(fract(r * 311.0), 5.0)); c += vec3(0.9, 0.93, 1.1) * st * s_ * smoothstep(0.02, 0.25, h) * 2.4; float ms = exp(-pow(dot(d, normalize(vec3(0.60, 0.35, 0.72))) * 3.6, 2.0)); float n1 = texture(noise_t, d.xz * 0.7 + d.y * 0.3).g, n2 = texture(noise_t, d.zy * 2.1).r; c += (vec3(0.13, 0.13, 0.26) * (0.4 + n1) + vec3(0.12, 0.06, 0.14) * n2 * n1) * ms * ms * s_ * smoothstep(0.0, 0.3, h) * 0.75; }
	c = c * (1.0 - a) + wo; COLOR = mix(c, unten, smoothstep(0.0, -0.03, h));
}
