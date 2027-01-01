# SPDX-License-Identifier: GPL-3.0-or-later
class_name Stroken
extends Control
## De verklaring komt terug als losse stroken. Het kind pakt er een op; dan leest het hem hardop voor, of veegt hem omhoog. Wat er dan gebeurt zegt de regie.
##   var s := Stroken.maak(vel, boven)      s.gekozen.connect(func(i): ...)      s.dicht.connect(...)
##   s.leg_terug()       de strook in de hand gaat terug in de rij            s.wenk([4, 5, 6])      deze komen een stukje naar voren
signal gekozen(nr: int)                  ## deze zin kan niet, zegt het kind (0 = de eerste)
signal dicht()                           ## het kind wil weer rondkijken

var stroken: Array[Strook] = []
var hand: Strook                         ## wat het kind nu vasthoudt
var hand_nr := -1
var bezig := false                       ## even niets aannemen
var onder := 0.0                         ## van hier af naar beneden liggen de stroken
var _vel := {}
var _rol := ScrollContainer.new()
var _lijst := Control.new()
var _oor := Button.new()
var _pijl := Control.new()
var _druk := {}
var _vinger := Vinger.new()
var _vinger_hand := Vinger.new()
var _t := 0.0
var _luistert := false
var _sterkte := 0.0

static func maak(vel: Dictionary, onder_: float) -> Stroken:
	var s := Stroken.new()
	s._vel = vel
	s.onder = onder_
	return s

func _ready() -> void:
	name = "stroken"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rol.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_rol.scroll_deadzone = 8
	add_child(_rol)
	_rol.add_child(_lijst)
	var nr := 0
	for z: Dictionary in _vel["zinnen"]:
		var s := Strook.maak(str(z["t"]), int(_vel["nummers"][nr]) if _vel.has("nummers") else nr + 1 if _vel["zinnen"].size() > 1 else 0, _breed(), "Stap %d." if _vel.get("stappen", false) else "%d.")
		s.filter = Control.MOUSE_FILTER_PASS
		s.mouse_filter = Control.MOUSE_FILTER_PASS
		s.gui_input.connect(_op_strook.bind(nr))
		_lijst.add_child(s)
		stroken.append(s)
		nr += 1
	_oor.name = "oor"
	_oor.theme_type_variation = "Rond"
	_oor.focus_mode = Control.FOCUS_NONE
	_oor.size = Vector2(56, 56)
	_oor.draw.connect(_teken_oor)
	_oor.pressed.connect(func() -> void:
		if not Oor.kan(): Oor.probeer(true)
		elif not Oor.bezig(): _luister())
	_oor.hide()
	add_child(_oor)
	_pijl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pijl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pijl.draw.connect(_teken_pijl)
	add_child(_pijl)
	resized.connect(_leg)
	_leg()
	Vinger.doof()
	Geluid.speel("papier")
	if Hoofd.rust: return
	for i in stroken.size():
		var s := stroken[i]
		var naar := s.position
		s.position = naar + Vector2(0, 420 + i * 30)
		s.rotation = 0.2 * (1 if i % 2 else -1)
		var t := create_tween().set_parallel()
		t.tween_property(s, "position", naar, 0.36 + i * 0.045).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(s, "rotation", _scheef(i), 0.36 + i * 0.045)

func _breed() -> float: return minf(size.x - 22.0, 470.0) if size.x > 50.0 else 338.0
func _scheef(i: int) -> float: return 0.010 * sin(i * 2.7 + 1.0)

func _leg() -> void:
	_rol.position = Vector2(0, onder)
	_rol.size = Vector2(size.x, size.y - onder - Hoofd.randen[3])
	var som := 0.0
	for m in range(20, 15, -1):                               # de grootste letter waarbij alles past; past het nooit, dan schuif je
		som = 0.0
		for s in stroken:
			s.zet_maat(m)
			som += s.size.y
		if som + 4.0 * stroken.size() + 12.0 <= _rol.size.y: break
	var tussen := clampf((_rol.size.y - 22.0 - som) / maxf(1.0, stroken.size() - 1.0), 3.0, 9.0)
	var y := maxf(10.0, (_rol.size.y - som - tussen * (stroken.size() - 1)) * 0.35)
	for i in stroken.size():
		stroken[i].position = Vector2((size.x - stroken[i].size.x) * 0.5 + 2.5 * sin(i * 1.9), y)
		stroken[i].rotation = _scheef(i)
		y += stroken[i].size.y + tussen
	_lijst.custom_minimum_size = Vector2(size.x, y + 4.0)
	if hand != null: _leg_hand()
	queue_redraw()

func _leg_hand() -> void:
	var ruimte := size.y - onder - Hoofd.randen[3]
	hand.position = Vector2((size.x - hand.size.x) * 0.5, onder + clampf(ruimte * 0.44 - hand.size.y * 0.5, 74.0, maxf(74.0, ruimte - hand.size.y - 110.0)))
	_oor.position = Vector2((size.x - _oor.size.x) * 0.5, hand.position.y + hand.size.y + 18.0)

func _draw() -> void:
	draw_rect(Rect2(0, onder, size.x, size.y - onder), Color("31365a"))
	draw_rect(Rect2(0, onder, size.x, 3.0), Color("1f2340"))

## Een pijl omhoog boven de strook in je hand: zo scheur je hem. En golfjes om het oor als het luistert.
func _teken_pijl() -> void:
	if hand == null or bezig: return
	var c := Vector2(size.x * 0.5, hand.position.y - 24.0 - absf(sin(_t * 2.6)) * 9.0)
	for i in 2:
		var q := c - Vector2(0, i * 13.0)
		_pijl.draw_polyline(PackedVector2Array([q + Vector2(-13, 8), q + Vector2(0, -4), q + Vector2(13, 8)]), Color(Praat.LICHT, 0.95 - i * 0.4), 4.0)
	_bordje(str(_vel.get("actie", "Scheur hem kapot")), Vector2(c.x, c.y - 34.0))
	_bordje("Ik luister" if _luistert else "Of lees hem voor", Vector2(_oor.position.x + _oor.size.x * 0.5, _oor.position.y + _oor.size.y + 15.0))
	if _luistert:
		for i in 3: _pijl.draw_arc(_oor.position + _oor.size * 0.5, 36.0 + i * 9.0 + sin(_t * 6.0 + i), 0.0, TAU, 30, Color(Praat.LICHT, clampf(_sterkte * 3.0 - i * 0.5, 0.10, 0.9)), 2.5)

## Kleine woorden bij de pijl en het oor: wat het kind hier kan doen.
func _bordje(t: String, midden: Vector2) -> void:
	var b := Stijl.LEES.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	_pijl.draw_rect(Rect2(midden.x - b * 0.5 - 8.0, midden.y - 13.0, b + 16.0, 24.0), Color("31365a", 0.92))
	_pijl.draw_string(Stijl.LEES, Vector2(midden.x - b * 0.5, midden.y + 5.0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Praat.LICHT)

func _process(delta: float) -> void:
	_t += delta
	if hand != null: _pijl.queue_redraw()
	var hoort := Oor.nu == "luistert"
	if hoort != _luistert:
		_luistert = hoort
		_oor.queue_redraw()

# ------------------------------------------------------------------ pakken, vegen, voorlezen

func _op_strook(e: InputEvent, nr: int) -> void:
	var w := _vinger.wat(e)
	if bezig or not w in ["neer", "op"]: return
	if w == "neer": _druk = {"nr": nr, "p": e.position, "rol": _rol.scroll_vertical}
	elif _druk.get("nr", -1) == nr:
		var schoof := absi(_rol.scroll_vertical - int(_druk["rol"])) > 6      # het kind schoof de lijst
		_druk = {}
		if not schoof: pak(nr)

func pak(nr: int) -> void:
	if bezig or hand != null: return
	hand_nr = nr
	hand = Strook.maak(stroken[nr].tekst, stroken[nr].nr, minf(size.x - 30.0, 460.0), stroken[nr].voor)
	hand.in_de_hand(minf(size.x - 30.0, 460.0))
	hand.gui_input.connect(_op_hand)
	add_child(hand)
	move_child(_pijl, -1)
	_leg_hand()
	_rol.modulate = Color(0.44, 0.43, 0.56)
	_rol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for s in stroken: s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stroken[nr].modulate.a = 0.0
	_oor.show()
	Geluid.speel("blad")
	if not Hoofd.rust:
		var naar := hand.position
		hand.position = Vector2(naar.x, stroken[nr].global_position.y)
		hand.scale = Vector2(0.86, 0.86)
		var t := create_tween().set_parallel()
		t.tween_property(hand, "position", naar, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(hand, "scale", Vector2.ONE, 0.24)
	if Oor.kan(): _luister()

## De strook gaat terug in de rij.
func leg_terug() -> void:
	Vinger.doof(450)
	if Oor.bezig(): Oor.stop()
	_oor.hide()
	if hand == null: return
	var h := hand
	hand = null
	_rol.modulate = Color.WHITE
	_pijl.queue_redraw()
	_rol.mouse_filter = Control.MOUSE_FILTER_STOP
	for s in stroken: s.mouse_filter = Control.MOUSE_FILTER_PASS
	stroken[hand_nr].modulate.a = 1.0
	hand_nr = -1
	queue_redraw()
	h.queue_free()

func _op_hand(e: InputEvent) -> void:
	var w := _vinger_hand.wat(e)
	if bezig or hand == null: return
	if w in ["neer", "op"]:
		if w == "neer": _druk = {"y": hand.position.y, "p": hand.position + e.position}
		elif not _druk.is_empty():
			var op: float = _druk["y"] - hand.position.y
			_druk = {}
			if op > 52.0: _kies()
			elif not Hoofd.rust: create_tween().tween_property(hand, "position:y", hand.position.y + op, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			else: _leg_hand()
		hand.accept_event()
	elif w == "sleep" and _druk.has("y"):
		var p: Vector2 = hand.position + e.position
		var dy: float = clampf(_druk["y"] + p.y - (_druk["p"] as Vector2).y, _druk["y"] - 130.0, _druk["y"] + 14.0)
		if int(dy / 14.0) != int(hand.position.y / 14.0): Geluid.speel("schuif", -14.0)
		hand.position.y = dy
		hand.accept_event()

## Naast de stroken: terug naar rondkijken, of de strook terugleggen.
func _unhandled_input(_e: InputEvent) -> void: pass
func tik_ernaast() -> void:
	if bezig: return
	if hand != null:
		Geluid.speel("blad")
		leg_terug()
	else: dicht.emit()

func _kies() -> void:
	if bezig or hand == null: return
	if Oor.bezig(): Oor.stop()
	bezig = true
	_oor.hide()
	gekozen.emit(hand_nr)

## Het oor luistert mee zolang het kind de strook vasthoudt. Alles gehoord: dan scheurt hij (of niet).
func _luister() -> void:
	var h := hand
	while hand == h and h != null and not bezig and is_inside_tree() and Oor.kan():
		if Geluid.praat(): await get_tree().process_frame; continue
		var uit := {}
		var tussen := func(s: Dictionary) -> void:
			_sterkte = s["sterkte"]
			if is_instance_valid(h) and not s["zinnen"].is_empty():
				h.zin.kleur(s["zinnen"][0]["raak"])
				h.zin.wacht(s["zinnen"][0]["komt"])
		var af := func(u: Dictionary) -> void: uit.merge(u, true)
		Oor.tussenstand.connect(tussen)
		Oor.uitslag.connect(af)
		if Oor.luister(PackedStringArray([h.tekst]), {"stilteS": 3.0, "maxS": 30.0}) == 0:
			Oor.tussenstand.disconnect(tussen)
			Oor.uitslag.disconnect(af)
			return
		while uit.is_empty() and Oor.bezig() and is_inside_tree(): await get_tree().process_frame
		Oor.tussenstand.disconnect(tussen)
		Oor.uitslag.disconnect(af)
		if not is_inside_tree() or hand != h or bezig: return
		if uit.is_empty(): return                              # afgebroken
		var z: Dictionary = uit["zinnen"][0]
		if float(z["aantal"]) / maxf(1.0, z["totaal"]) >= Regie.GENOEG:
			h.zin.kleur_alles()
			await get_tree().create_timer(0.25).timeout
			if hand == h: _kies()
			return
		await get_tree().create_timer(0.2).timeout

## Kijk eens naar deze (0 = de eerste zin van de verklaring): ze komen een stukje naar voren.
func wenk(welke: Array) -> void:
	for n_: int in welke:
		var i := n_
		if _vel.has("nummers"): i = _vel["nummers"].map(func(q: float) -> int: return int(q)).find(n_ + 1)
		if i < 0 or i >= stroken.size() or Hoofd.rust: continue
		var s := stroken[i]
		var t := create_tween()
		for n in 2:
			t.tween_property(s, "position:x", s.position.x + 15.0, 0.18).set_trans(Tween.TRANS_SINE)
			t.tween_property(s, "position:x", s.position.x, 0.24).set_trans(Tween.TRANS_SINE)

func _teken_oor() -> void:
	var c := _oor.size * 0.5
	var k := Stijl.GELEZEN if _luistert else Stijl.RAND if Oor.kan() else Color(Stijl.RAND, 0.6)
	_oor.draw_arc(c + Vector2(-2, -4), 13.0, -3.6, 0.9, 18, k, 4.5)
	_oor.draw_polyline(PackedVector2Array([c + Vector2(6, 6), c + Vector2(0, 15), c + Vector2(-7, 14)]), k, 4.5)
	_oor.draw_arc(c + Vector2(-2, -4), 5.5, -3.4, 1.2, 12, k, 3.5)
