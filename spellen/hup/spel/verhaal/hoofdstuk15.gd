# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 15 (verhaal 3, 5): Kraai maar. Haan heeft zijn lied terug, en de zon springt over de heuvel. Woord voor woord in verhalen/uitgeschreven/hup-3.md.
## Wat het kind doet: het lied op volgorde leggen · meekraaien met een vinger op Haan · tikken op wie een schaduw heeft · het rijm: dag plakken · de ronde o · op Krul tikken, het weggetje af
const KRUL := Vector2(178, 296)
const WAAR := {"eend": [Vector2(104, 298), 0], "schaap": [Vector2(226, 320), 3], "geit": [Vector2(56, 348), 0], "haas": [Vector2(236, 352), 3]}
const IEDER: Array[String] = ["koe", "eend", "schaap", "geit", "haas"]
const WEG := [Vector2(178, 296), Vector2(206, 288), Vector2(238, 300), Vector2(286, 316)]      ## het erf af
const IN_DE_SCHADUW := Vector2(84, 268)
const O_BAAN := [Vector2(-20, 322), Vector2(146, 318)]
var r: Regie
var e: Erf
var hoog := 0.0                          ## zo ver is de zon al, 0 tot 1
var o: Sprite2D
var gezegd := {}

func speel(regie: Regie) -> void:
	r = regie
	e = Erf.new(r)
	var delen: Array[Callable] = [_volgorde, _kraaien, _krul_ook, _schaduw, _versje, _wind, _hup, _boven]
	var van := int(Brug.uit_adres("vanaf"))
	Erf.klaar([{"id": "zon", "vlak": [174, 64, 70, 70], "doet": [{"wacht": 60}]}, {"id": "paal", "vlak": [124, 206, 40, 48], "doet": [{"wacht": 60}]}])
	await r.begin("erf", {"avond": van < 2}, _zet_klaar.bind(van))
	for d in delen.slice(van): if not r.gestopt: await d.call()
	await r.klaar()

func _zet_klaar(van: int) -> void:
	e.zet_klaar("weg" if van < 2 else "recht")
	if van < 2: e.zet_randje(1)
	e.zet_kom()
	e.stro(WAAR["schaap"][0])
	r.zet("krul", KRUL, 3)
	r.kleed("krul", "krul@muts")
	for id: String in WAAR: r.zet(id, WAAR[id][0], WAAR[id][1])
	e.koe_op_de_paal(3, "slaapt" if van < 2 else "")
	r.zet("haan", Erf.PAAL, 0)
	_haan_op_koe()
	r.bij_tik = _klein

## Haan staat boven op de kop van Koe, en gaat mee als ze beweegt.
func _haan_op_koe() -> void:
	var h := r.dier("haan")
	if h == null: return
	h.zet_schaduw(false)
	h.zet_neer(r.voxel(e.op_koe()))
	h.z_index = 3000

func _klein(id: String) -> void:
	if id.begins_with("schaduw_"):
		e.recht(id.trim_prefix("schaduw_"))
		return
	match id:
		"zon": e.knipper()
		"kom":                                                  # de oude stemmen zitten er nog in: de loei, de kwaak, de blaat en het fluitje
			if r._spreekt != "" or r._wacht["soort"] in ["plak", "houvast"]: return
			for b: String in Erf.LIED:
				e.tril_kom(0.6)
				if not Hoofd.rust and not Hoofd.vlug: Geluid.stem("woord/" + b, -6.0)
				await r.pauze(0.42)
		"paal":                                                 # hij veert terug, recht. Nu staat Koe er niet meer op. Nu wel weer
			if e.paal == null or r.dier("koe") == null: return
			r.hoor("boing")
			Regie.wissel(e.paal, Erf.VEL, "paal_krom#0")
			if not Hoofd.rust: for q: String in ["koe", "haan"]: if r.dier(q) != null: r.dier(q).lijf().create_tween().tween_property(r.dier(q).lijf(), "position:y", 0.0, 0.55).from(-26.0).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			await r.pauze(0.5)
			if is_instance_valid(e.paal): Regie.wissel(e.paal, Erf.VEL, "paal_krom#3")
			r.hoor("kraak")
		"eend": if r._wacht["wat"] != "eend": r.hoor("kwak", -6.0)
		"schaap": r.hoor("blaat", -6.0)
		"geit": r.doe("geit", "kauwt", 900)

# ------------------------------------------------------------------ 1. de vier rode brokken, door elkaar

func _volgorde() -> void:
	r.stap("volgorde")
	await r.pauze(0.8)
	r.doe("haan", "wuif", 900)
	r.hoor("vleugels", -4.0)
	await r.brokken(["ke_eend", "ku_koe", "le_schaap", "ku_geit"], func() -> Vector2: return r.bek("haan"), "haan", true)
	var goed := ["ku_haan", "ke_haan", "le_haan", "ku_haan"]
	await r.leg_lied(goed, func(_lied: String) -> void:
		r.doe("haan", "sip", 900)                                 # hij schudt zijn kop, en het roze randje wiebelt
		e.zet_randje(2)
		await r.pauze(0.25)
		e.zet_randje(1)
		if not gezegd.has("goed"):
			gezegd["goed"] = true
			r.doe("eend", "juich", 900)
			await r.zeg("die_was_goed")
		else: r.hoor("kwak", -4.0), func() -> void: pass, [r.knik.bind(goed), r.hint_handje, func() -> void:
			await r.zeg("het_begint_met_ku")
			await r.hint_handje()], 3.0)
	await r.zeg("kukeleku_zacht")
	await r.harm.weg()
	r.harm.hide()
	e.groei("haan", 1.14, 0.4)                                    # hij slikt het in, en zijn borst wordt rond
	r.hoor("plop", -6.0)
	await r.pauze(0.6)

# ------------------------------------------------------------------ 2. kraai je mee?

func _kraaien() -> void:
	r.stap("kraaien")
	var h := r.dier("haan")
	if h == null: return
	h.draai(0)
	await r.zeg(["nu_echt", "kraai_je_mee", "zo_hard_je_kunt"])
	h.houding = "borst"
	r.hoor("blaas", -2.0)                                        # iedereen haalt adem
	for id: String in ["eend", "schaap", "geit", "haas", "krul"]: e.groei(id, 1.06, 0.6)
	await r.pauze(0.7)
	for id: String in ["eend", "schaap", "geit", "haas", "krul"]: e.groei(id, 1.0, 0.3)
	r.wereld.toon_ding("zon", true)
	await r.hou_vast("haan", 2.4, _begin_kraai, _stop_kraai, _hoger, [func() -> void:
		await r.wijs_hou("haan")
		, func() -> void:
			await r.zeg("leg_je_vinger_op_mij")
			await r.wijs_hou("haan")], 1.2)
	if r.gestopt or r.dier("haan") == null: return
	await _springt()

var kraaide := false
func _begin_kraai() -> void:
	kraaide = true
	var h := r.dier("haan")
	if h != null: h.houding = "kraait"
	r.zeg("kukeleku")
	e.groei("haan", 1.18, 0.2)

func _stop_kraai() -> void:
	var h := r.dier("haan")
	if h != null: h.houding = "borst"
	e.groei("haan", 1.06, 0.2)

## Hoe langer, hoe hoger de zon: eerst alleen het randje, dan kijkt hij er al half overheen.
func _hoger(g: float) -> void:
	if g <= hoog: return
	hoog = g
	e._weg_randje()
	e.stand = "half"
	e._op = Vector2(0, lerpf(Erf.ZAKT, 26.0, g))
	e._zet_zon()
	if g > 0.35: e.licht("dag")

func _springt() -> void:
	r.stap("springt")
	if r.dier("haan") == null: return
	r.dier("haan").houding = "kraait"
	e._weg_randje()
	e.licht("dag")
	e.stand = "recht"
	r.hoor("boing", 2.0)
	r.hoor("glinster")
	r.wereld.toon_ding("zon", true)
	await e._ga(Vector2.ZERO, 0.8)                               # de zon springt over de heuvel. Recht, rond, heel
	e.groei("haan", 1.0, 0.3)
	r.dier("koe").houding = ""
	r.doe("koe", "kraait", 1400)
	r.hoor("praat_koe", 2.0)
	_haan_op_koe()
	await r.pauze(0.4)
	r.doe("schaap", "juich", 1200)
	r.hoor("blaat")
	await r.pauze(0.3)
	r.doe("eend", "juich", 1400)
	r.hoor("kwak", 2.0)
	r.doe("haas", "juich", 1200)
	await r.pauze(0.9)
	if r.dier("haan") != null: r.dier("haan").houding = ""

# ------------------------------------------------------------------ 3. Krul is ook klaar

func _krul_ook() -> void:
	r.stap("krul_ook")
	await r.pauze(1.3)                                           # het wordt stil
	await r.zeg("krul_le")
	for id: String in r.wereld.dieren(): if id != "krul" and r.dier(id) != null: r.dier(id).kijk_naar(KRUL)
	await r.pauze(0.6)
	await r.zeg("krul_ku_klaar")
	await r.pauze(0.4)
	await r.zeg("zo")

# ------------------------------------------------------------------ 4. met de zon zijn ook de schaduwen terug

func _schaduw() -> void:
	r.stap("schaduw")
	e.schaduwen(["koe", "haan", "eend", "schaap", "geit", "haas"], {"koe": Vector2(141, 254), "haan": Vector2(196, 226)})
	var over := ["eend", "koe", "haan", "krul"]
	while not over.is_empty() and not r.gestopt:
		var wie := await r.tik_een(over, [func() -> void:
			for id: String in over: r.doe(id, "kijk", 700)
			await r.pauze(0.7), func() -> void: await r.wijs_tik(over[0])], 0)
		if wie == "": return
		over.erase(wie)
		await _doet_iets(wie)

func _doet_iets(wie: String) -> void:
	var s: Sprite2D = e.schim.get(wie)
	match wie:
		"koe":                                                  # haar schaduw ligt over het halve erf. Schaap gaat erin liggen
			if s != null and not Hoofd.rust: s.create_tween().tween_property(s, "scale", Vector2(1.12, 1.5), 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			r.hoor("praat_koe")
			r.doe("koe", "kraait", 800)
			await r.loop("schaap", [Vector2(150, 276), IN_DE_SCHADUW], 3)
			if r.dier("schaap") != null: r.dier("schaap").houding = "lig"
			r.hoor("zucht", -4.0)
			await r.pauze(0.5)
		"haan":                                                 # de zijne kraait nog een keer, zonder geluid
			for i in 6:
				if s == null or not is_instance_valid(s): break
				Regie.wissel(s, "hup_schaduw", "haan#kraait" + "AB"[i % 2])
				await r.pauze(0.22)
			if s != null and is_instance_valid(s): Regie.wissel(s, "hup_schaduw", "haan#rust")
		"eend":                                                 # ze schrikt van de hare
			if s != null: Regie.wissel(s, "hup_schaduw", "eend#schrikA")
			r.doe("eend", "schrik", 900)
			r.hoor("kwak")
			await r.zeg("wie_is_dat")
			if s != null and is_instance_valid(s): Regie.wissel(s, "hup_schaduw", "eend#rust")
		"krul":                                                 # hij heeft er geen. Dan komt er van het hek iets donkers aangekropen, heel langzaam
			r.doe("krul", "kijk", 1200)
			var k := e.leg("krul#rust", Vector2(262, 250), "", "hup_schaduw")
			k.z_index = 1
			await e_kruipt(k)
			await r.zeg("daar_ben_je")

func e_kruipt(k: Sprite2D) -> void:
	if Hoofd.rust:
		k.position = KRUL
		return
	for i in 4:
		if not is_instance_valid(k): return
		r.hoor("slijm", -8.0)
		Regie.wissel(k, "hup_schaduw", "krul#loop" + "AB"[i % 2])
		var t := k.create_tween()
		t.tween_property(k, "position", Vector2(262, 250).lerp(KRUL, (i + 1) / 4.0), 0.5).set_trans(Tween.TRANS_SINE)
		await t.finished
		await r.pauze(0.12)
	if is_instance_valid(k):
		Regie.wissel(k, "hup_schaduw", "krul#rust")
		e.schim["krul_zelf"] = k

# ------------------------------------------------------------------ 5. het versje: d · a · g, en iedereen zegt dag

func _versje() -> void:
	r.stap("versje")
	await _zeg_versje()
	await r.bollen(["d", "a", "g"])
	r.doe("eend", "juich", 900)
	await r.zeg_los("nacht", 1.2)
	await r.tot_geplakt(["dag"], [func() -> void:
		await _zeg_versje()
		await r.hint_klanken(), r.hint_handje, func() -> void:
			await r.zeg("wat_rijmt_op_mag")
			await r.hint_handje()])
	await r.pauze(0.2)
	await r.harm.weg()
	r.harm.hide()
	r.stap("dag")
	if r.dier("schaap") != null: r.dier("schaap").houding = ""
	for q: Array in [["eend", 0, "dag_eend"], ["koe", 0, "dag_koe"], ["schaap", 3, "dag_schaap"]]:      # tegen het kind, de een na de ander
		if r.dier(q[0]) == null: return
		r.dier(q[0]).draai(q[1])
		if q[0] != "koe": r.doe(q[0], "wuif", 1000)
		await r.zeg(q[2])
	r.doe("haan", "sip", 900)                                    # Haan buigt
	await r.pauze(1.0)

func _zeg_versje() -> void: await r.zeg(["kukeleku_zo_hard_het_mag", "de_zon_is_op"])

# ------------------------------------------------------------------ 6. er waait iets voorbij. Het is rond, met een gat erin

func _wind() -> void:
	r.stap("wind")
	if r.dier("krul") == null: return
	e.geen_schaduwen()
	r.hoor("windvlaag", 4.0)
	r.wereld.waai(1.0)
	for i in 3: r.wereld.deeltjes().strooi("blad", Vector2(60 + i * 60, 250), 5, 40.0)
	await r.pauze(0.7)
	var m := e.leg("muts_waait#0", r.dier("krul").voet() + Vector2(-4, -26))      # de muts van Mier waait van zijn kop, over het hek, weg
	m.z_index = 3000
	r.kleed("krul", "krul")
	r.doe("krul", "schrik", 800)
	if not Hoofd.rust:
		var van := m.position
		var t := m.create_tween()
		t.tween_method(func(g: float) -> void:
			m.position = van.lerp(Vector2(300, 120), g) + Vector2(sin(g * 9.0) * 12.0, -sin(g * PI) * 50.0)
			Regie.wissel(m, Erf.VEL, "muts_waait#%d" % (int(g * 14.0) % 4)), 0.0, 1.0, 1.8)
		t.tween_callback(m.queue_free)
	else: m.queue_free()
	await r.pauze(0.9)
	r.stap("o")
	e.weg_kom()
	o = e.leg("o#0", O_BAAN[0], "o")
	await _rol_o(Vector2(KRUL.x - 32, 316), 1.5)                  # laag over de grond. Het botst tegen Krul, en blijft even wiebelen
	r.hoor("bonk", -4.0)
	r.doe("krul", "schrik", 600)
	await _zegt_o()
	await r.tik("o", [_zegt_o, func() -> void: await r.wijs_tik("o")], 2.0)
	if r.gestopt: return
	await _rol_o(Vector2(KRUL.x - 10, 322), 0.5)
	await _zegt_o()
	r.eraf("o")
	_ver_weg()
	await _rol_o(Vector2(226, 312), 0.7)
	await _rol_o(Vector2(292, 318), 0.9)
	if o != null and is_instance_valid(o): o.hide()
	if r.dier("krul") != null: r.dier("krul").kijk_naar(Vector2(260, 312))
	await r.zeg("dat_is_een_o")

func _rol_o(naar: Vector2, s: float) -> void:
	if o == null or not is_instance_valid(o): return
	o.z_index = 2800
	if Hoofd.rust:
		o.position = naar
		return
	var van := o.position
	var t := o.create_tween()
	t.tween_method(func(g: float) -> void:
		o.position = van.lerp(naar, g) - Vector2(0, absf(sin(g * PI * 2.0)) * 7.0)
		Regie.wissel(o, Erf.VEL, "o#%d" % (int(o.position.x / 9.0 + 100.0) % 4)), 0.0, 1.0, s)
	await t.finished

func _zegt_o() -> void:
	if o == null or not is_instance_valid(o): return
	if not Hoofd.rust and not Hoofd.vlug: Geluid.stem("klank/o")
	if not Hoofd.rust: o.create_tween().tween_method(func(g: float) -> void: o.rotation = sin(g * 22.0) * 0.2 * (1.0 - g), 0.0, 1.0, 0.7)
	await r.pauze(0.8)

## Ver weg, hoog in de lucht, waait er nog meer voorbij. Te ver om te zien wat.
func _ver_weg() -> void:
	if Hoofd.rust or not r.op_plek(): return
	for i in 9:
		var s := Regie.beeld("gemeen", "deeltje/blad#%d" % (i % 3))
		s.modulate = Color(0.35, 0.32, 0.5, 0.75)
		s.position = Vector2(-12 - i * 26, 40 + (i * 37) % 70)
		s.z_index = 1
		r.wereld.toneel().add_child(s)
		var y: float = s.position.y
		var t := s.create_tween()
		t.tween_method(func(x: float) -> void: s.position = Vector2(x, y + sin(x * 0.05 + i) * 9.0), s.position.x, 300.0, 5.0)
		t.tween_callback(s.queue_free)

# ------------------------------------------------------------------ 7. Krul gaat kijken

func _hup() -> void:
	r.stap("hup")
	if r.dier("krul") == null: return
	e.weg_kom()
	r.kleed("krul", "krul")
	await r.zeg("die_hoort_hier_niet")
	for k in [2, 1, 0]:                                          # hij draait zich om. Dat duurt
		r.hoor("slijm", -6.0)
		r.doe("krul", "sip", 300)
		await r.pauze(0.55)
		if r.dier("krul") != null: r.dier("krul").draai(k)
	await r.zeg("ik_ga_kijken")
	r.zet_pad(WEG, 0.0)
	r._zet_krul()
	await r.tik("krul", [func() -> void: r.doe("krul", "kijk", 900), func() -> void: await r.wijs_tik("krul")], 2.0)
	if r.gestopt: return
	r.zeg("hup")
	await r.hup(26.0)
	await r.zeg(["dat_haalt_hij_nooit", "morgen_wel"])
	await r.tik("krul", [func() -> void: r.doe("krul", "kijk", 900), func() -> void: await r.wijs_tik("krul")])
	if r.gestopt: return
	r.zeg("hup")
	await r.hup(30.0)
	await r.pauze(0.4)

# ------------------------------------------------------------------ het haakje: het weggetje van boven, en het dorp waar het neerdwarrelt

func _boven() -> void:
	if r.gestopt: return
	e.brok.clear()
	await r.begin("wegboven", {}, func() -> void:
		r.mond_van["krul"] = Vector2(88, 118)
		Geluid.sfeer("ochtend"))
	r.stap("boven")
	r.bij_tik = Callable()
	await r.pauze(1.4)
	r.hoor("windvlaag", -4.0)
	await r.pauze(0.8)
	r.hoor("slijm", -4.0)
	r.wereld.toon("krultje", [{"beeld": "krultje#1", "ms": 300}, {"beeld": "krultje#0", "ms": 200}])
	await r.zeg("hup")
	await r.pauze(1.6)
