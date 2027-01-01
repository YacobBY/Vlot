# SPDX-License-Identifier: GPL-3.0-or-later
class_name KadeKaart
extends Control
## De kaart van de kade, van boven, met een punaise voor elk bordje. Het kind trekt met zijn vinger een lijn van punaise naar punaise: het wordt een boog, en dan een kring. In het midden zit de deur.
const PRIK := [Vector2(15, -58), Vector2(-5, -20), Vector2(-5, 22), Vector2(15, 60)]      ## in kunstpixels vanaf het midden van de kaart
const DEUR := Vector2(85, 1)
const STRAAL := 92.0
const KLEUR := ["rood", "geel", "blauw", "groen"]
const LIJST := ["Achteruit lopen.", "Omdraaien als je de sluis ziet.", "Een emmer dragen.", "Fluisteren."]
var prikken := 1                        ## zoveel bordjes hangen er
var geraakt: Array[int] = []            ## langs deze punaises liep de vinger al
var kring := 0.0                        ## zoveel van de kring staat er: 0 tot 1
var _vinger := Vector2.INF
var _f := 1.5
var _t := 0.0
var _prik := 1.0

func _init() -> void:
	name = "kadekaart"
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func leg(vlak: Rect2) -> void:
	_f = minf(vlak.size.x / 238.0, (vlak.size.y - 108.0) / 168.0)
	size = Vector2(238.0 * _f, 168.0 * _f + (106.0 if prikken == 4 else 0.0))
	position = Vector2(vlak.position.x + (vlak.size.x - size.x) * 0.5, vlak.position.y + (vlak.size.y - size.y) * 0.5)
	queue_redraw()

func _op(p: Vector2) -> Vector2: return (p + Vector2(119, 84)) * _f
func prik_op(i: int) -> Vector2: return global_position + _op(PRIK[i])
func deur_op() -> Vector2: return global_position + _op(DEUR)

func prik() -> void:
	_prik = 0.0
	Geluid.speel("klik")
	if Hoofd.rust: _prik = 1.0
	else: create_tween().tween_property(self, "_prik", 1.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func veeg(p: Vector2) -> void:
	_vinger = p - global_position
	for i in prikken: if not i in geraakt and prik_op(i).distance_to(p) < 30.0:
		geraakt.append(i)
		Geluid.speel("klik", -4.0)
	queue_redraw()
func los() -> void:
	_vinger = Vector2.INF
	queue_redraw()

func maak_af() -> void:
	los()
	if Hoofd.rust: kring = 1.0
	else: create_tween().tween_property(self, "kring", 1.0, 1.3).set_trans(Tween.TRANS_SINE)

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _draw() -> void:
	var q := Platen.plaat("spul", "k_kaart")
	var k := Vector2(238, 168) * _f
	draw_rect(Rect2(Vector2(5, 8), k), Color(0.15, 0.1, 0.2, 0.3))
	draw_texture_rect(q.tex, Rect2(Vector2.ZERO, k), false)
	draw_string(Stijl.LEES_VET, Vector2(30, 141) * _f, "De Sluiskade", HORIZONTAL_ALIGNMENT_CENTER, 71.0 * _f, int(9.5 * _f), Stijl.INKT)
	var rood := Color("c0392b")
	var hoek := func(i: int) -> float: return (PRIK[i] - DEUR).angle()
	if kring > 0.0:                                                   # de boog gaat door, en wordt een kring; wat buiten de kaart valt zie je niet
		var van: float = hoek.call(0)
		var l := PackedVector2Array()
		for i in 61:
			var a := van - TAU * kring * i / 60.0
			var p := _op(DEUR + Vector2.from_angle(a) * STRAAL)
			if Rect2(Vector2(8, 4), k - Vector2(16, 8)).has_point(p): l.append(p)
			elif l.size() > 1:
				draw_polyline(l, rood, 3.5)
				l = PackedVector2Array()
			else: l = PackedVector2Array()
		if l.size() > 1: draw_polyline(l, rood, 3.5)
		if kring >= 1.0:
			var c := _op(DEUR)
			var s := 13.0 + sin(_t * 4.0) * 2.5
			draw_arc(c, s, 0, TAU, 24, Color.WHITE, 6.0)
			draw_arc(c, s, 0, TAU, 24, rood, 3.5)
	elif geraakt.size() > 1:
		var s := geraakt.duplicate()
		s.sort()
		var l := PackedVector2Array()
		for i in s.size() - 1: for j in 9: l.append(_op(DEUR + Vector2.from_angle(lerp_angle(hoek.call(s[i]), hoek.call(s[i + 1]), j / 8.0)) * STRAAL))
		draw_polyline(l, rood, 3.5)
	if _vinger != Vector2.INF and not geraakt.is_empty() and kring == 0.0: draw_line(_op(PRIK[geraakt[-1]]), _vinger, Color(rood, 0.6), 3.0)
	for i in prikken:
		var p := Platen.plaat("spul", "k_punaise#" + KLEUR[i])
		var valt := (1.0 - _prik) * 40.0 if i == prikken - 1 else 0.0
		var g := 1.25 if i in geraakt else 1.0
		draw_texture_rect(p.tex, Rect2(_op(PRIK[i]) + (p.schuif * g - Vector2(0, valt)) * _f, p.maat() * _f * g), false)
	if prikken < 4: return
	var r := Rect2(6, k.y + 4.0, k.x - 12.0, 100.0)
	draw_rect(Rect2(r.position + Vector2(4, 5), r.size), Color(0.15, 0.1, 0.2, 0.25))
	draw_rect(r, Color("b9a07e"))
	draw_rect(r.grow(-2.0), Color("fffaf0"))
	for i in 4:
		draw_circle(r.position + Vector2(18, 16 + i * 23), 6.0, [Color("d9574c"), Color("e8b93c"), Color("4a86c8"), Color("5c9a4c")][i])
		draw_string(Stijl.LEES, r.position + Vector2(32, 23 + i * 23), "%d. %s" % [i + 1, LIJST[i]], HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Stijl.INKT)
