// SPDX-License-Identifier: GPL-3.0-or-later
// De bollen van de trekharmonica: zeepbellen die naar elkaar toe trekken en aan elkaar kleven. Alles op hele kunstpixels (het vel is zo groot als het beeld in kunstpixels), dus zo goedkoop dat een oude telefoon het ook kan.
shader_type canvas_item;
render_mode unshaded;

uniform int n = 0;
uniform vec4 bol[10];            // x, y, straal, hoe hard hij nu klinkt (0 tot 1)
uniform vec4 kleur[10];
uniform vec4 plet[10];           // de kant waarop hij uitrekt (x, y), hoeveel, en hoe doorzichtig
uniform vec2 maat = vec2(270.0, 480.0);
uniform float kleef = 18.0;     // hoe ver ze naar elkaar toe trekken
uniform float tijd = 0.0;

float samen(float a, float b, float k) { float h = max(k - abs(a - b), 0.0) / k; return min(a, b) - h * h * k * 0.25; }

// een ruitje van vier bij vier om tussen twee tinten te stippelen, zoals in de rest van het beeld
float stippel(vec2 p) {
	int x = int(mod(p.x, 4.0)), y = int(mod(p.y, 4.0));
	int i = x + y * 4;
	float m[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return (m[i] + 0.5) / 16.0;
}

void fragment() {
	vec2 p = floor(UV * maat) + 0.5;
	float d = 1e4;
	float som = 0.0, licht = 0.0, glans = 0.0, dicht = 0.0;
	vec3 c = vec3(0.0);
	vec2 bolling = vec2(0.0);
	for (int i = 0; i < n; i++) {
		float r = bol[i].z;
		if (r < 1.0) continue;
		vec2 q = p - bol[i].xy;
		vec2 kant = plet[i].xy;
		float s = plet[i].z, langs = dot(q, kant);
		q = kant * langs / (1.0 + s) + (q - kant * langs) * (1.0 + s * 0.55);
		float e = length(q) - r;
		d = d > 9e3 ? e : samen(d, e, kleef);
		float w = exp(clamp(-e / 3.6, -12.0, 12.0));
		som += w; c += kleur[i].rgb * w; bolling += q / r * w; licht += bol[i].w * w; dicht += plet[i].w * w;
		// twee vlekjes licht linksboven, en een kleintje rechtsonder: dan is het een zeepbel
		vec2 g = (q - vec2(-0.40, -0.46) * r) / (r * vec2(0.20, 0.125));
		g = vec2(g.x * 0.86 + g.y * 0.5, g.y * 0.86 - g.x * 0.5);
		if (dot(g, g) < 1.0) glans = 1.0;
		if (length(q - vec2(-0.60, -0.16) * r) < r * 0.065) glans = 1.0;
		if (length(q - vec2(0.56, 0.50) * r) < r * 0.07) glans = max(glans, 0.55);
	}
	if (som <= 0.0) discard;
	c /= som; bolling /= som; licht /= som; dicht /= som;
	float st = stippel(p);
	if (d > 0.0) {                                             // eromheen: een gloed als hij klinkt
		float ver = 1.5 + 7.0 * licht;
		float g = (1.0 - d / ver) * licht;
		if (d < ver && g > st * 0.9) COLOR = vec4(mix(c, vec3(1.0, 0.98, 0.86), 0.6), 0.62 * dicht);
		else discard;
	} else {
		float rand = clamp(length(bolling), 0.0, 1.0);
		vec3 nrm = vec3(bolling, sqrt(max(0.0, 1.0 - rand * rand)));
		float l = dot(nrm, normalize(vec3(-0.5, -0.72, 0.62)));
		// de kleuren van een zeepvlies, heel zacht, die langzaam ronddraaien
		vec3 vlies = 0.055 * sin(vec3(0.0, 2.1, 4.2) + bolling.x * 3.2 + bolling.y * 4.4 + tijd * 0.7);
		float trede = floor((l * 0.5 + 0.5) * 5.0 + st * 0.9) / 5.0;
		vec3 k = mix(c * 0.74 + vec3(0.03, 0.0, 0.07), c, smoothstep(0.1, 0.62, trede));
		k = mix(k, vec3(1.0), smoothstep(0.62, 1.15, trede) * 0.62);
		k += vlies;
		k = mix(k, vec3(1.0, 0.99, 0.92), licht * 0.34);
		float a = mix(0.80, 0.94, smoothstep(0.55, 0.95, rand));
		if (d > -2.2 && d <= -1.05) k = mix(k, vec3(1.0), 0.42);      // een lichte binnenrand
		if (d > -1.05) { k = mix(c * 0.52, vec3(0.42, 0.345, 0.463), 0.35); a = 0.96; }
		if (glans > 0.0 && d < -2.0) { k = mix(k, vec3(1.0), glans); a = 0.97; }
		COLOR = vec4(k, a * dicht);
	}
}
