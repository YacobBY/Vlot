# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://verhaal/zaak2.gd"
## Zaak 2, hoofdstukje 2: Iedereen gelijk. Woord voor woord naar verhalen/uitgeschreven/klopt-2.md.
## Wolf, Specht en Schildpad: het kind kiest wie er eerst mag. Wolf moet je horen, bij Specht moet je onder de rand kijken, en bij Schildpad naar de grond. En dan liggen er zes knipsels in het bakje, die
## allemaal van hetzelfde ding komen.
const WIE := {"hamster": ["hamster", 42, 300, 0], "meeuw1": ["meeuw", 22, 202, 0], "meeuw2": ["meeuw", 46, 192, 0], "meeuw3": ["meeuw", 70, 181, 0], "reiger": ["reiger@kettingsok", 250, 200, 3], "mos": ["luiaard", 197, 240, 2, "ligt"],
	"schildpad": ["schildpad@tram", 128, 354, 3, "leest"], "specht": ["specht@blad", 176, 344, 3], "wolf": ["wolf@blad", 232, 350, 3]}
const HAAK := Vector2(84, 350)
const DRIE: Array[String] = ["wolf", "specht", "schildpad"]

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_drie_bladen, _op_het_zeil, _slinger]
	var van := r.vanaf(delen.size())
	if van == 0:
		for d: String in DRIE: Staat.geef("strook/" + d)
		for d: String in Plein2.DELEN: Staat.geef("zeil/" + d)
		for d: String in ["klep", "rol", "wagen"]: Staat.geef("knip/" + d)
	for d: String in ["rooster", "toetsen", "bel"] + (["klep", "rol", "wagen"] if van > 0 else []): Staat.pak("knip/" + d)
	if van > 0: for d: String in DRIE: Staat.pak("strook/" + d)
	if van > 1: for d: String in Plein2.DELEN: Staat.pak("zeil/" + d)
	await r.begin("praatplein", {}, _plein)
	await r.speel_delen(delen, van)
	_leeft = ""
	await r.klaar()

func _plein() -> void:
	Plein2.zet(r, WIE, 10, 0.0)
	for m in 3: r.echt.dier("meeuw%d" % (m + 1)).zet_schaduw(false)      # ze zitten op het zonnescherm van het cafe
	for d: String in Plein2.DELEN: if Staat.heeft("zeil/" + d): Plein2.teken(r, d)
	r.zet_haak(HAAK)
	for d: String in DRIE: if Staat.heeft("strook/" + d): _klaar_met(d)
	r.vondst("reiger", func() -> void: await r.zeg(["reiger_niet_besteld", "niemand_vroeg_iets"]))
	r.vondst("rode_touw", _touw)
	for v: String in ["zeil", "slinger", "wielen"]: r.vondst(v, func() -> void: await Plein2.wapper(r))

func _touw() -> void:
	r.hoor("rekt", -4.0)
	for i in 10:
		if r.op_plek(): r.echt.schuif("zeil", Vector2(0, -absf(sin(i * 0.8)) * 2.0))
		await r.pauze(0.05)
	if r.op_plek(): r.echt.schuif("zeil", Vector2.ZERO)
	await r.zeg("een_knoop_die_ik_niet_ken")

## Zijn blad is hij kwijt: dat ligt straks bij de rest.
func _klaar_met(id: String) -> void:
	if not r.op_plek(): return
	match id:
		"wolf":
			Plein2.zet_wie(r, "wolf", ["wolf", 232, 350, 3, "breit"])
			r.vondst("wolf", func() -> void: await r.zeg("wolf_voor_de_burgemeester"))
		"specht": Plein2.zet_wie(r, "specht", ["specht", 176, 344, 3])
		"schildpad": r.houding("schildpad", "")

# ------------------------------------------------------------------ 1 drie bladen: het kind kiest wie er eerst mag

func _drie_bladen() -> void:
	r.stap("drie_bladen")
	await r.pauze(0.5)
	while not r.gestopt:
		var over := DRIE.filter(func(d: String) -> bool: return not Staat.heeft("strook/" + d))
		if over.is_empty(): break
		for d: String in over: r.echt.dier(d).zet_wolk(true)
		if over.size() == 3: await r.zeg("wie_eerst")
		var wie := await r.tik(over, [func() -> void:
			r.hoor("papier", -4.0)
			for d: String in over: r.doe(d, "blij", 700)
			await r.pauze(0.7), "wie_eerst"])
		if r.gestopt: return
		for d: String in over: r.echt.dier(d).zet_wolk(false)
		match wie:
			"wolf": await _wolf()
			"specht": await _specht()
			"schildpad": await _schildpad()
		if r.gestopt: return
		r.haak_naar(HAAK)

func _wolf() -> void:
	r.stap("wolf")
	r.houding("wolf", "geeft")
	await r.zeg("wolf_een_naaimachine")
	var hier := Vector2(118, 214)
	await getuige({"blad": "blad_wolf", "vel": "wolf", "goed": {"klep": "staat_op_het_blad"}, "bedacht": {"naald": "een_naald_staat_nergens", "lap": "staat_nergens"}, "romp": {"naai": "dat_zegt_het_blad_niet"},
		"hints": ["hint_zijn_blad", func() -> void: await _rammel("klep")],
		"raak": _stil, "kijk": {"zeil": hier, "slinger": hier, "wielen": hier, "rode_touw": hier}, "zoek_hints": ["hint_luister_eens", func() -> void: await Plein2.wapper(r)], "stroken_hints": ["hint_luister_eens", [3, 4]]})
	if r.gestopt: return
	_klaar_met("wolf")
	for i in 3:
		r.hoor("klik", -8.0)
		await r.pauze(0.3)
	r.wijs("wolf")
	await r.zeg("wolf_dat_ben_ik_zelf")

## Haak legt zijn kop tegen het zeil. Alles houdt op; je hoort alleen de fontein.
func _stil() -> void:
	await r.doek.naar(Doek.WEG, 0.35)
	await Plein2.hand(r, Plein2.C + Vector2(6, -34))
	await r.haak_naar(Vector2(60, 262), 0.5)
	if not r.op_plek(): return
	r.haak.draai(0)
	r.houding("haak", "slaapt")
	await r.doek.kijk_op(Vector2(92, 236), 1.9, 0.5, 0.5)
	await r.pauze(0.5)
	r.hoor("druppel", -10.0)
	await r.pauze(0.9)
	r.houding("haak", "")
	await r.zeg("zo_stil_als_een_steen")
	r.doek.kijk_op()

func _specht() -> void:
	r.stap("specht")
	r.houding("specht", "tikt")
	for i in 2:
		r.hoor("klop", -6.0)
		await r.pauze(0.16)
	await r.zeg("specht_schuurmachine")
	r.houding("specht", "")
	var hier := Vector2(112, 262)
	await getuige({"blad": "blad_specht", "vel": "specht", "eerst": ["een_klontje"], "goed": {"rol": "staat_op_het_blad"}, "bedacht": {"poten": "staat_nergens", "stapel": "staat_nergens"}, "romp": {"schuur": "dat_zegt_het_blad_niet", "klontje": "een_klontje"},
		"hints": ["hint_zijn_blad", func() -> void: await _rammel("rol")],
		"raak": _wiel, "doel": "wielen", "zoom": 1.9, "kijk": {"zeil": hier, "slinger": hier, "wielen": hier, "rode_touw": hier}, "zoek_hints": ["hint_onder_de_rand", func() -> void: await Plein2.wapper(r)], "stroken_hints": ["hint_onder_de_rand", [3, 4]]})
	if r.gestopt: return
	_klaar_met("specht")
	r.wijs("wielen")
	await r.zeg("specht_een_ronde_poot")

## Onder de rand steken vier wielen uit. Een tik, en het hele ding rolt een stukje, met een piep.
func _wiel() -> void:
	await r.doek.naar(Doek.WEG, 0.35)
	if not r.op_plek(): return
	await r.doek.kijk_op(Vector2(120, 262), 2.1, 0.5, 0.45)
	r.haak_naar(Vector2(60, 292), 0.5)
	await r.pauze(0.3)
	await Plein2.rol(r)
	r.doek.kijk_op()

func _schildpad() -> void:
	r.stap("schildpad")
	await r.zeg("schildpad_een_tram")
	var hier := Vector2(166, 288)
	await getuige({"blad": "blad_schildpad", "vel": "schildpad", "goed": {"wagen": "staat_op_het_blad"}, "bedacht": {"halte": "staat_nergens", "oude_tram": "staat_nergens"}, "romp": {"bel2": "dezelfde_bel", "tram": "dat_zegt_het_blad_niet", "rails": "dat_zegt_het_blad_niet"},
		"hints": ["hint_welk_ding_noemt_het", func() -> void: await _rammel("wagen")],
		"raak": _keien, "doel": "keien", "bij": ["keien", "zeil", "slinger", "wielen"], "zoom": 1.7, "kijk": {"zeil": hier, "slinger": hier, "wielen": hier, "keien": hier}, "zoek_hints": ["hint_kijk_naar_de_keien", "als_er_rails_liggen"], "stroken_hints": ["hint_kijk_naar_de_keien", [3, 4]]})
	if r.gestopt: return
	r.houding("schildpad", "omlaag")
	r.wijs("keien")
	await r.pauze(1.3)                                         # ze kijkt lang naar de keien
	await r.zeg("schildpad_geen_rails")
	r.houding("schildpad", "")
	r.doe("schildpad", "pet", 900)
	await r.pauze(0.7)
	await r.zeg("schildpad_kwart_over_tien")
	r.doe("haak", "praat", 400)                                # Haak doet zijn snavel open, en weer dicht
	await r.pauze(1.2)

## Haak tikt op de keien: er ligt niets dan steen.
func _keien() -> void:
	await r.doek.naar(Doek.WEG, 0.35)
	await r.haak_naar(Vector2(196, 306), 0.5)
	for i in 3:
		r.hoor("klop", -4.0)
		r.doe("haak", "kijk", 200)
		if r.op_plek(): r.echt.deel.strooi("stof", Vector2(184 - i * 12, 302 + i * 6), 3, 5.0)
		await r.pauze(0.28)

# ------------------------------------------------------------------ 5 op het zeil

func _op_het_zeil() -> void:
	if r.gestopt: return
	r.stap("op_het_zeil")
	for d: String in DRIE: Staat.pak("strook/" + d)
	r.zaak.praat.stil()
	r.doek.kijk_op(Plein2.C + Vector2(0, -6), 1.25, 0.52, 0.6)
	r.haak_naar(Vector2(40, 346))
	r.zaak.bakje.wiebel = 1.2
	var over := Plein2.DELEN.filter(func(d: String) -> bool: return not Staat.heeft("zeil/" + d))
	await r.leg(over, "zeil", ["hint_zes_knipsels", func() -> void:
		r.zaak.bakje.wiebel = 1.2
		await Plein2.wapper(r)], _ligt)
	if r.gestopt: return
	r.stap("geen_oven")
	await r.doek.kijk_op()
	for id: String in ["hamster", "specht", "wolf", "schildpad"]:
		if r.echt.dier(id) != null: r.echt.dier(id).kijk_naar(Plein2.C)
	await r.pauze(1.3)                                         # het is lang stil
	await r.zeg(["toetsen_lint_rol", "dat_is_geen_oven"])
	await r.zeg(["bakker_nee", "wolf_nee_hoor", "specht_nee_nee", "meeuw_nee_1", "meeuw_nee_2", "meeuw_nee_3"])
	r.houding("schildpad", "omlaag")                           # Schildpad zegt niets
	r.wijs("schildpad")
	await r.pauze(1.2)
	r.houding("schildpad", "")

## Het knipsel schuift vanzelf naar zijn eigen plek.
func _ligt(id: String, p: Vector2) -> void:
	if not r.op_plek(): return
	Plein2.teken(r, id)
	var van := p - r.echt.vlak_van("i_" + id).get_center()
	Staat.pak("zeil/" + id)
	if not Hoofd.rust:
		r.hoor("schuif", -6.0)
		var t := r.create_tween()
		t.tween_method(func(g: float) -> void: if r.op_plek(): r.echt.schuif("i_" + id, van * (1.0 - g)), 0.0, 1.0, 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await t.finished
	if not r.op_plek(): return
	r.echt.schuif("i_" + id, Vector2.ZERO)
	r.hoor("past")
	r.echt.deel.strooi("ster", r.echt.vlak_van("i_" + id).get_center(), 8, 18.0)
	await r.pauze(0.25)

# ------------------------------------------------------------------ het haakje: een slinger

func _slinger() -> void:
	if r.gestopt: return
	r.stap("slinger")
	await r.echt.loop("specht", r.px(172, 300))
	if not r.op_plek(): return
	r.wijs("slinger")
	await r.zeg("specht_een_slinger")
	await r.haak_naar(Vector2(62, 326))
	r.houding("specht", "hamert")
	for i in 2:
		r.hoor("klop")
		r.echt.wissel("slinger", "slinger#%d" % (i + 1))
		await r.pauze(0.22)
	r.houding("specht", "")
	r.hoor("tik")
	await r.pauze(0.35)
	r.hoor("schuif")
	await r.doek.kijk_op(Vector2(112, 284), 2.0, 0.5, 0.5)
	if not r.op_plek(): return
	var s := r.echt.zet_ding("strookje", Plein2.VEL, "strookje_e", Vector2(112, 282), 1640)
	if s != null and not Hoofd.rust: for i in 10:
		if not r.op_plek(): return
		r.echt.schuif("strookje", Vector2(i * -1.4, i * 1.5))
		await r.pauze(0.05)
	await r.pauze(0.5)
	r.doe("haak", "kijk", 700)
	await r.zeg("hij_zegt_e")
	await r.pauze(0.8)
