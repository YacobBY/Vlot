// SPDX-License-Identifier: GPL-3.0-or-later
// Van foto naar krant: grijze inkt op papier, met een raster van puntjes. inkt = 0 laat alles zoals het is.
shader_type canvas_item;
uniform float inkt = 0.0;
uniform float korrel = 4.0;

void fragment() {
	vec4 c = COLOR;
	if (inkt > 0.0) {
		float l = dot(c.rgb, vec3(0.30, 0.59, 0.11));
		vec2 p = FRAGCOORD.xy / korrel;
		p = vec2(p.x + p.y, p.y - p.x) * 0.7071;
		float punt = sin(p.x * 3.14159) * sin(p.y * 3.14159) * 0.16;
		float s = clamp(l * 1.06 - 0.02 + punt, 0.0, 1.0);
		vec3 druk = mix(vec3(0.17, 0.155, 0.20), vec3(0.955, 0.93, 0.865), smoothstep(0.06, 0.94, s));
		c.rgb = mix(c.rgb, druk, inkt);
	}
	COLOR = c;
}
