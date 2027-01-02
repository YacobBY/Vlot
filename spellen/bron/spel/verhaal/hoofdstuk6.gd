# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Verhaal 2, hoofdstukje 1: Twee dagboeken. Twee broers brachten elk hun dagboek naar de krant. Allebei schreven ze dezelfde zin: dinsdagnacht tot de ochtend op de brug gewacht, hij is niet gekomen.
## De tekst staat in verhalen/uitgeschreven/bron-2.md. ?vanaf=2 begint bij de twee bladzijden, ?vanaf=3 bij het prikbord, ?vanaf=4 aan het bureau.
const ZIN := "Dinsdagnacht tot de ochtend op de brug gewacht. Hij is niet gekomen."
const KNIPSELS := [
	{"id": "huib", "soort": "huib", "van": "Huib, bladzijde 41", "tekst": ZIN}, {"id": "siem", "soort": "siem", "van": "Siem, bij het lint", "tekst": ZIN},
	{"id": "knopen", "soort": "huib", "van": "Huib", "tekst": "Ik heb hem vastgelegd. Twee knopen."}, {"id": "boot", "soort": "siem", "van": "Siem", "tekst": "Het ging om een boot, al ging het natuurlijk niet om een boot."}]
const PAREN := [{"a": "huib", "b": "siem", "vraag": "Wie stond er echt?"}]
var r: Regie
var k: Redactie2
var _stuk := {}

func speel(regie: Regie) -> void:
	r = regie
	k = Redactie2.new(r)
	var van := r.van()                                           # de delen: 1 de pakjes, 2 de twee bladzijden, 3 het prikbord, 4 het bureau, 5 de ochtend
	if van <= 1:
		r.deel(1)
		await _pakjes()
	if van <= 2:
		r.deel(2)
		await _naast()
	if van <= 3:
		r.deel(3)
		await _prikbord()
	var krant := await r.krant_van(4, "6", _bureau)
	if r.gestopt or krant.is_empty(): return
	r.stap("ochtend")
	await r.ochtend(krant, "verder")
	await _bel()
	await r.klaar()

func _pakjes() -> void:
	r.stap("pakjes")
	var rood: Sprite2D
	var blauw: Sprite2D
	await k.begin(false)
	if not r.op_plek(): return
	rood = r.spul("pakje_rood", Vector2(118, 214), 60.0)
	blauw = r.spul("pakje_blauw", Vector2(204, 214), 60.0)
	_stuk = {"rood": rood, "blauw": blauw}
	r.punt("pakjes", Vector2(160, 204))
	r.raakvlak("raam", Rect2(206, 40, 62, 120), _uit_het_raam)
	await r.pauze(0.8)
	await r.zeg("twee_op_de_trap")
	r.opdracht_straks("Maak een pakje open.")                    # de balk was hier leeg: je zag alleen twee gloeiende rondjes
	var eerst := await r.kies({"rood": [Rect2(92, 184, 52, 38), rood], "blauw": [Rect2(178, 184, 52, 38), blauw]}, [
		func() -> void:                                            # het rode touw springt los
			r.hoor("draad_slap", -6.0)
			if is_instance_valid(rood): rood.create_tween().tween_property(rood, "rotation", 0.0, 0.5).from(0.25).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT),
		func() -> void:                                            # Enzo laat zich zakken, en ruikt aan het blauwe
			var e: Node2D = r.wereld.dier("enzo")
			if e != null: e.create_tween().tween_property(e, "position", e.position + Vector2(24, 26), 0.6)])
	r.opdracht_weg()
	for kl: String in [eerst, "blauw" if eerst == "rood" else "rood"]:
		if not r.op_plek() or kl == "": return
		if kl != eerst: await r.pak(kl, Rect2(_stuk[kl].position - Vector2(26, 30), Vector2(52, 38)), [], _stuk[kl])
		await _maak_open(kl)

func _maak_open(kl: String) -> void:
	if not r.op_plek(): return
	r.stap("open_" + kl)
	var s: Sprite2D = _stuk[kl]
	r.hoor("ritsel", -4.0)
	if not Hoofd.rust:
		var t := s.create_tween()
		t.tween_property(s, "scale", Vector2(1.18, 1.18), 0.12)
		t.tween_property(s, "scale", Vector2.ONE, 0.14)
		await t.finished
	var wie := "huib" if kl == "rood" else "siem"
	await r.lees(wie + "_brief")
	await r.lees(wie + "_blad")
	if not r.op_plek(): return
	r.haal_raak(kl)
	s.texture = Platen.plaat("bron_broers", "schrift").tex       # het pakje is leeg: er ligt nu een dagboek
	s.offset = Platen.plaat("bron_broers", "schrift").schuif
	s.modulate = Color(1.0, 0.72, 0.7) if kl == "rood" else Color(0.75, 0.85, 1.0)
	r.raakvlak("dagboek_" + kl, Rect2(s.position - Vector2(26, 28), Vector2(52, 36)), _blader.bind(wie))

## Terug- en vooruitbladeren mag: er staat nergens een datum.
var _bladzij := 0
func _blader(wie: String) -> void:
	_bladzij += 1
	r.hoor("blad")
	r.even_bord(["Leeg.", "Vastgeplakt.", "Leeg. En een|vlek van thee.", "Geen datum."][_bladzij % 4], Vector2(118 if wie == "huib" else 196, 176), 1.8)

## De brug, klein. Tik je op een raam, dan beweegt het gordijn; en dat aan de overkant ook, net iets later.
func _uit_het_raam() -> void:
	r.hoor("wapper", -12.0)
	r.even_bord("Daar. Aan elk eind|een huis.", Vector2(196, 176), 2.2)

func _naast() -> void:
	if r.gestopt: return
	r.stap("dezelfde_zin")
	if not r.op_plek():
		await k.begin(false)
		if not r.op_plek(): return
	r._wacht = {"soort": "lees", "wat": "naast"}
	await Hoofd.nu.vraag("naast", {"a": "huib_blad", "b": "siem_blad", "begin": "Dinsdagnacht", "zegt": "dezelfde_zin"})
	r._wacht = {"soort": "", "wat": ""}

func _prikbord() -> void:
	r.stap("draad")
	await r.draad({"knipsels": KNIPSELS, "paren": PAREN, "nodig": "Wie stond er echt?"})

func _bureau() -> Dictionary:
	r.stap("bureau")
	var b := await r.bureau({"dag": "vrijdag", "stukken": Regie.stukken_tot(6), "foto": "brug", "nu": "krant"})
	if not r.op_bureau(): return {}
	for f: String in ["ramen", "ruggen"]: b.geef_foto(f)
	b.zeg("morgen")
	return await r.druk("6", [[16.0, "schaar"], [16.0, "knip_veeg"], [16.0, "trek_maar"]])

## Beneden gaat de bel, twee keer, door twee verschillende poten.
func _bel() -> void:
	if r.gestopt: return
	r.stap("bel")
	await k.begin(false)
	await r.pauze(0.7)
	r.hoor("bel", -2.0)
	await r.pauze(0.9)
	r.hoor("bel", -5.0)
	await r.pauze(0.7)
	r.houding("enzo", "luistert")
	await r.zeg("allebei_beneden")
