# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 3: Overig is op. Woord voor woord naar verhalen/uitgeschreven/tenzij-1.md.
## Om weer iemand te worden heb je een formulier nodig dat je alleen krijgt als je iemand bent. Maar alles wat van niemand is, is een gevonden voorwerp. En jij bent van jezelf.
const KADER := Color("#8B4A3A")
const HOK := [{"hok": "paraplu", "t": "{paraplu|schuilparaplu}"}, {"hok": "handschoen", "t": "{handschoen}"}, {"hok": "overig", "t": "{overig}"}]
var r: Regie
var _soort := ""
var _gezegd := {}

func speel(regie: Regie) -> void:
	r = regie
	await r.begin("loketten", {"staplek": "speler", "dicht": ["straat"]}, _zet_klaar)
	for d: Callable in [_formulier_een, _de_lijst, _het_kaartje, _inname, _bewaard].slice(mini(Hoofd.begin_bij(), 3)): if not r.gestopt: await d.call()
	await r.klaar(4)

func _zet_klaar() -> void:
	var w := r.wereld
	w.toneel().modulate = Color(0.96, 0.82, 0.66)                     # avond: geel van het lamplicht
	w.zet_beeld("luik3", "luik3#open")
	w.zet_beeld("koord", "koord#los")
	w.zet_dier({"id": "reiger", "plaat": "reiger@sok", "staplek": "reiger"})
	var o := Opschrift.hang(w, "bord", str(Regels.regel("paraplu")["tekst"]).replace("{", "").replace("}", "") + " " + Regels.tekst("paraplu"), 0.84, 17.0)
	o.z_index = 1
	Opschrift.hang_in(w, Rect2(207, 217, 29, 24), "8", 24.0, Color("2f6e73")).z_index = w.ding("nummertje")["s"].z_index + 1
	w.zet_beeld("luik4", "luik4#open")                                # de sleutel ligt er nog
	r.zet_ding("sleutel", "sleutel", Vector2(164, 172))
	r.handen.vind = ["sleutel"]
	r.bij_tik = _vind
	r.vul_tas(["formulier"])
	r.figuur.t["naam"] = "niemand"
	r.handen.mag_slepen = false

func _formulier_een() -> void:
	r.stap("formulier1")
	await r.pauze(0.6)
	await r.loop("speler", "loket")
	await r.zeg("wij_komen_voor_formulier_een")
	await r.lees([{"t": "Formulier 1: verzoek om iemand te worden", "kop": true}, {"t": "Dit formulier wordt alleen gegeven aan iemand."}, {"t": "Wie het krijgt, vult het in voor zichzelf.", "klein": true}])
	await r.zeg("bent_u_iemand")
	if r.gestopt: return
	r.handen.los = {"dier:maatje": "puntkomma"}
	while not r.gestopt:
		var wat := await r.leg_op("reiger", ["formulier", "puntkomma"])
		if r.gestopt: return
		if wat == "formulier": break
		r.handen.terug_naar("puntkomma")                              # Puntkomma is iemand; dat zei hij zelf bij de slagboom
		r.hoor("papier")
		r.doe("maatje", "kijk", 900)
		await r.zeg(["ik_ben_het_al", "al_iemand_afgewezen"])
		r.handen.los = {}
	r.handen.los = {}
	r.hoor("papier")
	await r.zeg("nee")
	r.vul_tas([])
	await r.zeg(["mooi_formulier", "gegeven_aan_iemand"])

func _de_lijst() -> void:
	if r.gestopt: return
	r.stap("lijst")
	r.hoor("zwiep")
	r.dan(func() -> void: await r.loop("maatje", Platen.van_plek(r.wereld.plek, Vector2(196, 292))))
	await r.loop("speler", Platen.van_plek(r.wereld.plek, Vector2(150, 306)))
	if r.gestopt: return
	r.bord.toon_zin("Alles wat van {niemand} is, is een gevonden voorwerp. Een gevonden voorwerp wordt bewaard tot het wordt afgehaald.", KADER)
	await r.zeg("dan_deze")
	r._wacht = {"soort": "woord", "wat": "niemand"}
	await r.wacht_op(func() -> bool: return "niemand" in r.bord.open, ["van_wie_bent_u", ["u_bent_van_uzelf", func() -> void: r.handen.wijs_tik(r.bord.woord_vlak("niemand").get_center())]])
	r._wacht = {"soort": "", "wat": ""}
	await r.pauze(2.2)

## Aan alles hangt hier een kaartje; aan jou nog niet.
func _het_kaartje() -> void:
	if r.gestopt: return
	r.stap("kaartje")
	r.bord.weg()
	r.vul_tas(["stempel_afgehaald", "stempel_niemand"])
	r.tas.labels = {"stempel_afgehaald": "AFGEHAALD", "stempel_niemand": "NIEMAND"}
	r.toon_blad([{"t": "Kaartje", "kop": true}, {"t": "Van:", "vul": "van"}])
	while not r.gestopt:
		var wat := await r.leg_op("blad:van", ["stempel_niemand", "stempel_afgehaald"], ["aan_u_nog_niet", "het_stempel_past"])
		if r.gestopt: return
		r.handen.terug_naar(wat)
		if wat == "stempel_niemand": break
		r.blad.stempel("van", "AFGEHAALD")
		await r.pauze(0.5)
		await r.zeg("geen_naam_een_toestand")
		r.blad.stempels = {}
	r.blad.stempel("van", "NIEMAND")
	await r.pauze(1.1)
	if r.gestopt: return
	r.blad_weg()
	r.tas.labels = {}
	r.vul_tas(["kaartje"])
	r.handen.mag_slepen = true
	for d: String in ["reiger", "maatje", "prullenbak"]: r.handen.doelen[d] = r._doel.bind(d)
	await r.leg_op("hand", ["kaartje"], [], func(_id: String, waar: String) -> void:
		await r.zeg({"reiger": "kaartje_reiger", "maatje": "kaartje_puntkomma", "prullenbak": "kaartje_prullenbak"}.get(waar, "kaartje_puntkomma"))
		if r.op_plek(): r.handen.til_op("kaartje"))                    # en dan laat het zelf zien waar het hoort
	for d: String in ["reiger", "maatje", "prullenbak"]: r.handen.doelen.erase(d)
	if r.gestopt: return
	r.handen.mag_slepen = false
	r.doe("reiger", "kijk", 900)
	await r.zeg("dat_is_loket_drie")

## Er is geen vakje om aan te tikken: het wordt aangekruist als jij aan de omschrijving voldoet.
func _inname() -> void:
	if r.gestopt: return
	r.stap("inname")
	r.handen_leeg()
	r.vul_tas(["koekenpan", "hond", "kussen", "bal"])
	r.handen.los = {"dier:maatje": "puntkomma", "plant": "plant", "bel": "bel"}
	r.toon_blad([{"t": "Inname van een gevonden voorwerp", "kop": true}, {"t": "Nummer: 14. Soort (kies er een):"}] + HOK, true)
	r._leg()
	await r.zeg("overig_is_op")
	r.handen.mag_slepen = true
	r.bij_verandering = _dat_is_niet_iemand
	r._wacht = {"soort": "worden", "wat": ""}
	await r.wacht_op(_geworden, ["u_heeft_er_benen_voor", ["ik_ben_hier_toch", func() -> void: r.handen.doe_voor(r.handen._vlak_los("dier:maatje").get_center(), r.handen._kring("hand"), "puntkomma")]])
	r.bij_verandering = Callable()
	r._wacht = {"soort": "", "wat": ""}
	if r.gestopt: return
	r.handen.mag_slepen = false
	r.blad.kruis[_soort] = true
	r.hoor("pen")
	await r.pauze(0.5)
	await r.zeg(["ik_schuil", "paraplu_telt"] if _soort == "paraplu" else ["u_zit_om_een_hand", "handschoen_telt"])
	Staat.gegevens["was"] = _soort
	Staat.bewaar()

## Overig is op. En het grote bord gaat over een heel andere paraplu.
func _vind(wat: String) -> void:
	if wat == "woord:overig" and not _gezegd.has("op"):
		_gezegd["op"] = true
		r.hoor("schuif")
		await r.pauze(0.4)
		if r.gestopt: return
		r.zet_ding("paperclip", "paperclip", Vector2(200, 338))      # Reiger houdt de doos ondersteboven, en er valt een paperclip uit
		r.hoor("tinkel")
		r.handen.vind.append("paperclip")
		await r.zeg("op")
	elif wat == "paperclip" and not _gezegd.has("clip"):             # en dan is overig er weer. Heel even
		_gezegd["clip"] = true
		r.wereld.toon_ding("paperclip", false)
		r.hoor("tinkel")
		await r.zeg("overig_is_er_weer")
		if r.gestopt or not r.blad.visible: return
		r.blad.kruis["overig"] = true
		r.hoor("pen")
		await r.pauze(0.9)
		if r.gestopt: return
		r.blad.kruis["overig"] = false
		r.hoor("pen")
		await r.zeg("u_bent_groter")
	elif wat == "sleutel" and not _gezegd.has("sleutel"):            # nu ben jij Niemand, en Niemand haalt sleutel 13 af; of niet?
		_gezegd["sleutel"] = true
		r.doe("reiger", "kijk", 900)
		await r.zeg(["hier_niemand_daar_een_vlek", "niet_dezelfde"])
	elif wat == "bord" and not _gezegd.has("bord"):
		_gezegd["bord"] = true
		await r.zeg(["paraplu_van_de_hal", "kennen_elkaar_niet"])

func _geworden() -> bool:
	if r.handen.sleept != "": return false
	_soort = "paraplu" if Regels.klopt("schuilparaplu", r.figuur.t) else "handschoen" if Regels.klopt("handschoen", r.figuur.t) else ""
	return _soort != ""

func _dat_is_niet_iemand() -> void:
	var v: String = r.figuur.t["voet"]
	if v == "" or v == "puntkomma" or int(r.figuur.t["benen"]) != 1 or _gezegd.has("iemand"): return
	_gezegd["iemand"] = true
	r.dan(func() -> void:
		if v == "plant": await r.zeg("dat_is_niet_iemand"))

func _bewaard() -> void:
	if r.gestopt: return
	r.stap("bewaard")
	r.handen.los = {}
	r.toon_blad([{"t": "14 - %s - van: NIEMAND" % ("een paraplu" if _soort == "paraplu" else "een handschoen (links)"), "kop": true}])
	r.hoor("plof")
	r.wereld.beef(Vector2(0, 2), 0.25)
	await r.zeg(["u_wordt_bewaard", "bewaard_klinkt_veiliger"])
	if r.gestopt: return
	r.blad_weg()
	r.handen_leeg()
	r.figuur.stand(0)
	r.hoor("roeispaan")
	if not Hoofd.rust:                                               # het karretje rijdt je weg, en het wordt donker
		var f := r.figuur
		var van := f.position
		var t := f.create_tween().set_parallel()
		t.tween_method(func(g: float) -> void: f.position = van.lerp(Vector2(330, 300), g), 0.0, 1.0, 1.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(r.wereld.toneel(), "modulate", Color(0.1, 0.08, 0.14), 1.7)
		await t.finished
