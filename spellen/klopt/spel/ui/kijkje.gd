# SPDX-License-Identifier: GPL-3.0-or-later
class_name Kijkje
extends Control
## Door een raam naar binnen kijken: een andere plek, in een raamkozijn over het beeld heen. Een tik en het is weer dicht.
##   var k := Kijkje.maak("geitcafe", func(t: Toneel): t.beeld("touw", "touw#1"))      zaak.boven.add_child(k)      await k.dicht
signal dicht()
var toneel := Toneel.new()
var _raam := SubViewport.new()
var _beeld := TextureRect.new()
var _plek := ""
var kier := false                        ## geen raam, maar een kier tussen twee deuren
var _boven := 8.0                        ## vanaf deze rij van de plaat zie je het
var _klaarzet := Callable()
var _vak := Rect2()
var tot := INF                           ## tot hier wordt het beeld donker: wie er praat moet je kunnen lezen

static func maak(plek: String, klaarzet := Callable(), boven_ := 8.0) -> Kijkje:
	var k := Kijkje.new()
	k._boven = boven_
	k._plek = plek
	k._klaarzet = klaarzet
	return k

func _ready() -> void:
	name = "kijkje"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_raam.size = Vector2i(Toneel.MAAT)
	_raam.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_raam.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_raam.gui_disable_input = true
	_raam.add_child(toneel)
	add_child(_raam)
	toneel.zet(_plek)
	if _klaarzet.is_valid(): _klaarzet.call(toneel)
	var a := AtlasTexture.new()
	a.atlas = _raam.get_texture()
	a.region = Rect2(0, Toneel.LUCHT + _boven, 270, 214)
	_beeld.texture = a
	_beeld.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_beeld.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_beeld.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_beeld)
	var lijst := Control.new()
	lijst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lijst.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lijst.draw.connect(_teken.bind(lijst))
	add_child(lijst)
	gui_input.connect(func(e: InputEvent) -> void: if Scherm.is_tik(e): sluit())
	resized.connect(func() -> void:
		_leg()
		lijst.queue_redraw())
	_leg()
	Geluid.speel("luikje_open")
	if Hoofd.rust: return
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.16)
	for c: Control in [_beeld, lijst]:                        # het raam springt open; het donker eromheen blijft waar het is
		c.pivot_offset = _vak.get_center() - c.position
		c.scale = Vector2(0.4, 0.4)
		c.create_tween().tween_property(c, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _leg() -> void:
	var b := minf(size.x - 48.0, 440.0)
	_vak = Rect2((size.x - b) * 0.5, 74.0 + Hoofd.randen[1], b, b * 214.0 / 270.0)
	_beeld.position = _vak.position
	_beeld.size = _vak.size

func _draw() -> void: draw_rect(Rect2(0.0, 0.0, size.x, minf(tot, size.y)), Color(0.10, 0.09, 0.2, 0.45))

func _teken(c: Control) -> void:
	if kier:
		for kant: float in [-1.0, 1.0]:                        # links en rechts een deur, vlak voor je neus
			var b := _vak.size.x * 0.27
			var x := _vak.position.x if kant < 0.0 else _vak.end.x - b
			c.draw_rect(Rect2(x, _vak.position.y, b, _vak.size.y), Color("a9744c"))
			for i in 4: c.draw_rect(Rect2(x + b * i / 4.0, _vak.position.y, 2.5, _vak.size.y), Color("70473a"))
			for i in 9: c.draw_rect(Rect2(x + fmod(i * 37.0, b - 16.0), _vak.position.y + fmod(i * 61.0, _vak.size.y - 6.0), 14.0, 2.0), Color("93623f"))
			c.draw_rect(Rect2(x + b - 7.0 if kant < 0.0 else x, _vak.position.y, 7.0, _vak.size.y), Color("5a3830"))
		c.draw_rect(_vak, Color("5a3830"), false, 5.0)
		return
	var groen := Color("2f7a5c")
	for q: Array in [[12.0, Color("1f4a3c")], [9.0, groen], [3.0, Color("1f4a3c")]]: c.draw_rect(_vak.grow(q[0] * 0.5), q[1], false, q[0])
	c.draw_line(Vector2(_vak.get_center().x, _vak.position.y), Vector2(_vak.get_center().x, _vak.end.y), Color("1f4a3c"), 9.0)
	c.draw_line(Vector2(_vak.get_center().x, _vak.position.y), Vector2(_vak.get_center().x, _vak.end.y), groen, 5.0)
	c.draw_rect(Rect2(_vak.position.x - 14.0, _vak.end.y + 8.0, _vak.size.x + 28.0, 14.0), Color("1f4a3c"))
	c.draw_rect(Rect2(_vak.position.x - 12.0, _vak.end.y + 9.0, _vak.size.x + 24.0, 9.0), Color("4a9a78"))
	for i in 3: c.draw_line(_vak.position + Vector2(20.0 + i * 12.0, 60.0 + i * 4.0), _vak.position + Vector2(50.0 + i * 12.0, 16.0), Color(1, 1, 1, 0.16), 5.0)      # het is glas

func sluit() -> void:
	if is_queued_for_deletion(): return
	Geluid.speel("luikje_dicht")
	dicht.emit()
	queue_free()
