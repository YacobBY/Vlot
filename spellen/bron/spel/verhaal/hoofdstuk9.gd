# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Verhaal 2, hoofdstukje 4: Het briefje. In de linkerzak van de jas zit een briefje: dinsdag, twaalf uur 's nachts. Dinsdag heeft twee keer twaalf uur 's nachts. En in het trommeltje van Siem zitten de eerste twee pogingen.
## De tekst staat in verhalen/uitgeschreven/bron-2.md. ?vanaf=2 begint bij de speld, ?vanaf=3 bij het trommeltje, ?vanaf=4 aan het bureau.
var r: Regie
var k: Redactie2
var _trommel: Sprite2D
var _papier: Array = []

func speel(regie: Regie) -> void:
	r = regie
	k = Redactie2.new(r)
	var van := r.van()                                           # de delen: 1 de zak van de jas, 2 de speld, 3 het trommeltje en de broers, 4 het bureau, 5 de ochtend
	if van <= 3:
		r.deel(van)
		await _zet()
		if van <= 1: await _zak()
		if van <= 2:
			r.deel(2)
			await _speld()
		r.deel(3)
		await _trommeltje()
		await _broers()
	var krant := await r.krant_van(4, "9", _bureau)
	if r.gestopt or krant.is_empty(): return
	r.stap("ochtend")
	await r.ochtend(krant, "verder")
	await _van_wie()
	await r.klaar()

func _zet() -> void:
	await k.begin(true, func() -> void:
		k.koorden()
		k.jas(true)
		_trommel = r.spul("trommel#dicht", Vector2(112, 214), 60.0), Redactie2.BORD)

func _zak() -> void:
	r.stap("zak")
	if not r.op_plek(): return
	r.haal_raak("jas")
	await r.pauze(0.7)
	for i in 3:                                                   # er kraakt iets; een hoekje papier; en dan het hele briefje
		await r.pak("zak", Rect2(158, 182, 30, 32), ["kraakt"])
		if not r.op_plek() or not is_instance_valid(k.jas_): return
		r.hoor("ritsel", -4.0)
		if i < 2:
			r.wissel(k.jas_, "jas_lamp#papier%d" % (i + 1))
			await r.pauze(0.25)
	r.wissel(k.jas_, "jas_lamp")
	r.hoor("papier")
	await r.lees("briefje")

func _speld() -> void:
	if r.gestopt: return
	r.stap("speld")
	r._wacht = {"soort": "lees", "wat": "nachten"}
	await Hoofd.nu.vraag("nachten", {"hoe": "speld"})
	r._wacht = {"soort": "", "wat": ""}

## Het elastiekje is losgeschoten. Drie papiertjes, in de volgorde waarin ze liggen.
func _trommeltje() -> void:
	r.stap("trommel")
	if not r.op_plek() or not is_instance_valid(_trommel): return
	r.punt("trommel", Vector2(112, 202))
	r.hoor("klots_1", -6.0)
	await r.zeg("trommel_vergeten")
	await r.pak("trommel", Rect2(90, 184, 46, 36), [], _trommel)
	if not r.op_plek(): return
	r.wissel(_trommel, "trommel#open")
	r.hoor("klik")
	var t: Array = Vel.stukken()["pogingen"]["tekst"]
	for i in 3:
		if not r.op_plek(): return
		var p := BrugOchtend.Papiertje.maak("wit")
		p.position = Vector2(144 + i * 24, 210)
		p.z_index = r.wereld.laag(Vector2(150, 270))
		r.wereld.toneel().add_child(p)
		_papier.append(p)
		r.stap("poging%d" % (i + 1))
		r.hoor("plak", -8.0)
		await r.pak("papiertje", Rect2(p.position.x - 16, 194, 32, 30), [], p)
		await r.lees("pogingen", {"soort": "siem", "tab": "", "tekst": [t[i * 2], t[i * 2 + 1]]})
	Staat.heeft_gelezen("pogingen")

## Ze komen allebei halen wat van hen is. Het kind houdt ze hetzelfde briefje voor.
func _broers() -> void:
	if not r.op_plek(): return
	r.stap("siem")
	k.koord["blauw"].trek()
	r.hoor("belletje", -4.0)
	await r.pauze(0.6)
	await k.komt("siem", "", 3.4)
	r.houding("siem", "schrik")
	await r.pauze(0.7)
	r.houding("siem", "")
	await k.geef("briefje", "", "spul_briefje")
	await r.pauze(0.5)
	await r.zeg(["dat_is_van_mij", "wat_is_onduidelijk"])
	if not r.op_plek(): return
	await r.loop("siem", Vector2(112, 300), 1.3, 1)
	if is_instance_valid(_trommel): _trommel.queue_free()
	r.hoor("klots_2", -6.0)
	k.wordt("siem", "", "trommel")
	await k.gaat("siem", 2.8)                                     # de papiertjes laat hij liggen
	if not r.op_plek(): return
	r.stap("huib")
	await r.pauze(0.6)
	k.koord["rood"].trek()
	r.hoor("bel", -4.0)
	await r.pauze(0.6)
	await k.komt("huib", "", 3.4)
	await k.geef("briefje", "", "spul_briefje")
	await r.zeg(["lag_om_elf_uur", "zestig_minuten"])
	if not r.op_plek(): return
	await r.loop("huib", Vector2(140, 298), 1.9, 1)
	if is_instance_valid(k.jas_): k.jas_.queue_free()
	if is_instance_valid(k.schaduw): k.schaduw.queue_free()
	r.haal_raak("schaduw")
	r.hoor("hout", -6.0)
	k.wordt("huib", "omlaag", "jas")                             # hij kijkt naar de papiertjes, lang. Hij zegt er niets over
	await r.pauze(2.6)
	r.houding("huib", "")
	await k.gaat("huib", 3.2)
	await r.pauze(0.5)

func _bureau() -> Dictionary:
	r.stap("bureau")
	var b := await r.bureau({"dag": "woensdag", "stukken": Regie.stukken_tot(9), "foto": "briefje", "nu": "krant"})
	if not r.op_bureau(): return {}
	for f: String in ["nachten", "jas"]: b.geef_foto(f)
	b.zeg("morgen")
	return await r.druk("9", [[16.0, "schaar"], [16.0, "knip_veeg"], [16.0, "trek_maar"]])

func _van_wie() -> void:
	if r.gestopt: return
	r.stap("van_wie")
	await k.begin(true)
	if not r.op_plek(): return
	r.zet("enzo", Vector2(96, 42), 0)                             # hij hangt voor het prikbord, en draait zijn kop van links naar rechts
	for i in 4:
		await r.pauze(0.5)
		if r.op_plek() and r.wereld.dier("enzo") != null: r.wereld.dier("enzo").kijkt = 3 if i % 2 == 0 else 0
	await r.zeg("van_wie")
