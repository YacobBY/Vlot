# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://spelletjes/gemeen/spelletje.gd"
## Schrappen: de kop past niet. Streep woorden weg tot hij past; de foto doet wat er nog staat. Drukken, en de stad leest het.
## Elke streep is terug te nemen: wat weg is ligt als strookjes onder de foto. Er is geen goede kop, alleen een die past.
const Koppen := preload("res://spelletjes/schrappen/koppen.gd")
const Kopvak := preload("res://spelletjes/schrappen/kopvak.gd")

var kop := Kopvak.new()
var foto := Toneel.new()
var druk := knop("druk", "Drukken", true, 21)
var anders := knop("anders", "Nog eens")
var volgende := knop("volgende", "Nieuwe kop", true)
var nr := 0
var gedrukt := false
var _strookjes: Array[Button] = []
var _stuk := Control.new()                ## hier liggen de strookjes
var _schuif := 0.0                        ## de pers: de pagina zakt even
var _gezegd := false
var _stil := 0.0
var _lijst: Array = []

static var _gevonden := {}               ## welke koppen je al drukte, zolang het spel open is
static var _was := -1                     ## waar je gebleven was, zolang het spel open is

func begin() -> void:
	titel = "Woorden weg"
	_lijst = Koppen.lijst()
	add_child(foto)
	add_child(kop)
	_stuk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stuk)
	for b: Button in [druk, anders, volgende]: add_child(b)
	kop.gestreept.connect(_gestreept)
	kop.losgelaten.connect(_losgelaten)
	druk.pressed.connect(pers)
	anders.pressed.connect(func() -> void: open(nr))
	volgende.pressed.connect(func() -> void: open((nr + 1) % _lijst.size()))
	foto.plonst.connect(func() -> void: Klank.speel("plons", -6.0))
	nr = maxi(0, _was)
	open.call_deferred(nr)

var _beurt := 0
func open(n: int) -> void:
	nr = n
	_beurt += 1
	_was = n
	gedrukt = false
	_gezegd = false
	foto.inkt = 0.0
	foto.stil = false
	var k: Dictionary = _lijst[nr]
	kop.open = true
	kop.zet(k["kop"], k["regels"])
	_leg()
	_toon(true)
	enzo.zeg(k["enzo"])
	Geluid.speel("blad", -4.0)

func _toon(vlug := false) -> void:
	var u: Dictionary = (_lijst[nr]["beeld"] as Callable).call(kop.over())
	foto.decor = u["decor"]
	foto.weer = u.get("weer", "")
	foto.zet(u["delen"], vlug)
	_leg_strookjes()
	_knoppen()

func soorten() -> String:
	var uit := ""
	for i in kop.woorden.size(): if not kop.woorden[i]["weg"]: uit += (_lijst[nr]["soort"] as String)[i]
	return uit

func _gestreept(_i: int) -> void:
	_stil = 0.0
	Klank.speel("krijt", -3.0)
	_toon()
	if kop._vast: _mee = true
	else: _oordeel()

var _mee := false                         ## er is gestreept terwijl de vinger nog op het papier lag
func _losgelaten() -> void:
	if _mee:
		_mee = false
		_oordeel()

## Wat Enzo ervan vindt, als de woorden weer op hun plek staan.
func _oordeel() -> void:
	_leg_strookjes()
	_knoppen()
	if kop.past() and not _gezegd:
		_gezegd = true
		enzo.zeg("Nu past hij! Je kunt drukken. Of je streept nog even door, want misschien..." if not Koppen.stuk(soorten()) else "Hij past! En hij is een beetje stuk. Dat klinkt als iets van...")
	elif Koppen.stuk(soorten()): enzo.zeg(["Hé. Zo praat ik ook altijd. Gewoon stoppen bij...", "Die houdt op in het midden. Dat vind ik juist heel...", "Daar mist iets. Ik weet ook precies wat. Het is..."][kop.over().size() % 3])
	elif kop.past(): enzo.zeg("")
	else: enzo.zeg(["Nog steeds te lang. Er moet nog een woord...", "Kijk eens naar de foto! Nu is het opeens...", "Nog eentje. En dan past hij in het..."][kop.over().size() % 3])

func _terug_woord(i: int) -> void:
	if gedrukt: return
	Klank.speel("gum")
	kop.terug(i)
	_toon()

func _knoppen() -> void:
	druk.visible = not gedrukt
	druk.disabled = not kop.past()
	anders.visible = gedrukt
	volgende.visible = gedrukt

func pers() -> void:
	if gedrukt or not kop.past(): return
	gedrukt = true
	kop.open = false
	Klank.speel("pers")
	_leg_strookjes()
	var t := create_tween()
	t.tween_property(self, "_schuif", 9.0, 0.09 if not Hoofd.rust else 0.01).set_delay(0.18 if not Hoofd.rust else 0.0)
	t.tween_property(self, "_schuif", 0.0, 0.2 if not Hoofd.rust else 0.01)
	t.parallel().tween_property(foto, "inkt", 1.0, 0.35 if not Hoofd.rust else 0.01)
	foto.stil = true
	druk.hide()
	var u: Dictionary = (_lijst[nr]["beeld"] as Callable).call(kop.over())
	enzo.zeg("")
	var beurt := _beurt
	await wacht(0.9)
	if not gedrukt or beurt != _beurt: return
	var l: Array = u["lezer"]
	enzo.zeg(l[1], l[0], l[2])
	Klank.speel("mompel", -4.0)
	_knoppen()
	_leg()
	_gevonden[kop.tekst()] = true
	var mijn := nr
	await wacht(2.6 + float(l[1].length()) * 0.055)              # eerst rustig lezen wat de stad ervan vindt
	var k: Dictionary = _lijst[nr]
	if gedrukt and nr == mijn and beurt == _beurt and not _gevonden.has(k["mooi"]): enzo.zeg(k["tip"])

# ------------------------------------------------------------------ op het scherm

func leg() -> void:
	var v := veilig()
	var b := breed()
	var x := roundf((size.x - b) * 0.5)
	var y := v.position.y + BALK + 12.0
	var f := b / 336.0
	kop.px = int(float(_lijst[nr].get("px", 28) if not _lijst.is_empty() else 28) * f)
	kop.position = Vector2(x, y + 2.0)
	kop.size = Vector2(b, kop.hoog())
	kop.leg(kop.woorden.is_empty() or kop.woorden[0]["p"] == Vector2.ZERO)
	var fh := roundf((b - 12.0) * 168.0 / 252.0)
	foto.size = Vector2(b - 12.0, fh)
	foto.position = Vector2(x + 6.0, kop.position.y + kop.size.y + 10.0)
	var onder := foto.position.y + fh + 14.0
	var ruimte := v.end.y - onder
	var eh := clampf(ruimte - 48.0 - 56.0 - 22.0, 70.0, 96.0)
	_stuk.position = Vector2(x, onder)
	_stuk.size = Vector2(b, 46)
	enzo.position = Vector2(x, v.end.y - 62.0 - eh)
	enzo.size = Vector2(b, eh)
	druk.size = Vector2(minf(b, 260.0), 54)
	druk.position = Vector2((size.x - druk.size.x) * 0.5, v.end.y - 60.0)
	var h := (b - 10.0) * 0.5
	anders.size = Vector2(h, 52)
	volgende.size = Vector2(h, 52)
	anders.position = Vector2(x, v.end.y - 59.0)
	volgende.position = Vector2(x + h + 10.0, v.end.y - 59.0)
	_leg_strookjes()

func _regels() -> int: return int(_lijst[nr]["regels"]) if not _lijst.is_empty() else 2

## Wat weggestreept is ligt onder de foto. Een tik, en het staat er weer.
func _leg_strookjes() -> void:
	for q in _strookjes:
		q.name = "_weg"                                          # dan is de naam vrij voor het nieuwe strookje
		q.queue_free()
	_strookjes.clear()
	if gedrukt: return
	var weg: Array = range(kop.woorden.size()).filter(func(i: int) -> bool: return kop.woorden[i]["weg"])
	var px := 16
	var l := letter("gewoon")
	var som := 0.0
	for i: int in weg: som += l.get_string_size(kop.woorden[i]["w"], HORIZONTAL_ALIGNMENT_LEFT, -1, px).x + 22.0
	var knijp := minf(1.0, _stuk.size.x / maxf(1.0, som))
	var x := maxf(0.0, (_stuk.size.x - som) * 0.5)
	for i: int in weg:
		var w: String = kop.woorden[i]["w"]
		var s := Button.new()
		s.name = "weg_%d" % i
		s.focus_mode = Control.FOCUS_NONE
		s.flat = true
		s.size = Vector2((l.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x + 16.0) * knijp, 46)
		s.position = Vector2(x, 0)
		x += s.size.x + 6.0 * knijp
		s.draw.connect(func() -> void:
			var r := Rect2(0, 9, s.size.x, 28)
			s.draw_set_transform(Vector2(0, (i % 3) - 1.0), deg_to_rad((i * 37 % 5) - 2.0))
			s.draw_rect(Rect2(r.position + Vector2(1, 2), r.size), Color(0, 0, 0, 0.14))
			s.draw_rect(r, Color("fffdf5"))
			s.draw_string(l, Vector2(8 * knijp, 29), w, HORIZONTAL_ALIGNMENT_LEFT, -1, int(px * minf(1.0, knijp + 0.04)), GRIJS)
			s.draw_line(Vector2(5, 24), Vector2(s.size.x - 5, 21), Color(ROOD, 0.8), 2.5))
		s.pressed.connect(_terug_woord.bind(i))
		_stuk.add_child(s)
		_strookjes.append(s)

func _process(dt: float) -> void:
	_stil += dt
	if _stil > 9.0 and not gedrukt and kop.over().size() == kop.woorden.size():      # nog niets gestreept: Enzo doet het voor
		_stil = 0.0
		enzo.zeg("Veeg met je vinger door een woord, dan is het...")
		_wijs = 1.6
	_wijs = maxf(0.0, _wijs - dt)
	foto.position.y = kop.position.y + kop.size.y + 10.0 + _schuif
	queue_redraw()

var _wijs := 0.0

func _draw() -> void:
	super()
	var v := veilig()
	var r := Rect2(kop.position - Vector2(0, 2), kop.size + Vector2(0, 2))
	r.position.y += _schuif
	var te_lang: bool = not kop.past()
	if not gedrukt:                                              # het kader op de drukproef: een stippellijn, rood als het niet past
		var k := ROOD if te_lang else Color("4d8a57")
		draw_rect(r, Color("fffaf0"))
		_stippel(r, k)
		for i in int(r.size.x / 12.0): draw_line(Vector2(r.position.x + i * 12.0, r.position.y), Vector2(r.position.x + i * 12.0, r.position.y + (7.0 if i % 5 == 0 else 4.0)), Color(k, 0.5), 1.0)
	else:
		draw_rect(Rect2(r.position, Vector2(r.size.x, foto.position.y + foto.size.y - r.position.y + 8.0)).grow(2.0), Color("fbf5e6"))
		draw_rect(Rect2(r.position.x, r.end.y + 3.0, r.size.x, 1.5), INKT)
	var ky := _stuk.position.y + (0.0 if gedrukt else 48.0)
	kolommen(Rect2(r.position.x + 4.0, ky, r.size.x - 8.0, enzo.position.y - 10.0 - ky), nr + 1, 2 if size.x < 470.0 else 3)
	draw_rect(Rect2(foto.position - Vector2(3, 3), foto.size + Vector2(6, 6)), INKT if gedrukt else Color("fffdf6"))
	if not gedrukt: draw_rect(Rect2(foto.position - Vector2(3, 3), foto.size + Vector2(6, 6)), Color(INKT, 0.25), false, 1.0)
	if _wijs > 0.0 and kop.woorden.size() > 1:
		var d := Rect2(kop.position + kop.woorden[1]["p"], (kop.woorden[1]["doel"] as Rect2).size)
		var u := clampf((1.6 - _wijs) / 1.1, 0.0, 1.0)
		var h := Vel.ding("klein/hand")
		if not h.is_empty(): _hand = [h, d.position + Vector2(d.size.x * u, d.size.y * 0.55)]
	else: _hand = []
	_boven.queue_redraw()

var _hand: Array = []
var _boven := _laag()
func _laag() -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.z_index = 5
	c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(c)
	c.draw.connect(func() -> void:
		if _hand.is_empty(): return
		c.draw_line(Vector2(kop.position.x + kop.woorden[1]["p"].x, _hand[1].y), _hand[1], Color(ROOD, 0.6), 4.0)
		c.draw_texture_rect_region(_hand[0][0], Rect2(_hand[1] - Vector2(8, 2), Vector2(32, 32)), _hand[0][1]))
	return c

func _stippel(r: Rect2, k: Color) -> void:
	var s := 7.0
	for i in int(r.size.x / s): if i % 2 == 0:
		draw_rect(Rect2(r.position.x + i * s, r.position.y - 1, s, 2), k)
		draw_rect(Rect2(r.position.x + i * s, r.end.y - 1, s, 2), k)
	for i in int(r.size.y / s): if i % 2 == 0:
		draw_rect(Rect2(r.position.x - 1, r.position.y + i * s, 2, s), k)
		draw_rect(Rect2(r.end.x - 1, r.position.y + i * s, 2, s), k)

func stand() -> Dictionary: return {"spel": "schrappen", "kop": kop.tekst(), "past": kop.past(), "gedrukt": gedrukt, "nr": nr}
func vlakken() -> Dictionary:
	var uit := {}
	for i in kop.woorden.size(): if not kop.woorden[i]["weg"]: uit["woord_%d" % i] = Rect2(kop.global_position + kop.woorden[i]["p"], (kop.woorden[i]["doel"] as Rect2).size)
	return uit
## Voor een proef: streep weg wat niet in dit getal staat (bit 0 = het eerste woord).
func houd(n: int) -> void: for i in kop.woorden.size(): if not n & (1 << i): kop.streep(i)
