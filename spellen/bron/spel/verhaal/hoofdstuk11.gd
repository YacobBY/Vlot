# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Verhaal 3, hoofdstukje 1: Jouw naam. Er ligt een krant op de mat, met jouw naam eronder en jouw best verkochte kop erboven. Jij hebt hem niet gemaakt. De stad doet alles nog een keer, voor niets.
## De tekst staat in verhalen/uitgeschreven/bron-3.md. ?vanaf=2 begint bij de post, ?vanaf=3 aan het bureau.
var r: Regie
var k: Redactie2

func speel(regie: Regie) -> void:
	r = regie
	k = Redactie2.new(r)
	var van := r.van()                                           # de delen: 1 de mat, 2 de post, 3 het bureau, 4 de ochtend
	maak_vals()
	if van <= 1:
		r.deel(1)
		await _mat()
	if van <= 2:
		r.deel(2)
		await _post()
	var krant := await r.krant_van(3, "11", _bureau)
	if r.gestopt or krant.is_empty(): return
	r.stap("ochtend")
	await r.ochtend(krant, "verder")
	await r.zeg("ze_vinden_hem_goed")
	await r.klaar()

## De krant uit verhaal 1 die het best verkocht. Maakte het kind er geen (het begon hier), dan is het "Beest in gracht!".
static func beste() -> Dictionary:
	var best := {"kop": "Beest in gracht!", "dag": "donderdag", "tekst": [], "foto": "bult", "naam": "", "uitslag": Stad.lees1(Stad.los("Beest in gracht!"))}
	var hoogst := -1
	for q: Dictionary in Staat.gegevens["kranten"]:
		if not str(q.get("bij", "")) in ["1", "2", "3", "4", "5"] or str(q.get("kop", "")) == "" or int(q["uitslag"].get("verhaal", 1)) != 1 or int(q["uitslag"]["verkocht"]) <= hoogst: continue
		hoogst = int(q["uitslag"]["verkocht"])
		best = q
	return best

## De valse krant wordt een stuk als alle andere: je mag eruit knippen. Hij is tenslotte van jou, staat er.
static func maak_vals() -> void:
	var t: Array = Vel.los()["vals"].duplicate()
	t.remove_at(0)
	t[0] = str(beste()["kop"])
	t[-1] = "Gemaakt door: jij."
	var eigen: Dictionary = Staat.weet("eigen_stukken", {})
	eigen["vals"] = {"soort": "vals", "tab": "vandaag", "hoofdstuk": 11, "kop": "De Bron", "tekst": t}
	Staat.onthoud("eigen_stukken", eigen)

func _mat() -> void:
	r.stap("mat")
	var kr: Sprite2D
	await k.begin(true, func() -> void: r.beeld("lamp", "lamp#uit"))
	if not r.op_plek(): return
	kr = r.spul("krant_mat#dicht", Vector2(56, 316), 40.0)
	r.houding("enzo", "slaapt")
	r.raakvlak("pers", Rect2(24, 150, 66, 120), func() -> void:      # de inktrol is droog, en je vinger wordt toch zwart
		r.hoor("hout", -8.0)
		r.even_bord("Koud. En toch|een zwarte vinger.", Vector2(74, 150), 2.2))
	r.raakvlak("plafond", Rect2(100, 0, 90, 24), _plafond)
	await r.pauze(1.0)
	if not r.op_plek(): return
	r.houding("enzo", "")
	await r.zeg("pers_koud")
	await r.pak("krant", Rect2(20, 290, 72, 34), ["de_bron_gewoon"], kr)
	if not r.op_plek(): return
	r.wissel(kr, "krant_mat#los")
	await r.lees("vals")
	await r.zeg("niet_van_jou")
	if not r.op_plek(): return
	r.stap("raam")
	r.wereld.zet_avond(false)                                     # het wordt licht
	r.beeld("raam", "raam#dag")
	r.hoor("film_ochtend", -14.0)
	await r.pak("raam", Rect2(208, 44, 58, 112), [])
	await _nog_eens()

## Er dwarrelt een beetje stof naar beneden, en een klein groen veertje.
func _plafond() -> void:
	r.hoor("klop", -8.0)
	var v := r.spul("veertje#0", Vector2(146, 20), 200.0)
	for i in 14:
		if not r.op_plek() or not is_instance_valid(v): return
		r.wissel(v, "veertje#%d" % (i % 4))
		v.position += Vector2(sin(i * 0.9) * 7.0, 8.0)
		await r.pauze(0.13)
	if is_instance_valid(v): v.queue_free()
	r.hoor("nies", -6.0)
	r.doe("enzo", "schrik", 500)

## Vandaag doet de stad opnieuw wat ze deed bij jouw oude kop. Voor niets.
func _nog_eens() -> void:
	if r.gestopt: return
	r.stap("nog_eens")
	var t := Tafereel.van(beste(), 1)
	await r.begin(t.plek(), t.gegevens(), func() -> void: t.zet_klaar(r))
	await r.pauze(0.8)
	await r.zeg("ze_doen_het_weer")
	await r.rondkijken("terug", [], 1)

func _post() -> void:
	if r.gestopt: return
	r.stap("post")
	await k.begin(false)
	await r.pauze(0.4)
	for i in 3:                                                   # de brievenbus klappert, drie keer
		if not r.op_plek(): return
		r.hoor("klap", -6.0)
		var p := r.spul(["envelop_hotel#dicht", "spul_briefje", "envelop_krat#dicht"][i], Vector2(34 + i * 26, 318 - i * 4), 40.0)
		await r.pauze(0.25)
		await r.pak("post", Rect2(16 + i * 26, 292 - i * 4, 40, 32), [], p)
		if is_instance_valid(p): p.queue_free()
		await r.lees(["zeehond3", "school3", "meeuw3"][i])

func _bureau() -> Dictionary:
	r.stap("bureau")
	var b := await r.bureau({"dag": "maandag", "stukken": Regie.stukken_tot(11), "foto": "bult", "nu": "krant"})
	if not r.op_bureau(): return {}
	for f: String in ["brug", "zee"]: b.geef_foto(f)
	b.zeg("morgen")
	return await r.druk("11", [[16.0, "schaar"], [16.0, "knip_veeg"], [16.0, "trek_maar"]])
