#include "safe.gdshaderinc"
// Gemeinsame Triplanar-Helfer (2 Seiten + oben), auf Mobil-GPUs optimiert
vec3 tri_w(vec3 n) { vec3 w = pow(abs(n), vec3(5.0)); return w / max(w.x + w.y + w.z, 1e-6); }
vec3 unpack_n(vec2 rg) { vec2 v = rg * 2.0 - 1.0; return vec3(v, sqrt(max(0.0, 1.0 - dot(v, v)))); }
#define tri_s(t, p, w) (texture(t, (p).zy) * (w).x + texture(t, (p).xz) * (w).y + texture(t, vec2((p).x, -(p).y)) * (w).z)
vec3 tri_n(sampler2D t, vec3 p, vec3 w, vec3 n, float k) {
	vec3 a = unpack_n(texture(t, p.zy).rg), b = unpack_n(texture(t, p.xz).rg), c = unpack_n(texture(t, vec2(p.x, -p.y)).rg);
	vec3 d = vec3(0.0, a.y, a.x) * w.x + vec3(b.x, 0.0, -b.y) * w.y + vec3(c.x, c.y, 0.0) * w.z;
	return safe_n(n + d * k, vec3(0.0, 1.0, 0.0));
}
