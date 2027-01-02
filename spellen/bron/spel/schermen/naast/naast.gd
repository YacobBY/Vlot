# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Twee bladzijden naast elkaar (op een telefoon onder elkaar), en in allebei staat precies dezelfde zin. Het kind tikt hem aan, in het ene en in het andere dagboek. Blijft het stil, dan licht hij in allebei heel even op.
##   await Hoofd.nu.vraag("naast", {"a": "huib_blad", "b": "siem_blad", "begin": "Dinsdagnacht", "zegt": "dezelfde_zin"})
const WACHT := 9.0
var _vellen: Array[Vel] = []
var _goed: Array[int] = [-1, -1]         ## welke alinea het is, in elk vel
var _weg := Button.new()
var _onder := Label.new()
var _enzo := EnzoZegt.new()
var _stil := 0.0
var _t := 0.0
var _af := false
var _sluit := false
var _zegt := ""

func begin(g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_zegt = str(g.get("zegt", ""))
	var hout := TextureRect.new()
	hout.texture = load("res://beeld/krant/bureau.png")
	hout.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	hout.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hout)
	hout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for k: String in ["a", "b"]:
		var v := Vel.open(str(g[k]))
		v.laagst = 11.5
		v.hoogst = 19.0
		_vellen.append(v)
		add_child(v)
		var i := 0
		for regel: String in v.stuk["tekst"]:
			if regel.begins_with(str(g["begin"])): _goed[_vellen.size() - 1] = i
			i += 1
	_onder.text = "Eén zin staat er twee keer. Tik hem aan."
	_onder.add_theme_font_override("font", Stijl.LEES_VET)
	_onder.add_theme_font_size_override("font_size", 18)
	_onder.add_theme_color_override("font_color", Color("fbf0d4"))
	_onder.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_onder.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_onder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_onder)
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
	var ruim := size.x > size.y * 0.95
	var hoog := v.size.y - 78.0
	for i in 2:
		var q := _vellen[i]
		if ruim:
			var b := (size.x - 30.0) * 0.5
			q.position = Vector2(10.0 + i * (b + 10.0), v.position.y + 8.0)
			q.leg(Vector2(b, hoog))
		else:
			var b := minf(size.x - 18.0, 540.0)
			var h := (hoog - 8.0) * (0.46 if i == 0 else 0.54)
			q.position = Vector2((size.x - b) * 0.5 + (-3.0 if i == 0 else 3.0), v.position.y + 6.0 + i * ((hoog - 8.0) * 0.46 + 8.0))
			q.leg(Vector2(b, h))
	var hint := "Eén zin staat er twee keer. Tik hem aan."          # op een telefoon past dat niet op een regel: het liep achter Enzo langs het scherm af
	_onder.text = hint if Stijl.LEES_VET.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x <= size.x - 84.0 else hint.replace(". ", ".\n")
	_onder.reset_size()
	_onder.size = Vector2(size.x - 84.0, 56)
	_onder.position = Vector2(8, v.end.y - 64.0)
	_weg.size = Vector2(150, 50)
	_weg.position = Vector2((size.x - 150.0) * 0.5, v.end.y - 58.0)
	_enzo.leg(Vector2(size.x - 38.0, v.end.y - 80.0), Rect2(12.0, v.end.y - 168.0, size.x - 92.0, 92.0))

func _gui_input(e: InputEvent) -> void:
	if not is_tik(e) or _af: return
	accept_event()
	_stil = 0.0
	for i in 2:
		var v := _vellen[i]
		var n := v.woord_op(e.position - v.position, true)
		if n < 0 or not Rect2(v.position, v.size).has_point(e.position): continue
		var al := int(v.woorden[n]["al"])
		if al == _goed[i]:
			if v.merk == al and v.merk_op >= 1.0: return
			v.merk = al
			v.merk_op = 1.0
			v.queue_redraw()
			Geluid.speel("stift", -4.0)
			_kijk()
		else:                                                    # een andere zin: die licht even op, en gaat weer uit
			Geluid.speel("tik", -8.0)
			if v.merk == _goed[i] and v.merk_op >= 1.0: return
			v.merk = al
			v.merk_op = 0.5
			v.queue_redraw()
			create_tween().tween_callback(func() -> void: if is_instance_valid(v) and v.merk == al and v.merk_op < 1.0:
				v.merk = -1
				v.queue_redraw()).set_delay(0.5)

func _gevonden(i: int) -> bool: return _vellen[i].merk == _goed[i] and _vellen[i].merk_op >= 1.0
func _kijk() -> void:
	if not _gevonden(0) or not _gevonden(1) or _af: return
	_af = true
	_onder.hide()
	Geluid.speel("vondst", -3.0)
	_enzo.schrik()
	if _zegt != "": await _enzo.zeg(_zegt)
	if is_inside_tree(): _weg.show()

func _process(delta: float) -> void:
	_t += delta
	_stil += delta
	if _af: return
	var licht := fmod(_stil, 5.0) < 1.3 and _stil > WACHT       # blijft het stil, dan licht hij in allebei heel even op
	for i in 2: if not _gevonden(i) and (licht or _vellen[i].merk == _goed[i]):
		_vellen[i].merk = _goed[i] if licht else -1
		_vellen[i].merk_op = 0.55 * sin(fmod(_stil, 5.0) / 1.3 * PI) if licht else 0.99
		_vellen[i].queue_redraw()

func _leg_weg() -> void:
	if _sluit: return
	_sluit = true
	klaar.emit({})
func terug() -> bool:
	_leg_weg()
	return true
func stand() -> Dictionary: return {"naast": int(_gevonden(0)) + int(_gevonden(1)), "af": _af}
func vlakken() -> Dictionary:
	var uit := {}
	for i in 2: for n in _vellen[i].woorden.size(): if int(_vellen[i].woorden[n]["al"]) == _goed[i]:
		uit["zin:%d" % i] = Rect2(_vellen[i].position + _vellen[i].woorden[n]["r"].position, _vellen[i].woorden[n]["r"].size)
		break
	return uit
