# SPDX-License-Identifier: GPL-3.0-or-later
class_name Roestgat
extends Control
## Een emmer over je ogen: alles is donker, op een rond gaatje na, daar zit een roestplek in. Het gaatje gaat mee naar waar je tikt.
const DONKER := Color("1e1b29")
var naar := Vector2(180, 300)           ## waar je naartoe kijkt, op het scherm
var maat := 190.0                       ## zo breed is het plaatje met het gat op het scherm
var _nu := Vector2(180, 300)
var _a := 0.0
var _t := 0.0

func _init() -> void:
	name = "roestgat"
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(delta: float) -> void:
	_t += delta
	_a = move_toward(_a, 1.0, delta * 3.0) if not Hoofd.rust else 1.0
	_nu = _nu.lerp(naar + Vector2(sin(_t * 1.3) * 6.0, cos(_t * 1.1) * 4.0), 1.0 - exp(-5.0 * delta))
	queue_redraw()

func _draw() -> void: teken(self, Rect2(_nu - Vector2(maat, maat) * 0.5, Vector2(maat, maat)), size, _a)

## Het gat in `r`, en de rest van het vlak dicht.
static func teken(doek: CanvasItem, r: Rect2, alles: Vector2, a := 1.0) -> void:
	var q := Platen.plaat("spul", "k_roestgat")
	doek.draw_texture_rect(q.tex, r, false, Color(1, 1, 1, a))
	var k := Color(DONKER, a)
	var in_ := r.grow(-1.0)
	doek.draw_rect(Rect2(0, 0, alles.x, maxf(0.0, in_.position.y)), k)
	doek.draw_rect(Rect2(0, in_.end.y, alles.x, maxf(0.0, alles.y - in_.end.y)), k)
	doek.draw_rect(Rect2(0, in_.position.y, maxf(0.0, in_.position.x), in_.size.y), k)
	doek.draw_rect(Rect2(in_.end.x, in_.position.y, maxf(0.0, alles.x - in_.end.x), in_.size.y), k)
