# SPDX-License-Identifier: GPL-3.0-or-later
class_name Zingspoor
extends Control
## Kruls zilveren spoor op het weggetje, in de nacht: ga er met je vinger overheen en het zingt, als een natte vinger over een glas, steeds hoger. Op drie plekken hoor je iets terug van vandaag.
const PAD := [Vector2(50, 293), Vector2(72, 306), Vector2(94, 304), Vector2(112, 298), Vector2(123, 284), Vector2(119, 265), Vector2(110, 249), Vector2(128, 230), Vector2(152, 212), Vector2(178, 199), Vector2(203, 190),
	Vector2(214, 178), Vector2(198, 167), Vector2(166, 158), Vector2(142, 149), Vector2(142, 138), Vector2(166, 129), Vector2(190, 120), Vector2(202, 110)]
const TONEN := [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24]      ## een rij waarin alles bij elkaar past
const TERUG := {4: "miauw", 10: "ting", 7: "plonsje"}        ## bij de lus de poes, bij de kring de pan, bij het water: blub
var wereld: Scherm
var ver := 0.0                          ## het deel van het spoor dat al zong
var stil := 0.0
var _zong := {}
var _laatst := -1
var _toen := 0.0
var _t := 0.0
var _glans: Array = []                   ## [plek, s geleden]
var _hand := Vector2.INF

func _init() -> void:
	name = "zingspoor"
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _has_point(p: Vector2) -> bool: return _dichtst(wereld.van_scherm(p)) >= 0 if is_instance_valid(wereld) else false

func _dichtst(px: Vector2) -> int:
	var beste := -1
	var af := 17.0
	for i in PAD.size():
		var d: float = px.distance_to(PAD[i])
		if d < af:
			af = d
			beste = i
	return beste

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch and e.pressed or e is InputEventScreenDrag or e is InputEventMouseButton and e.pressed or e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT: zing(wereld.van_scherm(e.position))

func zing(px: Vector2) -> void:
	var i := _dichtst(px)
	if i < 0: return
	stil = 0.0
	if i == _laatst or _t - _toen < 0.05: return
	_laatst = i
	_toen = _t
	_zong[i] = true
	ver = float(_zong.size()) / PAD.size()
	Geluid.toon("glas", TONEN[clampi(roundi(i * (TONEN.size() - 1.0) / (PAD.size() - 1.0)), 0, TONEN.size() - 1)] - 5, -2.0)
	if TERUG.has(i): Geluid.speel(TERUG[i], -9.0)
	for k in 5: _glans.append([PAD[i] + Vector2(randf_range(-9, 9), randf_range(-7, 7)), -k * 0.05])

func _process(dt: float) -> void:
	_t += dt
	stil += dt
	for q: Array in _glans: q[1] += dt
	_glans = _glans.filter(func(q: Array) -> bool: return q[1] < 0.5)
	queue_redraw()

## Het handje gaat er zelf een eind overheen.
func doe_voor() -> void:
	if Hoofd.rust: return
	var t := create_tween()
	t.tween_method(func(g: float) -> void:
		var x := g * 9.0
		var i := int(x)
		_hand = (PAD[i] as Vector2).lerp(PAD[mini(i + 1, PAD.size() - 1)], x - i)
		zing(_hand), 0.0, 0.999, 2.4)
	t.tween_interval(0.3)
	await t.finished
	_hand = Vector2.INF

func _draw() -> void:
	if not is_instance_valid(wereld): return
	var k: float = wereld.maat()
	for q: Array in _glans:
		if q[1] < 0.0: continue
		var s := roundf(3.0 * sin(q[1] / 0.5 * PI))
		var p: Vector2 = wereld.op_scherm((q[0] as Vector2).round())
		draw_rect(Rect2(p - Vector2(s, 0) * k, Vector2(s * 2.0 + 1.0, 1) * k), Color.WHITE)
		draw_rect(Rect2(p - Vector2(0, s) * k, Vector2(1, s * 2.0 + 1.0) * k), Color.WHITE)
	if _hand != Vector2.INF: draw_texture_rect(Harmonica.hand(), Rect2(wereld.op_scherm(_hand.round()) - Vector2(7, 2) * k, Harmonica.hand().get_size() * k), false)
