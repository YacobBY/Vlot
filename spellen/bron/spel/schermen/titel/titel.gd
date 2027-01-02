# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het beginscherm: de redactie bij avond. Aan een lijn langs de muur hangen de kranten die je maakte (tik erop en je ziet hem groot), Enzo hangt ertussen. Een knop voor het volgende hoofdstuk, een rijtje voor elk
## hoofdstuk dat er al is, zomaar een krant maken, en de spelletjes als die er zijn.
const LIJN_Y := 0.16
var _muur := Sprite2D.new()
var _dingen: Array[Sprite2D] = []
var _toneel := Node2D.new()
var _lijn := Control.new()
var _enzo: Node2D
var _speel := Button.new()
const VERHAAL := ["Het beest in de gracht", "Twaalf uur op de brug", "Dit heb ik niet geschreven"]
var _rijen: Array[HBoxContainer] = []    ## een per verhaal
var _namen: Array[Label] = []
var _los := Button.new()
var _spel := Button.new()
var _ouder := Button.new()
var _kranten: Array[Voorpagina] = []
var _t := 0.0
var _groot: Voorpagina
var _doek := ColorRect.new()

func begin(_g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	Geluid.sfeer("binnen")
	_toneel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_toneel)
	_zet_plek()
	_lijn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lijn.draw.connect(_teken_lijn)
	add_child(_lijn)
	_lijn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var alle: Array = Staat.gegevens["kranten"]
	for i in alle.size():                                        # de nieuwste vooraan; schuif met je vinger langs de lijn voor de oudere
		var v := Voorpagina.van(alle[alle.size() - 1 - i])
		_lijn.add_child(v)
		_kranten.append(v)
	_maak_knop(_speel, "speel", "", 27, "Button")
	_speel.pressed.connect(func() -> void: Hoofd.nu.speel(_waar()))
	for i in VERHAAL.size():
		var rij := HBoxContainer.new()
		rij.add_theme_constant_override("separation", 7)
		rij.alignment = BoxContainer.ALIGNMENT_CENTER
		_rijen.append(rij)
		add_child(rij)
		var l := Label.new()
		l.text = VERHAAL[i]
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_theme_font_override("font", Papier.KOP)
		l.add_theme_font_size_override("font_size", 17)
		l.add_theme_color_override("font_color", Color("fbf0d4"))
		l.add_theme_color_override("font_outline_color", Color("241a26"))
		l.add_theme_constant_override("outline_size", 8)
		_namen.append(l)
		add_child(l)
	for nr in range(1, Hoofd.LAATSTE + 1):
		var b := Button.new()
		b.name = "hoofdstuk%d" % nr
		b.text = str(nr)
		b.focus_mode = Control.FOCUS_NONE
		b.theme_type_variation = "Gekozen" if Staat.is_uit(nr) else "Zacht"
		b.custom_minimum_size = Vector2(48, 40)
		b.disabled = not Hoofd.is_er(nr)
		b.pressed.connect(func() -> void: Hoofd.nu.speel(nr))
		_rijen[(nr - 1) / 5].add_child(b)
	_maak_knop(_los, "los", "zomaar een krant", 18, "Zacht")
	_los.pressed.connect(func() -> void: Hoofd.nu.speel(0))
	_maak_knop(_spel, "spelletjes", "spelletjes", 18, "Zacht")
	_spel.visible = ResourceLoader.exists("res://schermen/spelletjes/spelletjes.gd")
	_spel.pressed.connect(func() -> void: Hoofd.nu.ga("spelletjes"))
	_maak_knop(_ouder, "ouder", "Voor grote mensen", 14, "Zacht")
	_ouder.pressed.connect(func() -> void: Hoofd.nu.vraag("ouder"))
	_doek.color = Color(0.08, 0.06, 0.14, 0.72)
	_doek.visible = false
	_doek.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_doek)
	_doek.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(_leg)
	Hoofd.nu.randen_veranderd.connect(_leg)
	_leg()

func _maak_knop(b: Button, naam: String, tekst: String, maat: int, soort: String) -> void:
	b.name = naam
	b.text = tekst
	b.focus_mode = Control.FOCUS_NONE
	b.theme_type_variation = soort
	b.add_theme_font_size_override("font_size", maat)
	add_child(b)

func _waar() -> int:
	var bezig := int(Staat.gegevens["deel_van"])                    # het hoofdstuk waar het kind middenin zat, ook als het dat zelf uit het rijtje koos
	if bezig >= 1 and Hoofd.is_er(bezig): return bezig
	for nr in range(1, Hoofd.LAATSTE + 1): if Hoofd.is_er(nr) and not Staat.is_uit(nr): return nr
	return 1

## De redactie, zoals het spel hem ook laat zien: met de lamp aan, en de pers die stilstaat.
func _zet_plek() -> void:
	var p := Platen.plek("redactie")
	_muur.texture = Platen.beeld("redactie", "avond")
	_muur.centered = false
	_toneel.add_child(_muur)
	var dingen: Array = p["dingen"].duplicate()
	dingen.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["x"] + a["z"] + a.get("d", 0) < b["x"] + b["z"] + b.get("d", 0))
	for d: Dictionary in dingen:
		if d["id"] in ["straal", "hang", "prikbord"]: continue
		var n: String = {"lamp": "lamp#aan", "raam": "raam#nacht"}.get(d["id"], d["plaat"])
		if d["id"] == "prikbord" and Staat.is_uit(2): n = "prikbord#vol"
		if Platen.heeft_ding("redactie", n + "@avond"): n += "@avond"
		if not Platen.heeft_ding("redactie", n): continue
		var q := Platen.ding("redactie", n)
		var s := Sprite2D.new()
		s.texture = q.tex
		s.centered = false
		s.offset = q.schuif
		s.position = Platen.op_plek(p, d["x"], d["z"], d["y"])
		_toneel.add_child(s)
		_dingen.append(s)
	_enzo = preload("res://schermen/krant/krant.gd").Hanger.new()
	_enzo.scale = Vector2(1, 1) / PixelVak.PX
	_enzo.position = Vector2(182, 160)
	_toneel.add_child(_enzo)

func _leg() -> void:
	var v := veilig()
	var f := maxf(size.x / 270.0, size.y / 420.0)
	_toneel.scale = Vector2(f, f)
	_toneel.position = Vector2((size.x - 270.0 * f) * 0.5, maxf(0.0, size.y * 0.5 - 200.0 * f) - 4.0)
	var b := minf(size.x - 48.0, 340.0)
	var onder := v.end.y - 12.0
	_ouder.reset_size()
	_ouder.position = Vector2((size.x - _ouder.size.x) * 0.5, onder - 40.0)
	var y := _ouder.position.y - 62.0
	if _spel.visible:
		_los.size = Vector2(b * 0.56, 50)
		_spel.size = Vector2(b * 0.42, 50)
		_los.position = Vector2((size.x - b) * 0.5, y)
		_spel.position = Vector2((size.x + b) * 0.5 - _spel.size.x, y)
	else:
		_los.size = Vector2(b, 50)
		_los.position = Vector2((size.x - b) * 0.5, y)
	var ry := y - 48.0
	for i in range(_rijen.size() - 1, -1, -1):
		_rijen[i].reset_size()
		_rijen[i].position = Vector2((size.x - _rijen[i].size.x) * 0.5, ry)
		_namen[i].reset_size()
		_namen[i].position = Vector2((size.x - _namen[i].size.x) * 0.5, ry - 25.0)
		ry -= 68.0
	_speel.text = "begin" if Staat.gegevens["uit"].is_empty() and int(Staat.gegevens["deel_van"]) == 0 else "verder"
	_speel.size = Vector2(b, 54)
	_speel.position = Vector2((size.x - b) * 0.5, ry - 14.0)
	_leg_lijn()
	_lijn.queue_redraw()

func _lijn_op(x: float) -> float: return veilig().position.y + size.y * LIJN_Y + sin(x / size.x * PI) * 20.0

var _schuif := 0.0
var _sleept := Vector2.INF
var _ver := 0.0
func _leg_lijn() -> void:
	var n := _kranten.size()
	if n == 0: return
	var past := clampi(n, 2, 3 if size.x < 470.0 else 4)
	var stap := (size.x - 12.0) / past
	var b := minf(stap - 12.0, 160.0)
	_schuif = clampf(_schuif, 0.0, maxf(0.0, (n - past) * stap))
	for i in n:
		var v := _kranten[i]
		v.size = Vector2(b, b * 1.2)
		v.pivot_offset = Vector2(b * 0.5, 0)
		var x: float = 6.0 + stap * (i + 0.5) - _schuif if n > 1 else size.x * 0.5
		v.position = Vector2(x - b * 0.5, _lijn_op(x) + 4.0)
		v.visible = x > -b and x < size.x + b

func _teken_lijn() -> void:
	var p := PackedVector2Array()
	for i in 25: p.append(Vector2(size.x * i / 24.0, _lijn_op(size.x * i / 24.0)))
	_lijn.draw_polyline(p, Color("241a26"), 3.5)
	_lijn.draw_polyline(p, Color("d9b98a"), 1.6)
	var fs := int(minf(size.x * 0.19, 96.0))
	var t := "Bron"
	var b := Papier.KOP.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var y := veilig().position.y + fs * 0.86 + 2.0
	_lijn.draw_string_outline(Papier.KOP, Vector2((size.x - b) * 0.5, y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 12, Color("241a26"))
	_lijn.draw_string(Papier.KOP, Vector2((size.x - b) * 0.5, y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("fbf0d4"))
	for v in _kranten.filter(func(q: Voorpagina) -> bool: return q.visible):      # knijpers
		for dx: float in [0.24, 0.76]:
			var x: float = v.position.x + v.size.x * dx
			_lijn.draw_rect(Rect2(x - 3.5, _lijn_op(x) - 7.0, 7, 16), Color("241a26"))
			_lijn.draw_rect(Rect2(x - 2.2, _lijn_op(x) - 5.7, 4.4, 13.4), Color("c98f52"))

func _process(delta: float) -> void:
	_t += delta
	for i in _kranten.size(): if _kranten[i] != _groot: _kranten[i].rotation = sin(_t * 0.9 + i * 1.3) * 0.022

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	if (e is InputEventScreenDrag and e.index == 0 or e is InputEventMouseMotion) and _sleept != Vector2.INF and _groot == null:
		_schuif += _sleept.x - e.position.x
		_ver += absf(_sleept.x - e.position.x)
		_sleept = e.position
		_leg_lijn()
		_lijn.queue_redraw()
		return
	if not (e is InputEventScreenTouch and e.index == 0 or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT): return
	if e.pressed and _groot == null:
		_sleept = e.position
		_ver = 0.0
		return
	if not e.pressed:
		_sleept = Vector2.INF
		if _ver > 10.0 or _groot != null: return
	_tik(e)

func _tik(e: InputEvent) -> void:
	var enzo := Rect2(_toneel.position + (_enzo.position + Vector2(-26, 0)) * _toneel.scale, Vector2(52, 62) * _toneel.scale)
	if _groot == null and enzo.has_point(e.position):
		_enzo.even(["juich", "luistert", "schrik"][int(_t) % 3], 1.1)
		Geluid.speel("vleugels", -4.0)
		return
	if _groot != null:
		_groot.queue_free()
		_groot = null
		_doek.visible = false
		Geluid.speel("papier", -6.0)
		return
	for v in _kranten: if Rect2(v.position, v.size).grow(4.0).has_point(e.position):
		_groot = Voorpagina.van(v.krant)
		var b := minf(size.x - 28.0, 460.0)
		_groot.size = Vector2(b, b * 1.2)
		_groot.position = Vector2((size.x - b) * 0.5, maxf(20.0, (size.y - b * 1.2) * 0.42))
		_doek.visible = true
		add_child(_groot)
		Geluid.speel("papier", -4.0)
		if Hoofd.rust: return
		_groot.pivot_offset = _groot.size * 0.5
		_groot.scale = Vector2(0.3, 0.3)
		_groot.create_tween().tween_property(_groot, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		return

func stand() -> Dictionary: return {"kranten": _kranten.size()}
func vlakken() -> Dictionary:
	var uit := {}
	for i in _kranten.size(): uit["krant:%d" % i] = Rect2(_kranten[i].position, _kranten[i].size)
	return uit
