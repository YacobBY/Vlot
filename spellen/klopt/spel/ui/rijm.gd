# SPDX-License-Identifier: GPL-3.0-or-later
class_name Rijm
extends Control
## Waar het rijm stopt: twee regels van een gedicht, en het laatste woord laat los en valt van het blad. Het kind zegt welk woord er hoort, of schrijft het met losse letters.
##   var q := Rijm.maak("Toen boog hij over naar de klok,", "en om de klepel kwam een", "doek")      q.geschreven.connect(func(woord): ...)      q.leeg()      await q.goed()
signal geschreven(woord: String)
const LETTERS := "abcdefghijklmnopqrstuvwxyz"       ## een letterbak van zeven breed: zo is elke letter groot genoeg voor een vinger
var boven_ := ""
var onder_ := ""
var fout_ := ""
var woord := ""
var bezig := false
var _papier := Control.new()
var _oor := Button.new()
var _toetsen: Array[Button] = []
var _val := -1.0                         ## zo ver is het woord gevallen; -1 = het hangt nog
var _t := 0.0
var _gloed := 0.0
var onder := 0.0                         ## van deze hoogte af ligt het blad

static func maak(a: String, b: String, fout: String, onder__: float) -> Rijm:
	var r := Rijm.new()
	r.boven_ = a
	r.onder_ = b
	r.fout_ = fout
	r.onder = onder__
	return r

func _ready() -> void:
	name = "rijm"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_papier.mouse_filter = Control.MOUSE_FILTER_STOP
	_papier.draw.connect(_teken)
	add_child(_papier)
	for l in LETTERS: _toets(l, l)
	_toets("wis", "")
	_toets("klaar", "")
	_oor.name = "oor"
	_oor.theme_type_variation = "Rond"
	_oor.focus_mode = Control.FOCUS_NONE
	_oor.pressed.connect(func() -> void: if not Oor.kan(): Oor.probeer(true) elif not Oor.bezig(): _luister())
	_oor.draw.connect(func() -> void:
		var c := _oor.size * 0.5
		var k := Stijl.GELEZEN if Oor.nu == "luistert" else Stijl.RAND
		_oor.draw_arc(c + Vector2(-2, -3), 10.0, -3.6, 0.9, 16, k, 4.0)
		_oor.draw_polyline(PackedVector2Array([c + Vector2(4, 5), c + Vector2(-1, 12), c + Vector2(-7, 11)]), k, 4.0))
	add_child(_oor)
	resized.connect(_leg)
	_leg()

func _toets(naam: String, tekst: String) -> void:
	var b := Button.new()
	b.name = "toets_" + naam
	b.text = tekst
	b.theme_type_variation = "Rond" if naam != "klaar" else ""
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", Stijl.LEES)
	b.add_theme_font_size_override("font_size", 23)
	for s: String in ["normal", "hover", "pressed", "focus"]:
		var v: PixelVak = (b.get_theme_stylebox(s, "Rond" if naam != "klaar" else "Button") if false else PixelVak.maak(Stijl.PAPIER if naam != "klaar" else Stijl.PAARS, Stijl.RAND, Vector2(2, 2), 0 if s == "pressed" else 3, 3))
		b.add_theme_stylebox_override(s, v)
	b.pressed.connect(_op_toets.bind(naam))
	b.draw.connect(func() -> void:
		var c := b.size * 0.5
		if naam == "wis": b.draw_polyline(PackedVector2Array([c + Vector2(9, 0), c + Vector2(-9, 0), c + Vector2(-2, -7), c + Vector2(-9, 0), c + Vector2(-2, 7)]), Stijl.RAND, 3.5)
		elif naam == "klaar": b.draw_polyline(PackedVector2Array([c + Vector2(-9, 0), c + Vector2(-2, 7), c + Vector2(10, -8)]), Stijl.INKT, 4.5))
	_papier.add_child(b)
	_toetsen.append(b)

func _leg() -> void:
	var b := minf(size.x, 480.0)
	_papier.position = Vector2((size.x - b) * 0.5, onder)
	_papier.size = Vector2(b, size.y - onder)
	var hoog := _papier.size.y - Hoofd.randen[3]
	var t := Vector2((b - 12.0) / 7.0, clampf((hoog - 138.0) / 4.0, 46.0, 62.0))
	var y := maxf(134.0, hoog - 4.0 * t.y - 2.0)
	for i in _toetsen.size():
		_toetsen[i].position = Vector2(6.0 + (i % 7) * t.x + 1.5, y + (i / 7) * t.y + 1.0)
		_toetsen[i].size = Vector2(t.x - 3.0, t.y - 3.0)
	_oor.size = Vector2(46, 42)
	_oor.position = _papier.position + Vector2(b - 58.0, 13.0)
	_papier.queue_redraw()

## De letters die je nodig hebt lichten op, een voor een: de eerste die nog niet staat.
var _hulp := ""
func wenk(w: String) -> void: _hulp = w
func _volgende_toets() -> String:
	if _hulp == "": return ""
	if not _hulp.begins_with(woord): return "wis"
	return "klaar" if woord == _hulp else _hulp[woord.length()]

func _process(delta: float) -> void:
	_t += delta
	_gloed = maxf(0.0, _gloed - delta)
	_papier.queue_redraw()

func _teken() -> void:
	var m := _papier.size
	_papier.draw_rect(Rect2(Vector2(-400, 0), m + Vector2(800, 0)), Color("31365a"))
	var help := _volgende_toets()
	for k in _toetsen: if help != "" and k.name == "toets_" + help: _papier.draw_rect(Rect2(k.position, k.size).grow(3.0 + 2.5 * sin(_t * 6.0)), Color("ffc23d"))
	var r := Rect2(8, 10, m.x - 16, 116)
	_papier.draw_rect(Rect2(r.position + Vector2(3, 5), r.size), Color(0.05, 0.03, 0.1, 0.3))
	_papier.draw_rect(r.grow(1.5), Color("7d5c3e"))
	_papier.draw_rect(r, Color("fbefd2").lerp(Color("fff3b0"), minf(1.0, _gloed)))
	for i in 5: _papier.draw_rect(Rect2(r.position.x + 8, r.position.y + 14 + i * 5, r.size.x - 16, 1), Color("e9d6ac"))      # het is muziekpapier
	var f := Stijl.LEES
	var g := 20
	while f.get_string_size(onder_ + "  mmmm.", HORIZONTAL_ALIGNMENT_LEFT, -1, g).x > r.size.x - 20.0 and g > 15: g -= 1
	var x := r.position.x + 12.0
	_papier.draw_string(f, Vector2(x, r.position.y + 62), boven_, HORIZONTAL_ALIGNMENT_LEFT, -1, g, Color("3d3245"))
	var wb := f.get_string_size(boven_.get_slice(" ", boven_.get_slice_count(" ") - 1), HORIZONTAL_ALIGNMENT_LEFT, -1, g).x
	var wa := f.get_string_size(boven_, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x
	_papier.draw_rect(Rect2(x + wa - wb, r.position.y + 67, wb - 4.0, 2.5), Color("c4544a"))      # hierop moet het rijmen
	_papier.draw_string(f, Vector2(x, r.position.y + 94), onder_, HORIZONTAL_ALIGNMENT_LEFT, -1, g, Color("3d3245"))
	var vx := x + f.get_string_size(onder_ + " ", HORIZONTAL_ALIGNMENT_LEFT, -1, g).x
	var breed := maxf(46.0, f.get_string_size(woord, HORIZONTAL_ALIGNMENT_LEFT, -1, g + 2).x + 6.0)
	if _val >= 0.0 or woord != "":
		_papier.draw_rect(Rect2(vx - 2.0, r.position.y + 74, breed, 26), Color("fffdf2") if int(_t * 2.0) % 2 or woord != "" else Color("f6e2ae"))
		_papier.draw_rect(Rect2(vx - 2.0, r.position.y + 99, breed, 2.5), Color("8a5a3c"))
		_papier.draw_string(f, Vector2(vx, r.position.y + 94), woord, HORIZONTAL_ALIGNMENT_LEFT, -1, g + 2, Color("2b62a3"))
	if _val < 1.0 and woord == "":                            # het woord dat niet rijmt wiebelt, laat los en valt
		var v := maxf(0.0, _val)
		var hoek := sin(_t * 9.0) * 0.05 if _val < 0.0 else v * 1.1
		_papier.draw_set_transform(Vector2(vx, r.position.y + 94 + v * v * 300.0), hoek)
		_papier.draw_string(f, Vector2.ZERO, fout_ + ".", HORIZONTAL_ALIGNMENT_LEFT, -1, g, Color("3d3245", 1.0 - v * 0.6))
		_papier.draw_set_transform(Vector2.ZERO)

## Het woord dat niet rijmt laat los.
func val() -> void:
	Geluid.speel("plop_los")
	_val = 0.0
	if Hoofd.rust or not is_inside_tree():
		_val = 1.0
		return
	var t := create_tween()
	t.tween_property(self, "_val", 1.0, 0.7)
	await t.finished
	Geluid.speel("plof", -6.0)
	if Oor.kan(): _luister()

func _op_toets(naam: String) -> void:
	if bezig or _val < 0.0 or Time.get_ticks_msec() < Vinger.doof_tot: return
	Geluid.speel("tik", -8.0)
	if naam == "wis": woord = woord.left(-1)
	elif naam == "klaar":
		if woord.length() >= 2: kies(woord)
	elif woord.length() < 9: woord += naam

func kies(w: String) -> void:
	if bezig: return
	if Oor.bezig(): Oor.stop()
	bezig = true
	woord = w
	geschreven.emit(w)
func leeg() -> void:
	woord = ""
	bezig = false
	if Oor.kan(): _luister()
func goed() -> void:
	_gloed = 2.2
	if not Hoofd.rust and is_inside_tree(): await get_tree().create_timer(1.1).timeout

## Het kind mag het ook gewoon zeggen.
func _luister() -> void:
	var uit := [{}]
	var af := func(u: Dictionary) -> void: uit[0] = u
	Oor.uitslag.connect(af)
	if Oor.luister(PackedStringArray(["sok"]), {"stilteS": 2.5, "maxS": 14.0}) > 0:
		while uit[0].is_empty() and Oor.bezig() and is_inside_tree() and not bezig: await get_tree().process_frame
	Oor.uitslag.disconnect(af)
	if is_inside_tree() and not bezig and not uit[0].is_empty() and int(uit[0]["zinnen"][0]["aantal"]) > 0: kies("sok")
