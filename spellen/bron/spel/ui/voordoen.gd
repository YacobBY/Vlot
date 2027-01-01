# SPDX-License-Identifier: GPL-3.0-or-later
class_name Voordoen
extends Control
## Een hand doet voor wat je kunt doen: tikken, vegen of slepen. Enzo maakt zijn zinnen niet af; dit laat zien wat hij bedoelt. Gaat vanzelf weg, en meteen als het kind zelf iets doet.
##   Voordoen.op(ouder, van, naar)         van en naar op het doek van `ouder`; zonder `naar` een tik
const HAND := preload("res://beeld/krant/spul_hand.png")
const DUUR := 1.9
var van := Vector2.ZERO
var naar := Vector2.ZERO
var keer := 3
var _t := 0.0
static func op(ouder: Control, van_: Vector2, naar_ := Vector2.INF, keer_ := 3) -> Voordoen:
	for k: Node in ouder.get_children(): if k is Voordoen: k.queue_free()
	if Hoofd.rust: return null
	var v := Voordoen.new()
	v.van = van_
	v.naar = van_ if naar_ == Vector2.INF else naar_
	v.keer = keer_
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	v.z_index = 60
	ouder.add_child(v)
	return v
func _process(delta: float) -> void:
	_t += delta
	if _t > DUUR * keer: queue_free()
	queue_redraw()
func _draw() -> void:
	var g := fmod(_t, DUUR) / DUUR
	var tik := van.distance_to(naar) < 4.0
	var w := clampf((g - 0.22) / 0.5, 0.0, 1.0)
	var p := van.lerp(naar, w * w * (3.0 - 2.0 * w))
	var a := clampf(g / 0.12, 0.0, 1.0) * clampf((1.0 - g) / 0.14, 0.0, 1.0)
	var neer := g > 0.18 and g < (0.4 if tik else 0.78)
	if neer:                                                     # waar hij drukt: een ring, en bij slepen een spoor
		if not tik: draw_line(van, p, Color(0.77, 0.21, 0.18, 0.55 * a), 6.0)
		draw_arc(p, 15.0 + (g * 30.0 if tik else 0.0), 0.0, TAU, 28, Color(0.77, 0.21, 0.18, 0.9 * a), 3.0)
	var m := 1.75
	var los := Vector2(10, 12) if not neer else Vector2.ZERO
	draw_texture_rect(HAND, Rect2(p + los - Vector2(8.0, 2.0) * m, HAND.get_size() * m), false, Color(1, 1, 1, a))
