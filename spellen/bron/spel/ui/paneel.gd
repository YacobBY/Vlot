# SPDX-License-Identifier: GPL-3.0-or-later
class_name Paneel
extends Control
## De balk onder de plek: wie er praat, met een ballon, een knop terug, en soms een knop om verder te gaan.  (Naar Los.)
##   p.zeg("enzo", "neutraal", "Hij is...")     p.stil()     p.leg(maat_van_het_scherm)     p.verder("naar de redactie")  ("" = weg)
signal getikt(wat: String)              ## "ballon", "terug" of "verder"
const HOOG := 150.0
const LANG := 190.0
var hoofd := PratendPortret.new()
var nacht := false:
	set(w):
		nacht = w
		queue_redraw()
var _ballon := PanelContainer.new()
var _tekst := Label.new()
var _terug := Button.new()
var _verder := Button.new()
var _zin := ""
var _krant: Voorpagina

func _init() -> void:
	name = "paneel"
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(hoofd)
	hoofd.size = Vector2(PratendPortret.BREED, PratendPortret.HOOG)
	_tekst.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tekst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ballon.add_child(_tekst)
	_ballon.gui_input.connect(func(e: InputEvent) -> void: if Scherm.is_tik(e): getikt.emit("ballon"))
	add_child(_ballon)
	_ballon.resized.connect(queue_redraw)
	_terug.name = "terug"
	_terug.theme_type_variation = "Rond"
	_terug.focus_mode = Control.FOCUS_NONE
	_terug.pressed.connect(func() -> void: getikt.emit("terug"))
	_terug.draw.connect(_teken_terug)
	add_child(_terug)
	_verder.name = "verder"
	_verder.focus_mode = Control.FOCUS_NONE
	_verder.add_theme_font_size_override("font_size", 18)
	_verder.pressed.connect(func() -> void: getikt.emit("verder"))
	_verder.hide()
	add_child(_verder)
	_ballon.hide()
	hoofd.hide()

## Onderaan het scherm, HOOG tot LANG hoog. Wat er op een lange telefoon over is wordt lucht boven de plek: hij geeft hoeveel kunstpixels (hoogstens `lucht`).
func leg(maat: Vector2, lucht := 0.0) -> float:
	var r := Hoofd.randen
	var px := maat.x / 270.0
	var over := maxf(0.0, maat.y - maat.x * 4.0 / 3.0 - HOOG - r[3])
	var meer := floorf(minf(lucht, maxf(0.0, over - (LANG - HOOG)) / px))
	var hoog := HOOG + r[3] + over - meer * px
	position = Vector2(0, maat.y - hoog)
	size = Vector2(maat.x, hoog)
	var binnen := hoog - r[3]
	hoofd.position = Vector2(6, binnen - PratendPortret.HOOG + 4.0)
	_terug.position = Vector2(8.0 + r[0], r[1] + 8.0 - position.y)      # linksboven, over de lucht: dan ligt hij nooit op een lange zin
	_terug.size = Vector2(48, 48)
	_leg_ballon()
	queue_redraw()
	return meer

func _leg_ballon() -> void:
	var links := 98.0 if hoofd.visible else 12.0
	_ballon.position = Vector2(links, 10)
	var groot := 19 if size.x < 470.0 else 22
	var ruimte := size.y - Hoofd.randen[3] - 24.0                 # zo hoog mag hij zijn: de onderkant blijft in beeld
	var past := _pas(groot, 13, links, ruimte)
	_verder.visible = _verder.text != ""
	if _verder.visible and _ballon.visible:                       # de knop ligt nooit op de woorden: de letters iets kleiner, en anders komt de knop pas als hij uitgepraat is
		var boven := _pas(groot, 15, links, ruimte - 39.0)
		if boven[2]: past = boven
		else: _verder.visible = false
	var fs: int = past[0]
	var regels: Array = past[1]
	_tekst.add_theme_font_size_override("font_size", fs)
	_tekst.custom_minimum_size = Vector2(size.x - links - 38.0, minf(52.0, ruimte - 26.0))
	_tekst.text = "\n".join(PackedStringArray(regels))           # zelf afbreken: een Label weet zijn hoogte pas een beeld later
	_ballon.reset_size()
	if _krant != null:
		var h := size.y - Hoofd.randen[3] - 18.0
		_krant.size = Vector2(h / 1.16, h)
		_krant.position = Vector2(14, 10)
	_verder.reset_size()
	_verder.size = Vector2(maxf(_verder.size.x, 130.0), 46.0)
	_verder.position = Vector2(size.x - 12.0 - _verder.size.x, size.y - Hoofd.randen[3] - 51.0)

## De zin in regels, zo groot als past: [lettergrootte, regels, past het?]
func _pas(fs: int, klein: int, links: float, hoog: float) -> Array:
	var regels: Array = Voorpagina.breek(_zin, Stijl.LEES, fs, size.x - links - 42.0)
	while fs > klein and regels.size() * Stijl.LEES.get_height(fs) + 26.0 > hoog:
		fs -= 1
		regels = Voorpagina.breek(_zin, Stijl.LEES, fs, size.x - links - 42.0)
	return [fs, regels, regels.size() * Stijl.LEES.get_height(fs) + 26.0 <= hoog]

func zeg(wie: String, gevoel: String, tekst: String) -> void:
	hoofd.visible = PratendPortret.portret(wie) != ""
	hoofd.zet(wie, gevoel)
	_zin = tekst
	_ballon.visible = true
	if _krant != null: _krant.visible = false
	_leg_ballon()
	queue_redraw()

## Jouw krant ligt in de balk zolang er niemand praat: zo zie je steeds waar het door komt.
func leg_krant(krant: Dictionary) -> void:
	_krant = Voorpagina.van(krant)
	_krant.visible = not _ballon.visible
	add_child(_krant)
	move_child(_krant, 0)
	_leg_ballon()

func _gui_input(e: InputEvent) -> void: if Scherm.is_tik(e): getikt.emit("leeg")

## Wat je nu kunt doen, in gewone woorden, zolang er niemand praat.
var _doe := ""
func opdracht(tekst: String) -> void:
	_doe = tekst
	queue_redraw()

func stil() -> void:
	_ballon.hide()
	hoofd.hide()
	_verder.visible = _verder.text != ""
	if _krant != null: _krant.visible = true
	queue_redraw()

func verder(tekst: String) -> void:
	_verder.text = tekst
	_leg_ballon()
	if tekst == "" or Hoofd.rust: return
	_verder.pivot_offset = _verder.size * 0.5
	var t := _verder.create_tween()
	t.tween_property(_verder, "scale", Vector2(1.08, 1.08), 0.12)
	t.tween_property(_verder, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Stijl.HOUT if not nacht else Stijl.NACHT)
	draw_rect(Rect2(0, 0, size.x, PixelVak.PX * 2.0), Color("2a1f2b"))
	draw_rect(Rect2(0, PixelVak.PX * 2.0, size.x, PixelVak.PX), Color("7a5648") if not nacht else Color("3a4470"))
	for i in range(1, int(size.y / 36.0) + 1): draw_rect(Rect2(0, i * 36.0, size.x, PixelVak.PX), Color(0, 0, 0, 0.16))
	if _doe != "" and not _ballon.visible:
		var b := Stijl.LEES.get_string_size(_doe, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		draw_string(Stijl.LEES, Vector2((size.x - b) * 0.5, minf(64.0, size.y * 0.45)), _doe, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("f6dd92"))
	if _ballon.visible and hoofd.visible:                        # het puntje van de ballon, naar wie er praat
		var q := _ballon.position + Vector2(0, minf(_ballon.size.y - 20.0, hoofd.position.y + 46.0 - _ballon.position.y))
		draw_colored_polygon(PackedVector2Array([q + Vector2(4, -10), q + Vector2(-13, 2), q + Vector2(4, 12)]), Stijl.RAND)
		draw_colored_polygon(PackedVector2Array([q + Vector2(5, -6), q + Vector2(-8, 2), q + Vector2(5, 8)]), Stijl.PAPIER)

func _teken_terug() -> void:
	var c := _terug.size * 0.5
	_terug.draw_polyline(PackedVector2Array([c + Vector2(10, -9), c + Vector2(10, 5), c + Vector2(-9, 5)]), Stijl.RAND, 4.0)
	_terug.draw_polyline(PackedVector2Array([c + Vector2(-2, -3), c + Vector2(-10, 5), c + Vector2(-2, 13)]), Stijl.RAND, 4.0)
