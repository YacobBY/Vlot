# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://spelletjes/gemeen/spelletje.gd"
## Het gerucht: zes snavels op een lijn, en jij bent de derde. De een vertelt door aan de ander, en iedereen verandert iets, elk op zijn eigen manier (roddel.gd).
## Tik op een woord en maak er iets anders van. Fluister het door, en kijk wat er bij nummer zes aankomt en wat de stad ermee doet.
const Roddel := preload("res://spelletjes/gerucht/roddel.gd")
const JIJ := 2                       ## je zit als derde
const KLEUR := [Color("2f6396"), Color("b3602a"), Color("c23b3f"), Color("3f7f4f"), Color("7a4c9a"), Color("8a6a1c")]

var lijn := Toneel.new()
var door := knop("door", "Fluister door", true, 20)
var opnieuw := knop("opnieuw", "Nieuw gerucht", true, 19)
var zelfde := knop("zelfde", "Nog eens", false, 19)
var vogels: Array = []               ## zes namen, van links naar rechts
var zinnen: Array = []               ## [zin, welk vakje er veranderde] per snavel
var echt := {}                       ## wat er echt gebeurde
var beurt := false                   ## jij mag
var klaar := false
var vak := ""                        ## het woord dat je aan het veranderen bent
var _zin := {}                       ## jouw versie
var _mijn := ""                      ## wat jij veranderde
var _woorden: Array[Button] = []
var _kies: Array[Button] = []
var _ronde := 0
var _zaad := 0
var _stad := {}
var _rijen := Rect2()
var _t := 0.0
var _sinds: Array = []

func begin() -> void:
	titel = "Gehoord"
	add_child(lijn)
	for b: Button in [door, opnieuw, zelfde]: add_child(b)
	door.pressed.connect(_door)
	opnieuw.pressed.connect(func() -> void: start(randi()))
	zelfde.pressed.connect(func() -> void: start(_zaad))
	start(randi())

func start(zaad: int) -> void:
	_zaad = zaad
	_ronde += 1
	var r := RandomNumberGenerator.new()
	r.seed = zaad
	var rest := ["eend", "meeuw", "gans", "haan", "raaf", "ekster", "papegaai", "kip", "uil"]
	vogels = []
	for i in 4: vogels.append(rest.pop_at(r.randi() % rest.size()))
	vogels.insert(JIJ, "vogel")
	vogels.append("reiger")
	echt = Roddel.begin(r)
	zinnen = []
	_sinds = []
	_stad = {}
	beurt = false
	klaar = false
	vak = ""
	_mijn = ""
	_toon_lijn(-1)
	_maak_knoppen()
	_leg()
	enzo.zeg("Wat er echt gebeurde, dat weet ik precies. " + Roddel.tekst(echt).trim_suffix(".") + "...")
	_speel(_ronde, r)

func _speel(mijn: int, r: RandomNumberGenerator) -> void:
	await wacht(2.6)
	var z := echt
	for i in JIJ:
		if mijn != _ronde: return
		z = _zeg(i, Roddel.verdraai(vogels[i], z, r))
		await wacht(2.1)
	if mijn != _ronde: return
	_zin = z.duplicate()
	beurt = true
	_toon_lijn(JIJ)
	_maak_knoppen()
	enzo.zeg("Nu jij! Tik op een woord, en maak er iets anders van. Bijvoorbeeld een...")
	_leg()

func _zeg(i: int, uit: Array) -> Dictionary:
	zinnen.append(uit)
	_sinds.append(_t)
	_toon_lijn(i)
	Klank.speel("fluister", -2.0, i - 2)
	var w: Array = Roddel.SNAVELS.get(vogels[i], ["Jij", "was erbij"])
	if i != JIJ: enzo.zeg("%s, %s. Dus dan wordt het..." % [w[0], w[1]])
	return uit[0]

func _door() -> void:
	if not beurt: return
	beurt = false
	vak = ""
	var mijn := _ronde
	var r := RandomNumberGenerator.new()
	r.seed = _zaad + 77
	var z := _zeg(JIJ, [_zin, _mijn])
	_maak_knoppen()
	_leg()
	enzo.zeg("En daar gaat hij. Ik ben benieuwd wat er straks...")
	for i in range(JIJ + 1, 6):
		await wacht(2.0)
		if mijn != _ronde: return
		z = _zeg(i, Roddel.verdraai(vogels[i], z, r))
	await wacht(2.4)
	if mijn != _ronde: return
	_stad = Roddel.stad(z)                                       # en nu gelooft de stad het
	Klank.speel("pers", -3.0)
	lijn.decor = _stad["decor"]
	lijn.zet(_stad["delen"])
	klaar = true
	enzo.zeg(_stad["tekst"], "reiger", "neutraal")
	_maak_knoppen()
	_leg()

# ------------------------------------------------------------------ de zes op de lijn

func _toon_lijn(praat: int) -> void:
	lijn.decor = {"plaat": "breedkade", "x": 150, "y": 0}
	var d: Array = [{"id": "draad", "teken": _draad, "x": 0, "y": 0, "z": -1}]
	for i in vogels.size():
		var h := "praat" if i == praat and i != JIJ else "kijk" if i == praat + 1 or i == JIJ else "rust"
		if i == praat and i == JIJ: h = "blij"
		if not Vel.kan(vogels[i], h) and not Vel.kan(vogels[i], h + "A"): h = "rust"
		d.append({"id": "snavel%d" % i, "dier": vogels[i], "h": h, "x": 22 + i * 41.6, "y": _zak(22 + i * 41.6) + 2.0, "k": 0, "z": i, "plat": true, "s": 0.78 if vogels[i] in ["reiger", "haan", "raaf", "ekster"] else 0.86}.merged({"hop": 2.0} if i == praat else {}, true))
	lijn.zet(d, zinnen.is_empty())

func _zak(x: float) -> float: return 92.0 + sin(x / lijn.maat.x * PI) * 9.0

func _draad(t: Control, _q: Dictionary) -> void:
	for x in int(lijn.maat.x): t.draw_rect(Rect2(x, roundf(_zak(x)), 1, 2), Color("3a3440"))
	var p := Vector2(22 + JIJ * 41.6, _zak(22 + JIJ * 41.6) - 44.0 + sin(t.tijd * 3.0) * 1.5)      # een pijltje: dat ben jij
	t.draw_rect(Rect2(p.x - 11, p.y - 15, 23, 13), Color("2b2833"))
	t.draw_rect(Rect2(p.x - 10, p.y - 14, 21, 11), Color("ffd94f"))
	for i in 5: t.draw_rect(Rect2(p.x - 4 + i, p.y - 2 + i, 9 - i * 2, 1), Color("2b2833"))
	t.draw_string(Stijl.KNOP, Vector2(p.x - 10, p.y - 5), "jij", HORIZONTAL_ALIGNMENT_CENTER, 21, 11, Color("2b2833"))

# ------------------------------------------------------------------ jouw beurt

func _maak_knoppen() -> void:
	for b: Button in _woorden + _kies:
		b.name = "_weg"                                          # dan is de naam vrij voor de nieuwe knop
		b.queue_free()
	_woorden.clear()
	_kies.clear()
	if not beurt: return
	for q: Array in Roddel.stuk(_zin):
		var b := Button.new()
		b.name = "woord_" + q[0]
		b.text = q[1]
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 17 if size.x < 470.0 else 21)
		verf(b, q[0] == vak)
		for w: String in ["normal", "hover", "pressed"]:
			var s: PixelVak = (b.get_theme_stylebox(w) as PixelVak)
			s.content_margin_left = 9.0
			s.content_margin_right = 9.0
		if q[0] == _mijn and q[0] != vak: b.add_theme_color_override("font_color", ROOD)
		b.pressed.connect(_kies_vak.bind(q[0]))
		add_child(b)
		_woorden.append(b)
	if vak == "": return
	var r := RandomNumberGenerator.new()
	r.seed = hash(vak) + _zaad
	var van: Dictionary = zinnen[-1][0]
	for w: Variant in Roddel.keuzes(vak, van, r):
		var b := knop("kies_%s" % str(w).replace(" ", "_"), Roddel.woord(vak, w, van), false, 16 if size.x < 470.0 else 20)
		b.pressed.connect(_kies_woord.bind(w))
		add_child(b)
		_kies.append(b)

func _kies_vak(v: String) -> void:
	vak = v if vak != v else ""
	Geluid.speel("tik")
	if vak != "": enzo.zeg("")
	_maak_knoppen()
	_leg()

func _kies_woord(w: Variant) -> void:
	_zin = (zinnen[-1][0] as Dictionary).duplicate()              # een woord, niet twee
	_zin[vak] = w
	_mijn = vak
	vak = ""
	Klank.speel("tikmachine")
	enzo.zeg(["O, dat is een goeie. Als Reiger dat straks...", "Dat geloven ze nooit. Of juist...", "Nu nog even doorfluisteren naar..."][randi() % 3])
	_maak_knoppen()
	_leg()

# ------------------------------------------------------------------ op het scherm

func leg() -> void:
	var v := veilig()
	var b := breed()
	var x := roundf((size.x - b) * 0.5)
	var y := v.position.y + BALK + 10.0
	var knopy := v.end.y - 60.0
	lijn.maat = Vector2(252, 168) if klaar else Vector2(252, 116)
	lijn.size = Vector2(b, roundf(b * lijn.maat.y / 252.0))
	if klaar and ruim(): lijn.size = Vector2(roundf(b * 0.82), roundf(b * 0.82 * 168.0 / 252.0))
	lijn.position = Vector2(roundf((size.x - lijn.size.x) * 0.5), y)
	var eh := 76.0
	enzo.size = Vector2(b, eh)
	enzo.position = Vector2(x, knopy - eh - 6.0)
	var onder := lijn.position.y + lijn.size.y + 10.0
	_rijen = Rect2(x, onder, b, enzo.position.y - 6.0 - onder)
	door.visible = beurt and _mijn != "" and vak == ""
	opnieuw.visible = klaar
	zelfde.visible = klaar
	door.size = Vector2(minf(b, 260.0), 54)
	door.position = Vector2((size.x - door.size.x) * 0.5, knopy)
	var h := (b - 10.0) * 0.5
	zelfde.size = Vector2(h, 52)
	opnieuw.size = Vector2(h, 52)
	zelfde.position = Vector2(x, knopy + 1.0)
	opnieuw.position = Vector2(x + h + 10.0, knopy + 1.0)
	if beurt:
		var onder2 := _vloei(_woorden, Vector2(x, onder + _rijhoog() * 2.0 + 10.0), b)
		enzo.visible = vak == ""
		if vak != "": _vloei(_kies, Vector2(x, onder2 + 14.0), b)
	else: enzo.visible = true

## Zet knoppen als woorden op een regel, en begin een nieuwe als het vol is. Geeft waar het ophoudt.
func _vloei(rij: Array[Button], van: Vector2, b: float) -> float:
	var p := van
	for k in rij:
		k.reset_size()
		k.size = Vector2(maxf(44.0, k.get_minimum_size().x), 46)
		if p.x + k.size.x > van.x + b and p.x > van.x: p = Vector2(van.x, p.y + 50.0)
		k.position = p
		p.x += k.size.x + 5.0
	return p.y + 48.0

func _rijhoog() -> float: return 46.0 if size.x < 470.0 else 50.0

func _process(dt: float) -> void:
	_t += dt
	queue_redraw()

func _draw() -> void:
	super()
	draw_rect(Rect2(lijn.position - Vector2(2, 2), lijn.size + Vector2(4, 4)), INKT)
	if vogels.is_empty(): return
	if klaar:
		_regel(Rect2(_rijen.position, Vector2(_rijen.size.x, _rijen.size.y * 0.30)), "Echt gebeurd", echt, "", BLAUW)
		_regel(Rect2(_rijen.position + Vector2(0, _rijen.size.y * 0.32), Vector2(_rijen.size.x, _rijen.size.y * 0.30)), "Jij zei", zinnen[JIJ][0], zinnen[JIJ][1], ROOD)
		_regel(Rect2(_rijen.position + Vector2(0, _rijen.size.y * 0.64), Vector2(_rijen.size.x, _rijen.size.y * 0.34)), "Dit staat er morgen", zinnen[5][0], zinnen[5][1], INKT)
		return
	var h := _rijhoog()
	var van := maxi(0, zinnen.size() - int(_rijen.size.y / h)) if not beurt else 0
	for i in range(van, zinnen.size()):
		var in_ := clampf((_t - float(_sinds[i])) / 0.25, 0.0, 1.0)
		_rij(i, _rijen.position.y + (i - van) * h + (1.0 - in_) * 12.0, h, in_)

## Een regel met het hoofd van wie het zei. Het woord dat veranderde heeft een kleur en een streep.
func _rij(i: int, y: float, h: float, a: float) -> void:
	var p := Vel.hoofd(vogels[i]) if vogels[i] != "vogel" else Vel.dier("vogel", "rust", 0)
	if not p.is_empty():
		var r: Rect2 = p[1]
		var f := (h - 3.0) / maxf(r.size.y, 50.0)
		draw_texture_rect_region(p[0], Rect2(Vector2(_rijen.position.x, y + h - 2.0 - r.size.y * f), r.size * f), r, Color(1, 1, 1, a))
	_zin_op(Rect2(_rijen.position.x + h + 4.0, y, _rijen.size.x - h - 4.0, h), zinnen[i][0], zinnen[i][1], KLEUR[i], a)
	draw_rect(Rect2(_rijen.position.x, y + h - 1.0, _rijen.size.x, 1), Color(INKT, 0.15 * a))

func _regel(r: Rect2, kopje: String, z: Dictionary, welk: String, k: Color) -> void:
	draw_string(letter("schuin"), r.position + Vector2(2, 13), kopje, HORIZONTAL_ALIGNMENT_LEFT, -1, 13 if size.x < 470.0 else 16, k)
	_zin_op(Rect2(r.position + Vector2(2, 15), r.size - Vector2(2, 15)), z, welk, k, 1.0)

## Een zin, woord voor woord, over hoogstens twee regels.
func _zin_op(r: Rect2, z: Dictionary, welk: String, k: Color, a: float) -> void:
	var l: Font = Stijl.LEES
	var vet: Font = Stijl.LEES_VET
	var px := 17 if size.x < 470.0 else 21
	var woorden: Array = []
	for q: Array in Roddel.stuk(z): for w: String in (q[1] as String).split(" "): woorden.append([w, q[0] == welk])
	woorden[-1][0] += "."
	var een := px                                               # liefst op een regel, als de letters dan niet te klein worden
	while een > 15 and woorden.reduce(func(som: float, w: Array) -> float: return som + (vet if w[1] else l).get_string_size(w[0], HORIZONTAL_ALIGNMENT_LEFT, -1, een).x + een * 0.28, 0.0) > r.size.x: een -= 1
	if een > 15: px = een
	while px > 12:                                               # anders in twee
		var x := 0.0
		var n := 1
		for w: Array in woorden:
			var b := (vet if w[1] else l).get_string_size(w[0], HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
			if x > 0.0 and x + b > r.size.x:
				n += 1
				x = 0.0
			x += b + px * 0.28
		if n <= 2 and n * px * 1.25 <= r.size.y + 4.0 or n == 1: break
		px -= 1
	var p := Vector2(0, l.get_ascent(px) + 1.0)
	for w: Array in woorden:
		var f: Font = vet if w[1] else l
		var b := f.get_string_size(w[0], HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		if p.x > 0.0 and p.x + b > r.size.x: p = Vector2(0, p.y + px * 1.24)
		draw_string(f, r.position + p, w[0], HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(k if w[1] else INKT, a))
		if w[1]: draw_rect(Rect2(r.position + p + Vector2(0, 3), Vector2(b, 2)), Color(k, 0.6 * a))
		p.x += b + px * 0.28

func stand() -> Dictionary: return {"spel": "gerucht", "beurt": beurt, "klaar": klaar, "zinnen": zinnen.map(func(q: Array) -> String: return Roddel.tekst(q[0])), "eind": Roddel.tekst(zinnen[-1][0]) if not zinnen.is_empty() else ""}
## Voor een proef: verander het hoeveelste woord in de hoeveelste keuze, en fluister door.
func kies(n: int) -> void:
	if not beurt: return
	_kies_vak(Roddel.stuk(_zin)[n / 10][0])
	_kies[n % 10].pressed.emit()
