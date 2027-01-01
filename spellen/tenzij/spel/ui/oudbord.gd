# SPDX-License-Identifier: GPL-3.0-or-later
class_name OudBord
extends Control
## Het oudste bordje van de kade, door het gaatje in je emmer: geen deur en geen water, alleen een rond stuk hout met letters. Een woord met een stippellijn klapt open; eronder zitten twee putjes.
signal woord(id: String)
var open := ""                          ## dit woord staat nu open
var tanden := false                     ## de putjes, van dichtbij: het zijn tanden
var gelezen := {}
var _zin: Zetsel
var _uit: Zetsel
var _op := Vector2.ZERO
var _t := 0.0
var _a := 0.0

func _init() -> void:
	name = "oudbord"
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func leg(hoog: float) -> void:
	position = Vector2.ZERO
	size = Vector2(get_parent_control().size.x if get_parent_control() != null else 360.0, hoog)
	_zet()

func _straal() -> float: return minf(size.x, size.y) * 0.47
func _midden() -> Vector2: return Vector2(size.x * 0.5, size.y * 0.47)

func _zet() -> void:
	var b := _straal() * 1.5
	var maat := 21 if _straal() < 190.0 else 25
	_zin = Zetsel.zet([[str(Regels.regel("oud")["tekst"]), false]], b, maat, true)
	_uit = Zetsel.zet(Regels.stukjes(open), b - 12.0, maat - 3) if open != "" else null
	_op = Vector2(_midden().x - b * 0.5, _midden().y - _straal() * (0.5 if open == "" else 0.62))
	queue_redraw()

## Een tik: een woord, "tanden", "in" (ergens op het hout) of "" (ernaast).
func tik(p: Vector2) -> String:
	var q := p - global_position
	if tanden:
		tanden = false
		queue_redraw()
		return "in"
	if q.distance_to(_midden()) > _straal() + 10.0: return ""
	var id := _zin.woord_op(q - _op)
	if id != "":
		open = id if open != id else ""
		gelezen[id] = true
		Geluid.speel("papier")
		_zet()
		woord.emit(id)
		return id
	if _putjes().grow(16.0).has_point(q):
		tanden = true
		Geluid.speel("klop", -6.0)
		queue_redraw()
		return "tanden"
	return "in"

func _putjes() -> Rect2: return Rect2(_midden() + Vector2(-22, _straal() * 0.66), Vector2(44, 24))
func vlak(wat: String) -> Rect2:
	if wat == "tanden": return Rect2(global_position + _putjes().position, _putjes().size)
	var r := _zin.vlak_van(wat) if _zin != null else Rect2()
	return Rect2(global_position + _op + r.position, r.size) if r.has_area() else Rect2()

func _process(delta: float) -> void:
	_t += delta
	_a = move_toward(_a, 1.0, delta * 3.5) if not Hoofd.rust else 1.0
	queue_redraw()

func _draw() -> void:
	if _zin == null: return
	var c := _midden()
	var s := _straal()
	draw_rect(Rect2(Vector2.ZERO, size), Color("8f8799", _a))           # grijs, verweerd hout
	for i in 9:
		var y := c.y - s + i * s * 0.25
		draw_rect(Rect2(0, y, size.x, 2.0), Color("6f677a", _a))
		for j in 4: draw_rect(Rect2(fmod(i * 97.0 + j * 131.0, size.x), y + 9.0 + (i * 7 + j * 5) % 17, 34.0 + (i * 13 + j * 29) % 40, 2.0), Color("a39bac", _a))
	draw_polyline(PackedVector2Array([c + Vector2(s * 0.5, -s), c + Vector2(s * 0.42, -s * 0.55), c + Vector2(s * 0.52, -s * 0.2), c + Vector2(s * 0.44, s * 0.1)]), Color("3d3648", _a), 3.0)      # gebarsten
	var nieuw := {}
	for id: String in _zin.ids(): if not gelezen.has(id): nieuw[id] = true
	_zin.teken(self, _op + Vector2(1.5, 1.5), Color("c9c2d2", _a))
	_zin.teken(self, _op, Color("2e2838", _a), {}, nieuw, _t)
	if _uit != null:
		var o := _op + Vector2(6.0, _zin.hoog + 14.0)
		draw_rect(Rect2(o - Vector2(8, 5), Vector2(s * 1.5 + 4.0, _uit.hoog + 11.0)), Color("d8d2e0", _a))
		_uit.teken(self, o, Color("2e2838", _a))
	var p := _putjes()
	for i in 2:                                                       # twee putjes naast elkaar, zo breed als een duim
		var q := Rect2(p.position + Vector2(i * 23.0, 0), Vector2(19, 23))
		draw_rect(q, Color("4a3f52", _a))
		draw_rect(q.grow(-3.0), Color("c9a25e", _a))
		draw_rect(Rect2(q.position + Vector2(5, 4), Vector2(3, 13)), Color("e6c88c", _a))
	Roestgat.teken(self, Rect2(c - Vector2.ONE * s * 2.24, Vector2.ONE * s * 4.48), size, _a)
	if tanden:
		var t := Platen.plaat("spul", "k_putjes")
		var f := minf(size.x - 30.0, 420.0) / t.maat().x
		var r := Rect2(c - t.maat() * f * 0.5, t.maat() * f)
		draw_rect(r.grow(5.0), Color("2e2838"))
		draw_texture_rect(t.tex, r, false)
