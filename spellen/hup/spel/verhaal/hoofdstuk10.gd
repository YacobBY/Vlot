# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 10 (verhaal 2, 5): Alle haltes. Krul is een bus. Woord voor woord in verhalen/uitgeschreven/hup-2.md.
## Wat het kind doet: toet plakken · de bus laten rijden, een duim per tik · wie er wacht aantikken, en hij stapt in · de spullen uitladen bij zee · het rijm: thuis plakken
const PAD := [Vector2(40, 304), Vector2(90, 306), Vector2(132, 322), Vector2(180, 342)]
const NAAR_ZEE := [Vector2(252, 340), Vector2(222, 338), Vector2(194, 334)]      ## een klein stukje verder: daar ligt een plas
const STOP1 := 51.0                      ## zo ver is de eerste halte, langs het pad
const STOP2 := 146.0
const HALTE1 := Vector2(116, 278)
const HALTE2 := Vector2(212, 332)
const MUIS := Vector2(140, 290)
const BED := Vector2(206, 346)           ## de pissebed
const RUPS := Vector2(236, 342)
const ZEE := Vector2(132, 324)           ## de grote plas
const EEND := Vector2(40, 344)
const DAK := Vector2(234, 236)
const LICHT := Color(1.0, 0.93, 0.82)    ## namiddag

var r: Regie
var poes: Sprite2D
var raam: Raam
var zee: Sprite2D
var haltes := {}
var tas := 0
var uitgeladen := 0

## Het raampje in zijn huisje, met wie eruit kijkt: het schuift mee met elke houding van Krul.
class Raam extends Sprite2D:
	var d: Node2D
	func _process(_dt: float) -> void:
		if not is_instance_valid(d): return
		var a := Platen.anker("dieren", d.atlas() + "/" + str(d._naam), "raam", d.kijkt)
		visible = a != Vector2.INF and d.kijkt in [0, 3]
		if visible: position = a + d.lijf().position
	func wie(naam: String) -> void: Regie.wissel(self, "hup_bus", "raam_" + naam)

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_toeter, _eend_helpt, _halte1, _halte2, _rups, _verder, _zee, _versje, _slapen]
	var van := int(Brug.uit_adres("vanaf"))
	Weggetje.klaar([{"id": "halte1", "vlak": [84, 214, 60, 62], "doet": [{"wacht": 60}]}, {"id": "halte2", "vlak": [190, 274, 48, 56], "doet": [{"wacht": 60}]}])
	if van < 6: await r.begin("beekweg", {}, _zet_klaar.bind(van))
	else: await _naar_zee(true)
	r.bij_tik = _klein
	for d in delen.slice(van): if not r.gestopt: await d.call()
	await r.klaar()

func _zet_klaar(van: int) -> void:
	for d: String in ["plas", "spoor", "damp"]: r.wereld.toon_ding(d, false)
	r.wereld.toneel().modulate = LICHT
	for q: Array in [["halte1", HALTE1], ["halte2", HALTE2]]:
		var s := Regie.beeld("hup_bus", q[0] + "#0")
		s.position = q[1]
		s.z_index = r.wereld.laag(q[1])
		r.wereld.toneel().add_child(s)
		haltes[q[0]] = s
	r.zet("krul", PAD[0], 0)
	r.kleed("krul", "krul@bus")
	r.zet_pad(PAD, 0.0 if van < 3 else STOP1 if van == 3 else STOP2)
	_raam("mier" if van < 3 else "muis" if van == 3 else "pissebed" if van == 4 else "vol")
	r.zet("eend", EEND, 0)
	if van < 3: _zet("muis", "hup_muis", MUIS)
	if van < 4: _zet("pissebed", "pissebed", BED)
	if van < 5: _zet("rups", "rups", RUPS)
	if van < 3:
		poes = Regie.beeld("dieren", "hup_poes/kijk/3")           # op de put, en ze kijkt naar de muis
		poes.position = DAK
		poes.z_index = 3000
		r.wereld.toneel().add_child(poes)
	else: r.zet("poes", Vector2(56, 322), 0)
	Geluid.sfeer("water")

func _zet(id: String, plaat: String, waar: Vector2) -> void:
	var v := r.voxel(waar)
	r.wereld.zet_dier({"id": id, "plaat": plaat, "x": v.x, "z": v.y, "kijkt": 3, "houding": ""})

func _raam(wie: String) -> void:
	var d := r.dier("krul")
	if d == null: return
	if raam == null or not is_instance_valid(raam) or raam.d != d:
		raam = Raam.new()
		raam.centered = false
		raam.d = d
		raam.z_index = 1
		d.add_child(raam)
	raam.wie(wie)

func _klein(id: String) -> void:
	if Weggetje.tik(r, id): return
	match id:
		"halte1", "halte2": _ting(id)
		"eend": r.hoor("kwak", -5.0)
		"poes": r.hoor("miauw", -6.0)
		"muis": if r._wacht["wat"] != "muis": _tas()
		"krul":
			if r._wacht["soort"] == "plak":                        # het gordijntje gaat dicht, en meteen weer open
				_raam("dicht")
				r.hoor("papier", -10.0)
				await r.pauze(0.5)
				if r.op_plek(): _raam("mier")
		"dashuis": pass

## Er gaat een belletje. Mier kijkt op haar pols. Daar zit niets.
func _ting(id: String) -> void:
	r.hoor("belletje", -6.0)
	var s: Sprite2D = haltes[id]
	for n in [1, 2, 1, 0]:
		if not is_instance_valid(s): return
		Regie.wissel(s, "hup_bus", "%s#%d" % [id, n])
		await r.pauze(0.13)

## Een kaas in zijn tas. De derde keer is er een hap uit, en de muis kijkt naar de rups.
func _tas() -> void:
	if r.dier("muis") == null or not r.op_plek(): return
	tas += 1
	var s := Regie.beeld("hup_bus", "muistas#%d" % (1 if tas > 2 else 0))
	s.position = r.dier("muis").voet() + Vector2(0, -38)
	s.z_index = 2900
	r.wereld.toneel().add_child(s)
	r.hoor("muis", -4.0)
	if tas > 2: r.hoor("hap", -6.0)
	await r.pauze(1.2)
	if is_instance_valid(s): s.queue_free()

# ------------------------------------------------------------------ 1. een bus moet toeteren: t · oe · t

func _toeter() -> void:
	r.stap("toeter")
	await r.pauze(0.8)
	await r.zeg(["bus_moet_toeteren", "ik_heb_geen_toeter", "dan_maak_je_er_een"])
	await r.bollen(["t", "oe", "t"], "krul", func() -> Vector2: return r.op_laag(r.dier("krul").voet() + Vector2(-10, -12)) if r.dier("krul") != null else Vector2(40, 200))
	r.wil_van = "krul"
	await r.tot_geplakt(["toet"], [r.hint_klanken, r.hint_handje, func() -> void:
		await r.zeg("plak_ze_vandaag_nog")
		await r.hint_handje()])
	await _toet()
	r.doe("krul", "schrik", 1000)                              # hij schrikt er zelf van
	await r.pauze(1.0)

func _toet() -> void:
	r.hoor("toet", 3.0)
	if r.op_plek(): r.wereld.beef(Vector2(1, 1), 0.15)
	r.doe("krul", "toet", 700)
	await r.pauze(0.6)

# ------------------------------------------------------------------ 2. Eend draait hem om. Het blijft toet

func _eend_helpt() -> void:
	r.stap("om")
	if not r.op_plek(): return
	if not r._harm_er():
		await r.bollen(["t", "oe", "t"])
		r.harm.schuif_samen()
		await r.tot(func() -> bool: return not r.harm.bezig, 3.0)
	r.harm.slot = true
	await r.zeg("ik_help")
	for i in 2:                                               # achterstevoren is het nog steeds toet
		await r.spring("eend", Vector2(118, 300), 30.0)
		if r.dier("eend") != null: r.dier("eend").opdracht("spring")
		r.hoor("kwak", -4.0)
		await r.harm.draai_om()
		await r.spring("eend", EEND, 24.0)
		await _toet()
		if i == 0: await r.pauze(0.4)
	r.doe("eend", "kijk", 1200)
	await r.zeg(["hij_doet_het_niet", "hij_doet_het_goed"])
	if is_instance_valid(r.harm): r.harm.slot = false
	await r.harm.weg()
	r.harm.hide()

# ------------------------------------------------------------------ rijden

## Zoveel tikken, en de bus is een halte verder. `tot_ver` = waar het pad daar is.
func _rijd(tikken: int, tot_ver: float) -> void:
	var van: float = r.spoor.ver
	for i in tikken:
		await r.tik("krul", [func() -> void: r.doe("krul", "wuif", 900), func() -> void: await r.wijs_tik("krul")], 2.5 if i == 0 else Regie.HINT_S)
		if r.gestopt: return
		r.zeg("hup")
		await r.hup((tot_ver - van) / tikken)
		if r.dier("poes") != null and i < tikken - 1:               # de poes komt erachteraan: een stap per hupje
			r.loop("poes", [r.dier("krul").voet() + Vector2(-44 if r.dier("krul").kijkt == 0 else 44, 10)])
		await r.pauze(0.1)

func _knip() -> void:
	r.hoor("knip", 2.0)
	r.wereld.deeltjes().strooi("blad", r.dier("krul").voet() + Vector2(0, -26), 2, 8.0)

## Iemand stapt in: hij springt naar het raampje, en weg is hij.
func _stapt_in(id: String, kijkt_eruit: String) -> void:
	if r.dier(id) == null or r.dier("krul") == null: return
	await r.spring(id, r.dier("krul").voet() + Vector2(-8, 2), 26.0)
	if r.op_plek(): r.wereld.haal_weg(id)
	r.hoor("plop")
	_raam(kijkt_eruit)
	if Hoofd.rust or r.dier("krul") == null: return
	var l: Sprite2D = r.dier("krul").lijf()
	l.create_tween().tween_property(l, "scale", Vector2.ONE, 0.25).from(Vector2(1.14, 0.9)).set_trans(Tween.TRANS_BACK)

# ------------------------------------------------------------------ 3. de eerste halte: een muis

func _halte1() -> void:
	r.stap("halte1")
	await _rijd(3, STOP1)
	await r.zeg(["halte_stop", "ik_sta_al"])
	await r.tik("muis", [func() -> void: r.doe("muis", "wijs", 1400), func() -> void:
		await r.zeg("daar_wacht_iemand")
		await r.wijs_tik("muis")], 2.5)
	if r.gestopt: return
	_knip()
	await r.zeg("een_muis_instappen")
	await _stapt_in("muis", "muis")
	if is_instance_valid(poes):                                 # op de put staat de poes op, en ze komt erachteraan
		poes.queue_free()
		r.zet("poes", Vector2(206, 276), 3)
		r.hoor("miauw", -4.0)
		await r.loop("poes", [Vector2(176, 300), Vector2(150, 310)], 3)
	await r.zeg("geen_poezen_in_de_bus")
	r.doe("poes", "lik", 1600)                                  # ze gaat zitten en wast een poot. Daarna loopt ze gewoon weer mee
	await r.pauze(1.2)

# ------------------------------------------------------------------ 4. de tweede halte: een pissebed

func _halte2() -> void:
	r.stap("halte2")
	await _rijd(3, STOP2)
	await r.zeg("ik_sta_al")
	await r.tik("pissebed", [func() -> void: r.doe("pissebed", "wijs", 1400), func() -> void:
		await r.zeg("daar_wacht_iemand")
		await r.wijs_tik("pissebed")], 2.5)
	if r.gestopt: return
	_knip()
	await r.zeg("een_pissebed_instappen")
	r.doe("pissebed", "rol", 900)                               # hij rolt zich op, en rolt naar binnen
	await r.pauze(0.6)
	r.hoor("schuif", -6.0)
	await _stapt_in("pissebed", "pissebed")

# ------------------------------------------------------------------ 5. een rups gaat naar binnen. En gaat naar binnen

func _rups() -> void:
	r.stap("rups")
	await r.tik("rups", [func() -> void: r.doe("rups", "wijs", 1400), func() -> void:
		await r.zeg("daar_wacht_iemand")
		await r.wijs_tik("rups")], 2.5)
	if r.gestopt: return
	_knip()
	await r.zeg("een_rups_instappen")
	if not r.op_plek(): return
	await r.spring("rups", r.dier("krul").voet() + Vector2(-18, 4), 16.0)
	if not r.op_plek(): return
	r.wereld.haal_weg("rups")
	var d := r.dier("krul")
	d.draai(0)
	var staart := Regie.beeld("hup_bus", "rups_staart#0")
	staart.z_index = 2
	staart.position = Platen.anker("dieren", "krul@bus/rust", "raam", 0)
	d.add_child(staart)
	for n in 4:
		if not is_instance_valid(staart): return
		Regie.wissel(staart, "hup_bus", "rups_staart#%d" % n)
		r.hoor("rek", -6.0)
		if n == 2:                                              # zijn kop komt er aan de andere kant alweer uit
			var kop := Regie.beeld("hup_bus", "rups_kop")
			kop.name = "kop"
			kop.position = Vector2(10, -4)
			kop.z_index = 2
			d.add_child(kop)
		await r.pauze(0.6)
	r.doe("eend", "juich", 1200)
	await r.zeg(["een_rups", "ik_zei_het_toch", "doorlopen"])
	if is_instance_valid(staart): staart.queue_free()
	if is_instance_valid(d) and d.has_node("kop"): d.get_node("kop").queue_free()
	_raam("vol")
	r.hoor("plop")
	if is_instance_valid(d): d.houding = "vol"                 # het huisje hangt scheef
	await r.pauze(0.9)
	if is_instance_valid(d): d.houding = ""

# ------------------------------------------------------------------ 6. sneller

func _verder() -> void:
	r.stap("sneller")
	await r.zeg(["sneller", "dit_is_snel"])
	if r.gestopt: return
	await _naar_zee(false)
	await _rijd(3, r.spoor.lang())
	await r.pauze(0.5)

## Hetzelfde weggetje, een klein stukje verder: achter de bus staat het rabarberblad nog gewoon in beeld. De paddenstoelen zijn we voorbij, dus nu is er plaats voor een strand.
func _naar_zee(er_al: bool) -> void:
	for g: Dictionary in Platen.plek("beekweg")["grapjes"]: if g["id"] in ["halte1", "halte2"]: g["vlak"] = [0, 0, 0, 0]
	haltes.clear()
	await r.begin("beekweg", {}, func() -> void:
		for d: String in ["plas", "spoor", "damp"]: r.wereld.toon_ding(d, false)
		r.wereld.toneel().modulate = LICHT
		zee = Regie.beeld("hup_weg", "regenplas1#0")
		zee.position = ZEE
		zee.z_index = 2
		r.wereld.toneel().add_child(zee)
		r.zet("krul", NAAR_ZEE[0], 3)
		r.kleed("krul", "krul@bus")
		r.zet_pad(NAAR_ZEE, 0.0)
		if er_al: r.spoor.ver = r.spoor.lang()
		r._zet_krul()
		if r.dier("krul") != null: r.dier("krul").draai(3)
		_raam("vol")
		r.zet("eend", Vector2(84, 332), 0)
		r.zet("poes", Vector2(238, 352) if er_al else Vector2(298, 350), 3)
		Geluid.sfeer("water"))

# ------------------------------------------------------------------ 7 en 8. de zee

const STRAND := {"muis": Vector2(70, 310), "pissebed": Vector2(142, 300), "rups": Vector2(214, 306), "mier": Vector2(106, 350)}
## Wat er uit de bus steekt, en waar het komt te liggen: een handdoek, de mand voor het eten, en de zon naar voren
const SPUL := [["uit_mat#0", Vector2(-18, -12), "mat", Vector2(38, 334)], ["uit_mand", Vector2(-12, -2), "mand", Vector2(246, 332)], ["uit_zon#0", Vector2(-14, -22), "parasol", Vector2(24, 342)], ["uit_muts#2", Vector2(-10, -4), "muts", Vector2.ZERO]]
var steekt: Sprite2D

func _zee() -> void:
	r.stap("zee")
	if not r.op_plek(): return
	r.doe("krul", "kijk", 1200)
	r.hoor("golf")
	await r.zeg("de_zee")
	await r.pauze(1.1)                                        # Krul kijkt naar de plas. Hij kijkt naar Mier. Hij zegt niets
	_raam("dicht")
	for q: Array in [["mier", "mier"], ["muis", "hup_muis"], ["pissebed", "pissebed"], ["rups", "rups"]]:      # iedereen stapt uit
		if not r.op_plek(): return
		var w: String = q[0]
		_zet(w, q[1], r.dier("krul").voet() + Vector2(-6, 2))
		r.hoor("plop", -4.0)
		await r.spring(w, STRAND[w], 22.0)
	_raam("donker")
	for i in SPUL.size():
		_steekt_uit(i)
		await r.tik("krul", [_zwaai_uit, func() -> void:
			await r.zeg("mijn_spullen_toe")
			await r.wijs_tik("krul")], 2.5)
		if r.gestopt: return
		await _laad_uit(i)
	r.doe("muis", "teen", 2200)                                # een teen in zee, op zijn rug in het water, een slokje
	r.doe("pissebed", "drijft", 2600)
	r.doe("rups", "hap", 1800)
	r.hoor("plonsje")
	await r.pauze(1.3)
	await _mijn_zee()

func _steekt_uit(i: int) -> void:
	var d := r.dier("krul")
	if d == null: return
	if is_instance_valid(steekt): steekt.queue_free()
	steekt = Regie.beeld("hup_spul2", SPUL[i][0])
	var p: Vector2 = SPUL[i][1]
	steekt.flip_h = d.kijkt == 3
	if d.kijkt == 3:                                           # hij kijkt nu naar links: dan zit het aan de andere kant
		p.x = -p.x
		steekt.offset.x = -steekt.offset.x - steekt.texture.get_width()
	steekt.position = p
	steekt.z_index = -1
	d.add_child(steekt)
	r.hoor("plop_los", -6.0)

func _zwaai_uit() -> void:
	r.hoor("zwiep", -10.0)
	if not is_instance_valid(steekt) or Hoofd.rust: return
	var t := steekt.create_tween()
	for h: float in [0.25, -0.2, 0.2, 0.0]: t.tween_property(steekt, "rotation", h, 0.14)
	await t.finished

func _laad_uit(i: int) -> void:
	if not r.op_plek(): return
	if is_instance_valid(steekt): steekt.queue_free()
	r.hoor("plop_los")
	r.hoor("schuif", -8.0)
	var wat: String = SPUL[i][2]
	if wat == "muts":                                          # de muts trekt ze aan. Het is haar zwembroek
		r.kleed("mier", "mier@zwem")
		r.doe("mier", "juich", 1200)
		r.hoor("poef", -4.0)
		await r.pauze(0.9)
		return
	var s: Sprite2D = Regie.beeld("hup_spul2", "parasol#0") if wat == "parasol" else Huisje.ding("slakkenhuis", wat + "#0")
	s.position = SPUL[i][3]
	s.z_index = r.wereld.laag(s.position) - (4 if wat == "mat" else 0)
	r.wereld.toneel().add_child(s)
	if not Hoofd.rust: s.create_tween().tween_property(s, "scale", Vector2.ONE, 0.3).from(Vector2(0.3, 0.3)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	r.hoor("plof", -6.0)
	r.doe("mier", "sjouw", 700)
	uitgeladen += 1
	await r.pauze(0.6)

func _mijn_zee() -> void:
	r.stap("mijn_zee")
	await r.spring("eend", ZEE + Vector2(0, 2), 30.0)          # ze past er precies in
	if not r.op_plek(): return
	r.hoor("plons")
	r.wereld.deeltjes().strooi("druppel", ZEE, 18, 26.0)
	r.doe("mier", "stampt", 1200)
	await r.zeg(["eend_dat_is_mijn_zee", "thee_graag"])
	await r.loop("poes", [Vector2(168, 346)], 3)
	r.doe("poes", "drinkt", 2400)
	r.hoor("slurp", -2.0)
	await r.zeg(["nu_drinkt_de_poes_de_zee", "niet_alles"])
	r.hoor("slurp", -6.0)
	await r.pauze(0.7)

# ------------------------------------------------------------------ 9. het versje: t · ui · s

func _versje() -> void:
	r.stap("versje")
	if not r.op_plek(): return
	if Hoofd.rust: r.wereld.toneel().modulate = Color(0.86, 0.72, 0.74)
	else: r.wereld.create_tween().tween_property(r.wereld.toneel(), "modulate", Color(0.86, 0.72, 0.74), 3.0)      # de zon zakt
	r.doe("muis", "gaapt", 1800)
	r.hoor("gaap", -6.0)
	await r.pauze(1.0)
	await _zeg_versje()
	await r.bollen(["t", "ui", "s"])
	r.doe("eend", "juich", 900)
	await r.zeg_los("zee_eend", 1.3)
	await r.tot_geplakt(["tuis"], [func() -> void:
		await _zeg_versje()
		await r.hint_klanken(), r.hint_handje, func() -> void:
			await r.zeg("wat_rijmt_op_muis")
			await r.hint_handje()])
	await r.harm.weg()
	r.harm.hide()
	if not r.op_plek() or r.dier("krul") == null: return
	for id: String in ["mier", "muis", "pissebed", "rups"]:     # de rups het laatst
		if r.dier(id) == null: continue
		await r.spring(id, r.dier("krul").voet() + Vector2(6, 2), 22.0)
		if r.op_plek(): r.wereld.haal_weg(id)
		r.hoor("plop", -4.0)
	_raam("vol")
	await _toet()

func _zeg_versje() -> void: await r.zeg(["iedereen_in", "volgende_halte"])

# ------------------------------------------------------------------ 10. vol is vol. En het haakje

func _slapen() -> void:
	if r.gestopt: return
	await r.begin("beekweg", {"avond": true}, func() -> void:
		for d: String in ["plas", "damp", "spoor"]: r.wereld.toon_ding(d, false)
		r.zet("krul", Vector2(64, 300), 0)
		r.kleed("krul", "krul@bus")
		_raam("slaap")
		Geluid.sfeer("nacht"))
	r.stap("slapen")
	r.bij_tik = func(id: String) -> void: if id == "krul": r.hoor("snurk", -10.0)
	await r.pauze(1.2)
	r.doe("krul", "sip", 1200)                                 # hij wil in zijn huisje kruipen, en komt tot zijn nek
	r.hoor("slijm", -6.0)
	await r.pauze(1.0)
	await r.zeg("vol_is_vol")
	if not r.op_plek(): return
	var d := r.dier("krul")
	var poot := Regie.beeld("hup_bus", "pootje#0")
	poot.position = Platen.anker("dieren", "krul@bus/rust", "raam", 0)
	poot.z_index = 2
	d.add_child(poot)
	await r.pauze(0.5)
	if is_instance_valid(poot): Regie.wissel(poot, "hup_bus", "pootje#1")
	await r.pauze(0.4)
	if not r.op_plek(): return
	r.kleed("krul", "krul@busmuts")                            # een pootje trekt de muts over zijn ogen
	raam = null
	_raam("slaap")
	r.hoor("poef", -10.0)
	await r.pauze(0.5)
	await r.zeg("dank_je")
	r.hoor("klik", -8.0)
	_raam("donker")
	d = r.dier("krul")
	if d != null: d.houding = "slaapt"
	await r.pauze(1.8)
	for i in 2:                                               # van ver, van de kant van het erf, een schor geluid
		Geluid.stem("klank/k")
		await r.pauze(0.5)
	await r.pauze(0.5)
	if is_instance_valid(d): d.houding = "gluurt"               # onder de muts gaat een oog open
	r.hoor("plop", -14.0)
	await r.pauze(0.8)
	await r.zeg("dat_was_ik_ook_niet")
	await r.pauze(0.8)
