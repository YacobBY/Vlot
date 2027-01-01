# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das@jas.gd"
## Das als een glas. Alles staat in das@jas.gd; hier wordt alleen het glas doorzichtig gemaakt: wat blauwig licht is, daar kijk je doorheen. Zijn gezicht, de rand en de glimlichten blijven dicht.
func _init(pak_ := "") -> void:
	ding = "glas"
	super(pak_)

func plaat(naam: String, rot: int) -> Art.Plaat:
	var pl := super(naam, rot)
	var img: Image = pl.img.duplicate()
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var k := img.get_pixel(x, y)
			if k.a < 1.0 or k.v < 0.62 or k.b - k.r < 0.035: continue
			var dik := k.b - k.r >= 0.14                                     # de bodem en het water bovenin
			k = Color("#8CCBE0") if dik else Color("#B4E0EE").lerp(k, 0.35)
			k.a = 0.62 if dik else 0.42
			img.set_pixel(x, y, k)
	return Art.Plaat.new(img, pl.dx, pl.dy)
