# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Verhaal 3 (De race met driehonderd regels), hoofdstukje 2: Raaf. Woord voor woord naar verhalen/uitgeschreven/tenzij-3.md.
## In de Laan vol a, i, o, u bestaat de letter e niet. Wat daar gezegd wordt is zonder e geschreven. Kiest het kind een zin met een e, dan vallen ze eruit, en hoort Uil wat er overblijft.
const BORD := "Laan vol a, i, o, u. Wat fout is, staat nooit op dit bord."
const KOM := [["Ik zoek de vlaggenmaker.", "wat"], ["Weet u waar Raaf woont?", "wat_zal_dat_zijn"], ["Ik wil naar Raaf.", "raaf_is_uit"], ["Ik kom om mijn vlag.", "ik_maak_jouw_vlag"]]
const THEE := ["Ja, lekker!", "Graag.", "Graag. Is daar ook koek bij?", "Straks."]
const DIT := ["Dit is Peekaa.", "Dit is Puntkomma. Hij hoort bij mij."]
const RAAF := ["We zullen zien.", "Tot straks.", "Waarom doe je dat?", "Is dat jouw boek?"]
var r: Regie
var k: Race
var _straat: StraatLetters
var _e := 0                             ## zoveel e's in je zak
var _mis := 0

func speel(regie: Regie) -> void:
	r = regie
	k = Race.new(r)
	await r.begin("letterpad", {"staplek": "speler", "avond": true, "dicht": ["straat", "steeg"], "blijf": true}, _zet_klaar)
	for d: Callable in [_wat_wil_jij, _warm_sap, _dag_puntkomma, _de_vlag, _de_deur, _naar_buiten].slice(mini(Hoofd.begin_bij(), 5)): if not r.gestopt: await d.call()
	await r.klaar(13)

func _zet_klaar() -> void:
	var w := r.wereld
	var van := Hoofd.begin_bij()
	w.plek = w.plek.merged({"grapjes": w.plek["grapjes"].filter(func(g: Dictionary) -> bool: return g["id"] in ["was", "emmer", "hoopje", "deuruil"])}, true)
	w.zet_beeld("lantaarn", "lantaarn#aan")
	Opschrift.hang_in(w, Rect2(57, 52, 156, 52), BORD, 17.0).z_index = w.ding("bord1")["s"].z_index + 1
	w.zet_dier({"id": "uil", "plaat": "oudeuil", "staplek": "uil_lantaarn", "houding": "slaap" if van == 0 else ""})
	w.toon_ding("thee", false)
	_straat = StraatLetters.new()
	_straat.z_index = 3
	w.toneel().add_child(_straat)
	for q: Array in [[Vector2(214, 300), 1.2], [Vector2(36, 346), -0.8]]: _straat.erbij(q[0], q[1])      # er liggen er al een paar, grijs van het stof
	r.vul_tas([])
	if k.rijmde("pet"): r.figuur.zet("boven", "pet")
	r.handen.los = {}
	r.handen.mag_slepen = true
	r.handen.mag_lopen = false
	r.handen.vind = ["bak", "was", "emmer"]
	r.handen.vangt = _raap
	r.handen.doelen["bak"] = r._doel.bind("bak")
	r.handen.gelegd.connect(_in_de_bak)
	r.bij_tik = _vind
	if van >= 3:
		r.wereld.dier("maatje").houding = "zit"
		r.wereld.dier("maatje").zet_neer(k.px(Vector2(96, 312)))
	if van >= 4: _hang_vlag()

# ------------------------------------------------------------------ zinnen zonder e

## Het kind kiest een zin; de e's vallen eruit, en Uil antwoordt op wat er overblijft. Geeft het nummer.
func _zeg(zinnen: Array, hints: Array = []) -> int:
	var nr := await r.kies(zinnen, "", hints)
	if r.gestopt: return 0
	await LaanBallon.zeg(r, _straat, zinnen[nr])
	return nr
func _heel(zin: String) -> bool: return LaanBallon.zonder(zin) == zin
## Viel er iets uit? Na de tweede keer helpt Puntkomma, heel voorzichtig.
func _hint() -> void:
	_mis += 1
	if _mis == 2: await r.zeg("kijk_naar_dat_bord")
	elif _mis == 3: await r.zeg("daar_viel_wat")

func _wat_wil_jij() -> void:
	r.stap("bord")
	await r.pauze(0.7)
	await r.tik("bord1")
	r.bord.toon_zin(BORD, Color("#7D5A38"))
	r._leg()
	await r.lees_bord()
	if r.gestopt: return
	r.wereld.dier("uil").houding = ""                                 # ze doet een oog open
	r.hoor("uil", -8.0)
	await r.pauze(0.5)
	r.stap("uil")
	await r.zeg("wat_wil_jij_in_ons_pad")
	while not r.gestopt:
		var nr := await _zeg(KOM.map(func(q: Array) -> String: return q[0]), ["kijk_naar_dat_bord"])
		if r.gestopt: return
		r.doe("uil", "kijk" if nr < 2 else "wuif", 900)
		await r.zeg(KOM[nr][1])
		if nr >= 2: return
		await _hint()

func _warm_sap() -> void:
	if r.gestopt: return
	r.stap("thee")
	var uil: Node2D = r.wereld.dier("uil")
	uil.houding = "geeft"
	r.hoor("ting", -8.0)
	await r.zeg("warm_sap_van_blad")
	while not r.gestopt:
		var nr := await _zeg(THEE)
		if r.gestopt: return
		if nr == 0:                                                   # het kopje blijft hangen
			await r.zeg("wat_2")
			await _hint()
			continue
		if nr == 3:
			uil.houding = "slurp"
			r.hoor("bubbel", -6.0)
			await r.pauze(1.6)
			uil.houding = ""
			return
		if nr == 2: await r.zeg("kok_wij_nooit")
		if r.gestopt: return
		uil.houding = ""
		var s := k.plaatje_van("letterpad", "thee#0", Vector2(176, 150), 3000)
		r.hoor("schuif")
		await k.gooi(s, r.figuur.position + Vector2(26, -14), 0.7, 20.0)
		if is_instance_valid(s): s.queue_free()
		if r.gestopt: return
		r.hoor("ting")
		k.verzet("thee", r.figuur.position + Vector2(24, 2))           # het dampt, naast je
		r.wereld.toon_ding("thee", true)
		r.doe("speler", "blij", 700)
		await r.pauze(0.6)
		return

func _dag_puntkomma() -> void:
	if r.gestopt: return
	r.stap("wezel")
	r.doe("uil", "kijk", 900)
	r.wijs("maatje")
	await r.pauze(0.6)
	while not r.gestopt:
		var nr := await _zeg(DIT)
		if r.gestopt: return
		if nr == 1: break
		r.wereld.dier("maatje").houding = "sip"                          # hij krimpt in zijn jasje
		await r.zeg("wat_3")
		if r.gestopt: return
		r.wereld.dier("maatje").houding = ""
	await r.zeg("dag_puntkomma")
	if r.gestopt: return
	await r.pauze(0.8)                                                # hij staat heel stil
	await r.zeg(["wat_klinkt_dat_mooi", "puntkomma_drie_maal"])
	if r.gestopt: return
	await k.ga("maatje", Vector2(96, 312))
	if r.gestopt: return
	r.dier_kijkt("maatje", 0)
	r.wereld.dier("maatje").houding = "zit"
	r.hoor("plof", -8.0)
	await r.zeg("ik_blijf_in_dit_pad")

# ------------------------------------------------------------------ de vlag

func _de_vlag() -> void:
	if r.gestopt: return
	r.stap("vlag")
	r.dan(_otter)
	var uil: Node2D = r.wereld.dier("uil")
	r.hoor("doek")
	uil.houding = "naait"
	await r.zeg("hoor_ik_aan_wat_jij_vaart")
	if r.gestopt: return
	await LaanBallon.zeg(r, _straat, k.naam())                         # de naam van je boot komt vanzelf; wat een e is valt eruit
	for i in 5:
		if r.gestopt: return
		r.hoor("ritsel", -10.0)
		await r.pauze(0.3)
	await r.zeg("ik_naai_wat_mag")
	if r.gestopt: return
	uil.houding = ""
	_hang_vlag()
	r.hoor("gelukt")
	r.deeltjes("ster", Vector2(121, 240), 6, 14.0)
	await r.zeg("houd_hoog")

var _vlagtekst: Opschrift
func _hang_vlag() -> void:
	r.wereld.zet_beeld("vlag", "vlag")
	_vlagtekst = Opschrift.hang_in(r.wereld, Rect2(109, 231, 24, 14), LaanBallon.zonder(k.naam()), 11.0, Color("2f6e73"))
	_vlagtekst.z_index = r.wereld.ding("vlag")["s"].z_index + 1

## Hij glijdt de laan door, met een poot voor zijn bek. Hij zegt niets.
func _otter() -> void:
	await r.pauze(3.0)
	if not r.op_plek(): return
	var o := k.zet("otter", "otter", Vector2(300, 346), 3, "glijdt")
	r.hoor("zwiep", -4.0)
	await k.schuif(o, Vector2(-40, 346), 2.0)
	k.weg("otter")

# ------------------------------------------------------------------ de deur van Raaf

func _de_deur() -> void:
	if r.gestopt: return
	r.stap("deur")
	await r.tik("vel")
	await r.lees([{"t": "3 maal raak", "kop": true}, {"t": "1. Jouw vlag wordt nat. Ik spat."}, {"t": "2. Wat nat is, wacht op zijn buur."}, {"t": "3. Jouw buur: ik. Ik blijf."}])
	await r.zeg("dit_gaat_om_u")
	if r.gestopt: return
	r.stap("raaf")
	var n := k.zet("raaf", "raaf", Vector2(206, 300), 3)
	n.vlieg_in(Vector2(-90, -190), 0.7)
	r.hoor("vleugels")
	await r.pauze(0.75)
	if r.gestopt: return
	r.hoor("plof")
	r.wereld.beef(Vector2(0, 2), 0.2)
	r.doe("speler", "schrik", 500)
	await r.pauze(0.5)
	r.dier_kijkt("raaf", 1)
	r.hoor("scheur")
	r.wereld.toon_ding("vel", false)
	await r.pauze(0.5)
	r.dier_kijkt("raaf", 3)
	r.hoor("papier")
	await r.zeg(["jij_las_dat_al", "ik_vaar_in_o"])
	while not r.gestopt:
		var nr := await _zeg(RAAF)
		if r.gestopt: return
		match nr:
			0: await r.zeg("wat_raaf")
			1:
				await r.zeg("tot_straks_bij_start")
				break
			2:
				await r.zeg("ik_kan_dat_jij_ook")
				break
			3:
				r.dier_kijkt("raaf", 1)                                  # hij kijkt achter zich
				await r.pauze(0.5)
				r.dier_kijkt("raaf", 3)
				r.doe("raaf", "schrik", 500)
				await r.zeg("bok_waar")
	if r.gestopt: return
	await k.ga("raaf", Vector2(240, 282))
	if r.gestopt: return
	r.wereld.zet_beeld("deurraaf", "deurraaf#open")
	r.hoor("deur_kraakt")
	r.dier_kijkt("raaf", 1)
	await r.pauze(0.4)
	k.weg("raaf")
	if not r.op_plek(): return
	r.wereld.zet_beeld("deurraaf", "deurraaf#dicht")
	r.hoor("klik")
	await r.pauze(0.5)
	if r.op_plek(): r.wereld.zet_beeld("raamraaf", "raamraaf")          # er gaat licht aan

func _naar_buiten() -> void:
	if r.gestopt: return
	r.stap("buiten")
	r.doe("uil", "praat", 1200)
	await r.pauze(0.6)
	await r.zeg("ik_kom_al")
	if r.gestopt: return
	r.wereld.dier("maatje").houding = ""
	if is_instance_valid(_vlagtekst): _vlagtekst.queue_free()
	r.wereld.zet_beeld("vlag", "niets")
	await r.krijg("vlag", Vector2(121, 240))
	r.dan(func() -> void:
		await k.ga("maatje", Vector2(52, 322))
		if r.gestopt: return
		r.dier_kijkt("maatje", 1))                                     # bij het bord kijkt hij om
	await r.zeg("de_start_is_over_tien_minuten")
	await r.weg_door("straat")

# ------------------------------------------------------------------ kleine dingen om te vinden

func _raap(p: Vector2) -> bool:
	if not r.op_plek() or r.gesprek.visible or r.blad.visible or r.bord.visible or r.tas.get_global_rect().has_point(p): return false
	if Rect2(224, 240, 36, 28).has_point(r.wereld.van_scherm(p)) and r.wereld.dier("raaf") == null:      # de brievenbus, onder in de deur
		_vind("deurraaf")
		return true
	if not _straat.raap(r.wereld.van_scherm(p)): return false
	_e += 1
	r.hoor("tinkel")
	r.tas.erbij("ees")
	return true

func _in_de_bak(id: String, waar: String) -> void:
	if id != "ees":
		if waar == "bak" or waar in Regels.PLEKKEN and id != "pet": r.handen.terug_naar(id)
		return
	if waar != "bak":
		if waar in Regels.PLEKKEN: r.figuur.haal(waar, false)
		r.handen.terug_naar(id)
		return
	r.tas.weg.erase("ees")
	r.tas.vul(r.tas.spullen.filter(func(q: String) -> bool: return q != "ees"))
	for i in mini(_e, 8):
		r.hoor("tinkel", -i)
		r.wereld.zet_beeld("bak", "bak#%d" % ((i + 1) % 2))
		await r.pauze(0.14)
	_e = 0
	if r.op_plek(): r.wereld.zet_beeld("bak", "bak#0")

func _vind(wat: String) -> void:
	match wat:
		"bak": await k.zijpad(func() -> void: await r.lees([{"t": "Bak voor wat valt.", "kop": true}]))
		"deurraaf":                                                      # er steekt een krant uit
			r.wereld.zet_beeld("deurraaf", "deurraaf#leeg")
			r.hoor("papier")
			await k.zijpad(func() -> void: await r.lees([{"t": "Goud voor ons dorp?", "kop": true}, {"t": "Dat zal dit jaar taai zijn."}]))
			if r.op_plek(): r.wereld.zet_beeld("deurraaf", "deurraaf#dicht")
