# SPDX-License-Identifier: GPL-3.0-or-later
class_name Handje
extends Node2D
## Een hand die voordoet waar je kunt tikken: hij zweeft bij het ding, tikt, en er gaat een kringetje uit. Hij blijft tot het kind het zelf doet.
##   var h := Handje.bij(func() -> Vector2: return waar_het_nu_is)      doek.voor.add_child(h)
var doel := Callable()                   ## f() -> Vector2, in kunstpixels: het ding mag bewegen
var _t := 0.0
static func bij(doel_: Callable) -> Handje:
	var h := Handje.new()
	h.doel = doel_
	h.z_index = 20
	return h
func _process(delta: float) -> void:
	_t += delta
	if doel.is_valid():
		var p: Vector2 = doel.call()
		visible = p != Vector2.INF
		if visible: position = p
	queue_redraw()
func _draw() -> void:
	var fase := fmod(_t, 1.25) / 1.25
	var neer := clampf(1.0 - absf(fase - 0.45) / 0.14, 0.0, 1.0)      # hij drukt even
	if fase > 0.45:
		var g := (fase - 0.45) / 0.55
		draw_arc(Vector2.ZERO, 5.0 + 20.0 * g, 0.0, TAU, 30, Color(1.0, 0.97, 0.82, 1.0 - g), 3.0)
		draw_arc(Vector2.ZERO, 7.0 + 20.0 * g, 0.0, TAU, 30, Color(0.4, 0.26, 0.2, 0.6 * (1.0 - g)), 1.0)
	var q := Platen.plaat("gemeen", "klein/hand")
	if q == null: return
	var m := q.maat() * 2.0
	draw_texture_rect(q.tex, Rect2(Vector2(-7.0, -2.0) + Vector2(5, 9) * (1.0 - neer) + Vector2(1, 2), m), false, Color(0.1, 0.05, 0.1, 0.30))
	draw_texture_rect(q.tex, Rect2(Vector2(-7.0, -2.0) + Vector2(5, 9) * (1.0 - neer), m), false)
