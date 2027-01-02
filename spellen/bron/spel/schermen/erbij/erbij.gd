# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Erbij geweest. Enzo klapt het raam open, en beneden ligt de kade: acht tellen. Niemand zegt dat je moet opletten. Daarna ligt er een vel met zeven gaten, en het kind vult zijn eigen verklaring in. En dan zie je
## er twee: wat er gebeurde, en wat het kind heeft ingevuld, precies zo. Waar ze verschillen loopt de ene gewoon door. Er komt geen cijfer.
##   var u := await Hoofd.nu.vraag("erbij")          u = {"mijn": {...}, "goed": 4}       de verklaring komt als stuk op het bureau ("verklaring", in Staat)
const Film := preload("res://schermen/erbij/kadefilm.gd")
const GATEN := [["eerst", {"bakker": "de bakker", "zeehond": "Zeehond", "kind": "een kind"}], ["koffers", {1: "één koffer", 2: "twee koffers", 3: "drie koffers"}], ["kinderen", {2: "twee", 3: "drie", 4: "vier"}],
	["vlag", {"groen": "groen", "geel": "geel", "rood": "rood"}], ["meeuw", {"paal": "de paal", "bank": "de bank", "dak": "het dak"}], ["poot", {"links": "links", "rechts": "rechts"}], ["vuurtoren", {"niets": "niets", "hoed": "een hoed", "mast": "een mast"}]]
var fase := "raam"                       ## raam (nog dicht), film, vel, twee, klaar
var mijn := {}
var _film := Film.new()
var _jouw := Film.new()
var _lijst := TextureRect.new()
var _muur := TextureRect.new()           ## boven het raam, op een lange telefoon
var _luik := ColorRect.new()
var _regels: Array = []                  ## ["Het eerst stapte ", " af."]
var _kop := ""
var _slot := ""
var _nu := 0
var _vel := Control.new()
var _rijen: Array[Button] = []
var _kaarten: Array[Button] = []
var _klaar := Button.new()
var _nog := Button.new()
var _enzo := EnzoZegt.new()
var _t := 0.0
var _stil := 0.0
var _gespeeld := 0
var _sluit := false

func begin(_g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var tekst: Array = Vel.los()["verklaring"]
	_kop = tekst[0]
	_slot = tekst[-1]
	for r: String in tekst.slice(1, -1): _regels.append([r.get_slice("[", 0), r.get_slice("]", 1)])
	var muur := ColorRect.new()
	muur.color = Color("4b3b46")
	muur.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(muur)
	muur.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_muur.texture = Platen.beeld("brug", "boven")
	_muur.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_muur.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_muur.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_muur)
	for f: KadeFilm in [_film, _jouw]: add_child(f)
	_lijst.texture = Platen.ding("brug", "lijst").tex
	_lijst.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_lijst.stretch_mode = TextureRect.STRETCH_SCALE
	_lijst.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_lijst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_lijst)
	_luik.color = Color("3a3148")
	_luik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_luik)
	_vel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vel.draw.connect(_teken_vel)
	add_child(_vel)
	_vel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for q: Array in [[_klaar, "klaar", "verder"], [_nog, "nog", "nog eens kijken"]]:
		q[0].name = q[1]
		q[0].text = q[2]
		q[0].focus_mode = Control.FOCUS_NONE
		q[0].hide()
		add_child(q[0])
	_nog.theme_type_variation = "Zacht"
	_nog.add_theme_font_size_override("font_size", 17)
	_klaar.pressed.connect(_verder)
	_nog.pressed.connect(func() -> void: _naar("twee"))
	add_child(_enzo)
	resized.connect(_leg)
	_naar("raam")

func _naar(f: String) -> void:
	fase = f
	_t = 0.0
	_stil = 0.0
	_gespeeld = 0
	_maak_rijen()
	_leg()
	match f:
		"raam": Geluid.speel("toeter", -14.0)
		"film": Geluid.speel("luikje_open")
		"vel":
			Geluid.speel("luikje_dicht")
			_enzo.zeg("jij_was_erbij")
		"twee": Geluid.speel("luikje_open")

func _process(delta: float) -> void:
	_t += delta * (1.0 if not Hoofd.vlug else 3.0) if not Hoofd.rust else 9.0
	_stil += delta
	match fase:
		"raam":
			_luik.size.y = size.y
			if _t > 0.9: _naar("film")
		"film":
			_luik.size.y = maxf(0.0, size.y * (1.0 - _t * 3.0))
			_film.t = _t - 0.3
			_geluid(_film.t)
			if _t > Film.DUUR + 0.3: _naar("vel")
		"vel": _vel.queue_redraw()
		"twee", "klaar":
			_luik.size.y = 0.0
			for q: KadeFilm in [_film, _jouw]: q.t = minf(_t - 0.4, Film.DUUR)
			if fase == "twee": _geluid(_film.t)
			if fase == "twee" and _t > Film.DUUR + 0.4:
				fase = "klaar"
				_leg()
				if not Staat.weet("erbij_geweest", false): _enzo.zeg("en_toch")
				Staat.onthoud("erbij_geweest", true)

func _geluid(t: float) -> void:
	while _gespeeld < Film.GELUID.size() and t > Film.GELUID[_gespeeld][0]:
		Geluid.speel(Film.GELUID[_gespeeld][1], Film.GELUID[_gespeeld][2])
		_gespeeld += 1

# ------------------------------------------------------------------ het vel met de gaten

func _woord(i: int) -> String: return str(GATEN[i][1].get(mijn[GATEN[i][0]], "")) if mijn.has(GATEN[i][0]) else ""
func _af() -> bool: return mijn.size() == GATEN.size()

func _maak_rijen() -> void:
	for b in _rijen + _kaarten:
		b.name = "_weg"
		b.queue_free()
	_rijen.clear()
	_kaarten.clear()
	if fase != "vel": return
	for i in GATEN.size():
		var b := Button.new()
		b.name = "gat%d" % i
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func() -> void:
			_nu = i
			_stil = 0.0
			Geluid.speel("tik", -6.0)
			_maak_rijen()
			_leg())
		add_child(b)
		_rijen.append(b)
	if _nu >= GATEN.size(): return
	var l: Array = GATEN[_nu][1].keys()
	for w: Variant in l:
		var b := Button.new()
		b.name = "kaart_%s" % str(w)
		b.text = str(GATEN[_nu][1][w])
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_override("font", Stijl.LEES_VET)
		b.add_theme_font_size_override("font_size", 18 if size.x < 470.0 else 21)
		b.theme_type_variation = "Zacht"
		b.pressed.connect(_kies.bind(w))
		add_child(b)
		_kaarten.append(b)
	move_child(_enzo, -1)

func _kies(w: Variant) -> void:
	_enzo.verder()
	mijn[GATEN[_nu][0]] = w
	Geluid.speel("plak", -4.0)
	_stil = 0.0
	_nu = GATEN.size()
	for i in GATEN.size(): if not mijn.has(GATEN[i][0]):
		_nu = i
		break
	if _af(): Geluid.speel("pen", -4.0)
	_maak_rijen()
	_leg()

func _verder() -> void:
	match fase:
		"vel": if _af():
			_bewaar()
			_naar("twee")
		"klaar": _leg_weg()

## De verklaring is nu een stuk als alle andere: er kan uit geknipt worden.
func _bewaar() -> void:
	var tekst: Array = []
	for i in _regels.size(): tekst.append(str(_regels[i][0]) + _woord(i) + str(_regels[i][1]))
	tekst.append(_slot)
	var eigen: Dictionary = Staat.weet("eigen_stukken", {})
	eigen["verklaring"] = {"soort": "verklaring", "tab": "jij", "hoofdstuk": 7, "kop": _kop, "tekst": tekst}
	Staat.onthoud("eigen_stukken", eigen)
	Staat.onthoud("verklaring", mijn.duplicate())
	_jouw.d = mijn.duplicate()

func goed() -> int: return Film.ECHT.keys().filter(func(k: String) -> bool: return mijn.get(k) == Film.ECHT[k]).size()

# ------------------------------------------------------------------ op het scherm

func _leg() -> void:
	var v := veilig()
	var een := fase in ["raam", "film"]
	_film.visible = fase != "vel"
	_jouw.visible = fase in ["twee", "klaar"]
	_enzo.visible = not een and fase != "twee"
	_lijst.visible = een
	_muur.visible = een
	_luik.visible = een
	_klaar.visible = fase == "vel" and _af() or fase == "klaar"
	_nog.visible = fase == "klaar"
	_klaar.text = "zo was het" if fase == "vel" else "verder"
	_vel.queue_redraw()
	if een:
		var f := maxf(size.x / 270.0, minf(size.y / 360.0, size.x / 270.0))
		_film.kijk = Rect2(0, 0, 270, 360)
		_film.size = Vector2(270, 360) * f
		_film.position = Vector2(0, clampf((size.y - _film.size.y) * 0.4, 0.0, 120.0 * f))
		_muur.size = Vector2(270, 120) * f
		_muur.position = Vector2(0, _film.position.y - _muur.size.y)
		_lijst.position = _film.position
		_lijst.size = _film.size
		_luik.position = Vector2.ZERO
		_luik.size = size
		return
	if fase in ["twee", "klaar"]:
		var naast := size.x > size.y
		var onder := 66.0
		var hoog := (v.size.y - onder - 62.0) * (1.0 if naast else 0.5)
		var b := minf((size.x - 24.0) * (0.5 if naast else 1.0), hoog * 270.0 / 236.0)
		for i in 2:
			var q: KadeFilm = [_film, _jouw][i]
			q.kijk = Rect2(0, 92, 270, 236)
			q.size = Vector2(b, b * 236.0 / 270.0)
			q.position = Vector2(size.x * (0.25 + 0.5 * i) - b * 0.5 if naast else (size.x - b) * 0.5, v.position.y + 30.0 + (0.0 if naast else i * (q.size.y + 28.0)))      # 30: 'Zo ging het' stond met zijn kop tegen de rand van het scherm
		_klaar.size = Vector2(132, 50)
		_klaar.position = Vector2(size.x * 0.5 + 24.0, v.end.y - 58.0)
		_nog.size = Vector2(160, 50)
		_nog.position = Vector2(size.x * 0.5 - 150.0, v.end.y - 58.0)
		_enzo.leg(Vector2(size.x - 36.0, v.position.y + 22.0), Rect2(12.0, v.position.y + 34.0, size.x - 96.0, 96.0))
		return
	# het vel
	var r := _papier()
	var rij := _rijhoog()
	for i in _rijen.size():
		_rijen[i].position = Vector2(r.position.x + 8.0, r.position.y + 46.0 + i * rij)
		_rijen[i].size = Vector2(r.size.x - 16.0, rij)
	var x := 0.0
	var som := 0.0
	for k in _kaarten:
		k.reset_size()
		k.size = Vector2(maxf(86.0, k.get_minimum_size().x + 8.0), 52)
		som += k.size.x + 8.0
	x = (size.x - som + 8.0) * 0.5
	for k in _kaarten:
		k.position = Vector2(x, v.end.y - 66.0)
		x += k.size.x + 8.0
	_klaar.size = Vector2(170, 54)
	_klaar.position = Vector2((size.x - 170.0) * 0.5, v.end.y - 66.0)
	_enzo.leg(Vector2(size.x - 38.0, r.end.y - 2.0) if r.end.y < v.end.y - 130.0 else Vector2(size.x - 38.0, v.position.y), Rect2(14.0, minf(r.end.y + 6.0, v.end.y - 168.0), size.x - 104.0, 92.0))

func _rijhoog() -> float: return clampf((veilig().size.y - 268.0) / GATEN.size(), 36.0, 54.0)
func _papier() -> Rect2:
	var v := veilig()
	var b := minf(size.x - 16.0, 540.0)
	return Rect2((size.x - b) * 0.5, v.position.y + 10.0, b, 46.0 + GATEN.size() * _rijhoog() + 62.0)

func _teken_vel() -> void:
	if fase in ["twee", "klaar"]:
		_vel.draw_rect(Rect2(Vector2.ZERO, size), Color.TRANSPARENT)
		for i in 2:
			var q: KadeFilm = [_film, _jouw][i]
			_vel.draw_rect(Rect2(q.position, q.size).grow(3.0), Color("fbf0d4"), false, 3.0)
			_vel.draw_string(Stijl.LEES_VET, q.position + Vector2(2, -7), ["Zo ging het", "Zoals jij het opschreef"][i], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("fbf0d4"))
		return
	if fase != "vel": return
	var r := _papier()
	_vel.draw_rect(Rect2(Vector2.ZERO, size), Color("4b3b46"))
	var s := Papier.van("verklaring")
	_vel.draw_rect(Rect2(r.position + Vector2(4, 6), r.size), Color(0.08, 0.05, 0.1, 0.4))
	_vel.draw_rect(r.grow(2), Color("2a1f2b"))
	_vel.draw_rect(r, s["papier"])
	for i in int(r.size.x / 22.0): _vel.draw_circle(Vector2(r.position.x + 14 + i * 22, r.position.y + 7), 4.0, Color("4b3b46"))
	_vel.draw_string(Stijl.LEES_VET, r.position + Vector2(16, 38), _kop, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, s["inkt"])
	var rij := _rijhoog()
	for i in _regels.size():
		var y := r.position.y + 46.0 + i * rij
		if i == _nu: _vel.draw_rect(Rect2(r.position.x + 6, y + 1, r.size.x - 12, rij - 2), Color("ffe9a8"))
		_vel.draw_rect(Rect2(r.position.x + 10, y + rij - 1.0, r.size.x - 20, 1), Color(s["inkt"], 0.16))
		var fs := 18 if size.x < 470.0 else 22
		var w := _woord(i)
		var gat := 62.0
		var breed := func(f: int) -> float: return Stijl.LEES.get_string_size(str(_regels[i][0]) + str(_regels[i][1]), HORIZONTAL_ALIGNMENT_LEFT, -1, f).x + (Stijl.LEES_VET.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x + 14.0 if w != "" else gat)
		while fs > 11 and breed.call(fs) > r.size.x - 30.0: fs -= 1
		var p := Vector2(r.position.x + 14.0, y + rij * 0.5 + fs * 0.36)
		_vel.draw_string(Stijl.LEES, p, _regels[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, s["inkt"])
		p.x += Stijl.LEES.get_string_size(_regels[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		if w == "":                                               # een gat in het papier; het gat van nu heeft een rand die loopt
			var g := Rect2(p.x + 2.0, y + rij * 0.5 - 13.0, gat - 6.0, 25.0)
			_vel.draw_rect(g, Color("6a5560") if i != _nu else Color("8d6f5c"))
			_vel.draw_rect(g, Color("2a1f2b"), false, 1.5)
			if i == _nu and _stil > 3.0: _vel.draw_rect(g.grow(3.0 + sin(_stil * 5.0)), Color("c4362f"), false, 2.0)
			p.x += gat
		else:
			var b := Stijl.LEES_VET.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			_vel.draw_rect(Rect2(p.x + 1.0, y + rij * 0.5 - fs * 0.72, b + 11.0, fs * 1.4), Color("2a1f2b"))
			_vel.draw_rect(Rect2(p.x + 2.0, y + rij * 0.5 - fs * 0.72 + 1.0, b + 9.0, fs * 1.4 - 2.0), Color("fff4cf"))
			_vel.draw_string(Stijl.LEES_VET, p + Vector2(6, 0), w, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("2a1f2b"))
			p.x += b + 14.0
		_vel.draw_string(Stijl.LEES, p, _regels[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, s["inkt"])
	var y := r.position.y + 46.0 + _regels.size() * rij + 24.0
	for regel: String in Voorpagina.breek(_slot, Stijl.LEES, 17, r.size.x - 30.0):
		_vel.draw_string(Stijl.LEES, Vector2(r.position.x + 14.0, y), regel, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, s["inkt"])
		y += 23.0

func _gui_input(e: InputEvent) -> void:
	if is_tik(e):
		accept_event()
		_enzo.verder()

func _leg_weg() -> void:
	if _sluit: return
	if not _af():                                                # de proef legt het vel meteen weg: dan staat er toch iets op
		for g: Array in GATEN: if not mijn.has(g[0]): mijn[g[0]] = g[1].keys()[0]
		_bewaar()
	_sluit = true
	klaar.emit({"mijn": mijn, "goed": goed()})
func terug() -> bool:
	_leg_weg()
	return true
func stand() -> Dictionary: return {"erbij": fase, "nu": _nu, "af": _af(), "goed": goed()}
