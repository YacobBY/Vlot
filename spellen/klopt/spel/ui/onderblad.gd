# SPDX-License-Identifier: GPL-3.0-or-later
class_name Onderblad
extends Control
## Het getypte blad, onder de tekening: zo leest en kijkt het kind tegelijk. Praat er iemand, dan zakt het even weg.
##   var b := Onderblad.maak(Regie.vel_van("blad_bakker"))      zaak.leg_onder(b)      b.weg()
var gegevens := {}
var _tekst := Label.new()
var _op := 0.0                           ## 0 = weg, 1 = het ligt er
var _weg := false

static func maak(g: Dictionary) -> Onderblad:
	var b := Onderblad.new()
	b.gegevens = g
	return b

func _ready() -> void:
	name = "onderblad"
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tekst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tekst.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tekst.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tekst.text = "\n".join(PackedStringArray(gegevens.get("regels", [])))
	_tekst.add_theme_font_override("font", Stijl.TYP)
	_tekst.add_theme_color_override("font_color", Color("2b2733"))
	add_child(_tekst)
	resized.connect(_leg)
	_leg()

func _blad() -> Rect2:
	var b := minf(size.x - 16.0, 470.0)
	return Rect2((size.x - b) * 0.5, 9.0, b, size.y - Hoofd.randen[3] - 15.0)

func _leg() -> void:
	var r := _blad().grow_individual(-14.0, -6.0, -12.0, -6.0)
	var maat := 21
	while maat > 12 and Stijl.TYP.get_multiline_string_size(_tekst.text, HORIZONTAL_ALIGNMENT_LEFT, r.size.x, maat, -1, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND).y > r.size.y: maat -= 1
	_tekst.add_theme_font_size_override("font_size", maat)
	_tekst.add_theme_constant_override("line_spacing", 0)
	_tekst.position = r.position
	_tekst.size = r.size
	queue_redraw()

func weg() -> void:
	_weg = true
	if Hoofd.rust: queue_free()

func _process(delta: float) -> void:
	var r: Node = Hoofd.nu.regie if Hoofd.nu != null else null
	var praat: bool = r != null and is_instance_valid(r) and r._spreekt != ""
	_op = move_toward(_op, 0.0 if _weg or praat else 1.0, delta * 4.5)
	var r_ := _blad().grow_individual(-14.0, -6.0, -12.0, -6.0)
	if _tekst.size.y > r_.size.y + 1.0: _tekst.size = r_.size      # een Label rekent pas een beeld later uit hoe hoog hij echt is
	_tekst.position.y = r_.position.y + _zakt()
	modulate.a = 1.0 if _op > 0.0 else 0.0
	if _weg and _op <= 0.0: queue_free()
	queue_redraw()

func _zakt() -> float: return (1.0 - smoothstep(0.0, 1.0, _op)) * (size.y + 8.0) if not Hoofd.rust else 0.0

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(Praat.NACHT, clampf(_op * 1.6, 0.0, 1.0)))
	var b := _blad()
	b.position.y += _zakt()
	draw_rect(Rect2(b.position + Vector2(3, 4), b.size), Color(0.05, 0.03, 0.1, 0.35))
	draw_rect(b.grow(1.5), Color("8d8798"))
	draw_rect(b, Color("fdfcf5"))
	for i in 7: draw_circle(Vector2(b.position.x + 5.0, b.position.y + b.size.y * (i + 0.5) / 7.0), 1.6, Color("c9c4d2"))
