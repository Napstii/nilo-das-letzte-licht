// Normalisieren ohne Division durch null: entartete Flaechen (Blinzeln, duenne Kanten) ergaeben sonst ungueltige Pixel
vec3 safe_n(vec3 v, vec3 other) { float l = dot(v, v); return l > 1e-8 ? v * inversesqrt(l) : other; }
// Mit MSAA werden Vertexfarben und andere Werte an winzigen Dreiecken ueber ihren Rand hinaus weitergerechnet. Negative oder
// ungueltige Farben blaeht die Tiefenunschaerfe zu Flecken auf; darum am Ende jedes Shaders alles in den gueltigen Bereich holen.
float rein1(float rv, float rvon, float rbis) { return rv > rvon ? (rv < rbis ? rv : rbis) : rvon; }
vec3 rein3(vec3 v) { return vec3(rein1(v.x, 0.0, 1.0), rein1(v.y, 0.0, 1.0), rein1(v.z, 0.0, 1.0)); }
