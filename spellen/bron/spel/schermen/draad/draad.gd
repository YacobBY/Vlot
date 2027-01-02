# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het prikbord. Trek een rode draad van het ene knipsel naar het andere: kunnen ze niet allebei waar zijn, dan blijft hij strak staan en hangt er een vraag aan. Kunnen ze wel samen, dan zakt hij slap
## naar beneden en rolt terug op de klos. Verder gebeurt er niets.
##   var s := await Hoofd.nu.ga("draad", {"knipsels": [{"id": "foto", "soort": "foto", "tekst": "..."}], "paren": [{"a": "foto", "b": "havenboek", "vraag": "Beest of boomstam?"}], "nodig": "...", "bijten": [["krat", "havenboek"]]})      bijten = paren die elkaar ook tegenspreken, zonder vraag erbij
##   s.verbonden   een paar gevonden        s.gereed   het kind wil verder (er hangt minstens een vraag)
signal verbonden(paar: Dictionary)
signal los(a: String, b: String)
signal gereed(paren: Array)
var gevonden: Array = []
var hints: Array = []
var _g := {}
var _kaarten := {}                      ## id -> Kaart
var _draad := Control.new()
var _verder := Button.new()
var _vanaf := ""
var _vinger := Vector2.ZERO
var _slap: Array = []                   ## draden die vallen: [a, b, t]
var _strak := {}                        ## vraag -> trilling
var _t := 0.0
var _stil := 0.0
var _ballon := PanelContainer.new()
var _tekst := Label.new()
var _enzo: Node2D

func begin(g: Dictionary) -> void:
	_g = g
	mouse_filter = Control.MOUSE_FILTER_STOP
	Geluid.sfeer("binnen")
	var a := AtlasTexture.new()                                  # het kurk van het echte prikbord in de redactie
	a.atlas = Platen.beeld("redactie", "achter")
	a.region = Rect2(30, 22, 176, 142)
	var kurk := TextureRect.new()
	kurk.texture = load("res://beeld/krant/kurk.png")
	kurk.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	kurk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	kurk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(kurk)
	kurk.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for q: Dictionary in g["knipsels"]:
		var k := Kaart.new()
		k.gegevens = q
		k.mouse_filter = Control.MOUSE_FILTER_IGNORE
		k.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR      # letters die scheef hangen moeten zacht blijven
		add_child(k)
		_kaarten[q["id"]] = k
	_draad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_draad.draw.connect(_teken)
	add_child(_draad)
	_draad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_enzo = preload("res://schermen/krant/krant.gd").Hanger.new()
	add_child(_enzo)
	_tekst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ballon.add_child(_tekst)
	_ballon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ballon.hide()
	add_child(_ballon)
	_verder.name = "verder"
	_verder.text = "verder"
	_verder.focus_mode = Control.FOCUS_NONE
	_verder.pressed.connect(func() -> void: gereed.emit(gevonden))
	_verder.hide()
	add_child(_verder)
	resized.connect(_leg)
	_leg()

func _leg() -> void:
	var v := veilig()
	var n := _kaarten.size()
	var kol := 2
	var rijen := ceili(n / float(kol))
	var onder := 92.0
	var b := minf((size.x - 30.0) / kol, 250.0)
	var h := (v.size.y - onder - 18.0) / rijen
	var i := 0
	for id: String in _kaarten:
		var k: Kaart = _kaarten[id]
		k.leg(Vector2(b - 8.0, h - 30.0), i)
		var x := size.x * 0.5 + (i % kol - 0.5) * b
		k.position = Vector2(x - k.size.x * 0.5, v.position.y + 26.0 + (i / kol) * h + (10.0 if i % kol == 1 else 0.0) + (h - 30.0 - k.size.y) * 0.4)
		i += 1
	_enzo.position = Vector2(size.x - 44.0, v.end.y - onder)
	_verder.reset_size()
	_verder.size = Vector2(150, 52)
	_verder.position = Vector2(14, v.end.y - 62.0)
	_leg_ballon()

func _leg_ballon() -> void:
	_ballon.reset_size()
	_ballon.position = Vector2(maxf(10.0, size.x - 92.0 - _ballon.size.x), veilig().end.y - 88.0)

func zeg(id: String) -> void:
	_tekst.add_theme_font_size_override("font_size", 18)
	_tekst.text = "\n".join(PackedStringArray(Voorpagina.breek(Zinnen.tekst(id), Stijl.LEES, 18, size.x - 140.0)))
	_ballon.show()
	_enzo.praat = true
	_leg_ballon()
	Geluid.stem("nl/" + id)
	if Hoofd.rust: return
	var s := 1.2 + 0.06 * _tekst.text.length()
	await get_tree().create_timer(s * 0.6).timeout
	if is_instance_valid(_enzo): _enzo.praat = false
	await get_tree().create_timer(s * 0.8).timeout
	if is_instance_valid(_ballon): _ballon.hide()

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch and e.index == 0 or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_stil = 0.0
		if e.pressed:
			var id := _op(e.position)
			if _vanaf != "" and id != "" and id != _vanaf:       # tikken mag ook: eerst het ene, dan het andere
				_verbind(_vanaf, id)
				_vanaf = ""
			else:
				_vanaf = id
				if id != "": Geluid.speel("plak", -8.0)
			_vinger = e.position
		elif _vanaf != "":
			var id := _op(e.position)
			if id != "" and id != _vanaf:
				_verbind(_vanaf, id)
				_vanaf = ""
			elif id == "":
				_laat_vallen(_punt(_vanaf), e.position)
				_vanaf = ""
			else: _vinger = _punt(id) + Vector2(30, 40)
		_draad.queue_redraw()
	elif (e is InputEventScreenDrag and e.index == 0 or e is InputEventMouseMotion) and _vanaf != "":
		_vinger = e.position
		_draad.queue_redraw()

func _op(p: Vector2) -> String:
	for id: String in _kaarten: if Rect2(_kaarten[id].position, _kaarten[id].size).grow(5.0).has_point(p): return id
	return ""
func _punt(id: String) -> Vector2: return _kaarten[id].position + Vector2(_kaarten[id].size.x * 0.5, 6.0)

func _verbind(a: String, b: String) -> void:
	for p: Dictionary in _g["paren"]: if p["a"] == a and p["b"] == b or p["a"] == b and p["b"] == a:
		if p in gevonden: return
		gevonden.append(p)
		_strak[p["vraag"]] = 1.0
		Geluid.speel("draad")
		_enzo.even("luistert", 1.2)
		verbonden.emit(p)
		var nodig: Array = _g["nodig"] if _g.get("nodig") is Array else [_g["nodig"]] if str(_g.get("nodig", "")) != "" else []
		if nodig.is_empty() or gevonden.any(func(q: Dictionary) -> bool: return q["vraag"] in nodig):
			_verder.show()
			_ballon.hide()                                       # de knop komt waar de ballon hing; wat Enzo zei is nu gedaan
		return
	for q: Array in _g.get("bijten", []): if q[0] == a and q[1] == b or q[0] == b and q[1] == a:      # ze spreken elkaar tegen, maar er is nog niemand voor: de draad blijft hangen, met een leeg kaartje (een goede tegenspraak krijgt nooit een slappe draad)
		var p := {"a": a, "b": b, "vraag": "  "}
		if gevonden.any(func(g: Dictionary) -> bool: return g["a"] in [a, b] and g["b"] in [a, b]): return
		gevonden.append(p)
		_strak[p["vraag"]] = 1.0
		Geluid.speel("draad")
		verbonden.emit(p)
		return
	_laat_vallen(_punt(a), _punt(b))
	los.emit(a, b)

func _laat_vallen(a: Vector2, b: Vector2) -> void:
	Geluid.speel("draad_slap", -4.0)
	_slap.append([a, b, 0.0])

func _process(delta: float) -> void:
	_t += delta
	_stil += delta
	for q: Array in _slap: q[2] += delta * 1.5
	_slap = _slap.filter(func(q: Array) -> bool: return q[2] < 1.0)
	for v: String in _strak: _strak[v] = move_toward(_strak[v], 0.0, delta * 0.9)
	if not _slap.is_empty() or _vanaf != "" or not _strak.is_empty() or _wijst() != "": _draad.queue_redraw()

## Blijft het stil, dan gloeien twee knipsels even op die niet allebei waar kunnen zijn.
func _wijst() -> String:
	if gevonden.is_empty() and _stil > 14.0 and fmod(_stil, 6.0) < 1.6: return str(_g["paren"][0]["vraag"])
	return ""

func _bocht(a: Vector2, b: Vector2, zak: float, k: Color, dik: float) -> void:
	var p := PackedVector2Array()
	for i in 25:
		var g := i / 24.0
		p.append(a.lerp(b, g) + Vector2(0, sin(g * PI) * zak))
	_draad.draw_polyline(Transform2D(0.0, Vector2(1.5, 3.0)) * p, Color(0.1, 0.05, 0.1, 0.35), dik)
	_draad.draw_polyline(p, k, dik)
	_draad.draw_polyline(Transform2D(0.0, Vector2(0, -0.8)) * p, k.lightened(0.3), 1.0)

func _teken() -> void:
	var rood := Color("c4362f")
	if _wijst() != "": for id: String in [_g["paren"][0]["a"], _g["paren"][0]["b"]]: _draad.draw_rect(Rect2(_kaarten[id].position, _kaarten[id].size).grow(4.0), Color(1, 0.88, 0.4, 0.5 + 0.4 * sin(_t * 6.0)), false, 4.0)
	for id: String in _kaarten:                                  # de punaises
		var q := _punt(id)
		_draad.draw_circle(q + Vector2(1.5, 2.5), 7.0, Color(0.1, 0.05, 0.1, 0.4))
		_draad.draw_circle(q, 6.5, Color("2a1f2b"))
		_draad.draw_circle(q, 5.2, Color("e7b64f"))
		_draad.draw_circle(q + Vector2(-1.5, -1.8), 1.7, Color("fff3c9"))
	for q: Array in _slap: _bocht(q[0], (q[1] as Vector2).lerp(q[0], q[2] * q[2]) + Vector2(0, q[2] * 120.0), 30.0 + q[2] * 130.0, Color(rood, 1.0 - q[2] * 0.6), 3.0)
	if _vanaf != "": _bocht(_punt(_vanaf), _vinger, maxf(4.0, 46.0 - _punt(_vanaf).distance_to(_vinger) * 0.14), rood, 3.0)
	for p: Dictionary in gevonden:
		var a := _punt(p["a"])
		var b := _punt(p["b"])
		_bocht(a, b, sin(_t * 46.0) * 7.0 * float(_strak.get(p["vraag"], 0.0)), rood, 3.4)
	for p: Dictionary in gevonden:                               # de vraag hangt in het midden
		var m := _punt(p["a"]).lerp(_punt(p["b"]), 0.5)
		var fs := 19
		while fs > 12 and Papier.KOP.get_string_size(p["vraag"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 36.0 > size.x: fs -= 1
		var w: float = maxf(74.0, Papier.KOP.get_string_size(p["vraag"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 24.0)      # er mag ook niets op staan: dan is de vraag aan jou
		var r := Rect2(Vector2(clampf(m.x - w * 0.5, 6.0, size.x - w - 6.0), m.y + 8.0), Vector2(w, 36.0))
		var vrij := r                                             # het kaartje zakt tot het niet meer over een zin heen hangt: die wil je kunnen teruglezen
		while vrij.end.y < veilig().end.y - 70.0 and _kaarten.values().any(func(q: Kaart) -> bool: return Rect2(q.position, q.size).grow(-3.0).intersects(vrij)): vrij.position.y += 6.0
		if vrij.end.y < veilig().end.y - 70.0: r = vrij
		_draad.draw_line(m, Vector2(m.x, r.position.y + 2.0), rood, 2.0)
		_draad.draw_rect(Rect2(r.position + Vector2(2, 3), r.size), Color(0.1, 0.05, 0.1, 0.4))
		_draad.draw_rect(r, Color("2a1f2b"))
		_draad.draw_rect(r.grow(-1.5), Color("fff8e2"))
		_draad.draw_string(Papier.KOP, r.position + Vector2(12, 25), p["vraag"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("a5322b"))

func proef() -> void:
	if gevonden.size() < _g["paren"].size(): _verbind(_g["paren"][gevonden.size()]["a"], _g["paren"][gevonden.size()]["b"])
	else: gereed.emit(gevonden)
func stand() -> Dictionary: return {"draad": gevonden.size()}
func vlakken() -> Dictionary:
	var uit := {}
	for id: String in _kaarten: uit["knipsel:" + id] = Rect2(_kaarten[id].position, _kaarten[id].size)
	return uit

## Een knipsel aan het bord: een paar regels, in de letter en op het papier van waar ze vandaan komen.
class Kaart extends Control:
	var gegevens := {}
	var _regels: Array = []
	var _fs := 17.0
	var _rand := PackedVector2Array()
	func leg(m: Vector2, nr: int) -> void:
		var soort: String = gegevens["soort"]
		_fs = 19.0
		while _fs > 12.0:
			_regels = _breek(soort, _fs, m.x - 20.0)
			if _regels.size() * _fs * 1.28 + 46.0 <= m.y: break
			_fs -= 0.5
		size = Vector2(m.x, _regels.size() * _fs * 1.28 + 44.0)
		_rand = Papier.rand(size, nr * 31 + 7, 1, 24.0)
		rotation = [-0.018, 0.014, 0.01, -0.012, 0.016, -0.01][nr % 6]
		pivot_offset = Vector2(size.x * 0.5, 6.0)
		queue_redraw()
	func _breek(soort: String, fs: float, b: float) -> Array:
		var uit: Array = []
		var regel := ""
		for w: String in str(gegevens["tekst"]).split(" ", false):
			var nieuw := w if regel == "" else regel + " " + w
			if regel != "" and Papier.breed(soort, nieuw, fs) > b:
				uit.append(regel)
				regel = w
			else: regel = nieuw
		uit.append(regel)
		return uit
	func _draw() -> void:
		if _rand.size() < 3: return
		var soort: String = gegevens["soort"]
		var s := Papier.van(soort)
		Papier.leg(self, _rand, s["papier"], 3.0)
		var van := str(gegevens.get("van", ""))
		var vs := 13
		while vs > 8 and Stijl.KNOP.get_string_size(van, HORIZONTAL_ALIGNMENT_LEFT, -1, vs).x > size.x - 18.0: vs -= 1
		draw_string(Stijl.KNOP, Vector2(10, 28), van, HORIZONTAL_ALIGNMENT_LEFT, -1, vs, Color(s["inkt"], 0.72))
		var y := 30.0 + _fs
		for r: String in _regels:
			Papier.schrijf(self, soort, r, Vector2(10, y), _fs)
			y += _fs * 1.28
