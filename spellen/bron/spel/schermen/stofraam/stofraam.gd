# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het ronde raam van de zolder zit onder het stof. Het kind veegt het schoon, en ziet de zee; dan duwt het het raam open.       await Hoofd.nu.vraag("stofraam")
const N := 44                            ## zoveel hokjes breed is het stof
var _stof := PackedByteArray()
var _weg_ := 0
var _heel := 0
var _veegt := false
var _vorig := Vector2.ZERO
var _t := 0.0
var _stil := 0.0
var _schoon := false
var _open := 0.0
var _sluit := false
var _vlokken: Array = []
var _knop := Button.new()

func begin(_g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_stof.resize(N * N)
	for y in N: for x in range(_rij(y).x, _rij(y).y):
		_stof[y * N + x] = 1
		_heel += 1
	_knop.name = "weg"
	_knop.text = "duw het open"
	_knop.focus_mode = Control.FOCUS_NONE
	_knop.pressed.connect(_duw)
	_knop.hide()
	add_child(_knop)
	resized.connect(_leg)
	_leg()

## Van welk tot welk hokje het glas loopt, in rij y: zo blijft het rond, en het stof past er precies op.
func _rij(y: int) -> Vector2i:
	var b := sqrt(maxf(0.0, pow(N * 0.5 - 0.6, 2.0) - pow(y - N * 0.5 + 0.5, 2.0)))
	return Vector2i(int(roundf(N * 0.5 - b)), int(roundf(N * 0.5 + b)))

func _maat() -> float: return floorf(minf(size.x - 40.0, veilig().size.y - 190.0) / N) * N
func _raam() -> Rect2:
	var m := _maat()
	return Rect2((size.x - m) * 0.5, veilig().position.y + (veilig().size.y - m) * 0.4, m, m)
func _leg() -> void:
	_knop.size = Vector2(200, 54)
	_knop.position = Vector2((size.x - 200.0) * 0.5, veilig().end.y - 70.0)

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION or _open > 0.0: return
	if e is InputEventScreenTouch and e.index == 0 or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_veegt = e.pressed
		_vorig = e.position
		if e.pressed: _veeg(e.position, e.position)
	elif (e is InputEventScreenDrag and e.index == 0 or e is InputEventMouseMotion) and _veegt:
		_veeg(_vorig, e.position)
		_vorig = e.position

func _veeg(a: Vector2, b: Vector2) -> void:
	_stil = 0.0
	var r := _raam()
	var c := r.size.x / N
	var raak := 0
	var n := maxi(1, int(a.distance_to(b) / 8.0))
	for i in n + 1:
		var p := (a.lerp(b, i / float(n)) - r.position) / c
		for y in range(int(p.y) - 5, int(p.y) + 6): for x in range(int(p.x) - 5, int(p.x) + 6):
			if x < 0 or y < 0 or x >= N or y >= N or _stof[y * N + x] == 0 or Vector2(x + 0.5, y + 0.5).distance_to(p) > 4.6: continue
			_stof[y * N + x] = 0
			raak += 1
	if raak == 0: return
	_weg_ += raak
	if int(_t * 7.0) % 2 == 0: Geluid.speel("stift", -12.0)
	if not Hoofd.rust: for i in mini(3, raak / 8 + 1): _vlokken.append([b + Vector2(randf_range(-20, 20), 0), Vector2(randf_range(-20, 20), randf_range(10, 40)), 0.0])
	if _weg_ > _heel * 0.58 and not _schoon:
		_schoon = true
		Geluid.speel("glinster", -4.0)
		_knop.show()

func _duw() -> void:
	if _open > 0.0: return
	_open = 0.01
	_knop.hide()
	Geluid.speel("luikje_open")
	Geluid.speel("windvlaag", -2.0)
	if not Hoofd.rust:
		var t := create_tween()
		t.tween_property(self, "_open", 1.0, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await t.finished
	_leg_weg()

func _process(delta: float) -> void:
	_t += delta
	_stil += delta
	for q: Array in _vlokken:
		q[0] += q[1] * delta
		q[2] += delta
	_vlokken = _vlokken.filter(func(q: Array) -> bool: return q[2] < 1.0)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("4a3830"))
	for i in int(size.x / 34.0) + 1: draw_rect(Rect2(i * 34.0, 0, 2, size.y), Color("38291f"))
	var r := _raam()
	var m := r.get_center()
	draw_circle(m, r.size.x * 0.5 + 20.0, Color("2a1f22"))
	draw_circle(m, r.size.x * 0.5 + 16.0, Color("a97b4c"))
	draw_circle(m, r.size.x * 0.5 + 4.0, Color("2a1f22"))
	var zee := Platen.beeld("pontkade", "achter")                 # buiten: lucht, zee, en de vuurtoren
	var c := r.size.x / N
	for y in N:                                                   # rij voor rij, zodat het rond blijft
		var q := _rij(y)
		draw_texture_rect_region(zee, Rect2(r.position + Vector2(q.x, y) * c, Vector2(q.y - q.x, 1) * c), Rect2(114.0 + q.x * 3.4, 22.0 + y * 3.4, (q.y - q.x) * 3.4, 3.4))
	draw_rect(Rect2(m.x - 4, r.position.y, 8, r.size.y), Color("7d5a38"))
	draw_rect(Rect2(r.position.x, m.y - 4, r.size.x, 8), Color("7d5a38"))
	for y in N: for x in N: if _stof[y * N + x] == 1:
		var v := absf(sin(x * 12.9 + y * 78.2) * 43758.5)
		v -= floorf(v)
		draw_rect(Rect2(r.position + Vector2(x, y) * c, Vector2(c + 0.5, c + 0.5)), Color("8d8378").lerp(Color("a69a8a"), v))
	for q: Array in _vlokken: draw_rect(Rect2(q[0], Vector2(4, 4)), Color(0.75, 0.7, 0.62, 1.0 - q[2]))
	if _open > 0.0: draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.97, 0.86, _open * 0.8))
	if not _schoon and _stil > 3.0:                               # een hand veegt het voor
		var g := fmod(_t, 1.6) / 1.6
		var p := m + Vector2(sin(g * TAU) * r.size.x * 0.28, -r.size.y * 0.1 + g * 30.0)
		draw_circle(p, 14.0, Color("7a5a48"))
		draw_circle(p, 12.0, Color("f7cfae"))
	if not _schoon:
		var t := "Veeg het stof eraf."
		draw_string(Stijl.LEES_VET, Vector2((size.x - Stijl.LEES_VET.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x) * 0.5, veilig().end.y - 36.0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("fbf0d4"))

func _leg_weg() -> void:
	if _sluit: return
	_sluit = true
	klaar.emit({})
func terug() -> bool:
	_leg_weg()
	return true
func stand() -> Dictionary: return {"stofraam": snappedf(_weg_ / float(maxi(1, _heel)), 0.01), "af": _schoon}
func vlakken() -> Dictionary: return {"glas": _raam()}
