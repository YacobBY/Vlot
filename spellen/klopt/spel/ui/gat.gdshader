// SPDX-License-Identifier: GPL-3.0-or-later
// Een merkteken, geen kleur: alles wat hier dekt wordt in doek.gdshader een wit gat (paars) of een gat waar je doorheen kijkt (groen).
shader_type canvas_item;
render_mode unshaded;
uniform vec4 kleur : source_color = vec4(1.0, 0.0, 1.0, 1.0);
void fragment() {
	if (texture(TEXTURE, UV).a < 0.5) discard;
	COLOR = vec4(kleur.rgb, 1.0);
}
