# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Verhaal 2, hoofdstukje 3: Het weer van toen. De opa van Otter schreef elke dag op wat voor weer het was. Het kind zet de broers op een tekening, elk in een nacht: en het zijn er twee.
## De tekst staat in verhalen/uitgeschreven/bron-2.md. ?vanaf=2 begint bij het kaartje, ?vanaf=3 bij de tekening, ?vanaf=4 bij de duim van Otter, ?vanaf=5 aan het bureau.
var r: Regie
var k: Redactie2
var _kist: Sprite2D
var _lantaarn: Sprite2D
var _aan := false
var _boeken := 0

func speel(regie: Regie) -> void:
	r = regie
	k = Redactie2.new(r)
	var van := r.van()                                           # de delen: 1 de kade, 2 de schemer, 3 de tekening, 4 de duim, 5 het bureau, 6 de ochtend
	if van <= 2:
		r.deel(van)
		await _kade(van)
	if van <= 3:
		r.deel(3)
		await _tekening()
	if van <= 4:
		r.deel(4)
		await _duim()
	var krant := await r.krant_van(5, "8", _bureau)
	if r.gestopt or krant.is_empty(): return
	r.stap("ochtend")
	await r.ochtend(krant, "verder")
	await _kraakt()
	await r.klaar()

func _zet_kade(avond := false) -> void:
	r.toon("fles", false)
	r.toon("meeuwtje", false)
	r.beeld("lichtjes", "lichtjes#aan")
	r.beeld("luik", "luik#open")
	r.zet_op("otter", "bank")
	_kist = r.spul("kist_boeken", Vector2(176, 322), 6.0)
	_lantaarn = r.spul("lantaarn_kade#uit", Vector2(104, 266))
	r.raakvlak("kist", Rect2(150, 288, 54, 36), _uit_de_kist)
	r.raakvlak("lantaarn", Rect2(88, 176, 34, 90), _knip_lantaarn)
	if avond: _avond()

## Een willekeurig boek: overal hetzelfde. Een keer niet.
func _uit_de_kist() -> void:
	_boeken += 1
	r.hoor("blad", -4.0)
	var walvis := _boeken == 4
	if walvis: Staat.onthoud("walvis", true)
	r.even_bord("deel 12|Walvis. Zal wel." if walvis else "deel %d|Droog. Niks." % [3, 27, 8, 12, 19, 40][_boeken % 6], Vector2(176, 284), 2.2)

func _knip_lantaarn() -> void:
	_aan = not _aan
	r.hoor("klik", -4.0)
	r.wissel(_lantaarn, "lantaarn_kade#aan" if _aan else "lantaarn_kade#uit")
	r.even_bord("Gemaakt.|Zie De Bron.", Vector2(104, 300), 1.8)

func _avond() -> void:
	r.wereld.zet_avond(true)
	if is_instance_valid(_kist): _kist.modulate = Color(0.62, 0.65, 0.88)

func _kade(van: int) -> void:
	r.stap("kade")
	await r.begin("pontkade", {}, _zet_kade)
	if van <= 1:
		await r.pauze(0.8)
		if not r.op_plek(): return
		var b := Bordje.maak("Regende het,|of niet?", "wit", 0.0)
		b.position = Vector2(112, 326)
		b.z_index = 3000
		r.wereld.toneel().add_child(b)
		await r.pak("vraagkaart", Rect2(72, 290, 80, 38), [], b)
		await r.zeg("zeg_het_maar")
		if is_instance_valid(b): b.create_tween().tween_property(b, "scale", Vector2(1.15, 1.15), 0.15)
		await r.zeg("regende_het")
		if is_instance_valid(b): b.queue_free()
		r.houding("otter", "zit_kijk")
		await r.zeg("staat_in_het_boek")
		if not r.op_plek(): return
		for i in 5:                                                # hij zoekt op de ruggen, zonder te lezen: hij telt
			r.hoor("klots_%d" % (1 + i % 2), -14.0)
			await r.pauze(0.22)
		await r.zeg("deel_31")
		if not r.op_plek(): return
		r.stap("boek")
		var boek := r.spul("boek_haven#dicht", Vector2(134, 318), 60.0)
		r.hoor("plak")
		r.punt("boek", Vector2(134, 308))
		await r.zeg("lees_jij_2")
		await r.pak("boek", Rect2(112, 290, 46, 36), [], boek)
		await r.lees("havenboek31")
		if not r.op_plek(): return
		r.wissel(boek, "boek_haven#open")
		r.stap("knipsel")
		r.hoor("blaadjes", -6.0)
		var kn := r.spul("knipsel_oud", Vector2(92, 318), 62.0)      # er zat een vergeeld knipsel in, als boekenlegger
		if kn != null:
			kn.scale = Vector2(0.17, 0.17)
			kn.position = Vector2(92, 316)
		await r.pak("knipsel", Rect2(72, 298, 40, 34), [], kn)
		if is_instance_valid(kn): kn.queue_free()
		await r.lees("knipsel")
		if not r.op_plek(): return
		if is_instance_valid(boek): boek.queue_free()
		r.houding("otter", "")
	r.stap("schemer")
	if not r.op_plek(): return
	r.deel(2)
	_avond()
	await r.pauze(1.0)
	r.hoor("lichtjes")
	_aan = true
	r.wissel(_lantaarn, "lantaarn_kade#aan")
	await r.pauze(0.6)
	if not r.op_plek(): return
	var kaart := r.spul("tramkaart#voor", Vector2(122, 306), 62.0)
	r.hoor("glinster", -6.0)
	await r.pak("kaartje", Rect2(100, 290, 46, 28), [], kaart)
	if is_instance_valid(kaart): kaart.queue_free()
	r._wacht = {"soort": "lees", "wat": "tegenlicht"}
	await Hoofd.nu.vraag("tegenlicht", {"tekst": str(Vel.stukken()["stempel"]["tekst"][0]), "zegt": "tegen_het_licht"})
	r._wacht = {"soort": "", "wat": ""}
	Staat.heeft_gelezen("stempel")

## Terug op de redactie ligt er een grote tekening klaar voor de krant.
func _tekening() -> void:
	if r.gestopt: return
	r.stap("tekening")
	var t: Sprite2D
	await k.begin(true)
	if not r.op_plek(): return
	t = r.spul("spul_tekening", Vector2(142, 214), 60.0)
	var pop: Array = []
	for w: String in ["rood", "blauw"]:
		var s := r.spul("poppetje_" + w, Vector2(108 if w == "rood" else 178, 216), 62.0)
		s.scale = Vector2(0.55, 0.55)
		pop.append(s)
	await r.pauze(0.5)
	await r.pak("tekening", Rect2(118, 160, 50, 56), [], t)
	if r.gestopt: return
	r._wacht = {"soort": "lees", "wat": "nachten"}
	r.hoor("papier")
	await Hoofd.nu.vraag("nachten", {"hoe": "zetten"})
	r._wacht = {"soort": "", "wat": ""}
	Staat.onthoud("twee_nachten", true)

## De volgende ochtend op de kade. Hij tilt zijn duim op.
func _duim() -> void:
	if r.gestopt: return
	r.stap("duim")
	await r.begin("pontkade", {}, _zet_kade)
	await r.pauze(0.7)
	if not r.op_plek(): return
	var boek := r.spul("boek_haven#open", Vector2(134, 318), 60.0)
	r.punt("boek", Vector2(134, 308))
	r.houding("otter", "zit_kijk")
	await r.zeg("staat_ook_nog")
	await r.pak("boek", Rect2(112, 290, 46, 36), [], boek)
	await r.lees("havenboek32")
	await r.zeg("opa")

func _bureau() -> Dictionary:
	r.stap("bureau")
	var b := await r.bureau({"dag": "dinsdag", "stukken": Regie.stukken_tot(8), "foto": "nachten", "nu": "krant"})
	if not r.op_bureau(): return {}
	for f: String in ["regen", "helder", "boot"]: b.geef_foto(f)
	if Staat.weet("walvis", false): b.geef_strook("boek", ["walvis", "zal", "wel"])      # uit deel 12
	b.zeg("morgen")
	return await r.druk("8", [[16.0, "schaar"], [16.0, "knip_veeg"], [16.0, "trek_maar"]])

## De jas hangt nog aan de lamp. Als de pers draait, trilt hij mee.
func _kraakt() -> void:
	if r.gestopt: return
	r.stap("kraakt")
	await k.begin(true, func() -> void: k.jas(true), Redactie2.BORD)
	await r.pauze(0.5)
	r.hoor("pers", -6.0)
	r.wereld.speel_grapje("pers")
	if is_instance_valid(k.jas_) and not Hoofd.rust:
		var x := k.jas_.position.x
		var t := k.jas_.create_tween()
		for i in 14: t.tween_property(k.jas_, "position:x", x + (1.0 if i % 2 == 0 else -1.0), 0.07)
		t.tween_property(k.jas_, "position:x", x, 0.07)
	await r.pauze(1.0)
	r.hoor("ritsel", -8.0)
	r.houding("enzo", "luistert")
	await r.zeg("kraakt")
