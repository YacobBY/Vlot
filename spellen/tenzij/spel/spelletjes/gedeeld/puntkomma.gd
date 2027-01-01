# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
signal getikt()                         ## op hem of op zijn briefje
## Puntkomma in de hoek, met een ballon waarin zijn tekst letter voor letter verschijnt; er kan een stempel op.      p.zeg("Kijk eens.")      p.stempel("ALLEBEI WAAR")
var tekst := ""
var _t := 0.0
var _stempel := ""
var _s := 0.0

func _gui_input(e: InputEvent) -> void:
	if not Scherm.is_tik(e): return
	accept_event()
	if _t * 42.0 < tekst.length(): _t = 99.0          # hij was nog aan het schrijven: dan staat het er meteen
	else:
		Geluid.speel("papier", -8.0)
		getikt.emit()

func zeg(w: String) -> void:
	tekst = w
	_t = 0.0
	_stempel = ""
	queue_redraw()

func stempel(w: String) -> void:
	_stempel = w
	_s = 0.0
	Geluid.speel("stempel_bonk" if Geluid.bestaat("stempel_bonk") else "bord_neer")

func klaar() -> bool: return _t * 42.0 > tekst.length() + 20

func _process(delta: float) -> void:
	_t += delta
	_s += delta
	queue_redraw()

func _draw() -> void:
	var r := Rect2(46, 0, size.x - 46.0, size.y)
	PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2.ZERO, 2, 3).draw(get_canvas_item(), r)
	draw_colored_polygon(PackedVector2Array([Vector2(50, 20), Vector2(50, 36), Vector2(39, 30)]), Stijl.RAND)
	draw_colored_polygon(PackedVector2Array([Vector2(52, 22), Vector2(52, 34), Vector2(43, 30)]), Stijl.PAPIER)
	var letters := int(_t * 42.0) if not Hoofd.rust else 999
	var m := 18
	var b := r.size.x - 22.0
	while m > 14 and Stijl.LEES.get_multiline_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, b, m).y > r.size.y - 8.0: m -= 1
	var h := Stijl.LEES.get_multiline_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, b, m).y
	draw_multiline_string(Stijl.LEES, Vector2(r.position.x + 12.0, (r.size.y - h) * 0.5 + m * 0.86), tekst.substr(0, letters), HORIZONTAL_ALIGNMENT_LEFT, b, m, -1, Stijl.INKT)
	var mond: int = [0, 1, 2, 1][int(_t * 9.0) % 4] if letters < tekst.length() else 0
	var q := Platen.portret("wezel", "blij" if _stempel != "" else "neutraal", mond)
	if q != null:
		var s := 52.0 / q.maat().x
		draw_texture_rect(q.tex, Rect2(Vector2(-6, minf(size.y, 62.0) - q.maat().y * s + 2.0), q.maat() * s), false)
	if _stempel == "": return
	var groot := maxf(1.0, 2.2 - _s * 9.0)
	var br := Stijl.KNOP.get_string_size(_stempel, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 20.0
	draw_set_transform(Vector2(r.end.x - br * 0.5 - 8.0, r.end.y - 4.0), -0.10, Vector2.ONE * groot)
	var rood := Color(0.70, 0.14, 0.24, clampf(_s * 8.0, 0.0, 0.95))
	draw_rect(Rect2(-br * 0.5, -15, br, 30), Color(1.0, 0.98, 0.94, 0.95))
	draw_rect(Rect2(-br * 0.5, -15, br, 30), rood, false, 3.0)
	draw_string(Stijl.KNOP, Vector2(-br * 0.5, 7), _stempel, HORIZONTAL_ALIGNMENT_CENTER, br, 19, rood)
	draw_set_transform(Vector2.ZERO)
