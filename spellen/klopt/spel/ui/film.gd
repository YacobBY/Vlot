# SPDX-License-Identifier: GPL-3.0-or-later
class_name Film
extends Control
## Zo was het: het kind legt stroken in een rij van zes, en de film speelt precies wat er ligt, ook als het onzin is. Bovenin staat de plek (ui/doek.gd) als filmbeeld; hier staan de rij en de stroken.
##   var f := Film.maak([{"id": "twaalf", "t": "Vannacht om twaalf kwam iemand langs.", "kapot": false}, ...], onder)
##   f.gelegd.connect(func(id): ...)   een strook kwam in de rij: speel hem      f.speel.connect(...)   alles achter elkaar
##   f.rij                              wat er nu ligt                            f.toon_bezig(2)        dit vakje speelt nu      f.springt(3)   hier verspringt het
signal gelegd(id: String)
signal speel()
const AANTAL := 6
var rij: Array[String] = []
var bezig := false:
	set(w):
		bezig = w
		_knop.disabled = w or rij.is_empty()
		for s: Strook in _stroken.values(): s.mouse_filter = Control.MOUSE_FILTER_IGNORE if w else Control.MOUSE_FILTER_PASS
var onder := 264.0
var _alle: Array = []
var _stroken := {}                       ## id -> Strook
var _vakken: Array[Button] = []
var _rol := ScrollContainer.new()
var _lijst := Control.new()
var _knop := Button.new()
var _nu := -1
var _mis := -1
var _t := 0.0
var _goud := 0.0

static func maak(alle: Array, onder_: float) -> Film:
	var f := Film.new()
	f._alle = alle
	f.onder = onder_
	return f

func _ready() -> void:
	name = "film"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in AANTAL:
		var b := Button.new()
		b.name = "vak%d" % (i + 1)
		b.focus_mode = Control.FOCUS_NONE
		b.theme_type_variation = "Rond"
		b.draw.connect(_teken_vak.bind(b, i))
		b.pressed.connect(func() -> void: if not bezig and i < rij.size(): haal_uit(i))
		add_child(b)
		_vakken.append(b)
	_knop.name = "speelfilm"
	_knop.focus_mode = Control.FOCUS_NONE
	_knop.disabled = true
	_knop.draw.connect(func() -> void:
		var c := _knop.size * 0.5
		_knop.draw_colored_polygon(PackedVector2Array([c + Vector2(-8, -12), c + Vector2(13, 0), c + Vector2(-8, 12)]), Stijl.INKT if not _knop.disabled else Color(Stijl.INKT, 0.35)))
	_knop.pressed.connect(func() -> void: if not bezig: speel.emit())
	add_child(_knop)
	_rol.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_rol.scroll_deadzone = 8
	add_child(_rol)
	_rol.add_child(_lijst)
	for q: Dictionary in _alle:
		var s := Strook.maak(str(q["t"]), 0, _breed())
		s.kapot = bool(q.get("kapot", false))
		s.filter = Control.MOUSE_FILTER_PASS
		s.mouse_filter = Control.MOUSE_FILTER_PASS
		s.gui_input.connect(func(e: InputEvent) -> void: _op_strook(e, str(q["id"])))
		_lijst.add_child(s)
		_stroken[q["id"]] = s
	resized.connect(_leg)
	_leg()
	Geluid.speel("papier")

func _breed() -> float: return minf(size.x - 22.0, 470.0) if size.x > 50.0 else 338.0

func _leg() -> void:
	var b := minf(size.x, 480.0)
	var x := (size.x - b) * 0.5 + 6.0
	var breed := (b - 12.0 - 56.0 - 4.0) / AANTAL
	for i in AANTAL:
		_vakken[i].position = Vector2(x + i * breed, onder + 7.0)
		_vakken[i].size = Vector2(breed - 4.0, 50.0)
	_knop.position = Vector2(x + AANTAL * breed + 2.0, onder + 5.0)
	_knop.size = Vector2(56, 52)
	_rol.position = Vector2(0, onder + 64.0)
	_rol.size = Vector2(size.x, size.y - onder - 64.0 - Hoofd.randen[3])
	var y := 5.0
	for q: Dictionary in _alle:
		var s: Strook = _stroken[q["id"]]
		s.visible = not q["id"] in rij
		if not s.visible: continue
		if s.maat_ != 17: s.zet_maat(17)
		s.position = Vector2((size.x - s.size.x) * 0.5, y)
		y += s.size.y + 5.0
	_lijst.custom_minimum_size = Vector2(size.x, y + 6.0)
	queue_redraw()
	for v in _vakken: v.queue_redraw()

var _druk := Vector2.INF
var _vinger := Vinger.new()
var _rolde := 0
func strook_vlakken() -> Dictionary:
	var uit := {}
	for id: String in _stroken: if not id in rij: uit["film_" + id] = _stroken[id].get_global_rect()
	return uit
func _op_strook(e: InputEvent, id: String) -> void:
	var w := _vinger.wat(e)
	if bezig or not w in ["neer", "op"]: return
	if w == "neer":
		_druk = e.position
		_rolde = _rol.scroll_vertical
	elif _druk != Vector2.INF:
		var ver: float = _druk.distance_to(e.position)
		_druk = Vector2.INF
		if ver < 14.0 and absi(_rol.scroll_vertical - _rolde) < 6: leg_neer(id)      # anders schoof het kind de lijst

## De strook vliegt naar het eerste lege vakje, en speelt meteen.
func leg_neer(id: String) -> void:
	if bezig or id in rij or not _stroken.has(id): return
	if rij.size() >= AANTAL:
		Geluid.speel("rekt", -8.0)
		return
	bezig = true
	_mis = -1
	var s: Strook = _stroken[id]
	Geluid.speel("blad")
	if not Hoofd.rust and is_inside_tree():
		var k := Strook.maak(s.tekst, 0, s.breed)
		k.kapot = s.kapot
		k.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(k)
		k.global_position = s.global_position
		s.modulate.a = 0.0
		var v := _vakken[rij.size()]
		var t := create_tween().set_parallel()
		t.tween_property(k, "position", v.position + v.size * 0.5 - k.size * 0.5, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		t.tween_property(k, "scale", Vector2(0.14, 0.4), 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		await t.finished
		k.queue_free()
		s.modulate.a = 1.0
	rij.append(id)
	_leg()
	Geluid.speel("klik")
	gelegd.emit(id)

func haal_uit(i: int) -> void:
	_mis = -1
	rij.remove_at(i)
	Geluid.speel("blad")
	bezig = false
	_leg()

func toon_bezig(i: int) -> void:
	_nu = i
	for v in _vakken: v.queue_redraw()
func springt(i: int) -> void:
	_mis = i
	for v in _vakken: v.queue_redraw()
	Geluid.speel("knip")
func goud() -> void: _goud = 2.0
func wenk(id: String) -> void:
	if not _stroken.has(id) or id in rij or Hoofd.rust: return
	var s: Strook = _stroken[id]
	_rol.ensure_control_visible(s)
	var t := create_tween()
	for n in 2:
		t.tween_property(s, "position:x", s.position.x + 15.0, 0.18).set_trans(Tween.TRANS_SINE)
		t.tween_property(s, "position:x", s.position.x, 0.24).set_trans(Tween.TRANS_SINE)

func _process(delta: float) -> void:
	_t += delta
	_goud = maxf(0.0, _goud - delta)
	if _nu >= 0 or _mis >= 0 or _goud > 0.0:
		for v in _vakken: v.queue_redraw()
		queue_redraw()

## Links en rechts van het beeld loopt een filmstrook met gaatjes.
func _draw() -> void:
	draw_rect(Rect2(0, onder, size.x, size.y - onder), Color("31365a"))
	draw_rect(Rect2(0, onder, size.x, 3.0), Color("1f2340"))
	var b := zijkant
	if b > 4.0:
		for kant in 2:
			var x := 0.0 if kant == 0 else size.x - b
			draw_rect(Rect2(x, 0, b, onder), Color("241f2e"))
			var n := int(onder / 26.0) + 2
			for i in n:
				var y := i * 26.0 - fmod(_t * (60.0 if _nu >= 0 else 0.0), 26.0)
				if y + 13.0 > onder: continue
				draw_rect(Rect2(x + b * 0.5 - 8.0, maxf(0.0, y), 16.0, 13.0), Color("f3e2bd").lerp(Color("ffd76a"), minf(1.0, _goud)))
var zijkant := 0.0

func _teken_vak(b: Button, i: int) -> void:
	var m := b.size
	var c := m * 0.5
	if i == _nu: b.draw_rect(Rect2(Vector2(-2, -2), m + Vector2(4, 4)), Color("ffc23d"), false, 4.0)
	if i == _mis: b.draw_rect(Rect2(Vector2(-2, -2), m + Vector2(4, 4)), Color("c4544a", 0.55 + 0.45 * sin(_t * 8.0)), false, 4.0)
	if i >= rij.size():
		var t := str(i + 1)
		b.draw_string(Stijl.LEES, Vector2(c.x - 5.0, c.y + 8.0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(Stijl.RAND, 0.45))
		return
	_plaatje(b, c, rij[i])

## Een klein plaatje per strook: zo zie je in de rij wat er ligt.
func _plaatje(b: Button, c: Vector2, id: String) -> void:
	var k := Color("4b4568")
	match id:
		"twaalf":
			b.draw_arc(c, 15.0, 0.0, TAU, 26, k, 2.5)
			b.draw_line(c, c + Vector2(0, -11), k, 3.0)
			b.draw_line(c, c + Vector2(0, -7), k, 5.0)
		"boven", "tik", "bever":
			for n in 4: b.draw_rect(Rect2(c.x - 17.0 + n * 8.0, c.y + 12.0 - n * 8.0, 8.5, 4.0), Color("a8713f"))
			if id == "bever":
				b.draw_circle(c + Vector2(2, -8), 7.0, Color("8a5a3c"))
				return
			var op := -1.0 if id == "boven" else 1.0
			b.draw_line(c + Vector2(-9, -2.0 - op * 9.0 - 6.0), c + Vector2(-9, -2.0 + op * 9.0 - 6.0), k, 3.0)
			b.draw_polyline(PackedVector2Array([c + Vector2(-14, -8.0 + op * 3.0), c + Vector2(-9, -8.0 + op * 9.0), c + Vector2(-4, -8.0 + op * 3.0)]), k, 3.0)
		"wacht": for n in 3: b.draw_circle(c + Vector2(-10 + n * 10, 0), 3.5, k)
		"boink":
			b.draw_colored_polygon(PackedVector2Array([c + Vector2(-5, -13), c + Vector2(5, -13), c + Vector2(13, 9), c + Vector2(-13, 9)]), Color("d99a3c"))
			b.draw_circle(c + Vector2(0, 12), 4.0, k)
		"sok", "geit", "meeuw":
			var q := Platen.plaat("klopt", {"sok": "sok", "geit": "touw_eind", "meeuw": "wijzer_lucht"}[id])
			var f := minf(34.0 / q.maat().x, 36.0 / q.maat().y)
			b.draw_texture_rect(q.tex, Rect2(c - q.maat() * f * 0.5, q.maat() * f), false)
