# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 14 (verhaal 3, 4): Vijf uur. Haan oefent zijn lied, stuk voor stuk, tot het weer van hem is. Woord voor woord in verhalen/uitgeschreven/hup-3.md.
## Wat het kind doet: Koe wakker tikken · op elk brok tikken, tot het klinkt als Haan · het rijm: blauw plakken
const HAAN := Vector2(214, 306)
const KRUL := Vector2(92, 300)
const OEFEN := Vector2(156, 296)         ## hier zet hij een brok voor zich neer
const SLAAPT := {"eend": [Vector2(50, 292), 0], "schaap": [Vector2(232, 262), 3], "geit": [Vector2(40, 345), 0], "haas": [Vector2(232, 344), 3]}      ## niet lager: op een telefoon van 360 bij 640 viel de helft van Geit onder de rand
const KEER := {"ku_koe": 3, "ke_eend": 2, "le_schaap": 2, "ku_geit": 2}      ## zo vaak doet het kind het na; daarna weet het hoe het gaat
const FLUISTERT := {"ku_koe": "haan_ku_fluister", "ke_eend": "haan_ke_fluister", "le_schaap": "haan_le_fluister", "ku_geit": "haan_ku_fluister"}
const HEMEL := [Vector2(38, 46), Vector2(96, 22), Vector2(150, 64), Vector2(238, 34)]
const BAK := Vector2(52, 310)
var r: Regie
var e: Erf
var tik := 0
var klaar := {}                          ## brok -> "_rood" als het weer van Haan is

func speel(regie: Regie) -> void:
	r = regie
	e = Erf.new(r)
	var delen: Array[Callable] = [_koe, _oefen.bind("ku_koe"), _oefen.bind("ke_eend"), _oefen.bind("le_schaap"), _oefen.bind("ku_geit"), _van_mij, _versje, _haak]
	var van := int(Brug.uit_adres("vanaf"))
	Erf.klaar([])
	await r.begin("erf", {"avond": true}, _zet_klaar.bind(van))
	for d in delen.slice(van): if not r.gestopt: await d.call()
	await r.klaar()

func _zet_klaar(van: int) -> void:
	e.zet_klaar()
	r.wereld.zet_tijd({"licht": "nacht"})
	for i in Erf.LIED.size(): if i < van - 1: klaar[Erf.LIED[i]] = "_rood"
	e.zet_kom()
	if van < 6: for b: String in Erf.LIED: _in_kom(b)
	e.stro(SLAAPT["schaap"][0])
	r.zet("haan", HAAN, 3)
	r.zet("krul", KRUL, 0)
	r.kleed("krul", "krul@muts")
	for id: String in SLAAPT: r.zet(id, SLAAPT[id][0], SLAAPT[id][1], "slaapt")
	e.koe_op_de_paal(2, "" if van == 0 else "slaapt")
	for i in HEMEL.size():
		e.leg("ster_bak#%d" % (i % 2), HEMEL[i], "ster%d" % i).z_index = 1
	r.bij_tik = _klein

func _in_kom(b: String) -> void:
	var s := e.zet_brok(b, Erf.IN_KOM[b], klaar.get(b, ""))
	if s != null: s.z_index = 3800 + int(Erf.IN_KOM[b].y - 320.0)

func _klein(id: String) -> void:
	if id in Erf.LIED and r._wacht["wat"] != id and r._spreekt == "":
		await e.zing(id, klaar.get(id, ""), true, id if not klaar.has(id) else id.get_slice("_", 0) + "_haan")
		return
	match id:
		"ster0", "ster1", "ster2", "ster3": _ster_valt(id)
		"koe":                                                  # haar staart zwaait heen en weer als een klok
			if r._wacht["wat"] == "koe" or r._spreekt != "": return
			tik += 1
			r.hoor("tiktak", -2.0)
			if tik % 3 == 0: await r.zeg("boe")
		"geit": _slikt()
		"kom": e.tril_kom()
		"eend": r.hoor("kwak", -12.0)
		"schaap": r.hoor("blaat", -12.0)

## Een ster valt, recht in de drinkbak. Tsss. Er komt een wolkje uit.
func _ster_valt(id: String) -> void:
	var s: Sprite2D = r.spul[id]
	r.eraf(id)
	s.z_index = 3000
	r.hoor("glinster", -6.0)
	if not Hoofd.rust:
		var t := s.create_tween()
		t.tween_property(s, "position", BAK + Vector2((int(id.right(1)) - 1.5) * 10.0, 0), 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await t.finished
	if not is_instance_valid(s): return
	Regie.wissel(s, Erf.VEL, "ster_bak#3")
	r.hoor("sis")
	await r.pauze(0.9)
	if is_instance_valid(s): s.queue_free()

## Ze kauwt door, en slikt. Er zakt iets langs haar hals, en het heeft de vorm van een knijper.
var slikt := false
func _slikt() -> void:
	if slikt or r.dier("geit") == null: return
	slikt = true
	var s := e.leg("slik#0", r.dier("geit").voet())
	s.z_index = r.dier("geit").z_index + 1
	r.hoor("slurp", -6.0)
	for n in 3:
		if is_instance_valid(s): Regie.wissel(s, Erf.VEL, "slik#%d" % n)
		await r.pauze(0.4)
	r.hoor("klik", -8.0)
	if is_instance_valid(s): s.queue_free()
	slikt = false

# ------------------------------------------------------------------ 1. Koe doet het wel

func _koe() -> void:
	r.stap("koe")
	await r.pauze(0.8)
	r.dier("haan").kijk_naar(Vector2(150, 160))
	await r.zeg(["ik_doe_het_wel", "ik_ben_toch_wakker"])
	r.hoor("kraak")
	r.praat_zo["koe"] = "kraait"
	await r.zeg("koe_ku_ke_gaap")
	r.praat_zo.erase("koe")
	_koe_slaapt()
	r.hoor("snurk", -4.0)
	await r.pauze(1.0)
	for i in 3:
		await r.tik("koe", [func() -> void: r.hoor("snurk", -8.0), func() -> void: await r.wijs_tik("koe")], 2.0 if i == 0 else Regie.HINT_S)
		if r.gestopt or r.dier("koe") == null: return
		match i:
			0:                                                   # ze schrikt wakker, en slaapt weer, vlugger dan daarnet
				r.dier("koe").houding = ""
				r.doe("koe", "schrik", 500)
				await r.zeg("koe_ku")
				_koe_slaapt()
				r.hoor("snurk", -6.0)
			1:                                                   # alleen een oor
				r.dier("koe").houding = "slaapt_oor"
				r.hoor("plop", -12.0)
				await r.pauze(0.6)
				_koe_slaapt()
			2: r.hoor("belletje")                                # alleen de bel
		await r.pauze(0.3)
	await r.zeg(["koe_om_vijf_uur", "dat_gaat_niet"])

func _koe_slaapt() -> void: if r.dier("koe") != null: r.dier("koe").houding = "slaapt"

# ------------------------------------------------------------------ 2 en 3. stuk voor stuk: Haan fluistert het voor, het brok zegt het na, en elke keer klinkt het meer als Haan

func _oefen(b: String) -> void:
	r.stap("oefen_" + b)
	if r.dier("haan") == null: return
	r.dier("haan").draai(3)
	var s: Sprite2D = e.brok.get(b)
	await e.rolt(s, [OEFEN], 46.0, 0.5)
	if s != null and is_instance_valid(s): s.z_index = 2600
	if b == "ku_koe": await r.zeg(["kom_heel_zacht", "stuk_voor_stuk"])
	await _voor_en_na(b, 0)
	if b == "ku_koe":                                           # Krul oefent mee: hij haalt adem
		r.doe("krul", "sip", 900)
		r.hoor("blaas", -12.0)
	for i in KEER[b]:
		await r.tik(b, [_voor_en_na.bind(b, i), func() -> void:
			if b == "ku_koe":
				await r.zeg("zeg_het_maar_na")
				await r.zeg("of_tik_er_maar_op")
			await r.wijs_tik(b)], 2.2 if b == "ku_koe" else Regie.HINT_S)
		if r.gestopt: return
		await _voor_en_na(b, i + 1)
	klaar[b] = "_rood"
	r.hoor("glinster", -4.0)
	if r.op_plek(): r.wereld.deeltjes().strooi("ster", OEFEN - Vector2(0, 8), 8, 18.0)
	await r.pauze(0.3)
	match b:
		"ke_eend": await r.zeg("krul_ku")
		"ku_geit": await r.zeg(["die_hap_blijft", "je_hoort_hem_niet", "krul_ke"])
	s = e.brok.get(b)
	await e.rolt(s, [Erf.IN_KOM[b]], 46.0, 0.45)
	if s != null and is_instance_valid(s): s.z_index = 3800 + int(Erf.IN_KOM[b].y - 320.0)
	r.hoor("klonk", -6.0)

## Haan fluistert het, en het brok zegt het terug: eerst met zijn eigen stem, dan steeds hoger en helderder, en op het laatst als Haan.
func _voor_en_na(b: String, keer: int) -> void:
	r.doe("haan", "wijs", 500)
	await r.zeg(FLUISTERT[b])
	var laatst: bool = keer >= KEER[b]
	var kleur := "" if keer == 0 else "_rood" if laatst else "_roze"
	await e.zing(b, kleur, true, b if keer == 0 else b.get_slice("_", 0) + "_haan" if laatst else "%s_%d" % [b, keer])

# ------------------------------------------------------------------ 4. dat ben ik

func _van_mij() -> void:
	r.stap("van_mij")
	r.doe("haan", "kijk", 1200)
	await r.zeg(["dat_zijn_ze", "dat_ben_ik"])
	if r.dier("haan") == null: return
	await e.vliegen(Erf.LIED, r.dier("haan").voet() + Vector2(6, -18), 0.7)      # onder zijn vleugel
	e.groei("haan", 1.08, 0.2)
	r.hoor("vleugels", -6.0)
	await r.pauze(0.4)
	e.groei("haan", 1.0, 0.2)

# ------------------------------------------------------------------ 5. het versje: b · l · auw

func _versje() -> void:
	r.stap("versje")
	await _zeg_versje()
	await r.bollen(["b", "l", "au"])
	await r.zeg_los("geel", 1.2)                                 # in haar slaap
	await r.tot_geplakt(["blau"], [func() -> void:
		await _zeg_versje()
		await r.hint_klanken(), r.hint_handje, func() -> void:
			await r.zeg("wat_rijmt_op_jou")
			await r.hint_handje()])
	await r.pauze(0.3)
	await r.harm.weg()
	r.harm.hide()
	if not r.op_plek(): return
	r.hoor("glinster")
	e.licht("avond")                                             # de zwarte lucht wordt blauw, van de heuvel af naar boven, en de sterren gaan een voor een uit
	e.zet_randje(0)
	for i in HEMEL.size():
		if r.spul.has("ster%d" % i): e.haal("ster%d" % i)
		r.hoor("tinkel", -12.0)
		await r.pauze(0.3)
	await r.pauze(0.6)

func _zeg_versje() -> void: await r.zeg(["je_lied_is_weer_van_jou", "de_lucht_wordt_al_wat"])

# ------------------------------------------------------------------ het haakje: hij begint aan de koe te klimmen

func _haak() -> void:
	r.stap("haak")
	var h := r.dier("haan")
	if h == null: return
	h.kijk_naar(Vector2(150, 160))                              # hij kijkt omhoog naar zijn paal. Daar staat Koe, en ze slaapt
	await r.pauze(1.1)
	h.draai(3)                                                  # hij kijkt naar het kind
	r.doe("haan", "kijk", 1000)
	await r.pauze(1.0)
	await r.spring("haan", Vector2(176, 262), 20.0)
	await r.pauze(0.35)
	if r.dier("haan") == null: return
	r.dier("haan").zet_schaduw(false)
	r.hoor("vleugels", -6.0)
	await r.spring("haan", Vector2(162, 226), 12.0, 0.35)
	r.hoor("kraak")
	e.koe_op_de_paal(3, "slaapt")
	await r.pauze(0.5)
	r.hoor("vleugels", -6.0)
	await r.spring("haan", e.op_koe(), 16.0, 0.4)
	if r.dier("haan") != null: r.dier("haan").draai(0)
	r.hoor("belletje", -6.0)
	await r.pauze(1.2)
