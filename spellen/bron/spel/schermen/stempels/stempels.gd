# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## De drie stempels (verhaal 3, hoofdstuk 3): WIE ZAG HET? HOE LAAT? WAAR STOND HIJ? Zet er een op een stuk van jou, en het vakje vult zich met woorden uit dat stuk. Op de valse krant blijft het leeg, drie keer: de inkt pakt niet.
##   await Hoofd.nu.vraag("stempels")
const HOUT := preload("res://beeld/krant/bureau.png")
const VRAAG := ["WIE ZAG HET?", "HOE LAAT?", "WAAR STOND HIJ?"]
const PLAAT := ["stempel_wie", "stempel_laat", "stempel_waar"]
const KLEUR := [Color("b8392f"), Color("2f7a4c"), Color("2f62a8")]
const STUKKEN := [{"van": "de foto van Meeuw", "soort": "foto", "tekst": "Volgens mij is het een beest. Scherp is hij niet.", "vak": ["Meeuw", "kwart over negen", "in de gracht voor het hotel"]},
	{"van": "het tramkaartje van Siem", "soort": "siem", "tekst": "Uitgestapt bij de brug. Helder. Men kon de sterren tellen.", "vak": ["Siem", "dinsdag 23.50 uur", "bij de brug"]},
	{"van": "de krant van vanochtend", "soort": "vals", "tekst": "Gisteren haalde hij zelf de burgemeester uit de gracht. „Ik was bang,” zegt hij, „en nu niet meer.”", "vak": ["", "", ""]}]
var _nr := 0
var _gezet := {}                         ## stempel -> tellen geleden
var _sleept := -1
var _vinger := Vector2.ZERO
var _begin := Vector2.ZERO
var _slag := {}                          ## een stempel die neerkomt
var _t := 0.0
var _stil := 0.0
var _hint := false
var _klaar := false
var _sluit := false
var _enzo := EnzoZegt.new()
var _weg := Button.new()

func begin(_g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_weg.name = "weg"
	_weg.focus_mode = Control.FOCUS_NONE
	_weg.pressed.connect(_volgende)
	_weg.hide()
	add_child(_weg)
	add_child(_enzo)
	resized.connect(_leg)
	_leg()

func _blad() -> Rect2:
	var v := veilig()
	var b := minf(size.x - 24.0, 480.0)
	return Rect2((size.x - b) * 0.5, v.position.y + 16.0, b, v.size.y - 196.0)
func _vak(i: int) -> Rect2:
	var r := _blad()
	var h := (r.size.y * 0.54 - 12.0) / 3.0
	return Rect2(r.position + Vector2(18, r.size.y * 0.44 + i * h), Vector2(r.size.x - 36, h - 8.0))
func _thuis(i: int) -> Vector2: return Vector2(size.x * (0.2 + 0.3 * i), veilig().end.y - 34.0)
func _leg() -> void:
	_weg.size = Vector2(190, 52)
	_weg.position = Vector2((size.x - 190.0) * 0.5, veilig().end.y - 84.0)
	_enzo.leg(Vector2(size.x - 34.0, _blad().end.y - 4.0), Rect2(12.0, _blad().position.y + 8.0, size.x - 92.0, 96.0))

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION or not _slag.is_empty(): return
	if e is InputEventScreenTouch and e.index == 0 or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_enzo.verder()
		_stil = 0.0
		if e.pressed:
			_begin = e.position
			_vinger = e.position
			if _gezet.size() < 3: for i in 3: if not _gezet.has(i) and e.position.distance_to(_thuis(i) - Vector2(0, 22)) < 54.0: _sleept = i
			if _sleept >= 0: Geluid.speel("plop", -10.0)
			return
		if _sleept < 0: return
		var n := _sleept
		_sleept = -1
		if e.position.distance_to(_begin) < 10.0 or _blad().has_point(e.position): _stempel(n)      # een tik op het stempel is genoeg
	elif (e is InputEventScreenDrag and e.index == 0 or e is InputEventMouseMotion) and _sleept >= 0: _vinger = e.position

func _stempel(i: int) -> void:
	_slag = {"n": i, "van": _vinger, "t": 0.0}
	if not Hoofd.rust:
		await get_tree().create_timer(0.24).timeout
		if not is_inside_tree(): return
	Geluid.speel("bonk", -4.0)
	_gezet[i] = 0.0
	if not Hoofd.rust: await get_tree().create_timer(0.22).timeout
	_slag = {}
	if not is_inside_tree() or _gezet.size() < 3: return
	if not Hoofd.rust: await get_tree().create_timer(0.7 if not Hoofd.vlug else 0.1).timeout
	if not is_inside_tree(): return
	if _nr == STUKKEN.size() - 1:
		_klaar = true
		await _enzo.zeg("pakt_niet")
		if not is_inside_tree(): return
	_weg.text = "verder" if _klaar else "het volgende stuk"
	_weg.show()

func _volgende() -> void:
	if _klaar: return _leg_weg()
	_nr += 1
	_gezet = {}
	_weg.hide()
	Geluid.speel("papier", -4.0)
	_stil = 0.0

func _process(delta: float) -> void:
	_t += delta
	_stil += delta
	for i: int in _gezet: _gezet[i] += delta
	if not _slag.is_empty(): _slag["t"] += delta
	if not _hint and _stil > 7.0 and _gezet.is_empty() and _nr == 0:
		_hint = true
		_enzo.zeg("stempel_maar")
	queue_redraw()

func _draw() -> void:
	draw_texture_rect(HOUT, Rect2(Vector2.ZERO, Vector2(size.x, maxf(size.y, size.x * 2.25))), false, Color(0.84, 0.82, 0.95))
	var s: Dictionary = STUKKEN[_nr]
	var r := _blad()
	draw_rect(Rect2(r.position + Vector2(4, 6), r.size), Color(0.08, 0.05, 0.1, 0.4))
	draw_colored_polygon(Papier.schuif(Papier.rand(r.size, 30 + _nr, 1, 30.0), r.position), Papier.van(s["soort"])["papier"])
	draw_string(Stijl.KNOP, r.position + Vector2(18, 26), s["van"], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(Papier.van(s["soort"])["inkt"], 0.7))
	var fs := 21.0 if size.x < 470.0 else 26.0
	var l: Array = []
	while fs > 12.0:
		l = Voorpagina.breek(s["tekst"], Papier.letter(s["soort"]), Papier.maat(s["soort"], fs), r.size.x - 40.0)
		if l.size() * fs * 1.34 < r.size.y * 0.42 - 44.0: break
		fs -= 0.5
	var y := r.position.y + 34.0 + fs
	for q: String in l:
		Papier.schrijf(self, s["soort"], q, Vector2(r.position.x + 18.0, y), fs)
		y += fs * 1.34
	for i in 3:                                                   # de drie vakjes
		var v := _vak(i)
		var aan := _gezet.has(i)
		var leeg: bool = s["vak"][i] == ""
		var a := clampf(float(_gezet.get(i, 0.0)) * 5.0, 0.0, 1.0) if aan else 0.0
		if not aan:
			for k in int(v.size.x / 9.0): for ly: float in [v.position.y, v.end.y]: draw_rect(Rect2(v.position.x + k * 9.0, ly, 5, 1.5), Color(0.2, 0.15, 0.2, 0.3))
			continue
		var kl := Color(KLEUR[i], (0.85 if not leeg else 0.5) * a)
		draw_rect(v, kl, false, 2.5)
		draw_string(Papier.TYP, v.position + Vector2(9, minf(18.0, v.size.y * 0.42)), VRAAG[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, kl)
		if leeg: continue
		var n := int(maxf(0.0, _gezet[i] - 0.3) * 26.0) if not Hoofd.rust else 99      # het vakje vult zich vanzelf
		var f2 := 20
		while f2 > 11 and Stijl.LEES_VET.get_string_size(s["vak"][i], HORIZONTAL_ALIGNMENT_LEFT, -1, f2).x > v.size.x - 20.0: f2 -= 1
		draw_string(Stijl.LEES_VET, Vector2(v.position.x + 12.0, v.end.y - maxf(5.0, v.size.y * 0.16)), str(s["vak"][i]).left(n), HORIZONTAL_ALIGNMENT_LEFT, -1, f2, Color("2b2833"))
	if _weg.visible: return
	var k := Platen.plaat("bron_straat", "stempelkussen#open" if _stil < 6.0 or int(_t * 2.0) % 2 == 0 else "stempelkussen#dicht")
	draw_texture_rect_region(k.tex.atlas, Rect2(Vector2(size.x * 0.5 - 26.0, veilig().end.y - 150.0), k.tex.region.size * 1.6), k.tex.region)
	for i in 3:
		if _gezet.has(i): continue
		var p := _thuis(i) + Vector2(sin(_t * 7.0) * 3.0 if i == 0 and _stil > 4.0 else 0.0, 0)
		if _sleept == i: p = _vinger + Vector2(0, 20)
		if not _slag.is_empty() and _slag["n"] == i: p = (_slag["van"] as Vector2).lerp(_vak(i).get_center() + Vector2(0, 20), clampf(_slag["t"] / 0.22, 0.0, 1.0))
		_teken_stempel(i, p, not _slag.is_empty() and _slag["n"] == i and _slag["t"] > 0.2)
	if not _slag.is_empty() and _gezet.has(_slag["n"]): _teken_stempel(_slag["n"], _vak(_slag["n"]).get_center() + Vector2(0, 20), true)

func _teken_stempel(i: int, voet: Vector2, neer: bool) -> void:
	var q := Platen.plaat("bron_straat", PLAAT[i] + ("#neer" if neer else ""))
	var s := 2.2
	draw_texture_rect_region(q.tex.atlas, Rect2(voet + Vector2(-q.tex.region.size.x * 0.5, -q.tex.region.size.y) * s, q.tex.region.size * s), q.tex.region)
	if neer: return
	var t: String = str(VRAAG[i]).to_lower()
	var b := Stijl.KNOP.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	draw_string_outline(Stijl.KNOP, voet + Vector2(-b * 0.5, 16), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 6, Color("2a1f2b"))
	draw_string(Stijl.KNOP, voet + Vector2(-b * 0.5, 16), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("fbf0d4"))

func _leg_weg() -> void:
	if _sluit: return
	_sluit = true
	klaar.emit({})
func terug() -> bool:
	_leg_weg()
	return true
func stand() -> Dictionary: return {"stempels": _nr, "gezet": _gezet.size(), "af": _klaar}
func vlakken() -> Dictionary:
	var uit := {}
	for i in 3: if not _gezet.has(i): uit["stempel%d" % i] = Rect2(_thuis(i) - Vector2(12, 40), Vector2(24, 24))
	uit["blad"] = Rect2(_blad().get_center() - Vector2(10, 10), Vector2(20, 20))
	return uit
