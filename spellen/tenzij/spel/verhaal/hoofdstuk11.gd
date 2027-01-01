# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Verhaal 3 (De race met driehonderd regels), hoofdstukje 1: Het is dinsdag. Woord voor woord naar verhalen/uitgeschreven/tenzij-3.md.
## Op dinsdag moet je antwoord rijmen. Wat rijmt krijg je mee, en dat ligt straks in je boot. Dan schrijf je je badkuip in: een boot is alles wat drijft en een naam heeft.
const RIJM := [["wie_staat_daar", "Ik ben het maar, met mijn", ["pet", "trompet", "raket", "hoed"]], ["wat_komt_u_doen", "Ik kom maar voor een beetje", ["krijt", "spijt", "geit", "hulp"]],
	["het_loket_gaat_dicht", "Dan kom ik morgen met een", ["tomaat", "soldaat", "advocaat", "vriend"]]]
const REGLEMENT := [{"t": "Reglement van de Grote Race", "kop": true}, {"t": "Bovendorp tegen Benedendorp, sinds de oprichters.", "klein": true}, {"t": "1. (zoek)"}, {"t": "2. Een {boot|race_boot} is alles wat drijft en een {naam|race_naam} heeft."},
	{"t": "3. Wie meedoet, haalt een vlag bij de vlaggenmaker, in de Laan vol a, i, o, u."}, {"t": "4 tot en met 299: zie verder."}, {"t": "300. De winnaar is wie het eerst over de {streep|race_streep} gaat."}]
const KAR := Vector2(222, 338)
var r: Regie
var k: Race
var _bord: Opschrift
var _naambord: Race.Naambord
var _strepen: Strepen
var _dinsdag_ := true
var _bel := 0
var _over := false                      ## stapte al over zijn eigen streep
var _wezel := false
var _rij: Array = []

func speel(regie: Regie) -> void:
	r = regie
	k = Race.new(r)
	await r.begin("loketten", {"staplek": "speler", "dicht": ["straat"], "blijf": true}, _zet_klaar)
	for d: Callable in [_dinsdag, _rijmen, _woensdag, _badkuip, _de_laan].slice(mini(Hoofd.begin_bij(), 4)): if not r.gestopt: await d.call()
	await r.klaar(12)

func _zet_klaar() -> void:
	var w := r.wereld
	var van := Hoofd.begin_bij()
	if van < 2: k.onthoud("rijm", [])
	w.zet_beeld("luik3", "luik3#open")
	w.zet_beeld("koord", "koord#los")
	w.zet_dier({"id": "reiger", "plaat": "reiger@sok", "staplek": "reiger"})
	k.zet("schildpad", "schildpad", Vector2(40, 300), 0)
	if van == 0: k.zet("raaf", "raaf", Vector2(168, 254), 1)
	r.zet_ding("schilderij", "r_schilderij_klein", Vector2(56, 44))      # de oprichters in hun boot, hoog aan de muur
	k.laag("schilderij", 1)
	r.zet_ding("badkuip", "r_badkuip_kar", KAR)
	_bord = Opschrift.hang(w, "bord", "Op dinsdag rijmt men aan het loket." if van < 2 else "woensdag", 0.84, 20.0 if van < 2 else 30.0)
	_bord.z_index = 1
	Opschrift.hang_in(w, Rect2(207, 217, 29, 24), "7", 24.0, Color("2f6e73")).z_index = w.ding("nummertje")["s"].z_index + 1
	_dinsdag_ = van < 2
	_strepen = Strepen.new()
	_strepen.z_index = 2
	w.toneel().add_child(_strepen)
	r.vul_tas([])
	for q: String in k.weet("rijm", []): _in_de_zak(q)
	r.handen.mag_slepen = false
	r.handen.mag_lopen = false
	r.handen.vind = ["bel", "schilderij"]
	r.bij_tik = _vind
	if van == 4: _schilder(k.naam())

func _in_de_zak(w: String) -> void: if w in ["trompet", "raket", "krijt", "geit"]: r.tas.erbij({"geit": "geitenbel"}.get(w, w))

# ------------------------------------------------------------------ 1 en 2: het rijmt, of het rijmt niet

func _dinsdag() -> void:
	r.stap("dinsdag")
	await r.pauze(0.7)
	await r.tik("bord")
	await r.lees_regel("race_dinsdag")
	await r.zeg("het_is_dinsdag")
	if r.gestopt: return
	r.dier_kijkt("raaf", 0)
	await r.pauze(0.5)
	await k.ga("raaf", Vector2(214, 262))
	await k.ga("raaf", Vector2(196, 330))
	r.dier_kijkt("raaf", 0)
	await r.zeg("drijft_dat")
	r.dan(func() -> void:
		await k.ga("raaf", Vector2(310, 322))
		k.weg("raaf"))

func _rijmen() -> void:
	r.stap("rijmen")
	await r.loop("speler", "loket")
	r.figuur.draai(0)
	for i in RIJM.size():
		if r.gestopt: return
		r.stap("rijm%d" % (i + 1))
		await r.zeg(RIJM[i][0])
		while not r.gestopt:
			var nr := await r.kies(RIJM[i][2], RIJM[i][1], ["hoor_hoe_zijn_zin_ophoudt"] + (["er_staan_er_drie"] if i == 0 else []))
			if r.gestopt: return
			if nr < 3:
				_rij.append(RIJM[i][2][nr])
				k.onthoud("rijm", _rij)
				await _krijg(RIJM[i][2][nr])
				break
			r.doe("reiger", "kijk", 900)                             # er is geen volgende
			await r.zeg(["volgende_3", RIJM[i][0]])

## Het ding schuift onder het luik door.
func _krijg(w: String) -> void:
	r.hoor("schuif")
	var luik := Vector2(118, 184)
	match w:
		"pet":
			var s := k.plaatje("r_pet", luik, 2000)
			await k.gooi(s, r.figuur.position - Vector2(0, 46), 0.5, 30.0)
			if is_instance_valid(s): s.queue_free()
			if r.gestopt: return
			r.figuur.zet("boven", "pet")
		"trompet", "raket", "krijt":
			if w == "trompet": r.hoor("toeter")
			if w == "raket": r.deeltjes("stof", luik, 5, 8.0)
			await r.krijg(w, luik)
		"geit":
			r.hoor("ting")
			await r.krijg("geitenbel", luik)
			r.hoor("blaat", -14.0)                                  # en van ver een mek
		"spijt":
			r.doe("reiger", "buigt", 1600)
			await r.zeg("het_spijt_mij")
		_:                                                         # die komen morgen: hij schrijft het op
			r.doe("reiger", "krast", 900)
			r.hoor("pen")
			await r.pauze(0.8)
	await r.pauze(0.4)

# ------------------------------------------------------------------ 3: woensdag

func _woensdag() -> void:
	r.stap("woensdag")
	for i in 3:
		r.hoor("klok", -2.0)
		await r.pauze(0.42)
	if r.gestopt: return
	_dinsdag_ = false
	r.wereld._schok(r.wereld.ding("bord"))
	r.hoor("klapper")
	_bord.grootst = 30.0
	_bord.zet("woensdag")
	r.hoor("zucht", -4.0)
	await r.pauze(0.7)
	await r.zeg("u_komt_voor_de_race")
	await r.lees(REGLEMENT)
	await r.zeg(["regel_een_is_zoek", "de_andere_gelden", "hij_was_kort"])

# ------------------------------------------------------------------ 4: alles wat drijft, en een naam heeft

func _badkuip() -> void:
	if r.gestopt: return
	r.stap("badkuip")
	r.handen.los = {"badkuip": "badkuip"}
	await r.leg_op("luik3", ["badkuip"])
	if r.gestopt: return
	r.handen.los = {}
	r.handen._herkomst.erase("badkuip")
	r.handen.mag_slepen = false
	await k.ga("speler", Vector2(92, 262))
	k.verzet("badkuip", Vector2(164, 300))
	r.wereld.toon_ding("badkuip", true)
	r.hoor("rommel")
	await r.pauze(0.4)
	await r.zeg("drijft_het")
	await r.tik("badkuip")
	if r.gestopt: return
	r.wereld.zet_beeld("badkuip", "r_badkuip_kareend")
	r.hoor("plonsje")
	r.hoor("kwaak")
	await r.pauze(0.5)
	await r.zeg("dat_is_het_eendje")
	if r.gestopt: return
	r.toon_blad([{"t": "Inschrijving", "kop": true}, {"t": "Drijft:", "vul": "drijft"}, {"t": "{Naam|race_naam}:"}], true)
	await r.pauze(0.5)
	r.blad.stempel("drijft", "VERMOEDELIJK")
	await r.zeg("naam")
	var mis := 0
	while not r.gestopt:
		var n := await k.typ(2, 10, true)
		if r.gestopt: return
		n = n.strip_edges()
		if n.left(1) != n.left(1).to_lower():
			k.onthoud("naam", n)
			break
		mis += 1
		await r.zeg(["een_woord_geen_naam"] + (["onder_naam_zit_een_stippellijn"] if mis == 1 else ["een_hoofdletter_vooraan"]))
		if mis > 1 and r.op_plek() and not "race_naam" in r.blad.open:
			r.blad.open.append("race_naam")
			r.blad.leg()
	r.blad_weg()
	if r.gestopt: return
	await _schilderen()
	await r.zeg("startnummer_zeven")

func _schilder(naam: String) -> void: _naambord = Race.Naambord.hang(r.wereld, Vector2(r.wereld.ding_px("badkuip")) + Vector2(-8, -20), naam, r.wereld.ding("badkuip")["s"].z_index + 1)
## Reiger schildert hem er zelf op, met een heel klein kwastje.
func _schilderen() -> void:
	if r.gestopt: return
	var w := r.wereld
	k.zet("reiger", "reiger@sok", Vector2(212, 292), 3)
	r.hoor("vleugels")
	await r.pauze(0.4)
	_schilder("")
	w.dier("reiger").houding = "krast"
	for i in k.naam().length() + 1:
		if r.gestopt: return
		_naambord.zet(k.naam().left(i))
		r.hoor("pen", -4.0)
		await r.pauze(0.16)
	if r.gestopt: return
	w.dier("reiger").houding = ""
	w.zet_dier({"id": "reiger", "plaat": "reiger@sok", "staplek": "reiger"})
	r.hoor("stempel_bonk")
	var s := k.plaatje("r_startnummer", Vector2(190, 268), w.ding("badkuip")["s"].z_index + 1)
	Opschrift.hang_in(w, Rect2(s.position + Vector2(-10, 14), Vector2(20, 17)), "7", 17.0, Color("b8322a")).z_index = s.z_index + 1

# ------------------------------------------------------------------ 5: naar de laan

func _de_laan() -> void:
	if r.gestopt: return
	r.stap("laan")
	r.doe("reiger", "wijs", 900)
	await r.zeg("uw_vlag_de_laan")
	if r.gestopt: return
	r.zet_ding("kaart6", "r_startnummer", Vector2(165, 188))
	k.laag("kaart6", r.wereld.ding("balie")["s"].z_index + 1)
	Opschrift.hang_in(r.wereld, Rect2(155, 202, 20, 17), "6", 17.0, Color("24405c")).z_index = r.wereld.ding("kaart6")["s"].z_index + 1
	await r.zeg("ik_durfde_niet")
	await r.tik("kaart6")
	await r.lees([{"t": "Ingeschreven: Raaf.", "kop": true}, {"t": "Boot: O."}, {"t": "Startnummer 6."}])
	if r.gestopt: return
	r.handen.mag_slepen = true
	r.handen.los = {"dier:maatje": "puntkomma"}
	r.handen.doelen["luik3"] = r._doel.bind("luik3")
	r.handen.gelegd.connect(_ingeschreven)
	if "krijt" in r.tas.spullen: r.handen.veeg = _veeg
	await r.weg_door("straat")
	r.handen.veeg = Callable()

# ------------------------------------------------------------------ kleine dingen om te vinden

func _vind(wat: String) -> void:
	match wat:
		"bel":
			if not _dinsdag_: return
			_bel += 1
			r.hoor("bel")
			if _bel == 1:
				await k.zijpad(func() -> void: await r.lees([{"t": "Wie belt, krijgt antwoord.", "kop": true}]))
				if r.gestopt: return
				r.doe("reiger", "praat", 300)
				await r.pauze(0.7)
				r.doe("reiger", "kijk", 700)
				await r.zeg("vervelend_ding")
			else:                                                      # hij legt er een vleugel op, net als de vorige keer
				r.doe("reiger", "sip", 900)
				r.hoor("doek")
		"schilderij": await Prent.toon(r, "r_schilderij_groot", "De oprichters in hun boot.")

## De wezel drijft, en heeft een naam.
func _ingeschreven(id: String, waar: String) -> void:
	if waar != "luik3": return
	r.handen.terug_naar(id)
	if id != "puntkomma" or _wezel: return
	_wezel = true
	await r.zeg("de_wezel_drijft")
	r.hoor("stempel_bonk")
	await r.zeg(["startnummer_acht", "ik_trek_mij_terug"])

## Met krijt: trek een streep over de tegels, en tik je figuur eroverheen. Dan heb je gewonnen; de race moet alleen nog beginnen.
var _trekt := false
func _veeg(p: Vector2, ver: float) -> void:
	if _over or r.gesprek.visible or r.blad.visible or r.tas.get_global_rect().has_point(p): return
	var q: Vector2 = r.wereld.van_scherm(p)
	if q.y < 262.0: return
	if ver > 30.0 or not _trekt:
		_trekt = true
		_strepen.begin("krijt", q)
		r.hoor("krijt", -4.0)
	else: _strepen.verder(q)
	if _strepen.lang() > 40.0 and not r.handen.figuur_tik.is_valid():
		r.handen.figuur_tik = _stap_erover
		r.hoor("glinster", -8.0)
		r.handen.wijs_tik(r.handen._scherm(r.figuur.vlak()).get_center())

func _stap_erover() -> void:
	if _over: return
	_over = true
	r.handen.figuur_tik = Callable()
	r.handen.veeg = Callable()
	r.handen.mag_lopen = false
	var m := _strepen.midden()
	var kant := signf(m.x - r.figuur.position.x) if absf(m.x - r.figuur.position.x) > absf(m.y - r.figuur.position.y) else 0.0
	var naar := m + (Vector2(26.0 * kant, 6) if kant != 0.0 else Vector2(0, 24.0 * signf(m.y - r.figuur.position.y + 0.1)))
	r.hoor("zwiep")
	await k.schuif(r.figuur, Vector2(clampf(naar.x, 30, 236), clampf(naar.y, 268, 350)), 0.55, 16.0)
	if r.gestopt: return
	r.hoor("gelukt")
	k.zet("reiger", "reiger@sok", Vector2(150, 272), 0)
	r.hoor("vleugels")
	await k.ga("reiger", r.figuur.position + Vector2(-34 if r.figuur.position.x > 120.0 else 34, -4))
	if r.gestopt: return
	r.dier_kijkt("reiger", 0 if r.figuur.position.x > 120.0 else 3)
	r.doe("reiger", "buigt", 900)
	k.onthoud("won", true)
	await r.zeg(["u_heeft_gewonnen", "de_race_begint_over_een_uur"])
	if r.gestopt: return
	r.wereld.zet_dier({"id": "reiger", "plaat": "reiger@sok", "staplek": "reiger"})
	r.handen.mag_lopen = true
