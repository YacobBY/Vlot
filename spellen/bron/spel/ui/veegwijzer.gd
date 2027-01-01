# SPDX-License-Identifier: GPL-3.0-or-later
class_name VeegWijzer
extends Control
## Doet voor hoe je met je vinger leest: een vingertop glijdt twee keer van links naar rechts onder het woord of de zin langs. Een kind dat "veeg met je vinger" hoort, ziet zo wat dat is.
var vak := Rect2()
var _t := 0.0
static func op(ouder: Control, vak_: Rect2) -> void:
	if Hoofd.rust: return
	var w := VeegWijzer.new()
	w.vak = vak_
	w.mouse_filter = Control.MOUSE_FILTER_IGNORE
	w.z_index = 40
	ouder.add_child(w)
	w.global_position = Vector2.ZERO
func _process(delta: float) -> void:
	_t += delta
	if _t > 3.6: queue_free()
	queue_redraw()
func _draw() -> void:
	var g := fmod(_t, 1.8) / 1.5
	if g > 1.0: return
	var p := Vector2(lerpf(vak.position.x + 8.0, vak.end.x - 8.0, g * g * (3.0 - 2.0 * g)), vak.position.y + vak.size.y * 0.8)
	draw_line(Vector2(vak.position.x + 8.0, p.y), p, Color(Stijl.GELEZEN, 0.35), 7.0)
	draw_circle(p + Vector2(2, 9), 13.0, Color("d9a07a"))
	draw_circle(p + Vector2(2, 9), 11.0, Color("f7cfae"))
	draw_rect(Rect2(p + Vector2(-9, 9), Vector2(22, 26)), Color("f7cfae"))
	draw_arc(p + Vector2(2, 6), 6.0, -2.6, -0.5, 8, Color("d9a07a"), 2.0)
