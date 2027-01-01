# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Foto's zonder browser, op een onzichtbaar scherm:   gereedschap/spel/foto.sh 360x640 <uit> krant | stad "Beest in gracht?" ... | titel | plek redactie
## krant = het bureau met een geplakte kop, de pers en de gedrukte krant; stad = de ochtend na elke kop die erachter staat.
var uit := ""
var nr := 0
var _h: Node
var _hoofdstuk := 1
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var m := a[0].split("x")
	uit = a[1]
	for i in 3:
		root.size = Vector2i(int(m[0]) * 2, int(m[1]) * 2)
		await process_frame
	root.content_scale_size = Vector2i(int(m[0]), int(m[1]))
	root.get_node("Staat").pad = "user://foto.json"
	root.get_node("Staat").begin_opnieuw()
	_h = load("res://hoofd.tscn").instantiate()
	root.add_child(_h)
	current_scene = _h
	await wacht(0.3)
	match a[2]:
		"titel":
			for k: String in ["Geen eend", "Bult in het water", "Beest in gracht!", "Beest in gracht?", "„Beest” in gracht"].slice(0 if a.size() < 4 else 5 - int(a[3])): root.get_node("Staat").druk(_krant(k), "1")
			await _h.ga("titel")
			await wacht(0.4)
			await foto("titel")
		"krant": await _bureau()
		"stad": for k: String in a.slice(3): await _stad(k)
		"stad3", "stad2", "stad4", "stad5":
			_hoofdstuk = int(a[2].right(1))
			for k: String in a.slice(3): await _stad(k)
		"deel": await _deel(a.slice(3))
		_: await call("_" + a[2], a.slice(3))
	quit()

func wacht(s: float) -> void:
	var t := 0.0
	while t < s:
		await process_frame
		t += root.get_process_delta_time()
func foto(naam: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%02d-%s.png" % [uit, nr, naam.validate_filename().replace(" ", "_")])
	nr += 1
func _krant(kop: String) -> Dictionary:
	var u: Dictionary = load("res://kern/stad.gd").lees_tekst(kop)
	return {"dag": "donderdag", "kop": u["kop"], "tekst": ["Scherp is hij niet."], "foto": "bult", "naam": "Foto: Meeuw.", "uitslag": u}

func _stad(kop: String) -> void:
	var r: Node = load("res://kern/regie.gd").new()
	_h.regie = r
	_h.add_child(r)
	var t: RefCounted = load("res://kern/tafereel.gd").van(_krant(kop), _hoofdstuk)
	await r.begin(t.plek(), t.gegevens(), func() -> void: t.zet_klaar(r))
	r._wacht = {"soort": "kijk", "wat": ""}
	await wacht(0.5)
	await foto(kop if kop != "" else "leeg")
	r.stop()

## Een stuk van een hoofdstuk: deel 2 _hal 1.5 4 ...      (de tellen waarop een foto komt; een tik gaat vanzelf verder)
func _deel(a: Array) -> void:
	var r: Node = load("res://kern/regie.gd").new()
	r.nummer = int(a[0])
	_h.regie = r
	_h.add_child(r)
	var s: RefCounted = load("res://verhaal/hoofdstuk%s.gd" % a[0]).new()
	s.r = r
	if a[1].ends_with("()"): s.call(a[1].trim_suffix("()"), 1)
	else: s.call(a[1])
	var t := 0.0
	for q: String in a.slice(2):
		while t < float(q):
			await process_frame
			t += root.get_process_delta_time()
			if fmod(t, 1.4) < 0.05:
				r._verder = true
				if r._wacht["soort"] == "tik" and r._vrij.has(r._wacht["wat"]): r._doe_vrij(r._wacht["wat"])
				if _h.blad() != null and t > float(q) - 0.0: _h.blad()._leg_weg()
		await foto("%s%s_%s" % [a[0], a[1], q])
	r.stop()

func _knip(k: Node, stuk: String, w: String, zin := false) -> void:
	k.toon(stuk, true)
	var v: Node = k._vel()
	for p in v.aantal():
		v.pagina = p
		for i in v.woorden.size(): if v.zichtbaar(i) and not v.voorkant() and load("res://kern/stad.gd").kaal(v.woorden[i]["t"]) == w and v.woorden[i]["weg"] == null:
			if zin:
				var z: Array = v.zin_van(i)
				v.kies(z[0], z[1])
			else: v.kies(i, i)
			k._knip_af(v)
			return

func _bureau() -> void:
	var k: Node = await _h.ga("krant", {"dag": "donderdag", "stukken": ["foto", "hotel", "stadhuis", "krat"], "foto": "bult", "nu": "foto"})
	await wacht(0.5)
	await foto("voorkant")
	var v: Node = k._vel()
	v.pagina = 1
	v.queue_redraw()
	await wacht(0.2)
	k._neer(k._blad.position + v.woorden[12]["r"].get_center())
	k._beweeg(k._blad.position + v.woorden[16]["r"].get_center())
	await wacht(0.1)
	await foto("veegt")
	k._los(k._blad.position + v.woorden[16]["r"].get_center())
	await wacht(0.14)
	await foto("vliegt")
	_knip(k, "hotel", "bult")
	_knip(k, "stadhuis", "gracht")
	_knip(k, "foto", "monster")
	_knip(k, "foto", "in")
	_knip(k, "foto", "scherp", true)
	_knip(k, "foto", "meeuw", true)
	await wacht(1.2)
	await foto("hand")
	k.toon("krant")
	await wacht(0.7)
	await foto("leeg")
	for w: String in ["monster", "in", "gracht"]:
		for s: Node in k.hand.duplicate(): if load("res://kern/stad.gd").kaal(s.tekst()) == w:
			k._uit = "hand"
			k._tik_strook(s)
			break
	for s: Node in k.hand.duplicate(): if s.foto != "" or s.zin:
		k._uit = "hand"
		k._tik_strook(s)
	k._neer(k._lood["!"].get_center())
	k._los(k._lood["!"].get_center())
	await wacht(1.0)
	await foto("geplakt")
	var s0: Node = k.kop[0]
	k._neer(k._blad.position + s0.midden())
	k._beweeg(k._blad.position + s0.midden() + Vector2(40, 90))
	await wacht(0.3)
	await foto("sleept")
	k._beweeg(k._blad.position + k.kop[0].midden() - Vector2(60, -30))
	k._los(k._blad.position + k.kop[0].midden() - Vector2(60, -30))
	await wacht(0.6)
	k.zeg("gratis")
	await wacht(0.3)
	await foto("enzo")
	k._verder = true
	k._druk_af()
	await wacht(1.0)
	await foto("rol")
	await wacht(2.4)
	await foto("gedrukt")

func _kantlijn(_a: Array) -> void:
	_h.vraag("kantlijn", {"id": "advertentie", "zin": "HET IS EEN TAK", "zegt": "kantlijn"})
	await wacht(0.3)
	var k: Node = _h.blad()
	for i in 6: k._veeg(k._vel.position + k._vel.eerste[i][1].get_center())
	await wacht(0.2)
	await foto("kantlijn_half")
	for i in range(6, 11): k._veeg(k._vel.position + k._vel.eerste[i][1].get_center())
	await wacht(1.3)
	await foto("kantlijn_af")


func _uitsnede(_a: Array) -> void:
	_h.vraag("uitsnede")
	await wacht(0.3)
	var k: Node = _h.blad()
	await foto("uitsnede_bult")
	for q: Array in k.PLAATSEN.slice(1):
		k._schuif(k._vak.position + q[1] * k._vak.size)
		await wacht(0.1)
		await foto("uitsnede_" + q[0])


func _recht(_a: Array) -> void:
	var k: Node = await _h.ga("krant", {"dag": "dinsdag", "stukken": ["havenboek3", "stadhuis4", "foto"], "foto": "laatste", "nu": "krant"})
	k.geef_oude_kop(_krant("Monster in gracht!"))
	_knip(k, "havenboek3", "stam")
	_knip(k, "foto", "was")
	_knip(k, "foto", "het")
	k.toon("krant", true)
	await wacht(0.4)
	for s: Node in k.hand.duplicate():
		k._uit = "hand"
		k._tik_strook(s)
	await wacht(1.0)
	await foto("recht_geplakt")
	k._druk_af()
	await wacht(3.6)
	await foto("recht_gedrukt")

func _stift(_a: Array) -> void:
	var l: Dictionary = load("res://ui/vel.gd").los()
	_h.vraag("stift", {"kop": l["pont_kop"], "tekst": [l["pont"]]})
	await wacht(0.3)
	var k: Node = _h.blad()
	for i in k._vel.woorden.size():
		if i % 7 in [0, 1, 2, 4]: k._vel.zwart[i] = true
		if i == 20: k._punt = k._vel.position + k._vel.woorden[i]["r"].get_center()
	k._vel.queue_redraw()
	k._laag.queue_redraw()
	await wacht(0.2)
	await foto("stift_bezig")
	k._vel.zwart.clear()
	k._leg_weg()
	await wacht(0.3)
	await foto("stift_raam")


func _la(_a: Array) -> void:
	var k: Node = await _h.ga("krant", {"dag": "zaterdag", "stukken": load("res://kern/regie.gd").stukken_tot(3), "foto": "pont", "nu": "wulp"})
	k.geef_foto("overkant")
	k.geef_strook("advertentie", ["het", "is", "een", "tak"])
	await wacht(0.6)
	await foto("la_0")
	k.toon("school", true)
	await wacht(0.3)
	await foto("la_school")
	k.toon("bakker", true)
	await wacht(0.2)
	await foto("la_bakker")
	k.toon("friet", true)
	await wacht(0.3)
	await foto("la_friet")
	k.toon("havenboek", true)
	await wacht(0.3)
	await foto("la_haven")

func _draad(_a: Array) -> void:
	var h: GDScript = load("res://verhaal/hoofdstuk2.gd")
	var s: Node = await _h.ga("draad", {"knipsels": h.KNIPSELS, "paren": h.PAREN, "nodig": "Beest of boomstam?"})
	await wacht(0.3)
	s._verbind("foto", "havenboek")
	s._vanaf = "krat"
	s._vinger = Vector2(150, 420)
	await wacht(1.3)
	await foto("draad")

func _spelletjes(_a: Array) -> void:
	for n: String in ["uitsnede", "getuige"]:
		await _h.ga("spelletjes", {"spel": n})
		await wacht(1.6)
		await foto(n + "_0")
		if n == "getuige":
			var g: Node = _h.scherm.find_children("*", "Control", true, false).filter(func(q: Node) -> bool: return q.get("fase") != null)[0]
			g.set("fase", "vertel")
			if g.has_method("vertel"): g.call("vertel")
			g.leg()
			g.enzo.zeg("Zeker weten? Helemaal? Want ik dacht zelf dat...")
			await wacht(1.5)
			await foto(n + "_1")

func _voordoen(_a: Array) -> void:
	var k: Node = await _h.ga("krant", {"dag": "donderdag", "stukken": ["foto", "hotel", "stadhuis", "krat"], "dicht": ["hotel"], "foto": "bult", "nu": "foto"})
	await wacht(0.4)
	k.doe_voor("hoek")
	await wacht(0.5)
	await foto("doe_hoek")
	k._vel().pagina = 1
	k.zeg("de_schaar")
	k.doe_voor("woord")
	await wacht(0.9)
	await foto("doe_woord")
	_knip(k, "foto", "monster")
	_knip(k, "foto", "schrijven")
	k.toon("krant", true)
	await wacht(0.8)
	k.doe_voor("sleep")
	await wacht(1.0)
	await foto("doe_sleep")
	for s: Node in k.hand.duplicate(): if s.foto == "":
		k._uit = "hand"
		k._tik_strook(s)
	await wacht(0.8)
	var t: Node = load("res://ui/strook.gd").teken_("?")
	k._strepen.add_child(t)
	k._uit = "bakje"
	k._laat_vallen(t, "kop", k.kop[-1].doel + Vector2(120, -10))
	await wacht(0.8)
	var s0: Node = k.kop[0]
	var waar: Vector2 = k._blad.position + s0.midden()
	k._neer(waar)
	k._los(waar)
	await wacht(0.3)
	print("KRUIS ", k._kruis_plek(), " ligt ", k._kruis.ligt if k._kruis != null else "-", " t ", k._t - k._kruis_t, " nu ", k.nu)
	await foto("kruisje")


func _mussen(_a: Array) -> void:
	load("res://hoofd.gd").set("vlug", true)
	_h.vraag("mussen")
	await wacht(0.5)
	await foto("mus_hoor")
	await wacht(2.2)
	await foto("mus_jij")
	var k: Node = _h.blad()
	k._werk = "ving"
	k._geef_door()
	await wacht(0.9)
	await foto("mus_door")
	await wacht(3.6)
	await foto("mus_einde")

func _lang(_a: Array) -> void:
	var S: GDScript = load("res://ui/strook.gd")
	var k: Node = await _h.ga("krant", {"dag": "donderdag", "stukken": ["foto", "hotel", "stadhuis", "krat"], "foto": "bult", "nu": "krant"})
	await wacht(0.3)
	_knip(k, "foto", "beest", true)
	k.toon("krant", true)
	await wacht(0.3)
	var s: Node = k.hand[-1]
	k._uit = "hand"
	k._haal_van_plek(s)
	k._laat_vallen(s, "kop", Vector2(170, 90))
	await wacht(1.0)
	var t: Node = S.teken_("?")
	k._strepen.add_child(t)
	k._uit = "bakje"
	k._laat_vallen(t, "kop", k.kop[0].doel + Vector2(k.kop[0].size.x * 0.5 + 10.0, -26))
	await wacht(1.0)
	var waar: Vector2 = k._blad.position + k.kop[0].midden()
	k._neer(waar)
	k._los(waar)
	await wacht(0.5)
	await foto("lang")
	var r: Node = load("res://kern/regie.gd").new()
	_h.regie = r
	_h.add_child(r)
	var Sd: GDScript = load("res://kern/stad.gd")
	var g: Dictionary = Sd.lees_tekst("Beest in gracht")
	g.merge({"kraam": "krokodil-,|walvis- en|beestknuffels", "vlaggen": 1, "kop": "", "grap": "gerucht"}, true)
	var tf: RefCounted = load("res://kern/tafereel.gd").van({"dag": "vrijdag", "kop": "", "uitslag": g, "stil": true}, 1)
	await r.begin(tf.plek(), tf.gegevens(), func() -> void: tf.zet_klaar(r))
	await wacht(0.5)
	await foto("na_gerucht")
	var u: Dictionary = Sd.lees([], {"zin": "Volgens mij is het een beest.", "foto": ""})
	tf = load("res://kern/tafereel.gd").van({"dag": "donderdag", "kop": "", "uitslag": u}, 1)
	await r.begin(tf.plek(), tf.gegevens(), func() -> void: tf.zet_klaar(r))
	r.lees("vandaag", load("res://kern/tafereel.gd").bericht(Sd.gevolg(u, 1), "donderdag"))
	await wacht(1.0)
	await foto("zonder_kop")

func _balk(_a: Array) -> void:
	var r: Node = load("res://kern/regie.gd").new()
	_h.regie = r
	_h.add_child(r)
	await r.begin("hotelhal", {}, func() -> void: r.zet_op("zeehond", "zeehond"))
	r.zeg("welkom")
	await wacht(0.4)
	await foto("ballon")
	r._verder = true
	await wacht(0.3)
	r._verder = true
	var b: Node = r.spul("boek_gasten#dicht", Vector2(222, 206), 60.0)
	r.pak("gastenboek", Rect2(196, 184, 52, 36), [], b)
	await wacht(3.0)
	await foto("gloed")
	r.stop()

## De ochtenden van verhaal 3:   foto.sh 360x640 <uit> ochtend3 11 gracht:munten gracht:hoed ...      (het getal is het hoofdstuk)
func _ochtend3(a: Array) -> void:
	root.get_node("Staat").onthoud("hoek_zin", true)
	for q: String in a.slice(1):
		var r: Node = load("res://kern/regie.gd").new()
		r.nummer = int(a[0])
		_h.regie = r
		_h.add_child(r)
		var S: GDScript = load("res://kern/stad.gd")
		S.verhaal = 3
		var o: RefCounted = load("res://kern/ochtend3.gd").new()
		o.r = r
		o.krant = {"dag": "woensdag", "kop": "Zie de krant", "tekst": [], "foto": "", "naam": "", "uitslag": S.lees_tekst("Zie de krant")}
		o.u = o.krant["uitslag"]
		o.u["toneel"] = q
		o.waar = q.get_slice(":", 0)
		o.wat = q.get_slice(":", 1)
		await r.begin(o.PLEK[o.waar], {}, o._zet)
		r._wacht = {"soort": "kijk", "wat": ""}
		await wacht(0.6)
		await foto("%s_%s" % [a[0], q.replace(":", "_")])
		r.stop()
