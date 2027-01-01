# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het beginscherm: Praatum bij ochtendlicht, met de naam van het spel op stukjes papier, Haak ervoor, en een stapel dossiers: een per zaak. Zaak 1 heeft een tabje per hoofdstukje.
const ZAKEN := [["Zaak 1", "Iedereen heeft het gedaan"], ["Zaak 2", "Zet hem nooit uit"], ["Zaak 3", "Gisteren is er niets gebeurd"]]
const HOOFDSTUKKEN: Array[String] = ["De bekentenissen", "Geit", "Bever", "Luiaard en de dichter", "De klok"]
const SPELLETJES := "res://schermen/spelletjes/spelletjes.gd"
var _doek := Doek.new()
var _haak: Node2D
var _naam := Control.new()
var _mappen: Array[Control] = []
var _tabs: Array[Button] = []
var _spelletjes := Button.new()
var _ouder := Button.new()
var _t := 0.0
var _bezig := false

func begin(_g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	Geluid.sfeer("water")
	Staat.plek = "praatplein"
	var fond := ColorRect.new()
	fond.color = Praat.NACHT
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fond)
	_doek.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_doek)
	_doek.echt.zet("praatplein")
	for d: String in ["zeil", "wijzers", "kaartjes"]: _doek.echt.toon(d, false)
	_doek.echt.zet_klok(8, 40.0, Versie.KLOK, Versie.KLOK_LAAG)
	_haak = Toneel.Dier.maak(_doek.echt.plek, "haak", "ekster", Vector2(104, 41), 3)
	_doek.echt.add_child(_haak)
	_haak.position = Vector2(238, 205)
	_haak.z_index = 3000
	_naam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_naam.draw.connect(_teken_naam)
	add_child(_naam)
	for i in ZAKEN.size():
		var m := Control.new()
		m.name = "zaak%d" % (i + 1)
		m.mouse_filter = Control.MOUSE_FILTER_STOP
		m.draw.connect(_teken_map.bind(m, i))
		if i == 0:
			m.add_to_group("tikbaar")
			m.gui_input.connect(func(e: InputEvent) -> void: if is_tik(e): _begin_met(_waar()))
		else: m.gui_input.connect(func(e: InputEvent) -> void: if is_tik(e): _nog_dicht(m, i))
		_mappen.append(m)
	for i in [2, 1, 0]: add_child(_mappen[i])
	for nr in range(1, Hoofd.LAATSTE + 1):
		var b := Button.new()
		b.name = "hoofdstuk%d" % nr
		b.text = str(nr)
		b.theme_type_variation = "Gekozen" if nr == _waar() else "Zacht"
		b.disabled = not Hoofd.is_er(nr)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func() -> void: _begin_met(nr))
		_mappen[0].add_child(b)
		_tabs.append(b)
	_spelletjes.name = "spelletjes"
	_spelletjes.text = "Spelletjes"
	_spelletjes.focus_mode = Control.FOCUS_NONE
	_spelletjes.visible = ResourceLoader.exists(SPELLETJES)
	_spelletjes.pressed.connect(func() -> void:
		Geluid.speel("kies")
		Hoofd.nu.ga("spelletjes"))
	add_child(_spelletjes)
	_ouder.name = "ouder"
	_ouder.text = "Voor grote mensen"
	_ouder.theme_type_variation = "Zacht"
	_ouder.add_theme_font_size_override("font_size", 14)
	_ouder.focus_mode = Control.FOCUS_NONE
	_ouder.pressed.connect(func() -> void: Hoofd.nu.vraag("ouder"))
	add_child(_ouder)
	resized.connect(_leg)
	Hoofd.nu.randen_veranderd.connect(_leg)
	_leg()

## Deze zaak is er nog niet: de map schudt even, en op het oor staat waarom.
var _dicht := -1
func _nog_dicht(m: Control, i: int) -> void:
	if _dicht >= 0: return
	_dicht = i
	Geluid.speel("rekt", -10.0)
	m.queue_redraw()
	var x := m.position.x
	var t := create_tween()
	for n in 6: t.tween_property(m, "position:x", x + (4.0 if n % 2 else -4.0) * (1.0 - n / 7.0), 0.05)
	t.tween_property(m, "position:x", x, 0.05)
	t.tween_interval(1.2)
	await t.finished
	_dicht = -1
	m.queue_redraw()

func _waar() -> int:
	for nr in range(1, Hoofd.LAATSTE + 1): if Hoofd.is_er(nr) and not Staat.is_uit(nr): return nr
	return 1

func _leg() -> void:
	var v := veilig()
	var s := size.x / 270.0
	var hoog := minf(size.y, 480.0 * s)
	_doek.leg(Rect2(0, 0, size.x, hoog), s, minf(480.0, ceilf(hoog / s)))
	var b := minf(v.size.x - 28.0, 430.0)
	var x := (size.x - b) * 0.5
	var onder := v.end.y - 52.0
	_ouder.reset_size()
	_ouder.position = Vector2((size.x - _ouder.size.x) * 0.5, v.end.y - 44.0)
	if _spelletjes.visible:
		_spelletjes.size = Vector2(minf(b, 220.0), 50)
		_spelletjes.position = Vector2((size.x - _spelletjes.size.x) * 0.5, onder - 56.0)
		onder -= 62.0
	var h := 142.0
	_mappen[0].size = Vector2(b, h)
	_mappen[0].position = Vector2(x, onder - h - 4.0)
	for i in [1, 2]:
		_mappen[i].size = Vector2(b - 18.0 * i, 90.0)
		_mappen[i].position = Vector2(x + 9.0 * i, _mappen[0].position.y - 31.0 * i)
	var bt := (b - 28.0 - 4.0 * 6.0) / 5.0
	for i in _tabs.size():
		_tabs[i].position = Vector2(14.0 + i * (bt + 6.0), h - 62.0)
		_tabs[i].size = Vector2(bt, 48)
	_naam.position = Vector2(0, v.position.y + 16.0)
	_naam.size = Vector2(size.x, 92.0)
	for c: Control in _mappen + [_naam]: c.queue_redraw()

func _process(delta: float) -> void:
	_t += delta
	_naam.queue_redraw()

## K L O P T: elke letter op zijn eigen stukje papier, een beetje scheef, en de O is een vergrootglas.
func _teken_naam() -> void:
	var f := minf(size.x / 360.0, 1.35)
	var b := 56.0 * f
	var x0 := (size.x - b * 5.0 - 8.0 * 4.0) * 0.5
	for i in 5:
		var c := Vector2(x0 + b * 0.5 + i * (b + 8.0), 46.0 * f + [0.0, 5.0, -2.0, 4.0, -3.0][i] + (sin(_t * 1.6 + i * 1.3) * 1.6 if not Hoofd.rust else 0.0))
		_naam.draw_set_transform(c, [-0.06, 0.05, 0.0, -0.05, 0.07][i])
		var r := Rect2(-b * 0.5, -b * 0.56, b, b * 1.12)
		_naam.draw_rect(Rect2(r.position + Vector2(3, 5), r.size), Color(0.1, 0.06, 0.14, 0.32))
		_naam.draw_rect(r.grow(2.0), Color("7d5c3e"))
		_naam.draw_rect(r, Color("fbefd2"))
		for n in 9: _naam.draw_rect(Rect2(r.position.x + n * b / 9.0, r.end.y - 2.0 - (n * 7 % 3), b / 9.0 + 0.5, 4.0), Color("fffaf0"))
		var m := int(50.0 * f)
		if i == 2:
			_naam.draw_arc(Vector2(-2, -4) * f, 15.5 * f, 0.0, TAU, 28, Color("3d3245"), 7.0 * f)
			_naam.draw_arc(Vector2(-2, -4) * f, 9.5 * f, 3.5, 4.9, 8, Color("bcd6dd"), 3.0 * f)
			_naam.draw_line(Vector2(9, 8) * f, Vector2(21, 21) * f, Color("3d3245"), 8.0 * f)
		else:
			var t: String = "KLOPT"[i]
			var w := Stijl.LEES_VET.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, m).x
			_naam.draw_string(Stijl.LEES_VET, Vector2(-w * 0.5, 18.0 * f), t, HORIZONTAL_ALIGNMENT_LEFT, -1, m, Color("3d3245"))
	_naam.draw_set_transform(Vector2.ZERO)

## Een dossier: een kartonnen map met een oor eraan. Wat er nog niet is, is dicht.
func _teken_map(m: Control, i: int) -> void:
	var kleur: Color = [Color("e6b566"), Color("cfa35c"), Color("b98f52")][i]
	var r := Rect2(Vector2(0, 14), m.size - Vector2(0, 14))
	var oor := Rect2(Vector2(14 + i * 62.0, 0), Vector2(86, 20))
	m.draw_rect(Rect2(r.position + Vector2(3, 5), r.size), Color(0.1, 0.05, 0.1, 0.3))
	for q: Array in [[oor.grow(2.0), Color("6b4630")], [r.grow(2.0), Color("6b4630")], [oor, kleur], [r, kleur], [Rect2(r.position, Vector2(r.size.x, 3.0)), kleur.lightened(0.35)]]: m.draw_rect(q[0], q[1])
	m.draw_rect(Rect2(oor.position + Vector2(0, 2), Vector2(oor.size.x, 20)), kleur)
	m.draw_string(Stijl.LEES_VET, oor.position + Vector2(13, 20), ZAKEN[i][0] if _dicht != i else "Komt nog", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("4a2f22"))
	if i > 0: return
	var wit := Rect2(12, 30, m.size.x - 24, 42)
	m.draw_rect(wit.grow(1.5), Color("9a7650"))
	m.draw_rect(wit, Color("fff6df"))
	m.draw_string(Stijl.LEES_VET, Vector2(22, 48), ZAKEN[0][1], HORIZONTAL_ALIGNMENT_LEFT, wit.size.x - 20, 17, Color("3d3245"))
	m.draw_string(Stijl.LEES, Vector2(22, 67), "%d. %s" % [_waar(), HOOFDSTUKKEN[_waar() - 1]], HORIZONTAL_ALIGNMENT_LEFT, wit.size.x - 20, 15, Color("7d5c3e"))

func _begin_met(nr: int) -> void:
	if _bezig: return
	_bezig = true
	Geluid.speel("blad")
	create_tween().tween_property(_mappen[0], "position:y", _mappen[0].position.y - 14.0, 0.12).set_trans(Tween.TRANS_BACK)      # de map komt omhoog: er gebeurt iets
	Hoofd.nu.speel(nr)

func stand() -> Dictionary: return {"waar": _waar()}
