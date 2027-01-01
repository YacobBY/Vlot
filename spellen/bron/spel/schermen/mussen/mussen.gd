# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het gerucht: zes mussen op de rand van de luifel, en jij bent de derde. Je hoort een zin, verandert een woord en fluistert hem door. Nummer zes roept wat ervan over is, en de stad doet er iets mee.
##   var u := await Hoofd.nu.vraag("mussen")      u["keuze"] = "ving" | "aaide" | "was" | "monster" | "eend": het laatste dat het kind ervan maakte
## Wat mus 4, 5 en 6 eraan veranderen ligt vast (verhalen/uitgeschreven/bron-1.md); het spelletje "Gehoord" rekent zoiets echt uit.
const RIJ := {"zag": ["zag", "ving", "aaide", "was"], "beest": ["beest", "monster", "eend"]}
const DOOR := {
	"ving": ["Een portier ving een beest in het water.", "Een portier ving een beest in een koffer."],
	"aaide": ["Elke gast aaide een beest in het water.", "Elke gast aaide een beest in de gracht."],
	"was": ["Een portier was een beest in het water.", "De portier was een beest in het water."],
	"monster": ["Een gast zag twee monsters in het water.", "Twee monsters zag een gast in het water."],
	"eend": ["Een gast zag een eend in het water.", "Een gast zag een eend in het water."]}
var _achter := Sprite2D.new()
var _mus: Array[Sprite2D] = []
var _f := 1.0
var _x := 0.0
var _y := 0.0
var _houding: Array = ["rust", "rust", "rust", "rust", "rust", "rust"]
var _laag := Control.new()
var _zin := ""
var _rood := {}                         ## woorden die net veranderd zijn
var _bij := 0                           ## boven welke mus het strookje nu hangt
var _sx := 0.0
var _fase := "hoor"                     ## hoor, jij, door, einde
var _werk := "zag"
var _wie := "beest"
var _vakken: Array = []                 ## [Rect2, woord]
var _knop := Button.new()
var _nog := Button.new()
var _t := 0.0
var _stil := 0.0
var _stad := ""
var _keuze := ""
var _tik := false
var _weg := false

func begin(_g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var q := Platen.plaat("bron_luifel", "achter")
	_achter.texture = q.tex
	_achter.centered = false
	add_child(_achter)
	for i in 6:
		var s := Sprite2D.new()
		s.centered = false
		add_child(s)
		_mus.append(s)
	_laag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_laag.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_laag.draw.connect(_teken)
	add_child(_laag)
	_laag.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for b: Array in [[_knop, "fluister", "fluister door"], [_nog, "nog_een", "nog een keer"]]:
		b[0].name = b[1]
		b[0].text = b[2]
		b[0].focus_mode = Control.FOCUS_NONE
		b[0].add_theme_font_size_override("font_size", 19)
		b[0].hide()
		add_child(b[0])
	_nog.theme_type_variation = "Zacht"
	_knop.pressed.connect(_op_knop)
	_nog.pressed.connect(_opnieuw)
	resized.connect(_leg)
	_leg()
	_opnieuw()

func _leg() -> void:
	_f = maxf(size.x / 270.0, size.y / 480.0)
	_x = (size.x - 270.0 * _f) * 0.5
	_y = size.y - 480.0 * _f
	_achter.scale = Vector2(_f, _f)
	_achter.position = Vector2(_x, _y)
	for i in 6:
		_mus[i].scale = Vector2(_f, _f)
		_mus[i].position = _plek(i)
	_knop.size = Vector2(170, 52)
	_nog.size = Vector2(150, 52)
	_knop.position = Vector2(size.x * 0.5 - 85.0 if not _nog.visible else size.x * 0.5 + 6.0, veilig().position.y + 250.0)
	_nog.position = Vector2(size.x * 0.5 - 158.0, _knop.position.y)
	_laag.queue_redraw()

func _plek(i: int) -> Vector2: return Vector2(_x + [24, 68, 113, 157, 201, 246][i] * _f, _y + (297 + 120) * _f)

func _wacht(s: float) -> void:
	_tik = false
	var t := 0.0
	while t < (0.02 if Hoofd.rust else s * (0.35 if Hoofd.vlug else 1.0)) and not _tik and is_inside_tree():
		await get_tree().process_frame
		t += get_process_delta_time()

func _opnieuw() -> void:
	_fase = "hoor"
	_werk = "zag"
	_wie = "beest"
	_keuze = ""
	_stad = ""
	_rood = {}
	_knop.hide()
	_nog.hide()
	_houding = ["fluistert", "luistert", "kijkL", "rust", "rust", "rust"]
	_zin = str(Vel.los()["gerucht1"])
	_bij = 0
	_sx = _plek(0).x
	Geluid.speel("ritsel_1", -8.0)
	await _wacht(3.2)
	if not is_inside_tree(): return
	_houding = ["rust", "fluistert", "luistert", "kijkL", "rust", "rust"]
	_zin = str(Vel.los()["gerucht2"])
	_rood = {"beest": true}
	_bij = 1
	Geluid.speel("plak", -6.0)
	await _wacht(3.0)
	if not is_inside_tree(): return
	_fase = "jij"
	_stil = 0.0
	_bij = 2
	_rood = {}
	_houding = ["kijkR", "kijkR", "rust", "scheef", "kijkL", "rust"]
	_laag.queue_redraw()

func _woorden() -> Array:
	return ["Een", "gast", _werk, "een", _wie, "in", "het", "water."] if _fase == "jij" else Array(_zin.split(" "))

func _gui_input(e: InputEvent) -> void:
	if not is_tik(e): return
	accept_event()
	_tik = true
	_stil = 0.0
	if _fase != "jij": return
	for v: Array in _vakken: if (v[0] as Rect2).grow(8.0).has_point(e.position):
		if v[1] == _werk:                                     # een van de twee: wie het ene verandert, krijgt het andere weer zoals het was
			_werk = RIJ["zag"][(RIJ["zag"].find(_werk) + 1) % RIJ["zag"].size()]
			_wie = "beest"
		else:
			_wie = RIJ["beest"][(RIJ["beest"].find(_wie) + 1) % RIJ["beest"].size()]
			_werk = "zag"
		Geluid.speel("lood", -5.0)
		_knop.visible = _werk != "zag" or _wie != "beest"
		_leg()
		return

func _op_knop() -> void:
	if _fase == "jij": _geef_door()
	elif _fase == "einde": _klaar()

func _geef_door() -> void:
	_keuze = _werk if _werk != "zag" else _wie
	var eind: Dictionary = Vel.los()["gerucht_einde"].get(_keuze, {"roept": "", "stad": ""})
	var was := " ".join(PackedStringArray(_woorden()))
	_fase = "door"
	_knop.hide()
	_zin = was
	for i in 3:
		_bij = 2 + i
		_houding = ["rust", "rust", "rust", "rust", "rust", "rust"]
		_houding[2 + i] = "fluistert"
		_houding[3 + i] = "luistert"
		_rood = {}
		await _wacht(1.1)
		if not is_inside_tree(): return
		var nu: String = DOOR[_keuze][i] if i < 2 else eind["roept"]
		for w in nu.split(" "): if not w in Array(_zin.split(" ")): _rood[w] = true
		_zin = nu
		_bij = 3 + i
		Geluid.speel("plak", -6.0)
		await _wacht(2.3)
		if not is_inside_tree(): return
	_houding = ["schrik", "lacht", "lacht", "rust", "schrik", "roept"] if _keuze != "eend" else ["slaapt", "slaapt", "rust", "slaapt", "rust", "gaapt"]
	Geluid.speel("krijs" if _keuze != "eend" else "gaap", -8.0)
	_rood = {}
	_stad = eind["stad"]
	_fase = "einde"
	_knop.text = "verder"
	_knop.show()
	_nog.show()
	_leg()

func _process(delta: float) -> void:
	_t += delta
	_stil += delta
	for i in 6:
		var h: String = _houding[i]
		var n := "mus%d/%s" % [i + 1, h]
		if not Platen.heeft("bron_mussen", n): n += "A" if fmod(_t + i * 0.1, 0.4) < 0.2 else "B"
		if not Platen.heeft("bron_mussen", n) or h == "rust" and fmod(_t + i * 1.7, 3.9) < 0.14: n = "mus%d/%s" % [i + 1, "knipper" if h == "rust" else "rust"]
		var q := Platen.plaat("bron_mussen", n)
		_mus[i].texture = q.tex
		_mus[i].offset = q.schuif
	_sx = lerpf(_sx, _plek(_bij).x, 1.0 - exp(-delta * 7.0))
	_laag.queue_redraw()

## Het strookje papier met de zin, met een puntje naar wie hem nu heeft. Als het jouw beurt is wiebelen de twee woorden die je kunt veranderen.
func _teken() -> void:
	var v := veilig()
	var groot := _fase in ["jij", "einde"]
	var fs := 25.0 if size.x < 470.0 else 32.0
	var b := minf(size.x - 28.0, 520.0)
	var regels: Array = [[]]
	var x := 0.0
	for w: String in _woorden():
		var wb := Papier.breed("briefje", w, fs)
		if x > 0.0 and x + wb > b - 28.0:
			regels.append([])
			x = 0.0
		regels[-1].append([w, x, wb])
		x += wb + fs * 0.3
	var h := regels.size() * fs * 1.45 + 24.0
	var y := v.position.y + 70.0
	var r := Rect2((size.x - b) * 0.5, y, b, h)
	var punt := Vector2(clampf(_sx, r.position.x + 20.0, r.end.x - 20.0), r.end.y)
	var mus := Vector2(_sx, _plek(_bij).y - 40.0 * _f)
	_laag.draw_colored_polygon(PackedVector2Array([punt + Vector2(-11, -3), punt + Vector2(11, -3), punt.lerp(mus, 0.16 if not groot else 0.1) + Vector2((_sx - punt.x) * 0.3, 0)]), Color("fbf6e6"))
	_laag.draw_set_transform(r.position)
	Papier.leg(_laag, Papier.rand(r.size, 23, 1, 26.0), Color("fbf6e6"), 5.0)
	_laag.draw_set_transform(Vector2.ZERO)
	_vakken = []
	var wy := y + 12.0 + fs
	for regel: Array in regels:
		for w: Array in regel:
			var kan: bool = _fase == "jij" and w[0] in [_werk, _wie]
			var wip := sin(_t * (6.0 if _stil < 7.0 else 11.0) + (0.0 if w[0] == _werk else 1.6)) * (1.6 if _stil < 7.0 else 3.4) if kan else 0.0
			var p := Vector2(r.position.x + 14.0 + w[1], wy + wip)
			if kan:
				var vak := Rect2(p.x - 5.0, p.y - fs, w[2] + 10.0, fs * 1.32)
				_laag.draw_rect(vak, Color("f6dd92"))
				_laag.draw_rect(vak, Color("c4362f"), false, 2.0)
				_vakken.append([Rect2(vak.position - Vector2(0, wip), vak.size), w[0]])
			_laag.draw_string(Stijl.LEES, p, w[0], HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(fs), Color("c4362f") if _rood.has(w[0]) else Color("2b2733"))
		wy += fs * 1.45
	if _stad != "":                                              # en wat de stad ermee doet
		var ty := _knop.position.y + 84.0
		var regels2 := Voorpagina.breek(_stad, Stijl.LEES, 17, b - 28.0)
		var vak2 := Rect2(r.position.x, ty - 24.0, b, regels2.size() * 23.0 + 20.0)
		_laag.draw_rect(Rect2(vak2.position + Vector2(2, 4), vak2.size), Color(0.1, 0.05, 0.1, 0.35))
		_laag.draw_rect(vak2, Color("2d3a3c"))
		_laag.draw_rect(vak2.grow(-3.0), Color("c79a55"), false, 2.0)
		for q: String in regels2:
			_laag.draw_string(Stijl.LEES, Vector2(r.position.x + 14.0, ty), q, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("f4efdd"))
			ty += 23.0
	if _fase == "jij":                                           # dit ben jij
		var m := _plek(2) - Vector2(0, 52.0 * _f)
		_laag.draw_rect(Rect2(m.x - 19.0, m.y - 24.0, 38, 24), Color("2a1f2b"))
		_laag.draw_rect(Rect2(m.x - 17.5, m.y - 22.5, 35, 21), Color("e7b64f"))
		_laag.draw_string(Stijl.KNOP, Vector2(m.x - 9.0, m.y - 6.0), "jij", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("2b2733"))

func _klaar() -> void:
	if _weg: return
	_weg = true
	klaar.emit({"keuze": _keuze})
func terug() -> bool:
	_klaar()
	return true
func _leg_weg() -> void:                                          ## voor de proefspeler
	if _fase == "jij" and _keuze == "":
		_werk = "ving"
		_geef_door()
	elif _fase == "einde": _klaar()
func stand() -> Dictionary: return {"mussen": _fase, "keuze": _keuze}
func vlakken() -> Dictionary:
	var uit := {}
	for v: Array in _vakken: uit["keus:" + str(v[1])] = v[0]
	return uit
