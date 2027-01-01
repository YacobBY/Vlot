# SPDX-License-Identifier: GPL-3.0-or-later
class_name Bordje
extends Node2D
## Een bord met letters in de plek zelf, in kunstpixels: karton, krijtbord, of lint tussen twee punten.    r.wereld.toneel().add_child(Bordje.maak("DICHT", "karton"))
var regels: PackedStringArray = []
var soort := "karton"
var poot := 10.0                        ## zo hoog staat het op zijn pootje; 0 = het hangt
const FS := 12
static func maak(tekst: String, soort_ := "karton", poot_ := 10.0) -> Bordje:
	var b := Bordje.new()
	b.regels = tekst.split("|")
	b.soort = soort_
	b.poot = poot_
	return b
func maat() -> Vector2:
	var b := 0.0
	for r in regels: b = maxf(b, _letter().get_string_size(r, HORIZONTAL_ALIGNMENT_LEFT, -1, FS).x)
	return Vector2(ceilf(b) + 10.0, regels.size() * 13.0 + 6.0)
func _letter() -> Font: return Stijl.LEES_VET if soort != "krijt" else Stijl.LEES
func _draw() -> void:
	var m := maat()
	var r := Rect2(-roundf(m.x * 0.5), -poot - m.y, m.x, m.y)
	if poot > 0.0:
		draw_rect(Rect2(-3, -poot - 2, 2, poot + 2), Color("4a3330"))
		draw_rect(Rect2(3, -poot - 2, 2, poot + 2), Color("4a3330"))
	draw_rect(r.grow(1.0), Color("2c202c"))
	draw_rect(r, {"karton": Color("e9cf9c"), "krijt": Color("2f3d3a"), "wit": Color("f7f0df"), "geel": Color("f2cf57")}[soort])
	if soort == "krijt": draw_rect(r, Color("b98a5a"), false, 2.0)
	else: draw_rect(Rect2(r.position, Vector2(r.size.x, 1)), Color(1, 1, 1, 0.5))
	var y := r.position.y + 12.5
	for t in regels:
		draw_string(_letter(), Vector2(roundf(-_letter().get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, FS).x * 0.5), y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, FS, Color("2c202c") if soort != "krijt" else Color("f4efdd"))
		y += 13.0

## Rood-wit lint, een beetje slap, van a naar b.
class Lint extends Node2D:
	var a := Vector2.ZERO
	var b := Vector2.ZERO
	func _draw() -> void:
		var n := 14
		for i in n:
			var p := a.lerp(b, float(i) / n) + Vector2(0, sin(float(i) / n * PI) * 6.0)
			var q := a.lerp(b, float(i + 1) / n) + Vector2(0, sin(float(i + 1) / n * PI) * 6.0)
			draw_colored_polygon(PackedVector2Array([p, q, q + Vector2(0, 5), p + Vector2(0, 5)]), Color("d9483b") if i % 2 == 0 else Color("fbf5e6"))

## Twee ogen achter een ruit.
class Ogen extends Node2D:
	var _t := randf() * 4.0
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		if fmod(_t, 3.7) < 0.16: return
		var k := roundf(sin(_t * 0.9) * 0.9)
		for x: float in [-3.0, 2.0]:
			draw_rect(Rect2(x - 1, -2, 4, 4), Color("2c202c"))
			draw_rect(Rect2(x, -1, 2, 2), Color("fff9e4"))
			draw_rect(Rect2(x + (1.0 if k > 0.0 else 0.0), -1, 1, 2), Color("2c202c"))
