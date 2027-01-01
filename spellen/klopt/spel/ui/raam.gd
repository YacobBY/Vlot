# SPDX-License-Identifier: GPL-3.0-or-later
class_name Raam
extends Control
## Midden in de nacht gaat er een licht aan, en schuift er een gordijn open: iemand met een slaapmuts kijkt naar buiten.
##   var q := Raam.maak("wolf")      zaak.boven.add_child(q)      await q.open()      await q.dicht()
var wie := ""
var _g := 0.0                            ## 0 = gordijn dicht, 1 = open
var _a := 0.0
var _t := 0.0
static func maak(wie_: String) -> Raam:
	var r := Raam.new()
	r.wie = wie_
	return r
func _ready() -> void:
	name = "raam"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
func open() -> void:
	if Hoofd.rust: _a = 1.0; _g = 1.0; return
	Geluid.speel("klik", -4.0)
	var t := create_tween()
	t.tween_property(self, "_a", 1.0, 0.25)
	t.tween_interval(0.4)
	t.tween_callback(func() -> void: Geluid.speel("schuif", -6.0))
	t.tween_property(self, "_g", 1.0, 0.6).set_trans(Tween.TRANS_SINE)
	await t.finished
func dicht() -> void:
	if Hoofd.rust: queue_free(); return
	Geluid.speel("schuif", -6.0)
	var t := create_tween()
	t.tween_property(self, "_g", 0.0, 0.5)
	t.tween_callback(func() -> void: Geluid.speel("klik", -4.0))
	t.tween_property(self, "_a", 0.0, 0.3)
	await t.finished
	queue_free()
func _process(delta: float) -> void:
	_t += delta
	queue_redraw()
func _draw() -> void:
	if _a <= 0.0: return
	var v := Rect2(size.x * 0.5 - 92.0, 84.0 + Hoofd.randen[1], 184.0, 190.0)
	draw_rect(v.grow(16.0), Color(1.0, 0.86, 0.5, 0.14 * _a))
	draw_rect(v.grow(9.0), Color("5a3a46", _a))
	draw_rect(v.grow(6.0), Color("fff4dc", _a))
	draw_rect(v, Color("ffd98a", _a))
	var h := Platen.portret(wie, "schrik" if fmod(_t, 6.0) < 0.0 else "denkt", "dicht" if fmod(_t, 3.1) < 0.12 else 0)
	if h != null and _g > 0.05:
		var m := h.maat() * 1.5
		var p := Vector2(v.get_center().x - m.x * 0.5, v.end.y - m.y)
		draw_texture_rect(h.tex, Rect2(p, m), false, Color(1, 1, 1, _a))
		var c := p + Vector2(m.x * 0.5, m.y * 0.20)            # de slaapmuts
		draw_colored_polygon(PackedVector2Array([c + Vector2(-34, 6), c + Vector2(34, 2), c + Vector2(20, -26), c + Vector2(50, -14), c + Vector2(62, 12), c + Vector2(66, 2), c + Vector2(44, -38), c + Vector2(4, -42)]), Color("3f6fa8", _a))
		draw_line(c + Vector2(-36, 6), c + Vector2(36, 2), Color("fffdf2", _a), 9.0)
		draw_circle(c + Vector2(64, 12), 8.0, Color("fffdf2", _a))
	var b := v.size.x * 0.5 * (1.0 - _g * 0.78)
	for k: float in [0.0, 1.0]:                              # twee gordijnen
		var x := v.position.x if k == 0.0 else v.end.x - b
		draw_rect(Rect2(x, v.position.y, b, v.size.y), Color("c96a5e", _a))
		for i in 5: draw_rect(Rect2(x + b * (i + 0.5) / 5.0 - 2.0, v.position.y, 4.0, v.size.y), Color("a84a48", _a))
	draw_rect(v, Color("5a3a46", _a), false, 4.0)
	draw_rect(Rect2(v.position.x - 14.0, v.end.y + 6.0, v.size.x + 28.0, 10.0), Color("fff4dc", _a))
