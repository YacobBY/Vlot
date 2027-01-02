# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het stiftgedicht: 's avonds ligt je krant van vanochtend er nog. Veeg woorden zwart; wat overblijft is een gedicht. Welke woorden je laat staan, bepaalt wie het voor zijn raam hangt.
##   var g := await Hoofd.nu.vraag("stift", {"tekst": ["..."], "kop": "..."})     g = {"regels": [...], "wie": "otter", "waar": "..."}
const WIE := {
	"otter": [["overkant", "bleef", "donkere", "water", "gisteren", "bang", "nu", "oversteken", "licht"], "Otter hangt het in de stuurhut van de pont, naast het havenboek. Hij laat het zich voorlezen door wie er oversteekt."],
	"zeehond": [["niemand", "wist", "wat", "lag", "gisteren", "niet", "meer"], "Zeehond hangt het achter de balie, waar de sleutels weer hangen."],
	"wulp": [["pont", "overkant", "bakker", "klaar", "brood", "hele", "dag", "licht"], "Weduwe Wulp hangt het in het laatste huis. Je ziet het alleen door een verrekijker."],
	"meeuw": [["hij", "zelf", "boomstam", "bang", "en", "nu", "niet", "meer"], "Meeuw hangt het op de plek waar lek 3 zat."]}
const ENZO := "Enzo hangt het ondersteboven, en voor hem hangt het dan goed."
const KIND := "De zoon van kamer 7 plakt het op de ruit, met plakband, te laag voor grote mensen."
## verhaal 2: uit het knipsel van vijftig jaar geleden
const WIE2 := {
	"brug": [["twee", "broers", "geven", "elkaar", "boot", "hij", "is", "nog", "heel"], "Het hangt aan de lantaarn op de brug, precies in het midden, met twee punaises: een rode en een blauwe. Het stond er vijftig jaar geleden al, tussen de andere woorden."],
	"ramen": [["ander", "is", "nog", "heel"], "Het hangt achter twee ramen, aan elk eind van de brug één. Ze weten het niet van elkaar."],
	"haven": [["schuld", "is", "bij", "pont", "teruggevonden"], "Het hangt achter een raam aan de haven, waar je niemand kent. Er woont iemand van tweeënzestig."],
	"eigen": [["wij", "drukken", "deze", "krant", "niet"], "Het hangt achter je eigen raam. Enzo zegt dat hij het niet was."]}
const ENZO2 := "Dit hangt Enzo op. Hij heeft er nu twee."
const KIND2 := "Een meisje van de overkant hangt het boven haar bed, naast haar ster."
var _vel: Vel
var _veegt := false
var _aan := true                        ## zwart maken, of juist weer schoon
var _klaar_knop := Button.new()
var _opnieuw := Button.new()
var _punt := Vector2.INF
var _af := false
var _uit := {}
var _t := 0.0
var _laag := Control.new()
var _sluit := false
var _wie: Dictionary = WIE
var _proef: Array = WIE["otter"][0]      ## wat de proefspeler laat staan
var _twee := false

func begin(g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_twee = int(g.get("verhaal", 1)) == 2
	if _twee:
		_wie = WIE2
		_proef = WIE2["brug"][0]
	var hout := TextureRect.new()
	hout.texture = load("res://beeld/krant/bureau.png")
	hout.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	hout.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hout.modulate = Color(0.72, 0.74, 1.0)
	add_child(hout)
	hout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vel = Vel.open("stift", {"soort": "krant", "tab": "", "kop": str(g.get("kop", "")), "tekst": g["tekst"]})
	_vel.hoogst = 26.0                                           # weinig tekst op een groot blad: dan vegen je vingers makkelijker
	add_child(_vel)
	_laag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_laag.draw.connect(_teken)
	add_child(_laag)
	_laag.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for q: Array in [[_klaar_knop, "klaar", "hang het op"], [_opnieuw, "opnieuw", "schoon"]]:
		q[0].name = q[1]
		q[0].text = q[2]
		q[0].focus_mode = Control.FOCUS_NONE
		q[0].add_theme_font_size_override("font_size", 19)
		add_child(q[0])
	_opnieuw.theme_type_variation = "Zacht"
	_klaar_knop.pressed.connect(_hang_op)
	_opnieuw.pressed.connect(func() -> void:
		_vel.zwart.clear()
		_vel.queue_redraw()
		Geluid.speel("papier", -6.0))
	resized.connect(_leg)
	_leg()

func _leg() -> void:
	var v := veilig()
	var b := minf(size.x - 16.0, 540.0)
	_vel.position = Vector2((size.x - b) * 0.5, v.position.y + 14.0)
	_vel.leg(Vector2(b, v.size.y - 100.0))
	_klaar_knop.size = Vector2(170, 54)
	_klaar_knop.position = Vector2(size.x - 184.0, v.end.y - 66.0)
	_opnieuw.size = Vector2(110, 54)
	_opnieuw.position = Vector2(14.0, v.end.y - 66.0)

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	if _af:
		if is_tik(e): _weg()
		return
	if e is InputEventScreenTouch and e.index == 0 or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_veegt = e.pressed
		_punt = e.position if e.pressed else Vector2.INF
		if e.pressed:
			var i := _vel.woord_op(e.position - _vel.position)
			_aan = i < 0 or not _vel.zwart.has(i)                 # begin je op een zwart woord, dan veeg je het weer schoon
			_veeg(i)
		_laag.queue_redraw()
	elif (e is InputEventScreenDrag and e.index == 0 or e is InputEventMouseMotion) and _veegt:
		_punt = e.position
		_veeg(_vel.woord_op(e.position - _vel.position))
		_laag.queue_redraw()

func _veeg(i: int) -> void:
	if i < 0 or _vel.zwart.has(i) == _aan: return
	if _aan: _vel.zwart[i] = true
	else: _vel.zwart.erase(i)
	Geluid.speel("stift", -6.0)
	_vel.queue_redraw()

## Wat er overblijft, regel voor regel: woorden die naast elkaar bleven staan horen bij elkaar.
func gedicht() -> Array:
	var uit: Array = []
	var regel: Array = []
	for i in _vel.woorden.size():
		if _vel.zwart.has(i):
			if not regel.is_empty(): uit.append(" ".join(PackedStringArray(regel)))
			regel = []
		else:
			regel.append(str(_vel.woorden[i]["t"]).lstrip("„-–").rstrip(",.\"”“"))
			if str(_vel.woorden[i]["t"])[-1] in [".", ",", "?", "!", ":"] or i + 1 < _vel.woorden.size() and _vel.woorden[i + 1]["al"] != _vel.woorden[i]["al"]:      # ook wat bleef staan heeft ademhaling
				uit.append(" ".join(PackedStringArray(regel)))
				regel = []
	if not regel.is_empty(): uit.append(" ".join(PackedStringArray(regel)))
	return uit.map(func(r: String) -> String: return r.strip_edges()).filter(func(r: String) -> bool: return r != "")

static func bij_wie(regels: Array, lijst: Dictionary = WIE) -> String:
	if regels.is_empty(): return "enzo"
	var w := {}
	for r: String in regels: for q in r.split(" ", false): w[Stad.kaal(q)] = true
	var best := "kind"
	var hoogst := 0.0
	for wie: String in lijst:
		var raak := 0.0
		for q: String in lijst[wie][0]: if w.has(q): raak += 1.0
		var deel := raak / (lijst[wie][0] as Array).size() - 0.02 * maxf(0.0, w.size() - 14)      # laat je alles staan, dan is het geen gedicht voor iemand
		if raak >= 2.0 and deel > hoogst and deel > 0.25:
			hoogst = deel
			best = wie
	return best

func _hang_op() -> void:
	if _af: return _weg()
	var r := gedicht()
	var wie := bij_wie(r, _wie)
	_uit = {"regels": r, "wie": wie, "waar": (ENZO2 if _twee else ENZO) if wie == "enzo" else (KIND2 if _twee else KIND) if wie == "kind" else _wie[wie][1]}
	_af = true
	_vel.visible = false
	_opnieuw.hide()
	_klaar_knop.text = "verder"
	Geluid.speel("vondst", -3.0)
	_laag.queue_redraw()

func _process(delta: float) -> void:
	_t += delta

func _teken() -> void:
	if not _af:
		if _punt == Vector2.INF: return
		var p := _punt                                            # de stift, schuin boven je vinger
		_laag.draw_set_transform(p, -0.7)
		_laag.draw_rect(Rect2(4, -7, 74, 15), Color("1b1920"))
		_laag.draw_rect(Rect2(6, -5, 70, 11), Color("34313d"))
		_laag.draw_rect(Rect2(24, -5, 26, 11), Color("fbf5e6"))
		_laag.draw_rect(Rect2(-4, -4, 9, 9), Color("1b1920"))
		_laag.draw_set_transform(Vector2.ZERO)
		return
	var v := veilig()                                             # een raam, met het gedicht erachter
	var r := Rect2(24, v.position.y + 24, size.x - 48, v.size.y * 0.58)
	_laag.draw_rect(r.grow(12), Color("2a1f2b"))
	_laag.draw_rect(r.grow(9), Color("8a5f3c"))
	_laag.draw_rect(r, Color("f2c869") if _uit["wie"] != "enzo" else Color("3a4470"))
	_laag.draw_rect(Rect2(r.position.x, r.get_center().y - 3, r.size.x, 6), Color("8a5f3c"))
	_laag.draw_rect(Rect2(r.get_center().x - 3, r.position.y, 6, r.size.y), Color("8a5f3c"))
	var heel: Array = _uit["regels"]
	var regels: Array = heel
	var fs := 24
	while fs > 11:                                               # een lange regel breekt liever dan dat alles piepklein wordt (negen regels op 11 punten las je niet meer)
		regels = []
		for q: String in heel:
			var deel: Array = Voorpagina.breek(q, Papier.KRANT, fs, r.size.x - 70.0) if fs <= 17 else [q]
			for i in deel.size(): regels.append(("   " if i > 0 else "") + str(deel[i]))      # het vervolg van een regel springt in: zo zie je nog wat een regel van het gedicht is
		if regels.size() * fs * 1.45 + 30.0 <= r.size.y - 20.0 and not regels.any(func(q: String) -> bool: return Papier.KRANT.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > r.size.x - 56.0): break
		fs -= 1
	var b := 90.0
	for q: String in regels: b = maxf(b, Papier.KRANT.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
	var m := Vector2(b + 36.0, maxf(1, regels.size()) * fs * 1.45 + 28.0)
	var p := r.get_center() - m * 0.5
	var om: bool = _uit["wie"] == "enzo"
	_laag.draw_set_transform(r.get_center(), PI + 0.03 if om else -0.02)
	p = -m * 0.5
	_laag.draw_colored_polygon(Papier.schuif(Papier.rand(m, 9, 1, 30.0), p + Vector2(3, 5)), Color(0.1, 0.05, 0.1, 0.35))
	_laag.draw_colored_polygon(Papier.schuif(Papier.rand(m, 9, 1, 30.0), p), Color("ece3cd") if not regels.is_empty() else Color("1b1920"))
	var y := p.y + 14.0 + fs
	for q: String in regels:
		_laag.draw_string(Papier.KRANT, Vector2(p.x + 18.0, y), q, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("25222b"))
		y += fs * 1.45
	for x: float in [-m.x * 0.5 - 8.0, m.x * 0.5 - 22.0]: _laag.draw_rect(Rect2(x, p.y - 6.0, 30, 13), Color(1, 0.96, 0.8, 0.6))
	_laag.draw_set_transform(Vector2.ZERO)
	y = r.end.y + 44.0
	for q: String in Voorpagina.breek(_uit["waar"], Stijl.LEES, 20, size.x - 48.0):
		_laag.draw_string(Stijl.LEES, Vector2(24, y), q, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("fbf0d4"))
		y += 27.0

func _weg() -> void:
	if _sluit: return
	_sluit = true
	klaar.emit(_uit)
func _leg_weg() -> void:                                          ## voor de proefspeler
	if not _af:
		for i in _vel.woorden.size(): if not Stad.kaal(_vel.woorden[i]["t"]) in _proef: _vel.zwart[i] = true
		_hang_op()
	else: _weg()
func terug() -> bool:
	if not _af: _hang_op()
	else: _weg()
	return true
func stand() -> Dictionary: return {"stift": _vel.zwart.size(), "lees": "stift"}
