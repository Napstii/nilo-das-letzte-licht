shader_type spatial;
// Boden der Bin-Bin-Insel. UV.x = Abstand zur Kante (oben) oder Tiefe unter der Kante (Wand), UV.y = 1 an Waenden; UV2.x = Zone
#include "tri.gdshaderinc"
uniform sampler2D platine : filter_linear_mipmap_anisotropic; uniform sampler2D riffel_n : filter_linear_mipmap_anisotropic; uniform sampler2D zeichen : filter_linear_mipmap; uniform sampler2D noise_t : filter_linear_mipmap; uniform sampler2D detail_n : filter_linear_mipmap;
global uniform float strom; global uniform float glitch_k;
varying vec3 wp; varying vec3 wn; varying flat float zone;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); zone = floor(UV2.x + 0.5); }
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
vec3 neon(float z) { return z < 0.5 ? vec3(0.0, 1.0, 0.50) : (z < 1.5 ? vec3(1.0, 0.02, 0.50) : (z < 2.5 ? vec3(1.0, 0.30, 0.0) : (z < 3.5 ? vec3(0.0, 0.36, 1.0) : (z < 4.5 ? vec3(0.50, 0.06, 1.0) : vec3(0.08, 0.80, 1.0))))); }
float linie(float d, float w, float px) { return 1.0 - smoothstep(w, w + max(px, 0.004), abs(d)); }
void fragment() {
	float wand = step(0.5, UV.y); vec3 n = normalize(wn); vec3 ne = neon(zone); vec3 fi = texture(noise_t, wp.xz * 1.7).rgb; vec3 md = texture(noise_t, wp.xz * 0.21).rgb; vec3 big = texture(noise_t, wp.xz * 0.023).rgb;
	vec3 alb = vec3(0.03), em = vec3(0.0), un = vec3(0.0, 1.0, 0.0); float ro = 0.5, me = 0.0; vec2 p = wp.xz; float px = fwidth(p.x) + fwidth(p.y); vec3 dn = texture(detail_n, p * 0.8).rgb - 0.5;
	// Leiterbahnen gibt es ueberall ein bisschen, auf der Platine ganz deutlich
	vec3 pl = texture(platine, p / 30.0).rgb; float ruhe = 1.0 - smoothstep(0.03, 0.22, px); float lauf = pow(fract(pl.b * 1.02 * 2.0 - TIME * 0.16 + hash(floor(p / 30.0))), 9.0) * smoothstep(0.02, 0.05, pl.b) * ruhe;      // Bahnen verschwimmen in der Ferne, statt zu flimmern
	if (zone < 0.5) {                                        // Platine: Loetstopplack, Kupferbahnen, Loetpunkte
		vec3 lack = mix(vec3(0.022, 0.125, 0.070), vec3(0.030, 0.165, 0.085), md.r) * (0.85 + 0.3 * big.g); alb = mix(lack, lack * 1.55, pl.r * mix(0.35, 0.8, ruhe)); alb = mix(alb, vec3(0.42, 0.32, 0.15), smoothstep(0.35, 0.65, pl.g) * ruhe); alb = mix(alb, vec3(0.42, 0.50, 0.46), smoothstep(0.02, 0.05, wp.y - 1e5));
		me = smoothstep(0.35, 0.65, pl.g) * 0.8 * ruhe; ro = mix(0.46, 0.38, pl.r) + 0.18 * fi.g * (1.0 - me); em = ne * pl.r * (0.012 + 0.9 * lauf) * strom; un = normalize(vec3(dn.x * 0.10, 1.0, dn.y * 0.10));
	} else if (zone < 1.5) {                                 // Stadt: nasser Asphalt mit Pfuetzen
		float nass = smoothstep(0.42, 0.60, big.r * 0.55 + md.g * 0.45 + 0.04 * fi.r); alb = vec3(0.092, 0.090, 0.112) * (0.65 + 0.7 * fi.r) * mix(1.0, 0.45, nass); ro = mix(0.42 + 0.2 * fi.g, 0.045, nass); un = normalize(vec3(dn.x, 1.0, dn.y) * vec3(mix(0.55, 0.02, nass), 1.0, mix(0.55, 0.02, nass)));
		vec2 q = abs(fract(p / 4.0) - 0.5) * 4.0; float fu = max(linie(q.x - 2.0, 0.018, px), linie(q.y - 2.0, 0.018, px)); alb *= 1.0 - 0.6 * fu * (1.0 - smoothstep(0.03, 0.2, px));
		// Hauptstrasse: Leuchtstreifen in der Mitte, die langsam zum Serverturm laufen, und zwei Randlinien
		float hs = step(abs(p.y - 5.0), 27.0); float mi = linie(p.x - 60.0, 0.09, px) * smoothstep(0.50, 0.54, abs(fract(p.y / 5.0) - 0.5) * 2.0); float ra = linie(abs(p.x - 60.0) - 3.6, 0.05, px); float lz = pow(fract(p.y / 20.0 + TIME * 0.22), 5.0);
		alb = mix(alb, vec3(0.30), hs * max(mi, ra) * 0.8); em = (vec3(0.10, 0.85, 1.0) * mi * (0.35 + 2.2 * lz) + vec3(1.0, 0.05, 0.5) * ra * 0.8) * hs * strom;
	} else if (zone < 2.5) {                                 // Ladebucht: Riffelblech
		vec3 rn = unpack_n(texture(riffel_n, p / 4.0).rg); un = normalize(vec3(rn.x, 1.2, -rn.y)); float abr = smoothstep(0.5, 0.75, md.b); alb = mix(vec3(0.150, 0.160, 0.185), vec3(0.30, 0.30, 0.31), abr) * (0.8 + 0.4 * fi.g); me = 0.85; ro = mix(0.46, 0.30, abr); vec2 q = abs(fract(p / 8.0) - 0.5) * 8.0; float fu = max(linie(q.x - 4.0, 0.03, px), linie(q.y - 4.0, 0.03, px)); alb *= 1.0 - 0.75 * fu;
		float w = step(UV.x, 0.9) * (1.0 - wand); float s = smoothstep(0.48, 0.52, abs(fract((p.x + p.y) * 0.55) - 0.5) * 2.0); alb = mix(alb, mix(vec3(0.80, 0.44, 0.03), vec3(0.02), s) * (0.7 + 0.4 * fi.r), w * 0.95); me *= 1.0 - w; ro = mix(ro, 0.45, w);
	} else if (zone < 3.5) {                                 // Datenbank: Doppelboden, einzelne Platten leuchten
		vec2 c = floor(p), q = abs(fract(p) - 0.5); float h = hash(c), fu = max(linie(q.x - 0.5, 0.012, px), linie(q.y - 0.5, 0.012, px)); alb = mix(vec3(0.115, 0.135, 0.175), vec3(0.165, 0.185, 0.225), h) * (0.88 + 0.2 * fi.g); ro = 0.20 + 0.16 * h; me = 0.15; un = normalize(vec3((h - 0.5) * 0.012 + dn.x * 0.05, 1.0, (fract(h * 7.0) - 0.5) * 0.012 + dn.y * 0.05));
		float loch = step(0.80, h) * (1.0 - smoothstep(0.24, 0.30 + px * 8.0, length(fract(p * 9.0) - 0.5))) * step(max(q.x, q.y), 0.42) * (1.0 - smoothstep(0.02, 0.10, px)); alb = mix(alb, vec3(0.004), loch); alb *= 1.0 - 0.85 * fu; em = ne * step(0.965, fract(h * 13.0)) * step(max(q.x, q.y), 0.44) * (0.35 + 0.5 * smoothstep(0.4, 1.0, sin(TIME * 0.8 + h * 40.0))) * strom + ne * fu * 0.05;
	} else if (zone < 4.5) {                                 // Tastenfeld: mattes Gehaeuse, Licht kommt von unten durch die Fugen
		vec2 q = abs(fract(p / 2.0) - 0.5) * 2.0; float fu = max(linie(q.x - 1.0, 0.03, px), linie(q.y - 1.0, 0.03, px)); alb = vec3(0.045, 0.038, 0.062) * (0.8 + 0.4 * fi.g); ro = 0.55; un = normalize(vec3(dn.x * 0.4, 1.0, dn.y * 0.4)); vec3 bunt = 0.5 + 0.5 * cos(6.28318 * (vec3(0.0, 0.33, 0.67) + (p.x + p.y) * 0.012 - TIME * 0.05)); em = bunt * bunt * fu * 0.26 * strom * (1.0 - 0.75 * smoothstep(0.05, 0.6, px)); alb *= 1.0 - 0.8 * fu;
	} else {                                                 // Luefterpark: gebuerstetes Alu mit Schlitzen
		float b = texture(noise_t, vec2(p.x * 0.05, p.y * 3.1)).g; vec2 c = floor(p / 4.0), q = fract(p / 4.0); float h = hash(c); if (h > 0.5) b = texture(noise_t, vec2(p.y * 0.05, p.x * 3.1)).g; alb = vec3(0.30, 0.34, 0.40) * (0.65 + 0.45 * b); me = 0.75; ro = 0.30 + 0.16 * b; vec2 e = abs(q - 0.5) * 4.0; float fu = max(linie(e.x - 2.0, 0.025, px), linie(e.y - 2.0, 0.025, px)); alb *= 1.0 - 0.8 * fu;
		float sl = step(0.62, fract(h * 5.0)) * step(max(e.x, e.y), 1.5) * smoothstep(0.42, 0.50, abs(fract((h > 0.5 ? p.x : p.y) * 2.5) - 0.5) * 1.4) * (1.0 - smoothstep(0.05, 0.25, px)); alb *= 1.0 - 0.92 * sl; em = ne * sl * 0.05;
	}
	// Leuchtband an jeder Kante, dahinter eine dunkle Fuge. Manche Stuecke sind schwach und atmen langsam (aus), nichts flackert
	float d = UV.x; float band = (1.0 - wand) * smoothstep(0.16, 0.20, d) * (1.0 - smoothstep(0.34, 0.38, d)); if (zone > 1.5 && zone < 2.5) band = 0.0; float fug = (1.0 - wand) * smoothstep(0.10, 0.13, d) * (1.0 - smoothstep(0.41, 0.44, d)); alb = mix(alb, vec3(0.01), fug); ro = mix(ro, 0.3, fug); float puls = 0.75 + 0.25 * sin(TIME * 1.1 - (p.x - p.y) * 0.16); float aus = 1.0 - 0.55 * glitch_k * step(0.86, hash(floor(p / 6.0))) * (0.5 + 0.5 * sin(TIME * 1.3 + hash(floor(p / 6.0) + 3.0) * 30.0)); em = mix(em, ne * 1.7 * puls * strom * aus, band);
	if (wand > 0.5) {                                        // Wand: Lagen einer Platine, darunter Technik mit kleinen Lichtern
		float t = UV.x; vec3 sn = n; float u = abs(sn.x) > 0.5 ? wp.z : wp.x; vec3 kb = texture(noise_t, vec2(u * 0.11, wp.y * 0.5)).rgb; alb = vec3(0.020, 0.024, 0.034) * (0.7 + 0.6 * kb.g); ro = 0.38; me = 0.3; float lg = fract(wp.y / 0.5); float lage = smoothstep(0.06, 0.09, lg) * (1.0 - smoothstep(0.17, 0.20, lg)); alb = mix(alb, vec3(0.50, 0.30, 0.10), lage * step(t, 1.3)); me = mix(me, 0.95, lage * step(t, 1.3)); un = n;
		vec2 zf = vec2(floor(u / 1.0), floor(wp.y / 0.25)); vec2 zq = vec2(fract(u / 1.0), fract(wp.y / 0.25)); float hz = hash(zf); float unt = smoothstep(1.3, 1.5, t); float ein = step(0.03, zq.x) * step(zq.x, 0.97) * step(0.10, zq.y) * step(zq.y, 0.90); alb = mix(alb, mix(vec3(0.004), vec3(0.030, 0.034, 0.046) * (0.7 + 0.8 * hz), ein), unt);
		vec2 lp = vec2(fract(zq.x * 16.0) - 0.5, (zq.y - 0.5) * 4.0); float li = floor(zq.x * 16.0); float bl = step(0.45, hash(vec2(li + zf.x * 16.0, zf.y))) * step(0.35, hash(vec2(li + zf.x * 3.0, zf.y + floor(TIME * (1.0 + 3.0 * hz))))); float led = unt * step(0.55, hz) * step(li, 7.0) * step(1.0, li) * (1.0 - smoothstep(0.28, 0.42, length(lp))) * bl * (1.0 - smoothstep(0.02, 0.09, px)); vec3 lf = fract(hz * 17.0) < 0.75 ? ne : vec3(1.0, 0.5, 0.05); em = lf * led * 2.4 * strom;
		float bd = smoothstep(0.30, 0.34, t) * (1.0 - smoothstep(0.44, 0.48, t)); em += ne * bd * 1.7 * puls * strom * aus; em += ne * 0.05 * exp(-abs(t - 0.4) * 1.6) * strom; float fuss = 1.0 - smoothstep(-0.2, 3.0, wp.y); em += vec3(0.14, 0.06, 0.24) * fuss * 0.35;
	}
	float ao = COLOR.r; vec3 nn = wand > 0.5 ? n : normalize(n + vec3(un.x, 0.0, un.z)); ALBEDO = rein3(alb * mix(0.55, 1.0, ao)); AO = ao; AO_LIGHT_AFFECT = 0.3; ROUGHNESS = rein1(ro, 0.04, 1.0); METALLIC = rein1(me, 0.0, 1.0); SPECULAR = 0.5; EMISSION = max(em, vec3(0.0)); NORMAL = safe_n((VIEW_MATRIX * vec4(nn, 0.0)).xyz, VIEW);
}
