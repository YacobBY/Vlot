# SPDX-License-Identifier: GPL-3.0-or-later
class_name Stapel
extends Control
## Vijf keer hetzelfde blad. Het kind sleept (of tikt) ze op elkaar; ligt alles op de stapel, dan gaat hij tegen het licht, en staat elke letter precies op dezelfde plek.
##   var s := Stapel.maak(["geit", "hamster", "meeuw", "wolf", "reiger@kettingsok"])      s.klaar.connect(f)      await s.weg()
signal klaar()
const REGELS: Array[String] = ["Uitleg bij gisteren", "Stap 1: Gisteren is er", "niets ge gebeurd.", "Stap 2: Ik ben nergens", "geweest."]
var bezig := false                       ## er praat iemand
var _van: Array = []
var _bladen: Array = []                  ## [{"p", "hoek", "ligt", "wie"}]
var _pak := -1
var _vinger := Vinger.new()
var _van_p := Vector2.ZERO
var _sleept := false
var _licht := 0.0
var _t := 0.0
var _uit := 0.0

static func maak(van: Array) -> Stapel:
	var s := Stapel.new()
	s._van = van
	return s

func _ready() -> void:
	name = "stapel"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	for i in _van.size(): _bladen.append({"p": Vector2.ZERO, "hoek": [-0.16, 0.12, -0.07, 0.19, -0.13][i % 5], "ligt": false, "wie": _van[i]})
	resized.connect(_leg)
	_leg()
	Geluid.speel("papier")
	Vinger.doof()

func maat_() -> Vector2: return Vector2(minf(212.0, size.x * 0.58), minf(212.0, size.x * 0.58) * 0.66)
func doel() -> Vector2: return Vector2(size.x * 0.5, size.y * 0.37)
func _leg() -> void:
	var v := [Vector2(0.27, 0.24), Vector2(0.74, 0.12), Vector2(0.25, 0.63), Vector2(0.76, 0.50), Vector2(0.55, 0.86)]      # links steeds een stuk lager dan rechts: zo blijft van elk blad de hoek met het plaatje van wie het is te zien
	for i in _bladen.size(): if not _bladen[i]["ligt"]: _bladen[i]["p"] = Vector2(clampf(size.x * v[i % 5].x, maat_().x * 0.5 + 8.0, size.x - maat_().x * 0.5 - 8.0), size.y * v[i % 5].y)      # op een smal scherm staken ze links en rechts buiten beeld: het begin van elke regel en het plaatje van wie het is vielen weg
	queue_redraw()

func volgende() -> int:
	for i in _bladen.size(): if not _bladen[i]["ligt"]: return i
	return -1

## Dit blad gaat op de stapel.
func leg(i: int) -> void:
	if i < 0 or _bladen[i]["ligt"]: return
	_bladen[i]["ligt"] = true
	var b: Dictionary = _bladen[i]                              # het laatste komt bovenop
	_bladen.remove_at(i)
	_bladen.append(b)
	Geluid.speel("schuif", -4.0)
	if Hoofd.rust: b["p"] = doel(); b["hoek"] = 0.0
	if volgende() < 0: _klaar()

func schuif_zelf() -> void: leg(volgende())

func _klaar() -> void:
	if not Hoofd.rust:
		await get_tree().create_timer(0.5).timeout
		Geluid.speel("past")
		create_tween().tween_property(self, "_licht", 1.0, 0.6)
	klaar.emit()

func weg() -> void:
	if Hoofd.rust: queue_free(); return
	var t := create_tween()
	t.tween_property(self, "_uit", 1.0, 0.3)
	await t.finished
	queue_free()

func _op(p: Vector2) -> int:
	for i in range(_bladen.size() - 1, -1, -1): if not _bladen[i]["ligt"] and Rect2(_bladen[i]["p"] - maat_() * 0.5, maat_()).grow(4.0).has_point(p): return i
	return -1

func _gui_input(e: InputEvent) -> void:
	var w := _vinger.wat(e)
	if w == "neer":
		_pak = _op(e.position)
		_van_p = e.position
		_sleept = false
		if _pak >= 0: Geluid.speel("blad")
	elif w == "sleep" and _pak >= 0:
		if e.position.distance_to(_van_p) > 9.0: _sleept = true
		if _sleept: _bladen[_pak]["p"] = e.position
	elif w == "op" and _pak >= 0:
		if not _sleept or (_bladen[_pak]["p"] as Vector2).distance_to(doel()) < maat_().x * 0.62: leg(_pak)
		_pak = -1
	accept_event()

func _process(delta: float) -> void:
	_t += delta
	for b: Dictionary in _bladen: if b["ligt"]:
		b["p"] = (b["p"] as Vector2).lerp(doel(), minf(1.0, delta * 12.0))
		b["hoek"] = lerpf(b["hoek"], 0.0, minf(1.0, delta * 12.0))
	queue_redraw()

func vlakken() -> Dictionary:
	var uit := {"stapel_doel": Rect2(global_position + doel() - maat_() * 0.5, maat_())}
	for i in _bladen.size(): if not _bladen[i]["ligt"]: uit["stapel_%d" % i] = Rect2(global_position + _bladen[i]["p"] - maat_() * 0.5, maat_())
	return uit

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.09, 0.2, 0.62 * (1.0 - _uit)))
	var m := maat_()
	for i in 6:                                              # hier komt de stapel: een stippelrand
		for k: float in [-1.0, 1.0]: draw_rect(Rect2(doel() + Vector2(-m.x * 0.5 + i * m.x / 6.0 + 4.0, k * (m.y * 0.5 + 6.0)), Vector2(m.x / 9.0, 2.5)), Color(Praat.LICHT, 0.5 * (1.0 - _uit)))
	for b: Dictionary in _bladen: _blad(b)
	if _licht > 0.0:
		draw_circle(doel(), m.x * 0.8, Color(1.0, 0.95, 0.7, 0.16 * _licht * (1.0 - _uit)))
		draw_rect(Rect2(doel() - m * 0.5, m), Color(1.0, 0.96, 0.72, 0.30 * _licht * (1.0 - _uit)))
		for q: Array in [[2, 2]]: draw_rect(Rect2(doel() + Vector2(-m.x * 0.5 + 62.0 * m.x / 212.0, -m.y * 0.5 + 52.0 * m.y / 140.0), Vector2(58.0 * m.x / 212.0, 23.0 * m.y / 140.0)), Color("c4544a", (0.6 + 0.3 * sin(_t * 6.0)) * (1.0 - _uit)), false, 2.5)      # ge ge: overal dezelfde hapering

func _blad(b: Dictionary) -> void:
	var m := maat_()
	var f := m.x / 212.0
	draw_set_transform(b["p"], b["hoek"])
	var a := 1.0 - _uit
	draw_rect(Rect2(-m * 0.5 + Vector2(3, 4), m), Color(0.05, 0.03, 0.1, 0.3 * a))
	draw_rect(Rect2(-m * 0.5, m), Color("8d8798", a))
	draw_rect(Rect2(-m * 0.5 + Vector2(1.5, 1.5), m - Vector2(3, 3)), Color("fdfcf5", a))
	var y := -m.y * 0.5 + 24.0 * f
	for i in REGELS.size():
		draw_string(Stijl.TYP, Vector2(-m.x * 0.5 + 12.0 * f, y), REGELS[i], HORIZONTAL_ALIGNMENT_LEFT, -1, int((15.0 if i == 0 else 13.0) * f), Color("2b2733", a))
		y += (24.0 if i == 0 else 20.0) * f
	for k: float in [-5.0, 5.0]: draw_arc(Vector2(m.x * 0.5 - 22.0 * f + k * f, -m.y * 0.5 + 18.0 * f), 5.0 * f, PI * 0.95, PI * 2.05, 10, Color("3a3550", 0.5 * a), 3.5 * f)
	var h := Platen.portret(str(b["wie"]).get_slice("@", 0), "neutraal", 0, str(b["wie"]).get_slice("@", 1) if str(b["wie"]).contains("@") else "")
	if h != null and not b["ligt"]:
		var hm := h.maat() * 0.40 * f
		draw_texture_rect(h.tex, Rect2(m * 0.5 - hm - Vector2(5, 3) * f, hm), false, Color(1, 1, 1, a))
	draw_set_transform(Vector2.ZERO)
