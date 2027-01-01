# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Een tramkaartje met een verbleekt stempel. Houd het tegen de lantaarn, en de vlekken worden weer letters.     await Hoofd.nu.vraag("tegenlicht", {"tekst": "DINSDAG 23.50 uur", "zegt": "tegen_het_licht"})
var _tekst := ""
var _zegt := ""
var _kaart := Vector2.ZERO               ## het midden van het kaartje
var _maat := Vector2(290, 138)
var _thuis := Vector2.ZERO
var _lamp := Vector2.ZERO
var _neer := false
var _greep := Vector2.ZERO
var _licht := 0.0                        ## 0 = je ziet vlekken, 1 = je leest het
var _af := false
var _sluit := false
var _t := 0.0
var _stil := 0.0
var _gezegd := false
var _achterkant := true                  ## je hebt hem met de handgeschreven kant naar je toe; blijft het stil, dan draait hij om
var _draai := 1.0
var _enzo := EnzoZegt.new()
var _weg := Button.new()

func begin(g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_tekst = str(g["tekst"])
	_zegt = str(g.get("zegt", ""))
	_weg.name = "weg"
	_weg.text = "verder"
	_weg.focus_mode = Control.FOCUS_NONE
	_weg.pressed.connect(_leg_weg)
	_weg.hide()
	add_child(_weg)
	add_child(_enzo)
	resized.connect(_leg)
	_leg()

func _leg() -> void:
	var v := veilig()
	_maat = Vector2(minf(size.x * 0.82, 380.0), minf(size.x * 0.82, 380.0) * 0.48)
	_lamp = Vector2(size.x * 0.5, v.position.y + v.size.y * 0.25)
	_thuis = Vector2(size.x * 0.5, v.position.y + v.size.y * 0.72)
	if not _af: _kaart = _thuis
	_weg.size = Vector2(150, 50)
	_weg.position = Vector2((size.x - 150.0) * 0.5, v.end.y - 62.0)
	_enzo.leg(Vector2(size.x - 40.0, v.position.y + 2.0), Rect2(14.0, v.position.y + 14.0, size.x - 104.0, 96.0))

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION or _af: return
	if e is InputEventScreenTouch and e.index == 0 or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_enzo.verder()
		_stil = 0.0
		if e.pressed and Rect2(_kaart - _maat * 0.5, _maat).grow(24.0).has_point(e.position):
			_neer = true
			_greep = _kaart - e.position
			Geluid.speel("papier", -8.0)
			_om()
		elif not e.pressed and _neer:
			_neer = false
			if e.position.distance_to(_kaart - _greep) < 8.0 and _kaart.distance_to(_thuis) < 12.0: _naar_de_lamp()      # alleen een tik: dan gaat hij er zelf heen
	elif (e is InputEventScreenDrag and e.index == 0 or e is InputEventMouseMotion) and _neer:
		_kaart = (e.position + _greep).clamp(Vector2(40, 60), size - Vector2(40, 60))
		_stil = 0.0

func _om() -> void:
	if not _achterkant: return
	_achterkant = false
	if Hoofd.rust: return
	_draai = 0.05
	create_tween().tween_property(self, "_draai", 1.0, 0.22)

func _naar_de_lamp() -> void:
	_om()
	create_tween().tween_property(self, "_kaart", _lamp + Vector2(0, 20), 0.7 if not Hoofd.rust else 0.01).set_trans(Tween.TRANS_SINE)

func _process(delta: float) -> void:
	_t += delta
	_stil += delta
	var d := _kaart.distance_to(_lamp + Vector2(0, 10))
	var doel := clampf(1.25 - d / (size.y * 0.24), 0.0, 1.0) if not _achterkant else 0.0
	_licht = lerpf(_licht, doel, 1.0 - exp(-delta * 7.0)) if not _af else 1.0
	if not _neer and not _af and _kaart.distance_to(_thuis) > 1.0 and doel < 0.5: _kaart = _kaart.lerp(_thuis, 1.0 - exp(-delta * 5.0))
	if _licht > 0.86 and not _af:
		_af = true
		_neer = false
		Geluid.speel("vondst", -3.0)
		_weg.show()
	if not _af and _stil > 7.0 and _achterkant: _om()
	if not _af and _stil > 12.0 and not _gezegd and _zegt != "":
		_gezegd = true
		_enzo.zeg(_zegt)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("1d2040"))
	for i in 9:                                                   # het licht van de lantaarn
		var a := 1.0 - i / 9.0
		draw_circle(_lamp, size.y * (0.10 + 0.055 * i) + sin(_t * 2.0 + i) * 2.0, Color(1.0, 0.80, 0.42, 0.05 + 0.05 * a))
	var s := 3.0                                                  # de lantaarn zelf, van dichtbij
	var k := Color("23263f")
	draw_rect(Rect2(_lamp.x - 5 * s, _lamp.y + 22 * s, 10 * s, size.y), k)
	draw_colored_polygon(PackedVector2Array([_lamp + Vector2(-20, -20) * s, _lamp + Vector2(20, -20) * s, _lamp + Vector2(13, 20) * s, _lamp + Vector2(-13, 20) * s]), k)
	draw_colored_polygon(PackedVector2Array([_lamp + Vector2(-17, -18) * s, _lamp + Vector2(17, -18) * s, _lamp + Vector2(11, 18) * s, _lamp + Vector2(-11, 18) * s]), Color("ffe6a0"))
	draw_circle(_lamp, 9 * s + sin(_t * 5.0) * 1.5, Color("fff8dc"))
	draw_rect(Rect2(_lamp.x - s, _lamp.y - 20 * s, 2 * s, 40 * s), k)
	draw_colored_polygon(PackedVector2Array([_lamp + Vector2(-24, -20) * s, _lamp + Vector2(24, -20) * s, _lamp + Vector2(10, -32) * s, _lamp + Vector2(-10, -32) * s]), k)
	draw_rect(Rect2(_lamp.x - 15 * s, _lamp.y + 20 * s, 30 * s, 3 * s), k)
	# het kaartje
	draw_set_transform(_kaart, sin(_t * 1.3) * 0.02 if _neer else 0.0, Vector2(_draai, 1.0))
	var r := Rect2(-_maat * 0.5, _maat)
	draw_rect(Rect2(r.position + Vector2(5, 8), r.size), Color(0, 0, 0, 0.35))
	var papier: Color = Color("f3e9cd").lerp(Color("ffdf9a"), _licht * 0.75)
	draw_rect(r.grow(2), Color("2a1f2b"))
	draw_rect(r, papier)
	for i in int(r.size.x / 14.0): draw_circle(Vector2(r.position.x + 9 + i * 14, r.position.y + 1), 3.2, Color("1d2040"))
	if _achterkant:
		var y := r.position.y + 34.0
		for regel: String in ["Uitgestapt bij de brug. Helder.", "Men kon de sterren tellen …"]:
			_schuin(regel, Vector2(r.position.x + 18.0, y), 16)
			y += 24.0
	else:
		draw_rect(r.grow(-7), Color("b23a34", 0.75), false, 2.0)
		draw_string(Papier.KRANT_VET, r.position + Vector2(18, 30), "MONDINGSE TRAM", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("37333c"))
		draw_string(Papier.KRANT, r.position + Vector2(18, 49), "lijn 2 - naar: De Brug", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("37333c"))
		var m := Vector2(0, r.position.y + r.size.y * 0.69)
		for i in 9: draw_circle(m + Vector2((i - 4) * r.size.x * 0.09, sin(i * 2.3) * 5.0), 8.0 + cos(i * 1.7) * 3.0, Color("b23a34", 0.15 * (1.0 - _licht * 0.6)))
		var fs := 26
		while fs > 12 and Papier.TYP.get_string_size(_tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > r.size.x - 50.0: fs -= 1
		var b := Papier.TYP.get_string_size(_tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(Papier.TYP, m + Vector2(-b * 0.5, fs * 0.35), _tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("a82f2a", clampf(_licht * 1.5 - 0.45, 0.0, 1.0)))
		draw_rect(Rect2(m.x - b * 0.5 - 8.0, m.y - fs * 0.62, b + 16.0, fs * 1.25), Color("a82f2a", clampf(_licht * 1.2 - 0.3, 0.0, 0.9)), false, 2.0)
	draw_set_transform(Vector2.ZERO)
	if not _af and not _neer and _stil > 3.0 and _kaart.distance_to(_thuis) < 2.0:      # een hand doet het voor
		var g := fmod(_stil, 2.6) / 2.0
		if g < 1.0:
			var p := (_thuis + Vector2(0, 20)).lerp(_lamp + Vector2(0, 40), g * g * (3.0 - 2.0 * g))
			draw_circle(p, 13.0, Color("7a5a48", sin(g * PI)))
			draw_circle(p, 11.0, Color("f7cfae", sin(g * PI)))

func _schuin(t: String, waar: Vector2, fs: int) -> void:
	var d := Transform2D(0.0, Vector2(_draai, 1.0), 0.0, _kaart)
	draw_set_transform_matrix(d * Transform2D(Vector2(1, 0), Vector2(-0.2, 1), waar))
	draw_string(Stijl.LEES, Vector2.ZERO, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("2b4673"))
	draw_set_transform(_kaart, 0.0, Vector2(_draai, 1.0))

func _leg_weg() -> void:
	if _sluit: return
	_sluit = true
	klaar.emit({"af": _af})
func terug() -> bool:
	_leg_weg()
	return true
func stand() -> Dictionary: return {"tegenlicht": _licht, "af": _af}
func vlakken() -> Dictionary: return {"kaartje": Rect2(_kaart - Vector2(20, 20), Vector2(40, 40)), "lamp": Rect2(_lamp - Vector2(20, 10), Vector2(40, 40))}
