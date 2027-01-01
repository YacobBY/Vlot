# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Een woordje op een tegel: tik erop, of sleep hem ergens heen.
signal getikt()
signal neer(waar: Vector2)              ## losgelaten na slepen, in de coordinaten van het scherm
signal sleept(waar: Vector2)
var tekst := ""
var kleur := Stijl.PAPIER
var maat := 18
var gekozen := false:
	set(w):
		gekozen = w
		queue_redraw()
var thuis := Vector2.ZERO
var wiebel := 0.0
var _vast := -99
var _van := Vector2.ZERO
var _weg := false
var _t := 0.0

static func maak(tekst_: String, id := "") -> Control:
	var t := (load("res://spelletjes/gedeeld/tegel.gd") as GDScript).new() as Control
	t.tekst = tekst_
	t.name = id if id != "" else "tegel_" + tekst_
	t.add_to_group("tikbaar")
	return t

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(44, 46)

func leg(r: Rect2) -> void:
	thuis = r.position
	size = r.size
	if _vast < -50: position = thuis

func _gui_input(e: InputEvent) -> void:
	if Scherm.is_tik(e) and _vast < -50:
		_vast = e.index if e is InputEventScreenTouch else -1
		_van = get_global_mouse_position() if _vast == -1 else get_global_transform() * e.position
		_weg = false
		accept_event()
		queue_redraw()

func _input(e: InputEvent) -> void:
	if _vast < -50: return
	if e is InputEventMouseMotion and _vast == -1 and e.device != InputEvent.DEVICE_ID_EMULATION or e is InputEventScreenDrag and e.index == _vast: _beweeg(e.position)
	elif e is InputEventMouseButton and _vast == -1 and not e.pressed and e.device != InputEvent.DEVICE_ID_EMULATION or e is InputEventScreenTouch and e.index == _vast and not e.pressed: _los(e.position)

func _beweeg(p: Vector2) -> void:
	if not _weg and p.distance_to(_van) < 9.0: return
	if not _weg: Geluid.speel("blad", -8.0)
	_weg = true
	z_index = 200
	global_position = p - size * Vector2(0.5, 0.9)
	sleept.emit(p)

func _los(p: Vector2) -> void:
	_vast = -99
	z_index = 0
	queue_redraw()
	if _weg:
		neer.emit(p - Vector2(0, size.y * 0.4))
		terug()
	else: getikt.emit()

func terug() -> void:
	if Hoofd.rust or not is_inside_tree():
		position = thuis
		return
	create_tween().tween_property(self, "position", thuis, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _process(delta: float) -> void:
	_t += delta
	if wiebel > 0.0:
		wiebel -= delta
		rotation = sin(_t * 16.0) * 0.05 * clampf(wiebel * 2.0, 0.0, 1.0)
		pivot_offset = size * 0.5

func _draw() -> void:
	var in_ := _vast > -50 and not _weg
	var vak := PixelVak.maak(Stijl.PAARS if gekozen else kleur, Stijl.RAND, Vector2.ZERO, 0 if in_ else 3)
	vak.draw(get_canvas_item(), Rect2(Vector2.ZERO, size))
	var m := maat
	while m > 13 and Stijl.KNOP.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, m).x > size.x - 10.0: m -= 1
	draw_string(Stijl.KNOP, Vector2(0, size.y * 0.5 + m * 0.34 + (1.0 if in_ else -1.0)), tekst, HORIZONTAL_ALIGNMENT_CENTER, size.x, m, Stijl.INKT if not gekozen else Color(Stijl.INKT, 0.55))
