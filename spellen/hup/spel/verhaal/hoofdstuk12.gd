# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 12 (verhaal 3, 2): In vier stukken. Ieder heeft een brok van Haans lied gevonden. Woord voor woord in verhalen/uitgeschreven/hup-3.md.
## Wat het kind doet: op de stal kloppen en het brok van de neus tikken · op Eend tikken · door de wol wrijven · de sok naar Geit slepen · het rijm: nu plakken
const KRUL := Vector2(178, 290)
const EEND := Vector2(104, 298)
const SCHAAP := Vector2(228, 320)
const GEIT := Vector2(228, 252)
const SOK := Vector2(216, 348)
const KNIJPER := Vector2(250, 334)
const DEUR := [{"id": "staldeur", "ding": "staldeur", "geluid": "klop", "doet": [{"wacht": 60}]}, {"id": "hekgat", "vlak": [214, 176, 44, 46], "doet": [{"wacht": 60}]}]
var r: Regie
var e: Erf
var kauwt := false
var sok: Sprite2D

func speel(regie: Regie) -> void:
	r = regie
	e = Erf.new(r)
	var delen: Array[Callable] = [_stal, _eend, _schaap, _geit, _omgedraaid, _versje, _kraait]
	var van := int(Brug.uit_adres("vanaf"))
	Erf.klaar(DEUR)
	await r.begin("erf", {"avond": true}, _zet_klaar.bind(van))
	for d in delen.slice(van): if not r.gestopt: await d.call()
	await r.klaar()

func _zet_klaar(van: int) -> void:
	e.zet_klaar()
	e.zet_randje(0)
	e.stro(SCHAAP)
	e.zet_kom(Erf.LIED.slice(0, mini(van, 4)))
	r.zet("haan", Erf.PAAL, 0)
	r.dier("haan").zet_schaduw(false)
	r.zet("krul", KRUL, 2)
	r.kleed("krul", "krul@muts")
	r.zet("eend", EEND, 0, "zit" if van < 2 else "")
	if van < 2:
		e.zet_brok("ke_eend", EEND + Vector2(0, 2))
		r.eraf("ke_eend")
		r.dier("eend").hoogte = 7.0
		r.dier("eend").zet_neer(r.voxel(EEND))
		e.brok["ke_eend"].z_index = r.dier("eend").z_index - 1
	r.zet("schaap", SCHAAP, 3, "lig" if van < 3 else "")
	if van > 0: _deur_open()
	if van == 3: _leg_sok(SOK)
	if van > 3: _geit_staat(false)
	r.bij_tik = _klein

func _klein(id: String) -> void:
	if id in Erf.LIED and r._wacht["wat"] != id and r._spreekt == "":      # elk brok in de kom zegt wat hij is, met zijn eigen stem
		await e.zing(id)
		return
	match id:
		"kom": e.tril_kom()
		"koebel": _koe_kijkt()
		"knijper":                                              # hij hapt
			var s: Sprite2D = r.spul.get("knijper")
			if s == null: return
			r.hoor("klik", 2.0)
			for n in [1, 0, 1, 0]:
				if not is_instance_valid(s): return
				Regie.wissel(s, Erf.VEL, "knijper#%d" % n)
				await r.pauze(0.14)
		"hekgat":                                               # het heeft de vorm van een hap, en Geit neemt er nog een
			if r.dier("geit") == null: return
			r.hoor("hap")
			r.doe("geit", "hap", 900)
			e.leg("hek_hap_nacht#1", Vector2.ZERO).z_index = r.wereld.laag(Vector2(225, 232)) + 1
		"eend": r.hoor("kwak", -6.0)
		"schaap": if r._wacht["wat"] != "schaap": r.hoor("blaat", -4.0)
		"geit": if r._wacht["soort"] in ["", "plak"]: r.doe("geit", "kauwt", 900)

# ------------------------------------------------------------------ 1. op de stal: een grote natte neus, met een brok erop

func _deur_open() -> void:
	r.wereld.zet_beeld("staldeur", "staldeur#1")
	r.mond_van["koe"] = Vector2(66, 208)

func _stal() -> void:
	r.stap("stal")
	await r.pauze(0.8)
	await r.tik("staldeur", [_achter_de_deur, func() -> void:
		await r.zeg("klop_op_de_stal")
		await r.wijs_tik("staldeur")], 1.0)
	if r.gestopt: return
	await r.pauze(0.35)
	r.hoor("deur", 2.0)
	_deur_open()
	var s := e.zet_brok("ku_koe", Erf.NEUS)
	if s != null: s.z_index = r.wereld.laag(Vector2(82, 290))
	r.hoor("praat_koe", -4.0)
	await r.pauze(0.7)
	await r.zeg("ik_heb_iets_gevonden")
	await e.zing("ku_koe")
	await r.zeg("bijna_mijn_naam")
	await r.tik("ku_koe", [e.zing.bind("ku_koe"), func() -> void: await r.wijs_tik("ku_koe")], 2.0)
	if r.gestopt: return
	await e.in_de_kom("ku_koe", [Vector2(84, 292)])
	await r.zeg(["is_dat_van_haan", "mag_ik_het_ook_eens"])
	r.doe("haan", "kijk", 600)
	await r.pauze(0.3)
	await r.zeg("nee_haan")

func _achter_de_deur() -> void:
	if not Hoofd.rust and not Hoofd.vlug: r.echo_pad("woord/ku_koe", -4.0, 2.0)
	if r.op_plek(): r.wereld.toon("staldeur", [{"schud": 2}])
	await r.pauze(0.9)

func _koe_kijkt() -> void: r.hoor("belletje", -2.0)

# ------------------------------------------------------------------ 2. het komt uit

func _eend() -> void:
	r.stap("eend")
	await _wipt()
	await r.zeg("het_komt_uit")
	await r.tik("eend", [_wipt, func() -> void:
		await r.zeg("eend_zit_ergens_op")
		await r.wijs_tik("eend")], 2.0)
	if r.gestopt or r.dier("eend") == null: return
	var d := r.dier("eend")
	d.houding = ""
	d.hoogte = 0.0
	d.zet_neer(r.voxel(EEND + Vector2(-22, -6)))                # ze staat op om te kijken
	r.doe("eend", "kijk", 1200)
	r.hoor("boing", -4.0)
	var s: Sprite2D = e.brok.get("ke_eend")
	for p: Vector2 in [Vector2(116, 292), Vector2(128, 300)]:     # het wipt onder haar vandaan, ke! ke!, en wipt door
		await e.zing("ke_eend", "", false)
		await e.rolt(s, [p], 15.0, 0.32, false)
	await e.in_de_kom("ke_eend")
	r.doe("eend", "juich", 1200)
	await r.zeg("het_loopt_al")
	r.doe("eend", "wuif", 1500)
	await r.zeg("dag_ei")

func _wipt() -> void:
	r.hoor("boing", -8.0)
	r.doe("eend", "schrik", 420)
	await e.zing("ke_eend")

# ------------------------------------------------------------------ 3. er zit iets in de wol

func _schaap() -> void:
	r.stap("schaap")
	if r.dier("schaap") != null: r.dier("schaap").houding = ""
	r.hoor("blaat", -3.0)
	await r.pauze(0.5)
	await _in_de_wol()
	await r.zeg("ben_ik_dat")
	var uit := [false, false]
	await r.sleep("schaap", 62.0, func(g: float) -> void:
		var d := r.dier("schaap")
		if d == null: return
		if g > 0.0 and not Hoofd.rust: d.lijf().rotation = sin(Time.get_ticks_msec() * 0.04) * 0.05 * float(g < 1.0)
		if g > 0.34 and not uit[0]:                              # er valt een knijper uit
			uit[0] = true
			_valt_eruit("knijper#0", KNIJPER, "knijper")
		if g > 0.68 and not uit[1]:                              # en een sok
			uit[1] = true
			_leg_sok(SCHAAP + Vector2(-16, -14))
			if sok != null: e.rolt(sok, [SOK], 24.0, 0.45)
			r.hoor("plop_los", -4.0), [_in_de_wol, func() -> void:
		await r.zeg("voel_in_de_wol")
		await _wijs_wrijf()], 1.6)
	if r.gestopt or r.dier("schaap") == null: return
	r.dier("schaap").lijf().rotation = 0.0
	var s := e.zet_brok("le_schaap", SCHAAP + Vector2(-14, -14))
	if s != null: s.z_index = r.dier("schaap").z_index + 2
	r.hoor("plop_los")
	await e.zing("le_schaap")
	await e.in_de_kom("le_schaap", [Vector2(202, 318)])
	r.doe("schaap", "blij", 1000)
	await r.zeg("dat_kriebelde_al")

## De wol schudt, en het klinkt: lèè.
func _in_de_wol() -> void:
	var d := r.dier("schaap")
	if d == null: return
	if not Hoofd.rust: d.create_tween().tween_method(func(g: float) -> void: d.lijf().rotation = sin(g * 30.0) * 0.06 * (1.0 - g), 0.0, 1.0, 0.7)
	if not Hoofd.rust and not Hoofd.vlug: Geluid.stem("woord/le_schaap", -3.0)
	await r.pauze(0.8)

func _valt_eruit(naam: String, waar: Vector2, id: String) -> void:
	var s := e.leg(naam, SCHAAP + Vector2(8, -14), id)
	if s == null: return
	r.hoor("plop_los", -6.0)
	await e.rolt(s, [waar], 24.0, 0.45)

func _leg_sok(waar: Vector2) -> void:
	if sok != null and is_instance_valid(sok): return
	sok = e.leg("sok#0", waar, "sok")

## Een handje dat heen en weer door de wol gaat.
func _wijs_wrijf() -> void:
	var d := r.dier("schaap")
	if Hoofd.rust or d == null or not r.op_plek(): return
	var k: float = r.wereld.maat()
	var h := r._handje()
	var m: Vector2 = r.wereld.op_scherm(d.vlak().get_center() + Vector2(4, -8)) - Vector2(8, 2) * k
	h.position = m + Vector2(30, 60) * k
	var t := h.create_tween()
	t.tween_property(h, "position", m, 0.45).set_trans(Tween.TRANS_SINE)
	t.tween_method(func(g: float) -> void:
		h.position = m + Vector2(sin(g * TAU * 2.0) * 16.0, 0) * k
		if is_instance_valid(d): d.lijf().rotation = sin(g * 50.0) * 0.04, 0.0, 1.0, 1.5)
	t.tween_property(h, "modulate:a", 0.0, 0.25)
	await t.finished
	if is_instance_valid(d): d.lijf().rotation = 0.0
	if is_instance_valid(h): h.queue_free()

# ------------------------------------------------------------------ 4. Geit eet een brok. Ze ruilt het voor een sok

func _geit_staat(met_brok := true) -> void:
	r.zet("geit", GEIT, 3)
	if met_brok: _in_haar_bek()

var half: Sprite2D
func _in_haar_bek() -> void:
	var d := r.dier("geit")
	if d == null: return
	half = Regie.beeld(Erf.VEL, "brok_ku_geit#0")
	half.show_behind_parent = false
	half.z_index = 1
	half.scale = Vector2(0.7, 0.7)
	half.position = Platen.anker("dieren", "geit/rust", "bek", 3) + Vector2(-8, 4)
	d.add_child(half)

## Ze kauwt, en bij elke kauw klinkt het: k... k...
func _kauw() -> void:
	kauwt = true
	while kauwt and r.op_plek() and not Hoofd.rust:
		r.doe("geit", "kauwt", 700)
		if r._spreekt == "" and not Hoofd.vlug: Geluid.stem("klank/k", -5.0)
		await r.pauze(1.5)

func _geit() -> void:
	r.stap("geit")
	if r.dier("geit") == null:
		r.zet("geit", Vector2(300, 224), 3)                        # door het gat in het hek, kauwend
		_in_haar_bek()
		r.hoor("kraak", -6.0)
		await r.loop("geit", [GEIT], 3)
	_kauw()
	await r.pauze(1.0)
	await r.zeg("geit_dat_is_van_haan")
	await r.zeg(["mmm_geit", "smaakt_naar_ochtend"])
	if sok == null or not is_instance_valid(sok): _leg_sok(SOK)
	await r.breng("sok", "geit", [func() -> void: await _sok_wiebelt(), func() -> void:
		await r.zeg("geit_lust_ook_een_sok")
		await r.wijs_breng("sok", "geit")], 1.6)
	if r.gestopt or r.dier("geit") == null: return
	kauwt = false
	r.eraf("sok")
	var bek: Vector2 = GEIT + Platen.anker("dieren", "geit/rust", "bek", 3)
	r.hoor("plop_los")
	if half != null and is_instance_valid(half): half.queue_free()
	var s := e.zet_brok("ku_geit", bek + Vector2(-6, 6))          # ze laat het brok vallen en pakt de sok
	if sok != null and is_instance_valid(sok):
		sok.reparent(r.dier("geit"))
		sok.position = Platen.anker("dieren", "geit/rust", "bek", 3) + Vector2(-10, 5)
		sok.z_index = 1
	r.doe("geit", "kauwt", 1800)
	r.hoor("hap", -4.0)
	await e.rolt(s, [bek + Vector2(-16, 44)], 10.0, 0.35)
	await e.zing("ku_geit")
	await e.in_de_kom("ku_geit", [Vector2(196, 306)])
	await r.pauze(0.3)

func _sok_wiebelt() -> void:
	r.hoor("wiebel", -8.0)
	kauwt = false                                               # Geit kijkt ernaar, en houdt even op met kauwen
	r.doe("geit", "kijk", 1300)
	if sok == null or not is_instance_valid(sok) or Hoofd.rust: return
	var t := sok.create_tween()
	for h: float in [0.3, -0.25, 0.25, 0.0]: t.tween_property(sok, "rotation", h, 0.15)
	await t.finished
	await r.pauze(0.5)
	_kauw()

# ------------------------------------------------------------------ 5. Krul is klaar met omdraaien. Nu staat hij met zijn rug naar alles toe

func _omgedraaid() -> void:
	r.stap("omgedraaid")
	r.hoor("slijm")
	r.doe("krul", "sip", 500)
	await r.pauze(0.6)
	if r.dier("krul") != null: r.dier("krul").draai(1)
	await r.zeg("zo_waar_zijn_ze")
	for b: String in Erf.LIED:                                  # een voor een zeggen ze het zelf: hier!
		if r.gestopt: return
		await e.zing(b, "", false)
	await r.pauze(0.3)

# ------------------------------------------------------------------ 6. het versje: n · uu

func _versje() -> void:
	r.stap("versje")
	await _zeg_versje()
	await r.bollen(["n", "uu"])
	r.doe("eend", "juich", 900)
	await r.zeg_los("straks", 1.2)
	await r.tot_geplakt(["nuu"], [func() -> void:
		await _zeg_versje()
		await r.hint_klanken(), r.hint_handje, func() -> void:
			await r.zeg("wat_rijmt_op_ku")
			await r.hint_handje()])
	await r.pauze(0.25)
	await r.harm.weg()
	r.harm.hide()
	if r.dier("haan") == null: return
	r.dier("haan").houding = "open"
	await e.vliegen(Erf.LIED, r.dier("haan").voet() + Vector2(12, -34))      # alle vier tegelijk, zijn snavel in
	r.hoor("plop")
	if r.dier("haan") != null: r.dier("haan").houding = ""

func _zeg_versje() -> void: await r.zeg(["ku_en_ke_en_le_en_ku", "haan_ze_zijn_er"])

# ------------------------------------------------------------------ het haakje: LE-KU-KE-KU, en de zon komt op. Scheef

func _kraait() -> void:
	r.stap("kraait")
	r.doe("haan", "snavel", 700)                                # hij slikt
	e.groei("haan", 1.16, 0.5)
	await r.pauze(0.7)
	e.groei("haan", 1.0, 0.3)
	if r.dier("haan") != null: r.dier("haan").houding = "borst"
	r.hoor("blaas", -4.0)
	await r.pauze(0.7)
	if r.dier("haan") != null: r.dier("haan").houding = ""
	await e.kraait(["le_schaap", "ku_koe", "ke_eend", "ku_geit"], 0.46)
	await e.zon("scheef", 1.1)
	for id: String in r.wereld.dieren(): if id != "krul" and r.dier(id) != null: r.dier(id).kijk_naar(Erf.ZON)
	r.doe("schaap", "blij", 1200)
	await r.pauze(2.0)
