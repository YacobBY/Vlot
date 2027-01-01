# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Tekent alle mondjes op een vel voor het spel, en een vel om te bekijken:
##   godot --headless --path spel --script res://tests/mondjes.gd -- <map van spel>/beeld/mondjes.png [kijkvel.png]
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var l: Array = Mondje.VORM.keys()
	var vel := Image.create_empty(Mondje.B * Mondje.STAPPEN, Mondje.H * l.size(), false, Image.FORMAT_RGBA8)
	for i in l.size(): for s in Mondje.STAPPEN: vel.blit_rect(Mondje.beeld(l[i], s), Rect2i(0, 0, Mondje.B, Mondje.H), Vector2i(s * Mondje.B, i * Mondje.H))
	vel.save_png(a[0])
	if a.size() > 1:
		var k := 9
		var v := Image.create_empty(k * 112, ceili(l.size() / float(k)) * 62, false, Image.FORMAT_RGBA8)
		v.fill(Color("bcd9f2"))
		for i in l.size(): for s in 2:
			var c := Vector2(i % k * 112 + 28 + s * 54, i / k * 62 + 31)
			for y in range(-27, 28): for x in range(-27, 28): if Vector2(x, y).length() < 27: v.set_pixel(int(c.x) + x, int(c.y) + y, Mondje.kleur(l[i]))
			var m := Mondje.beeld(l[i], 0 if s == 0 else Mondje.STAPPEN - 1)
			v.blend_rect(m, Rect2i(Vector2i.ZERO, m.get_size()), Vector2i(c) - m.get_size() / 2)
		v.resize(v.get_width() * 2, v.get_height() * 2, Image.INTERPOLATE_NEAREST)
		v.save_png(a[1])
	print("mondjes: ", l.size())
	quit()
