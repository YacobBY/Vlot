# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Een stuk lezen, over de plek heen: het papier komt naar je toe, je slaat het om, en je legt het weer weg.   await Hoofd.nu.vraag("lees", {"id": "gastenboek"})
const KLEIN := ["huib", "siem", "siemnat", "moeder", "kaartje", "stempel", "bon", "krant", "briefje", "groen", "meeuw", "krijt"]
var _vel: Vel
var _doek := ColorRect.new()
var _band := ColorRect.new()          ## onder het vel: daar schemerden de ballon en de knop van de plek door, half onder 'leg weg'
var _weg := Button.new()
var _begin := Vector2.ZERO
var _klaar := false

func begin(g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_doek.color = Color(0.1, 0.07, 0.14, 0.62)
	_doek.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_doek)
	_doek.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_band.color = Color(0.1, 0.07, 0.14, 0.9)
	_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_band)
	_vel = Vel.open(str(g["id"]), g.get("stuk", {}))
	_vel.hoogst = 23.0 if not _vel.soort in KLEIN else 24.0      # hier hoef je niet te knippen: korte stukken mogen groter
	add_child(_vel)
	_weg.name = "weg"
	_weg.text = "leg weg"
	_weg.focus_mode = Control.FOCUS_NONE
	_weg.add_theme_font_size_override("font_size", 19)
	_weg.pressed.connect(_leg_weg)
	add_child(_weg)
	resized.connect(_leg)
	_leg()
	if Hoofd.rust: return
	var naar := _vel.position
	_vel.position = naar + Vector2(0, size.y * 0.8)
	_vel.rotation = 0.12
	var t := _vel.create_tween().set_parallel()
	t.tween_property(_vel, "position", naar, 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(_vel, "rotation", 0.0, 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _leg() -> void:
	var v := veilig()
	var b := minf(size.x - 20.0, 540.0)
	_weg.reset_size()
	_weg.size = Vector2(150, 50)
	_weg.position = Vector2((size.x - 150.0) * 0.5, v.end.y - 62.0)
	_band.position = Vector2(0, _weg.position.y - 12.0)
	_band.size = Vector2(size.x, size.y - _band.position.y)
	_vel.position = Vector2((size.x - b) * 0.5, v.position.y + 14.0)
	var hoog := _weg.position.y - 12.0 - _vel.position.y
	_vel.leg(Vector2(b, hoog))
	if (_vel.soort in KLEIN or int(_vel.stuk.get("hoofdstuk", 0)) > 5) and _vel.aantal() == 1 and _vel.hoog_nodig() < hoog * 0.72:      # een briefje van twee regels is geen heel vel
		_vel.leg(Vector2(b, maxf(_vel.hoog_nodig(), 130.0)))
		_vel.position.y += (hoog - _vel.size.y) * 0.38

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch and e.index == 0 or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if e.pressed: _begin = e.position
		elif e.position.distance_to(_begin) < 12.0 and _vel.hoek_vlak().grow(8.0).has_point(e.position - _vel.position): _sla_om()
		elif _begin.x - e.position.x > 60.0: _sla_om()

func _sla_om() -> void:
	if _vel.aantal() < 2: return
	Geluid.speel("blad", -4.0)
	_vel.pagina = (_vel.pagina + 1) % _vel.aantal()
	_vel.queue_redraw()

func _leg_weg() -> void:
	if _klaar: return
	_klaar = true
	Geluid.speel("papier", -6.0)
	if not Hoofd.rust:
		var t := _vel.create_tween()
		t.tween_property(_vel, "position:y", size.y + 20.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await t.finished
	klaar.emit({})
func terug() -> bool:
	_leg_weg()
	return true
func stand() -> Dictionary: return {"lees": _vel.id, "pagina": _vel.pagina, "van": _vel.aantal()}
func vlakken() -> Dictionary: return {"hoek": Rect2(_vel.position + _vel.hoek_vlak().position, _vel.hoek_vlak().size)} if _vel.aantal() > 1 else {}
