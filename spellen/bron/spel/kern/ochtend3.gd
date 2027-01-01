# SPDX-License-Identifier: GPL-3.0-or-later
class_name Ochtend3
extends RefCounted
## De ochtend in verhaal 3: de gracht, de pontkade, het stadhuis of de brug, met wie daar met je krant bezig is. Stad3 zegt waar.      await Ochtend3.speel(regie, krant, "verder")
const PLEK := {"gracht": "gracht", "kade": "pontkade", "stadhuis": "stadhuis"}
var r: Regie
var u := {}
var krant := {}
var waar := ""
var wat := ""

static func speel(regie: Regie, krant_: Dictionary, knop := "verder") -> void:
	var o := Ochtend3.new()
	o.r = regie
	o.krant = krant_
	o.u = krant_["uitslag"]
	o.waar = str(o.u["toneel"]).get_slice(":", 0)
	o.wat = str(o.u["toneel"]).get_slice(":", 1)
	if o.waar == "brug":
		await o._brug(knop)
		return
	await regie.begin(PLEK[o.waar], {}, o._zet)
	regie.stap("ochtend_" + o.waar + "_" + o.wat)
	if not regie.op_plek(): return
	await KrantVal.laat(regie._boven, krant_, regie)
	if regie.op_plek() and not krant_.get("stil", false): regie.paneel.leg_krant(krant_)
	await regie.rondkijken(knop)

## De broers lezen hem ook: dan zie je het uit het raam.
func _brug(knop: String) -> void:
	var v: Dictionary = u.duplicate(true)
	v.merge({"verhaal": 2, "voor": ["huib", "siem"] if wat == "kk" else [], "tegen": [], "onderwerp": "tram" if wat == "nacht" else "", "soort2": "", "foto": str(krant.get("foto", "")), "zin": ""}, true)
	var k := krant.duplicate()
	k["uitslag"] = v
	await BrugOchtend.speel(r, k, knop)

func _mens(wie: String, px: Vector2, kijkt: int, zin: Variant = null, houding := "", plaat := "") -> void:
	r.zet(wie, px, kijkt, houding, 0.0, plaat)
	if zin != null: r.vrij(wie, zin)
	else: r.vrij(wie, func() -> void: r.doe(wie, "kijk", 900))
func _blad(px: Vector2, om := false) -> void:
	var s := r.spul("spul_krantje", px, 30.0)
	if s != null: s.flip_v = om

func _zet() -> void:
	match waar:
		"gracht":
			for d: String in ["boomstam", "meeuw", "kraam", "knuffel", "vlaggen", "hekken", "bult"]: r.toon(d, false)
			r.zet("enzo", Tafereel.LUIFEL, 0)
			_gracht()
		"kade":
			r.toon("fles", false)
			r.toon("meeuwtje", false)
			r.beeld("luik", "luik#open")
			r.beeld("lichtjes", "lichtjes#aan")
			r.zet("enzo", Vector2(102, 170), 0)
			_kade()
		"stadhuis":
			r.zet("enzo", Vector2(178, 112), 0)                     # hij hangt onder het balkon
			_stadhuis()
	r.vrij("enzo", "iets_nieuws")
	var eerder: Array = Staat.weet("berichten", [])
	var tekst := Stad.gevolg(u, r.nummer, eerder)
	if wat == "ladder_op": tekst = Stad3.TEKST["kade:ladder_op"][0]
	if tekst == "": return
	if Stad.sjabloon != "": Staat.onthoud("berichten", (eerder + [Stad.sjabloon]).slice(-14))
	var px := Vector2(36, 346) if waar == "kade" else Vector2(236, 354)
	var b := Bordje.maak("vandaag", "krijt", 8.0)
	b.name = "bord_vandaag"
	b.position = px
	b.z_index = r.wereld.laag(px)
	r.wereld.toneel().add_child(b)
	r.raakvlak("vandaag", Rect2(px - Vector2(32, 36), Vector2(64, 40)), func() -> void: r.lees("vandaag", Tafereel.bericht(tekst, str(krant.get("dag", "")))))

func _gracht() -> void:
	match wat:
		"vergelijken":
			_mens("das", Vector2(110, 282), 0, "das_deze")
			_mens("haas", Vector2(176, 288), 3, "haas_verschillen")
			_mens("geit", Vector2(132, 322), 0, "geit_geproefd")
			for p: Vector2 in [Vector2(124, 276), Vector2(134, 282), Vector2(160, 282), Vector2(150, 288)]: _blad(p)
		"vragen":
			_mens("bever", Vector2(104, 292), 0, "bever_lijstje")
			_mens("haas", Vector2(166, 286), 3, "haas_gebeurd")
			_mens("das", Vector2(206, 306), 3, "das_deze")
			_blad(Vector2(192, 306))
		"hoed":
			r.spul("hoed_straat", Vector2(86, 318))
			r.raakvlak("hoed", Rect2(66, 290, 40, 34), func() -> void:
				r.hoor("druppel_1", -6.0)
				r.even_bord("Nat.", Vector2(86, 284), 1.6))
			_mens("reiger", Vector2(122, 300), 2, "reiger_hoed")
			_mens("haas", Vector2(176, 292), 3, "haas_gebeurd")
		"lijst":
			_mens("zeehond", Vector2(46, 196), 0, "zeehond_lijst")
			_blad(Vector2(66, 176))
			_mens("geit", Vector2(126, 300), 2, "geit_schouders")
			_mens("das", Vector2(184, 300), 3, "das_hardop")
		"eenden":
			for i in 4: _mens("eend" if i == 0 else "eend%d" % i, Vector2(82 + i * 38, 292 + i * 8), 0, "eend_hakken", "", "eend")
			_mens("meeuw", Vector2(212, 262), 3, "meeuw_teleurgesteld")
		"munten":
			r.spul("emmer_munten", Vector2(146, 306), 20.0)
			_mens("meeuw", Vector2(184, 308), 3, "meeuw_munten")
			_mens("haas", Vector2(108, 300), 0, "haas_bescheiden")
		"papegaai":
			_mens("geit", Vector2(104, 290), 0, "geit_papegaai")
			_mens("haas", Vector2(150, 296), 1, "haas_bescheiden")
			_mens("das", Vector2(196, 298), 2, "das_hardop")
			if r.nummer >= 15: _mens("aanhaal", Vector2(150, 250), 3, "aanhaal_een_zin", "", "papegaai@wind")
		"stil":
			_mens("das", Vector2(196, 306), 3, "das_hardop", "zit")
			_blad(Vector2(182, 308))
		"rustig":
			_mens("haas", Vector2(112, 284), 0, "haas_verschillen")
			_mens("das", Vector2(178, 296), 3, "das_hardop")
			_blad(Vector2(164, 296))
		_:                                                         # lezen: iedereen met zijn neus in de krant
			_mens("haas", Vector2(110, 286), 0, "haas_bescheiden")
			_mens("das", Vector2(162, 300), 3, "das_hardop")
			_mens("geit", Vector2(208, 292), 3, "geit_geproefd")
			for p: Vector2 in [Vector2(124, 282), Vector2(148, 298), Vector2(194, 288)]: _blad(p, p.x > 190.0)
	if r.nummer == 15 and bool(Staat.weet("hoek_zin", false)) and wat != "papegaai": _mens("aanhaal", Vector2(140, 256), 0, "aanhaal_een_zin", "", "papegaai@wind")

func _kade() -> void:
	match wat:
		"rij":
			_mens("zeehond", Vector2(152, 286), 3, "neemt_u", "bol3", "zeehond@mand")
			for i in 4: _mens(["geit", "haas", "das", "hamster"][i], Vector2(110 - i * 23, 300 + i * 7), 1, "geit_in_de_rij" if i == 0 else null)
			r.zet_op("otter", "bank")
			r.vrij("otter", "klopt")
		"zee":
			_mens("das", Vector2(112, 262), 1, "das_nat")
			_mens("haas", Vector2(146, 276), 1, "haas_niet_op", "wijs")
			_mens("geit", Vector2(84, 290), 1, "geit_schouders")
			if r.nummer >= 15: _mens("aanhaal", Vector2(182, 300), 1, "aanhaal_een_zin" if bool(Staat.weet("hoek_zin", false)) else "eerste_zin", "", "papegaai@wind")
		"hoi":
			_mens("das", Vector2(100, 282), 0, "das_hoi", "wuif")
			_mens("haas", Vector2(148, 284), 3, "haas_hoi", "wuif")
			_mens("geit", Vector2(118, 322), 0, "geit_hoi")
			r.zet_op("otter", "bank")
			r.vrij("otter", "klopt")
		"ladder", "ladder_op":
			var n := int(Staat.weet("ladder", 0)) + 1
			Staat.onthoud("ladder", n)
			if n > Stad3.LADDER: wat = "ladder_op"                  # de vierde keer komt er niemand
			r.spul("lantaarn_kade#aan" if wat == "ladder" else "lantaarn_kade#uit", Vector2(140, 268))
			r.spul("ladder#0", Vector2(154, 284), 4.0)
			r.punt("ladder", Vector2(154, 250))
			_mens("bever", Vector2(188, 300), 3, "bever_ladder" if wat == "ladder" else "bever_kijkt_zelf")
			_mens("das", Vector2(96, 300), 0, "das_hardop")
		"regen":
			_mens("das", Vector2(104, 290), 0, "das_nat")
			_mens("haas", Vector2(150, 284), 3, "haas_gebeurd")
			var bui := Bui.new()                                  # zon, een bui, en weer zon
			bui.r = r
			bui.z_index = 3200
			r.wereld.toneel().add_child(bui)
		_:
			r.zet("otter", Vector2(206, 196), 3, "", 2.0)
			r.vrij("otter", "dat_weet_ik")
			_mens("geit", Vector2(108, 290), 1, "geit_in_de_rij")
			_mens("haas", Vector2(146, 282), 1, "haas_bescheiden")

func _stadhuis() -> void:
	r.beeld("deur", "deur#open" if wat == "rij" else "deur#dicht")
	r.beeld("zaal", "zaal#vol" if wat == "rij" else "zaal#licht")
	r.toon("koord", wat == "rij")
	if wat == "rij":
		_mens("haas", Vector2(128, 268), 1, "haas_besluit")
		_mens("das", Vector2(150, 286), 2, "das_hardop")
		_mens("geit", Vector2(112, 306), 1, "geit_in_de_rij")
		_mens("hamster", Vector2(160, 318), 2)
		return
	r.zet_op("reiger", "reiger", "praat", "reiger@lintje" if r.nummer > 11 else "reiger")
	r.vrij("reiger", "reiger_volgt")
	r.beeld("hoed", "hoed#op")
	r.raakvlak("hoed", Rect2(160, 74, 40, 34), func() -> void:
		for b: String in ["half", "laag", "half", "op"]:
			r.beeld("hoed", "hoed#" + b)
			await r.pauze(0.3))
	_mens("haas", Vector2(108, 284), 1, "haas_besluit")
	_mens("geit", Vector2(168, 290), 2, "geit_in_de_rij")

## Wisselvallig: elke paar tellen een bui over de kade, en dan weer zon.
class Bui extends Node2D:
	const DUUR := 9.0
	const NAT := 4.2
	var r: Regie
	var _t := 0.0
	var _klonk := -1
	func _process(delta: float) -> void:
		_t += delta
		var n := int(_t / DUUR)
		if n != _klonk and r != null and r.op_plek():
			_klonk = n
			r.hoor("regen", -7.0)
		queue_redraw()
	func sterk() -> float: return 1.0 if Hoofd.rust else clampf(minf(fmod(_t, DUUR) * 1.6, (NAT - fmod(_t, DUUR)) * 1.6), 0.0, 1.0)
	func _draw() -> void:
		var s := sterk()
		if s <= 0.0: return
		draw_rect(Rect2(-60, -200, 400, 620), Color(0.2, 0.26, 0.42, 0.2 * s))
		for i in 90:
			if i > 90.0 * s: break
			var x := fposmod(i * 47.3, 300.0) - 10.0
			var y := fposmod(i * 83.7 + _t * 340.0, 400.0) - 30.0
			var p := Vector2(x - (y * 0.16), y).round()
			draw_line(p, p + Vector2(-1.5, 9), Color(0.86, 0.94, 1.0, 0.62), 1.0)
		for i in 16:                                              # en op de stenen springt het op
			if fposmod(_t * 3.0 + i * 0.37, 1.0) < 0.5 * s: draw_rect(Rect2(40 + fposmod(i * 61.0 + int(_t * 3.0) * 29.0, 190.0), 262 + fposmod(i * 23.0, 80.0), 3, 1), Color(0.9, 0.96, 1.0, 0.7))
