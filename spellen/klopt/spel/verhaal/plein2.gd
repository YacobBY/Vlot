# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het praatplein in zaak 2: het ding onder zijn zeil, wie eromheen staat, en wat er gebeurt als je eraan zit.
const VEL := "klopt_ding"
const C := Vector2(116, 254)             ## het midden van het ding
const LAAG := 1416                       ## en zijn laag: wie lager in beeld staat, staat ervoor
const VOOR := Vector2(124, 347)          ## hier staat Haak als hij tegen jou praat
const OP_HET_ZEIL := Vector2(96, 176)
const STEKKER := Vector2(173, 170)
const STOPCONTACT := Vector2(178, 151)
const DELEN: Array[String] = ["rooster", "toetsen", "bel", "klep", "rol", "wagen"]

## `wie` = {id: [plaat, x, y, kijkt, houding]}, in kunstpixels.
static func zet(r: Regie, wie: Dictionary, uur := 9, minuut := 10.0) -> void:
	var t := r.echt
	for d: String in ["wijzers", "kaartjes"]: t.toon(d, false)
	t.zet_klok(uur, minuut, Versie.KLOK, Versie.KLOK_LAAG)
	t.zet_ding("stof", VEL, "stof", C, 2)                     # blaadjes en stof, van het zeil naar de lantaarn: daar ligt iets onder
	t.zet_ding("zeil", VEL, "zeil#0", C, LAAG)
	t.zet_ding("slinger", VEL, "slinger#0", C, LAAG + 2)
	t.zet_ding("briefje", VEL, "briefje", Vector2(139, 162), 1060)
	for id: String in wie: zet_wie(r, id, wie[id])
	if wie.has("mos"): r.vondst("mos", func() -> void:         # wie goed kijkt ziet het al vanaf het begin liggen: een hoopje mos
		r.hoor("ritsel", -4.0)
		t.deel.strooi("blad", t.px("mos") + Vector2(0, -16), 3, 14.0)
		await r.pauze(0.4))
	r.vak("wielen", Rect2(50, 240, 128, 46))
	r.vak("rode_touw", Rect2(92, 200, 44, 58))
	r.vak("torendeur", Rect2(122, 134, 34, 50))
	r.vak("lantaarn", Rect2(166, 70, 24, 88))
	r.vak("dak", Rect2(4, 78, 74, 40))
	r.vak("keien", Rect2(88, 292, 110, 60))

static func zet_wie(r: Regie, id: String, q: Array) -> void: r.echt.zet_dier(id, q[0], r.px(q[1], q[2]), q[3], q[4] if q.size() > 4 else "")

## Wat het kind al uitknipte ligt als tekening in inkt op het zeil.
static func tekening(r: Regie) -> void: for d in DELEN: teken(r, d)
static func teken(r: Regie, d: String) -> void: r.echt.zet_ding("i_" + d, VEL, "i_" + d, C, LAAG + 3 + DELEN.find(d))

## Een hand raakt het zeil aan.
static func hand(r: Regie, p: Vector2) -> void:
	if not r.op_plek() or Hoofd.rust: return
	var s := Sprite2D.new()
	s.texture = Platen.plaat("gemeen", "klein/hand").tex
	s.scale = Vector2(2.4, 2.4)
	s.position = p + Vector2(30, 90)
	s.modulate.a = 0.0
	r.doek.voor.add_child(s)
	var t := r.create_tween()
	t.tween_property(s, "modulate:a", 1.0, 0.12)
	t.parallel().tween_property(s, "position", p, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_callback(func() -> void: r.hoor("doek", -4.0))
	t.tween_interval(0.35)
	t.tween_property(s, "modulate:a", 0.0, 0.25)
	t.tween_callback(s.queue_free)
	await r.pauze(0.56)

## Een rilling over het zeil: blauw als het koud is, oranje als het warm is.
static func rilling(r: Regie, koud := true) -> void:
	if not r.op_plek(): return
	var kleur := Color(0.55, 0.84, 1.3) if koud else Color(1.3, 0.92, 0.6)
	r.hoor("tinkel" if koud else "pruttel", -5.0)
	r.echt.deel.strooi("sneeuw" if koud else "stof", C + Vector2(0, -50), 10, 50.0)
	for i in 14:
		if not r.op_plek(): return
		var g := sin(i / 13.0 * PI)
		for d: String in ["zeil", "slinger"] + DELEN.map(func(q: String) -> String: return "i_" + q):
			if not r.echt.dingen.has(d): continue
			r.echt.dingen[d]["s"].modulate = Color.WHITE.lerp(kleur, g)
			r.echt.schuif(d, Vector2(sin(i * 2.3) * 1.6 * g, 0))
		r.echt.wissel("zeil", "zeil#%d" % (i / 3 % 2))
		await r.pauze(0.055)
	r.echt.wissel("zeil", "zeil#0")
	if r.echt.dingen.has("zeil"): r.echt.dingen["zeil"]["s"].modulate = Color.WHITE

## Het zeil wappert een keer: daar moet je zijn.
static func wapper(r: Regie) -> void:
	if not r.op_plek(): return
	r.hoor("wapper", -4.0)
	for i in 6:
		if not r.op_plek(): return
		r.echt.wissel("zeil", "zeil#%d" % ((i + 1) % 2))
		await r.pauze(0.13)

## Haak springt even op het zeil, en weer terug.
static func haak_erop(r: Regie, terug := VOOR) -> void:
	await r.haak_naar(OP_HET_ZEIL, 0.5)
	r.hoor("boing", -6.0)
	r.doe("haak", "schrik", 500)
	await r.haak_naar(terug, 0.45)

## Het ding rolt een eindje op zijn wielen, en weer terug.
static func rol(r: Regie, ver := 5) -> void:
	r.hoor("piept", -5.0)
	for i in ver * 2 + 1:
		if not r.op_plek(): return
		var n := ver - absi(i - ver)
		for d: String in ["zeil", "slinger"] + DELEN.map(func(q: String) -> String: return "i_" + q): r.echt.schuif(d, Vector2(-2.0 * n, -n))
		if i == ver: r.hoor("piept", -8.0)
		await r.pauze(0.07)
