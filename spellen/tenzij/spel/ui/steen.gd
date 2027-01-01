# SPDX-License-Identifier: GPL-3.0-or-later
class_name Steen
extends Control
## De stenen plaat in de muur, van dichtbij: Artikel 9, en onder het mos nog een. Vegen krabt het mos eraf.
##   s.stand = "mos"      s.krab(afstand)      true = schoon
var stand := "mos"
var _mos := 0.0                         ## hoeveel er al af is, 0 tot 1
var breed := 340.0

func _init() -> void:
	name = "steen"
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func krab(eenheden: float) -> bool:
	_mos = minf(1.0, _mos + eenheden / 1500.0)
	var nu := "mos" if _mos < 0.3 else "half" if _mos < 1.0 else "schoon"
	if nu != stand:
		stand = nu
		Geluid.speel("veeg")
	queue_redraw()
	return stand == "schoon"

func leg(midden: Vector2, b: float) -> void:
	breed = b
	size = Vector2(b, b * 136.0 / 224.0)
	position = midden - size * 0.5
	queue_redraw()

func _draw() -> void:
	var q := Platen.plaat("spul", "k_steenplaat#" + stand)
	var f := breed / q.maat().x
	draw_rect(Rect2(6, 8, size.x, size.y), Color(0.15, 0.1, 0.2, 0.28))
	draw_texture_rect(q.tex, Rect2(Vector2.ZERO, q.maat() * f), false)
	_zin("Artikel 9", "Een regel geldt zodra hij hangt.", 10.0 * f)
	if stand == "schoon": _zin("Artikel 10", "Een regel haal je weg waar hij hangt.", 71.0 * f)

func _zin(kop: String, tekst: String, y: float) -> void:
	var l := [[kop, 23, Stijl.KNOP]]
	for z in _regels(tekst, 20): l.append([z, 20, Stijl.LEES_VET])
	for q: Array in l:
		y += q[1] * 1.12
		var b: float = q[2].get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, q[1]).x
		draw_string(q[2], Vector2((size.x - b) * 0.5 + 1.5, y + 1.5), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, q[1], Color("d9d6e2"))      # uitgehakt: een lichte rand eronder
		draw_string(q[2], Vector2((size.x - b) * 0.5, y), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, q[1], Color("4a4458"))

func _regels(t: String, maat: int) -> Array:
	var uit := [""]
	for w in t.split(" "):
		if uit[-1] != "" and Stijl.LEES_VET.get_string_size(uit[-1] + " " + w, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x > size.x - 54.0: uit.append(w)
		else: uit[-1] = w if uit[-1] == "" else uit[-1] + " " + w
	return uit
