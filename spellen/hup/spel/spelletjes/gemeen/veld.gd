# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## De basis van een spelletje: een vel dat alles zelf tekent, een vinger, pixels die altijd heel zijn, dingen met een gezichtje, muzieknoten, spetters en een wijzende hand.
## Een spelletje vult in: `begin()`, `teken()`, `neer(p)`, `sleep(p)`, `op(p)`, en `vlakken()` voor de proefspeler. Terug naar het menu: het huisje linksboven.
signal klaar()

const Beeld := preload("res://spelletjes/gemeen/beeld.gd")
const Stem := preload("res://spelletjes/gemeen/stem.gd")
const PX := 4.0 / 3.0                ## een kunstpixel zoals overal in het spel; dichtbij is het dubbele
const INKT := Color("4b3f52")
const KNOP := 54.0                   ## het huisje: ruim genoeg voor een duim

var stem := Stem.new()
var t := 0.0                         ## tellen sinds het begin
var stil := 0.0                      ## tellen sinds de laatste vinger: daarna komt er een hint
var vinger := -1
var waar := Vector2.ZERO             ## waar die vinger is
var nieuw := true                    ## de eerste keer dat dit spelletje opengaat
var _spul: Array[Dictionary] = []    ## noten, kruimels, spetters: wat even opvliegt en dan weg is
var _hand := Vector2.INF
var _hand_t := 0.0
var _huis_in := 0.0
var _vak := PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2(6, 6), 3)

func _ready() -> void:
	name = "veld"
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	clip_contents = true
	add_child(stem)
	resized.connect(leg)
	await get_tree().process_frame
	leg()
	begin()

func begin() -> void: pass
## De maten opnieuw uitrekenen: het venster is anders.
func leg() -> void: pass
func teken() -> void: pass
func neer(_p: Vector2) -> void: pass
func sleep(_p: Vector2) -> void: pass
func op(_p: Vector2) -> void: pass
func loop(_dt: float) -> void: pass
func vlakken() -> Dictionary: return {}
func stand() -> Dictionary: return {}

func _process(dt: float) -> void:
	t += dt
	stil = 0.0 if vinger >= 0 else stil + dt
	_huis_in = maxf(0.0, _huis_in - dt * 5.0)
	for s in _spul:
		s["t"] += dt
		s["p"] += s["v"] * dt
		s["v"] += Vector2(0, s["val"]) * dt
	_spul = _spul.filter(func(s: Dictionary) -> bool: return s["t"] < s["duur"])
	loop(dt)
	queue_redraw()

func _draw() -> void:
	teken()
	for s in _spul:
		var a := clampf((s["duur"] - s["t"]) / 0.25, 0.0, 1.0)
		if s.has("plaat"): zet(Beeld.ding(s["plaat"]), s["p"] + Vector2(sin(s["t"] * 5.0 + s["v"].x) * s["zweef"], 0), s["f"], 0.0, Vector2.ONE, Color(1, 1, 1, a))
		else: draw_rect(Rect2(heel_punt(s["p"]), Vector2.ONE * s["f"]), Color(s["kl"], a))
	if _hand != Vector2.INF: _teken_hand()
	_vak.draw(get_canvas_item(), Rect2(huisje().position + Vector2(0, _huis_in * 3.0), huisje().size))
	zet(Beeld.ding("knop/huis"), huisje().get_center() + Vector2(0, _huis_in * 3.0 - 2.0), heel(PX))

# ------------------------------------------------------------------ vinger

func huisje() -> Rect2:
	var r: Array = Hoofd.randen
	return Rect2(r[0] + 6.0, r[1] + 6.0, KNOP, KNOP)

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return            # de namaakmuis bij een vinger, en andersom
	if e is InputEventScreenTouch:
		if e.pressed: _druk(e.index, e.position)
		else: _laat(e.index, e.position)
	elif e is InputEventScreenDrag: _schuif(e.index, e.position)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed: _druk(0, e.position)
		else: _laat(0, e.position)
	elif e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT: _schuif(0, e.position)

func _druk(nr: int, p: Vector2) -> void:
	stil = 0.0
	hand_weg()
	if huisje().grow(4.0).has_point(p):
		_huis_in = 1.0
		Geluid.speel("klik")
		klaar.emit()
		return
	if vinger >= 0 and nr != vinger: return          # een tweede vinger, of de muis van de hand die het toestel vasthoudt
	vinger = nr
	waar = p
	stem.raak()
	neer(p)
func _schuif(nr: int, p: Vector2) -> void:
	if nr != vinger: return
	waar = p
	stem.raak()
	sleep(p)
func _laat(nr: int, p: Vector2) -> void:
	if nr != vinger: return
	vinger = -1
	waar = p
	stem.raak()
	op(p)

# ------------------------------------------------------------------ tijd

## `await wacht(0.3)`. Aan dit veld vast: gaat het dicht, dan gaat wie wacht gewoon niet verder.
func wacht(s: float) -> Signal:
	var w := create_tween()
	w.tween_interval(maxf(0.001, s))
	return w.finished

## Laat een waarde in een Dictionary naar `doel` lopen: een Tween kan dat zelf alleen bij een Object.
func glijd(d: Dictionary, wat: String, doel: Variant, duur: float) -> Tween:
	var van: Variant = d[wat]
	var w := create_tween()
	w.tween_method(func(g: float) -> void: d[wat] = lerp(van, doel, g), 0.0, 1.0, duur)
	return w

# ------------------------------------------------------------------ pixels

func schaal() -> float: return maxf(0.01, get_viewport().get_screen_transform().get_scale().x)
## De vergroting waarbij een kunstpixel een heel aantal schermpixels is. rond: -1 omlaag, 0 dichtstbij, 1 omhoog.
func heel(f: float, rond := 0) -> float:
	var n := f * schaal()
	n = ceilf(n - 0.02) if rond > 0 else floorf(n + 0.02) if rond < 0 else roundf(n)
	return maxf(1.0, n) / schaal()
func heel_punt(p: Vector2) -> Vector2: return (p * schaal()).round() / schaal()

func zet(p: Beeld.Plaat, op_: Vector2, f: float, draai := 0.0, rek := Vector2.ONE, kleur := Color.WHITE) -> void:
	if p == null: return
	if draai == 0.0 and rek == Vector2.ONE:
		draw_texture_rect_region(p.tex, Rect2(heel_punt(op_ + p.schuif * f), p.vak.size * f), p.vak, kleur)
		return
	draw_set_transform(heel_punt(op_), draai, rek)
	draw_texture_rect_region(p.tex, Rect2(p.schuif * f, p.vak.size * f), p.vak, kleur)
	draw_set_transform(Vector2.ZERO)

## Een zachte schaduw van een paar rechte streepjes, in de maat van de pixels.
func schaduw(p: Vector2, breed: float, f: float, sterk := 0.16) -> void:
	var b := roundf(breed / f)
	for r: Array in [[1.0, 0], [0.86, 1], [0.86, -1], [0.56, 2], [0.56, -2]]:
		var w := roundf(b * r[0] * 0.5) * 2.0 * f
		draw_rect(Rect2(heel_punt(p + Vector2(-w * 0.5, (r[1] - 0.5) * f)), Vector2(w, f)), Color(0.16, 0.25, 0.28, sterk))

## Een ding met ogen en een mond. kijk: waar het naar kijkt (een punt op het veld); mond 0 tot 3; slaapt: ogen dicht.
func gezicht(p: Vector2, f: float, kijk: Vector2, mond := 0, dicht := false, draai := 0.0) -> void:
	var g := f
	for k: float in [-1.0, 1.0]:
		var o := p + Vector2(k * 4.6, -2.4).rotated(draai) * g
		if dicht or fmod(t + p.x * 0.013, 3.7) < 0.11:
			zet(Beeld.ding("oog"), o, g, draai)
			zet(Beeld.ding("oog_dicht"), o, g, draai)
			continue
		zet(Beeld.ding("oog"), o, g, draai)
		var r := (kijk - o).limit_length(1.0) if kijk != Vector2.INF else Vector2(0, 0.3)
		zet(Beeld.ding("pupil"), o + Vector2(r.x * 1.5, r.y * 1.8) * g, g, draai)
	zet(Beeld.ding("mond%d" % mond), p + Vector2(0, 5.4).rotated(draai) * g, g, draai)

## Een ding uit de woordenlijst: een plaatje van 32 x 32, of het dier zelf. f = de vergroting van een plaatje; een dier is groter getekend en krijgt dus kleinere pixels.
func teken_ding(naam: String, p: Vector2, f: float, draai := 0.0, rek := Vector2.ONE, praat := false, kleur := Color.WHITE) -> void:
	if Beeld.DIER.has(naam):
		var b := Beeld.dier(Beeld.DIER[naam], ("praatA" if fmod(t, 0.24) < 0.12 else "praatB") if praat else ("knipper" if fmod(t + p.x * 0.01, 3.3) < 0.12 else "rust"), 0)
		var g := heel(f * 32.0 / maxf(b.maat().x, b.maat().y) * 1.22)
		zet(b, p - ((b.schuif + b.maat() * 0.5) * g * rek).rotated(draai), g, draai, rek, kleur)
	else: zet(Beeld.ding(naam), p, f, draai, rek, kleur)
static func is_dier(naam: String) -> bool: return Beeld.DIER.has(naam)

# ------------------------------------------------------------------ wat opvliegt

func noot(p: Vector2) -> void: _spul.append({"p": p, "v": Vector2(randf_range(-22, 22), -62), "val": 10.0, "t": 0.0, "duur": 1.1, "f": heel(PX * 1.5), "plaat": "muziek%d" % randi_range(0, 2), "zweef": 6.0})
func spetter(p: Vector2, n := 10, kl := Color("c2e9ee"), hoog := 150.0) -> void:
	for i in n: _spul.append({"p": p + Vector2(randf_range(-10, 10), 0), "v": Vector2(randf_range(-70, 70), -randf_range(hoog * 0.4, hoog)), "val": 420.0, "t": 0.0, "duur": randf_range(0.4, 0.75), "f": heel(PX * (2.0 if i % 3 else 3.0)), "kl": kl if i % 2 else kl.lightened(0.5)})
func kruimels(p: Vector2, kl: Color) -> void: spetter(p, 9, kl, 120.0)

# ------------------------------------------------------------------ de hint: een hand die het voordoet

func hand_naar(p: Vector2) -> void:
	_hand = p
func hand_tik() -> void: _hand_t = 1.0
func hand_weg() -> void: _hand = Vector2.INF
func _teken_hand() -> void:
	_hand_t = maxf(0.0, _hand_t - get_process_delta_time() * 4.0)
	zet(Beeld.ding("hand"), _hand + Vector2(4, 10 - _hand_t * 8.0 + sin(t * 4.0) * 1.5), heel(2.0))
