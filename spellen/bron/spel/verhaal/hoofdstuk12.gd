# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Verhaal 3, hoofdstukje 2: De helft is waar. Zeehond staat met brood op de kade, omdat het in de krant stond. Negen zinnen, en het kind gaat ze na: waar, niet waar, of waar geworden.
## De tekst staat in verhalen/uitgeschreven/bron-3.md. ?vanaf=2 begint bij het nagaan, ?vanaf=3 aan het bureau.
var r: Regie
var _bollen := 5

func speel(regie: Regie) -> void:
	r = regie
	var van := r.van()                                           # de delen: 1 de kade, 2 nagaan, 3 het bureau, 4 de ochtend
	load("res://verhaal/hoofdstuk11.gd").maak_vals()
	if van <= 1:
		r.deel(1)
		await _kade()
	if van <= 2:
		r.deel(2)
		await _nagaan(van)
	var krant := await r.krant_van(3, "12", _bureau)
	if r.gestopt or krant.is_empty(): return
	r.stap("ochtend")
	await r.ochtend(krant, "verder")
	await r.zeg("stapel_oude")
	await r.klaar()

func _zet() -> void:
	r.toon("fles", false)
	r.beeld("lichtjes", "lichtjes#aan")
	r.beeld("luik", "luik#dicht")
	r.zet("zeehond", Vector2(122, 298), 3, "bol%d" % _bollen, 0.0, "zeehond@mand")
	r.vrij("zeehond", _neem)
	r.spul("lantaarn_kade#uit", Vector2(60, 262))
	r.spul("ladder#0", Vector2(74, 276), 4.0)
	r.raakvlak("ladder", Rect2(56, 206, 34, 74), func() -> void:      # op de onderste sport zit inkt
		r.hoor("hout", -8.0)
		r.even_bord("Inkt. Drie|streepjes.", Vector2(76, 226), 2.0))

## Elke tik neemt een meeuw een bol. Bij de laatste weet hij waarvoor hij stond.
func _neem() -> void:
	if _bollen == 0:
		r.zeg("daar_stond_ik_voor")
		return
	_bollen -= 1
	r.hoor("krijs", -10.0)
	r.hoor("hap", -6.0)
	r.houding("zeehond", "bol%d" % _bollen)
	r.zeg("neemt_u" if _bollen > 0 else "daar_stond_ik_voor")

func _kade() -> void:
	r.stap("kade")
	await r.begin("pontkade", {}, _zet)
	await r.pauze(0.9)
	await r.zeg("ik_sta_klaar")
	if not r.op_plek(): return
	r.hoor("krijs", -8.0)                                         # een meeuw pakt een bol. Hij doet of hij het niet merkt
	_bollen = 4
	r.houding("zeehond", "bol4")
	await r.pauze(0.7)
	r.stap("brief")
	var p := r.spul("envelop_hotel#dicht", Vector2(160, 322), 40.0)
	r.hoor("plak", -6.0)
	await r.pak("post", Rect2(138, 298, 44, 32), [], p)
	if is_instance_valid(p): p.queue_free()
	await r.lees("zeehond4")
	if not r.op_plek(): return
	r.stap("reiger")
	r.zet("reiger", Vector2(-20, 344), 0, "", 0.0, "reiger@lintje")
	await r.loop("reiger", Vector2(192, 312), 3.2, 3)
	if not r.op_plek(): return
	r.vrij("reiger", func() -> void:                              # het lintje draait om, en gauw weer terug
		r.hoor("zwiep", -10.0)
		r.even_bord("voor de|burgemeester", Vector2(192, 262), 1.1))
	var v := r.spul("advertentie#recht", Vector2(236, 312), 30.0)
	r.hoor("plak")
	r.punt("vel", Vector2(236, 302))
	await r.pak("verklaring", Rect2(214, 288, 44, 40), [], v)
	await r.lees("stadhuis5")
	await r.zeg("het_stond_er")
	if not r.op_plek(): return
	r.stap("papieren")
	await r.vlieg_in("enzo", Vector2(102, 170), Vector2(60, -120), 1.1, 0)
	await r.zeg("nog_twee")
	for id: String in ["notulen", "opsteker"]:
		if not r.op_plek(): return
		var q := r.spul("spul_briefje", Vector2(84, 326), 40.0)
		r.hoor("plak", -8.0)
		await r.pak("post", Rect2(64, 298, 40, 34), [], q)
		if is_instance_valid(q): q.queue_free()
		await r.lees(id)

func _nagaan(van: int) -> void:
	if r.gestopt: return
	r.stap("nagaan")
	if van > 1: await r.begin("pontkade", {}, _zet)
	r._wacht = {"soort": "lees", "wat": "nagaan"}
	var u: Dictionary = await Hoofd.nu.vraag("nagaan")
	r._wacht = {"soort": "", "wat": ""}
	Staat.onthoud("nagegaan", u.get("bakken", []))
	if not r.op_plek(): return
	r.stap("nageteld")                                            # er wordt een briefje bezorgd, in blokletters, elke regel even lang
	r.hoor("plof", -8.0)
	var p := BrugOchtend.Papiertje.maak("rood")
	p.position = Vector2(150, 322)
	p.z_index = 3000
	r.wereld.toneel().add_child(p)
	await r.pak("briefje", Rect2(130, 304, 42, 32), [], p)
	if is_instance_valid(p): p.queue_free()
	await r.lees("huib3")

func _bureau() -> Dictionary:
	r.stap("bureau")
	var b := await r.bureau({"dag": "woensdag", "stukken": Regie.stukken_tot(12), "foto": "brood", "nu": "krant"})
	if not r.op_bureau(): return {}
	for f: String in ["lintje", "lantaarn", "zaal"]: b.geef_foto(f)
	b.zeg("morgen")
	return await r.druk("12", [[16.0, "schaar"], [16.0, "knip_veeg"], [16.0, "trek_maar"]])
