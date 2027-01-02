# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Verhaal 3, hoofdstukje 5: Buiten. Aanhaal is voor het eerst buiten, en zoekt een zin bij de zee. Uit een fles komt een woord van een kind van zes. En dan de laatste krant, met jouw stempels eronder.
## De tekst staat in verhalen/uitgeschreven/bron-3.md. ?vanaf=2 begint bij de fles, ?vanaf=3 bij Reiger, ?vanaf=4 bij de hoek van de krant, ?vanaf=5 aan het bureau.
const DING := {"zee": [Rect2(118, 122, 92, 46), "aanhaal_zee", "„Iets donkers. Iets groots. Het bewoog.”"], "pont": [Rect2(170, 150, 76, 62), "aanhaal_pont", "„Pont niet gevaren.”"], "meeuw": [Rect2(214, 236, 46, 46), "aanhaal_meeuw", "„Dit is geen eend. Een eend ken ik.”"],
	"wind": [Rect2(92, 116, 40, 46), "aanhaal_wind", "Die kant."], "lucht": [Rect2(20, 4, 220, 66), "", ""]}
const HOEK := {"zin": ["Aanhaal", "Het is nat en het houdt niet op en ik zit erbij.", "De stad vindt het geen mooie zin. Het is wel de eerste waar ze voor naar het water loopt om te kijken of het klopt. Aanhaal gaat elke dag naar buiten, en levert één zin in. Ze worden niet mooier."],
	"oud": ["Uit de oude krant", "Pont 14 keer over, met de meeste hoogachting. (vorig jaar)", "De best gelezen hoek van De Bron. Iedereen weet wat het is, en daarom is het leuk. Er staat een datum bij: die van toen."],
	"niets": ["", "", "Aanhaal gaat terug naar zolder. Het raam blijft open. Af en toe ligt er 's ochtends een groen veertje op de kade."]}
var r: Regie
var k: Redactie2
var _hoek := "niets"

func speel(regie: Regie) -> void:
	r = regie
	k = Redactie2.new(r)
	var van := r.van()                                           # de delen: 1 Aanhaal zoekt een zin, 2 de fles, 3 Reiger, 4 de hoek kiezen, 5 het bureau, 6 de ochtend
	load("res://verhaal/hoofdstuk11.gd").maak_vals()
	if van <= 3:
		r.deel(van)
		r.stap("buiten")
		await r.begin("pontkade", {}, _zet)
		if van > 2 and r.op_plek():                                 # wie na de fles ophield: de fles is eruit, en Otter staat er nog
			r.toon("fles", false)
			r.zet("otter", Vector2(146, 300), 0)
		if van <= 1: await _zoekt_een_zin()
		if van <= 2:
			r.deel(2)
			await _fles()
		r.deel(3)
		await _reiger()
	if van <= 4:
		r.deel(4)
		await _kies_hoek()
	else: _hoek = str(Staat.weet("hoek", "niets"))               # wie na het kiezen ophield: de hoek die hij toen koos
	var krant := await r.krant_van(5, "15", _bureau)
	if r.gestopt or krant.is_empty(): return
	r.stap("ochtend")
	await r.ochtend(krant, "verder")
	if not r.gestopt: await r.lees("hoek", Tafereel.bericht(HOEK[_hoek][2], ""))
	await _nog_leeg()
	await r.klaar()

func _zet() -> void:
	r.beeld("lichtjes", "lichtjes#aan")
	r.beeld("luik", "luik#open")
	r.zet_op("aanhaal", "bank", "", "papegaai@wind")
	r.zet("enzo", Vector2(102, 170), 0)
	r.spul("vlag_groen#0", Vector2(108, 158), 100.0).z_index = 900

func _haalt_aan(id: String) -> void:
	r.houding("aanhaal", "herhaalt")
	r.hoor("klik", -14.0)
	await r.zeg(id)
	r.houding("aanhaal", "")

## Het kind tikt iets aan, en Aanhaal probeert er een zin bij. Na de lucht, of na drie pogingen, blijft hij stil.
func _zoekt_een_zin() -> void:
	await r.pauze(1.0)
	r.houding("aanhaal", "waait")
	r.hoor("windvlaag", -8.0)
	await r.pauze(1.2)
	r.houding("aanhaal", "")
	var over := DING.duplicate()
	var strookjes: Array = []
	for keer in 3:
		if not r.op_plek(): return
		r.stap("zin%d" % keer)
		r.opdracht_straks("Tik op iets wat je ziet.")
		var vlak := {}
		for d: String in over: vlak[d] = [over[d][0], null]
		var wat := await r.kies(vlak, [func() -> void: r.hoor("plonsje_1", -6.0), func() -> void: r.houding("aanhaal", "kijk")])
		r.opdracht_weg()
		if wat == "": return
		var d: Array = over[wat]
		over.erase(wat)
		r.punt(wat, (d[0] as Rect2).get_center())
		if wat == "lucht":                                        # er is geen zin
			for i in 2:
				r.houding("aanhaal", "herhaalt")
				await r.pauze(0.6)
				r.houding("aanhaal", "")
				await r.pauze(0.5)
			break
		await _haalt_aan(d[1])
		strookjes.append(d[2])
		if not r.op_plek(): return
		match wat:
			"pont":                                                # hij vaart, vlak voor hem langs
				r.hoor("toeter", -4.0)
				r.wereld.speel_grapje("pont")
				r.doe("aanhaal", "schrik", 900)
			"meeuw":                                               # hij kent geen eend. Er loopt er een langs
				r.hoor("kwaak_1", -4.0)
				r.zet("eend", Vector2(-16, 330), 1)
				await r.loop("eend", Vector2(150, 332), 2.2)
				r.houding("aanhaal", "kijk")
				await r.loop("eend", Vector2(290, 350), 2.0)
				r.haal_weg("eend")
				r.houding("aanhaal", "")
			"wind": r.doe("aanhaal", "wijs", 1200)
			"zee": r.hoor("plonsje_2", -6.0)
		await r.pauze(0.6)
	var eigen: Dictionary = Staat.weet("eigen_stukken", {})
	if not strookjes.is_empty(): eigen["pogingen3"] = {"soort": "groen", "tab": "probeert", "hoofdstuk": 15, "tekst": strookjes}
	Staat.onthoud("eigen_stukken", eigen)
	r.stap("eerste_zin")
	await r.pauze(1.6)                                            # Aanhaal blijft stil
	if not r.op_plek(): return
	r.punt("zee", Vector2(164, 146))
	await r.zeg("eerste_zin")
	await r.lees("eerste_zin")
	r.houding("aanhaal", "sip")
	await r.zeg("klinkt_het")
	r.houding("aanhaal", "")
	await r.zeg("maar_het_is")
	await r.pauze(0.9)

func _fles() -> void:
	if not r.op_plek(): return
	r.stap("fles")
	r.hoor("plonsje_1", -4.0)
	r.wereld.speel_grapje("fles")
	await r.pak("fles", Rect2(108, 184, 58, 38), ["daar_ligt"])
	if not r.op_plek(): return
	r.toon("fles", false)
	r.hoor("plop_los", -2.0)
	await r.lees("hoi")
	if not r.op_plek(): return
	r.stap("otter")
	r.zet("otter", Vector2(150, 224), 0)
	await r.loop("otter", Vector2(146, 300), 1.5, 0)
	r.punt("fles", Vector2(100, 308))
	var f := r.spul("spul_briefje", Vector2(100, 318), 40.0)
	r.punt("briefje", Vector2(100, 308))
	await r.zeg(["van_boven", "zo_schrijf_je", "geen_datum"])
	if r.gestopt: return
	r.stap("terug")
	await r.zeg("schrijf_terug")
	r._wacht = {"soort": "lees", "wat": "fles"}
	var u: Dictionary = await Hoofd.nu.vraag("fles")
	r._wacht = {"soort": "", "wat": ""}
	Staat.onthoud("fles_terug", u.get("zin", ""))
	if is_instance_valid(f): f.queue_free()

## Reiger staat er opeens, en kijkt naar de vuurtoren alsof hij daarvoor kwam.
func _reiger() -> void:
	if not r.op_plek(): return
	r.stap("reiger")
	r.zet("reiger", Vector2(76, 306), 1, "", 0.0, "reiger@sok")
	r.hoor("vleugels", -10.0)
	await r.pauze(0.7)
	await r.zeg("toevallig")
	if not r.op_plek(): return
	var b := r.spul("spul_briefje", Vector2(112, 326), 60.0)
	await r.pak("briefje", Rect2(92, 298, 42, 34), [], b)
	if not r.op_plek(): return
	if is_instance_valid(b): b.queue_free()
	r.hoor("papier", -6.0)
	r.raakvlak("sok", Rect2(58, 270, 36, 40), func() -> void: r.even_bord("Er is geen sok.|En hij is gestreept.", Vector2(84, 250), 2.0))
	await r.pauze(0.6)
	var n: Node2D = r.wereld.dier("reiger")
	r.hoor("vleugels")
	if n != null and not Hoofd.rust:                              # hij vliegt de rivier op, tegen de stroom in, en wordt klein
		n.z_index = 3000
		n.zet_schaduw(false)
		var van: Vector2 = n.position
		var t := n.create_tween()
		t.tween_method(func(g: float) -> void:
			n.position = van.lerp(Vector2(214, 96), g) - Vector2(0, sin(g * PI) * 60.0)
			n.scale = Vector2.ONE * lerpf(1.0, 0.22, g)
			n.toon("vliegA" if fmod(g * 16.0, 1.0) < 0.5 else "vliegB"), 0.0, 1.0, 2.8 if not Hoofd.vlug else 0.4).set_trans(Tween.TRANS_SINE)
		await t.finished
	if not r.op_plek(): return
	r.haal_raak("sok")
	r.haal_weg("reiger")
	var ver := r.spul("veertje", Vector2(214, 92))
	ver.texture = Platen.plaat("bron_fles", "reiger_ver#0").tex
	ver.z_index = 2000
	for i in 6:
		if not r.op_plek(): return
		ver.texture = Platen.plaat("bron_fles", "reiger_ver#%d" % i).tex
		ver.position += Vector2(5, -3)
		await r.pauze(0.25)
	if is_instance_valid(ver): ver.queue_free()
	r.stap("havenboek")
	await r.zeg("klopt_het")
	if not r.op_plek(): return
	var boek := r.spul("boek_haven#open", Vector2(112, 320), 60.0)
	await r.pak("boek", Rect2(90, 292, 46, 36), [], boek)
	await r.lees("havenboek4")
	await r.zeg("tegen_de_stroom")

# ------------------------------------------------------------------ de laatste krant

func _kies_hoek() -> void:
	if r.gestopt: return
	r.stap("hoek")
	var a: Sprite2D
	var b: Sprite2D
	await k.begin(false, func() -> void:
		var l := r.spul("luik_plafond#open", Vector2.ZERO)
		l.z_index = 2500)
	if not r.op_plek(): return
	var n := r.zet("aanhaal", Vector2(106, 214), 0, "", 0.0, "papegaai@wind")
	if n != null: n.z_index = r.wereld.laag(Vector2(106, 280))
	await r.pauze(0.6)
	await r.zeg("hoek_vrij")
	if not r.op_plek(): return
	var vlak := {}
	for i in 3:                                                   # drie dingen op het bureau: zijn eigen zin, een oude zin, of niets
		var w: String = ["zin", "oud", "niets"][i]
		var bord := Bordje.maak(["Het is nat en het|houdt niet op …", "Uit de|oude krant", "niets"][i], "wit" if i < 2 else "karton", 0.0)
		bord.position = [Vector2(82, 318), Vector2(172, 318), Vector2(236, 318)][i]
		bord.z_index = 3000
		r.wereld.toneel().add_child(bord)
		vlak[w] = [Rect2(bord.position - Vector2([46, 32, 24][i], 34), Vector2([92, 64, 48][i], 38)), bord]
	r.opdracht_straks("Wat komt er in de hoek?")
	_hoek = await r.kies(vlak, [])
	r.opdracht_weg()
	if _hoek == "": _hoek = "niets"
	Staat.onthoud("hoek_zin", _hoek == "zin")
	Staat.onthoud("hoek", _hoek)
	r.doe("aanhaal", "blij" if _hoek != "niets" else "sip", 1400)
	await r.pauze(1.0)

func _bureau() -> Dictionary:
	if r.gestopt: return {}
	r.stap("bureau")
	var h: Dictionary = {"titel": HOEK[_hoek][0], "tekst": HOEK[_hoek][1]} if _hoek != "niets" else {}
	var b := await r.bureau({"dag": "zaterdag", "stukken": Regie.stukken_tot(15), "foto": "zee", "nu": "krant", "hoek": h})
	if not r.op_bureau(): return {}
	for f: String in ["fles", "hoi", "papegaai"]: b.geef_foto(f)
	for w: Array in [["ik"], ["vandaag"], ["op", "de", "kade"]]: b.geef_strook("stempel", w)      # de drie stempels, en nu vullen ze zich met jou
	b.zeg("morgen")
	return await r.druk("15", [[16.0, "schaar"], [16.0, "knip_veeg"], [16.0, "trek_maar"]])

## Het laatste beeld: de pers draait, het luik staat open, er waait een blad naar binnen dat nergens bij hoort. De voorpagina van morgen is nog leeg.
func _nog_leeg() -> void:
	if r.gestopt: return
	r.stap("nog_leeg")
	await k.begin(true, func() -> void:
		var l := r.spul("luik_plafond#open", Vector2.ZERO)
		l.z_index = 2500
		r.punt("voorpagina", Vector2(166, 214)))
	r.hoor("pers", -8.0)
	if r.op_plek(): r.wereld.speel_grapje("pers")
	var s := r.spul("blad_waait#0", Vector2(220, 60), 200.0)
	if s != null and not Hoofd.rust:
		var t := s.create_tween()
		t.tween_method(func(g: float) -> void:
			s.position = Vector2(lerpf(226.0, 130.0, g) + sin(g * 8.0) * 14.0, lerpf(56.0, 300.0, g))
			r.wissel(s, "blad_waait#%d" % (int(g * 9.0) % 4)), 0.0, 1.0, 2.6)
	await r.pauze(2.0)
	await r.zeg("nog_leeg_2")
	await r.pauze(1.2)
