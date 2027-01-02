# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstuk 1: De foto. Meeuw komt met een vage foto van iets in de gracht. Je leest wat er die avond binnenkwam, knipt er een kop uit, en ziet de volgende ochtend wat de stad ermee doet.
## De tekst staat in verhalen/uitgeschreven/bron-1.md. De delen: 1 de redactie, 2 het bureau, 3 de ochtend. Voor proeven: ?vanaf=2 begint aan het bureau, ?vanaf=3 bij de ochtend (met ?kop=Beest in gracht!).
var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	var van := r.van()
	if van <= 1:
		r.deel(1)
		await _redactie()
	var krant := {}
	if van <= 2 or Brug.uit_adres("vanaf") == "": krant = await r.krant_van(2, "1", _bureau)      # wie na het drukken ophield, ziet de ochtend van die krant
	else:
		var kop := Brug.uit_adres("kop") if Brug.uit_adres("kop") != "" else "Beest in gracht!"
		krant = {"dag": "donderdag", "kop": kop, "tekst": ["Scherp is hij niet."], "foto": "bult", "naam": "", "uitslag": Stad.lees_tekst(kop)}
		krant["kop"] = krant["uitslag"]["kop"]
	if r.gestopt or krant.is_empty(): return
	r.deel(3)
	await _ochtend(krant)
	await r.klaar()

# ------------------------------------------------------------------ de redactie, 's avonds

func _redactie() -> void:
	r.stap("redactie")
	await r.begin("redactie", {"avond": true}, func() -> void:
		r.beeld("lamp", "lamp#aan")
		r.beeld("raam", "raam#nacht")
		r.toon("camera", false)
		r.toon("straal", false)
		r.zet("enzo", Vector2(182, 160), 3)
		r.punt("voorpagina", Vector2(166, 214))
		r.punt("deur", Vector2(12, 250)))
	_kleine_dingen()
	await r.pauze(0.9)
	await r.zeg("nog_leeg")
	r.houding("enzo", "luistert")
	for i in 4:
		r.hoor("stap_hout", -14.0 + i * 3.0)
		await r.pauze(0.32)
	await r.zeg("op_de_trap")
	r.houding("enzo", "")
	r.hoor("deur")
	await r.vlieg_in("meeuw", Vector2(104, 306), Vector2(-150, -70), 0.7, 0)
	r.hoor("papier")
	r.doe("meeuw", "juich", 900)
	r.vrij("meeuw", func() -> void:                              # tik op zijn camera: hij flitst, en weer te laat
		r.hoor("flits")
		if r.op_plek() and not Hoofd.rust:
			var f := ColorRect.new()
			f.color = Color(1, 1, 1, 0.85)
			f.mouse_filter = Control.MOUSE_FILTER_IGNORE
			r._boven.add_child(f)
			f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			var t := f.create_tween()
			t.tween_property(f, "color:a", 0.0, 0.5)
			t.tween_callback(f.queue_free)
		r.zeg("weer_te_laat"))
	await r.zeg(["ik_heb_hem", "pers_staat"])
	if not r.op_plek(): return
	var f := Sprite2D.new()                                      # de foto op het bureau
	f.texture = load("res://beeld/krant/foto_bult.png")
	f.scale = Vector2(0.27, 0.27)
	f.rotation = -0.12
	f.position = Vector2(150, 210)
	f.z_index = r.wereld.laag(Vector2(150, 262))
	r.wereld.toneel().add_child(f)
	r.hoor("plak")
	await r.zeg("kijk_dan")
	if not r.op_plek(): return
	r.stap("foto")
	await r.pak("foto", Rect2(122, 186, 60, 48), ["kijken_gratis"], f)

## Wat er te vinden is: oude kranten, de camera van Meeuw, en de pers die een leeg vel geeft.
func _kleine_dingen() -> void:
	r.vrij("stapel", func() -> void:
		var oud: Array = Vel.los()["oude_kranten"]
		await r.lees("oude_kranten", {"soort": "krant", "tab": "oud", "kop": "De Bron van vorige week", "tekst": [oud[0], "11 verkocht.", oud[1], "9 verkocht.", oud[2], "14 verkocht."]}))
	r.vrij("pers", func() -> void:
		r.hoor("pers", -4.0)
		r.wereld.speel_grapje("pers"))

# ------------------------------------------------------------------ lezen, knippen, plakken

func _bureau() -> Dictionary:
	r.stap("bureau")
	var k := await r.bureau({"dag": "donderdag", "stukken": ["foto", "hotel", "stadhuis", "krat"], "dicht": ["hotel", "stadhuis", "krat"], "nu": "foto", "knippen": false, "drukken": false})
	if not r.op_bureau(): return {}
	_begeleid(k)                                                 # loopt ernaast: het kind mag alles in zijn eigen volgorde doen
	return await r.druk("1")

func _begeleid(k: Scherm) -> void:
	await k.zeg("acht_munten")
	if not r.op_bureau(): return
	if k._vel() != null and k._vel().voorkant(): await r.gebeurt(["omgeslagen", "open"], [[0.2, "voor:hoek"], [6.0, "voor:hoek"], [7.0, "acht_munten"], [1.0, "voor:hoek"]])      # wie liever eerst de post opent, mag dat
	if not r.op_bureau(): return
	k.geef_foto("bult")
	r.stap("post")
	if k.dicht.size() == 3: await r.gebeurt(["open", "omgeslagen"], [[11.0, "map:hotel"]])      # even tijd om de achterkant te lezen
	if r.op_bureau() and not k.dicht.is_empty():
		k.zeg("ook_post")
		k.doe_voor("map:hotel")
	while r.op_bureau() and k.dicht.size() > 2: await r.gebeurt(["open"], [[7.0, "voor:map:hotel"], [8.0, "voor:map:stadhuis"], [9.0, "voor:map:krat"]])
	await r.pauze(2.5)
	if not r.op_bureau(): return
	k.knippen = true
	k.drukken = true
	r.stap("knip")
	await k.zeg("de_schaar")
	if k.hand.size() < 2 and k.kop.is_empty(): await r.gebeurt(["geknipt"], [[0.1, "voor:woord"], [6.5, "woord:bult"], [5.0, "voor:woord"], [8.0, "knip_veeg"], [1.0, "voor:woord"]])
	if not r.op_bureau(): return
	await k.zeg("monster_staat_er")
	r.stap("plak")
	if k.kop.is_empty(): await r.gebeurt(["geknipt", "geplakt"], [[8.0, "knip_veeg"]])
	if not r.op_bureau(): return
	if k.kop.is_empty():
		if k.nu != "krant":
			k.zeg("naar_de_bron")
			k.doe_voor("map:krant")
			await r.gebeurt(["open", "geplakt"], [[8.0, "voor:map:krant"], [9.0, "voor:map:krant"]], func(w: Variant) -> bool: return w is String and w in ["krant", "kop"])
			if not r.op_bureau(): return
		await r.gebeurt(["geplakt"], [[0.5, "voor:sleep"], [7.0, "strook"], [6.0, "voor:sleep"], [9.0, "voor:sleep"]], func(w: Variant) -> bool: return w is String and w == "kop")
	if not r.op_bureau(): return
	k.zeg("gratis")
	k.doe_voor("bakje")
	r.stap("druk")
	k.gebeurd.connect(func(w: String, _v: Variant) -> void:
		if w == "te_veel" and not Staat.weet("te_veel", false):
			Staat.onthoud("te_veel", true)
			k.zeg("te_veel"))
	await r.gebeurt(["gedrukt"], [[12.0, "voor:kader"], [12.0, "regels"], [12.0, "morgen"], [10.0, "trek_maar"], [1.0, "voor:hendel"], [14.0, "voor:hendel"]])

# ------------------------------------------------------------------ en dan is het ochtend

func _ochtend(krant: Dictionary) -> void:
	r.stap("ochtend")
	await r.ochtend(krant, "verder")
	if r.gestopt: return
	var u: Dictionary = krant["uitslag"]
	if u["eerlijk"] and u["tafereel"] != "vrij":                 # wie eerlijk was: het duurt een dag langer, en jij hebt het niet gedrukt
		await _gerucht()
		if r.gestopt: return
		var g := Stad.lees_tekst("Beest in gracht")              # jij drukte het niet, maar het hek staat er wel: en op het kraampje staat wat ze zelf verzonnen
		g.merge({"kraam": "krokodil-,|walvis- en|beestknuffels", "vlaggen": 1, "kop": "", "grap": "gerucht"}, true)
		await r.ochtend({"dag": "vrijdag", "kop": "", "tekst": [], "foto": "", "uitslag": g, "stil": true}, "verder")
	if r.op_plek():
		if u["verkocht"] >= 200 or u["eerlijk"]: await r.zeg("uitverkocht")
		await r.zeg("rij_bij_hotel")

## De avond erna vliegt Enzo van raam naar raam, en zegt overal hetzelfde halve ding. Wat erachter hoort vullen ze zelf in.
func _gerucht() -> void:
	r.stap("gerucht")
	await r.begin("gracht", {"avond": true}, func() -> void:
		for d: String in ["boomstam", "kraam", "knuffel", "vlaggen", "hekken", "meeuw"]: r.toon(d, false)
		r.zet("enzo", Tafereel.LUIFEL, 0))
	await r.pauze(0.6)
	await r.zeg("in_de_gracht_zit")
	var ruiten: Array = Vel.los()["ruiten"]
	var plek := [Vector2(70, 92), Vector2(224, 84), Vector2(104, 122), Vector2(214, 132), Vector2(140, 176)]
	for i in ruiten.size():
		if not r.op_plek(): return
		var e: Node2D = r.wereld.dier("enzo")
		if e != null and not Hoofd.rust:
			var t := e.create_tween()
			var van: Vector2 = e.position
			var naar: Vector2 = plek[i] + Vector2(0, 74)
			t.tween_method(func(g: float) -> void:
				e.position = van.lerp(naar, g) - Vector2(0, sin(g * PI) * 16.0)
				e.toon("loopA" if fmod(g * 7.0, 1.0) < 0.5 else "loopB"), 0.0, 1.0, 0.55)
			r.hoor("vleugels", -8.0)
			await t.finished
		r.hoor("lichtjes", -8.0)
		if not r.op_plek(): return
		var b := Bordje.maak(str(ruiten[i]).replace(" die verdwaald is.", "|die verdwaald is.").replace(" van het stadhuis.", "|van het stadhuis.").replace(" Dat zeg ik al jaren.", "|Dat zeg ik al jaren.").replace(", en het heeft mij aangekeken.", ", en het|heeft mij aangekeken."), "geel", 0.0)
		b.position = Vector2(clampf(plek[i].x, b.maat().x * 0.5 + 4.0, 266.0 - b.maat().x * 0.5), plek[i].y)
		b.z_index = 3000
		r.wereld.toneel().add_child(b)
		r._verder = false
		await r.tot(func() -> bool: return r._verder, 2.4 if not Hoofd.vlug else 0.3)
	await r.pauze(1.0)
