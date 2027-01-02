# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://spelletjes/gemeen/spelletje.gd"
## Erbij geweest: je kijkt acht tellen film op de kade. Daarna vertel jij wat je zag, en speelt jouw versie naast de echte.
## Niemand heeft hem ooit helemaal goed, en dat is het punt: er is geen cijfer, wel een zin die zegt waar jouw ogen naar keken. En wat iedereen miste.
const Film := preload("res://spelletjes/getuige/film.gd")
const DECOR := {"plaat": "breedkade", "x": 132, "y": 166}

var echt := Toneel.new()
var jouw := Toneel.new()
var start_ := knop("start", "Kijk", true, 22)
var speel_ := knop("speel", "Zo ging het", true, 21)
var nog := knop("nog", "Nog eens kijken", false, 17)
var nieuw := knop("nieuw", "Nieuwe film", true, 18)
var schuif := HSlider.new()
var fase := "begin"                  ## begin, film, vertel, naast, klaar
var film := {}
var mijn := {}
var vak := ""
var _t := 0.0
var _klok := 0.0
var _zaad := 0
var _regels: Array[Button] = []
var _kies: Array[Button] = []
var _keus := {}
var _einde := ["", "", ""]
var _plof := false

func begin() -> void:
	titel = "Wie was erbij?"
	for t: Toneel in [echt, jouw]:
		t.decor = DECOR
		add_child(t)
	for b: Button in [start_, speel_, nog, nieuw]: add_child(b)
	start_.pressed.connect(func() -> void: draai())
	speel_.pressed.connect(naast)
	nog.pressed.connect(naast)
	nieuw.pressed.connect(func() -> void: open(randi()))
	schuif.name = "schuif"
	schuif.min_value = 1
	schuif.max_value = 7
	schuif.step = 1
	schuif.focus_mode = Control.FOCUS_NONE
	schuif.custom_minimum_size = Vector2(200, 48)
	var rail := StyleBoxFlat.new()
	rail.bg_color = INKT
	rail.content_margin_top = 3.0
	rail.content_margin_bottom = 3.0
	schuif.add_theme_stylebox_override("slider", rail)
	schuif.add_theme_icon_override("grabber", _greep())
	schuif.add_theme_icon_override("grabber_highlight", _greep())
	schuif.value_changed.connect(func(w: float) -> void: if vak == "tal": _zeg(int(w), false))
	add_child(schuif)
	open(randi())

func _greep() -> ImageTexture:
	var i := Image.create_empty(34, 34, false, Image.FORMAT_RGBA8)
	for y in 34: for x in 34:
		var d := Vector2(x - 16.5, y - 16.5).length()
		if d < 16.5: i.set_pixel(x, y, INKT if d > 13.0 else Color("ffd94f"))
	return ImageTexture.create_from_image(i)

func open(zaad: int) -> void:
	_zaad = zaad
	var r := RandomNumberGenerator.new()
	r.seed = zaad
	film = Film.maak(r)
	mijn = Film.leeg(film)
	_keus = {}
	for q: Array in Film.VRAGEN: _keus[q[0]] = Film.keuzes(q[0], film, r)
	vak = ""
	_naar("begin")
	echt.zet([], true)
	enzo.zeg("Acht tellen, op de kade. Je mag maar een keer kijken. Let vooral goed op de...")

func _naar(f: String) -> void:
	fase = f
	_t = 0.0
	_plof = false
	_maak()
	_leg()

func draai() -> void:
	Klank.speel("film")
	enzo.zeg("")
	_naar("film")

func naast() -> void:
	Klank.speel("film")
	enzo.zeg("")
	vak = ""
	_naar("naast")

# ------------------------------------------------------------------ vertellen

func _maak() -> void:
	for b: Button in _regels + _kies:
		b.name = "_weg"                                          # dan is de naam vrij voor de nieuwe knop (de proefspeler zoekt op naam)
		b.queue_free()
	_regels.clear()
	_kies.clear()
	schuif.visible = false
	if fase != "vertel": return
	for q: Array in Film.VRAGEN:
		var b := Button.new()
		b.name = "vraag_" + q[0]
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.draw.connect(_teken_regel.bind(b, q))
		b.pressed.connect(func() -> void:
			vak = q[0] if vak != q[0] else ""
			Geluid.speel("tik")
			_maak()
			_leg())
		add_child(b)
		_regels.append(b)
	if vak == "": return
	if vak == "tal":
		schuif.visible = true
		schuif.set_value_no_signal(maxi(1, int(mijn["tal"])))
		if int(mijn["tal"]) == 0: mijn["tal"] = 1
		var ja := knop("kies_tal", "Zo veel", true, 18)
		ja.pressed.connect(func() -> void: _zeg(mijn["tal"], true))
		add_child(ja)
		_kies.append(ja)
		return
	for w: Variant in _keus[vak]:
		var b := knop("kies_%s" % str(w), Film.woord(vak, w, film), mijn[vak] == w, 17 if size.x < 470.0 else 20)
		b.pressed.connect(_zeg.bind(w, true))
		if vak.begins_with("kleur"):
			b.add_theme_color_override("font_color", INKT)
			var s := PixelVak.maak({"rood": Color("ef937f"), "blauw": Color("8dbce4"), "geel": Color("fbd673"), "groen": Color("9dd5bf")}[w], INKT, Vector2(12, 8), 3, 3)
			for st: String in ["normal", "hover", "focus", "pressed"]: b.add_theme_stylebox_override(st, s)
		add_child(b)
		_kies.append(b)

func _zeg(w: Variant, dicht: bool) -> void:
	mijn[vak] = w
	Klank.speel("tikmachine")
	if not dicht:
		for b in _regels: b.queue_redraw()
		return
	vak = ""
	for q: Array in Film.VRAGEN: if str(mijn[q[0]]) in ["", "0"]:       # door naar het volgende wat je nog niet verteld hebt
		vak = q[0]
		break
	if vak == "": enzo.zeg(["Zeker weten? Helemaal? Want ik dacht zelf dat...", "Mooi verhaal. Nu eens kijken of het echt...", "Dat zag ik precies zo! Behalve dan die..."][_zaad % 3])
	_maak()
	_leg()

func _teken_regel(b: Button, q: Array) -> void:
	var aan: bool = q[0] == vak
	var l: Font = Stijl.LEES
	var v: Font = Stijl.LEES_VET
	var px := 17 if size.x < 470.0 else 21
	if aan: b.draw_rect(Rect2(Vector2(0, 2), b.size - Vector2(0, 4)), Color("ffe9a8"))
	b.draw_rect(Rect2(0, b.size.y - 1, b.size.x, 1), Color(INKT, 0.2))
	var deel: PackedStringArray = (q[2] as String).split("...")
	var w := Film.woord(q[0], mijn[q[0]], film)
	var weet := w != "?"
	if not weet: w = "  ?  "
	while px > 12 and l.get_string_size(deel[0] + w + deel[1] + ". ", HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > b.size.x - 18.0: px -= 1
	var y := b.size.y * 0.5 + l.get_ascent(px) * 0.5 - 2.0
	var x := 6.0
	b.draw_string(l, Vector2(x, y), deel[0], HORIZONTAL_ALIGNMENT_LEFT, -1, px, INKT)
	x += l.get_string_size(deel[0], HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var br := v.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	b.draw_rect(Rect2(x - 3, y - l.get_ascent(px) + 1, br + 6, px + 6), Color("fffdf5"))
	b.draw_rect(Rect2(x - 3, y + 5, br + 6, 2), BLAUW if weet else ROOD)
	b.draw_string(v, Vector2(x, y), w, HORIZONTAL_ALIGNMENT_LEFT, -1, px, BLAUW if weet else ROOD)
	b.draw_string(l, Vector2(x + br + 2, y), deel[1] if deel[1] != "" else ".", HORIZONTAL_ALIGNMENT_LEFT, -1, px, INKT)

func _af() -> bool: return Film.VRAGEN.all(func(q: Array) -> bool: return not str(mijn[q[0]]) in ["", "0"])

# ------------------------------------------------------------------ waar jouw ogen naar keken

func oordeel() -> Array:
	var goed := {"wie": 0.0, "kleur": 0.0, "tal": 0.0, "ding": 0.0}
	var hoeveel := {"wie": 0.0, "kleur": 0.0, "tal": 0.0, "ding": 0.0}
	var mis := ""
	for q: Array in Film.VRAGEN:
		hoeveel[q[1]] += 1.0
		if mijn[q[0]] == film[q[0]]: goed[q[1]] += 1.0
		elif mis == "": mis = {"wie1": "Het was %s die de koffer droeg." % Film.woord("wie1", film["wie1"], film), "kleur1": "De koffer was %s." % film["kleur1"], "kleur2": "De paraplu was %s." % film["kleur2"], "tal": "Het waren er %s." % Film.woord("tal", film["tal"], film).get_slice(" ", 0), "eerst": "%s was er het eerst." % Film.woord("eerst", film["eerst"], film), "valt": "Het was %s dat daar viel." % Film.woord("valt", film["valt"], film)}[q[0]]
	var beste := "wie"
	for k: String in goed: if goed[k] / hoeveel[k] > goed[beste] / hoeveel[beste]: beste = k
	var som: float = goed.values().reduce(func(a: float, b: float) -> float: return a + b)
	var ogen: String = {"wie": "Jouw ogen keken naar wie er liep.", "kleur": "Jouw ogen keken naar de kleuren.", "tal": "Jouw ogen waren aan het tellen.", "ding": "Jouw ogen keken naar wat er viel."}[beste]
	if som == 0.0: ogen = "Jouw ogen zagen een heel andere film. Ook mooi."
	elif som >= 6.0: ogen = "Jouw ogen waren overal. Bijna."
	return [ogen, mis, "En niemand vroeg naar %s." % Film.VERRASSING[film["raar"]]]

func _process(dt: float) -> void:
	_t += dt
	_klok += dt
	match fase:
		"film", "naast":
			echt.zet(Film.delen(film, _t), true)
			if fase == "naast": jouw.zet(Film.delen(mijn, _t), true)
			if _t > 5.4 and not _plof:
				_plof = true
				Geluid.speel("plof", -8.0)
			if _t > Film.DUUR + 0.3: _klaar_met_kijken()
		"vertel": jouw.zet(Film.delen(mijn, 5.6 if vak in ["tal", "valt"] else 3.2 if vak != "eerst" else 1.6), true)
		"klaar":                                                     # de film loopt nog een keer, met een pijl bij wat iedereen miste
			var t := fmod(_t, 6.0) + 1.2
			echt.zet(Film.delen(film, t), true)
			jouw.zet(Film.delen(mijn, t), true)
	queue_redraw()

func _klaar_met_kijken() -> void:
	if fase == "film":
		vak = Film.VRAGEN[0][0]
		_naar("vertel")
		return
	_einde = oordeel()
	_naar("klaar")
	Geluid.speel("hint", -6.0)

# ------------------------------------------------------------------ op het scherm

func leg() -> void:
	var v := veilig()
	var b := breed()
	var x := roundf((size.x - b) * 0.5)
	var y := v.position.y + BALK + 10.0
	var knopy := v.end.y - 60.0
	var twee := fase in ["naast", "klaar"]
	start_.visible = fase == "begin"
	speel_.visible = fase == "vertel" and _af() and vak == ""
	nog.visible = fase == "klaar"
	nieuw.visible = fase == "klaar"
	echt.visible = fase != "vertel"
	jouw.visible = twee or fase == "vertel"
	enzo.visible = fase in ["begin", "vertel"] and vak == ""
	var tekst_h := 92.0 if fase == "klaar" else 0.0
	if twee:
		var hoog := (knopy - y - tekst_h - 52.0) * 0.5
		var br := minf(b, hoog * 1.5)
		for i in 2:
			var t: Toneel = [jouw, echt][i]
			t.size = Vector2(roundf(br), roundf(br / 1.5))
			t.position = Vector2(roundf((size.x - br) * 0.5), y + 20.0 + i * (t.size.y + 24.0))
	else:
		var br := b if fase != "vertel" else clampf((knopy - 100.0 - y - _regels.size() * 44.0) * 1.5, 150.0, b)      # zo klein dat Enzo onder de laatste zin past
		for t: Toneel in [echt, jouw]:
			t.size = Vector2(roundf(br), roundf(br / 1.5))
			t.position = Vector2(roundf((size.x - br) * 0.5), y)
	enzo.size = Vector2(b, 76)
	enzo.position = Vector2(x, knopy - 84.0)
	for k: Button in [start_, speel_]:
		k.size = Vector2(minf(b, 260.0), 54)
		k.position = Vector2((size.x - k.size.x) * 0.5, knopy)
	var h := (b - 10.0) * 0.5
	nog.size = Vector2(h, 52)
	nieuw.size = Vector2(h, 52)
	nog.position = Vector2(x, knopy + 1.0)
	nieuw.position = Vector2(x + h + 10.0, knopy + 1.0)
	if fase != "vertel": return
	var ry := jouw.position.y + jouw.size.y + 8.0
	for k in _regels:
		k.size = Vector2(b, 44)
		k.position = Vector2(x, ry)
		ry += 44.0
	ry += 10.0
	schuif.size = Vector2(b - 40.0, 48)
	schuif.position = Vector2(x + 20.0, ry + 6.0)
	var p := Vector2(x, ry)
	if vak == "tal":
		schuif.size.x = b - 130.0
		schuif.position.x = x + 6.0
		p = Vector2(x + b - 108.0, ry + 6.0)
	for k in _kies:
		k.reset_size()
		k.size = Vector2(maxf(56.0, k.get_minimum_size().x), 48)
		if p.x + k.size.x > x + b: p = Vector2(x, p.y + 52.0)
		k.position = p
		p.x += k.size.x + 6.0

func _draw() -> void:
	super()
	var s := letter("schuin")
	for t: Toneel in [echt, jouw]: if t.visible: draw_rect(Rect2(t.position - Vector2(3, 3), t.size + Vector2(6, 6)), INKT)
	if fase in ["naast", "klaar"]:
		draw_string(s, jouw.position + Vector2(2, -7), "Zoals jij het vertelt", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, BLAUW)
		draw_string(s, echt.position + Vector2(2, -7), "Zoals het was", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ROOD)
	if fase in ["begin", "film"]:
		var ky := echt.position.y + echt.size.y + 20.0
		kolommen(Rect2(echt.position.x + 2.0, ky, echt.size.x - 4.0, (enzo.position.y if fase == "begin" else speel_.position.y) - 12.0 - ky), _zaad % 50, 2 if size.x < 470.0 else 3)
	if fase in ["film", "naast"]:                                 # een strook film: hij loopt, zonder klok
		var y := echt.position.y + echt.size.y + 6.0
		for i in 16: draw_rect(Rect2(echt.position.x + i * echt.size.x / 16.0 + 2.0, y, echt.size.x / 16.0 - 5.0, 5), Color(INKT, 0.75 if _t / Film.DUUR * 16.0 > i else 0.18))
	if fase == "klaar":
		var l: Font = Stijl.LEES_VET
		var g: Font = Stijl.LEES
		var y := echt.position.y + echt.size.y + 24.0
		var px := 18 if size.x < 470.0 else 22
		var b := breed()
		var x := (size.x - b) * 0.5
		draw_string(l, Vector2(x, y), _einde[0], HORIZONTAL_ALIGNMENT_CENTER, b, px, INKT)
		if _einde[1] != "": draw_string(g, Vector2(x, y + px * 1.35), _einde[1], HORIZONTAL_ALIGNMENT_CENTER, b, px - 2, INKT)
		var z := px - 1
		while z > 14 and g.get_string_size(_einde[2], HORIZONTAL_ALIGNMENT_LEFT, -1, z).x > b: z -= 1
		var slot: Array = Voorpagina.breek(_einde[2], g, z, b)      # past het op een telefoon niet op een regel, dan op twee: eerst viel het eind van de zin van het scherm
		for i in slot.size(): draw_string(g, Vector2(x, y + px * (2.7 if slot.size() == 1 else 2.5) + i * z * 1.15), slot[i], HORIZONTAL_ALIGNMENT_CENTER, b, z, ROOD)
	_pijl.queue_redraw()

var _pijl := _maak_pijl()
func _maak_pijl() -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.z_index = 5
	add_child(c)
	c.draw.connect(func() -> void:
		if fase != "klaar": return
		for q: Dictionary in Film.delen(film, fmod(_t, 6.0) + 1.2): if q["id"] == "raar":
			var p := echt.position + echt.waar(Vector2(clampf(q["x"], 10.0, 242.0), q["y"] - 44.0)) + Vector2(0, sin(_klok * 6.0) * 4.0)
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-11, -13), p + Vector2(11, -13), p + Vector2(0, 4)]), INKT)
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-7, -11), p + Vector2(7, -11), p + Vector2(0, 0)]), Color("ffd94f")))
	return c

func stand() -> Dictionary: return {"spel": "getuige", "fase": fase, "film": film, "mijn": mijn, "vak": vak, "einde": _einde}
## Voor een proef: geef op alles de hoeveelste keuze, en ga verder.
func vertel(n: int) -> void:
	for q: Array in Film.VRAGEN: mijn[q[0]] = _keus[q[0]][n % (_keus[q[0]] as Array).size()]
	vak = ""
	_maak()
	_leg()
