// SPDX-License-Identifier: GPL-3.0-or-later
// Bijna zwart, met ronde gaten waar licht is. Op hele kunstpixels, met een gestippelde rand.
shader_type canvas_item;
render_mode unshaded;
uniform vec4 licht[8];          // x, y, straal, hoe fel
uniform int n = 0;
uniform float diep = 0.95;
uniform vec3 kleur = vec3(0.035, 0.045, 0.115);
uniform vec2 maat = vec2(270.0, 480.0);
void fragment() {
	vec2 p = floor(UV * maat) + 0.5;
	int x = int(mod(p.x, 4.0)), y = int(mod(p.y, 4.0));
	float m[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	float st = (m[x + y * 4] + 0.5) / 16.0;
	float l = 0.0;
	for (int i = 0; i < n; i++) {
		float d = length(p - licht[i].xy) / max(1.0, licht[i].z);
		l = max(l, licht[i].w * clamp((1.0 - d) * 2.2, 0.0, 1.0));
	}
	float a = diep * (1.0 - l);
	a = floor(a * 7.0 + st) / 7.0;
	COLOR = vec4(kleur, clamp(a, 0.0, diep));
}
