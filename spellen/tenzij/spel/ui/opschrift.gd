# SPDX-License-Identifier: GPL-3.0-or-later
class_name Opschrift
extends Node2D
## Letters op een bord in de plek zelf, zo groot als past. `vak` is in kunstpixels; de letters worden op de maat van het scherm getekend, dus ze blijven scherp.
##   var o := Opschrift.hang(wereld, "bord", "NIEMAND", 0.75)      op dit ding, over dit deel van zijn plaat      o.zet("8")
var tekst := ""
var vak := Rect2()
var kleur := Color("4b3f52")
var grootst := 17.0
var vet := true
var strookjes := 0                      ## zoveel keer is hier al iets bij geplakt
var _wereld: Scherm

static func hang(wereld: Scherm, ding: String, tekst_: String, deel := 0.72, grootst_ := 17.0, kleur_ := Color("4b3f52")) -> Opschrift:
	var v: Rect2 = wereld.vlak_van(ding)
	var o := hang_in(wereld, Rect2(v.get_center() - v.size * deel * 0.5, v.size * deel), tekst_, grootst_, kleur_)
	o.z_index = wereld.ding(ding)["s"].z_index + 1
	return o

static func hang_in(wereld: Scherm, vak_: Rect2, tekst_: String, grootst_ := 17.0, kleur_ := Color("4b3f52")) -> Opschrift:
	var o := Opschrift.new()
	o._wereld = wereld
	o.vak = vak_
	o.grootst = grootst_
	o.kleur = kleur_
	o.tekst = tekst_
	o.z_index = 1
	wereld.toneel().add_child(o)
	wereld.resized.connect(o.queue_redraw)
	return o

func zet(t: String) -> void:
	tekst = t
	queue_redraw()

func _draw() -> void:
	if tekst == "" or not is_instance_valid(_wereld): return
	var f: float = _wereld.maat()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE / f)
	for i in strookjes:                                         # gele strookjes onder aan het bord, elk een beetje scheef
		var b := Rect2(vak.position.x + vak.size.x * 0.5 - 11.0 + (i % 2) * 5.0, vak.end.y - 1.0 + i * 4.0, 20.0, 5.0)
		draw_rect(Rect2(b.position * f + Vector2(0, 2), b.size * f), Color("b98f3c"))
		draw_rect(Rect2(b.position * f, b.size * f), Color("ffe9a8"))
		draw_rect(Rect2((b.position + Vector2(3, 2)) * f, Vector2(13, 1) * f), Color("a5733c"))
	var r := Rect2(vak.position * f, vak.size * f)
	var letter := Stijl.LEES_VET if vet else Stijl.LEES
	var maat := int(grootst * f / 1.3333)
	while maat > 6:
		var l := _regels(letter, maat, r.size.x)
		var hoog := maat * 1.16
		if maat == 7 or l.size() * hoog <= r.size.y + 1.0 and l.all(func(q: String) -> bool: return letter.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x <= r.size.x + 0.5):
			var y := r.position.y + (r.size.y - l.size() * hoog) * 0.5 + maat * 0.92
			for q: String in l:
				draw_string(letter, Vector2(r.position.x + (r.size.x - letter.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x) * 0.5, y), q, HORIZONTAL_ALIGNMENT_LEFT, -1, maat, kleur)
				y += hoog
			return
		maat -= 1

func _regels(letter: Font, maat: int, breed: float) -> Array:
	var uit := []
	var regel := ""
	for w in tekst.split(" "):
		var n := w if regel == "" else regel + " " + w
		if regel != "" and letter.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x > breed:
			uit.append(regel)
			regel = w
		else: regel = n
	return uit + [regel]
