# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het beginscherm: de Rechtstraat vol borden. Op de borden staat wat je kunt doen: verder, een van de drie verhalen, de vrije straat, de spelletjes. Jij en Puntkomma staan ervoor.
## Onder de naam hangen jouw eigen borden, met de strookjes en de regels die Reiger over jou maakte: die bestaan alleen in dit spel. Een tik, en je ziet het volgende.
const STRAAT := "rechtstraat"
## Wat er op de borden in de stad staat: [zin, over dit deel van het bord]
const BORDEN := {"bord1": ["Niet op het gras", 0.7], "bord2": ["Niet hier", 0.66], "bord3": ["Gratis friet", 0.8], "bord4": ["Lezen verplicht", 0.72], "bord5": ["Ook dit", 0.7], "bord6": ["Hier wacht men", 0.6], "bord7": ["Die kant", 0.55], "bord8": ["Halt, tenzij", 0.62]}
const HOUDT := ["koekenpan", "vis", "badeend", "ladder", "wekker", "kussen"]      ## om de beurt boven zijn hoofd
var _verder := Button.new()
var _straat := Button.new()
var _spelletjes := Button.new()
var _verhalen: Array[Button] = []
var _ouder := Button.new()
var _t := 0.0
var _f := 1.0
var _op := Vector2.ZERO
var _plek := {}
var _eigen := []                         ## de borden die alleen in dit spel bestaan: wat Reiger over jou schreef, en elke regel met strookjes
var _welke := 0
var _bordje := Rect2()

func begin(_g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	Geluid.sfeer("wind")
	_plek = Platen.plek(STRAAT)
	_eigen = _verzamel()
	_knop(_verder, "verder", "Verder" if Staat.gegevens["uit"].size() > 0 or int(Staat.gegevens["deel"]) > 0 else "Beginnen", "", 30)
	_verder.pressed.connect(func() -> void: _speel(_waar(), true))
	_knop(_straat, "straat", "De straat", "Zacht", 20)
	_straat.pressed.connect(func() -> void: _speel(Hoofd.STRAAT))
	_knop(_spelletjes, "spelletjes", "Spelletjes", "Zacht", 20)
	_spelletjes.visible = ResourceLoader.exists("res://schermen/spelletjes/spelletjes.gd")
	_spelletjes.pressed.connect(func() -> void:
		Geluid.speel("kies")
		Hoofd.nu.ga("spelletjes"))
	for i in 3:
		var b := Button.new()
		var er := Hoofd.is_er(i * 5 + 1)
		_knop(b, "verhaal%d" % (i + 1), ["1  Niemand", "2  Artikel 9", "3  De race"][i] + ("" if er else "\nkomt nog"), "Gekozen" if er else "Zacht", 15 if er else 13)
		b.disabled = not er
		b.clip_text = true
		for st: String in ["normal", "hover", "pressed", "disabled", "focus"]:      # drie naast elkaar op een smalle telefoon: minder rand
			var vak := PixelVak.maak((Stijl.PAARS if er else Stijl.PAPIER).lerp(Stijl.ROOM, 0.0 if er else 0.5), Stijl.RAND if er else Stijl.RAND.lerp(Stijl.ROOM, 0.45), Vector2(6, 8 if er else 3), 3 if st != "pressed" else 0)
			b.add_theme_stylebox_override(st, vak)
		b.pressed.connect(func() -> void: Hoofd.nu.vraag("hoofdstukjes", {"verhaal": i + 1}))
		_verhalen.append(b)
	_knop(_ouder, "ouder", "Voor grote mensen", "Zacht", 14)
	_ouder.pressed.connect(func() -> void: Hoofd.nu.vraag("ouder"))
	resized.connect(_leg)
	Hoofd.nu.randen_veranderd.connect(_leg)
	_leg()

func _knop(b: Button, naam_: String, tekst: String, soort: String, maat: int) -> void:
	b.name = naam_
	b.text = tekst
	if soort != "": b.theme_type_variation = soort
	b.add_theme_font_size_override("font_size", maat)
	b.focus_mode = Control.FOCUS_NONE
	add_child(b)

func _waar() -> int:
	var was := int(Staat.gegevens["hoofdstuk"])                      # het hoofdstukje waar het kind mee bezig was, ook als het dat zelf uit de lijst koos
	if was >= 1 and was <= Hoofd.LAATSTE and Hoofd.is_er(was) and not Staat.is_uit(was): return was
	for nr in range(1, Hoofd.LAATSTE + 1): if Hoofd.is_er(nr) and not Staat.is_uit(nr): return nr
	return 1

func _speel(nr: int, hervat := false) -> void:
	Geluid.speel("kies")
	Hoofd.nu.speel(nr, hervat)

func _verzamel() -> Array:
	var uit := []
	var l: Array = Staat.gegevens["verboden"].duplicate()
	l.reverse()                                                    # de nieuwste voorop
	if Staat.gegevens["race"].has("regel1"): uit.append([["1. " + str(Staat.gegevens["race"]["regel1"]), false]])      # de eerste regel, zoals jij hem afmaakte
	if Staat.gegevens["kaderegel"] != "": uit.append([[Staat.gegevens["kaderegel"], false]])      # jouw goede regel, van de Sluiskade
	for v: Dictionary in l: uit.append([[Regels.verbod(v), true]])
	var w: Array = Regels.geleerd.keys()
	w.sort_custom(func(p: String, q: String) -> bool: return Regels.geleerd[p].size() > Regels.geleerd[q].size())
	for id: String in w: uit.append(Regels.stukjes(id))
	return uit

func _gui_input(e: InputEvent) -> void:
	if not is_tik(e) or _eigen.size() < 2 or not _bordje.grow(6.0).has_point(e.position): return
	_welke += 1
	Geluid.speel("regel_hangt", -6.0)

func _leg() -> void:
	var v := veilig()
	_f = maxf(size.x / 270.0, size.y / 360.0)
	_op = Vector2((size.x - 270.0 * _f) * 0.5, minf(0.0, size.y - 360.0 * _f))
	var b := minf(v.size.x - 32.0, 400.0)
	var x := (size.x - b) * 0.5
	var y := v.end.y - 48.0
	_ouder.size = Vector2(170, 36)
	_ouder.position = Vector2((size.x - 170.0) * 0.5, y)
	y -= 58.0
	var half := (b - 10.0) * 0.5
	_straat.size = Vector2(half if _spelletjes.visible else b, 50)
	_straat.position = Vector2(x, y)
	_spelletjes.size = Vector2(half, 50)
	_spelletjes.position = Vector2(x + half + 10.0, y)
	y -= 58.0
	for i in 3:
		_verhalen[i].size = Vector2((b - 16.0) / 3.0, 50)
		_verhalen[i].position = Vector2(x + i * ((b - 16.0) / 3.0 + 8.0), y)
	y -= 74.0
	_verder.size = Vector2(b, 64)
	_verder.position = Vector2(x, y)
	queue_redraw()

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _draw() -> void:
	var a := Platen.beeld(STRAAT)
	if a == null: return
	var boven := Platen.beeld(STRAAT, "boven")
	if boven != null: draw_texture_rect(boven, Rect2(_op - Vector2(0, 120.0 * _f - 0.5), Vector2(270, 120) * _f), false)
	draw_texture_rect(a, Rect2(_op, Vector2(270, 360) * _f), false)
	_bordvlak.clear()
	var l: Array = _plek["dingen"].duplicate()
	l.sort_custom(func(p: Dictionary, q: Dictionary) -> bool: return _diep(p) < _diep(q))
	for d: Dictionary in l:
		var q := Platen.ding(STRAAT, d["beeld"][0])
		if q == null: continue
		var r := Rect2(_op + (Platen.op_plek(_plek, d["x"], d["z"], d["y"]) + q.schuif) * _f, q.maat() * _f)
		draw_texture_rect(q.tex, r, false)
		if BORDEN.has(d["id"]): _bordvlak.append(r)
		if BORDEN.has(d["id"]): _letters(Rect2(r.get_center() - r.size * BORDEN[d["id"]][1] * 0.5, r.size * BORDEN[d["id"]][1]), BORDEN[d["id"]][0])
	_naam()
	var y := _verder.position.y + 3.0                            # jij en Puntkomma staan op het bord "Verder", jij met iets boven je hoofd
	var f := maxf(1.6, roundf(_f * 3.0) / 3.0)
	_dier("wezel", "rust" if fmod(_t + 1.3, 4.1) > 0.13 else "knipper", Vector2(size.x * 0.5 - 62.0 * f * 0.55, y), f)
	var hier := Vector2(size.x * 0.5 + 40.0 * f * 0.55, y)
	_dier("jij", "rust_b" if fmod(_t, 3.7) > 0.13 else "rust_b_k", hier, f)
	var wat := Spullen.plaat(HOUDT[int(_t / 3.2) % HOUDT.size()])
	draw_set_transform(hier + (Platen.anker("dieren", "jij/rust_b", "boven", 0) + Vector2(0, 3)) * f, sin(_t * 2.6) * 0.1)
	draw_texture_rect(wat.tex, Rect2(Vector2(-wat.maat().x * 0.5, -wat.maat().y) * f, wat.maat() * f), false)
	draw_set_transform(Vector2.ZERO)

## Een zin op een bord, zo groot als past.
var _bordvlak: Array[Rect2] = []
func _letters(vak: Rect2, tekst: String) -> void:
	var maat := int(13.0 * _f)
	while maat > 5:
		var l := [""]
		for w in tekst.split(" "):
			if l[-1] != "" and Stijl.LEES_VET.get_string_size(l[-1] + " " + w, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x > vak.size.x: l.append(w)
			else: l[-1] = w if l[-1] == "" else l[-1] + " " + w
		if l.size() * maat * 1.15 <= vak.size.y and l.all(func(q: String) -> bool: return Stijl.LEES_VET.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x <= vak.size.x):
			for i in l.size(): draw_string(Stijl.LEES_VET, Vector2(vak.get_center().x - Stijl.LEES_VET.get_string_size(l[i], HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x * 0.5, vak.get_center().y + (i - l.size() * 0.5) * maat * 1.15 + maat * 0.95), l[i], HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Stijl.INKT)
			return
		maat -= 1

func _diep(d: Dictionary) -> float: return d["x"] + d["z"] + d["d"] - (9000.0 if d["ver"] else 0.0)
func _dier(wie: String, hoe: String, waar: Vector2, f: float) -> void:
	var p := Platen.dier(wie, hoe, 0)
	draw_texture_rect(p.tex, Rect2(waar + p.schuif * f, p.maat() * f), false)

## De naam van het spel, op een bord dat aan twee kettingen boven de straat hangt; eronder een bord aan een bord.
func _naam() -> void:
	var v := veilig()
	var b := minf(v.size.x - 56.0, 360.0)
	var r := Rect2((size.x - b) * 0.5, v.position.y + clampf(v.size.y * 0.09, 62.0, 96.0), b, b * 0.27)
	var wieg := sin(_t * 1.3) * 2.0 if not Hoofd.rust else 0.0
	r.position.x += wieg
	for x: float in [0.16, 0.84]: draw_line(Vector2(r.position.x + b * x - wieg, 0), Vector2(r.position.x + b * x, r.position.y + 4.0), Color("4b3f52"), 4.0)
	var vak := PixelVak.maak(Color("2f6e73"), Color("1d3f45"), Vector2.ZERO, 3, 5)
	vak.draw(get_canvas_item(), r)
	draw_rect(r.grow(-9.0), Color("f7f0dc"), false, 2.0)
	var maat := int(b * 0.2)
	var w := Stijl.KNOP.get_string_size("TENZIJ", HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x
	draw_string(Stijl.KNOP, Vector2(r.get_center().x - w * 0.5, r.get_center().y + maat * 0.36), "TENZIJ", HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Color("f7f0dc"))
	var ob := b * 0.84
	var ox := r.get_center().x - b * 0.42
	for sb: Rect2 in _bordvlak:                                    # op een breed scherm hangt rechts een heel bord van de straat (Lezen verplicht): het bordje onder de naam houdt daarvoor op. Op een telefoon valt dat bord toch al van de rand
		if sb.end.x <= size.x + 1.0 and sb.position.x > r.get_center().x and sb.position.x < ox + ob + 4.0 and sb.end.y > r.end.y + 9.0 and sb.position.y < r.end.y + 60.0: ob = maxf(190.0, sb.position.x - 8.0 - ox)
	var z := Zetsel.zet(_eigen[_welke % _eigen.size()] if not _eigen.is_empty() else [["De stad waar elke regel geldt; precies zoals hij er staat.", false]], ob - (26.0 if _eigen.size() < 2 else 44.0), 16)
	var o := Rect2(ox - wieg * 0.5, r.end.y + 9.0, ob, z.hoog + 16.0)
	for x: float in [0.25, 0.75]: draw_line(Vector2(o.position.x + o.size.x * x, r.end.y - 2.0), Vector2(o.position.x + o.size.x * x, o.position.y + 3.0), Color("4b3f52"), 3.0)
	PixelVak.maak(Stijl.PAPIER, Color("b8453c"), Vector2.ZERO, 2, 4).draw(get_canvas_item(), o)
	z.teken(self, o.position + Vector2(13, 7))
	_bordje = o
	if _eigen.size() > 1:                                          # er hangt er nog een achter: een tik, en je ziet de volgende
		var c := Vector2(o.end.x - 15.0, o.get_center().y)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-4, -7), c + Vector2(-4, 7), c + Vector2(5, 0)]), Color("b8453c"))

func stand() -> Dictionary: return {}
