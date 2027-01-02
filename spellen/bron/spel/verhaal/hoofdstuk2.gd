# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstuk 2: Vol. Het hotel zit vol, en iedereen bedankt je. In het havenboek staat dat er dinsdag een boomstam is losgeraakt: dat kan niet allebei. De draad.
## De tekst staat in verhalen/uitgeschreven/bron-1.md. ?vanaf=2 begint bij het prikbord, ?vanaf=3 aan het bureau.
## Het gerucht met de zes mussen: schermen/mussen/mussen.gd.
const KNIPSELS := [
	{"id": "foto", "soort": "foto", "van": "Meeuw", "tekst": "Volgens mij is het een beest."},
	{"id": "havenboek", "soort": "boek", "van": "havenboek", "tekst": "Bij de houtkade is een boomstam losgeraakt. Dreef de gracht in. Niet meer gezien."},
	{"id": "stadhuis", "soort": "stadhuis", "van": "stadhuis, toen", "tekst": "geen reden om aan te nemen dat er iets in de gracht ligt"},
	{"id": "krat", "soort": "krat", "van": "zonder naam", "tekst": "Er zit niks in."},
	{"id": "hotel", "soort": "brief", "van": "hotel", "tekst": "een bult in het water"},
	{"id": "stadhuis2", "soort": "stadhuis", "van": "stadhuis, nu", "tekst": "Wat er in het water ligt, ligt daar met medeweten van het stadhuis."}]
const PAREN := [{"a": "foto", "b": "havenboek", "vraag": "Beest of boomstam?"}, {"a": "stadhuis", "b": "stadhuis2", "vraag": "Ligt er nu iets of niet?"}, {"a": "krat", "b": "hotel", "vraag": "Niks of iets?"},
	{"a": "krat", "b": "foto", "vraag": "Niks of iets?"}, {"a": "stadhuis", "b": "hotel", "vraag": "Ligt er nu iets of niet?"}, {"a": "stadhuis", "b": "foto", "vraag": "Ligt er nu iets of niet?"}]      # zoals in de tabel van de schrijver: ook de visser en de eerste verklaring tegen de foto
const BIJTEN := [["krat", "havenboek"], ["krat", "stadhuis2"], ["stadhuis", "havenboek"]]      ## spreken elkaar ook tegen: de draad blijft hangen, met een leeg kaartje
var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	var van := r.van()                                           # de delen: 1 de hal, 2 het prikbord, 3 het bureau, 4 de ochtend
	if van <= 1:
		r.deel(1)
		await _hal()
	if van <= 2:
		r.deel(2)
		await _prikbord()
	var krant := await r.krant_van(3, "2", _bureau)
	if r.gestopt or krant.is_empty(): return
	r.stap("ochtend")
	await r.ochtend(krant, "verder")
	await r.zeg("pont_ligt")
	await r.klaar()

func _hal() -> void:
	r.stap("hal")
	await r.begin("hotelhal", {}, func() -> void:
		r.beeld("sleutels", "sleutels#weg")
		r.beeld("koffers", "koffers#berg")
		r.zet_op("zeehond", "zeehond")
		r.spul("kroonluchter#0", Vector2(126, 40)).z_index = 2400
		r.zet("enzo", Vector2(127, 44), 0).z_index = 2401
		r.vrij("bel", ["bel_1", "bel_2", "bel_3"])
		r.raakvlak("sleutelbord", Rect2(194, 94, 62, 50), func() -> void: r.even_bord("bezemkast|(bezet)", Vector2(216, 128))))      # er hangt nog een kaartje aan het laatste haakje
	await r.pauze(0.7)
	r.doe("zeehond", "juich", 800)
	r.hoor("ting")
	await r.zeg(["welkom", "gastenboek"])
	var boek := r.spul("boek_gasten#dicht", Vector2(222, 206), 60.0)
	await r.pak("gastenboek", Rect2(196, 184, 52, 36), ["bladert_u"], boek)
	r.wissel(boek, "boek_gasten#open")
	await r.lees("gastenboek")
	if not r.op_plek(): return
	r.stap("folder")
	r.hoor("blaadjes")
	var folder := r.spul("folder", Vector2(250, 208), 62.0)
	if not Hoofd.rust:
		var naar := folder.position
		folder.position = naar + Vector2(-210, -60)
		var t := folder.create_tween()
		t.tween_method(func(g: float) -> void: folder.position = (naar + Vector2(-210, -60)).lerp(naar, g) + Vector2(0, sin(g * 9.0) * 12.0 * (1.0 - g)), 0.0, 1.0, 1.1)
		await t.finished
	await r.pak("folder", Rect2(236, 196, 34, 34), [], folder)
	await r.lees("friet")
	if not r.op_plek(): return
	if is_instance_valid(folder): folder.queue_free()
	r.stap("reiger")
	await r.vlieg_in("reiger", Vector2(106, 306), Vector2(-120, 40), 1.0, 1)
	r.hoor("plak")
	var vel := r.spul("spul_briefje", Vector2(70, 150), 200.0)
	if vel != null:
		vel.scale = Vector2(1.9, 1.9)
		vel.position -= Vector2(9, 8)
	r.doe("reiger", "kijk", 900)
	await r.pak("vel", Rect2(50, 124, 40, 40), [], vel)
	await r.lees("stadhuis2")
	if not r.op_plek(): return
	r.haal_weg("reiger")
	r.stap("gerucht")                                            # zes mussen op de rand van de luifel, en een lege plek
	await r.zeg("derde_plek")
	if r.gestopt: return
	r._wacht = {"soort": "lees", "wat": "gerucht"}
	var g: Dictionary = await Hoofd.nu.vraag("mussen")
	r._wacht = {"soort": "", "wat": ""}
	var erna: String = {"ving": "geen_beest_in_koffer", "eend": "kwam_niet_ver", "was": "strikt_genomen"}.get(str(g.get("keuze", "")), "")
	if erna != "" and Zinnen.alle().has(erna): await r.zeg(erna)
	if not r.op_plek(): return
	r.stap("havenboek")
	await r.zeg("voor_de_pont")
	var haven := r.spul("boek_haven#dicht", Vector2(250, 207), 62.0)
	await r.pak("havenboek", Rect2(230, 184, 40, 38), ["voor_de_pont"], haven)
	await r.lees("havenboek")

func _prikbord() -> void:
	r.stap("draad")
	var gevonden := await r.draad({"knipsels": KNIPSELS, "paren": PAREN, "bijten": BIJTEN, "nodig": "Beest of boomstam?"}, "rode_draad")
	Staat.onthoud("vragen", gevonden.map(func(p: Dictionary) -> String: return p["vraag"]))

func _bureau() -> Dictionary:
	r.stap("bureau")
	var k := await r.bureau({"dag": "vrijdag", "stukken": Regie.stukken_tot(2), "foto": "bult", "nu": "krant"})
	if not r.op_bureau(): return {}
	for f: String in ["hotel", "kraam"]: k.geef_foto(f)
	k.zeg("morgen")
	return await r.druk("2", [[16.0, "schaar"], [16.0, "knip_veeg"], [16.0, "trek_maar"]])
