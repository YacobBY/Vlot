# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://verhaal/zaak2.gd"
## Zaak 2, hoofdstukje 3: De volgorde. Woord voor woord naar verhalen/uitgeschreven/klopt-2.md.
## Wie aan de slinger draait, laat de machine voorlezen wat er ligt. Liggen de bladen verkeerd, dan hapert hij. Op de bladen zelf staat wat er eerst kwam: daarna, na de bel, zit alles erin.
const WIE := {"hamster": ["hamster", 18, 292, 0], "schildpad": ["schildpad@tram", 48, 312, 0], "bever": ["bever", 182, 308, 3], "specht": ["specht", 216, 314, 3], "wolf": ["wolf", 250, 332, 3, "breit"],
	"meeuw1": ["meeuw", 22, 202, 0], "meeuw2": ["meeuw", 46, 192, 0], "meeuw3": ["meeuw", 70, 181, 0], "mos": ["luiaard", 195, 250, 2, "ligt"]}
const MOS := Vector2(195, 250)           ## ver op het plein, tussen het zeil en de telefooncel: een hoopje mos
const LAG: Array[String] = ["bakker", "meeuwen", "wolf", "specht", "schildpad"]      ## zo kreeg het kind ze
const RIJ_Y := 342.0
const HAAK := Vector2(92, 316)

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_draaien, _hij_praat, _het_zesde]
	var van := r.vanaf(delen.size())
	for d: String in Plein2.DELEN: for k: String in ["knip/", "zeil/"]: Staat.pak(k + d)
	await r.begin("praatplein", {}, _plein)
	await r.speel_delen(delen, van)
	await r.klaar()

static func leg_bladen_neer(r_: Regie, welke: Array) -> void:
	for i in 6:
		var p := Vector2(24 + i * 39, RIJ_Y - i * 0.5)
		if i < welke.size():
			r_.echt.zet_ding("blad_" + str(welke[i]), Plein2.VEL, "blad" if welke[i] != "zes" else "blad_zes", p, 1700 + i)
		r_.echt.zet_ding("steen" if i == 5 else "steen%d" % i, Plein2.VEL, "steen", p, 1710 + i)
	r_.vak("bladen", Rect2(6, RIJ_Y - 14, 200, 28))

func _plein() -> void:
	Plein2.zet(r, WIE, 11, 0.0)
	Plein2.tekening(r)
	for m in 3: r.echt.dier("meeuw%d" % (m + 1)).zet_schaduw(false)
	r.echt.zet_dier("geit", "geit@cafe", r.px(66, 222), 0)
	leg_bladen_neer(r, LAG if r.vanaf(3) == 0 else Bladen.GOED)
	r.zet_haak(HAAK)
	r.vondst("bever", func() -> void: await r.zeg("bever_die_wil_ik_hebben"))
	r.vondst("geit", func() -> void:
		r.houding("geit", "kauwt")
		await r.zeg("geit_zonde")
		r.houding("geit", ""))
	for v: String in ["zeil", "wielen", "rode_touw"]: r.vondst(v, func() -> void: await Plein2.rilling(r, true))

# ------------------------------------------------------------------ 1 en 2 de slinger, en leggen

func _draaien() -> void:
	r.stap("slinger")
	await r.pauze(0.6)
	r.echt.dier("bever").kijk_naar(Plein2.C)
	await r.tik("slinger", ["hint_draai_jij_eens", func() -> void:
		r.hoor("piept", -4.0)
		for n in [1, 2, 3, 2, 1, 0]:
			if r.op_plek(): r.echt.wissel("slinger", "slinger#%d" % n)
			await r.pauze(0.09)])
	if r.gestopt: return
	r.haak_naar(Vector2(64, 300))
	for n in 8:                                              # een rondje: het ratelt en schudt onder het zeil
		if not r.op_plek(): return
		r.echt.wissel("slinger", "slinger#%d" % ((n + 1) % 4))
		r.echt.schuif("zeil", Vector2(n % 2, 0))
		if n % 2 == 0: r.hoor("ratel", -6.0)
		await r.pauze(0.08)
	r.echt.schuif("zeil", Vector2.ZERO)
	r.stap("leggen")
	await r.leg_bladen(LAG, Vector2(106, 232), _na_het_draaien, ["hint_wat_was_er_eerst", "hint_wie_had_een_bel", "hint_begin_dan_pas", "hint_zit_alles_erin"])
	if r.op_plek(): leg_bladen_neer(r, Bladen.GOED)

func _na_het_draaien(beurt: int, _heel: int, beter: bool) -> void:
	if beurt == 1:
		await r.bij_de_bladen(["hij_praat", "hij_zegt_ik", "bever_ze_liggen_verkeerd"])
		return
	if not beter: return
	r.hoor("plof", -2.0)                                       # Bever tikt een keer met haar staart
	r.doe("bever", "tikt", 600)

# ------------------------------------------------------------------ 3 hij praat

func _hij_praat() -> void:
	if r.gestopt: return
	r.stap("hij_praat")
	await r.lees_vel("strook_goed")
	await r.zeg("en_en_wat")
	r.doe("bever", "wijs", 1400)
	await r.zeg("bever_stap_zes")

# ------------------------------------------------------------------ het haakje: wie heeft het zesde?

func _het_zesde() -> void:
	if r.gestopt: return
	r.stap("het_zesde")
	await r.haak_naar(Vector2(196, 346))
	r.wijs("steen")
	await r.zeg("wie_heeft_het_zesde")
	var ids: Array[String] = ["hamster", "wolf", "specht", "schildpad"]
	for n in 2:                                              # ze kijken elkaar aan. Niemand
		for id in ids: if r.op_plek(): r.echt.dier(id).draai(3 if (ids.find(id) + n) % 2 else 0)
		await r.pauze(0.55)
	if not r.op_plek(): return
	await r.doek.kijk_op(Vector2(196, 240), 1.9, 0.5, 0.9)
	await r.pauze(0.4)
	r.hoor("schuif", -6.0)
	for i in 12:
		if not r.op_plek(): return
		r.echt.dier("mos").position.y = MOS.y + i * 0.5
		await r.pauze(0.11)
	await r.pauze(1.0)
