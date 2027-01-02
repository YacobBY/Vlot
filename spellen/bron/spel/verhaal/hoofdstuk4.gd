# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstuk 4: De hele foto. Meeuw geeft toe dat hij hem heeft bijgesneden. Je schuift zelf het kader over de hele foto, en kiest wat er morgen in de krant komt.
## De tekst staat in verhalen/uitgeschreven/bron-1.md. ?vanaf=2 begint bij de grote foto, ?vanaf=3 aan het bureau.
var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	var van := r.van()                                           # de delen: 1 de boot, 2 de uitsnede, 3 het bureau, 4 de ochtend
	if van <= 2:
		r.deel(van)
		await _boot(van)
	var krant := await r.krant_van(3, "4", _bureau)
	if r.gestopt or krant.is_empty(): return
	r.stap("ochtend")
	await r.ochtend(krant, "verder")
	await r.zeg("wie_kent_tak")
	await r.klaar()

func _boot(van: int) -> void:
	r.stap("boot")
	await r.begin("gracht", {"avond": true}, func() -> void:
		for d: String in ["boomstam", "hekken", "knuffel", "meeuw", "kraam", "fotos"]: r.toon(d, false)
		r.zet("enzo", Vector2(196, 196), 3))
	_druppel()
	r.vrij("bult", func() -> void:
		r.hoor("plonsje_2", -6.0)
		r.wereld.speel_grapje("bult"))
	if van <= 1:
		await r.pauze(1.2)
		await r.pak("raampje", Rect2(214, 196, 40, 36), ["klop_maar"])
		r.hoor("hout" if Geluid.bestaat("hout") else "tik")
		if not r.op_plek(): return
		r.zet("meeuw", Vector2(212, 250), 3, "", 8.0)
		await r.zeg("gesloten")
		r.stap("kaartje")
		if not r.op_plek(): return
		var b := Bordje.maak("Wat zag|je echt?", "wit", 0.0)
		b.position = Vector2(110, 322)
		b.z_index = 3000
		r.wereld.toneel().add_child(b)
		await r.pak("kaartje", Rect2(76, 288, 70, 38), [], b)
		if is_instance_valid(b): b.queue_free()
		await r.zeg("niet_hier")
		r.haal_weg("meeuw")
		r.haal_weg("enzo")
		r.hoor("luikje_dicht")
		await r.pauze(1.6)
		r.hoor("luikje_open")
		r.zet("enzo", Vector2(196, 196), 3)
		await r.zeg("alles_opgeschreven")
		await r.lees("gesprek")
		if not r.op_plek(): return
		r.zet("meeuw", Vector2(176, 322), 3)
		r.raakvlak("kaars", Rect2(214, 196, 40, 36), func() -> void:
			r.hoor("poef", -8.0)
			r.zeg("waar_is_mijn_pen"))
		r.spul("fotorol#dicht", Vector2(146, 322), 30.0)
		r.stap("rol")
		await r.zeg(["twee_munten", "laat_maar"])
	r.stap("uitsnede")
	if r.gestopt: return
	r.deel(2)
	r._wacht = {"soort": "lees", "wat": "uitsnede"}
	r.hoor("papier")
	var u: Dictionary = await Hoofd.nu.vraag("uitsnede", {})
	r._wacht = {"soort": "", "wat": ""}
	Staat.onthoud("uitsnede", u.get("foto", "tak"))
	if not r.op_plek(): return
	r.stap("nat")
	var nat := r.spul("spul_briefje", Vector2(178, 216), 60.0)
	await r.pak("nat", Rect2(156, 184, 44, 38), [], nat)
	await r.lees("helling")
	await r.zeg("acht_heb_ik")

## Om de paar tellen valt er een druppel in de emmer op het dek.
func _druppel() -> void:
	while r.op_plek() and not Hoofd.rust:
		r.hoor("druppel_%d" % randi_range(1, 2), -6.0)
		await r.pauze(randf_range(2.2, 3.4))

func _bureau() -> Dictionary:
	r.stap("bureau")
	var k := await r.bureau({"dag": "maandag", "stukken": Regie.stukken_tot(4), "foto": str(Staat.weet("uitsnede", "tak")), "nu": "krant"})
	if not r.op_bureau(): return {}
	k.geef_foto("bult" if Staat.weet("uitsnede", "tak") != "bult" else "tak")
	k.zeg("morgen")
	return await r.druk("4", [[16.0, "schaar"], [16.0, "knip_veeg"], [16.0, "trek_maar"]])
