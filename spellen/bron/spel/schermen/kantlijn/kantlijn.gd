# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## De eerste letters: een advertentie waarvan de regels te netjes onder elkaar staan. Veeg langs de kantlijn naar beneden; elke eerste letter licht op, en onderaan schuiven ze tegen elkaar.
##   await Hoofd.nu.vraag("kantlijn", {"id": "advertentie", "zin": "HET IS EEN TAK", "zegt": "kantlijn"})
var _vel: Vel
var _zin := ""
var _weg := Button.new()
var _neer := false
var _af := false
var _stil := 0.0
var _onder := Control.new()
var _schuif := 0.0
var _gezegd := false
var _zegt := ""
var _klaar := false
var _stilletjes := false                 ## verhaal 2: er wordt niets over gezegd en er licht niets op; je kunt het stuk gewoon weer wegleggen

func begin(g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_zin = str(g["zin"])
	_zegt = str(g.get("zegt", ""))
	_stilletjes = bool(g.get("stil", false))
	var doek := ColorRect.new()
	doek.color = Color(0.1, 0.07, 0.14, 0.72)
	doek.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(doek)
	doek.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vel = Vel.open(str(g["id"]))
	add_child(_vel)
	_onder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_onder.draw.connect(_teken)
	add_child(_onder)
	_onder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_weg.name = "weg"
	_weg.text = "verder"
	_weg.focus_mode = Control.FOCUS_NONE
	_weg.pressed.connect(_leg_weg)
	_weg.visible = _stilletjes
	if _stilletjes: _weg.text = "leg weg"
	add_child(_weg)
	resized.connect(_leg)
	_leg()

func _leg() -> void:
	var v := veilig()
	var b := minf(size.x - 20.0, 480.0)
	_vel.position = Vector2((size.x - b) * 0.5, v.position.y + 12.0)
	_vel.leg(Vector2(b, v.size.y - 190.0))
	_weg.size = Vector2(150, 50)
	_weg.position = Vector2((size.x - 150.0) * 0.5, v.end.y - 58.0)

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION or _af: return
	if e is InputEventScreenTouch and e.index == 0 or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		_neer = e.pressed
		if e.pressed: _veeg(e.position)
	elif (e is InputEventScreenDrag and e.index == 0 or e is InputEventMouseMotion) and _neer: _veeg(e.position)

## De letters gaan een voor een aan, van boven naar beneden, zolang de vinger vlak bij de kantlijn is.
func _veeg(p: Vector2) -> void:
	var q := p - _vel.position
	_stil = 0.0
	if _vel.letters_aan >= _vel.eerste.size(): return
	var r: Rect2 = _vel.eerste[_vel.letters_aan][1]
	if q.x > 90.0 or q.y < r.position.y - 6.0: return
	_vel.letters_aan += 1
	Geluid.toon("tinkel", [0, 2, 4, 5, 7, 9, 11, 12, 14, 16, 17][mini(_vel.letters_aan - 1, 10)], -9.0)
	_vel.queue_redraw()
	if _vel.letters_aan < _vel.eerste.size(): return
	_af = true
	Geluid.speel("vondst")
	if not Hoofd.rust: create_tween().tween_method(func(g: float) -> void:
		_schuif = g
		_onder.queue_redraw(), 0.0, 1.0, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_schuif = 1.0 if Hoofd.rust else 0.0
	_weg.show()

func _process(delta: float) -> void:
	_stil += delta
	if not _af and _stil > 6.0: _onder.queue_redraw()

func _teken() -> void:
	var v := veilig()
	if not _af:
		if _stilletjes: return
		if _stil > 6.0 and not _vel.eerste.is_empty():              # een vinger doet het voor
			var g := fmod(_stil, 2.4) / 1.8
			if g < 1.0:
				var p := _vel.position + Vector2(16.0, lerpf(_vel.eerste[0][1].position.y, _vel.eerste[-1][1].end.y, g))
				_onder.draw_circle(p + Vector2(0, 8), 12.0, Color("f7cfae"))
				_onder.draw_arc(p + Vector2(0, 8), 12.0, 0, TAU, 20, Color("a5322b"), 2.0)
		var t := "Hij schrijft anders nooit zo recht." if _zegt == "" else Zinnen.tekst(_zegt)
		var y := v.end.y - 158.0
		for regel: String in Voorpagina.breek(t, Stijl.LEES, 19, size.x - 48.0):
			_onder.draw_string(Stijl.LEES, Vector2(24, y), regel, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("fbf0d4"))
			y += 26.0
		return
	var fs := 34
	var b := Papier.KOP.get_string_size(_zin, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var x := (size.x - b) * 0.5
	var n := 0
	for i in _zin.length():
		var c := _zin[i]
		if c != " " and n < _vel.eerste.size():
			var van: Vector2 = _vel.position + (_vel.eerste[n][1] as Rect2).position + Vector2(0, 20)
			var naar := Vector2(x, v.end.y - 100.0)
			_onder.draw_string_outline(Papier.KOP, van.lerp(naar, _schuif), c, HORIZONTAL_ALIGNMENT_LEFT, -1, int(lerpf(20.0, fs, _schuif)), 8, Color("2a1f2b"))
			_onder.draw_string(Papier.KOP, van.lerp(naar, _schuif), c, HORIZONTAL_ALIGNMENT_LEFT, -1, int(lerpf(20.0, fs, _schuif)), Color("ffd98a"))
			n += 1
		x += Papier.KOP.get_string_size(c, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x

func _leg_weg() -> void:
	if _klaar: return
	_klaar = true
	klaar.emit({})
func terug() -> bool:
	_leg_weg()
	return true
func stand() -> Dictionary: return {"kantlijn": _vel.letters_aan, "af": _af}
func vlakken() -> Dictionary: return {"vel": Rect2(_vel.position, _vel.size)}      ## voor de proefspeler: op een liggend scherm staat het vel niet links
