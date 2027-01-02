# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstuk 5: De kop. Otter haalt zelf de boomstam uit de gracht, en onder de stam zit iets wat niemand kan verklaren. Hoe zeg je het tegen een stad die er zo gelukkig mee is? En 's avonds: het stiftgedicht.
## De tekst staat in verhalen/uitgeschreven/bron-1.md. ?vanaf=2 begint bij het touw, ?vanaf=3 aan het bureau, ?vanaf=5 bij het stiftgedicht.
var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	var van := r.van()                                           # de delen: 1 de kade, 2 het touw, 3 het bureau, 4 de pont en de ochtend, 5 het stiftgedicht
	if van <= 1:
		r.deel(1)
		await _kade()
	if van <= 2:
		r.deel(2)
		await _touw()
	if van <= 4:
		var krant := await r.krant_van(3, "5", _bureau)
		if r.gestopt or krant.is_empty(): return
		await _pont_vaart()
		r.stap("ochtend")
		await r.ochtend(krant, "verder")
	r.deel(5)
	await _stift()
	await r.klaar()

func _kade() -> void:
	r.stap("kade")
	await r.begin("pontkade", {}, func() -> void:
		r.toon("fles", false)
		r.beeld("lichtjes", "lichtjes#uit")
		r.beeld("luik", "luik#dicht")
		r.zet_op("otter", "bank", "sip", "otter@petaf")
		r.spul("broodberg", Vector2(128, 256))
		r.spul("touwen#3", Vector2.ZERO).z_index = r.wereld.laag(Vector2(135, 240)))
	await r.pauze(0.8)
	var f := r.spul("foto_tak", Vector2(150, 318), 60.0)
	if f != null: f.scale = Vector2(0.3, 0.3)
	if f != null: f.position = Vector2(126, 288)
	await r.pak("foto", Rect2(120, 282, 62, 46), [], f)
	r.doe("otter", "kijk", 1500)
	await r.zeg(["die_tak_ken_ik", "haal_hem_zelf", "nog_bang"])
	if not r.op_plek(): return
	r.hoor("plons")
	r.haal_weg("otter")
	await r.pauze(1.0)

func _touw() -> void:
	r.stap("touw")
	await r.begin("gracht", {}, func() -> void:
		for d: String in ["boomstam", "knuffel", "meeuw", "fotos", "bootjes"]: r.toon(d, false)
		r.zet("enzo", Tafereel.LUIFEL, 0)
		r.zet("zeehond", Vector2(46, 196), 0)
		r.zet("geit", Vector2(84, 290), 1, "kijk")
		r.zet("haas", Vector2(160, 300), 1, "kijk")
		r.zet("meeuw", Vector2(120, 326), 0))
	r.zet("otter", Vector2(134, 238), 2, "", 0.0, "otter@zwemt")      # hij zwemt naar de bult, met het touw in zijn bek, en duikt
	r.houding("otter", "touw")
	await r.pauze(1.6)
	r.houding("otter", "duik")
	for i in 3: r.hoor("plonsje_%d" % (1 + i % 2), -6.0)
	await r.pauze(0.9)
	if not r.op_plek(): return
	r.haal_weg("otter")
	var bel := r.spul("bellen#0", Vector2(142, 216), 40.0)
	for i in 7:
		r.wissel(bel, "bellen#%d" % (i % 4))
		r.hoor("druppel_%d" % (1 + i % 2), -14.0)
		await r.pauze(0.4)
	if is_instance_valid(bel): bel.queue_free()
	if not r.op_plek(): return
	var touw := Touw.new()
	touw.z_index = 2500
	r.wereld.toneel().add_child(touw)
	for keer in 3:                                               # drie keer trekken
		await r.pak("touw%d" % keer, Rect2(112, 262, 76, 60), [], null)
		if not r.op_plek(): return
		r.hoor("draad", -4.0)
		r.hoor("plonsje_1", -6.0)
		touw.trek()
		r.wereld.speel_grapje("bult")
		await r.pauze(0.7)
	if not r.op_plek(): return
	r.hoor("plons")
	r.toon("bult", false)
	r.toon("boomstam", true)
	r.wereld.deeltjes().strooi("druppel", Vector2(142, 206), 20, 30.0)
	touw.queue_free()
	r.zet("otter", Vector2(172, 262), 3)
	for q: String in ["geit", "haas", "zeehond"]: r.doe(q, "schrik", 900)
	await r.pauze(2.0)
	r.hoor("flits")
	await r.zeg("op_tijd")
	r.stap("laatste_foto")
	await r.lees("laatste", {"soort": "foto", "tab": "foto", "foto": "laatste", "tekst": ["Foto: Meeuw. Op tijd."]})
	await r.zeg(["geen_tak", "geen_stam"])

## Het touw dat uit het water komt: je trekt eraan.
class Touw extends Node2D:
	var _t := 0.0
	var _trek := 0.0
	func trek() -> void: _trek = 1.0
	func _process(delta: float) -> void:
		_t += delta
		_trek = move_toward(_trek, 0.0, delta * 1.6)
		queue_redraw()
	func _draw() -> void:
		var a := Vector2(146, 214)
		var b := Vector2(150 - _trek * 6.0, 300 + _trek * 14.0)
		var p := PackedVector2Array()
		for i in 17: p.append(a.lerp(b, i / 16.0) + Vector2(sin(i / 16.0 * PI) * (9.0 + sin(_t * 2.0) * 2.0) * (1.0 - _trek), 0))
		draw_polyline(p, Color("3a2a24"), 5.0)
		draw_polyline(p, Color("d9b47c"), 3.0)
		draw_circle(b, 5.0, Color("3a2a24"))
		draw_circle(b, 3.6, Color("d9b47c"))

func _bureau() -> Dictionary:
	r.stap("bureau")
	var k := await r.bureau({"dag": "dinsdag", "stukken": Regie.stukken_tot(5), "dicht": ["hotel2", "kamer7", "stadhuis4", "havenboek3", "kraampje"], "foto": "laatste", "nu": "krant"})
	if not r.op_bureau(): return {}
	k.geef_foto("tak")
	var fout: Array = Staat.gegevens["kranten"].filter(func(q: Dictionary) -> bool: return q.get("bij", "") in ["1", "2", "3", "4"] and Stad.klopte_niet(q))
	if fout.is_empty(): k.zeg("morgen")
	else:                                                        # je drukte eerder iets wat niet klopte: dat kun je nu rechtzetten
		k.geef_oude_kop(fout[-1])
		k.zeg("oude_kop")
	return await r.druk("5", [[9.0, "map:hotel2"], [16.0, "schaar"], [16.0, "knip_veeg"], [16.0, "trek_maar"]])

## Wat je ook drukt: de pont vaart weer. Het staat in je eigen krant.
func _pont_vaart() -> void:
	r.stap("pont")
	await r.begin("pontkade", {"avond": true}, func() -> void:
		r.toon("fles", false)
		r.beeld("lichtjes", "lichtjes#uit")
		r.beeld("luik", "luik#open")
		r.zet("otter", Vector2(206, 196), 3, "blij", 2.0)
		r.zet("enzo", Vector2(102, 170), 0))
	await r.pauze(1.0)
	r.hoor("toeter", -6.0)
	r.beeld("lichtjes", "lichtjes#aan")
	r.hoor("lichtjes")
	await r.pauze(1.6)
	var l := Vel.los()
	await r.lees("pont", {"soort": "krant", "tab": "", "kop": l["pont_kop"], "tekst": [l["pont"]]})

func _stift() -> void:
	r.stap("stift")
	if r.gestopt: return
	await r.begin("redactie", {"avond": true}, func() -> void:
		r.beeld("lamp", "lamp#aan")
		r.beeld("raam", "raam#nacht")
		r.beeld("prikbord", "prikbord#vol")
		r.toon("straal", false)
		r.zet("enzo", Vector2(182, 160), 3))
	await r.pauze(0.6)
	await r.zeg("stift")
	if r.gestopt: return
	var l := Vel.los()
	r._wacht = {"soort": "lees", "wat": "stift"}
	var g: Dictionary = await Hoofd.nu.vraag("stift", {"kop": l["pont_kop"], "tekst": [l["pont"]]})
	r._wacht = {"soort": "", "wat": ""}
	Staat.onthoud("gedicht", g)
	await r.pauze(0.6)
	await r.zeg("die_twee")
