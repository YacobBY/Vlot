# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## De spelletjes van Bron: een krantenpagina met kleine advertenties. Vier ervan zijn echt, en daar begint een spelletje; de andere zijn er voor wie graag leest.
##   Hoofd.nu.ga("spelletjes")      Hoofd.nu.ga("spelletjes", {"spel": "schrappen"})      of in het adres: ?spelletje=schrappen
## Een spelletje staat in spelletjes/<naam>/<naam>.tscn; bestaat het (nog) niet, dan staat zijn advertentie er ook niet.
const Blad := preload("res://spelletjes/gemeen/spelletje.gd")
const Vel := preload("res://spelletjes/gemeen/vel.gd")
## [naam van de map, kop, tekst, plaatje, hoe groot, waar in het plaatje]
const ECHT := [
	["schrappen", "WOORDEN WEG", "Te veel woorden, te weinig papier. Wie streept er mee?", ["dier", "olifant", "schrik", 0]],
	["uitsnede", "HALVE FOTO", "Over de andere helft praten we liever niet.", ["ding", "kast"]],
	["gerucht", "GEHOORD", "Iets over de burgemeester. Doorvertellen mag.", ["dier", "papegaai", "praatA", 0]],
	["getuige", "WIE WAS ERBIJ?", "Wij waren net even weg. Wat heb jij gezien?", ["dier", "krab", "rust", 0]],
]
const GEK := [
	["TE KOOP", "Trap. Alleen omhoog gebruikt. Vraag naar Ezel."],
	["VERLOREN", "Mijn geduld. Terugbrengen bij Reiger."],
	["GRATIS MIST", "Zelf ophalen. Ziet u hem niet, dan bent u er."],
	["RUILEN", "Trompet tegen stilte. De buren van Haan."],
	["GEVONDEN", "Linkerlaars, maat 52. Hij loopt rechts nog steeds."],
	["GEVRAAGD", "Iemand die zinnen afmaakt. Enzo, drukkerij, bij de..."],
	["TE KOOP", "Boemerang. Komt vanzelf weer bij mij terug, dus snel zijn."],
	["LES", "Leer wachten. De eerste les begint later."],
]

var spel: Control                    ## het spelletje dat loopt, of null: dan zie je de pagina
var _terug := Button.new()
var _knoppen: Array[Button] = []
var _t := 0.0
var _vlekjes: Array = []
var _gekke: Array = []               ## [vak, kop, tekst]

func begin(g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	Geluid.sfeer("")
	_terug.name = "terug"
	_terug.flat = true
	_terug.focus_mode = Control.FOCUS_NONE
	_terug.size = Vector2(48, 44)
	_terug.draw.connect(func() -> void:
		var c := _terug.size * 0.5
		_terug.draw_polyline(PackedVector2Array([c + Vector2(4, -9), c + Vector2(-6, 0), c + Vector2(4, 9)]), Blad.INKT, 4.0))
	_terug.pressed.connect(func() -> void:
		Geluid.speel("blad")
		if Hoofd.nu != null: Hoofd.nu.naar_titel())
	add_child(_terug)
	for q: Array in ECHT:
		if not ResourceLoader.exists("res://spelletjes/%s/%s.tscn" % [q[0], q[0]]): continue
		var b := Button.new()
		b.name = q[0]
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		b.draw.connect(_teken_echt.bind(b, q))
		b.pressed.connect(func() -> void: speel(q[0]))
		add_child(b)
		_knoppen.append(b)
	var r := RandomNumberGenerator.new()
	r.seed = 11
	for i in 110: _vlekjes.append([Vector2(r.randf(), r.randf()), r.randf_range(2, 9), r.randf()])
	resized.connect(_leg)
	if Hoofd.nu != null: Hoofd.nu.randen_veranderd.connect(_leg)
	_leg()
	var wil: String = g.get("spel", Brug.uit_adres("spelletje"))
	if wil != "" and ResourceLoader.exists("res://spelletjes/%s/%s.tscn" % [wil, wil]): speel(wil)

func speel(naam: String) -> void:
	if spel != null: return
	Geluid.speel("papier")
	spel = (load("res://spelletjes/%s/%s.tscn" % [naam, naam]) as PackedScene).instantiate()
	spel.connect("terug", naar_pagina)
	add_child(spel)
	spel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_toon(false)

func naar_pagina() -> void:
	if spel != null: spel.queue_free()
	spel = null
	_toon(true)
	_leg()

func _toon(ja: bool) -> void:
	_terug.visible = ja
	for b in _knoppen: b.visible = ja
	queue_redraw()

func terug() -> bool:
	if spel == null: return false
	if not spel.call("ga_terug"): naar_pagina()
	return true

# ------------------------------------------------------------------ de pagina

func _leg() -> void:
	if size.x < 10.0: return
	var v := veilig()
	_terug.position = v.position + Vector2(2, 4)
	var b := minf(size.x - 24.0, 560.0)
	var x := roundf((size.x - b) * 0.5)
	var g := 10.0
	var kol := (b - g) * 0.5
	var y := v.position.y + 92.0
	var over := v.end.y - 12.0 - y
	var groot := clampf(over * 0.30, 168.0, 204.0)
	# twee kolommen; om en om een echte en een gekke, zoals advertenties gezet worden
	_gekke.clear()
	var hoog := [y, y]
	var gek := 0
	for i in _knoppen.size():
		var k := i % 2
		if i == 1:
			gek = _zet_gek(gek, k, x, kol, g, hoog, over)
		_knoppen[i].position = Vector2(x + k * (kol + g), hoog[k])
		_knoppen[i].size = Vector2(kol, groot)
		hoog[k] += groot + g
		if i != 1: gek = _zet_gek(gek, k, x, kol, g, hoog, over)
	for ronde in 4:
		for k in 2: if v.end.y - 12.0 - hoog[k] > 52.0: gek = _zet_gek(gek, k, x, kol, g, hoog, over)
	queue_redraw()
	for q in _knoppen: q.queue_redraw()

func _zet_gek(nr: int, k: int, x: float, kol: float, g: float, hoog: Array, _over: float) -> int:
	if nr >= GEK.size(): return nr
	var l: Font = Blad.letter("gewoon")
	var px := 13 if size.x < 470.0 else 16
	var h := 30.0 + l.get_multiline_string_size(GEK[nr][1], HORIZONTAL_ALIGNMENT_LEFT, kol - 18.0, px).y
	if hoog[k] + h > veilig().end.y - 10.0: return nr
	_gekke.append([Rect2(x + k * (kol + g), hoog[k], kol, h), GEK[nr][0], GEK[nr][1], px])
	hoog[k] += h + g
	return nr + 1

func _process(dt: float) -> void:
	_t += dt
	if spel == null: for b in _knoppen: b.queue_redraw()

func _draw() -> void:
	if spel != null: return
	Blad.papier(self, Rect2(Vector2.ZERO, size), _vlekjes)
	var v := veilig()
	var kop: Font = Blad.letter("kop")
	var px := 30 if size.x < 470.0 else 38
	draw_string(kop, Vector2(0, v.position.y + 38.0), "Kleine advertenties", HORIZONTAL_ALIGNMENT_CENTER, size.x + 24.0, px, Blad.INKT)
	var y := v.position.y + 52.0
	draw_rect(Rect2(12, y, size.x - 24.0, 2), Blad.INKT)
	draw_string(Blad.letter("schuin"), Vector2(14, y + 20.0), "De Bron, achterpagina", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Blad.INKT)
	draw_string(Blad.letter("schuin"), Vector2(14, y + 20.0), "Tik op een plaatje", HORIZONTAL_ALIGNMENT_RIGHT, size.x - 28.0, 14, Blad.ROOD)
	draw_rect(Rect2(12, y + 28.0, size.x - 24.0, 1), Blad.INKT)
	for q: Array in _gekke:
		var r: Rect2 = q[0]
		draw_rect(r, Color(Blad.INKT, 0.55), false, 1.0)
		draw_string(Blad.letter("vet"), r.position + Vector2(9, 18), q[1], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 18.0, int(q[3]), Blad.INKT)
		draw_multiline_string(Blad.letter("gewoon"), r.position + Vector2(9, 35), q[2], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 18.0, q[3], -1, Color(Blad.INKT, 0.85))

## Een echte advertentie: een dikke rand, een plaatje in kleur, een vette kop.
func _teken_echt(b: Button, q: Array) -> void:
	var r := Rect2(Vector2.ZERO, b.size)
	var in_ := 2.0 if b.button_pressed or b.is_pressed() else 0.0
	b.draw_rect(Rect2(Vector2(3, 4), r.size), Color(0, 0, 0, 0.14))
	r.position += Vector2(in_, in_)
	b.draw_rect(r, Blad.INKT)
	b.draw_rect(r.grow(-3), Color("fffaf0"))
	b.draw_rect(r.grow(-5), Blad.INKT, false, 1.0)
	var beeld := Rect2(r.position + Vector2(8, 8), Vector2(r.size.x - 16.0, r.size.y * 0.42))
	b.draw_rect(beeld, Color("cfe0df"))
	b.draw_rect(Rect2(beeld.position.x, beeld.end.y - beeld.size.y * 0.28, beeld.size.x, beeld.size.y * 0.28), Color("d9c6ac"))
	var wat: Array = q[3]
	var naam: String = wat[2] if wat.size() > 2 else ""
	if wat[0] == "dier" and fmod(_t, 3.1) < 0.9 and naam == "praatA" and int(_t * 6.0) % 2: naam = "praatB"
	var p: Array = Vel.dier(wat[1], naam, wat[3]) if wat[0] == "dier" else Vel.ding(wat[1])
	if not p.is_empty():
		var bron: Rect2 = p[1]
		var f := 1.0
		var zicht := minf(bron.size.y, beeld.size.y / f - 2.0)
		if bron.size.y < beeld.size.y * 0.8: f = minf(2.0, beeld.size.y * 0.9 / bron.size.y)
		zicht = minf(bron.size.y, beeld.size.y / f - 2.0)
		var hop := absf(sin(_t * 2.2 + b.position.x)) * 2.0
		b.draw_texture_rect_region(p[0], Rect2(beeld.get_center().x - bron.size.x * f * 0.5, beeld.end.y - zicht * f - (0.0 if zicht < bron.size.y else hop + 2.0), bron.size.x * f, zicht * f), Rect2(bron.position, Vector2(bron.size.x, zicht)))
	b.draw_rect(beeld, Blad.INKT, false, 1.5)
	var px := 17 if size.x < 470.0 else 22
	var l: Font = Blad.letter("vet")
	while px > 13 and l.get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > r.size.x - 18.0: px -= 1
	var y := beeld.end.y + 6.0 + l.get_ascent(px)
	b.draw_string(l, Vector2(r.position.x + 8.0, y), q[1], HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 16.0, px, Blad.INKT)
	var t: Font = Blad.letter("gewoon")
	var z := 14 if size.x < 470.0 else 17
	while z > 13 and t.get_multiline_string_size(q[2], HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 20.0, z).y > r.end.y - y - 10.0: z -= 1
	b.draw_multiline_string(t, Vector2(r.position.x + 10.0, y + 5.0 + t.get_ascent(z)), q[2], HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 20.0, z, -1, Color(Blad.INKT, 0.9))

func stand() -> Dictionary: return spel.call("stand") if spel != null else {"spel": ""}
func vlakken() -> Dictionary: return spel.call("vlakken") if spel != null else {}
