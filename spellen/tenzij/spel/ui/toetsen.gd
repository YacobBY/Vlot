# SPDX-License-Identifier: GPL-3.0-or-later
class_name Toetsen
extends Control
## Letters om je naam mee te schrijven, groot genoeg voor een vinger. Wat je schrijft blijft op dit toestel.
signal veranderd(tekst: String)
signal klaar(tekst: String)
const RIJEN := ["abcdefg", "hijklmn", "opqrstu", "vwxyz- "]
var tekst := ""
var hoogstens := 14
var zelf := false                       ## het kind kiest zelf of een letter groot is (toets Aa)
var groot := false
var _letters: Array = []                ## [knop, letter]

static func open(ouder: Control, hoogstens_: int, zelf_ := false) -> Toetsen:
	var t := Toetsen.new()
	t.zelf = zelf_
	t.name = "toetsen"
	t.hoogstens = hoogstens_
	ouder.add_child(t)
	var h := 5 * 48.0 + 12.0 + Hoofd.randen[3]
	t.position = Vector2(0, ouder.size.y - h)
	t.size = Vector2(ouder.size.x, h)
	t._maak()
	return t

func _maak() -> void:
	var b := minf(size.x - 12.0, 480.0) / 7.0
	var x0 := (size.x - b * 7.0) * 0.5
	for y in RIJEN.size(): for x in 7: _knop(RIJEN[y][x] if RIJEN[y][x] != " " else "␣", Rect2(x0 + x * b, 8 + y * 48.0, b, 48.0), func() -> void: _typ(RIJEN[y][x]))
	if zelf: _knop("Aa", Rect2(x0 + b * 2.0, 8 + 4 * 48.0, b * 2.0, 48.0), func() -> void: _zet_groot(not groot))
	_knop("wis", Rect2(x0, 8 + 4 * 48.0, b * (3.0 if not zelf else 2.0), 48.0), func() -> void:
		tekst = tekst.left(-1)
		veranderd.emit(tekst))
	_knop("klaar", Rect2(x0 + b * (3.0 if not zelf else 4.0), 8 + 4 * 48.0, b * (4.0 if not zelf else 3.0), 48.0), func() -> void: klaar.emit(tekst.strip_edges()))

func _knop(t: String, r: Rect2, f: Callable) -> void:
	var k := Button.new()
	k.name = "toets_" + (t if t != "␣" else "spatie")
	k.text = t if t != "␣" else "_"
	k.theme_type_variation = "Zacht" if t != "klaar" else ""
	k.focus_mode = Control.FOCUS_NONE
	k.clip_text = true
	k.add_theme_font_size_override("font_size", 22)
	for st: String in ["normal", "hover", "pressed", "focus"]: k.add_theme_stylebox_override(st, PixelVak.maak(Stijl.PAPIER if t != "klaar" else Stijl.PAARS, Stijl.RAND, Vector2(2, 2), 2 if st != "pressed" else 0))
	k.position = r.position + Vector2(1.5, 1.5)
	k.size = r.size - Vector2(3, 3)
	k.pressed.connect(func() -> void:
		Geluid.speel("tik")
		f.call())
	add_child(k)
	if t.length() == 1 and t != "␣" and t != "-": _letters.append([k, t])

func _zet_groot(ja: bool) -> void:
	groot = ja
	for q: Array in _letters: q[0].text = str(q[1]).to_upper() if groot else q[1]

func _typ(l: String) -> void:
	if tekst.length() >= hoogstens or l == " " and (tekst == "" or tekst.ends_with(" ")): return
	tekst += (l.to_upper() if groot else l) if zelf else l.to_upper() if (tekst == "" or tekst.ends_with("-")) and hoogstens < 20 else l      # een naam begint met een hoofdletter; dat is in deze stad belangrijk
	if groot: _zet_groot(false)                                     # een grote letter is er een; daarna weer klein
	veranderd.emit(tekst)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Stijl.ROOM)
	draw_rect(Rect2(0, 0, size.x, 2.6), Stijl.RAND)
