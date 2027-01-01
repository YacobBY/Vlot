# SPDX-License-Identifier: GPL-3.0-or-later
class_name Prent
extends Control
## Iets van dichtbij: een plaatje groot in beeld, met een koperen plaatje eronder. Een tik, waar dan ook, en het is weer weg.      await Prent.toon(r, "r_schilderij_groot", "De oprichters in hun boot.")
var plaat: Platen.Plaat
var tekst := ""
var _t := 0.0

static func toon(r: Regie, naam: String, tekst_: String) -> void:
	if not r.op_plek(): return
	var p := Prent.new()
	p.plaat = Platen.plaat("spul", naam)
	p.tekst = tekst_
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.wereld.hang_op(p)
	p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	p.set_meta("onder", r.tas.position.y)
	r.hoor("kies")
	var was: Dictionary = r._wacht
	r._wacht = {"soort": "lees", "wat": "blad"}
	await r.pauze(0.5)
	r._getikt = ""
	r.handen.overal = true
	await r.wacht_op(func() -> bool: return r._getikt == "blad", [func() -> void: r.handen.wijs_tik(Vector2(r.wereld.size.x * 0.5, r.tas.position.y - 40.0))])
	if r.op_plek(): r.handen.overal = false
	r._wacht = was
	if is_instance_valid(p): p.queue_free()

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _draw() -> void:
	var g := clampf(_t * 5.0, 0.0, 1.0) if not Hoofd.rust else 1.0
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.12, 0.09, 0.16, 0.5 * g))
	var h: float = get_meta("onder", size.y)
	var s := minf((size.x - 24.0) / plaat.maat().x, (h - 110.0) / plaat.maat().y)
	s = floorf(s * 3.0) / 3.0 * (0.9 + 0.1 * g)
	var r := Rect2(Vector2(size.x * 0.5, h * 0.5 - 24.0) - plaat.maat() * s * 0.5, plaat.maat() * s)
	draw_rect(Rect2(r.position + Vector2(5, 8), r.size), Color(0.1, 0.06, 0.12, 0.3))
	draw_texture_rect_region(plaat.tex.atlas, r, plaat.tex.region)
	var m := 20
	while m > 13 and Stijl.LEES_VET.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, m).x > size.x - 60.0: m -= 1
	var b := Stijl.LEES_VET.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, m).x
	var k := Rect2((size.x - b) * 0.5 - 14.0, r.end.y + 12.0, b + 28.0, 36.0)
	draw_style_box(PixelVak.maak(Color("d9a45c"), Color("7d4f2a"), Vector2.ZERO, 2), k)
	draw_string(Stijl.LEES_VET, k.position + Vector2(14, 18.0 + m * 0.36), tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, m, Color("4b2f1a"))
