# SPDX-License-Identifier: GPL-3.0-or-later
class_name EnzoZegt
extends Control
## Enzo hangt in een hoek van een blad, en zegt er iets bij.    var e := EnzoZegt.new(); add_child(e); e.leg(punt_waar_hij_hangt, ruimte_voor_de_ballon); await e.zeg("en_toch")
var _enzo: Node2D
var _ballon := PanelContainer.new()
var _tekst := Label.new()
var _ruimte := Rect2()
var _beurt := 0
var zegt := ""                          ## wat hij nu zegt (voor de proef)
var _verder := false
var alleen_even := false:                ## dan hangt hij er alleen zolang hij praat, en staat hij niemand in de weg
	set(v):
		alleen_even = v
		_enzo.visible = not v or zegt != ""

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 60
	_enzo = preload("res://schermen/krant/krant.gd").Hanger.new()
	add_child(_enzo)
	_tekst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tekst.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_ballon.add_child(_tekst)
	_ballon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ballon.hide()
	add_child(_ballon)

func leg(hangt: Vector2, ruimte: Rect2) -> void:
	_enzo.position = hangt
	_ruimte = ruimte
	_zet()

func _zet() -> void:
	_ballon.reset_size()
	_ballon.position = Vector2(maxf(_ruimte.position.x, _ruimte.end.x - _ballon.size.x), _ruimte.position.y)

## Zegt het, en wacht tot hij uitgepraat is (of tot verder()).
func zeg(id: String) -> void:
	_beurt += 1
	var b := _beurt
	var fs := 18
	var regels: Array = Voorpagina.breek(Zinnen.tekst(id), Stijl.LEES, fs, _ruimte.size.x - 34.0)
	while fs > 13 and regels.size() * fs * 1.32 + 22.0 > _ruimte.size.y:
		fs -= 1
		regels = Voorpagina.breek(Zinnen.tekst(id), Stijl.LEES, fs, _ruimte.size.x - 34.0)
	_tekst.add_theme_font_size_override("font_size", fs)
	_tekst.text = "\n".join(PackedStringArray(regels))
	_ballon.show()
	_zet()
	zegt = id
	_verder = false
	_enzo.praat = true
	_enzo.show()
	var er := Geluid.stem("nl/" + id)
	if Hoofd.rust:
		_stil()
		return
	var klaar := [not er]
	var af := func(uit: String) -> void: if uit == "nl/" + id: klaar[0] = true
	if er: Geluid.stem_klaar.connect(af)
	var s := 0.0
	var lang := 0.4 if Hoofd.vlug else 1.0 + 0.06 * _tekst.text.length()
	while is_inside_tree() and b == _beurt and not _verder and (s < lang or not klaar[0] and s < 12.0):
		await get_tree().process_frame
		s += get_process_delta_time()
		if s > lang * 0.8: _enzo.praat = false
	if er and Geluid.stem_klaar.is_connected(af): Geluid.stem_klaar.disconnect(af)
	if is_inside_tree() and b == _beurt: _stil()

func verder() -> void: _verder = true
func _stil() -> void:
	zegt = ""
	_enzo.praat = false
	_enzo.visible = not alleen_even
	_ballon.hide()
func schrik() -> void: _enzo.even("luistert", 1.2)
