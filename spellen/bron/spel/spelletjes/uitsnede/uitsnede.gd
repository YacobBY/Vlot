# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://spelletjes/gemeen/spelletje.gd"
## De uitsnede: een grote, drukke foto en een klein kader. Schuif het kader, maak het groter of kleiner: eronder staat meteen wat de krant ervan maakt.
## Jij kiest wat erin komt. Daarna schrijven de lezers, en schuift de foto open: dit stond er net buiten.
const Fotos := preload("res://spelletjes/uitsnede/fotos.gd")
const HEEL := Vector2(540, 360)
const SMALST := 84.0
const BREEDST := 420.0
const GREEP := 30.0                  ## zo dicht bij een hoek pak je de hoek

var groot := Toneel.new()
var klein := Toneel.new()
var _rand := Control.new()
var druk := knop("druk", "In de krant", true, 21)
var anders := knop("anders", "Ander kader")
var volgende := knop("volgende", "Nieuwe foto", true)
var kader := Rect2(200, 200, 126, 84)
var nr := 0
var gedrukt := false
var u := {}                          ## wat de krant er nu van maakt
var _lijst: Array = []
var _vingers := {}                   ## nummer -> plek
var _doe := ""                       ## "schuif", "hoek" of "knijp"
var _vast := Vector2.ZERO
var _begin_kader := Rect2()
var _begin_afstand := 1.0
var _flits := 0.0
var _brieven: Array = []             ## [wie, gevoel, tekst, hoe lang al]
var _open := 0.0                     ## 0 tot 1: de gedrukte foto schuift open
var _beurt := 0
var _geraakt := false
var _t := 0.0

static var _was := -1

func begin() -> void:
	titel = "Halve foto"
	_lijst = Fotos.lijst()
	for t: Toneel in [groot, klein]:
		t.maat = HEEL
		t.vast = true
		add_child(t)
	_rand.name = "foto"
	_rand.mouse_filter = Control.MOUSE_FILTER_STOP
	_rand.gui_input.connect(_raak)
	_rand.draw.connect(_teken_rand)
	add_child(_rand)
	for b: Button in [druk, anders, volgende]: add_child(b)
	move_child(enzo, -1)
	druk.pressed.connect(pers)
	anders.pressed.connect(func() -> void: terug_naar_foto())
	volgende.pressed.connect(func() -> void: open((nr + 1) % _lijst.size()))
	open(maxi(0, _was))

func open(n: int) -> void:
	nr = n
	_was = n
	var f: Dictionary = _lijst[nr]
	for t: Toneel in [groot, klein]:
		t.decor = f["decor"]
		t.zet(f["delen"], true)
	kader = f["begin"]
	terug_naar_foto()
	Geluid.speel("blad", -4.0)
	enzo.show()
	enzo.zeg(["Schuif het kader eens omhoog. Of trek aan een hoek, dan...", "Er gebeurt hier van alles. Maar in de krant past maar een klein...", "Wat je niet laat zien, dat is er ook niet. Toch? Of is dat juist..."][nr % 3])
	_geraakt = false

func terug_naar_foto() -> void:
	_beurt += 1
	gedrukt = false
	_brieven.clear()
	_open = 0.0
	klein.inkt = 0.0
	groot.show()
	_rand.show()
	_lees(true)
	_leg()

# ------------------------------------------------------------------ het kader

func _lees(stil := false) -> void:
	klein.kijk = kader
	klein.queue_redraw()
	_rand.queue_redraw()
	var nieuw: Dictionary = Fotos.lees(_lijst[nr], kader, Toneel)
	if nieuw.get("kop") != u.get("kop"):
		u = nieuw
		_flits = 1.0
		if not stil: Klank.speel("tikmachine", -2.0)
	queue_redraw()

func zet_kader(r: Rect2) -> void:
	r.size.x = clampf(roundf(r.size.x), SMALST, BREEDST)
	r.size.y = roundf(r.size.x * 2.0 / 3.0)
	r.position = r.position.round().clamp(Vector2.ZERO, HEEL - r.size)
	if r == kader: return
	kader = r
	_lees()

func _schaal() -> float: return groot.size.x / HEEL.x
func _op_foto(p: Vector2) -> Vector2: return (p - groot.position + _rand.position) / _schaal()

func _raak(e: InputEvent) -> void:
	if gedrukt: return
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_groter(1.08 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.08)
		return
	var v := vinger(e)
	if v.is_empty(): return
	_rand.accept_event()
	match v["doet"]:
		"neer":
			_vingers[v["nr"]] = v["p"]
			if not _geraakt:
				_geraakt = true
				enzo.zeg("")
				enzo.hide()
				leg()                                        # nu pas komt de knop
			_begin_beweging()
		"op":
			_vingers.erase(v["nr"])
			_begin_beweging()
		"sleep":
			if not _vingers.has(v["nr"]): return
			_vingers[v["nr"]] = v["p"]
			_beweeg()

func _groter(f: float) -> void:
	var m := kader.get_center()
	var b := clampf(kader.size.x * f, SMALST, BREEDST)
	zet_kader(Rect2(m - Vector2(b, b * 2.0 / 3.0) * 0.5, Vector2(b, b * 2.0 / 3.0)))

func _hoeken() -> Array:
	var r := Rect2(kader.position * _schaal() + groot.position - _rand.position, kader.size * _schaal())
	return [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]

func _begin_beweging() -> void:
	_begin_kader = kader
	_doe = ""
	if _vingers.size() >= 2:
		var v: Array = _vingers.values()
		_doe = "knijp"
		_begin_afstand = maxf(20.0, (v[0] as Vector2).distance_to(v[1]))
		_vast = _op_foto(((v[0] as Vector2) + v[1]) * 0.5)
		return
	if _vingers.is_empty(): return
	var p: Vector2 = _vingers.values()[0]
	var h := _hoeken()
	for i in 4:
		if (h[i] as Vector2).distance_to(p) < minf(GREEP, maxf(20.0, kader.size.x * _schaal() * 0.36)):
			_doe = "hoek"
			_vast = [kader.end, Vector2(kader.position.x, kader.end.y), kader.position, Vector2(kader.end.x, kader.position.y)][i]      # de hoek ertegenover blijft staan
			return
	_doe = "schuif"
	var q := _op_foto(p)
	if not kader.grow(8).has_point(q):                              # ernaast getikt: het kader komt ernaartoe
		zet_kader(Rect2(q - kader.size * 0.5, kader.size))
		_begin_kader = kader
	_vast = q

func _beweeg() -> void:
	var v: Array = _vingers.values()
	match _doe:
		"schuif": zet_kader(Rect2(_begin_kader.position + _op_foto(v[0]) - _vast, kader.size))
		"hoek":
			var q := _op_foto(v[0])
			var d := q - _vast
			var b := clampf(maxf(absf(d.x), absf(d.y) * 1.5), SMALST, BREEDST)
			var ruimte := Vector2(_vast.x if d.x < 0.0 else HEEL.x - _vast.x, (_vast.y if d.y < 0.0 else HEEL.y - _vast.y) * 1.5)
			b = minf(b, maxf(SMALST, minf(ruimte.x, ruimte.y)))
			var m := Vector2(b, b * 2.0 / 3.0)
			zet_kader(Rect2(Vector2(_vast.x - (m.x if d.x < 0.0 else 0.0), _vast.y - (m.y if d.y < 0.0 else 0.0)), m))
		"knijp":
			if v.size() < 2: return
			var b := clampf(_begin_kader.size.x * (v[0] as Vector2).distance_to(v[1]) / _begin_afstand, SMALST, BREEDST)
			var m := Vector2(b, b * 2.0 / 3.0)
			var mid := _begin_kader.get_center() + _op_foto(((v[0] as Vector2) + v[1]) * 0.5) - _vast
			zet_kader(Rect2(mid - m * 0.5, m))

# ------------------------------------------------------------------ in de krant, en dan de lezers

## Het kader, zo ver open dat precies te zien is wat er miste.
func _eromheen() -> Rect2:
	var r := kader
	for d: Dictionary in _lijst[nr]["delen"]: if d["id"] in u["zonder"]: r = r.merge(Fotos.vak_van(d, Toneel).grow(6.0))
	var b := clampf(maxf(maxf(r.size.x, r.size.y * 1.5), kader.size.x * (1.35 if not (u["zonder"] as Array).is_empty() else 1.9)), 150.0, HEEL.x)
	var m := Vector2(b, b * 2.0 / 3.0)
	return Rect2((r.get_center() - m * 0.5).clamp(Vector2.ZERO, HEEL - m), m)

func pers() -> void:
	if gedrukt: return
	gedrukt = true
	enzo.hide()
	_beurt += 1
	var mijn := _beurt
	Klank.speel("sluiter")
	_leg()
	var t := create_tween()
	t.tween_property(klein, "inkt", 1.0, 0.4 if not Hoofd.rust else 0.01)
	await wacht(0.45)
	Klank.speel("pers")
	for b: Array in u["lezers"]:
		await wacht(1.0 if _brieven.is_empty() else 1.7)
		if mijn != _beurt: return
		_brieven.append([b[0], b[1], b[2], 0.0])
		Klank.speel("gum", -2.0)
	if str(u["buiten"]) == "": return
	await wacht(2.0)
	if mijn != _beurt: return
	Geluid.speel("zwiep", -8.0)                                  # de foto schuift open: dit stond er net buiten
	var wijd := _eromheen()
	var w := create_tween()
	w.tween_property(klein, "kijk", wijd, 0.9 if not Hoofd.rust else 0.01).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	w.parallel().tween_property(self, "_open", 1.0, 0.9 if not Hoofd.rust else 0.01)
	w.parallel().tween_property(klein, "inkt", 0.0, 0.9 if not Hoofd.rust else 0.01)

# ------------------------------------------------------------------ op het scherm

func leg() -> void:
	var v := veilig()
	var b := breed()
	var x := roundf((size.x - b) * 0.5)
	var y := v.position.y + BALK + 10.0
	var knopy := v.end.y - 60.0
	var tekst_h := 88.0 if b < 400.0 else 104.0
	var gb := minf(b, (knopy - y - 20.0 - tekst_h) / 1.62 * 1.5)           # op een tablet wat kleiner: dan is het knipsel eronder ook goed te zien
	groot.size = Vector2(roundf(gb), roundf(gb * 2.0 / 3.0))
	groot.position = Vector2(roundf((size.x - gb) * 0.5), y)
	_brief_vak = Rect2(x, y, b, groot.size.y)
	_rand.position = groot.position - Vector2(12, 8)
	_rand.size = groot.size + Vector2(24, 20)
	var onder := y + groot.size.y + 10.0
	_knip = Rect2(x, onder, b, knopy - 10.0 - onder)
	var fh := minf(_knip.size.y - tekst_h, (b - 16.0) * 2.0 / 3.0)
	klein.size = Vector2(roundf(fh * 1.5), fh)
	klein.position = Vector2(x + (b - klein.size.x) * 0.5, onder + (54.0 if b < 400.0 else 64.0))
	_knip.size.y = klein.position.y + klein.size.y + 36.0 - onder
	enzo.size = Vector2(b - 8.0, 74)
	enzo.position = Vector2(x + 4.0, minf(knopy - 84.0, _knip.end.y + 8.0) if _geraakt or gedrukt else v.end.y - 78.0)      # tot je het kader aanraakt staat hij waar straks de knop komt: niet over de foto heen
	druk.size = Vector2(minf(b, 260.0), 54)
	druk.position = Vector2((size.x - druk.size.x) * 0.5, knopy)
	var h := (b - 10.0) * 0.5
	anders.size = Vector2(h, 52)
	volgende.size = Vector2(h, 52)
	anders.position = Vector2(x, knopy + 1.0)
	volgende.position = Vector2(x + h + 10.0, knopy + 1.0)
	druk.visible = not gedrukt and (_geraakt or enzo.tekst == "")
	anders.visible = gedrukt
	volgende.visible = gedrukt
	groot.visible = not gedrukt
	_rand.visible = not gedrukt

var _brief_vak := Rect2()
var _knip := Rect2()                 ## het knipsel onderaan

func _process(dt: float) -> void:
	_t += dt
	_flits = move_toward(_flits, 0.0, dt * 3.5)
	for q: Array in _brieven: q[3] += dt
	if not _geraakt and not gedrukt: _rand.queue_redraw()
	queue_redraw()

func _draw() -> void:
	super()
	if u.is_empty(): return
	# het knipsel: kop, foto, bijschrift
	var vel := _knip.grow_individual(2, 2, 2, 2)
	draw_rect(Rect2(vel.position + Vector2(2, 3), vel.size), Color(0, 0, 0, 0.12))
	draw_rect(vel, Color("fffaf0") if not gedrukt else Color("faf3e3"))
	var l := letter("vet")
	var px := 23 if size.x < 470.0 else 29
	var breed_ := _knip.size.x - 20.0
	while px > 17 and l.get_multiline_string_size(u["kop"], HORIZONTAL_ALIGNMENT_CENTER, breed_, px).y > px * 1.37 * 2.1 or px > 17 and l.get_string_size(u["kop"], HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > breed_ and px > 20: px -= 1
	while px > 13 and l.get_multiline_string_size(u["kop"], HORIZONTAL_ALIGNMENT_CENTER, breed_, px).y > klein.position.y - _knip.position.y - 4.0: px -= 1      # een lange kop valt niet over de foto
	var m := l.get_multiline_string_size(u["kop"], HORIZONTAL_ALIGNMENT_CENTER, breed_, px)
	var ruimte := klein.position.y - _knip.position.y
	draw_multiline_string(l, Vector2(_knip.position.x + 10.0, _knip.position.y + (ruimte - m.y) * 0.5 + l.get_ascent(px)), u["kop"], HORIZONTAL_ALIGNMENT_CENTER, breed_, px, -1, INKT.lerp(BLAUW, _flits * 0.8))
	draw_rect(Rect2(klein.position - Vector2(2, 2), klein.size + Vector2(4, 4)), INKT)
	var s := letter("schuin")
	var tekst: String = u["tekst"] if _open < 0.5 else "Net buiten beeld: %s." % u["buiten"]
	var sp := 15 if size.x < 470.0 else 18
	while sp > 12 and s.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, sp).x > _knip.size.x - 12.0: sp -= 1
	draw_string(s, Vector2(_knip.position.x + 6.0, _knip.end.y - 11.0), tekst, HORIZONTAL_ALIGNMENT_CENTER, _knip.size.x - 12.0, sp, INKT if _open < 0.5 else ROOD)
	var ky := _knip.end.y + 16.0                                # op een lange telefoon is er onder het knipsel nog plek: daar staat de rest van de krant
	if not enzo.visible: kolommen(Rect2(_knip.position.x + 4.0, ky, _knip.size.x - 8.0, druk.position.y - 14.0 - ky), nr + 3, 2 if size.x < 470.0 else 3)
	if gedrukt: _teken_brieven()

## Brieven van lezers, op de plek waar net de grote foto lag.
func _teken_brieven() -> void:
	var r := _brief_vak
	draw_string(letter("kop"), r.position + Vector2(2, 20), "Brieven van lezers", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, INKT)
	draw_rect(Rect2(r.position.x, r.position.y + 27.0, r.size.x, 1), INKT)
	var n: int = maxi(3, (u["lezers"] as Array).size())
	var h := (r.size.y - 32.0) / n
	var l: Font = Stijl.LEES
	var px := 16 if size.x < 470.0 else 20
	for i in _brieven.size():
		var q: Array = _brieven[i]
		var in_ := 1.0 - pow(1.0 - clampf(float(q[3]) / 0.3, 0.0, 1.0), 3.0)
		var y := r.position.y + 32.0 + i * h + (1.0 - in_) * 18.0
		var vak := Rect2(r.position.x + 58.0, y + 3.0, r.size.x - 60.0, h - 8.0)
		draw_rect(Rect2(vak.position + Vector2(2, 2), vak.size), Color(0, 0, 0, 0.10 * in_))
		draw_rect(vak, Color(Color("fffdf5"), in_))
		for k in int(vak.size.y / 12.0): draw_rect(Rect2(vak.position.x, vak.position.y + 11.0 + k * 12.0, vak.size.x, 1), Color(0.3, 0.5, 0.75, 0.10 * in_))
		var p := Vel.hoofd(q[0], q[1], ["1", "2", "0"][int(float(q[3]) / 0.11) % 3] if float(q[3]) < 1.1 else "0")
		if not p.is_empty():
			var b: Rect2 = p[1]
			var f := minf(54.0 / b.size.x, (h - 2.0) / b.size.y)
			draw_texture_rect_region(p[0], Rect2(Vector2(r.position.x, y + h - 4.0 - b.size.y * f), b.size * f), b, Color(1, 1, 1, in_))
		var z := px
		while z > 13 and l.get_multiline_string_size(q[2], HORIZONTAL_ALIGNMENT_LEFT, vak.size.x - 14.0, z).y > vak.size.y - 4.0: z -= 1
		var mt := l.get_multiline_string_size(q[2], HORIZONTAL_ALIGNMENT_LEFT, vak.size.x - 14.0, z)
		draw_multiline_string(l, vak.position + Vector2(8, (vak.size.y - mt.y) * 0.5 + l.get_ascent(z)), q[2], HORIZONTAL_ALIGNMENT_LEFT, vak.size.x - 14.0, z, -1, Color(INKT, in_))

func _teken_rand() -> void:
	var f := _schaal()
	var o := groot.position - _rand.position
	var r := Rect2(o + kader.position * f, kader.size * f)
	var alles := Rect2(o, groot.size)
	var donker := Color(0.10, 0.09, 0.16, 0.46)
	for q: Rect2 in [Rect2(alles.position, Vector2(alles.size.x, r.position.y - alles.position.y)), Rect2(alles.position.x, r.end.y, alles.size.x, alles.end.y - r.end.y), Rect2(alles.position.x, r.position.y, r.position.x - alles.position.x, r.size.y), Rect2(r.end.x, r.position.y, alles.end.x - r.end.x, r.size.y)]:
		if q.size.x > 0.0 and q.size.y > 0.0: _rand.draw_rect(q, donker)
	_rand.draw_rect(alles.grow(1.0), INKT, false, 2.0)
	_rand.draw_rect(r.grow(1.0), Color("fffaf0"), false, 2.0)
	_rand.draw_rect(r.grow(2.5), Color(INKT, 0.8), false, 1.0)
	var adem := 0.0 if _geraakt else absf(sin(_t * 3.0)) * 3.0
	for i in 4:                                                  # vier stevige hoeken: daar kun je aan trekken
		var h: Vector2 = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)][i]
		var in_: Vector2 = [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)][i]
		h -= in_ * adem
		for dik: Array in [[11.0, INKT], [7.0, Color("ffd94f")]]:
			var d: float = dik[0]
			var lang := 15.0 + (d - 7.0) * 0.5
			var hoek := h - in_ * d * 0.5
			_rand.draw_rect(Rect2(hoek, in_ * Vector2(lang, d)).abs(), dik[1])
			_rand.draw_rect(Rect2(hoek, in_ * Vector2(d, lang)).abs(), dik[1])

func stand() -> Dictionary: return {"spel": "uitsnede", "kop": u.get("kop", ""), "gedrukt": gedrukt, "nr": nr, "kader": [kader.position.x, kader.position.y, kader.size.x]}
func vlakken() -> Dictionary: return {"kader": Rect2(groot.global_position + kader.position * _schaal(), kader.size * _schaal())} if not gedrukt else {}
## Voor een proef: zet het kader op een plek, als x * 1000000 + y * 1000 + breedte.
func kader_op(n: int) -> void:
	@warning_ignore("integer_division")
	zet_kader(Rect2(n / 1000000, n / 1000 % 1000, n % 1000, 0))
