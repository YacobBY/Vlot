# SPDX-License-Identifier: GPL-3.0-or-later
class_name Gesprek
extends Control
## Wie er iets zegt, onder in beeld, over de tas heen: zijn hoofd, zijn naam en zijn zin. Een tik, en het gaat verder.
var hoofd := PratendPortret.new()
var wie := ""
var tekst := ""
var fluister := false                  ## hij fluistert: kleinere, lichtere letters
var verder := 0.0                       ## 0 tot 1: zoveel van de tijd is om
var _t := 0.0
var _uit := 0.0                         ## zoveel letters staan er al

func _init() -> void:
	name = "gesprek"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hoofd.size = Vector2(PratendPortret.BREED, PratendPortret.HOOG)
	add_child(hoofd)
	hide()

func zeg(wie_: String, gevoel: String, tekst_: String) -> void:
	wie = wie_
	tekst = tekst_
	_uit = 0.0
	hoofd.zet(wie_, gevoel)
	hoofd.praat = true
	hoofd.hop()
	show()
	leg()

func leg() -> void:
	hoofd.position = Vector2(6, size.y - Hoofd.randen[3] - PratendPortret.HOOG + 4.0)
	queue_redraw()

func klaar() -> bool: return _uit >= tekst.length()
func alles() -> void: _uit = tekst.length()

func _process(delta: float) -> void:
	if not visible: return
	_t += delta
	if _uit < tekst.length():
		_uit += delta * 46.0
		if _uit >= tekst.length(): hoofd.praat = false
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Stijl.ROOM)
	draw_rect(Rect2(0, 0, size.x, PixelVak.PX * 2.0), Stijl.RAND)
	var v := Rect2(98, 12, size.x - 108.0, minf(size.y - Hoofd.randen[3] - 26.0, 132.0))
	draw_style_box(PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2(14, 10), 2), v)
	var q := Vector2(v.position.x, clampf(hoofd.position.y + 48.0, v.position.y + 26.0, v.end.y - 24.0))
	draw_colored_polygon(PackedVector2Array([q + Vector2(3, -11), q + Vector2(3, 11), q + Vector2(-12, 3)]), Stijl.RAND)
	draw_colored_polygon(PackedVector2Array([q + Vector2(4, -7), q + Vector2(4, 7), q + Vector2(-6, 2)]), Stijl.PAPIER)
	draw_string(Stijl.KNOP, v.position + Vector2(15, 22), str(PratendPortret.figuren.get(wie, {}).get("naam", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("a05a3c"))
	var maat := (20 if size.x < 470.0 else 23) - (4 if fluister else 0)
	var inkt := Color(Stijl.INKT, 0.62) if fluister else Stijl.INKT
	var z := Zetsel.zet([[tekst, false]], v.size.x - 30.0, maat)
	if z.hoog > v.size.y - 34.0: z = Zetsel.zet([[tekst, false]], v.size.x - 26.0, maat - 2)
	var n := 0
	for w: Dictionary in z.woorden:                                  # de woorden komen een voor een, op het tempo van iemand die praat
		if n <= int(_uit): draw_string(z.letter, v.position + Vector2(15.0 + w["x"], 27.0 + w["y"] + maat), w["t"], HORIZONTAL_ALIGNMENT_LEFT, -1, maat if z.maat == maat else z.maat, inkt)
		n += str(w["t"]).length() + 1
	if klaar() and fmod(_t, 0.9) < 0.55:                             # hier gaat het verder
		var c := v.end - Vector2(18, 16)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-6, -4), c + Vector2(6, -4), c + Vector2(0, 5)]), Color("c05a2a"))
