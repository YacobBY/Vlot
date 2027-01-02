# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Verhaal 3, hoofdstukje 4: Aanhaal. Op de zolder van de drukkerij zit een papegaai die alle kranten uit zijn hoofd kent, en nooit buiten is geweest. Gaan zijn twee kuifveren omhoog, dan haalt hij iets aan.
## De tekst staat in verhalen/uitgeschreven/bron-3.md. ?vanaf=2 begint bij de strookjes, ?vanaf=3 bij het raam, ?vanaf=4 aan het bureau.
const STOK := Vector2(135, 123)
const VLOER := [Vector2(70, 262), Vector2(112, 282), Vector2(158, 272), Vector2(200, 256), Vector2(92, 318), Vector2(178, 314)]
var r: Regie
var _hand: Sprite2D
var _torens := 0

func speel(regie: Regie) -> void:
	r = regie
	var van := r.van()                                           # de delen: 1 wie schrijft er, 2 de strookjes, 3 de lijst en het raam, 4 het bureau, 5 de ochtend
	load("res://verhaal/hoofdstuk11.gd").maak_vals()
	if van <= 3:
		r.deel(van)
		r.stap("zolder")
		await r.begin("drukzolder", {}, _zet.bind(false))
		if van <= 1: await _wie()
		if van <= 1: await _afmaken()
		if van <= 2:
			r.deel(2)
			await _strookjes()
		r.deel(3)
		await _lijst()
		await _raam()
	var krant := await r.krant_van(4, "14", _bureau)
	if r.gestopt or krant.is_empty(): return
	r.stap("ochtend")
	await r.ochtend(krant, "verder")
	await _wat_is_dat()
	await r.klaar()

func _zet(open: bool) -> void:
	r.beeld("raam", "raam#open" if open else "raam#dicht")
	r.toon("zeeglans", open)
	r.toon("luik", true)
	_hand = r.spul("handpers#0", Vector2(118, 242))
	r.spul("lijst_balk#0", Vector2(206, 78)).z_index = 900
	r.spul("prikbordresten", Vector2(60, 300), 10.0)
	var n := r.zet("aanhaal", STOK, 3, "", 0.0, "papegaai@stok")
	if n != null:
		n.z_index = 2600
		n.zet_schaduw(false)
	r.zet("enzo", Vector2(96, 96), 0)
	r.raakvlak("torens", Rect2(214, 120, 56, 100), _toren)
	r.raakvlak("handpers", Rect2(84, 182, 70, 62), _druk)
	r.raakvlak("nest", Rect2(174, 244, 84, 46), func() -> void:      # onderin ligt de allereerste krant die hij ooit las
		r.hoor("ritsel", -8.0)
		r.even_bord("Weer blijft|wisselvallig.", Vector2(206, 236), 2.2))

## Gaan de veertjes omhoog, dan is het uit de krant.
func _haalt_aan(id: String) -> void:
	r.houding("aanhaal", "herhaalt")
	r.hoor("klik", -14.0)
	await r.zeg(id)
	r.houding("aanhaal", "")

## Tik op een toren: hij zegt de kop van de bovenste krant. Het is altijd een kop die jij echt gedrukt hebt.
func _toren() -> void:
	r.hoor("blaadjes", -6.0)
	r.beeld("torens", "torens#wiebel")
	var l: Array = Staat.gegevens["kranten"].filter(func(q: Dictionary) -> bool: return str(q.get("kop", "")) != "")
	var kop: String = str(l[(l.size() - 1 - _torens % l.size())]["kop"]) if not l.is_empty() else "Beest in gracht!"
	_torens += 1
	var regels: Array = Voorpagina.breek(kop, Stijl.LEES_VET, 12, 120.0)
	r.houding("aanhaal", "herhaalt")
	await r.even_bord("„" + "|".join(PackedStringArray(regels)) + "”", Vector2(178, 74), 2.4)
	r.houding("aanhaal", "")
	r.beeld("torens", "torens#0")

## De handpers: elke keer een andere regel, uit twee helften.
var _vel := 0
func _druk() -> void:
	if not is_instance_valid(_hand): return
	r.hoor("hendel", -6.0)
	r.wissel(_hand, "handpers#1")
	await r.pauze(0.35)
	if not is_instance_valid(_hand): return
	r.wissel(_hand, "handpers#2")
	r.hoor("blad", -6.0)
	var a := ["Pont 14 keer over,", "Gratis friet,", "Burgemeester niet bereikbaar,", "Twee knopen,", "Gracht is vrij,"]
	var b := ["met de meeste hoogachting.", "en dat gaat er niet meer uit.", "maar dan eng.", "zei mijn zoon van vier.", "Zal wel."]
	r.even_bord(a[_vel % 5] + "|" + b[(_vel * 2 + 1) % 5], Vector2(122, 176), 2.6)
	_vel += 1
	await r.pauze(1.6)
	if is_instance_valid(_hand): r.wissel(_hand, "handpers#0")

func _wie() -> void:
	await r.pauze(1.2)
	if not r.op_plek(): return
	r.hoor("hout", -12.0)
	await _haalt_aan("geachte_redactie")
	r.stap("kaartje")
	if not r.op_plek(): return
	var b := Bordje.maak("Wie schrijft er|met een poot?", "wit", 0.0)
	b.position = Vector2(140, 322)
	b.z_index = 3000
	r.wereld.toneel().add_child(b)
	await r.pak("vraagkaart", Rect2(98, 286, 86, 40), [], b)
	if is_instance_valid(b): b.queue_free()
	r.doe("aanhaal", "wijs", 900)
	await r.pauze(0.5)
	await _haalt_aan("ik")
	await r.zeg(["waarom", "alles_gelezen"])

## Enzo wil iets zeggen. Aanhaal maakt het af, drie keer.
func _afmaken() -> void:
	r.stap("afmaken")
	for i in 3:
		if not r.op_plek(): return
		r.opdracht_straks("Enzo wil iets zeggen. Tik hem aan.")
		await r.tik("enzo", [])
		r.opdracht_weg()
		await r.zeg("enzo_%d" % (i + 1))
		await _haalt_aan("aanhaal_%d" % (i + 1))
	r.houding("enzo", "sip")
	await r.pauze(1.2)
	r.houding("enzo", "")

## Halve strookjes op de vloer. Geef er een, en hij plakt er een eind aan, uit een heel ander stuk. Het past altijd.
func _strookjes() -> void:
	if not r.op_plek(): return
	r.stap("strookjes")
	var halven: Array = Vel.los()["halven"]
	var over := {}
	for i in halven.size():
		var s := r.spul("blad_waait#%d" % [0, 1, 3, 0, 1, 3][i], VLOER[i], 20.0)
		s.scale = Vector2(0.8, 0.8)
		over["strook%d" % i] = [Rect2(VLOER[i] - Vector2(20, 22), Vector2(40, 30)), s]
	for keer in 3:
		if not r.op_plek(): return
		r.opdracht_straks("Geef Aanhaal een half strookje.")
		var wat := await r.kies(over, [func() -> void: r.houding("aanhaal", "luistert")])
		r.opdracht_weg()
		if wat == "": return
		var i := int(wat.trim_prefix("strook"))
		var s: Sprite2D = over[wat][1]
		over.erase(wat)
		r.hoor("papier", -6.0)
		s.z_index = 2700
		if not Hoofd.rust:
			var t := s.create_tween()
			t.tween_property(s, "position", STOK + Vector2(0, -18), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			await t.finished
		r.houding("aanhaal", "herhaalt")
		r.hoor("plak", -4.0)
		await r.pauze(0.5)
		if is_instance_valid(s): s.queue_free()
		await r.lees("halven", {"soort": "groen", "tab": "", "tekst": [halven[i][0] + " " + halven[i][1]]})
		r.houding("aanhaal", "")
		if keer != 1: await r.zeg("klinkt_goed")
	Staat.heeft_gelezen("halven")

func _lijst() -> void:
	if not r.op_plek(): return
	r.stap("lijst")
	await r.pak("lijst", Rect2(188, 76, 40, 54), [])
	await r.lees("buiten")

func _raam() -> void:
	if not r.op_plek(): return
	r.stap("raam")
	await r.pak("raam", Rect2(90, 47, 90, 60), ["wat_is_daar"])
	if r.gestopt: return
	r._wacht = {"soort": "lees", "wat": "stofraam"}
	await Hoofd.nu.vraag("stofraam")
	r._wacht = {"soort": "", "wat": ""}
	if not r.op_plek(): return
	r.stap("wind")
	r.toon("zeeglans", true)
	for b: String in ["open1", "open2", "open3", "open"]:
		r.beeld("raam", "raam#" + b)
		await r.pauze(0.12)
	r.hoor("windvlaag", -2.0)
	r.hoor("blaadjes", -4.0)
	r.houding("aanhaal", "schrik")
	_waai(9)
	await r.pauze(1.1)
	await _haalt_aan("wind_west")
	if not r.op_plek(): return
	_waai(6)                                                      # de bladen waaien de andere kant op. Het is oost
	r.houding("aanhaal", "kijk")
	await r.pauze(1.4)
	r.houding("aanhaal", "sip")
	await r.zeg("klopt_niet")
	r.houding("aanhaal", "")

func _waai(n: int) -> void:
	if Hoofd.rust or not r.op_plek(): return
	for i in n:
		var s := r.spul("blad_waait#%d" % (i % 4), Vector2(290 + i * 12, 90 + (i * 47) % 190))
		s.z_index = 2800
		var t := s.create_tween()
		t.tween_method(func(g: float) -> void:
			s.position = Vector2(lerpf(290.0 + i * 12, -60.0, g), 90.0 + (i * 47) % 190 + sin(g * 9.0 + i) * 16.0)
			r.wissel(s, "blad_waait#%d" % (int(g * 12.0 + i) % 4)), 0.0, 1.0, 1.5 + (i % 3) * 0.3).set_delay(i * 0.09)
		t.tween_callback(s.queue_free)

func _bureau() -> Dictionary:
	if r.gestopt: return {}
	r.stap("bureau")
	var b := await r.bureau({"dag": "vrijdag", "stukken": Regie.stukken_tot(14), "foto": "papegaai", "nu": "krant"})
	if not r.op_bureau(): return {}
	for f: String in ["zolder", "zee"]: b.geef_foto(f)
	b.zeg("morgen")
	return await r.druk("14", [[16.0, "schaar"], [16.0, "knip_veeg"], [16.0, "trek_maar"]])

## Aanhaal zit op de rand van zijn stok, zo dicht bij het raam als het touw toelaat. Beneden beweegt iets. Het is de zee.
func _wat_is_dat() -> void:
	if r.gestopt: return
	r.stap("zee")
	await r.begin("drukzolder", {}, _zet.bind(true))
	await r.pauze(1.2)
	r.hoor("plonsje_2", -16.0)
	r.houding("aanhaal", "kijk")
	await r.zeg("wat_is_dat")
	await r.pauze(0.8)
