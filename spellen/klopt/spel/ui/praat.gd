# SPDX-License-Identifier: GPL-3.0-or-later
class_name Praat
extends Control
## Onder de plek: wie er praat, met wat hij zegt. Gewone dieren krijgen een ballon van papier; Haak krijgt twee grote haakjes, want hij heeft het nooit gezegd.
##   p.zeg("geit", "neutraal", "Ik heb het gedaan.")      p.stil()
##   verder                       het kind tikte hier: het hoeft niet te wachten tot de zin vanzelf om is
signal verder()

const HOOG := 152.0
const NACHT := Color("31365a")
const LICHT := Color("fff4dc")

var hoofd := PratendPortret.new()
var wie := ""
var klaar := false:                     ## de zin is uit: er knippert een pijltje
	set(w):
		klaar = w
		queue_redraw()
var luistert := false
var sterkte := 0.0
var _tekst := Label.new()
var _t := 0.0

func _init() -> void:
	name = "praat"
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(hoofd)
	hoofd.size = Vector2(PratendPortret.BREED, PratendPortret.HOOG)
	_tekst.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tekst.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tekst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tekst)
	gui_input.connect(func(e: InputEvent) -> void: if Scherm.is_tik(e): verder.emit())

func haakjes() -> bool: return wie == "haak" and not _hardop
var _hardop := false                     ## een keer zegt Haak iets zonder haakjes: dan krijgt hij een ballon, zoals iedereen

func _ballon() -> Rect2: return Rect2(96, 10, size.x - 106, size.y - Hoofd.randen[3] - 20.0)

func leg() -> void:
	hoofd.position = Vector2(4, size.y - Hoofd.randen[3] - PratendPortret.HOOG + 2.0)
	var b := _vak_tekst()
	_tekst.position = b.position
	_tekst.size = b.size
	queue_redraw()

func _vak_tekst() -> Rect2: return _ballon().grow_individual(-24.0 if haakjes() else -14.0, -4.0, -22.0 if haakjes() else -12.0, -6.0)

func zeg(wie_: String, gevoel: String, tekst: String) -> void:
	wie = wie_
	_hardop = wie_ == "haak" and not tekst.begins_with("(")
	hoofd.zet(wie_, gevoel)
	hoofd.hop(4.0)
	var t := tekst
	if haakjes(): t = tekst.trim_prefix("(").trim_suffix(")")      # de haakjes staan er groot omheen
	_tekst.text = t
	_tekst.add_theme_color_override("font_color", LICHT if haakjes() else Stijl.INKT)
	var b := _vak_tekst()
	var maat := 21 if not bool(Staat.instelling("grote_letters", false)) else 25
	while maat > 15 and Stijl.LEES.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, b.size.x, maat, -1, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND).y > b.size.y: maat -= 1
	_tekst.add_theme_font_size_override("font_size", maat)
	leg()
	klaar = false
	queue_redraw()

func leeg() -> bool: return _tekst.text == ""

func stil() -> void:
	wie = ""
	_tekst.text = ""
	hoofd.zet("", "")
	queue_redraw()

func _process(delta: float) -> void:
	_t += delta
	if klaar or luistert: queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), NACHT)
	var px := PixelVak.PX
	draw_rect(Rect2(0, 0, size.x, px * 2.0), Color("1f2340"))
	draw_rect(Rect2(0, px * 2.0, size.x, px), Color("4a5080"))
	for i in int(size.x / 24.0) + 1: for j in int(size.y / 24.0) + 1:      # een heel rustig stippeltje, zoals de binnenkant van een mapje
		draw_rect(Rect2(i * 24.0 + (12.0 if j % 2 else 0.0), 14.0 + j * 24.0, px, px), Color("3b4169"))
	if _tekst.text == "": return
	var b := _ballon()
	if haakjes():
		for kant: float in [1.0, -1.0]: _haakje(b, kant)
	else:
		var q := Vector2(b.position.x, b.end.y - 30.0)
		draw_colored_polygon(PackedVector2Array([q + Vector2(4, -8), q + Vector2(4, 14), q + Vector2(-13, 8)]), Stijl.RAND)
		draw_style_box(_vak(), b)
		draw_colored_polygon(PackedVector2Array([q + Vector2(5, -4), q + Vector2(5, 9), q + Vector2(-7, 6)]), Stijl.PAPIER)
	if klaar:
		var c := Vector2(b.end.x - (30.0 if haakjes() else 16.0), b.end.y - 13.0 + sin(_t * 5.0) * 2.0)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-6, -4), c + Vector2(6, -4), c + Vector2(0, 4)]), LICHT if haakjes() else Stijl.RAND)
	if luistert:
		var c := hoofd.position + Vector2(78, 30)
		for i in 3: draw_arc(c, 8.0 + i * 8.0 + sin(_t * 6.0 + i), -0.8, 0.8, 10, Color(LICHT, clampf(sterkte * 4.0 - i * 0.6, 0.2, 1.0)), 3.0)

static var _stijlvak: PixelVak
static func _vak() -> PixelVak:
	if _stijlvak == null: _stijlvak = PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2(14, 10), 2)
	return _stijlvak

## Een haakje in trapjes: dik in het midden, smal aan de punten, zoals een gewoon haakje.
func _haakje(b: Rect2, kant: float) -> void:
	var px := PixelVak.PX * 1.5
	var h := b.size.y - 4.0
	var n := int(h / px)
	for i in n:
		var t := (i + 0.5) / n * 2.0 - 1.0
		var x := 14.0 * t * t
		var dik := lerpf(6.6, 2.0, t * t)
		var xx := b.position.x + x if kant > 0.0 else b.end.x - x - dik
		draw_rect(Rect2(floorf(xx / px) * px, b.position.y + 2.0 + i * px, ceilf(dik / px) * px, px + 0.3), LICHT)
