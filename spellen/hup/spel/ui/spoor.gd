# SPDX-License-Identifier: GPL-3.0-or-later
class_name Spoor
extends Node2D
## Het zilveren spoor achter Krul, over een vast pad in kunstpixels. `ver` = hoe ver hij al is. Het glimt, en het blijft liggen: zo ziet een kind hoe ver ze al gekomen zijn.
var pad := PackedVector2Array()
var ver := 0.0:
	set(w):
		ver = w
		_lijn.queue_redraw()
var _lijn := Node2D.new()               ## het spoor zelf: dat hoeft alleen opnieuw als Krul verder kruipt. Elk beeld opnieuw komen alleen de glinsteringen
var _t := 0.0

func _init() -> void:
	_lijn.draw.connect(_teken_lijn)
	add_child(_lijn)

func lang() -> float:
	var s := 0.0
	for i in pad.size() - 1: s += pad[i].distance_to(pad[i + 1])
	return s

func plek(af: float) -> Vector2:
	af = clampf(af, 0.0, lang())
	for i in pad.size() - 1:
		var s := pad[i].distance_to(pad[i + 1])
		if af <= s: return pad[i].lerp(pad[i + 1], af / maxf(s, 0.01))
		af -= s
	return pad[-1] if not pad.is_empty() else Vector2.ZERO

func _process(dt: float) -> void:
	_t += dt
	queue_redraw()

func _teken_lijn() -> void:
	if pad.size() < 2 or ver < 1.0: return
	var l := range(int(ver)).map(func(i: int) -> Vector2: return plek(i).round())
	for p: Vector2 in l: _lijn.draw_rect(Rect2(p - Vector2(2, 1), Vector2(4, 3)), Color(0.55, 0.63, 0.78, 0.55))
	for p: Vector2 in l: _lijn.draw_rect(Rect2(p - Vector2(1, 1), Vector2(3, 2)), Color(0.88, 0.94, 1.0, 0.95))

func _draw() -> void:
	if pad.size() < 2 or ver < 1.0: return
	for i in range(3, int(ver), 9):
		var g := fposmod(_t * 0.7 - i * 0.031, 1.6)
		if g < 0.35:
			var p := plek(i).round()
			var s := 2.0 if g > 0.1 and g < 0.25 else 1.0
			draw_rect(Rect2(p - Vector2(s, 0), Vector2(s * 2.0 + 1.0, 1)), Color.WHITE)
			draw_rect(Rect2(p - Vector2(0, s), Vector2(1, s * 2.0 + 1.0)), Color.WHITE)
