# SPDX-License-Identifier: GPL-3.0-or-later
class_name KijkRing
extends Node2D
## "Kijk, daar!": twee ringen die uitdijen om een ding van de plek, zodat een kind ziet waar het over gaat terwijl een dier erover praat. In kunstpixels; gaat vanzelf weg.
const DUUR := 1.5
var straal := 22.0
var _t := 0.0
static func op(wereld: Scherm, waar: Vector2, straal_ := 22.0) -> void:
	if Hoofd.rust: return
	var k := KijkRing.new()
	k.position = waar
	k.straal = straal_
	k.z_index = 2990
	wereld.toneel().add_child(k)
func _process(delta: float) -> void:
	_t += delta
	if _t > DUUR: queue_free()
	queue_redraw()
func _draw() -> void:
	for i in 2:
		var g := (_t - i * 0.35) / (DUUR - 0.35)
		if g <= 0.0 or g >= 1.0: continue
		draw_arc(Vector2.ZERO, straal * (0.55 + 0.6 * g), 0.0, TAU, 40, Color(1.0, 0.98, 0.85, (1.0 - g) * 0.95), 3.0)
		draw_arc(Vector2.ZERO, straal * (0.55 + 0.6 * g) + 2.0, 0.0, TAU, 40, Color(0.55, 0.35, 0.2, (1.0 - g) * 0.5), 1.0)
