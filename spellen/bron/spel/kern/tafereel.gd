# SPDX-License-Identifier: GPL-3.0-or-later
class_name Tafereel
extends RefCounted
## De gracht, de ochtend na jouw kop: wat er dicht is, wie er staat, wat er te koop is en wat ze zeggen. Stad (kern/stad.gd) rekent uit wat de stad denkt; hier wordt dat een plek om in rond te kijken.
##   var t := Tafereel.van(krant)     await r.begin("gracht", t.gegevens(), func(): t.zet_klaar(r))     t.leef(r)
## Plekken zijn in kunstpixels van de plek (270 x 360). Iedereen zegt alleen iets over wat er dan te zien is.
const LUIFEL := Vector2(77, 155)         ## hier hangt Enzo
const LANTAARN := Vector2(76, 224)       ## of hier
const RAMEN := [Vector2(52, 103), Vector2(69, 92), Vector2(101, 76), Vector2(227, 80), Vector2(227, 108), Vector2(86, 127)]
var krant := {}
var u := {}
var wat := "rustig"
var hoofdstuk := 0
var _r: Regie
var _kijkers: Array[String] = []

static func van(k: Dictionary, hoofdstuk_ := 0) -> Tafereel:
	var t := Tafereel.new()
	t.krant = k
	t.u = k["uitslag"]
	t.wat = str(t.u["tafereel"])
	t.hoofdstuk = hoofdstuk_
	t._zoek_plek()
	return t

func gegevens() -> Dictionary: return {"avond": wat == "luisteren" and kade == ""}

## Gaat de kop over de pont, Otter of het brood, dan is de ochtend op de pontkade te zien, en anders aan de gracht.
var kade := ""
func plek() -> String: return "gracht" if kade == "" else "pontkade"
func _zoek_plek() -> void:
	var w: Array = u.get("woorden", [])
	if u.has("kade"):                                            # de schrijver bedacht het zo
		kade = u["kade"]
		return
	if hoofdstuk in [1, 2] or wat in ["bang", "handel", "half"]: return
	var heeft := func(rij: Array) -> bool: return rij.any(func(q: String) -> bool: return q in w)
	if heeft.call(["otter", "pontbaas"]): kade = "kade_otter" if u["boos"] < 1.0 and not str(u["kop"]).ends_with("?") else "kade_otter_boos"
	elif heeft.call(["brood", "honger", "kruimel", "kapje", "krenten", "bakker", "krentenbrood"]): kade = "kade_brood"
	elif heeft.call(["pont", "overkant", "touwen", "gevaren", "steiger"]): kade = "kade_pont"
	u["kade"] = kade
func hints() -> Array: return []

func _mens(wie: String, px: Vector2, kijkt: int, zinnen: Variant = null, houding := "", hoog := 0.0, plaat := "") -> void:
	_r.zet(wie, px, kijkt, houding, hoog, plaat)
	if zinnen != null: _r.vrij(wie, zinnen)
	else: _r.vrij(wie, func() -> void: _r.doe(wie, "schrik", 700))

func _spul(naam: String, px: Vector2, voor := 0.0, spiegel := false) -> Sprite2D:
	if Regie.plaat_van(naam) != null:                            # de echte tekening, met zijn voetpunt iets hoger dan de onderkant
		var t := _r.spul(naam, px - Vector2(0, 5), voor + 5.0)
		t.flip_h = spiegel
		return t
	var s := Sprite2D.new()
	s.texture = load("res://beeld/krant/spul_%s.png" % naam)
	s.centered = false
	s.flip_h = spiegel
	s.position = px - Vector2(s.texture.get_width() * 0.5, s.texture.get_height())
	s.position = s.position.round()
	s.z_index = _r.wereld.laag(px + Vector2(0, voor))
	_r.wereld.toneel().add_child(s)
	return s

func _bord(tekst: String, px: Vector2, soort := "karton", poot := 10.0) -> Bordje:
	var b := Bordje.maak(tekst, soort, poot)
	b.position = px
	b.z_index = _r.wereld.laag(px)
	_r.wereld.toneel().add_child(b)
	return b

func _lint() -> void:
	var l := Bordje.Lint.new()
	l.a = Vector2(106, 226)
	l.b = Vector2(200, 226)
	l.z_index = _r.wereld.laag(Vector2(150, 242))
	_r.wereld.toneel().add_child(l)

func _ogen(n: int) -> void:
	for i in n:
		var o := Bordje.Ogen.new()
		o.position = RAMEN[i]
		o.z_index = 1
		_r.wereld.toneel().add_child(o)

func zet_klaar(r: Regie) -> void:
	_r = r
	if kade != "": return _pontkade()
	var dicht: bool = "gracht" in u["dicht"]
	for d: String in ["boomstam", "meeuw", "kraam", "knuffel", "vlaggen", "fotos"]: r.toon(d, false)
	r.toon("hekken", dicht)
	r.toon("bootjes", not dicht)
	r.toon("fotos", not dicht)
	r.toon("kranten", not "krant" in u["op"])
	if hoofdstuk >= 5: r.toon("bult", false)                     # Otter haalde hem eruit
	if dicht: _lint()
	r.zet("enzo", LUIFEL if not wat in ["bang"] else LANTAARN, 0)
	r.vrij("enzo", "iets_nieuws" if not krant.get("bij", "") == "x" else "iets_nieuws")
	match wat:
		"bang": _bang()
		"handel": _handel()
		"half": _half()
		"kijken": _kijken()
		"beledigd": _beledigd()
		"eenden": _eenden()
		"fietsen": _fietsen()
		"burgemeester": _burgemeester()
		"luisteren": _luisteren()
		"schouders": _schouders()
		"vrij": _vrij()
		"hotel": _hotel()
		_: _rustig()
	if u.has("vlaggen"): r.toon("vlaggen")
	if u.has("kraam") and wat != "handel":
		r.toon("kraam")
		_bord(str(u["kraam"]), Vector2(150, 348), "karton", 6.0)
	if u.has("bord"): _bord(str(u["bord"]), Vector2(70, 350), "krijt", 8.0)
	if u["grap"] == "opgegeten" and u["wie_boos"] in ["otter", "pontbaas"]: _mens("otter", Vector2(140, 322), 3, "otter_opgegeten")
	if "krant" in u["op"]: _bord("De Bron|is op", Vector2(33, 304), "wit", 6.0)
	if str(u.get("recht", "")) != "": _rechtgezet()
	if hoofdstuk == 1 and str(krant.get("foto", "")) != "" and str(krant.get("naam", "")) == "":      # zijn naam staat er niet bij: Meeuw laat een briefje achter
		_spul("briefje", Vector2(56, 262), 40.0)
		_r.raakvlak("briefje", Rect2(40, 240, 34, 30), func() -> void: _r.lees("briefje", {"soort": "briefje", "tab": "", "tekst": ["Naam vergeten.", "Twee munten erbij.", "Meeuw"]}))
	_nieuws()

## Je zette iets recht, even groot als toen je het fout had. Die krant bewaart iedereen: hij hangt achter de ramen.
func _rechtgezet() -> void:
	for p: Vector2 in [Vector2(52, 108), Vector2(86, 132), Vector2(227, 84), Vector2(227, 112)]:
		var s := _spul("krantje", p + Vector2(0, 8), -400.0)
		s.scale = Vector2(0.62, 0.62)
		s.z_index = 2
	_mens("bever", Vector2(92, 330), 0, "bever_rechtgezet")

## Op het aanplakbord staat wat er die dag in de stad gebeurt. Het kind kan het lezen, en er morgen weer uit knippen.
func _nieuws() -> void:
	var eerder: Array = Staat.weet("berichten", [])                # de stad zegt niet twee keer achter elkaar hetzelfde
	var tekst := Stad.gevolg(u, hoofdstuk, eerder)
	if tekst == "": return
	if Stad.sjabloon != "": Staat.onthoud("berichten", (eerder + [Stad.sjabloon]).slice(-14))
	var b := _bord("vandaag", Vector2(236, 354) if kade == "" else Vector2(36, 346), "krijt", 8.0)
	b.name = "bord_vandaag"
	_r.raakvlak("vandaag", Rect2(206, 318, 62, 40) if kade == "" else Rect2(4, 310, 64, 40), func() -> void: _r.lees("vandaag", bericht(tekst, str(krant.get("dag", "")))))

static func bericht(tekst: String, dag: String) -> Dictionary:
	return {"soort": "krant", "tab": "vandaag", "kop": "Vandaag in Monding", "tekst": ([dag.capitalize() + "."] if dag != "" else []) + Array(tekst.replace(". ", ".|").replace("? ", "?|").split("|"))}

## De pontkade, de ochtend na een kop over de pont, Otter of het brood.
func _pontkade() -> void:
	_r.toon("fles", false)
	_r.toon("meeuwtje", false)
	_r.beeld("luik", "luik#open")
	var vaart := hoofdstuk >= 5
	_r.beeld("lichtjes", "lichtjes#aan" if vaart else "lichtjes#uit")
	if not vaart: _r.spul("touwen#3", Vector2.ZERO).z_index = _r.wereld.laag(Vector2(135, 240))
	_r.zet("enzo", Vector2(102, 170), 0)                         # aan de luifel van de snackbar
	_r.vrij("enzo", "iets_nieuws")
	match kade:
		"kade_brood":
			for p: Vector2 in [Vector2(70, 268), Vector2(98, 272), Vector2(126, 268), Vector2(84, 258), Vector2(112, 258), Vector2(98, 246), Vector2(154, 274), Vector2(56, 282), Vector2(140, 258), Vector2(126, 246), Vector2(112, 234)]: _spul("mand", p, 282.0 - p.y)
			_mens("bakker", Vector2(162, 306), 3, "bakker_brood")
			_mens("haas", Vector2(96, 318), 1, "haas_brood")
			_r.zet_op("otter", "bank", "sip")
			_r.vrij("otter", "negen_kruimels")
		"kade_otter", "kade_otter_boos":
			_r.zet_op("otter", "bank", "" if kade == "kade_otter" else "sip")
			_r.vrij("otter", "klopt" if kade == "kade_otter" else "vraagteken")
			if kade == "kade_otter":
				_spul("thermos", Vector2(158, 314), 20.0)            # met een deken erbij; hij weet niet van wie
				_mens("das", Vector2(92, 306), 0, "das_deken")
			else: _mens("geit", Vector2(112, 306), 0, "geit_rij")
		"kade_mooi":
			_r.zet("otter", Vector2(206, 196), 3, "blij", 2.0)
			_r.vrij("otter", "vaar_niet")
			_mens("geit", Vector2(112, 300), 1, "geit_rij")
			_mens("das", Vector2(152, 306), 1)
		_:
			_r.zet_op("otter", "bank", "sip")
			_r.vrij("otter", "vaar_niet")
			for i in 4: _mens(["geit", "haas", "das", "hamster"][i], Vector2(148 - i * 30, 268 + i * 15), 1, ["geit_rij", "haas_brood", "geit_rij", null][i] if i != 1 else null)
			_mens("reiger", Vector2(96, 262), 0, "reiger_pont")
	_nieuws()

func _bang() -> void:
	_spul("roeispaan", Vector2(62, 178), 60.0)
	_ogen(6)
	_bord("DICHT", Vector2(152, 258), "geel", 12.0)
	_mens("zeehond", Vector2(46, 196), 0, "zeehond_bootjes")
	_mens("reiger", Vector2(206, 324), 3, "reiger_bang")
	_r.vrij("gluurder", func() -> void: _r.wereld.speel_grapje("raam"))

func _handel() -> void:
	_r.toon("kraam")
	_r.toon("knuffel")
	_r.toon("vlaggen")
	_ogen(4)
	var w: String = {"monster": "MONSTER-|KNUFFELS", "beest": "BEESTEN-|KNUFFELS"}.get(u["over"], "VERREKIJKERS")
	_bord(w, Vector2(146, 346), "karton", 6.0)
	_mens("meeuw", Vector2(202, 328), 3, "meeuw_kraam")
	_mens("haas", Vector2(122, 300), 1, "haas_hek")
	_mens("zeehond", Vector2(46, 196), 0, "zeehond_bootjes")

func _half() -> void:
	_bord("DICHT", Vector2(152, 256), "geel", 12.0)
	_mens("das", Vector2(112, 300), 1, "half_hek")
	_mens("geit", Vector2(160, 296), 1, "geit_broodje")
	_mens("haas", Vector2(206, 300), 2, "haas_hek")
	_kijkers = ["das", "geit", "haas"]
	_ogen(2)

func _kijken() -> void:
	_mens("haas", Vector2(112, 262), 1, "haas_wijst")
	_mens("geit", Vector2(150, 258), 1, "geit_broodje")
	_spul("broodje", Vector2(168, 240), 60.0)
	_spul("klapstoel", Vector2(186, 274), -4.0)
	_mens("das", Vector2(188, 272), 2, "das_klapstoel", "zit")
	_mens("ezel", Vector2(232, 292), 2)
	_mens("hamster", Vector2(132, 296), 1)
	_spul("broodje", Vector2(142, 284), 60.0)
	_kijkers = ["haas", "geit", "das", "ezel", "hamster"]
	if u["grap"] == "weg": _bord("Hier lag het", Vector2(64, 350), "geel", 8.0)
	elif u["verkocht"] > 380 and not u.has("bord"): _bord("broodjes op", Vector2(64, 350), "krijt", 8.0)

func _beledigd() -> void:
	var wie: String = u["wie_boos"]
	match wie:
		"zeehond": _mens("zeehond", Vector2(92, 214), 1, "zeehond_beledigd", "sip")
		"reiger": _mens("reiger", Vector2(150, 300), 1, "reiger_beledigd")
		"otter": _mens("otter", Vector2(140, 300), 1, "vraagteken" if Zinnen.alle().has("vraagteken") else "otter_opgegeten", "sip")
		_: _mens("meeuw", Vector2(102, 250), 1, "aanhalingstekens" if u["waarom"] == "aanhaling" else "meeuw_teleurgesteld", "", 8.0)
	if u["grap"] == "schiet":                                    # hij schoot een foto, maar dat lees je niet
		_bord("WAAROM?", Vector2(66, 350), "karton", 10.0)
		_mens("haas", Vector2(132, 286), 2)
		_mens("geit", Vector2(176, 300), 2)
	_mens("das", Vector2(204, 312), 3, "das_rustig")
	_spul("krantje", Vector2(190, 308), 30.0)

func _eenden() -> void:
	var boos: bool = u["boos"] > 0.0
	for i in 4:
		var id := "eend" if i == 0 else "eend%d" % i
		_mens(id, Vector2(78 + i * 40, 290 + i * 9), 3 if boos else 0, "eend_beledigd" if boos else "eend_trots", "sip" if boos else "blij", 0.0, "eend")
	_mens("geit", Vector2(232, 300), 3)

func _fietsen() -> void:
	for p: Vector2 in [Vector2(56, 330), Vector2(96, 346), Vector2(142, 334), Vector2(188, 348), Vector2(226, 330), Vector2(118, 312)]: _spul("fiets", p, 0.0, int(p.x) % 4 == 0)
	_spul("haak", Vector2(132, 262), 30.0)
	_spul("haak", Vector2(190, 266), 30.0)
	_mens("geit", Vector2(112, 268), 1, "geit_fiets")
	_mens("bever", Vector2(172, 268), 1, "bever_fiets")

func _burgemeester() -> void:
	var h := _r.spul("hoed_brug#0", Vector2(152, 139))            # de hoed achter de brug: tik erop, en hij zakt (of hij schudt nee)
	h.z_index = 1
	var nee: bool = "gracht" in u.get("woorden", []) or "gevallen" in u.get("woorden", [])
	var weg := [false]
	_r.raakvlak("hoed", Rect2(130, 108, 42, 38), func() -> void:
		if weg[0]: return
		weg[0] = true
		_r.hoor("glijdt", -8.0)
		for b: String in (["links", "rechts", "links", "rechts", "0"] if nee else ["1", "2", "3"]):
			_r.wissel(h, "hoed_brug#" + b)
			await _r.pauze(0.18)
		if nee: weg[0] = false
		elif is_instance_valid(h): h.visible = false)
	_mens("reiger", Vector2(212, 306), 3, "reiger_burgemeester")
	_mens("haas", Vector2(172, 300), 0, "haas_burgemeester")
	_mens("das", Vector2(132, 312), 0)
	_mens("geit", Vector2(90, 324), 0)
	_bord("stadhuis|achteraan|aansluiten", Vector2(52, 346), "wit", 6.0)

func _luisteren() -> void:
	_mens("geit", Vector2(112, 264), 1, "geit_luistert")
	_mens("das", Vector2(156, 258), 1, "das_luistert")
	_mens("haas", Vector2(196, 268), 2)
	_mens("hamster", Vector2(134, 298), 1)
	_mens("ezel", Vector2(234, 294), 2)
	_ogen(3)

## Iedereen uit het hotel staat buiten, met zijn koffers.
func _hotel() -> void:
	for p: Vector2 in [Vector2(92, 282), Vector2(150, 288), Vector2(206, 296), Vector2(128, 318)]: _spul("koffer", p, 0.0)
	_mens("geit", Vector2(112, 278), 0, "geit_hotel")
	_mens("haas", Vector2(172, 282), 3, "haas_hotel")
	_mens("ezel", Vector2(232, 304), 3)
	_mens("hamster", Vector2(104, 322), 0)
	_mens("zeehond", Vector2(46, 196), 0, "zeehond_hotel", "sip")
	_ogen(1)

func _schouders() -> void:
	if int(Staat.weet("schouders", 0)) % 2 == 1:                 # de tweede keer staan er anderen
		Staat.onthoud("schouders", int(Staat.weet("schouders", 0)) + 1)
		_mens("geit", Vector2(108, 302), 0, "geit_schouders")
		_mens("haas", Vector2(176, 308), 3, "haas_schouders")
		_mens("zeehond", Vector2(46, 196), 0, "zeehond_schouders")
		_spul("krantje", Vector2(128, 304), 30.0)
		return
	Staat.onthoud("schouders", int(Staat.weet("schouders", 0)) + 1)
	_mens("bever", Vector2(104, 304), 0, "bever_schouders")
	var k := _spul("krantje", Vector2(120, 306), 30.0)
	k.flip_v = true
	_mens("das", Vector2(176, 312), 3, "das_schouders")
	_spul("krantje", Vector2(160, 312), 30.0)

func _vrij() -> void:
	_mens("geit", Vector2(112, 266), 1, "allemaal_vrij", "zit")
	_spul("broodje", Vector2(132, 262), 60.0)
	_mens("haas", Vector2(160, 262), 1, null, "lig")
	_mens("das", Vector2(204, 282), 2, null, "slaapt")
	_mens("zeehond", Vector2(128, 322), 0, null, "slaapt")
	_mens("reiger", Vector2(232, 318), 3)
	_bord("vandaag vrij", Vector2(70, 346), "krijt", 8.0)

func _rustig() -> void:
	if hoofdstuk >= 5:                                           # de bult is uit het water: dan gaat het over de krant zelf
		_mens("haas", Vector2(158, 268), 0, "haas_bescheiden")
		_mens("das", Vector2(212, 304), 3, "das_hardop")
		_spul("krantje", Vector2(198, 308), 30.0)
	else:
		_mens("haas", Vector2(158, 268), 1, "haas_rustig")
		_mens("das", Vector2(212, 304), 2, "das_rustig")
	_r.zet("meeuw", Vector2(102, 250), 0, "", 8.0)
	_r.vrij("meeuw", "meeuw_teleurgesteld")

## Zolang je er bent: wie naar het water kijkt wijst af en toe, en dan kijken ze allemaal. Loopt ernaast; het verhaal wacht er niet op.
func leef(r: Regie) -> void:
	if Hoofd.rust: return
	while r.op_plek() and not _kijkers.is_empty():
		await r.pauze(randf_range(2.6, 4.2))
		if not r.op_plek(): return
		var wie: String = _kijkers.pick_random()
		if r._spreekt == "":
			r.doe(wie, "wijs", 1300)
			if randf() < 0.5: r.wereld.speel_grapje("bult")
			await r.pauze(0.35)
			for q: String in _kijkers: if q != wie and r.op_plek(): r.doe(q, "kijk", 1000)
	while r.op_plek() and wat == "luisteren":
		await r.pauze(6.0)
		if not r.op_plek(): return
		r.hoor("plonsje_1")
		for q: String in ["geit", "das", "haas", "hamster", "ezel"]: r.doe(q, "schrik", 600)
		return
