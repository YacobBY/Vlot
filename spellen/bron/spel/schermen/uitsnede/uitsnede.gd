# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## De hele foto van Meeuw, en een klein kader. Waar je het kader legt, wordt het een ander verhaal: onderaan zie je de voorpagina met die uitsnede, en wat een lezer erin ziet.
##   var u := await Hoofd.nu.vraag("uitsnede")     u["foto"] = "bult" | "tak" | "raam" | "hoed" | "eend"
const PLAATSEN := [["bult", Vector2(0.37, 0.54), "een beest"], ["tak", Vector2(0.57, 0.48), "een boomstam"], ["raam", Vector2(0.19, 0.16), "iemand die iets ziet"], ["hoed", Vector2(0.66, 0.19), "iemand die zich verstopt"], ["eend", Vector2(0.30, 0.84), "dat er niets aan de hand is"]]
var _foto: Texture2D
var _vak := Rect2()
var _kader := Vector2(0.37, 0.54)
var _sleept := false
var _kies := Button.new()
var _t := 0.0
var _stil := 0.0
var _klaar := false

func begin(_g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_foto = load("res://beeld/krant/foto_groot.png")
	_kies.name = "weg"
	_kies.text = "deze"
	_kies.focus_mode = Control.FOCUS_NONE
	_kies.pressed.connect(_leg_weg)
	add_child(_kies)
	resized.connect(_leg)
	_leg()

func _leg() -> void:
	var v := veilig()
	var b := minf(size.x - 20.0, 520.0)
	_vak = Rect2((size.x - b) * 0.5, v.position.y + 14.0, b, b * 0.8)
	_kies.size = Vector2(130, 52)
	_kies.position = Vector2(size.x - 146.0, v.end.y - 64.0)
	queue_redraw()

func _maat() -> Vector2: return Vector2(_vak.size.x * 0.36, _vak.size.x * 0.36 * 0.7)
func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch and e.index == 0 or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_sleept = e.pressed and _vak.grow(10.0).has_point(e.position)
		if _sleept: _schuif(e.position)
		elif not e.pressed: _klik()
	elif (e is InputEventScreenDrag and e.index == 0 or e is InputEventMouseMotion) and _sleept: _schuif(e.position)

func _schuif(p: Vector2) -> void:
	_stil = 0.0
	var m := _maat() / _vak.size * 0.5
	var was := wat()
	_kader = ((p - _vak.position) / _vak.size).clamp(m, Vector2.ONE - m)
	if wat() != was: Geluid.speel("tik", -8.0)
	queue_redraw()
func _klik() -> void:
	Geluid.speel("plak", -8.0)
	queue_redraw()

## Wat er in het kader staat: het dichtstbijzijnde van de vijf.
func wat() -> Array:
	var best: Array = PLAATSEN[0]
	for q: Array in PLAATSEN: if _kader.distance_to(q[1]) < _kader.distance_to(best[1]): best = q
	return best

func _process(delta: float) -> void:
	_t += delta
	_stil += delta
	if _stil > 5.0 and not _sleept:                              # blijft het stil, dan schuift het kader vanzelf een vingerbreedte heen en weer
		_kader.x = clampf(_kader.x + cos(_t * 2.0) * delta * 0.06, 0.2, 0.8)
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.1, 0.07, 0.14, 0.94))
	draw_rect(_vak.grow(7.0), Color("f7f2e4"))
	draw_texture_rect(_foto, _vak, false)
	var m := _maat()
	var k := Rect2(_vak.position + _kader * _vak.size - m * 0.5, m)
	for r: Rect2 in [Rect2(_vak.position, Vector2(_vak.size.x, k.position.y - _vak.position.y)), Rect2(Vector2(_vak.position.x, k.end.y), Vector2(_vak.size.x, _vak.end.y - k.end.y)), Rect2(Vector2(_vak.position.x, k.position.y), Vector2(k.position.x - _vak.position.x, k.size.y)), Rect2(Vector2(k.end.x, k.position.y), Vector2(_vak.end.x - k.end.x, k.size.y))]: draw_rect(r, Color(0.08, 0.05, 0.12, 0.55))
	draw_rect(k, Color("fbf5e6"), false, 4.0)
	draw_rect(k.grow(2.5), Color("c4362f"), false, 2.0)
	var y := _vak.end.y + 24.0
	var b := minf(size.x * 0.42, 220.0)
	var p := Rect2(16.0, y, b, b * 0.7 + 54.0)
	draw_colored_polygon(Papier.schuif(Papier.rand(p.size, 5, 1, 30.0), p.position), Color("ece3cd"))
	draw_string(Papier.KOP, p.position + Vector2(8, 22), "De Bron", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("25222b"))
	var t := _foto.get_size()
	draw_texture_rect_region(_foto, Rect2(p.position + Vector2(8, 30), Vector2(b - 16.0, (b - 16.0) * 0.7)), Rect2((_kader - m / _vak.size * 0.5) * t, m / _vak.size * t))
	var w := "Een lezer ziet " + str(wat()[2]) + "."
	var x := p.end.x + 18.0
	var ty := y + 26.0
	for r: String in Voorpagina.breek(w, Stijl.LEES, 20, size.x - x - 14.0):
		draw_string(Stijl.LEES, Vector2(x, ty), r, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("fbf0d4"))
		ty += 27.0

func _leg_weg() -> void:
	if _klaar: return
	_klaar = true
	klaar.emit({"foto": wat()[0]})
func terug() -> bool:
	_leg_weg()
	return true
func stand() -> Dictionary: return {"uitsnede": wat()[0]}
func vlakken() -> Dictionary: return {"foto": _vak}
