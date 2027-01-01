# SPDX-License-Identifier: GPL-3.0-or-later
class_name KrantVal
extends Control
## De volgende ochtend: de krant komt draaiend op je af, blijft even groot in beeld, en valt dan op de mat. De krantenjongen roept erbij: gewoon, hard, of heel hard.
static func laat(op: Control, krant: Dictionary, r: Regie) -> void:
	if Hoofd.rust or krant.get("stil", false): return
	var v := Voorpagina.van(krant)
	var b := minf(op.size.x * 0.84, 400.0)
	v.size = Vector2(b, b * 1.18)
	v.pivot_offset = v.size * 0.5
	v.position = Vector2((op.size.x - v.size.x) * 0.5, maxf(Hoofd.randen[1] + 10.0, (r.paneel.position.y - v.size.y) * 0.5))
	op.add_child(v)
	v.scale = Vector2(0.05, 0.05)
	v.rotation = -TAU * 2.0
	var hard := int(krant["uitslag"].get("roep", 1))
	var leeg: bool = krant["uitslag"]["tafereel"] == "vrij"
	r.hoor("zwiep", -4.0)
	var t := v.create_tween().set_parallel()
	t.tween_property(v, "scale", Vector2.ONE, 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(v, "rotation", 0.02, 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await t.finished
	if r.gestopt: return
	r.hoor("stapel", 1.0)
	if not leeg:
		for i in 2:
			_roep(op, hard, i, r.paneel.position.y)
			r.hoor("blaadjes", -8.0)
			await r.tot(func() -> bool: return r._verder, 0.55)
	r._verder = false
	await r.tot(func() -> bool: return r._verder, 2.6 if not Hoofd.vlug else 0.7)
	if r.gestopt or not is_instance_valid(v): return
	var w := v.create_tween().set_parallel()
	w.tween_property(v, "scale", Vector2(0.06, 0.06), 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	w.tween_property(v, "rotation", -0.5, 0.45)
	w.tween_property(v, "position", r.wereld.op_scherm(Vector2(22, 286)) - v.size * 0.5, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await w.finished
	r.hoor("plof", -4.0)
	v.queue_free()

static func _roep(op: Control, hard: int, i: int, onder: float) -> void:
	var l := Label.new()
	l.text = "De Bron!"
	l.add_theme_font_override("font", Papier.KOP)
	l.add_theme_font_size_override("font_size", [22, 32, 46][clampi(hard - 1, 0, 2)])
	l.add_theme_color_override("font_color", Color("fff6df"))
	l.add_theme_color_override("font_outline_color", Color("2a1f2b"))
	l.add_theme_constant_override("outline_size", 9)
	op.add_child(l)
	l.position = Vector2(-20.0 if i == 0 else op.size.x * 0.42, onder - 46.0 - i * 40.0 - hard * 10.0)
	l.rotation = -0.08 if i == 0 else 0.06
	l.pivot_offset = Vector2(60, 20)
	l.scale = Vector2(0.4, 0.4)
	var t := l.create_tween()
	t.tween_property(l, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(l, "position:x", l.position.x + 30.0, 1.5)
	t.tween_interval(0.25 * hard)
	t.tween_property(l, "modulate:a", 0.0, 0.35)
	t.tween_callback(l.queue_free)
