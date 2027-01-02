# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Verhaal 2, hoofdstukje 5: Wat zet je in de krant? De pers is warm, en er ligt een map. Het kind kiest wat het eerst gebeurt: de broers, of de stad. Daarna een advertentie in twee handschriften, en het tweede stiftgedicht.
## De tekst staat in verhalen/uitgeschreven/bron-2.md. ?vanaf=2 begint bij de map op de brug, ?vanaf=4 bij de advertentie, ?vanaf=6 bij de stift, ?vanaf=7 bij de krant op de mat.
var r: Regie
var k: Redactie2
var _huib: BrugOchtend.Broertje
var _siem: BrugOchtend.Broertje

func speel(regie: Regie) -> void:
	r = regie
	k = Redactie2.new(r)
	var van := r.van()                                           # de delen: 1 de post, kiezen (en de map vullen), 2 op de brug, of het eerste bureau, 3 de ochtend van die krant en de nacht, 4 de advertentie en het tweede bureau, 5 de ochtend, 6 het stiftgedicht, 7 de krant op de mat
	var eerst := str(Staat.weet("eerst10", "map"))               # wat het kind koos, voor wie daarna ophield
	if van <= 1:
		r.deel(1)
		eerst = await _kies()
		if r.gestopt or eerst == "": return
		Staat.onthoud("eerst10", eerst)
		if eerst == "map": await _vul_map()
	if r.gestopt: return
	if van <= 3:
		if eerst == "map":
			r.deel(2)
			await _op_de_brug()
		else:
			var krant := await r.krant_van(2, "10", _bureau.bind("vrijdag", false), "vrijdag")
			if r.gestopt or krant.is_empty(): return
			r.stap("ochtend")
			await r.ochtend(krant, "verder")
			await _uit_het_raam(krant)
	if r.gestopt: return
	if van <= 5:
		var krant := await r.krant_van(4, "10", func() -> Dictionary:
			await _gevraagd()
			return await _bureau("maandag", true), "maandag")
		if r.gestopt or krant.is_empty(): return
		r.stap("ochtend2")
		await r.ochtend(krant, "verder")
	if r.gestopt: return
	if van <= 6:
		r.deel(6)
		await _stift()
	r.deel(7)
	await _op_de_mat()
	await r.klaar()

# ------------------------------------------------------------------ de map of de pers

func _kies() -> String:
	r.stap("post")
	var post: Sprite2D
	var map_: Sprite2D
	await k.begin(true)
	if not r.op_plek(): return ""
	r.raakvlak("raam", Rect2(206, 40, 62, 120), func() -> void: r.even_bord("Aan elk eind|staat er een.", Vector2(200, 176), 2.2))
	await r.pauze(0.6)
	r.hoor("plof", -8.0)
	post = r.spul("spul_briefje", Vector2(112, 216), 60.0)
	await r.pak("post", Rect2(92, 192, 40, 32), [], post)
	await r.lees("moeder2")                                       # een losse bladzijde, door Huib onder de deur geschoven
	if Staat.weet("knoop_gevraagd", false):                       # alleen wie het vroeg, krijgt antwoord
		if not r.op_plek(): return ""
		r.stap("zonder_naam")
		await r.pak("post", Rect2(92, 192, 40, 32), [], post)
		await r.lees("zonder_naam")
	if not r.op_plek(): return ""
	if is_instance_valid(post): post.queue_free()
	r.stap("kiezen")
	map_ = r.spul("map#dicht", Vector2(154, 214), 60.0)
	r.punt("map", Vector2(154, 204))
	r.hoor("plak")
	await r.zeg("map_of_pers")
	r.opdracht_straks("De map, of de pers?")
	var wat := await r.kies({"map": [Rect2(126, 190, 56, 32), map_], "pers": [Rect2(24, 150, 66, 120), null]}, [
		func() -> void:                                            # de map klapt open en dicht
			for b: String in ["open", "dicht"]:
				if is_instance_valid(map_): r.wissel(map_, "map#" + b)
				r.hoor("klots_1", -12.0)
				await r.pauze(0.4),
		func() -> void: r.hoor("hendel", -10.0)])
	r.opdracht_weg()
	if is_instance_valid(map_): map_.queue_free()
	return wat

## Alles wat op het bord hangt gaat in de map, en de draden gaan mee.
func _vul_map() -> void:
	if not r.op_plek(): return
	r.stap("map")
	var map_ := r.spul("map#open", Vector2(150, 216), 60.0)
	r.hoor("klik")
	r.beeld("prikbord", "prikbord#leeg")
	await r.zeg("map_in")
	var dingen := [["schrift", Vector2(52, 76)], ["tramkaart#achter", Vector2(104, 62)], ["boek_haven#dicht", Vector2(66, 126)], ["spul_briefje", Vector2(150, 112)], ["spul_tekening2", Vector2(168, 84)]]
	var s: Array = []
	for d: Array in dingen:
		if not r.op_plek(): return
		var q := r.spul(d[0], d[1], 200.0)
		s.append(q)
	for i in dingen.size():
		if not r.op_plek(): return
		var p: Vector2 = dingen[i][1]
		await r.pak("knipsel", Rect2(p - Vector2(24, 24), Vector2(48, 40)), [], s[i])
		if not r.op_plek(): return
		r.hoor("draad", -10.0)
		if not Hoofd.rust:
			var t: Tween = s[i].create_tween().set_parallel()
			t.tween_property(s[i], "position", Vector2(150, 210), 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_property(s[i], "scale", (s[i] as Sprite2D).scale * 0.6, 0.35)
			await t.finished
		if is_instance_valid(s[i]): s[i].queue_free()
		r.hoor("plak", -8.0)
	r.wissel(map_, "map#dicht")
	r.hoor("klik")
	await r.pauze(0.6)

# ------------------------------------------------------------------ de brug bij nacht

func _nacht(raam: bool, ramen: String) -> void:
	await r.begin("brug", {"avond": true}, func() -> void:
		BrugOchtend.zet_brug(r, ramen, "aan", raam)
		_huib = BrugOchtend.Broertje.maak("huib")
		_siem = BrugOchtend.Broertje.maak("siem")
		for b: BrugOchtend.Broertje in [_huib, _siem]: r.wereld.toneel().add_child(b))

## De lantaarn: tik erop, en hij flikkert. Ze kijken allebei omhoog, tegelijk, en dan naar elkaar, en dan gauw naar het water.
var _kijkt := false
func _lantaarn() -> void:
	if _kijkt: return
	_kijkt = true
	var hier := _huib
	for b: String in ["zwak", "aan", "zwak", "aan"]:
		if not r.op_plek(): return
		r.beeld("lantaarn", "lantaarn#" + b)
		await r.pauze(0.1)
	if not is_instance_valid(hier): return
	var was := [_huib.houding, _siem.houding]
	for h: String in ["omhoog", "naar", "water"]:
		if not is_instance_valid(hier): return
		_huib.houding = h
		_siem.houding = h
		await r.pauze(0.9)
	if not is_instance_valid(hier): return
	_huib.houding = was[0]
	_siem.houding = was[1]
	_kijkt = false

func _op_de_brug() -> void:
	if r.gestopt: return
	r.stap("brug")
	await _nacht(false, "ll")
	if not r.op_plek(): return
	_huib.houding = "weg"
	_siem.houding = "weg"
	var e := r.zet("enzo", Vector2(135, 232), 0, "luistert")      # Enzo hangt onder de brug, en een oor is twee keer zo groot
	if e != null: e.scale = Vector2(0.62, 0.62)
	if e != null: e.position = Vector2(135, 268)
	await r.pauze(1.2)
	await r.pak("leuning", Rect2(108, 168, 54, 40), ["midden_op_de_brug"])
	if not r.op_plek(): return
	r.toon("map", true)
	r.beeld("map", "map")
	r.hoor("plak")
	r.stap("stil")
	await r.pauze(3.0)                                            # lang niets
	if not r.op_plek(): return
	_huib.houding = "naar"
	await r.pauze(1.2)
	for i in [1, 2]: if r.op_plek(): await _huib.loop(i, 3.0)
	if not r.op_plek(): return
	r.hoor("klik", -4.0)                                          # het elastiek van de map
	_huib.houding = "leest"
	await r.pauze(1.2)
	_siem.houding = "naar"
	await r.pauze(1.0)
	for i in [1, 2]: if r.op_plek(): await _siem.loop(i, 2.8)
	if not r.op_plek(): return
	_siem.houding = "leest"
	r.hoor("blad", -8.0)
	await r.pauze(2.6)
	await _ze_praten()

## Dat is alles. Ze blijven staan.
func _ze_praten() -> void:
	if not r.op_plek(): return
	r.stap("vragen")
	_huib.houding = "naar"
	await r.zeg("je_had_kunnen_vragen")
	await r.pauze(0.7)
	if not r.op_plek(): return
	_siem.houding = "naar"
	await r.zeg("jij_ook")
	await r.pauze(1.0)
	if not r.op_plek(): return
	_huib.houding = "water"
	_siem.houding = "water"
	r.raakvlak("lantaarn", Rect2(120, 130, 30, 46), _lantaarn)
	if Staat.weet("strik", false): r.raakvlak("boot", Rect2(142, 250, 78, 42), func() -> void:
		r.hoor("plonsje_1", -8.0)
		r.even_bord("Twee knopen. En|iemand legde er|een derde bij.", Vector2(180, 246), 2.4))
	await r.rondkijken("verder", [], 1)

## Je drukte het eerst. De hele dag komen ze niet buiten. Pas 's nachts gaan er twee deuren open.
func _uit_het_raam(krant: Dictionary) -> void:
	if r.gestopt: return
	r.stap("nacht")
	await _nacht(true, "dd")
	if not r.op_plek(): return
	_huib.hide()
	_siem.hide()
	r.raakvlak("krantje", Rect2(30, 322, 40, 36), func() -> void: r.lees("vandaag", Tafereel.bericht("Om middernacht is de kade leeg. Op één raam na: het jouwe.", "")))
	await r.pauze(1.6)
	for z: String in ["links", "rechts"]:
		if not r.op_plek(): return
		r.hoor("deur", -10.0)
		r.beeld("raam_" + z, z + "#open")
		await r.pauze(0.8)
		var b := _huib if z == "links" else _siem
		b.show()
		b.houding = "naar"
	r._dan(func() -> void: for i in [1, 2]: if r.op_plek(): await _siem.loop(i, 3.2, "leest"))
	for i in [1, 2]: if r.op_plek(): await _huib.loop(i, 3.4, "leest")      # ze hebben allebei de krant bij zich
	await r.pauze(1.8)
	if not r.op_plek(): return
	r.stap("vragen")
	_huib.houding = "naar"
	await r.zeg("je_had_kunnen_vragen")
	await r.pauze(0.7)
	if not r.op_plek(): return
	_siem.houding = "naar"
	await r.zeg("jij_ook")
	await r.pauze(1.0)
	if not r.op_plek(): return
	_huib.houding = "omhoog"                                      # dan kijken ze omhoog, naar het raam van de redactie. Ze zeggen niets tegen jou
	await r.pauze(0.8)
	if not r.op_plek(): return
	_siem.houding = "omhoog"
	r.raakvlak("lantaarn", Rect2(120, 130, 30, 46), _lantaarn)
	await r.pauze(2.0)
	await r.rondkijken("verder", [], 1)

# ------------------------------------------------------------------ een paar dagen later

func _gevraagd() -> void:
	if r.gestopt: return
	r.stap("gevraagd")
	await k.begin(false)
	await r.pauze(0.5)
	if not r.op_plek(): return
	r.hoor("plof", -8.0)
	var p := r.spul("advertentie#recht", Vector2(52, 322), 40.0)
	await r.pak("post", Rect2(30, 292, 46, 38), [], p)
	await r.kantlijn("gevraagd", str(Vel.los()["samen"]), "", true)      # er wordt niets over gezegd. Maar wie langs de kantlijn veegt, ziet het

func _bureau(dag: String, advertentie: bool) -> Dictionary:
	if r.gestopt: return {}
	r.stap("bureau2" if advertentie else "bureau")
	var stukken := Regie.stukken_tot(10).filter(func(s: String) -> bool: return s != "zonder_naam" or Staat.weet("knoop_gevraagd", false))
	if not advertentie: stukken.erase("gevraagd")
	var b := await r.bureau({"dag": dag, "stukken": stukken, "foto": "gevraagd" if advertentie else "nachten", "nu": "krant"})
	if not r.op_bureau(): return {}
	for f: String in (["samen", "nachten", "boot"] if advertentie else ["briefje", "brug"]): b.geef_foto(f)
	_gat(b)
	b.zeg("morgen")
	return await r.druk("10", [[16.0, "schaar"], [16.0, "knip_veeg"], [16.0, "trek_maar"]])

## "Je had kunnen vragen welke nacht" is de beste kop, en je kunt hem niet maken: welke staat nergens. Legt het kind de andere woorden klaar, dan blijft er een gat.
func _gat(b: Scherm) -> void:
	b.gebeurd.connect(func(wat: String, _w: Variant) -> void:
		if wat != "geplakt" or Staat.weet("gat", false): return
		var w: Array = Stad2._kaal(b.lees_kop())
		if "vragen" in w and "kunnen" in w and ("had" in w or "nacht" in w):
			Staat.onthoud("gat", true)
			b.zeg("gat_in_de_kop"))

func _stift() -> void:
	r.stap("stift")
	if r.gestopt: return
	await k.begin(true, func() -> void:
		var q := r.spul("knipsel_oud", Vector2(146, 200), 60.0)
		if q != null: q.scale = Vector2(0.2, 0.2))
	await r.pauze(0.6)
	await r.zeg("stift")
	if r.gestopt: return
	var s: Dictionary = Vel.stukken()["knipsel"]
	r._wacht = {"soort": "lees", "wat": "stift"}
	var g: Dictionary = await Hoofd.nu.vraag("stift", {"verhaal": 2, "kop": "Roeiboot op drift", "tekst": (s["tekst"] as Array).slice(1)})
	r._wacht = {"soort": "", "wat": ""}
	Staat.onthoud("gedicht2", g)
	await r.pauze(0.4)

## De ochtend erna. De pers is koud. Op de mat ligt een krant.
func _op_de_mat() -> void:
	if r.gestopt: return
	r.stap("mat")
	await k.begin(true, func() -> void: r.beeld("lamp", "lamp#uit"))
	if not r.op_plek(): return
	r.houding("enzo", "slaapt")
	await r.pauze(1.0)
	if not r.op_plek(): return
	var kr := r.spul("krant_mat#dicht", Vector2(56, 316), 40.0)
	r.punt("krant", Vector2(56, 306))
	r.hoor("plof", -6.0)
	await r.pauze(0.6)
	r.houding("enzo", "")
	await r.zeg("al_een_krant")
	await r.pak("krant", Rect2(20, 290, 72, 34), [], kr)
	r.wissel(kr, "krant_mat#los")
	await r.lees("vannacht", {"soort": "krant", "tab": "", "kop": "De Bron", "tekst": ["De krant van vandaag.", "Gemaakt door: jij."]})
