// Wandernde Wolkenschatten (0.66 .. 1.0), fuer Boden und Gras gleich
float cloud_shade(sampler2D nt, vec2 xz) { float c = textureLod(nt, xz * 0.0062 + vec2(TIME * 0.0042, TIME * 0.0017), 2.0).r * 0.7 + textureLod(nt, xz * 0.017 - vec2(TIME * 0.003, 0.0), 2.0).g * 0.3; return mix(1.0, 0.66, smoothstep(0.50, 0.66, c)); }
