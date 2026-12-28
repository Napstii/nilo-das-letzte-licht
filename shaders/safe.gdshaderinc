// Normalisieren ohne Division durch null: entartete Flaechen (Blinzeln, duenne Kanten) ergaeben sonst ungueltige Pixel
vec3 safe_n(vec3 v, vec3 other) { float l = dot(v, v); return l > 1e-8 ? v * inversesqrt(l) : other; }
