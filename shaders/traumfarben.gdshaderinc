// Himmelsfarben im Schlummerland. abend: 0 = viel zu hell, 1 = Abendrot, 2 = tiefe Nacht
global uniform float abend;
vec3 drei(vec3 a, vec3 b, vec3 c, float k) { return k < 1.0 ? mix(a, b, k) : mix(b, c, min(k - 1.0, 1.0)); }
float zur_sonne(vec2 d) { return 0.5 + 0.5 * dot(normalize(d + vec2(1e-5)), vec2(-0.707, 0.707)); }
vec3 horizont(float w, float k) { return drei(vec3(0.98, 0.80, 0.80), vec3(0.98, 0.42, 0.30), vec3(0.075, 0.080, 0.200), k) + drei(vec3(0.25, 0.20, 0.05), vec3(0.75, 0.30, 0.05), vec3(0.02, 0.02, 0.05), k) * w * w * w * w; }
