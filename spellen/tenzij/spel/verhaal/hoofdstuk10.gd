# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Verhaal 2 (Artikel 9), hoofdstukje 5: Een goede regel. Woord voor woord naar verhalen/uitgeschreven/tenzij-2.md.
## Het kind maakt zelf de regel die de deur dicht houdt. Er is geen lijst met goede zinnen: wat iedereen doet volgt uit de vakjes, uit het oudste bordje, en uit wat Raaf erin vindt.
const BEGIN := [["wie", "iedereen"], ["wie", "men"], ["wie", "sterk"], ["wat", "draagt"], ["wat", "duwt"], ["wat", "kijkt"], ["waar", "water"], ["waar", "kade"], ["geen", "desalniettemin"]]
const GROEN := Color("#4F7D3A")
var r: Regie
var d: Deur
var b: RegelBouw
var oud := ""                           ## wat er onder het oudste bordje hangt: "", "oud_sluiswachter", "oud_duwen" of "oud_vraagt"
var _keer := 0
var _gezegd := {}

func speel(regie: Regie) -> void:
	r = regie
	d = Deur.new(r)
	await r.begin("sluisdeur", {"staplek": "speler", "maatje": "", "blijf": true, "dicht": ["kade"]}, _zet_klaar)
	for s: Callable in [_bouwen, _bever_ook, _raaf, _goed].slice(mini(_van(), 3)): if not r.gestopt: await s.call()
	if not r.gestopt: await _bordjes_weg()
	if not r.gestopt: await _de_race()
	await r.klaar()

## Het is een lang hoofdstukje. Houdt een kind halverwege op, dan begint het de volgende keer waar het was: bij Bever die gaat timmeren, of bij Raaf.
func _van() -> int: return maxi(Hoofd.begin_bij(), int(Staat.gegevens["kade"]))
func _tot_hier(deel: int) -> void:
	Staat.gegevens["kade"] = deel
	Staat.bewaar()

func _zet_klaar() -> void:
	var van := _van()
	d.deur_klaar("dag" if van < 2 else "avond")
	d.straal(2 if van == 0 else 0)
	d.zet("puntkomma", "wezel@open", Deur.BUITEN["puntkomma"], 0)
	d.zet("bever", "bever@sluis", Deur.BUITEN["bever"], 3)
	r.zet_ding("planken", "k_planken#3", Vector2(214, 330))
	r.figuur.zet_neer(d.px(Deur.BUITEN["jij"]))
	r.figuur.draai(0)
	for id: String in ["schildpad", "reiger", "raaf", "otter"]: d.buiten(id)
	r.vul_tas([])
	r.handen.mag_slepen = false
	r.handen.mag_lopen = false
	r.bij_tik = Callable()
	b = RegelBouw.new()
	r.wereld.hang_op(b)
	b.get_parent().move_child(b, -1)
	b.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.wereld.resized.connect(func() -> void: if r.op_plek(): b.boven = r.tas.position.y)
	b.past_niet.connect(func(_w: String) -> void: if not _gezegd.has("dag"):
		_gezegd["dag"] = true
		await _even("er_komt_een_dag"))
	if van > 0:                                                       # voor proeven en foto's: ?vanaf=2 begint bij Raaf
		b.keus.merge({"wie": "iedereen", "wat": "duwt", "waar": "kade", "tenzij": "sluiswachter" if van > 1 else "", "tot": "deurklaar" if van > 2 else ""}, true)
		oud = "oud_duwen"
		d.zet_oud(RegelBouw.TEKST[oud])
		r.bord.toon_zin(b.zin(), GROEN)
		for id: String in ["schildpad", "reiger", "raaf", "otter", "puntkomma"] + (["bever"] if van == 1 else []):
			d.dier(id).zet_neer(d.px(Deur.TEGEN[id]))
			d._zet_met(id, Deur.DUWT[id], "duwt")
		r.figuur.zet_neer(d.px(Deur.TEGEN["jij"]))

# ------------------------------------------------------------------ het bordje maken en ophangen

## Iemand zegt iets terwijl het kind bouwt: de strookjes gaan even opzij.
func _even(ids: Variant) -> void:
	var was := b.visible
	b.hide()
	await r.zeg(ids)
	if not r.gestopt and was: b.show()

func _hint(id: String, waar := "") -> Callable: return func() -> void:
	if id != "": await _even(id)
	if r.gestopt or not b.visible: return
	var v := b.vlakken()
	var wil := waar
	if b.kan() and waar == "": wil = "hamer"
	for n: String in ["strook:iedereen", "strook:duwt", "strook:kade", "strook:sluiswachter", "strook:deurklaar", "strook:oud_duwen"]: if wil == "" and v.has(n): wil = n
	if b.keus["wat"] == "duwt" and b.keus["waar"] == "" and not b.vast and not v.has("strook:kade"): wil = "rij:waar"
	if b.kan() and not v.has(wil): wil = "hamer"
	if v.has(wil): b.wijst = (v[wil] as Rect2).get_center()

## Het kind legt strookjes in de vakjes, en slaat het bordje vast. Dan geldt het.
func _bouw(l: Array, hints: Array, vast := false) -> void:
	if r.gestopt: return
	r.bord.weg()
	b.boven = r.tas.position.y
	b.leg(l, vast)
	r._wacht = {"soort": "eigen", "wat": "bouw"}
	var klaar := [false]
	var f := func() -> void: klaar[0] = true
	b.hangt.connect(f)
	var was := [str(b.keus) + b.oud]
	await r.wacht_op(func() -> bool:
		if str(b.keus) + b.oud != was[0]:
			was[0] = str(b.keus) + b.oud
			r._stil = 0.0
		return klaar[0], hints)
	b.hangt.disconnect(f)
	r._wacht = {"soort": "", "wat": ""}
	if r.gestopt: return
	b.hide()
	r.doe("speler", "blij", 400)
	for i in 3:
		r.hoor("klop", -2.0)
		await r.pauze(0.16)
	if r.gestopt: return
	if vast:
		oud = b.oud
		d.zet_oud(RegelBouw.TEKST[oud])
		r.hoor("plakken")
		return
	r.bord.toon_zin(b.zin(), GROEN)
	r._leg()
	_keer += 1
	await r.pauze(0.5)

func _eraf() -> void:
	if r.gestopt: return
	b.toon_eraf(r.bord.position.y + r.bord.size.y + 12.0)
	r._wacht = {"soort": "eigen", "wat": "eraf"}
	var klaar := [false]
	var f := func() -> void: klaar[0] = true
	b.eraf.connect(f)
	await r.wacht_op(func() -> bool: return klaar[0], [func() -> void: b.wijst = b._eraf_vak().get_center()])
	b.eraf.disconnect(f)
	r._wacht = {"soort": "", "wat": ""}
	if r.gestopt: return
	b.hide()
	r.hoor("krak")
	r.bord.weg()

# ------------------------------------------------------------------ 1. wie, doet wat, waar

func _bouwen() -> void:
	r.stap("bouwen")
	await r.pauze(0.5)
	await r.zeg("wie_doet_wat_waar_tenzij")
	while not r.gestopt:
		await _bouw(BEGIN, [_hint("leg_er_een_neer"), _hint("wat_moet_iedereen_doen"), _hint("")])
		if r.gestopt: return
		if b.keus["wie"] == "iedereen" and not _gezegd.has("ook"):
			_gezegd["ook"] = true
			await r.zeg("daar_hoor_ik_ook_bij")
		var uit := await _gevolg()
		while uit == "oud" and not r.gestopt:                            # de nieuwe regel klopt, maar de oude hangt er ook nog
			await _oude_regel()
			uit = await _gevolg()
		if r.gestopt or uit == "houdt": return
		await _eraf()
		await _terug()

## Wie doet wat er hangt?
func _wie() -> Array:
	var l := ["schildpad", "reiger", "raaf", "otter", "puntkomma", "jij", "bever"]
	if b.keus["wie"] == "men": l.erase("otter")                         # hij heeft het niet gelezen
	if b.keus["wie"] == "sterk": l = ["bever"]
	if b.keus["tenzij"] != "": l.erase("bever")
	return l

## Mag dit dier bij de deur? Dat zegt het oudste bordje. (Jij en Puntkomma zijn er al; die rolden erheen.)
func _mag(id: String) -> bool:
	if id in ["jij", "puntkomma"]: return true
	match oud:
		"oud_sluiswachter": return id == "bever"
		"oud_duwen": return b.keus["wat"] == "duwt"
		"oud_vraagt": return true
	return id == "bever" and false

## Wat er gebeurt met wat er nu hangt. Geeft "houdt" (de deur blijft dicht), "oud" (ze willen wel, maar het oude bordje houdt ze tegen) of "nee".
func _gevolg() -> String:
	if r.gestopt: return "nee"
	var l := _wie()
	if b.keus["wie"] == "sterk":
		r.doe("schildpad", "kijk", 900)
		await r.zeg(["vroeger_wel", "sterk_geen_formulier"])
	match str(b.keus["wat"]):
		"kijkt": await _kijken(l)
		"draagt": await _dragen(l)
		"duwt": return await _duwen(l)
	return "nee"

## Ze zien de sluis, dus ze draaien zich om; ze moeten kijken, dus ze draaien terug.
func _kijken(l: Array) -> void:
	for i in 9:
		if r.gestopt: return
		for id: String in l:
			if id == "jij": r.figuur.draai(0 if i % 2 else 3)
			elif d.dier(id) != null: d.dier(id).draai([1, 0, 2, 3][(i + l.find(id)) % 4])
		r.hoor("zwiep", -8.0)
		if i % 3 == 2: for id: String in l: r.deeltjes("ster", d._staat(id) - Vector2(0, 52), 2, 10.0)
		await r.pauze(0.22)

func _dragen(l: Array) -> void:
	for id: String in l: if _mag(id) and not id in ["jij", "puntkomma", "bever"]: r.dan(func() -> void: await d.ga(id, Deur.TEGEN[id] + Vector2(0, 8), true))
	await r.pauze(1.2)
	if r.gestopt: return
	for id: String in l:
		var n := d.dier(id)
		if n != null: n.houding = "buigtA" if n.heeft("buigtA") else "hap1"
	r.figuur.houding = "zit" if "jij" in l else ""
	r.hoor("krak", -6.0)
	r.wereld.beef(Vector2(0, 1), 0.8)
	await r.pauze(0.5)
	if "reiger" in l: await r.zeg("zwaar")
	if r.gestopt: return
	if oud in ["oud_vraagt"]:                                           # dan tillen ze hem echt uit zijn hengsels
		var w := Water.new()
		r.wereld.toneel().add_child(w)
		r.hoor("plons")
		await r.pauze(1.8)
		if is_instance_valid(w): w.weg = true
	r.figuur.houding = ""
	for id: String in l: if d.dier(id) != null: d.dier(id).houding = ""
	await r.pauze(0.4)

func _duwen(l: Array) -> String:
	var k := b.keus
	if k["waar"] == "water":                                            # zwemmen is geen stap: ze springen er allemaal in, en duwen de verkeerde kant op
		for id: String in l:
			var n: Node2D = r.figuur if id == "jij" else d.dier(id)
			if n == null: continue
			r.dan(func() -> void:
				await d.schuif(n, Vector2(n.position.x, 250), 0.45, 60.0)
				if is_instance_valid(n): n.visible = false
				r.hoor("plons", -4.0))
			await r.pauze(0.16)
		await r.pauze(0.7)
		for i in 4:
			if r.gestopt: return "nee"
			r.hoor("bonk", -2.0)
			r.wereld.beef(Vector2(2, 3), 0.3)
			d.straal(3)
			r.deeltjes("druppel", Vector2(74, 250), 14, 24.0)
			await r.pauze(0.35)
		r.hoor("krak")
		return "nee"
	if k["waar"] == "":                                                 # bij de lichte stenen, tegen niets; alleen Otter zwemt om
		for id: String in l: if not id in ["otter", "jij", "puntkomma", "bever"]: d.niets(id)
		if "otter" in l:
			var o := d.dier("otter")
			await d.schuif(o, Vector2(40, 252), 0.6, 50.0)
			if r.gestopt: return "nee"
			if is_instance_valid(o): o.visible = false
			r.hoor("plons")
			for i in 3:
				r.hoor("bonk", -3.0)
				r.wereld.beef(Vector2(2, 1), 0.25)
				await r.pauze(0.3)
			await r.zeg("ik_win")
		else: await r.pauze(1.4)
		return "nee"
	if oud == "oud_vraagt" and "otter" in l: await r.zeg("mag_ik")        # hij mag; en iedereen die alleen wil kijken mag ook
	for id: String in l:
		if r.gestopt: return "nee"
		if id in ["jij", "puntkomma"] or _mag(id): r.dan(func() -> void: await d.erheen(id, true))
		else: r.dan(func() -> void:
			if id == "bever": await d.ga("bever", Vector2(234, 344))
			d.niets(id))
		await r.pauze(0.22)
	await r.pauze(1.5)
	if r.gestopt: return "nee"
	if oud == "":
		await r.zeg("de_oude_regel_hangt_er_nog")
		return "oud"
	if oud == "oud_sluiswachter":                                        # Bever staat er gek van te kijken; de rest duwt nog steeds tegen niets
		r.doe("bever", "kijk", 900)
		d.straal(1)
		await r.pauze(1.4)
		return "oud"
	if oud == "oud_vraagt":                                              # Schildpad en Raaf kwamen alleen kijken
		for id: String in ["schildpad", "raaf"]: if d.dier(id) != null:
			d._zet_met(id, Deur.WIE[id], "")
			d.dier(id).doe("kijk", 1500)
		d.straal(1)
		await r.pauze(1.6)
		return "oud"
	if not "otter" in l:                                                  # waar hij had moeten staan, spuit het
		d.straal(1)
		r.deeltjes("druppel", Vector2(66, 268), 10, 12.0)
		await r.pauze(1.5)
		return "nee"
	if l.size() < 5: return "nee"
	d.straal(0)
	r.hoor("druppel")
	r.deeltjes("druppel", Vector2(74, 262), 1, 1.0)
	r.hoor("gelukt", -4.0)
	await r.pauze(1.2)
	return "houdt"

func _terug() -> void:
	if r.gestopt: return
	d.straal(2)
	for id: String in ["schildpad", "reiger", "raaf", "otter", "bever", "puntkomma"]:
		var n := d.dier(id)
		if n == null or not n.visible or n.position.distance_to(Deur.BUITEN[id]) < 3.0 and n.plaat == Deur.WIE[id]: continue
		r.dan(func() -> void: await d.terug(id))
	for id: String in ["schildpad", "reiger", "raaf", "otter", "bever", "puntkomma"]: if d.dier(id) == null or not d.dier(id).visible: d.buiten(id)      # druipend uit het water
	r.figuur.visible = true
	r.dan(func() -> void: await d.terug("jij"))
	await r.pauze(1.3)
	if r.gestopt: return
	r.figuur.draai(0)

# ------------------------------------------------------------------ 2. de oude regel

func _oude_regel() -> void:
	if r.gestopt: return
	r.stap("oude_regel")
	r.bord.weg()                                                     # het bord met jouw regel hangt voor het oudste bordje: op een liggend scherm zag je dat niet meer, en kon je er niet op tikken
	r.handen.vind = ["oudbord"]
	r.wereld.gloei(["oudbord"])
	var raak := [false]
	r.bij_tik = func(w: String) -> void: if w == "oudbord": raak[0] = true
	r._wacht = {"soort": "eigen", "wat": "oudbord"}
	await r.wacht_op(func() -> bool: return raak[0], [func() -> void: if r.op_plek(): r.handen.wijs_tik(r.wereld.ding_vlak("oudbord").get_center())])
	r.bij_tik = Callable()
	r.handen.vind = []
	r._wacht = {"soort": "", "wat": ""}
	if r.gestopt: return
	r.wereld.gloei([])
	r.bord.weg()
	await d.rol(r.figuur, Vector2(150, 300), 0.7, 2.0)                   # zoals vannacht: zonder een stap
	b.oud = ""
	var l := [["oud", "oud_sluiswachter"], ["oud", "oud_duwen"], ["oud", "oud_vraagt"]].filter(func(s: Array) -> bool: return s[1] != oud)
	await _bouw(l, [_hint(""), _hint("", "strook:oud_duwen")], true)
	if r.gestopt: return
	r.bord.toon_zin(b.zin(), GROEN)
	r._leg()
	await r.pauze(0.4)
	for id: String in ["schildpad", "reiger", "raaf", "otter"]: if d.dier(id) != null and d.dier(id).position.y < 330.0: await d.terug(id)

# ------------------------------------------------------------------ 3. Bever duwt ook

func _bever_ook() -> void:
	if r.gestopt: return
	r.stap("bever")
	_tot_hier(1)
	await r.zeg(["ik_duw_ook", "zo_maak_ik_niks"])
	await _bouw([["tenzij", "bever"], ["tenzij", "sluiswachter"]], [_hint(""), _hint("", "strook:sluiswachter")])
	if r.gestopt: return
	await _los(["bever"])
	await d.ga("bever", Vector2(150, 318))
	await _timmert(1)
	if r.gestopt: return
	r.wereld.zet_licht("avond")
	await r.pauze(0.7)
	if r.op_plek(): r.wereld.zet_beeld("lantaarn", "lantaarn#aan")
	r.hoor("klik")

var _lappen := 0
func _timmert(n: int) -> void:
	for i in n:
		if r.gestopt: return
		if d.dier("bever") != null: d.dier("bever").doe("tikt", 700)
		for j in 3:
			r.hoor("klop", -3.0)
			await r.pauze(0.2)
		_lappen = mini(6, _lappen + 1)
		if not r.op_plek(): return
		r.wereld.zet_beeld("lap", "lap#%d" % _lappen)
		r.wereld.toon_ding("planken", _lappen < 5)
		if _lappen < 5: r.wereld.zet_beeld("planken", "k_planken#%d" % maxi(1, 3 - _lappen / 2))
		r.deeltjes("stof", Vector2(74, 190), 4, 12.0)
		await r.pauze(0.25)

# ------------------------------------------------------------------ 4. Raaf

## Ze laten los: niemand duwt meer. Of maar een paar.
func _los(wie: Array = ["raaf", "otter", "schildpad", "reiger", "puntkomma"]) -> void:
	for id: String in wie:
		if r.gestopt or d.dier(id) == null: return
		var n := d._zet_met(id, Deur.WIE[id] if id != "raaf" else "raaf", "")
		r.dan(func() -> void: await d.schuif(n, n.position + Vector2(0, 12), 0.3, 8.0))
		await r.pauze(0.12)
	if wie.size() > 2:
		d.straal(2)
		r.hoor("plons", -4.0)

func _weer(wie: Array = ["raaf", "otter", "schildpad", "reiger", "puntkomma"]) -> void:
	for id: String in wie:
		if r.gestopt or d.dier(id) == null: return
		var n := d._zet_met(id, Deur.DUWT[id], "duwt")
		n.zet_neer(d.px(Deur.TEGEN[id]))
		r.hoor("bonk", -8.0)
		await r.pauze(0.1)
	d.straal(0)

## Hij doet precies wat er staat. Bij elk gat plakt het kind een woord.
func _raaf() -> void:
	if r.gestopt: return
	r.stap("raaf")
	_tot_hier(2)
	await r.pauze(0.8)
	var hint := [_hint("wat_staat_er_te_weinig"), _hint("")]
	while not r.gestopt:
		var k := b.keus
		if k["tot"] == "":                                                # gat 1: hoe lang
			r.stap("hoe_lang")
			await _los(["raaf"])
			r.wijs("raaf")
			await r.zeg("staat_er_hoe_lang")
			await r.zeg("o_mag_dat")
			await _los()
			await _bouw([["tot", "heel"], ["tot", "klaar"], ["tot", "deurklaar"], ["tot", "morgen"]], hint)
			await _weer()
			await _timmert(1)
		elif k["tenzij"] == "bever":                                     # gat 2: de naam
			r.stap("naam")
			await _los(["raaf"])
			await r.zeg("ik_heet_vanaf_nu_bever")
			await _los(["otter"])
			await r.zeg("ik_ben_ook_bever")
			await _los(["schildpad"])
			await r.zeg("bijna_een_bever")
			d.straal(2)
			await r.zeg("een_nee")
			k["tenzij"] = ""
			await _bouw([["tenzij", "sluiswachter"]], hint)
			await r.zeg("hm")
			await _weer(["raaf", "otter", "schildpad"])
		elif k["tot"] == "morgen":
			r.stap("morgen")
			await _los(["raaf"])
			r.doe("raaf", "kijk", 900)
			await r.zeg("wanneer_begint_morgen")
			for i in 4:
				r.hoor("klok" if ResourceLoader.exists("res://geluid/klok.ogg") else "bel", -4.0)
				await r.pauze(0.35)
			await _los()
			k["tot"] = ""
			await _bouw([["tot", "heel"], ["tot", "klaar"], ["tot", "deurklaar"]], hint)
			await _weer()
		elif k["tot"] == "heel":                                         # gat 3: heel
			r.stap("heel")
			await _los(["raaf"])
			if r.gestopt: return
			await d.ga("raaf", Vector2(96, 314))
			r.hoor("klop")
			if r.op_plek(): r.wereld.zet_beeld("plank", "plank#staat" if Platen.heeft_ding("sluisdeur", "plank#staat") else "plank")
			if r.op_plek(): r.wereld.toon_ding("lap", false)
			await r.zeg("zie_jij_een_scheur")
			await _los(["otter", "schildpad", "reiger", "puntkomma"])
			r.hoor("bubbel")                                             # achter de plank gorgelt het
			await r.pauze(0.9)
			if r.gestopt: return
			r.wereld.zet_beeld("plank", "")
			r.wereld.toon_ding("lap", _lappen > 0)
			k["tot"] = ""
			await _bouw([["tot", "klaar"], ["tot", "deurklaar"]], hint)
			await _weer()
		elif k["tot"] == "klaar":                                        # gat 4: het
			r.stap("het")
			r.hoor("klop")
			r.doe("bever", "tikt", 600)
			await r.pauze(0.5)
			await _los(["raaf"])
			await r.zeg(["is_die_spijker_klaar", "die_is_klaar", "wat_is_het"])
			await _los(["otter", "schildpad", "reiger", "puntkomma"])
			k["tot"] = ""
			await _bouw([["tot", "deurklaar"]], hint)
			await _weer()
		else: break
	if r.gestopt: return
	r.stap("nacht")                                                      # geen gat meer: Raaf loopt er de hele nacht omheen
	for i in 3:
		if r.gestopt: return
		r.dier_kijkt("raaf", 3 if i % 2 else 0)
		r.doe("raaf", "kijk", 700)
		await _timmert(1)
	r.hoor("klop", -8.0)
	r.bord.plak()
	await r.pauze(0.8)

# ------------------------------------------------------------------ 5. Goed.

func _goed() -> void:
	if r.gestopt: return
	r.stap("goed")
	Staat.gegevens["kaderegel"] = b.zin()
	_tot_hier(0)
	r.hoor("haan_kraait", -12.0)
	r.wereld.zet_beeld("lantaarn", "lantaarn#uit")
	r.wereld.zet_licht("dag")
	while _lappen < 5 and not r.gestopt: await _timmert(1)
	await r.pauze(0.6)
	if r.gestopt: return
	r.bord.toon_zin(b.zin(), GROEN)
	r._leg()
	var br := Briefje.new()
	br.position = Vector2(200, 128)
	r.wereld.toneel().add_child(br)
	r.hoor("papier")
	await r.lees_bord()
	r.doe("raaf", "lachje", 900)
	await r.zeg("klopt_en_goed")
	await r.pauze(1.3)                                                   # het blijft lang stil in de emmer
	await r.zeg("nog_geen_regel_voor")
	if r.gestopt: return
	br.draai()
	await _timmert(1)
	d.straal(0)
	await r.zeg(["een_klaar", "wat_is_klaar", "de_deur_is_klaar"])
	if r.gestopt: return
	await _los(["otter", "schildpad", "raaf", "puntkomma"])
	d.straal(0)
	r.doe("otter", "blij", 900)
	r.hoor("gelukt")
	await r.pauze(0.9)
	await d.ga("bever", Vector2(170, 306))                               # ze bijt het los, met twee tanden precies in de oude putjes
	if r.gestopt: return
	r.dier_kijkt("bever", 1)
	r.hoor("krak")
	r.wereld.zet_beeld("oudbord", "oudbord#weg")
	d.oud.hide()
	await r.pauze(1.2)

## Het briefje van Raaf, geprikt met een veer: Goed. En achterop, kleiner: Voorlopig.
class Briefje extends Node2D:
	var _b := "voor"
	var _s := Sprite2D.new()
	func _init() -> void:
		z_index = 60
		_s.centered = false
		_s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(_s)
		_zet("voor")
	func _zet(w: String) -> void:
		_b = w
		var q := Platen.plaat("spul", "k_briefje_veer#" + w)
		_s.texture = q.tex
		_s.offset = q.schuif
		_s.show_behind_parent = true
		queue_redraw()
	func draai() -> void:
		for w: String in ["wieg", "draai", "achter"]:
			if not is_inside_tree(): return
			_zet(w)
			await get_tree().create_timer(0.16).timeout
	func _draw() -> void: if _b in ["voor", "wieg", "achter"]:
		var t := "Goed." if _b != "achter" else "Voorlopig."
		draw_string(Stijl.LEES_VET, Vector2(-20, 27), t, HORIZONTAL_ALIGNMENT_CENTER, 40, 12 if _b != "achter" else 7, Stijl.INKT)

## De deur is even weg: het water komt tot je knieën.
class Water extends Node2D:
	var weg := false
	var _h := 0.0
	var _t := 0.0
	func _init() -> void: z_index = 3900
	func _process(dt: float) -> void:
		_t += dt
		_h = move_toward(_h, 0.0 if weg else 46.0, dt * 70.0)
		if weg and _h <= 0.0: queue_free()
		queue_redraw()
	func _draw() -> void:
		draw_rect(Rect2(0, 360.0 - _h, 270, _h + 10.0), Color("3f7f93", 0.72))
		for i in 9: draw_rect(Rect2(fmod(i * 33.0 + _t * 14.0, 280.0) - 10.0, 360.0 - _h + (i % 3) * 7.0, 16, 2), Color("bfe3e4", 0.8))

# ------------------------------------------------------------------ 6. de andere bordjes

func _bordjes_weg() -> void:
	r.stap("bordjes")
	var k := Kade.new(r)
	d.hoeden.clear()
	await r.begin("sluiskade", {"staplek": "speler", "dicht": ["straat"], "blijf": true}, func() -> void:
		k.klaarzetten(3)
		r.wereld.toon_ding("bord4", false)
		for n: Node in r.wereld.toneel().get_children(): if n is Kade.Krabbels: n.queue_free()
		r.vul_tas([])
		k.wat_hangt(3)
		r.handen.mag_slepen = false
		r.handen.mag_lopen = false
		r.figuur.zet_neer(k.px(Vector2(150, 320)))
		r.figuur.draai(3)
		r.figuur.zet("hand", "emmer")
		r.wereld.dier("maatje").zet_neer(k.px(Vector2(116, 326)))
		k.emmer("maatje", true, "k_emmertje#boven", Vector2(0, 2))
		k.zet("schildpad", "schildpad", Vector2(60, 340), 0)
		k.emmer("schildpad", true, "k_emmer#boven", Deur.EMMER["schildpad"])
		k.zet("reiger", "reiger@sok", Vector2(190, 312), 0)
		k.emmer("reiger", true, "k_emmer#boven", Deur.EMMER["reiger"])
		k.zet("raaf", "raaf@emmer", Vector2(228, 332), 3)
		k.zet("bever", "bever@sluis", Vector2(64, 268), 0))
	if r.gestopt: return
	await r.pauze(0.5)
	for q: Array in [[0, Vector2(206, 300)], [1, Vector2(108, 300)], [2, Vector2(40, 300)]]:
		await k.ga("bever", q[1], true)                                   # achteruit, want dat hangt er nog
		if r.gestopt: return
		r.hoor("krak")
		k.haal_bord(q[0])
		r.tas.hangt.pop_front()
		r.tas.queue_redraw()
		match q[0]:
			0:                                                          # iedereen draait zich om, en loopt weer vooruit
				for id: String in ["schildpad", "raaf", "maatje"]: if r.wereld.dier(id) != null: r.wereld.dier(id).draai(3 - r.wereld.dier(id).kijkt if r.wereld.dier(id).kijkt in [0, 3] else 0)
				r.figuur.draai(0)
				r.hoor("zwiep")
			1:                                                          # Reiger ziet de sluis, en blijft gewoon kijken
				k.emmer("reiger", false)
				k.dier("reiger").draai(1)
			2:                                                          # de emmers vallen
				r.hoor("rommel")
				r.wereld.beef(Vector2(1, 1), 0.3)
				k.emmer("schildpad", false)
				k.emmer("maatje", false)
				k.zet("raaf", "raaf", Vector2(228, 332), 3)
				r.figuur.haal("hand")
				for i in 3: r.zet_ding("val%d" % i, "emmer", Vector2(92 + i * 52, 346 - (i % 2) * 6))
		await r.pauze(0.7)
	r.handen.vind = ["val2"]
	r.bij_tik = func(w: String) -> void: if w in ["reiger", "val2"] and not _gezegd.has("emmer"):      # de emmer van Reiger
		_gezegd["emmer"] = true
		r.wereld.toon_ding("val2", false)
		await r.zeg("die_hoeft_niet_meer")
		k.emmer("reiger", true, "k_emmer#boven", Deur.EMMER["reiger"])
	await k.ga("bever", Vector2(66, 292))                                # en dan terug naar haar deur. Vooruit. Bij de lichte stenen houdt ze niet in
	await k.ga("bever", Vector2(80, 262))
	await k.schuif(k.dier("bever"), Vector2(88, 244), 0.5)
	if r.gestopt: return
	k.dier("bever").draai(1)
	await r.zeg("elf_stappen")

## Het haakje: een aanplakbiljet, ondersteboven.
func _de_race() -> void:
	if r.gestopt: return
	r.stap("race")
	var k := Kade.new(r)
	k.zet("otter", "otter", Vector2(310, 340), 3, "glijdt")
	r.hoor("zwiep")
	await k.schuif(k.dier("otter"), Vector2(40, 336), 0.9)
	if r.gestopt: return
	r.zet_ding("biljet", "k_biljet#klein", Vector2(24, 186))
	var s: Sprite2D = r.wereld.ding("biljet")["s"]
	s.flip_v = true
	r.hoor("plakken")
	r.dan(func() -> void:
		await k.schuif(k.dier("otter"), Vector2(-50, 340), 0.5)
		k.weg("otter"))
	await r.tik("biljet")
	if r.gestopt: return
	r.hoor("zwiep")
	s.flip_v = false
	await r.lees([{"t": "De Grote Race", "kop": true}, {"t": "Twee dorpen, een rivier, driehonderd regels."}, {"t": "Inschrijven aan het loket. Alles wat drijft mag meedoen."}])
	if r.gestopt: return
	r.wereld.speel_grapje("badkuip")
	r.wijs("badkuip")
	await r.pauze(1.6)

func vlakken() -> Dictionary: return b.vlakken() if b != null and is_instance_valid(b) else {}

## Het nagedane kind probeert eerst van alles wat niet werkt.
const DOET := [["iedereen", "kijkt"], ["men", "draagt"], ["sterk", "duwt", "kade"], ["iedereen", "duwt"], ["iedereen", "duwt", "water"], ["men", "duwt", "kade"]]
var _oude := 0
func kind() -> Array:
	match str(r._wacht["wat"]):
		"eraf": return [["tik", "eraf"]]
		"oudbord": return [["tik", "ding:oudbord"]]
		"bouw":
			var v := b.vlakken()
			if b.vast:
				var w: String = {"": "oud_sluiswachter", "oud_sluiswachter": "oud_vraagt", "oud_vraagt": "oud_duwen", "oud_duwen": "oud_sluiswachter"}[oud]
				return [["tik", "strook:" + w]] if v.has("strook:" + w) else [["tik", "hamer"]]
			var wil: Array = DOET[_keer] if _keer < DOET.size() else ["iedereen", "duwt", "kade"]
			for n: String in wil:
				var vak: String = "wie" if n in ["iedereen", "men", "sterk"] else "waar" if n in ["water", "kade"] else "wat"
				if b.keus[vak] != n and b._heeft(vak): return [["tik", "strook:" + n]] if v.has("strook:" + n) else [["tik", "rij:" + vak]]
			for n: String in ["bever", "morgen", "heel", "klaar", "sluiswachter", "deurklaar"]: if v.has("strook:" + n) and str(b.keus["tenzij" if n in ["bever", "sluiswachter"] else "tot"]) == "": return [["tik", "strook:" + n]]
			return [["tik", "hamer"]]
	return []
