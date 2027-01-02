# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstuk 3: De overkant. Otter vaart niet meer, want hij is bang. Aan de overkant is het brood op. En de advertentie van Meeuw is wel erg recht geschreven: veeg langs de kantlijn.
## De tekst staat in verhalen/uitgeschreven/bron-1.md. ?vanaf=2 begint bij het prikbord, ?vanaf=3 aan het bureau.
const KNIPSELS := [
	{"id": "foto", "soort": "foto", "van": "Meeuw, achterkant foto", "tekst": "Volgens mij is het een beest."},
	{"id": "wulp", "soort": "behang", "van": "weduwe Wulp", "tekst": "Ik zeg niet dat u bang bent."},
	{"id": "advertentie", "soort": "advertentie", "van": "Meeuw, de eerste letters", "tekst": "HET IS EEN TAK"},
	{"id": "bakker", "soort": "plank", "van": "de bakker", "tekst": "Wie ze brengt mag er één houden."},
	{"id": "havenboek2", "soort": "boek", "van": "havenboek", "tekst": "Touwen nagekeken. Drie keer."},
	{"id": "school", "soort": "schrift", "van": "de school", "tekst": "Joris zegt altijd een haai."}]
const PAREN := [{"a": "foto", "b": "advertentie", "vraag": "Wat zag je echt?"}, {"a": "wulp", "b": "havenboek2", "vraag": "Waarom vaart de pont niet?"}]
var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	var van := r.van()                                           # de delen: 1 de kade, 2 het prikbord, 3 het bureau, 4 de ochtend
	if van <= 1:
		r.deel(1)
		await _kade()
	if van <= 2:
		r.deel(2)
		await _prikbord()
	var krant := await r.krant_van(3, "3", _bureau)
	if r.gestopt or krant.is_empty(): return
	r.stap("ochtend")
	await r.ochtend(krant, "verder")
	await r.zeg("meeuw_thuis")
	await r.klaar()

func _kade() -> void:
	r.stap("kade")
	var manden: Array = []
	await r.begin("pontkade", {}, func() -> void:
		r.toon("fles", false)
		r.toon("meeuwtje", false)
		r.beeld("lichtjes", "lichtjes#uit")
		r.beeld("luik", "luik#open")
		r.zet_op("otter", "bank", "sip", "otter@petaf")            # met zijn pet in zijn handen
		manden = [r.spul("mand_hoog#dicht", Vector2(150, 258)), r.spul("mand#dicht", Vector2(112, 264))]
		r.spul("touwen#3", Vector2.ZERO).z_index = r.wereld.laag(Vector2(135, 240))      # drie touwen waar er anders een zit
		r.spul("advertentie#recht", Vector2(236, 312), 30.0)
		r.vrij("luik", func() -> void:
			r.spul("friet#groen", Vector2(84, 196), 60.0)
			if r.wereld.dier("enzo") != null: r.zeg("friet")
			else: r.hoor("pruttel"))
		r.raakvlak("laatste_huis", Rect2(206, 78, 64, 34), func() -> void:      # in een raam aan de overkant gaat een lichtje aan, en weer uit
			r.beeld("lichtjes", "lichtjes#aan")
			r.hoor("lichtjes", -8.0)
			await r.pauze(1.4)
			r.beeld("lichtjes", "lichtjes#uit")))
	await r.pauze(0.8)
	await r.zeg("vaar_niet")
	r.stap("kaartje")                                            # het kaartje van de draad hangt aan Otters bank
	var b := Bordje.maak("Beest of|boomstam?", "wit", 0.0)
	if not r.op_plek(): return
	b.position = Vector2(150, 318)
	b.z_index = 3000
	r.wereld.toneel().add_child(b)
	await r.pak("kaartje", Rect2(112, 284, 76, 38), [], b)
	if is_instance_valid(b): b.queue_free()
	await r.zeg(["lees_maar_voor", "beest_of_boomstam", "boomstam_schreef_ik", "toen_zei_de_stad", "komt_hier_uit"])
	r.stap("boek")
	var boek := r.spul("boek_haven#open", Vector2(168, 300), 50.0)
	await r.pak("havenboek", Rect2(146, 280, 44, 36), [], boek)
	await r.lees("havenboek2")
	if not r.op_plek(): return
	r.stap("brieven")
	await r.vlieg_in("enzo", Vector2(102, 170), Vector2(60, -120), 1.2, 0)
	await r.zeg("van_de_overkant")
	r.hoor("papier")
	var brief := r.spul("spul_briefje", Vector2(84, 322), 40.0)
	await r.zeg("lees_jij")
	await r.pak("brieven", Rect2(64, 292, 42, 36), ["lees_jij"], brief)
	await r.lees("wulp")
	if r.op_plek(): r.doe("otter", "kijk", 1200)
	await r.lees("school")
	if not r.op_plek(): return
	r.zet_op("otter", "bank", "", "otter@pont")                  # hij zet zijn pet op. Hij zet hem weer af
	await r.zeg("negen_kruimels")
	if r.op_plek(): r.zet_op("otter", "bank", "sip", "otter@petaf")
	r.stap("brood")
	await r.pak("brood", Rect2(92, 228, 80, 44), [])
	for m: Sprite2D in manden: if is_instance_valid(m): r.wissel(m, "mand_hoog#open" if m == manden[0] else "mand#open")
	await r.lees("bakker")
	if not r.op_plek(): return
	r.stap("advertentie")
	r.hoor("vleugels")
	await r.pak("vel", Rect2(214, 292, 44, 42), [])
	await r.kantlijn("advertentie", str(Vel.los()["eerste_letters"]), "kantlijn")
	if not r.op_plek(): return
	await r.zeg(["een_tak", "zegt_hij"])

func _prikbord() -> void:
	r.stap("draad")
	var gevonden := await r.draad({"knipsels": KNIPSELS, "paren": PAREN, "bijten": [["school", "advertentie"]], "nodig": "Wat zag je echt?"}, "rode_draad")
	if gevonden.any(func(p: Dictionary) -> bool: return p["vraag"] == "Waarom vaart de pont niet?"): Staat.onthoud("otter_bang", true)

func _bureau() -> Dictionary:
	r.stap("bureau")
	var k := await r.bureau({"dag": "zaterdag", "stukken": Regie.stukken_tot(3), "foto": "bult", "nu": "krant"})
	if not r.op_bureau(): return {}
	for f: String in ["pont", "overkant"]: k.geef_foto(f)
	k.geef_strook("advertentie", Array(str(Vel.los()["eerste_letters"]).to_lower().split(" ")))      # wat de eerste letters zeiden
	k.zeg("morgen")
	return await r.druk("3", [[16.0, "schaar"], [16.0, "knip_veeg"], [16.0, "trek_maar"]])
