# SPDX-License-Identifier: GPL-3.0-or-later
class_name Kaart
extends Control
## Het hoofdstuk is uit: een kaart uit het dossier, met een stempel erop, en de keus om verder te gaan of te stoppen.
##   var k := Kaart.maak(2)      k.gekozen.connect(func(nr): ...)     nr = het volgende hoofdstuk, of 0 = genoeg voor nu
signal gekozen(nr: int)
const NAMEN: Array[String] = ["De bekentenissen", "Geit", "Bever", "Luiaard en de dichter", "De klok",
	"Een bladzij per persoon", "Iedereen gelijk", "De volgorde", "De laatste bladzij", "Aan",
	"Precies hetzelfde", "Het gat", "De fontein", "De schuur", "Klopt"]
var _nr := 1
var _vak := Control.new()
var _verder := Button.new()
var _stop := Button.new()
var _stempel := 0.0

static func maak(nr: int) -> Kaart:
	var k := Kaart.new()
	k._nr = nr
	return k

func _ready() -> void:
	name = "kaart"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_vak.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vak.draw.connect(_teken)
	add_child(_vak)
	var volgende := _nr + 1 if Hoofd.is_er(_nr + 1) else 0
	_verder.name = "verder"
	_verder.text = "Zaak gesloten" if volgende == 0 else "De volgende zaak" if _uit() else "Verder"
	_verder.focus_mode = Control.FOCUS_NONE
	_verder.pressed.connect(_kies.bind(volgende))
	_stop.name = "stop"
	_stop.text = "Genoeg voor nu"
	_stop.theme_type_variation = "Zacht"
	_stop.focus_mode = Control.FOCUS_NONE
	_stop.visible = volgende > 0
	_stop.pressed.connect(_kies.bind(0))
	for b: Button in [_verder, _stop]: _vak.add_child(b)
	resized.connect(_leg)
	_leg()
	Geluid.speel("papier")
	var naar := _vak.position
	_vak.position.y = size.y
	var t := create_tween()
	t.tween_property(_vak, "position", naar, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.25)
	t.tween_callback(func() -> void: Geluid.speel("stempel"))
	t.tween_property(self, "_stempel", 1.0, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _uit() -> bool: return _nr % Hoofd.PER_ZAAK == 0      ## dit was het laatste hoofdstukje van de zaak

func _kies(nr: int) -> void:
	Geluid.speel("blad")
	gekozen.emit(nr)

func _leg() -> void:
	var b := minf(size.x - 40.0, 380.0)
	_vak.size = Vector2(b, 262.0)
	_vak.position = Vector2((size.x - b) * 0.5, (size.y - 262.0) * 0.42)
	_vak.pivot_offset = _vak.size * 0.5
	_verder.size = Vector2(b - 48.0, 54)
	_verder.position = Vector2(24, 140.0)
	_stop.size = Vector2(b - 48.0, 46)
	_stop.position = Vector2(24, 202.0)
	_vak.queue_redraw()
	queue_redraw()

func _process(_d: float) -> void: _vak.queue_redraw()
func _draw() -> void: draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.09, 0.2, 0.5))

func _teken() -> void:
	var m := _vak.size
	_vak.draw_rect(Rect2(Vector2(5, 7), m), Color(0.05, 0.03, 0.1, 0.35))
	_vak.draw_rect(Rect2(Vector2.ZERO, m).grow(2.0), Color("6b4630"))
	_vak.draw_rect(Rect2(Vector2.ZERO, m), Color("e6b566"))
	_vak.draw_rect(Rect2(16, 16, m.x - 32, 108), Color("9a7650"))
	_vak.draw_rect(Rect2(17.5, 17.5, m.x - 35, 105), Color("fff6df"))
	for i in 3: _vak.draw_rect(Rect2(28, 88 + i * 11, m.x - 56 - i * 30, 2), Color("dcc59a"))
	_vak.draw_string(Stijl.LEES, Vector2(28, 44), "Zaak %d, hoofdstuk %d" % [(_nr - 1) / Hoofd.PER_ZAAK + 1, (_nr - 1) % Hoofd.PER_ZAAK + 1], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("8a6a48"))
	_vak.draw_string(Stijl.LEES_VET, Vector2(28, 72), NAMEN[_nr - 1], HORIZONTAL_ALIGNMENT_LEFT, m.x - 56, 21, Color("3d3245"))
	if _stempel <= 0.0: return
	_vak.draw_set_transform(Vector2(m.x - 88, 96), -0.16, Vector2.ONE * (2.2 - 1.2 * _stempel))
	var rood := Color("b9382e", 0.85 * _stempel)
	_vak.draw_rect(Rect2(-54, -18, 108, 34), rood, false, 3.5)
	_vak.draw_string(Stijl.KNOP, Vector2(-45, 8), "GESLOTEN" if _uit() else "GELEZEN", HORIZONTAL_ALIGNMENT_LEFT, 92, 18 if _uit() else 20, rood)
	_vak.draw_set_transform(Vector2.ZERO)
