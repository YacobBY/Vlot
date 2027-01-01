# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 11 (verhaal 3, 1): Hees. Haan kraait, en er komt niets. Woord voor woord in verhalen/uitgeschreven/hup-3.md.
## Wat het kind doet: drie keer op Haan tikken, tot zijn lied eruit valt in vier stukken · het rijm: kom plakken
const PAD := [Vector2(254, 250), Vector2(222, 268), Vector2(186, 290)]      ## onder het hek door
const EEND := Vector2(104, 298)
const SCHAAP := Vector2(226, 318)
const VALT := {"ku_koe": Vector2(108, 268), "ke_eend": Vector2(132, 286), "le_schaap": Vector2(164, 282), "ku_geit": Vector2(184, 262)}      ## hier raken ze de grond
const ROLT := {"ku_koe": [Vector2(84, 272), Vector2(64, 262)], "ke_eend": [Vector2(120, 292)], "le_schaap": [Vector2(200, 300), Vector2(222, 312)], "ku_geit": [Vector2(238, 236), Vector2(300, 212)]}
const STER := [Vector2(34, 306), Vector2(52, 309), Vector2(67, 314)]      ## in de drinkbak, en dezelfde drie in de lucht
const HEMEL := [Vector2(40, 52), Vector2(84, 24), Vector2(118, 70)]
var r: Regie
var e: Erf
var hemel := {}
var draait := 0

func speel(regie: Regie) -> void:
	r = regie
	e = Erf.new(r)
	var delen: Array[Callable] = [_hees, _tik_haan, _ei, _versje, _haak]
	var van := int(Brug.uit_adres("vanaf"))
	Erf.klaar([{"id": "staldeur", "ding": "staldeur", "geluid": "klop", "doet": [{"schud": 1}]}])
	await r.begin("erf", {"avond": true}, _zet_klaar.bind(van))
	for d in delen.slice(van): if not r.gestopt: await d.call()
	await r.klaar()

func _zet_klaar(van: int) -> void:
	e.zet_klaar()
	e.zet_randje(0)
	e.stro(SCHAAP)
	r.zet("haan", Erf.PAAL, 0)
	r.dier("haan").zet_schaduw(false)
	r.zet("krul", PAD[0], 3)
	r.kleed("krul", "krul@muts")
	r.zet_pad(PAD, 0.0 if van == 0 else 999.0)
	r._zet_krul()
	r.zet("eend", EEND, 0, "slaapt")
	r.zet("schaap", SCHAAP, 3, "slaapt")
	if van > 1: e.zet_brok("ke_eend", ROLT["ke_eend"][-1])
	if van > 2: _op_het_ei()
	for i in 3:
		e.leg("ster_bak#%d" % (i % 2), STER[i], "ster%d" % i).z_index = r.wereld.laag(Vector2(51, 334))
		hemel[i] = e.leg("ster_bak#%d" % (i % 2), HEMEL[i])
		hemel[i].z_index = 1
	r.bij_tik = _klein

func _klein(id: String) -> void:
	match id:
		"ster0", "ster1", "ster2": _ster_uit(id)
		"veer": _veer_op()
		"eend": r.hoor("kwak", -6.0)
		"schaap": r.hoor("blaat", -6.0)
		"krul": if r._wacht["wat"] != "krul": _duim()
		"staldeur":                                             # van binnen klopt iets terug, een keer, heel zwaar
			await r.pauze(0.55)
			r.hoor("bonk", 2.0)
			_deur_bolt(2)

func _deur_bolt(hard: int) -> void:
	if r.op_plek(): r.wereld.toon("staldeur", [{"schud": hard}])

## Tik je een ster in de drinkbak aan, dan gaat hij uit, en boven de heuvel ook.
func _ster_uit(id: String) -> void:
	var s: Sprite2D = r.spul[id]
	r.eraf(id)
	r.hoor("tinkel", -6.0)
	var boven: Sprite2D = hemel[int(id.right(1))]
	for q: Sprite2D in [s, boven]: if is_instance_valid(q): Regie.wissel(q, Erf.VEL, "ster_bak#2" if q == s else "ster_bak#1")
	await r.pauze(0.35)
	for q: Sprite2D in [s, boven]: if is_instance_valid(q): q.queue_free()

## Tikt het kind op Krul, dan draait hij een duim verder. Het helpt bijna niet.
func _duim() -> void:
	if r.dier("krul") == null: return
	draait += 1
	r.hoor("slijm", -4.0)
	r.doe("krul", "sip", 320)
	if r._spreekt == "" and r._wacht["soort"] != "plak": r.zeg("hup")
	if draait == 2 and r.dier("krul").kijkt == 3 and r._stap in ["draait", "versje", "haak"]: r.dier("krul").draai(2)

# ------------------------------------------------------------------ 1. er komt niets

func _hees() -> void:
	r.stap("hees")
	await r.pauze(1.0)
	await e.probeer(2)
	_veer_valt()
	await r.pauze(0.5)
	r.hup(34)                                                  # intussen komt Krul onder het hek door
	if r.dier("haan") != null:
		r.dier("haan").kijk_naar(Erf.ZON)
		await r.pauze(0.8)
		r.doe("haan", "snavel", 1500)                            # hij kijkt scheel naar zijn eigen snavel
	await r.pauze(1.2)
	await r.hup(46)
	if r.dier("haan") != null: r.dier("haan").draai(0)
	await r.zeg("dag_haan")
	await r.pauze(1.9)                                          # een hele tijd niets
	await r.zeg(["was_jij_dat", "dat_was_ik", "mijn_lied_zit_vast"])

func _veer_valt() -> void:
	if r.dier("haan") == null or Hoofd.rust: return
	var s := e.leg("veer#0", r.dier("haan").voet() + Vector2(-8, -30), "veer", Erf.VEL)
	s.z_index = 2500
	r.hoor("vleugels", -12.0)
	var van := s.position
	var t := s.create_tween()
	t.tween_method(func(g: float) -> void:
		s.position = van.lerp(Vector2(158, 272), g) + Vector2(sin(g * 11.0) * 13.0 * (1.0 - g * 0.6), 0)
		Regie.wissel(s, Erf.VEL, "veer#%d" % (int(g * 9.0) % 2)), 0.0, 1.0, 2.6)

## De veer dwarrelt omhoog en landt op de muts van Krul. Krul kijkt omhoog. Hij ziet alleen muts.
func _veer_op() -> void:
	var s: Sprite2D = r.spul.get("veer")
	var k := r.dier("krul")
	if s == null or k == null: return
	r.eraf("veer")
	r.hoor("zwiep", -12.0)
	var van := s.position
	var t := s.create_tween()
	t.tween_method(func(g: float) -> void:
		if not is_instance_valid(k): return
		s.position = van.lerp(k.voet() + Vector2(-9 if k.kijkt == 3 else 2, -34), g) + Vector2(sin(g * 9.0) * 10.0, -sin(g * PI) * 46.0), 0.0, 1.0, 1.3)
	await t.finished
	if not is_instance_valid(s) or not is_instance_valid(k): return
	s.reparent(k)
	s.z_index = 2
	r.doe("krul", "kijk", 1400)

# ------------------------------------------------------------------ 2. tik op Haan, en nog eens, en KRAK

func _tik_haan() -> void:
	r.stap("tik_haan")
	for i in 3:
		await r.tik("haan", [func() -> void: r.doe("haan", "wijs", 1300), func() -> void:
			await r.zeg("tik_eens_op_haan")
			await r.wijs_tik("haan")], 2.5 if i == 0 else Regie.HINT_S)
		if r.gestopt: return
		if i > 0 and r.dier("haan") != null:                      # hij wordt er rood van
			r.kleed("haan", "haan@rood")
			r.dier("haan").zet_schaduw(false)
		await e.probeer(2 + i, 1.16 + i * 0.07)
	await _krak()

func _krak() -> void:
	r.stap("krak")
	if r.dier("haan") == null: return
	r.hoor("krak", 4.0)
	r.wereld.beef(Vector2(3, 2), 0.3)
	r.doe("haan", "schrik", 900)
	var snavel: Vector2 = r.dier("haan").voet() + Vector2(12, -34)
	for b: String in Erf.LIED:                                  # ze stuiteren van de paal, en roepen iets als ze de grond raken
		var s := e.zet_brok(b, snavel)
		if s == null: return
		s.z_index = 3000
		r.eraf(b)
		await e.rolt(s, [VALT[b]], 34.0, 0.4)
		await e.zing(b, "", false)
	r.kleed("haan", "haan", "open")
	if r.dier("haan") != null: r.dier("haan").zet_schaduw(false)
	for b: String in Erf.LIED: _rolt_weg(b)
	r.hoor("schuif", -8.0)
	await r.pauze(0.9)
	r.hoor("blaas", -2.0)                                        # Haan doet zijn snavel open. Er komt alleen lucht
	await r.pauze(0.7)
	if r.dier("haan") != null: r.dier("haan").houding = ""
	await r.zeg(["daar_gaat_het", "in_vier_stukken"])

func _rolt_weg(b: String) -> void:
	var s: Sprite2D = e.brok.get(b)
	await e.rolt(s, ROLT[b], 9.0, 0.42)
	if b != "ke_eend" and s != null and is_instance_valid(s):     # onder de staldeur door, het stro in, het hek uit
		e.haal(b)
		e.brok.erase(b)

# ------------------------------------------------------------------ 3. Eend heeft een ei

func _ei() -> void:
	r.stap("ei")
	var s: Sprite2D = e.brok.get("ke_eend")
	await e.rolt(s, [Vector2(110, 298)], 5.0, 0.3)
	r.hoor("kwak", -2.0)
	if r.dier("eend") != null: r.dier("eend").houding = ""
	r.doe("eend", "schrik", 500)
	await r.pauze(0.7)
	r.doe("eend", "kijk", 900)
	await e.zing("ke_eend")
	await r.pauze(0.4)
	_op_het_ei()
	r.hoor("boing", -4.0)
	await r.zeg("een_ei_ik_heb_een_ei")

## Ze zit erbovenop: het brok kijkt er onder haar nog net uit.
func _op_het_ei() -> void:
	var d := r.dier("eend")
	var s: Sprite2D = e.brok.get("ke_eend")
	if d == null or s == null: return
	s.position = EEND + Vector2(0, 2)
	r.eraf("ke_eend")
	d.houding = "zit"
	d.hoogte = 7.0
	d.zet_neer(r.voxel(EEND))
	s.z_index = d.z_index - 1

# ------------------------------------------------------------------ 4. Krul draait zich om, en zegt zijn versje

func _versje() -> void:
	r.stap("draait")
	await r.zeg("ik_zoek_ze_wel")
	r.hoor("slijm", -4.0)
	r.doe("krul", "sip", 700)
	await r.pauze(0.9)
	for q: Vector2 in [Vector2(186, 290), Erf.ZON]:               # Haan kijkt naar Krul, naar de heuvel, en naar het kind
		if r.dier("haan") != null: r.dier("haan").kijk_naar(q)
		await r.pauze(0.7)
	if r.dier("haan") != null: r.dier("haan").draai(0)
	r.stap("versje")
	await _zeg_versje()
	if r.dier("krul") != null: r.dier("krul").draai(2)
	await r.bollen(["k", "o", "m"])
	r.doe("eend", "juich", 900)
	await r.zeg_los("ei", 1.1)
	await r.tot_geplakt(["kom"], [func() -> void:
		await _zeg_versje()
		await r.hint_klanken(), r.hint_handje, func() -> void:
			await r.zeg("wat_rijmt_op_om")
			await r.hint_handje()], _mok)
	if not r.op_plek(): return
	await r.wordt("kom", Erf.KOM - Vector2(0, 30), 1.1)
	r.harm.hide()
	e.zet_kom()
	r.hoor("klonk", -4.0)
	if not Hoofd.rust: for s: Sprite2D in e.kom: s.create_tween().tween_property(s, "scale", Vector2.ONE, 0.35).from(Vector2(0.4, 0.4)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await r.pauze(1.0)

func _zeg_versje() -> void: await r.zeg(["vier_brokken_weg", "wie_heeft_een"])

## Achterstevoren is het ook iets: een mok. Daar past er een in.
func _mok(w: String) -> bool:
	if w != "mok": return false
	var s := e.leg("mok", Erf.KOM - Vector2(0, 6), "mok")
	if s != null:
		s.z_index = 3800
		r.hoor("klonk")
		if not Hoofd.rust: s.create_tween().tween_property(s, "scale", Vector2.ONE, 0.3).from(Vector2(0.3, 0.3)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await r.pauze(0.5)
	await r.zeg(["een_mok", "daar_past_er_een_in"])
	r.hoor("poef", -6.0)
	e.haal("mok")
	return true

# ------------------------------------------------------------------ het haakje: achter de staldeur, heel laag

func _haak() -> void:
	r.stap("haak")
	if e.kom.is_empty(): e.zet_kom()
	for i in 2:
		await r.pauze(0.7)
		if r.gestopt: return
		if not Hoofd.rust and not Hoofd.vlug: r.echo_pad("woord/ku_koe", -3.0 - i * 2.0, 2.0)
		_deur_bolt(1 + i)
		e.tril_kom(1.2)
		for id: String in r.wereld.dieren(): if r.dier(id) != null: r.dier(id).kijk_naar(Vector2(64, 240))
		await r.pauze(1.0)
	await r.pauze(0.5)
