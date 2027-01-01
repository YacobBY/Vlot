# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Verhaal 2 (Artikel 9), hoofdstukje 1: Achteruit. Woord voor woord naar verhalen/uitgeschreven/tenzij-2.md.
## Er hangt een bordje aan de kade. Wie het gelezen heeft loopt achteruit; wie het niet las niet. En wie niet loopt ook niet: hinkelen, rollen, of op de rug van Otter.
const START := Vector2(210, 322)
const BEVER := Vector2(58, 290)
const NAAST := Vector2(100, 300)
var r: Regie
var k: Kade
var _gelezen := false
var _hoe := ""                          ## hoe je aan de overkant kwam: ongelezen, netjes, been, plat of voet
var _spoor := {}
var _bezig := false
var _gezegd := {}

func speel(regie: Regie) -> void:
	r = regie
	k = Kade.new(r)
	await r.begin("sluiskade", {"staplek": "speler", "dicht": ["straat"], "blijf": true}, _zet_klaar)
	for d: Callable in [_botsen, _niemand, _lezen, _oversteken, _gat_dicht, _gele_jas, _nacht].slice(mini(Hoofd.begin_bij(), 2)): if not r.gestopt: await d.call()
	await r.klaar(7)

func _zet_klaar() -> void:
	k.klaarzetten(1)
	r.figuur.zet_neer(k.px(START))
	r.figuur.draai(3)
	var m: Node2D = r.wereld.dier("maatje")
	m.zet_neer(k.px(Vector2(238, 304)))
	m.draai(3)
	k.zet("bever", "bever@sluis", BEVER, 1)
	k.zet("schildpad", "schildpad", Vector2(24, 332), 3)
	r.vul_tas(Regels.alles()["zak"].filter(func(d: String) -> bool: return d != "emmer"))
	r.handen.mag_slepen = false
	r.handen.mag_lopen = false
	r.handen.vind = ["plaat9", "bord6", "bord4", "emmers"]
	r.bij_tik = _tik
	if Hoofd.begin_bij() > 1:
		k.dier("schildpad").zet_neer(k.px(Vector2(122, 334)))
		k.zet("reiger", "reiger@sok", Vector2(246, 340), 3)

func _botsen() -> void:
	r.stap("botsen")
	k.zet("raaf", "raaf", Vector2(276, 332), 0)
	r.dan(func() -> void: await k.ga("raaf", Vector2(164, 328), true))
	await r.pauze(0.25)
	await k.ga("schildpad", Vector2(120, 332), true)
	if r.gestopt: return
	r.hoor("bonk")
	r.wereld.beef(Vector2(1, 1), 0.2)
	r.deeltjes("ster", Vector2(142, 306), 6, 12.0)
	r.doe("raaf", "schrik", 400)
	r.doe("schildpad", "schrik", 400)
	await r.pauze(0.5)
	await r.zeg("pardon_vroeger_anders")
	if r.gestopt: return
	k.dier("raaf").houding = "leest"
	await r.zeg("sorry_raaf")
	if r.gestopt: return
	r.hoor("zwiep")                                                   # Otter glijdt ertussendoor, vooruit
	var o := k.zet("otter", "otter", Vector2(-34, 316), 0, "glijdt")
	r.dan(func() -> void: await k.ga("raaf", Vector2(-40, 334), true))
	await k.schuif(o, Vector2(186, 340), 1.0)
	if r.gestopt: return
	o.houding = "lig"
	k.weg("raaf")

func _niemand() -> void:
	r.stap("niemand")
	k.zet("reiger", "reiger@sok", Vector2(300, 332), 3)
	await k.ga("reiger", Vector2(172, 316))
	if r.gestopt: return
	k.dier("reiger").draai(0)
	r.figuur.draai(3)
	await r.zeg("niemand_heeft_dit_opgehangen")
	if r.gestopt: return
	k.dier("reiger").houding = "buigt"
	await r.zeg("dat_was_u")
	if r.gestopt: return
	k.dier("reiger").houding = ""
	await r.zeg("geen_bewijs")
	r.dan(func() -> void: await k.ga("reiger", Vector2(250, 342)))

# ------------------------------------------------------------------ 2. zodra hij hangt

func _nu(wat: String) -> void: r._wacht = {"soort": "eigen", "wat": wat}
func _h(id: String, erbij := Callable()) -> Callable: return func() -> void:
	if _bezig: return
	await r.zeg(id)
	if erbij.is_valid() and not _bezig: erbij.call()
func _wijs(ding: String) -> Callable: return func() -> void: if r.op_plek(): r.handen.wijs_tik(r._vlak_van(ding).get_center())

func _lezen() -> void:
	r.stap("lezen")
	_nu("lezen")
	if k.dier("otter") == null: k.zet("otter", "otter", Vector2(186, 340), 0, "lig")
	r.wereld.gloei(["bord6"])
	await r.wacht_op(func() -> bool: return _gelezen or _hoe != "", [_h("het_hout_is_nog_licht", _wijs("bord6")), _h("dan_ben_ik_het_ook", _wijs("bord6"))])
	if not r.gestopt: r.wereld.gloei([])

## Wat er gebeurt als je iets aantikt. Het kind mag ook meteen naar de gele jas: dan heeft het niets gelezen.
func _tik(wat: String) -> void:
	if _bezig or not r._wacht["soort"] in ["eigen", "jas"]: return
	_bezig = true
	var was: Dictionary = r._wacht
	match wat:
		"plaat9": await k.steen()
		"bord6":
			await r.lees_regel("kade1")
			_gelezen = true
		"bever": if was["soort"] == "eigen":
			was = {"soort": "", "wat": ""}
			r._wacht = was
			await _ga()
		"reiger": await r.zeg("ik_loop_niet_ik_sta")
		"otter": await r.zeg("mooi_bordje")
		"schildpad": await r.zeg("pardon")
		"bord4": await r.zeg("hangt_daar_al_zo_lang")
		"emmers": await _emmer_rolt()
	_bezig = false
	if not r.gestopt and r._wacht["soort"] == "": r._wacht = was

func _emmer_rolt() -> void:
	if _gezegd.has("emmer"): return
	_gezegd["emmer"] = true
	_rommel()
	var n := k.zet("raaf", "raaf", Vector2(-34, 338), 3)
	n.houding = "leest"
	await k.ga("raaf", Vector2(66, 340), true)
	await r.zeg("is_dat_een_emmer")
	r.dan(func() -> void:
		await k.ga("raaf", Vector2(310, 346), true)
		k.weg("raaf"))

func _rommel() -> void:
	if not r.op_plek(): return
	r.hoor("rommel")
	for q: Array in [["emmers#1", 0.12], ["emmers#2", 0.12], ["emmers#1", 0.12], ["emmers#0", 0.0]]:
		if not r.op_plek(): return
		r.wereld.zet_beeld("emmers", q[0])
		if q[1] > 0.0: await r.pauze(q[1])

# ------------------------------------------------------------------ 3. naar de overkant

func _oversteken() -> void:
	if _hoe != "": return
	r.stap("oversteken")
	r.figuur.draai(0)                                                 # met je rug naar waar je heen wilt
	r.wereld.dier("maatje").draai(0)
	r.hoor("zwiep")
	await r.zeg("nu_bent_u_men")
	if r.gestopt: return
	r.handen.mag_slepen = true
	r.handen.los = {"dier:otter": "otter"}
	k.dier("bever").zet_wolk(true)
	_nu("oversteken")
	await r.wacht_op(func() -> bool: return _hoe != "", [func() -> void: if not _bezig: _wijs("bever").call(), _h("kijk_hoe_reiger_gaat", _wijs("bever")), _h("onder_lopen_zit_een_stippellijn", _wijs("bord6")), _wijs("bever")])

func _ga() -> void:
	r.handen.mag_slepen = false
	r.handen.los = {}
	if k.dier("bever") != null: k.dier("bever").zet_wolk(false)
	var t: Dictionary = r.figuur.t.duplicate()
	var hoe := "ongelezen"
	if _gelezen: hoe = "netjes" if Regels.klopt("kade_loopt", t) else "voet" if str(t["voet"]) != "" else "been" if int(t["benen"]) == 1 else "plat"
	_spoor = Regels.spoor("kade_loopt", t) if hoe in ["voet", "been", "plat"] else {}
	match hoe:
		"ongelezen": await k.ga("speler", NAAST)
		"netjes": await _netjes()
		"voet":
			if t["voet"] == "otter": r.dan(func() -> void: await r.zeg("ik_ga_toch_die_kant_op"))
			r.hoor("zwiep")
			await k.schuif(r.figuur, NAAST, 1.2)
		"been":
			for i in 5: r.dan(func() -> void:
				await r.pauze(0.24 * i)
				r.hoor("een_voet", -8.0))
			await k.ga("speler", NAAST)
		"plat":
			r.hoor("roeispaan")
			r.dan(func() -> void:
				await r.pauze(0.7)
				await _rommel())
			await k.rol(r.figuur, NAAST, 1.5, 4.0)
	if r.gestopt: return
	r.dan(func() -> void: await k.ga("maatje", Vector2(134, 318), _gelezen))      # Puntkomma las mee
	_hoe = hoe

## Je ziet niet waar je heen gaat.
func _netjes() -> void:
	await k.ga("speler", Vector2(160, 324), true)
	if r.gestopt: return
	r.hoor("bonk", -4.0)
	r.wereld.beef(Vector2(1, 0), 0.15)
	r.doe("schildpad", "schrik", 400)
	await r.zeg("pardon")
	await k.ga("speler", Vector2(152, 306), true)
	await k.ga("speler", Vector2(66, 312), true)
	if r.gestopt: return
	r.hoor("bonk", -4.0)
	r.wereld.beef(Vector2(2, 1), 0.3)
	await _rommel()
	await k.ga("speler", NAAST, true)

# ------------------------------------------------------------------ en het gat gaat dicht

func _gat_dicht() -> void:
	if _spoor.is_empty(): return
	r.stap("gat")
	r.figuur.draai(0)
	await k.ga("reiger", Vector2(158, 330))
	if r.gestopt: return
	k.dier("reiger").draai(3)
	await r.leer("kade1", _spoor, "dat_gat_is_dicht_2")
	if r.gestopt: return
	k.schrift[0].strookjes = 1
	k.schrift[0].queue_redraw()
	r.bord.weg()
	r.handen_leeg()
	r.figuur.stand(2)
	if _hoe == "been":                                                # hij schreef het, dus hij las het
		await k.ga("reiger", Vector2(146, 336), true)
		if r.gestopt: return
		r.hoor("bonk", -4.0)
		r.doe("schildpad", "schrik", 400)
		await r.zeg("pardon")
		r.dan(func() -> void: await k.ga("reiger", Vector2(300, 342), true))
	else: r.dan(func() -> void: await k.ga("reiger", Vector2(300, 342)))

# ------------------------------------------------------------------ 4. de gele jas

func _gele_jas() -> void:
	r.stap("jas")
	r.handen_leeg()
	var b := k.dier("bever")
	if b == null: return
	r.figuur.draai(3)
	b.draai(0)
	b.doe("schrik", 400)
	await r.pauze(0.4)
	await r.zeg(["een_ik_zag_niks", "twee_ik_zie_nooit_wat"])
	r._wacht = {"soort": "jas", "wat": ""}                            # er steekt iets uit haar jaszak
	r._getikt = ""
	await r.tot(func() -> bool: return r._getikt == "bever", 2.6)
	var hamer := r._getikt == "bever"
	r._wacht = {"soort": "", "wat": ""}
	if hamer: await r.zeg(["die_is_voor_de_deur", "verder_niks"])
	await r.zeg("drie_goedemiddag")
	if r.gestopt: return
	r.dan(func() -> void:
		for i in 7:
			r.hoor("klop", -10.0)
			await r.pauze(0.28))
	r.dan(func() -> void: await r.zeg("ze_liep_al_achteruit"))
	await k.ga("bever", Vector2(150, 326), true)
	await k.ga("bever", Vector2(320, 330), true)
	k.weg("bever")
	await r.tot(func() -> bool: return not r.gesprek.visible, 8.0)

func _nacht() -> void:
	r.stap("nacht")
	for d: String in ["schildpad", "otter"]: r.dan(func() -> void:
		await k.ga(d, Vector2(-44 if d == "schildpad" else 320, 336), d == "schildpad")
		k.weg(d))
	await r.pauze(0.8)
	await k.nacht(1)
	if r.gestopt: return
	r.doe("speler", "schrik", 500)
	r.wijs("bord5")
	await r.pauze(1.4)

## Wat het nagedane kind van de proeven hier doet.
func kind() -> Array:
	match str(r._wacht["wat"]):
		"lezen": return [["tik", "ding:plaat9"], ["tik", "dier:reiger"], ["tik", "ding:bord6"]]
		"oversteken": return [["tik", "figuur"], ["tik", "ding:emmers"], ["tik", "dier:bever"]]
	return []
