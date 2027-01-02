# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 2: Niemand mag hier door. Woord voor woord naar verhalen/uitgeschreven/tenzij-1.md.
## Alle borden beginnen met hetzelfde woord, en dat ben jij. Vier borden, in de volgorde die het kind wil; na het derde komt Otter.
const TEKST := {"bord1": "Niemand loopt op het gras.", "bord2": "Niemand mag hier door.", "bord3": "Niemand krijgt gratis friet.", "bord4": "Niemand is volmaakt.", "bord5": "Niemand is onmisbaar.", "bord6": "Niemand rijdt mee zonder kaartje.", "bord8": "Dit bord niet aanraken.", "bord7": "Dit bord ook niet."}
## Op een klein bord past niet de hele zin; wel het woord waar het om gaat.
const KORT := {"bord2": "Niemand", "bord8": "Niet aanraken", "bord5": "Niemand is...", "bord7": "Dit ook niet", "bord6": "Niemand rijdt mee"}
const KLEUR := {"bord1": Color("#B8453C"), "bord2": Color("#B8453C"), "bord3": Color("#C08A2C"), "bord4": Color("#2F7C80"), "bord5": Color("#2F7C80"), "bord6": Color("#3F6FA8"), "bord7": Color("#5C8A3C"), "bord8": Color("#B8453C")}
var r: Regie
var s: Rechtstraat
var _klaar := {}
var _wil := ""

func speel(regie: Regie) -> void:
	r = regie
	s = Rechtstraat.new(r)
	await r.begin("rechtstraat", {"staplek": "speler", "dicht": ["loketten", "sluis"]}, _zet_klaar)
	r.stap("borden")
	await r.pauze(0.8)
	await r.zeg(["dit_is_de_rechtstraat", "wie_het_niet_mag"])
	if Hoofd.begin_bij() < 1: await _borden()
	else: r.tas.erbij("friet")
	r.bij_deel(1)                                                    # wie hierna ophoudt, begint de volgende keer bij Otter
	await _otter()
	await _raaf()
	await r.klaar(3)

func _zet_klaar() -> void:
	s.klaarzetten(TEKST.merged(KORT, true))
	r.vul_tas(["formulier"])
	r.tas.weg["formulier"] = true
	r.figuur.zet("hand", "formulier")
	r.figuur.t["naam"] = "niemand"
	r.bij_tik = func(wat: String) -> void:
		if TEKST.has(Rechtstraat.bord_van(wat)): _wil = Rechtstraat.bord_van(wat)
		elif wat in ["maatje", "duif"] and r.stand()["wacht"]["soort"] == "borden": _wijst(wat)

## Tik je op Puntkomma of op de duif, dan laten ze zien waar nog iets te lezen is. (Een proefspeler tikte ze allebei aan en er gebeurde niets.)
func _wijst(wie: String) -> void:
	var b := _volgende()
	if wie == "duif": r.wereld.speel_grapje("duif")
	else: r.doe("maatje", "praat", 900)
	if b != "" and not r.handen.sleept: r.handen.wijs_tik(r.wereld.ding_vlak(b).get_center())

## Het eerste bord dat meetelt en dat je nog niet las.
func _volgende() -> String:
	for b: String in ["bord2", "bord1", "bord3", "bord6"]: if not _klaar.has(b): return b
	return ""

## Zolang er borden te lezen zijn klopt er om de beurt een ring om eentje die je nog niet had: ook als je intussen met de friet en de brief bezig bent zie je waar het verdergaat.
func _ringen() -> void:
	var i := 0
	while not r.gestopt and _klaar.size() < 3:
		await r.pauze(1.5)
		if r.gestopt or not r.op_plek() or r.stand()["wacht"]["soort"] != "borden": continue
		var over := ["bord2", "bord1", "bord3", "bord6"].filter(func(b: String) -> bool: return not _klaar.has(b))
		if over.is_empty(): return
		var v: Rect2 = r.wereld.vlak_van(over[i % over.size()])
		i += 1
		KijkRing.op(r.wereld, v.get_center(), maxf(18.0, v.size.x * 0.5))

# ------------------------------------------------------------------ vier borden

func _borden() -> void:
	r._wacht = {"soort": "borden", "wat": ""}
	r.dan(_ringen)
	while not r.gestopt and _klaar.size() < 3:
		_wil = ""
		var h := ["ik_geloof_de_uwe", ["tik_op_een_bord", func() -> void:
			for b: String in ["bord2", "bord1", "bord3", "bord6"]: if not _klaar.has(b): return r.handen.wijs_tik(r.wereld.ding_vlak(b).get_center())]]
		r.dan(func() -> void:                                          # na een paar tellen wijst het handje al een bord aan dat je nog niet las
			var n := _klaar.size()
			await r.pauze(3.0)
			if r.gestopt or _wil != "" or _klaar.size() != n or r.stand()["wacht"]["soort"] != "borden": return
			for b: String in ["bord2", "bord1", "bord3", "bord6"]: if not _klaar.has(b): return r.handen.wijs_tik(r.wereld.ding_vlak(b).get_center()))
		await r.wacht_op(func() -> bool: return _wil != "", h)
		if r.gestopt: return
		r._wacht = {"soort": "", "wat": ""}
		await _doe(_wil)
		if not r.gestopt: r._wacht = {"soort": "borden", "wat": str(_klaar.size())}
	r._wacht = {"soort": "", "wat": ""}

func _doe(b: String) -> void:
	r.bord.toon_zin(TEKST[b], KLEUR[b], "Ook niet even." if b == "bord1" else "")
	r.handen.mag_lopen = false
	await r.pauze(1.3)
	if r.gestopt: return
	match b:
		"bord2": await _slagboom()
		"bord1": await _gras()
		"bord3": await _friet()
		"bord6": await _tram()
		"bord4": await _volmaakt()
		"bord5": await _onmisbaar()
		_: await _zwaai()
	if r.gestopt: return
	r.handen.mag_lopen = true
	if b in ["bord1", "bord2", "bord3", "bord6"]: _klaar[b] = true
	r.bord.weg()

func _slagboom() -> void:
	await s.slagboom(true)
	await r.pauze(0.3)
	r.hoor("stap_steen_1")
	await s.spring(r.figuur, Vector2(128, 236), 6.0, 0.7, 0.72)
	if r.gestopt: return
	await s.slagboom(false)
	r.doe("maatje", "schrik", 500)
	await r.zeg("ik_loop_wel_om")
	r.hoor("zwiep")
	await s.spring(r.wereld.dier("maatje"), Vector2(150, 244), 4.0, 0.3, 0.74)
	await r.pauze(0.4)
	if r.gestopt: return
	await s.slagboom(true)
	r.dan(func() -> void: await s.spring(r.wereld.dier("maatje"), Vector2(92, 312), 4.0, 0.6))
	await s.spring(r.figuur, Rechtstraat.BIJ["bord2"], 6.0, 0.6)
	await s.slagboom(false)

func _gras() -> void:
	await s.gras_op()
	for q: Vector2 in [Vector2(30, 240), Vector2(74, 232), Vector2(50, 250)]:
		if r.gestopt: return
		await s.spring(r.figuur, q, 10.0, 0.5, 0.88)
		r.hoor("ritsel", -6.0)
		_madeliefje(q)
	await r.zeg(["stilstaan_staat_er_niet", "ook_niet_even"])
	await s.gras_af()

## Waar je loopt komen madeliefjes omhoog.
func _madeliefje(waar: Vector2) -> void:
	if not r.op_plek(): return
	for i in 3:
		var b := Madelief.new()
		b.position = waar + Vector2(-12 + 11 * i, [3, -4, 5][i])
		b.z_index = r.wereld.laag(waar) - 2
		r.wereld.toneel().add_child(b)

func _friet() -> void:
	await s.luik(true)
	if r.gestopt: return
	r.wereld.zet_beeld("friet", "friet#1")
	r.hoor("plop")
	r.handen.los = {"friet": "friet"}
	if not r.tas.spullen.has("friet"): await r.krijg("friet", Vector2(236, 226))
	await r.pauze(0.4)
	if r.gestopt: return
	await s.luik(false)                                              # een poot met een mouw plakt er een strookje onder
	r.hoor("papier")
	r.bord.extra = "Echt niemand."
	r.bord.plak()
	await r.pauze(1.5)
	if r.gestopt: return
	await s.luik(true)
	r.hoor("plop")
	r.deeltjes("kruimel", Vector2(236, 220), 12, 16.0)
	r.tas.schud["friet"] = 1.0
	r.handen.los = {}
	await r.zeg("echt_niemand")
	if r.gestopt: return
	r.hoor("hap")                                                    # de eerste zak is op, en dan komt er nog een strookje onder
	r.deeltjes("kruimel", r.figuur.vlak().get_center() - Vector2(0, 8), 10, 8.0)
	await r.pauze(0.7)
	r.bord.extra = "Echt niemand. En niemand ruimt het op."
	r._leg()
	r.bord.plak()
	await r.pauze(1.5)
	if r.gestopt: return
	r.figuur.stand(0)                                                 # hij bukt al; hij kan niet anders
	r.hoor("papier")
	await r.pauze(0.5)
	r.figuur.stand(2)
	await r.zeg("zij_leren_snel")
	await s.luik(false)
	if r.op_plek(): r.wereld.zet_beeld("friet", "friet#0")

func _tram() -> void: await s.tram_rit()

func _volmaakt() -> void:                                          # er komt een gouden randje om je heen, en het blijft
	r.hoor("lichtjes")
	r.figuur.licht_gouden = true
	r.deeltjes("ster", r.figuur.vlak().get_center(), 14, 22.0)
	r.doe("speler", "blij", 900)
	await r.pauze(1.2)

func _onmisbaar() -> void:                                         # Puntkomma leest mee, en komt dichter bij je staan
	await r.zeg("niemand_is_onmisbaar")
	var q: Vector2 = r.figuur.position + Vector2(-26 if r.wereld.dier("maatje").position.x < r.figuur.position.x else 26, 3)
	await r.loop("maatje", Platen.van_plek(r.wereld.plek, q))

func _zwaai() -> void:
	r.hoor("klik")
	for b: String in ["bord7", "bord8"]: r.wereld._schok(r.wereld.ding(b))
	r.wereld.zet_beeld("duif", "duif#vliegt0", false)
	await r.pauze(0.9)
	if r.op_plek(): r.wereld.zet_gewoon("duif")

# ------------------------------------------------------------------ Otter

func _otter() -> void:
	if r.gestopt: return
	r.stap("otter")
	r.handen.mag_lopen = false
	await r.loop("speler", Platen.van_plek(r.wereld.plek, Vector2(150, 318)))
	if r.gestopt: return
	var v := Platen.van_plek(r.wereld.plek, Vector2(-40, 330))
	var o: Node2D = r.wereld.zet_dier({"id": "otter", "plaat": "otter", "x": v.x, "z": v.y, "kijkt": 0, "houding": "glijdt"})
	r.hoor("zwiep")
	await s.spring(o, Vector2(104, 326), 0.0, 0.8)
	if r.gestopt: return
	o.houding = ""
	o.draai(3)                                                       # hij kijkt de verkeerde kant op
	await r.pauze(0.5)
	o.draai(0)
	await s.spring(o, Vector2(126, 322), 3.0, 0.16)
	r.hoor("plof")
	r.wereld.beef(Vector2(2, 0), 0.2)
	r.doe("speler", "schrik", 500)
	await r.zeg("sorry_paal")
	await s.spring(o, Vector2(104, 326), 4.0, 0.25)
	await r.zeg("is_daar_iemand")
	r.doe("maatje", "friemelt", 1200)
	await r.pauze(0.7)
	await r.zeg(["nee_alleen_niemand", "dacht_ik_al"])
	if r.gestopt: return
	await _probeer(o)
	if r.gestopt: return
	o.houding = "glijdt"
	o.draai(0)
	r.hoor("zwiep")
	await s.spring(o, Vector2(330, 334), 0.0, 0.9)
	r.wereld.haal_weg("otter")

## Het kind mag hem nu van alles aandoen; niets helpt, en alles klopt.
func _probeer(o: Node2D) -> void:
	r.handen.mag_slepen = true
	r.handen.doelen["otter"] = r._doel.bind("otter")
	var gedaan := {}
	var af := [false]
	var tik_was := r.bij_tik
	var bezig := [false]
	r.bij_tik = Callable()
	r._wacht = {"soort": "otter", "wat": ""}
	r._getikt = ""
	r._gelegd = []
	o.zet_wolk(true)
	while not r.gestopt and not af[0]:
		await r.wacht_op(func() -> bool: return r._getikt != "" or not r._gelegd.is_empty(), ["hij_ziet_u_niet", ["u_heeft_friet", func() -> void:
			gedaan["niets"] = true
			if r.op_plek() and r.tas.spullen.has("friet") and not r.tas.weg.has("friet"): r.handen.doe_voor(r.tas.global_position + r.tas.vak("friet").get_center(), r._doel("otter").get_center(), "friet")]])
		if r.gestopt: return
		var g := r._gelegd
		var tikte := r._getikt
		r._gelegd = []
		r._getikt = ""
		if not g.is_empty() and g[1] == "otter":
			if g[0] == "friet":
				r.hoor("hap")
				o.doe("hap", 1400)
				r.deeltjes("kruimel", o.vlak().get_center(), 10, 10.0)
				r.tas.spullen.erase("friet")
				r.tas.queue_redraw()
				await r.zeg("van_niemand_gekregen")
			else:
				o.doe("geeft", 1300)
				await r.zeg("veel_letters")
				r.handen.terug_naar(g[0])
				r.hoor("papier")
			gedaan[g[0]] = true
		elif tikte in ["otter", "figuur"]:
			o.doe("kijk", 900)
			await r.zeg("het_tocht_hier" if not gedaan.has("tik") else "alweer_die_paal")
			gedaan["tik"] = true
		elif not g.is_empty(): continue
		af[0] = gedaan.size() >= 2 or gedaan.has("friet")
	r.handen.doelen.erase("otter")
	r.bij_tik = tik_was
	r._wacht = {"soort": "", "wat": ""}
	o.zet_wolk(false)

# ------------------------------------------------------------------ avond, en Raaf

func _raaf() -> void:
	if r.gestopt: return
	r.stap("avond")
	r.wereld.zet_licht("avond")
	r.wereld.zet_beeld("lantaarn", "lantaarn#aan")
	r.hoor("klik")
	await r.pauze(1.6)
	if r.gestopt: return
	var v := Platen.van_plek(r.wereld.plek, Vector2(300, 322))
	r.wereld.zet_dier({"id": "raaf", "plaat": "raaf", "x": v.x, "z": v.y, "kijkt": 3})
	await r.loop("raaf", Platen.van_plek(r.wereld.plek, Vector2(206, 320)))
	if r.gestopt: return
	var q: Node2D = r.wereld.dier("raaf")
	q.houding = "leest"
	r.figuur.kijk_naar(q.voet())
	await r.pauze(1.3)
	await r.zeg("niemand_hm")
	r.hoor("pen")
	await r.pauze(0.9)
	if r.gestopt: return
	q.houding = ""
	await r.loop("raaf", Platen.van_plek(r.wereld.plek, Vector2(120, 336)))
	await r.loop("raaf", Platen.van_plek(r.wereld.plek, Vector2(-30, 338)))
	if r.gestopt: return
	r.wereld.haal_weg("raaf")
	await r.zeg(["dat_was_raaf", "formulier_een"])
	r.bij_tik = func(wat: String) -> void: if wat == "lantaarn": await r.zeg("sorry_van_ver")      # Otter, van heel ver
	await r.weg_door("loketten")

class Madelief extends Node2D:
	var _g := 0.0
	func _process(d: float) -> void:
		if _g >= 1.0: return
		_g = minf(1.0, _g + d * 2.4) if not Hoofd.rust else 1.0
		queue_redraw()
	func _draw() -> void:
		var h := roundf(6.0 * _g)
		draw_rect(Rect2(0, -h, 1, h), Color("4f8a4a"))
		if _g < 0.5: return
		for q: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]: draw_rect(Rect2(q + Vector2(0, -h - 1), Vector2.ONE), Color("fffaf0"))
		draw_rect(Rect2(0, -h - 1, 1, 1), Color("f2c75c"))
