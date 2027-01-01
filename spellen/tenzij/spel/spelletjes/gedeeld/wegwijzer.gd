# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## De wegwijzer: een paal op het plein voor de poort, met een bord per spelletje. Een spelletje dat er nog niet is, heeft ook geen bord.
signal gekozen(naam: String)
signal weg()
const Pop := preload("pop.gd")
const Spelbasis := preload("spelbasis.gd")
const Plek := preload("plek.gd")
const Ballon := preload("ballon.gd")
const SPUL := Pop.SPUL
const PRENT := {"mits": "paraplu", "sluizenvaart": "boot", "raaf": "op_vergiet", "dubbelzin": "verrekijker"}
const KLEUR := {"mits": Color("ffe9a0"), "sluizenvaart": Color("b5d8f2"), "raaf": Color("dacbf0"), "dubbelzin": Color("c2e8d6")}
var _borden: Array[Button] = []
var _kunst := Node2D.new()
var _terug: Button
var _t := 0.0
var _wie: Array = []
var _plek := Plek.new("stadspoort", 100.0)
var _ballon: Control

## Ook hier doet iedereen iets terug.
func _gui_input(e: InputEvent) -> void:
	if not Scherm.is_tik(e): return
	if is_instance_valid(_ballon): _ballon.queue_free()
	var p := Pop.onder(self, get_global_transform() * e.position)
	if p == null:
		_plek.tik(_kunst.get_transform().affine_inverse() * e.position)
		return
	p.prik()
	_ballon = Ballon.new(p.grapje(), func() -> Vector2: return _kunst.get_transform() * Vector2(p.vlak().get_center().x, p.vlak().position.y + 6.0), 230.0, 18)
	_ballon.z_index = 1100
	add_child(_ballon)

func begin(lijst: Array) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_kunst)
	_plek.leg(_kunst, 0)
	for q: Array in [["vlag", 1, ""], ["bel", 1, ""], ["poort", 1, ""], ["duif", 2, ""]]: _plek.zet(_kunst, q[0], q[1], q[2])
	for q: Array in [["wezel", 74, 412, 0], ["raaf", 226, 410, 3]]:
		var p := Pop.maak(q[0], Vector2(q[1], q[2]), q[3])
		_kunst.add_child(p)
		_wie.append(p)
	for s: Array in lijst:
		if not ResourceLoader.exists("res://spelletjes/%s/%s.tscn" % [s[0], s[0]]): continue
		var b := Button.new()
		b.name = "spel_" + s[0]
		b.flat = true
		for st: String in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		b.focus_mode = Control.FOCUS_NONE
		b.z_index = 1000
		b.set_meta("tekst", s[1])
		b.set_meta("naam", s[0])
		b.pressed.connect(func() -> void:
			Geluid.speel("kies")
			gekozen.emit(s[0]))
		b.draw.connect(_teken_bord.bind(b, _borden.size()))
		b.button_down.connect(b.queue_redraw)
		b.button_up.connect(b.queue_redraw)
		add_child(b)
		_borden.append(b)
	_terug = Button.new()
	_terug.name = "terug"
	_terug.theme_type_variation = "Rond"
	_terug.z_index = 1000
	_terug.focus_mode = Control.FOCUS_NONE
	_terug.pressed.connect(func() -> void:
		Geluid.speel("tik")
		weg.emit())
	_terug.draw.connect(func() -> void: Spelbasis.pijl(_terug, -1))
	add_child(_terug)
	resized.connect(_leg)
	Hoofd.nu.randen_veranderd.connect(_leg)
	_leg()
	Geluid.sfeer("wind")

func terug_van_spel() -> void:
	Geluid.sfeer("wind")
	_wie[0].doe("blij", 1200)

func _leg() -> void:
	if size.x < 50.0: return
	var f := maxf(size.x / 270.0, size.y / 430.0)
	_kunst.scale = Vector2(f, f)
	_kunst.position = Vector2((size.x - 270.0 * f) * 0.5, size.y - 430.0 * f)
	var half := size.x / f * 0.5                                  # op een lange telefoon valt er links en rechts iets weg: zij blijven in beeld
	_wie[0].position.x = 135.0 - half + maxf(36.0, 84.0 / f)
	_wie[1].position.x = 135.0 + half - 27.0
	var n := _borden.size()
	var b := minf(size.x - 56.0, 360.0)
	var h := 76.0
	var tussen := 12.0
	var boven := Hoofd.randen[1] + maxf(64.0, (size.y * 0.80 - n * (h + tussen)) * 0.5)
	for i in n:
		_borden[i].size = Vector2(b, h)
		_borden[i].position = Vector2(size.x * 0.5 - b * 0.5 + (10.0 if i % 2 == 0 else -10.0), boven + i * (h + tussen))
	_terug.position = Vector2(10.0 + Hoofd.randen[0], size.y - Hoofd.randen[3] - 58.0)
	_terug.size = Vector2(50, 50)
	queue_redraw()
	_paal.queue_redraw()

var _paal := Node2D.new()
func _ready() -> void:
	_paal.z_index = 990
	_paal.draw.connect(func() -> void:
		if _borden.is_empty(): return
		var x := size.x * 0.5
		var y0: float = _borden[0].position.y - 24.0
		var y1 := size.y - 40.0 * _kunst.scale.y
		_paal.draw_rect(Rect2(x - 10, y0, 20, y1 - y0), Color("4a3134"))
		_paal.draw_rect(Rect2(x - 7, y0 + 3, 14, y1 - y0 - 5), Color("94674e"))
		_paal.draw_rect(Rect2(x + 2, y0 + 3, 5, y1 - y0 - 5), Color("b2805d"))
		_paal.draw_rect(Rect2(x - 13, y0 - 6, 26, 9), Color("4a3134"))
		_paal.draw_rect(Rect2(x - 10, y0 - 3, 20, 4), Color("f3b947")))
	add_child(_paal)

func _process(delta: float) -> void:
	_t += delta
	for b in _borden: b.queue_redraw()

func _teken_bord(b: Button, i: int) -> void:
	var s := b.size
	var in_ := 2.0 if b.button_pressed else 0.0
	var wieg := sin(_t * 1.3 + i * 1.7) * 1.2 if not Hoofd.rust else 0.0
	var rechts := i % 2 == 0
	var vorm := func(g: float) -> PackedVector2Array:
		var p := PackedVector2Array([Vector2(g, g), Vector2(s.x - 30.0 - g * 0.4, g), Vector2(s.x - g * 1.5, s.y * 0.5 - 3.0), Vector2(s.x - 30.0 - g * 0.4, s.y - 6.0 - g), Vector2(g, s.y - 6.0 - g)])
		if not rechts: for k in p.size(): p[k].x = s.x - p[k].x
		for k in p.size(): p[k] += Vector2(0, in_ + wieg)
		return p
	var onder: PackedVector2Array = vorm.call(0.0)
	for k in onder.size(): onder[k].y += 5.0
	b.draw_colored_polygon(onder, Color(0.2, 0.16, 0.3, 0.35))
	b.draw_colored_polygon(vorm.call(0.0), Color("4a3134"))
	b.draw_colored_polygon(vorm.call(4.0), Color("b98b62"))
	b.draw_colored_polygon(vorm.call(7.0), KLEUR[b.get_meta("naam")])
	var q := Platen.plaat(SPUL, PRENT[b.get_meta("naam")])
	var m := q.tex.get_size()
	m *= minf(44.0 / m.y, 50.0 / m.x)
	var px := 20.0 if rechts else s.x - 20.0 - m.x
	b.draw_texture_rect(q.tex, Rect2(Vector2(px, (s.y - 6.0 - m.y) * 0.5 + in_ + wieg), m), false)
	var tx := px + m.x + 12.0 if rechts else 36.0
	var breed := s.x - m.x - 70.0
	b.draw_string(Stijl.KNOP, Vector2(tx, s.y * 0.5 + 5.0 + in_ + wieg), b.get_meta("tekst"), HORIZONTAL_ALIGNMENT_LEFT if rechts else HORIZONTAL_ALIGNMENT_RIGHT, breed, 22, Stijl.INKT)

func vlakken() -> Dictionary: return {}
