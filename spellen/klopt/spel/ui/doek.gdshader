// SPDX-License-Identifier: GPL-3.0-or-later
// Een verklaring is een vel papier dat over de echte plek ligt. Links van de scheurlijn zie je het vel (de versie van de getuige, in de kleuren van oud papier),
// rechts ervan hoe het echt is. Een wit gat is echt uit het papier geknipt. Scheurt het vel, dan tekent dezelfde shader de twee helften (soort 1 en 2).
shader_type canvas_item;
render_mode unshaded;
uniform sampler2D echt : filter_nearest, repeat_disable;
uniform sampler2D versie : filter_nearest, repeat_disable;
uniform vec4 stuk = vec4(0.0, 0.0, 270.0, 480.0);      // welk deel van het beeld dit vlak laat zien, in kunstpixels
uniform float scheur = -20.0;                          // hier loopt de scheurlijn
uniform float wapper = 0.0;                            // zo hard waait de rand
uniform float tijd = 0.0;
uniform int soort = 0;                                 // 0 samen, 1 de linkerhelft, 2 de rechterhelft
uniform vec2 punt = vec2(135.0, 240.0);                // hier begon de scheur
uniform float open = 0.0;                              // en zo ver is hij al
uniform float kleurig = 0.30;                          // zoveel van de eigen kleur blijft er over op het papier
uniform vec2 niveau = vec2(0.14, 0.98);                // zo donker en zo licht is deze plaat: daartussen gebruikt het papier al zijn kleuren

float h1(float n) { return fract(sin(n * 127.1 + 3.7) * 43758.5453); }
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float golf(float y, float stap) { float i = floor(y / stap), f = fract(y / stap); return mix(h1(i), h1(i + 1.0), f * f * (3.0 - 2.0 * f)); }
float vlek(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
float rafel(float y) { return golf(y, 31.0) * 9.0 + golf(y + 77.0, 9.0) * 5.0 + floor(h1(y * 1.7) * 2.6) - 8.0; }
float bayer(vec2 p) { vec2 a = mod(floor(p), 2.0), b = mod(floor(p * 0.5), 2.0);
	return (mod(a.x * 2.0 + a.y * 3.0, 4.0) * 4.0 + mod(b.x * 2.0 + b.y * 3.0, 4.0) + 0.5) / 16.0; }
bool is_gat(vec3 c) { return c.r > 0.9 && c.g < 0.1 && c.b > 0.9; }
bool is_open(vec3 c) { return c.g > 0.9 && c.r < 0.1 && c.b < 0.1; }

vec3 papier(vec3 c, vec2 p) {
	float l = dot(c, vec3(0.30, 0.58, 0.12));
	l = clamp((l - niveau.x) / (niveau.y - niveau.x), 0.0, 1.0);
	float n = 9.0, q = clamp(floor(l * n + bayer(p) * 0.9) / n, 0.0, 1.0);
	vec3 inkt = vec3(0.24, 0.16, 0.14), bruin = vec3(0.53, 0.37, 0.26), zand = vec3(0.79, 0.63, 0.43), room = vec3(0.93, 0.82, 0.62), licht = vec3(0.985, 0.925, 0.78);
	vec3 k = q < 0.25 ? mix(inkt, bruin, q * 4.0) : q < 0.5 ? mix(bruin, zand, q * 4.0 - 1.0) : q < 0.75 ? mix(zand, room, q * 4.0 - 2.0) : mix(room, licht, q * 4.0 - 3.0);
	k += (c - vec3(dot(c, vec3(0.30, 0.58, 0.12)))) * kleurig;
	k *= 1.0 - 0.06 * step(0.82, h2(p)) - 0.10 * smoothstep(0.52, 0.85, vlek(p / 46.0 + 7.0)) * vlek(p / 11.0);      // korrel, en vlekken van thee
	float vx = abs(p.x - 134.0 - floor(golf(p.y, 60.0) * 2.0)), vy = abs(p.y - 262.0 - floor(golf(p.x, 70.0) * 2.0));      // twee keer gevouwen
	if (vx < 1.0 || vy < 1.0) k *= 0.90; else if (vx < 2.0 || vy < 2.0) k = mix(k, vec3(1.0, 0.96, 0.86), 0.28);
	return k;
}

// Het vel op deze pixel: wit waar er iets verzwegen is, en doorzichtig waar het uitgeknipt is.
vec4 vel(ivec2 ip, vec2 p, vec3 e) {
	vec3 v = texelFetch(versie, ip, 0).rgb;
	if (is_open(v)) {                                     // je kijkt erdoorheen: aan de bovenkant valt de schaduw van het papier
		bool rand = !is_open(texelFetch(versie, ip + ivec2(-1, -2), 0).rgb) || !is_open(texelFetch(versie, ip + ivec2(-2, -1), 0).rgb);
		bool rand2 = !is_open(texelFetch(versie, ip + ivec2(-3, -4), 0).rgb);
		return vec4(e * (rand ? 0.62 : rand2 ? 0.8 : 1.0), 1.0);
	}
	if (is_gat(v)) {
		bool rand = !is_gat(texelFetch(versie, ip + ivec2(0, -1), 0).rgb) || !is_gat(texelFetch(versie, ip + ivec2(-1, 0), 0).rgb);
		bool rand2 = !is_gat(texelFetch(versie, ip + ivec2(-1, -2), 0).rgb);
		return vec4(rand ? vec3(0.74, 0.74, 0.80) : rand2 ? vec3(0.90, 0.91, 0.95) : vec3(1.0), 1.0);
	}
	for (int i = 0; i < 4; i++) {                          // om een gat heen is het papier rafelig en licht
		ivec2 o = ivec2(i == 0 ? 1 : i == 1 ? -1 : 0, i == 2 ? 1 : i == 3 ? -1 : 0);
		vec3 b = texelFetch(versie, ip + o, 0).rgb, b2 = texelFetch(versie, ip + o * 2, 0).rgb;
		if (is_gat(b) || is_open(b)) return vec4(vec3(0.43, 0.30, 0.22), 1.0);
		if ((is_gat(b2) || is_open(b2)) && h2(p) > 0.35) return vec4(vec3(1.0, 0.96, 0.86), 1.0);
	}
	return vec4(papier(v, p), 1.0);
}

void fragment() {
	vec2 q = stuk.xy + UV * stuk.zw;
	ivec2 ip = ivec2(floor(q));
	vec2 p = vec2(ip);
	vec3 e = texelFetch(echt, ip, 0).rgb;
	float rand = scheur + rafel(p.y) + wapper * (sin(p.y * 0.031 + tijd * 7.0) + 0.5 * sin(p.y * 0.083 - tijd * 11.0));
	float d = q.x - rand;
	float vezel = 1.6 + floor(h1(p.y * 3.3) * 2.4);
	if (soort == 0) {
		if (d < 0.0) {
			vec4 v = vel(ip, p, e);
			if (d > -vezel) v.rgb = vec3(1.0, 0.975, 0.91) - 0.05 * h2(p);
			else if (d > -vezel - 1.0) v.rgb *= 0.80;
			else if (d > -11.0) v.rgb = mix(v.rgb, vec3(1.0, 0.95, 0.84), 0.20 * (d + 11.0) / 11.0);
			COLOR = vec4(v.rgb, 1.0);
		} else {
			float s = clamp(1.0 - d / 9.0, 0.0, 1.0);          // de schaduw van het vel op de echte plek
			COLOR = vec4(e * (1.0 - 0.42 * s * s), 1.0);
		}
	} else {
		float af = abs(p.y - punt.y), lijn = punt.x + (p.y - punt.y) * 0.10 + (rafel(p.y * 1.3 + 40.0) - 1.0) * (0.4 + min(1.0, af / 60.0));
		float gat = max(0.0, open * 560.0 - af) * 0.055;
		float k = soort == 1 ? lijn - gat - q.x : q.x - lijn - gat;
		if (open * 560.0 < af) k = soort == 1 ? lijn - q.x : q.x - lijn;
		if (k < 0.0 || d > 0.0) discard;
		vec4 v = vel(ip, p, e);
		if (is_open(texelFetch(versie, ip, 0).rgb)) discard;
		if (open * 560.0 > af) {
			if (k < vezel) v.rgb = vec3(1.0, 0.975, 0.91); else if (k < vezel + 1.0) v.rgb *= 0.78;
		}
		COLOR = vec4(v.rgb, 1.0);
	}
}
