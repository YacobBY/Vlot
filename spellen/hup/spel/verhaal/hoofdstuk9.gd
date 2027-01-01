# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 9 (verhaal 2, 4): Mier. Ze zit al drie dagen in het huisje van Krul, want ze denkt dat hij een bus is. Woord voor woord in verhalen/uitgeschreven/hup-2.md.
## Wat het kind doet: haar kaartje knippen · zee plakken · de zware koffer slepen, en wat eruit rolt terug tikken · het rijm: bus plakken
const KAARTJE := Vector2(158, 232)
const GANG := Vector2(24, 190)           ## door dit gat komt er van alles de gang uit
const RAAM := Vector2(211, 84)
const SPULLEN := {"emmertje": Vector2(88, 318), "schepje": Vector2(160, 336), "zwemband": Vector2(212, 306)}      ## zo ver rolden ze
var r: Regie
var kaart: Sprite2D
var los := {}
var vinger := 0
var koffer_van := Vector2.ZERO

func speel(regie: Regie) -> void:
	r = regie
	r.hol = true
	var delen: Array[Callable] = [_drie_dagen, _kaartje, _slak, _zee, _koffer, _versje, _halte]
	var van := int(Brug.uit_adres("vanaf"))
	_vlakken()
	await r.begin("mierkamer", {}, _zet_klaar.bind(van))
	for d in delen.slice(van): if not r.gestopt: await d.call()
	r.hol = false
	await r.klaar()

func _vlakken() -> void:
	var p := Platen.plek("mierkamer")
	if p.get("hup", false): return
	p["hup"] = true
	p["grapjes"].append({"id": "kaartje", "vlak": [KAARTJE.x - 4, KAARTJE.y - 22, 44, 36], "doet": [{"wacht": 60}]})
	for s: String in SPULLEN: p["grapjes"].append({"id": s, "vlak": [SPULLEN[s].x - 22, SPULLEN[s].y - 24, 44, 34], "doet": [{"wacht": 60}]})
	for g: Dictionary in p["grapjes"]: if g["id"] in ["koffer", "stokmaan"]: g["doet"] = [{"schud": 1}]

func _zet_klaar(van: int) -> void:
	r.vak = Rect2(0, 92, 270, 96)
	r.wereld.toon_ding("raampje", van > 5)
	r.wereld.toon_ding("lampje", van <= 5)
	if van <= 5: r.wereld.zet_beeld("lampje", "lampje#1")
	r.wereld.zet_dier({"id": "mier", "plaat": "mier@zit" if van < 5 else "mier", "staplek": "mier" if van < 5 else "links"})
	Geluid.sfeer("binnen")
	r.bij_tik = _klein

func _klein(id: String) -> void:
	match id:
		"mier": _niet_doen()
		"streepjes": if r._spreekt == "" and r._wacht["soort"] != "": r.zeg("die_is_nog_niet_om")
		"stokmaan":                                             # de achterkant is een zon
			r.wereld.zet_beeld("stokmaan", "stokmaan#3")
			r.hoor("papier", -4.0)
			if r._spreekt == "" and r._wacht["soort"] != "": await r.zeg("voor_mooi_weer")
			else: await r.pauze(1.0)
			if r.op_plek(): r.wereld.zet_beeld("stokmaan", "stokmaan#0")
		"lampje": r.hoor("klik", -6.0)

## Ze kijkt omhoog naar je vinger. «Niet doen.» De tweede keer: «Ik zei iets.»
func _niet_doen() -> void:
	r.doe("mier", "schrik", 500)
	if r._spreekt != "" or r._wacht["soort"] in ["", "tik"]: return
	vinger += 1
	if vinger == 1: await r.zeg("niet_doen")
	elif vinger == 2: await r.zeg("ik_zei_iets")
	else: r.hoor("rek", -4.0)

# ------------------------------------------------------------------ 1. al drie dagen

func _drie_dagen() -> void:
	r.stap("dagen")
	await r.pauze(0.9)
	var d := r.dier("mier")
	if d != null: d.houding = "wijs"
	r.wereld.speel_grapje("streepjes")
	for i in 3:                                               # een. twee. drie.
		Geluid.toon("noot_1", i * 2, -4.0)
		await r.pauze(0.4)
	await r.zeg("al_drie_dagen")
	if d != null and is_instance_valid(d): d.houding = "boos"
	await r.zeg("waarom_zo_langzaam")
	if d != null and is_instance_valid(d): d.houding = ""
	await r.pauze(1.3)                                        # het is stil
	await r.zeg("bus_vraag")

# ------------------------------------------------------------------ 2. knip, knip, knip

func _kaartje() -> void:
	r.stap("kaartje")
	if not r.op_plek(): return
	kaart = Regie.beeld("hup_spul2", "kaartje#0")
	kaart.position = KAARTJE
	kaart.z_index = 2500
	r.wereld.toneel().add_child(kaart)
	r.hoor("papier")
	await r.zeg("ik_heb_een_kaartje")
	for i in 5:                                               # elke tik een gaatje. Na vijf is er meer gat dan blad
		await r.tik("kaartje", [_zwaait, func() -> void:
			await r.zeg("kijk_dan_hier")
			await r.wijs_tik("kaartje")], 2.5 if i == 0 else Regie.HINT_S)
		r.hoor("knip", 1.0)
		if not is_instance_valid(kaart): return
		Regie.wissel(kaart, "hup_spul2", "kaartje#%d" % (i + 1))
		if r.op_plek(): r.wereld.deeltjes().strooi("blad", KAARTJE + Vector2(18, -4), 2, 6.0)
		if not Hoofd.rust: kaart.create_tween().tween_property(kaart, "rotation", 0.0, 0.2).from(0.16)
		await r.pauze(0.25)
	await r.zeg("nu_is_het_op")
	if is_instance_valid(kaart): kaart.queue_free()
	r.hoor("papier", -4.0)

func _zwaait() -> void:
	r.hoor("papier", -6.0)
	if not is_instance_valid(kaart) or Hoofd.rust: return
	var t := kaart.create_tween()
	for h: float in [0.2, -0.15, 0.2, 0.0]: t.tween_property(kaart, "rotation", h, 0.13)
	await t.finished

# ------------------------------------------------------------------ 3. een slak?

func _slak() -> void:
	r.stap("slak")
	await r.zeg(["ik_ben_een_slak", "een_slak"])
	r.doe("mier", "kijk", 1400)                                # ze kijkt om zich heen, en klopt op de ronde wand
	await r.pauze(0.7)
	for i in 2:
		r.hoor("klop_huisje", -3.0)
		await r.pauze(0.3)
	await r.pauze(0.6)
	await r.zeg("daarom_zo_rond")

# ------------------------------------------------------------------ 4. z · ee

func _zee() -> void:
	r.stap("zee")
	await r.zeg("maar_ik_moet_naar")
	await r.bollen(["z", "ee"], "mier")
	r.wil_van = "mier"
	await r.tot_geplakt(["zee"], [r.hint_klanken, func() -> void:
		r.doe("mier", "schrik", 500)                              # ze duwt er zelf tegen. Hij is groter dan zij
		await r.zeg("help_eens_even")
		await r.hint_handje()], func(w: String) -> bool:
			if w != "eez": return false
			await r.zeg("eez_daar_wil_ik_niet_heen")
			return true)
	await r.harm.weg()
	r.harm.hide()
	if not r.op_plek(): return
	r.hoor("golf", 2.0)                                       # het hele huisje ruist, zoals een schelp tegen je oor
	r.wereld.deeltjes().strooi("glans", Vector2(135, 90), 16, 80.0)
	r.doe("mier", "blij", 1600)
	await r.pauze(1.4)
	await r.zeg(["we_zijn_er_bijna", "dat_hoor_je_altijd"])

# ------------------------------------------------------------------ 5. draag mijn koffer

func _koffer() -> void:
	r.stap("koffer")
	if not r.op_plek(): return
	r.wereld.toon_ding("stokmaan", false)                      # ze zwaait met de maan op zijn stok
	r.kleed("mier", "mier@maan", "")
	r.doe("mier", "zwaai", 2600)
	r.hoor("zwiep", -6.0)
	await r.zeg(["ik_zwaai_al_de_hele_dag", "met_alles"])
	if not r.op_plek(): return
	r.wereld.toon_ding("stokmaan", true)
	r.wereld.haal_weg("mier")                                  # en springt van de koffer
	r.wereld.zet_dier({"id": "mier", "plaat": "mier", "staplek": "links"})
	r.hoor("boing", -6.0)
	r.doe("mier", "wijst", 1400)
	await r.zeg("draag_mijn_koffer")
	var k: Dictionary = r.wereld.ding("koffer")
	if k.is_empty(): return
	var s: Sprite2D = k["s"]
	koffer_van = s.position
	await r.sleep("koffer", 56.0, func(g: float) -> void:
		if is_instance_valid(s): s.position = (koffer_van + Vector2(26, 12) * g).round(), [func() -> void:
			r.hoor("schuif", -4.0)
			r.doe("mier", "stampt", 900)
			await r.pauze(0.5), func() -> void:
				await r.zeg("koffer_loopt_niet_vanzelf")
				await r.wijs_tik("koffer")], 3.0)
	if not r.op_plek(): return
	r.wereld.zet_beeld("koffer", "koffer#1")                   # hij springt open
	if is_instance_valid(s): s.position = koffer_van + Vector2(26, 12)
	r.hoor("klik", 3.0)
	for n: String in SPULLEN: _rolt(n)
	await r.pauze(0.7)
	await r.zeg("voorzichtig_met_mijn_emmer")
	for i in 3:
		var w := await r.tik_een(los.keys(), [func() -> void: r.doe("mier", "stampt", 900), func() -> void: await r.wijs_tik(los.keys()[0])])
		if r.gestopt or not los.has(w): return
		await _terug(w)
	if not r.op_plek(): return
	r.wereld.zet_beeld("koffer", "koffer#0")
	r.hoor("kist", 1.0)
	await r.pauze(0.5)

## Een emmer, een schep en een zwemband, alle drie zo groot als een zandkorrel. Hier zijn ze groot.
func _rolt(n: String) -> void:
	var s := Regie.beeld("hup_spul2", n + ("#0" if n == "zwemband" else ""))
	s.z_index = 2400
	r.wereld.toneel().add_child(s)
	los[n] = s
	var van := koffer_van + Vector2(26, 2)
	s.position = SPULLEN[n]
	if Hoofd.rust: return
	s.create_tween().tween_method(func(g: float) -> void:
		s.position = (van.lerp(SPULLEN[n], g) - Vector2(0, absf(sin(g * PI * 2.0)) * 14.0 * (1.0 - g))).round()
		s.rotation = (1.0 - g) * 5.0, 0.0, 1.0, 0.7)

func _terug(n: String) -> void:
	var s: Sprite2D = los[n]
	los.erase(n)
	if not is_instance_valid(s): return
	match n:
		"emmertje": r.hoor("klonk", -4.0)
		"schepje": r.hoor("tinkel", -2.0)
		"zwemband":
			Regie.wissel(s, "hup_spul2", "zwemband#1")
			r.hoor("piep")
	if not Hoofd.rust:
		var t := s.create_tween()
		var van := s.position
		t.tween_method(func(g: float) -> void:
			s.position = van.lerp(koffer_van + Vector2(26, 0), g) - Vector2(0, sin(g * PI) * 34.0)
			s.scale = Vector2.ONE * (1.0 - g * 0.6), 0.0, 1.0, 0.42)
		await t.finished
	if is_instance_valid(s): s.queue_free()
	r.hoor("plof", -8.0)

# ------------------------------------------------------------------ 6. het versje: b · u · s

func _versje() -> void:
	r.stap("versje")
	r.hoor("rek", 2.0)                                        # Krul denkt na: het huisje kraakt
	if r.op_plek(): r.wereld.beef(Vector2(1, 1), 0.5)
	await r.pauze(0.8)
	await _zeg_versje()
	r.hoor("schuif", -6.0)
	await r.bollen(["b", "u", "s"], "krul", func() -> Vector2: return r.op_laag(GANG))
	await r.zeg("fiets")
	r.wil_van = "mier"
	await r.tot_geplakt(["bus"], [func() -> void:
		await _zeg_versje()
		await r.hint_klanken(), r.hint_handje, func() -> void:
			await r.zeg("wat_rijmt_op_dus")
			await r.hint_handje()])
	if not r.op_plek(): return
	await r.wordt("bus", RAAM)
	r.harm.hide()
	r.hoor("poef")
	r.wereld.toon_ding("lampje", false)                        # het lampje is nu een raampje, rond, met een gordijntje
	r.wereld.toon_ding("raampje", true)
	r.wereld.zet_beeld("raampje", "raampje#1")
	r.wereld.deeltjes().strooi("ster", RAAM, 12, 18.0)
	r.wereld.haal_weg("mier")
	r.wereld.zet_dier({"id": "mier", "plaat": "mier@reis", "staplek": "bij_raam"})
	r.doe("mier", "hoed", 2600)                                # ze houdt met twee handen haar hoed vast. Er gebeurt niets
	await r.pauze(1.6)
	await r.zeg("rijden_maar")
	await r.pauze(1.0)

func _zeg_versje() -> void: await r.zeg(["jij_wilt_naar_zee", "stap_maar_in"])

# ------------------------------------------------------------------ het haakje: iemand staat te wachten

func _halte() -> void:
	if r.gestopt: return
	r.hol = false
	await r.begin("beekweg", {"avond": true}, func() -> void:
		for d: String in ["plas", "spoor", "damp"]: r.wereld.toon_ding(d, false)
		r.zet("krul", Vector2(66, 297), 0)
		r.kleed("krul", "krul@bus")
		var s := Regie.beeld("hup_bus", "halte1#0")
		s.position = Vector2(112, 276)
		s.z_index = r.wereld.laag(s.position)
		r.wereld.toneel().add_child(s)
		r.zet("muis", Vector2(146, 290), 3)
		Geluid.sfeer("nacht"))
	r.stap("halte")
	r.bij_tik = func(id: String) -> void: if id == "muis": r.hoor("muis")
	await r.pauze(1.2)
	r.doe("muis", "wijs", 1800)                                # hij steekt zijn poot uit
	r.hoor("muis", -2.0)
	await r.pauze(1.6)
	if not r.op_plek(): return
	var oog := Regie.beeld("hup_weg", "donker_poes#0")         # en op de put gaat een groen oog open
	oog.position = Vector2(228, 228)
	oog.z_index = 3000
	r.wereld.toneel().add_child(oog)
	for n in 3:
		await r.pauze(0.45)
		if is_instance_valid(oog): Regie.wissel(oog, "hup_weg", "donker_poes#%d" % n)
	r.hoor("miauw", -12.0)
	await r.pauze(1.3)
