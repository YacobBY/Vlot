# SPDX-License-Identifier: GPL-3.0-or-later
class_name StraatLetters
extends Node2D
## De e's die uit je zinnen vielen: ze liggen op straat tot je ze opraapt.     s.erbij(punt)     s.raap(punt) -> true als daar een e lag
var liggen: Array = []                  ## [plek in kunstpixels, hoek]

func erbij(p: Vector2, hoek := randf_range(-1.4, 1.4)) -> void:
	liggen.append([Vector2(clampf(p.x, 20.0, 250.0), clampf(p.y, 292.0, 350.0)).round(), snappedf(hoek, 0.4)])
	queue_redraw()

func raap(p: Vector2) -> bool:
	var beste := -1
	for i in liggen.size(): if liggen[i][0].distance_to(p) < 15.0 and (beste < 0 or liggen[i][0].distance_to(p) < liggen[beste][0].distance_to(p)): beste = i
	if beste < 0: return false
	liggen.remove_at(beste)
	queue_redraw()
	return true

func _draw() -> void:
	var q := Platen.plaat("spul", "r_e")
	for l: Array in liggen:
		draw_rect(Rect2(l[0] + Vector2(-5, 2), Vector2(11, 3)), Color(0.15, 0.1, 0.2, 0.25))
		draw_set_transform(l[0], l[1])
		draw_texture_rect_region(q.tex.atlas, Rect2(Vector2(-6, -8), q.maat()), q.tex.region)
	draw_set_transform(Vector2.ZERO)
