# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Enzo, met een ballon ernaast. Hij maakt nooit een zin af... Ook anderen kunnen hier iets zeggen: `zeg("Ik ben kurkdroog!", "olifant", "boos")`.
##   De woorden komen een voor een; een tik op de ballon laat meteen alles zien.
const Vel := preload("res://spelletjes/gemeen/vel.gd")
const INKT := Color("2b2833")
const PER_LETTER := 0.022
const HOOFD := 66.0

var wie := "vleermuis"
var gevoel := "neutraal"
var tekst := ""
var _t := 0.0
var _klok := 0.0
var _knipper := 2.0
var _hop := 0.0

func _init() -> void:
	name = "enzo"
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func zeg(tekst_: String, wie_ := "vleermuis", gevoel_ := "neutraal") -> void:
	if tekst_ == tekst and wie_ == wie: return
	if wie_ != wie: _hop = 1.0
	tekst = tekst_
	wie = wie_
	gevoel = gevoel_
	_t = 0.0 if not Hoofd.rust else 99.0
	queue_redraw()

func stil() -> void: zeg("")
func klaar() -> bool: return _t >= tekst.length() * PER_LETTER

func _gui_input(e: InputEvent) -> void:
	if Scherm.is_tik(e): _t = 99.0

func _process(dt: float) -> void:
	_t += dt
	_klok += dt
	_knipper -= dt
	_hop = move_toward(_hop, 0.0, dt * 3.0)
	if _knipper < -0.12: _knipper = randf_range(2.6, 4.6)
	queue_redraw()

func letters() -> Font: return Stijl.LEES
func maat() -> int: return 17 if size.x < 470.0 else 20

func _draw() -> void:
	if tekst == "": return
	var praat := not klaar()
	var mond := "0"
	if praat: mond = ["1", "2", "1", "0"][int(_klok / 0.11) % 4]
	elif _knipper < 0.0: mond = "dicht"
	var p := Vel.hoofd(wie, gevoel, mond)
	var f := HOOFD / 88.0
	var links := 0.0
	if not p.is_empty():
		var r: Rect2 = p[1]
		f = HOOFD / maxf(r.size.x, 62.0)
		var hoog := minf(r.size.y, size.y / f)
		var adem := 1.0 if fmod(_klok, 2.4) > 1.4 or praat and int(_klok * 7.0) % 2 == 0 else 0.0
		draw_texture_rect_region(p[0], Rect2(0, size.y - hoog * f + adem - sin(_hop * PI) * 8.0, r.size.x * f, hoog * f), Rect2(r.position, Vector2(r.size.x, hoog)))
		links = HOOFD + 8.0
	var l := letters()
	var breed := size.x - links - 22.0
	var px := maat()                                          # een lange zin krijgt iets kleinere letters, zodat hij altijd in de ballon past
	while px > 14 and l.get_multiline_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, breed, px).y + 14.0 > size.y: px -= 1
	var m := l.get_multiline_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, breed, px)
	var hoog2 := clampf(m.y + 14.0, 40.0, size.y)
	var vak := Rect2(links, maxf(0.0, (size.y - hoog2) * 0.5), minf(size.x - links, maxf(m.x + 24.0, 90.0)), hoog2)
	var y := vak.position.y + minf(vak.size.y - 14.0, 26.0)
	if links > 0.0:
		draw_colored_polygon(PackedVector2Array([Vector2(links + 2, y - 7), Vector2(links + 2, y + 7), Vector2(links - 11, y + 3)]), INKT)
	PixelVak.maak(Color("fffdf6"), INKT, Vector2.ZERO, 0, 3).draw(get_canvas_item(), vak)
	if links > 0.0: draw_colored_polygon(PackedVector2Array([Vector2(links + 5, y - 4), Vector2(links + 5, y + 4), Vector2(links - 5, y + 2)]), Color("fffdf6"))
	var te_zien := tekst.length() if not praat else int(_t / PER_LETTER)
	draw_multiline_string(l, vak.position + Vector2(12, 7 + l.get_ascent(px)), tekst.left(te_zien), HORIZONTAL_ALIGNMENT_LEFT, m.x + 1.0, px, -1, INKT)
