# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 4: Op de plank. Woord voor woord naar verhalen/uitgeschreven/tenzij-1.md.
## Jij bent nummer 14. Een paraplu heeft rechten, en op de achterkant van de plank staat de oudste regel van de stad.
const HOUT := Color("#7A4B2A")
const PLANK := Vector2(150, 240)
var r: Regie
var _plu := true
var _gezegd := false

func speel(regie: Regie) -> void:
	r = regie
	_plu = Staat.gegevens["was"] != "handschoen"
	await r.begin("gevonden", {"maatje": "", "staplek": "speler", "dicht": ["hal"]}, _zet_klaar)
	await r.delen([_donker, _rechten, _sleutel, _schildpad, _achterop, _pen], 4)
	await r.klaar(5)

func _zet_klaar() -> void:
	var w := r.wereld
	w.plek = w.plek.merged({"grapjes": w.plek["grapjes"].filter(func(g: Dictionary) -> bool: return not g["id"] in ["lamp", "paraplu", "luikje", "kaartje"])}, true)      # die doen hier mee in het verhaal
	w.ding("lamp")["g"]["vlak"] = [114, 106, 40, 36]
	r.wereld.toneel().modulate = Color(0.42, 0.38, 0.52)               # donker: de lamp is uit
	r.figuur.houdt_vast = false
	r.figuur.zet("hand", "kaartje")
	r.figuur.houding = "zit"
	r.vul_tas([])
	r.handen.mag_slepen = false
	r.handen.mag_lopen = false
	r.handen.vind = ["tuba", "buste", "wekker", "koffer"]
	r.bij_tik = _vind
	var van := mini(Hoofd.begin_bij(), 4)                            # wie halverwege ophield en terugkomt: wat er al gebeurd was, is er weer
	if van >= 1:                                                     # de lamp is aan, en Puntkomma zit er
		var v := Platen.van_plek(w.plek, Vector2(190, 240))
		var p: Node2D = w.zet_dier({"id": "puntkomma", "plaat": "wezel", "x": v.x, "z": v.y, "kijkt": 3, "houding": "zit"})
		p.z_index = r.figuur.z_index + 2
		w.zet_beeld("lamp", "lamp#aan")
		w.toneel().modulate = Color.WHITE
	if van >= 2: w.zet_beeld("paraplu", "paraplu#open")
	if van >= 3: r.figuur.zet("hand", "sleutel")
	if van >= 4:
		var v := Platen.van_plek(w.plek, Vector2(236, 334))
		w.zet_dier({"id": "schildpad", "plaat": "schildpad", "x": v.x, "z": v.y, "kijkt": 0})

func _donker() -> void:
	r.stap("donker")
	r.hoor("roeispaan", -10.0)
	await r.pauze(1.2)
	if r.gestopt: return
	var v := Platen.van_plek(r.wereld.plek, Vector2(190, 240))
	r.hoor("ritsel")
	var p: Node2D = r.wereld.zet_dier({"id": "puntkomma", "plaat": "wezel", "x": v.x, "z": v.y, "kijkt": 3, "houding": "zit"})
	p.z_index = r.figuur.z_index + 2
	await r.zeg("ik_mag_hier_niet_zitten")
	r.wereld.ding("lamp")["s"].modulate = Color(2.2, 2.3, 1.9)         # in het donker is dit het enige dat je goed ziet
	await r.tik("lamp", ["er_hangt_een_lamp", "luistert_alleen_naar_u"])
	if r.gestopt: return
	r.hoor("klik")
	r.wereld.ding("lamp")["s"].modulate = Color.WHITE
	r.wereld.zet_beeld("lamp", "lamp#aan")
	r.wereld.toneel().modulate = Color.WHITE
	await r.pauze(0.7)

func _rechten() -> void:
	r.stap("rechten")
	await r.lees([{"t": "Rechten van een paraplu", "kop": true}, {"t": "1. Een paraplu wordt niet nat."}, {"t": "2. Een paraplu wordt elke week afgestoft."}, {"t": "3. Een paraplu blijft op zijn plank tot hij wordt {afgehaald}."}] if _plu
		else [{"t": "Rechten van een handschoen", "kop": true}, {"t": "1. Een handschoen wordt niet gewassen."}, {"t": "2. Een handschoen hangt naast zijn andere helft, als die er is."}, {"t": "3. Een handschoen blijft aan zijn haakje tot hij wordt {afgehaald}."}])
	if r.gestopt: return
	r.deeltjes("druppel", Vector2(168, 150), 2, 2.0)
	r.hoor("druppel")
	await r.pauze(0.4)
	r.wereld.zet_beeld("paraplu", "paraplu#half")
	r.hoor("plop")
	await r.pauze(0.15)
	if r.gestopt: return
	r.wereld.zet_beeld("paraplu", "paraplu#open")
	r.deeltjes("druppel", Vector2(168, 176), 4, 10.0)
	await r.zeg("recht_een")

func _sleutel() -> void:
	r.stap("sleutel")
	r.figuur.haal("hand")
	r.handen.los = {"sleutel": "sleutel"}
	r.handen.mag_slepen = true
	await r.leg_op("hand", ["sleutel"], ["nummer_dertien_ligt_naast_u", "geen_regel_tegen"])
	if r.gestopt: return
	r.handen.los = {}
	await r.zeg("u_heeft_hem")
	if r.gestopt: return
	r.handen.doelen["puntkomma"] = r._doel.bind("puntkomma")          # en als je hem aan Puntkomma geeft, om hem naar buiten te dragen?
	r._gelegd = []
	await r.tot(func() -> bool: return not r._gelegd.is_empty() and r._gelegd[1] == "puntkomma", 4.0)
	if r.gestopt: return
	r.handen.doelen.erase("puntkomma")
	if not r._gelegd.is_empty() and r._gelegd[1] == "puntkomma":
		r.figuur.zet("hand", "sleutel")
		await r.zeg("ik_ben_de_eigenaar_niet")
	r.handen.mag_slepen = false

func _schildpad() -> void:
	r.stap("schildpad")
	r.hoor("deur", -6.0)
	var v := Platen.van_plek(r.wereld.plek, Vector2(-30, 336))
	r.wereld.zet_dier({"id": "schildpad", "plaat": "schildpad", "x": v.x, "z": v.y, "kijkt": 0})
	await r.loop("schildpad", Platen.van_plek(r.wereld.plek, Vector2(150, 326)))
	if r.gestopt: return
	await r.zeg("warm_voor_een_paraplu")
	r.hoor("veeg")
	r.deeltjes("stof", r.figuur.vlak().get_center(), 10, 14.0)
	r.hoor("nies")
	r.doe("speler", "schrik", 500)
	await r.pauze(0.7)
	await r.zeg("uit_het_eerste_stadhuis")
	r.dan(func() -> void: await r.loop("schildpad", Platen.van_plek(r.wereld.plek, Vector2(236, 334))))

## Wie rechtop zit ziet alleen de voorkant. Plat kijk je tussen de planken door naar de achterkant.
func _achterop() -> void:
	r.stap("achterop")
	r.figuur.houding = ""
	r.handen.mag_slepen = true
	r._wacht = {"soort": "plat", "wat": ""}
	await r.wacht_op(func() -> bool: return int(r.figuur.t["benen"]) == 0, ["achterop_zei_ze", ["u_zit_rechtop", func() -> void: r.handen.wijs_tik(r.handen._scherm(r.figuur.vlak()).get_center())]])
	if r.gestopt: return
	r.wereld.dier("puntkomma").houding = "slaapt"
	r.handen_leeg()
	r.vul_tas(["kaartje"])
	r.toon_blad([{"t": "Een inwoner is wie post krijgt.", "kop": true, "hok": "", "vul": "een"}, {"t": "Niemand krijgt post.", "kop": true, "vul": "twee"}], true)
	r._leg()
	r.handen.doelen["blad:een"] = r._doel.bind("blad:een")
	var hints := ["begint_met_een_naam", "houd_uw_kaartje_ernaast"]
	r._wacht = {"soort": "leg", "wat": "blad:twee", "mag": ["kaartje"]}
	while not r.gestopt:
		r.handen.doelen["blad:een"] = r._doel.bind("blad:een")
		r.handen.doelen["blad:twee"] = r._doel.bind("blad:twee")
		r._gelegd = []
		await r.wacht_op(func() -> bool: return not r._gelegd.is_empty(), hints)
		if r.gestopt: return
		var waar: String = r._gelegd[1]
		r.handen.terug_naar("kaartje")
		if waar == "blad:twee": break
		if waar == "blad:een": await r.zeg("nog_niet")
	r._wacht = {"soort": "", "wat": ""}
	r.handen.doelen.clear()
	r.blad.stempel("twee", "NIEMAND")
	r.hoor("lichtjes")
	await r.pauze(1.6)

func _pen() -> void:
	if r.gestopt: return
	r.stap("pen")
	r.blad_weg()
	var p: Node2D = r.wereld.dier("puntkomma")
	p.houding = ""
	p.doe("schrik", 600)
	r.hoor("plof")
	await r.zeg(["u_krijgt_post", "geen_post"])
	if r.gestopt: return
	p.houding = "schrijft"
	r.hoor("pen")
	await r.zeg("ik_heb_een_pen")

## Kaartjes om te vinden: er hangt er een aan alles wat hier ligt.
func _vind(wat: String) -> void:
	if wat == "woord:afgehaald":
		if not _gezegd: await r.zeg("eigenaar_ligt_op_plank_drie")
		_gezegd = true
		return
	if r._wacht["soort"] == "lees" or r.blad.visible: return
	match wat:
		"tuba":
			r.hoor("toeter", -3.0)
			r.deeltjes("stof", Vector2(108, 60), 8, 14.0)
			await r.zeg_zelf("puntkomma", "Nummer 3, een tuba, van het orkest; hij ligt hier sinds het orkest.")
		"buste":
			r.hoor("nies", -3.0)
			await r.zeg_zelf("puntkomma", "Nummer 7, een buste zonder neus; nummer 8 is de neus.")
		"wekker": r.hoor("wekker")
		"koffer": r.hoor("klik")
