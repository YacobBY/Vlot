# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Verhaal 2 (Artikel 9), hoofdstukje 2: Elke nacht een. Woord voor woord naar verhalen/uitgeschreven/tenzij-2.md.
## Elke ochtend hangt er een bordje bij, en alles wat er al hing geldt ook nog. Aan het eind sta je met een emmer op je hoofd voor het oudste bordje van de kade.
const HIER := Vector2(146, 318)
var r: Regie
var k: Kade
var _bezig := false
var _er := false
var _omgedraaid := false
var _gezegd := {}

func speel(regie: Regie) -> void:
	r = regie
	k = Kade.new(r)
	await r.begin("sluiskade", {"staplek": "speler", "dicht": ["straat"], "blijf": true}, _zet_klaar)
	for d: Callable in [_tweede, _derde, _vierde, _de_kaart, _naar_de_deur, _door_het_gat, _zuidwester].slice(mini(Hoofd.begin_bij(), 5)): if not r.gestopt: await d.call()
	await r.klaar(8)

func _zet_klaar() -> void:
	var van := Hoofd.begin_bij()
	k.klaarzetten(2 if van < 1 else 2 if van == 1 else 3 if van == 2 else 4)
	r.figuur.zet_neer(k.px(HIER if van < 5 else Kade.STREEP))
	r.figuur.draai(0)
	var m: Node2D = r.wereld.dier("maatje")
	m.zet_neer(k.px(Vector2(104, 324)))
	m.draai(1)
	r.vul_tas([])
	k.wat_hangt(1 if van < 2 else van if van < 4 else 4)
	r.handen.mag_slepen = false
	r.handen.mag_lopen = false
	r.bij_tik = _tik
	r.bij_verandering = k.kijk_door_emmer
	if van >= 2:                                                      # voor proeven en foto's: ?vanaf=3 begint bij de kaart
		r.figuur.zet("hand", "emmer")
		k.emmer("maatje", true, "k_emmertje#boven", Vector2(0, 2))
	r.fluistert = van >= 3

func _nu(wat: String) -> void: r._wacht = {"soort": "eigen", "wat": wat}
func _wijs(ding: String) -> Callable: return func() -> void: if r.op_plek(): r.handen.wijs_tik(r._vlak_van(ding).get_center())

# ------------------------------------------------------------------ 1. wie de sluis ziet

func _tweede() -> void:
	r.stap("tweede")
	await r.pauze(0.4)
	k.toon_kaart(1)
	await r.zeg("ik_prik_ze_op_de_kaart")
	if r.gestopt: return
	k.kaart_weg()
	await k.lees_bordje(1)
	if r.gestopt: return
	_draai_om()
	r.handen.figuur_tik = func() -> void:                             # draai je hem terug, dan ziet hij de sluis, en draait weer
		_getikt_om += 1
		_ziet_hem()
	_nu("omdraaien")
	await r.tot(func() -> bool: return _getikt_om >= 2, 4.0)
	await r.pauze(0.6)
	r.handen.figuur_tik = Callable()
	r._wacht = {"soort": "", "wat": ""}
	if r.gestopt: return
	k.toon_kaart(2)
	await r.zeg("met_onze_rug_ernaartoe")
	if r.gestopt: return
	k.kaart_weg()
	var n := k.zet("raaf", "raaf", Vector2(300, 326), 0)              # Raaf loopt achteruit langs, ziet de deur, draait zich om, en houdt zijn boekje voor zijn ogen
	await k.ga("raaf", Vector2(206, 326), true)
	if r.gestopt: return
	n.draai(1)
	await r.pauze(0.5)
	if r.gestopt: return
	r.hoor("zwiep", -6.0)
	n.draai(0)
	n.houding = "leest"
	await r.zeg("wie_hangt_een_bord_op")
	await k.ga("raaf", Vector2(-44, 336), true)
	k.weg("raaf")
var _getikt_om := 0

func _draai_om() -> void:
	r.hoor("zwiep")
	r.figuur.draai(3)
	r.wereld.dier("maatje").draai(0)
	r.figuur.doe("schrik", 300)

func _ziet_hem() -> void:
	r.figuur.draai(0)
	r.hoor("boing", -6.0)
	r.deeltjes("ster", r.figuur.vlak().get_center() - Vector2(0, 26), 3, 8.0)
	await r.pauze(0.45)
	if r.op_plek():
		r.hoor("zwiep", -4.0)
		r.figuur.draai(3)

# ------------------------------------------------------------------ 2. men draagt een emmer

func _derde() -> void:
	r.stap("derde")
	await k.nacht(2)
	await k.lees_bordje(2)
	if r.gestopt: return
	await _emmer_komt()
	r.handen.mag_slepen = true
	r.handen.los = {"emmer_los": "emmer"}
	_nu("emmer")
	var doe := func() -> void: if r.op_plek() and r.handen.los.has("emmer_los") and r.handen._vlak_los("emmer_los").has_area(): r.handen.doe_voor(r.handen._vlak_los("emmer_los").get_center(), r.handen._kring("hand"), "emmer")
	await r.wacht_op(func() -> bool: return Regels.klopt("kade_draagt", r.figuur.t) and r.handen.sleept == "", [["nog_geen_dragen", doe], ["de_grond_mag_hij_niet_raken", doe], doe])
	if r.gestopt: return
	r._wacht = {"soort": "", "wat": ""}
	k.emmer("maatje", true, "k_emmertje#boven", Vector2(0, 2))
	r.hoor("klik")
	await r.pauze(0.9)
	await _optocht()

## De berg komt in beweging: er rolt er een naar je toe.
func _emmer_komt() -> void:
	r.hoor("rommel")
	r.zet_ding("emmer_los", "emmer", Vector2(124, 328))
	if Hoofd.rust: return
	var s: Sprite2D = r.wereld.ding("emmer_los")["s"]
	var naar := s.position
	var h := s.texture.get_size().y * 0.5
	var t := s.create_tween()
	t.tween_method(func(g: float) -> void:
		var hoek := g * TAU * 2.0
		s.rotation = hoek
		s.position = Vector2(40, 316).lerp(naar, g) + Vector2(0, -h) + Vector2(0, h).rotated(hoek), 0.0, 1.0, 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	await t.finished
	if is_instance_valid(s): s.rotation = 0.0
	r.hoor("klik")

func _optocht() -> void:
	if r.gestopt: return
	r.stap("optocht")
	k.zet("schildpad", "schildpad", Vector2(300, 336), 0)             # met een emmer op haar schild
	k.emmer("schildpad", true, "k_emmer#boven", Vector2(-6, 4))
	r.dan(func() -> void:
		await k.ga("schildpad", Vector2(-50, 338), true)
		k.weg("schildpad"))
	await r.pauze(0.9)
	if r.gestopt: return
	k.zet("reiger", "reiger@sok", Vector2(300, 320), 0)               # Reiger ziet niets, en hinkt tegen de paal
	k.emmer("reiger", true, "k_emmer#boven", Vector2(2, 15))
	await k.ga("reiger", Vector2(206, 316), true)
	if r.gestopt: return
	r.hoor("bonk")
	r.wereld._schok(r.wereld.ding("bord6"))
	r.wereld.beef(Vector2(1, 1), 0.25)
	var n := k.zet("raaf", "raaf@emmer", Vector2(-40, 330), 3)
	await k.ga("raaf", Vector2(78, 330), true)
	if r.gestopt: return
	n.draai(0)
	await r.zeg("staat_er_dat_hij_vol_moet")
	if r.gestopt: return
	k.zet("otter", "otter", Vector2(-40, 340), 0, "glijdt")           # Otter heeft er geen: hij las het bordje niet
	await k.schuif(k.dier("otter"), Vector2(188, 342), 1.0)
	if r.gestopt: return
	k.dier("otter").houding = "lig"
	r.handen.los["emmers"] = "emmer"
	r.handen.doelen["otter"] = r._doel.bind("otter")
	r._gelegd = []
	_nu("spelen")                                                     # even niets moeten: tik op de emmer van Reiger, geef Otter er een
	await r.tot(func() -> bool: return not r._gelegd.is_empty() and r._gelegd[1] == "otter", 4.5)
	await r.tot(func() -> bool: return not _bezig and not r.gesprek.visible, 8.0)
	if r.gestopt: return
	if not r._gelegd.is_empty() and r._gelegd[1] == "otter":
		r.wereld.toon_ding("emmers", true)
		k.emmer("otter", true, "k_emmer#boven", Vector2(0, 4))
		await r.zeg("staat_me_goed")
	r.handen.doelen.erase("otter")
	r.handen.los.erase("emmers")
	r.handen._herkomst["emmer"] = "emmer_los"                        # jouw emmer gaat, als je hem neerzet, naar waar hij lag
	r._wacht = {"soort": "", "wat": ""}
	r.dan(func() -> void:
		await k.ga("raaf", Vector2(310, 326), true)
		k.weg("raaf"))
	r.dan(func() -> void:
		await k.schuif(k.dier("otter"), Vector2(-50, 344), 0.9)
		k.weg("otter"))
	await k.ga("reiger", Vector2(310, 318))
	k.weg("reiger")

## De kleine dingen: er klopt iemand op de emmer van Reiger.
func _tik(wat: String) -> void:
	if _bezig or r._wacht["soort"] != "eigen": return
	_bezig = true
	match wat:
		"reiger":
			r.hoor("bonk", -2.0)
			r.doe("reiger", "schrik", 300)
			await r.zeg("gesloten" if _gezegd.has("binnen") else "binnen")
			_gezegd["binnen"] = true
		"deur", "bord4": if r._wacht["wat"] == "deur": await _ga()
	_bezig = false

# ------------------------------------------------------------------ 3. fluisteren

func _vierde() -> void:
	r.stap("vierde")
	await k.nacht(3)
	await k.lees_bordje(3)
	if r.gestopt: return
	r.fluistert = true
	await r.zeg("vier_regels_in_vier_nachten")
	if r.gestopt: return
	k.zet("otter", "otter", Vector2(310, 340), 3, "glijdt")
	r.dan(func() -> void:
		await k.schuif(k.dier("otter"), Vector2(200, 340), 0.8)
		await r.pauze(1.6)
		await k.schuif(k.dier("otter"), Vector2(-50, 342), 1.2)
		k.weg("otter"))
	r.hoor("zwiep")
	await r.pauze(0.5)
	await r.zeg("wat_is_het_hier_stil")

# ------------------------------------------------------------------ 4. vier punaises

func _de_kaart() -> void:
	r.stap("kaart")
	r.handen.mag_slepen = false
	k.toon_kaart(4)
	_nu("lijn")
	r.handen.veeg = func(p: Vector2, _ver: float) -> void:
		r._stil = 0.0
		if is_instance_valid(k.kaart): k.kaart.veeg(p)
	r.handen.vangt = func(p: Vector2) -> bool:                        # een voor een aantikken mag ook
		if is_instance_valid(k.kaart):
			k.kaart.veeg(p)
			k.kaart.los()
		return true
	var nr := [0]
	var doe := func() -> void:
		if not is_instance_valid(k.kaart): return
		r.handen.doe_voor(k.kaart.prik_op(nr[0] % 3), k.kaart.prik_op(nr[0] % 3 + 1))
		nr[0] += 1
	await r.wacht_op(func() -> bool: return is_instance_valid(k.kaart) and k.kaart.geraakt.size() >= 4, [["trek_er_een_lijn_langs", doe], ["maak_de_boog_af", doe], doe])
	r.handen.veeg = Callable()
	if r.gestopt: return
	r._wacht = {"soort": "", "wat": ""}
	r.hoor("lichtjes")
	k.kaart.maak_af()
	await r.pauze(1.5)
	await r.zeg(["een_kring", "weg_van_het_midden"])
	if r.gestopt: return
	_nu("midden")
	var raak := [false]
	r.handen.vangt = func(p: Vector2) -> bool:
		if is_instance_valid(k.kaart) and k.kaart.deur_op().distance_to(p) < 46.0: raak[0] = true
		return true
	await r.wacht_op(func() -> bool: return raak[0], [func() -> void: if is_instance_valid(k.kaart): r.handen.wijs_tik(k.kaart.deur_op())])
	r.handen.vangt = Callable()
	r._wacht = {"soort": "", "wat": ""}
	if r.gestopt: return
	r.hoor("kies")
	k.kaart_weg()
	k.kijk_door_emmer()

# ------------------------------------------------------------------ 5. naar de deur, zonder een regel te breken

func _naar_de_deur() -> void:
	r.stap("deur")
	r.handen.mag_slepen = true
	var m: Node2D = r.wereld.dier("maatje")
	m.draai(1)
	await r.pauze(0.5)
	if r.gestopt: return
	r.hoor("zwiep", -4.0)
	m.draai(0)
	await r.zeg("wij_mogen_er_niet_naar_kijken")
	if r.gestopt: return
	r.handen.vind = ["bord4", "deur"]
	_nu("deur")
	await r.wacht_op(func() -> bool: return _er, [func() -> void: if not _bezig: _wijs("bord4").call()])
	r._wacht = {"soort": "", "wat": ""}
	if r.gestopt: return
	await r.zeg("hier_houdt_het_op")

## Wat er werkt volgt uit wat er hangt: achteruit (dan zie je de sluis niet) en met je emmer. Of vooruit, als de emmer over je ogen zit.
func _ga() -> void:
	var t: Dictionary = r.figuur.t
	if not Regels.klopt("kade_draagt", t):
		await r.zeg("nog_geen_dragen")
		return
	var achteruit := Regels.klopt("kade_loopt", t)
	if not achteruit and t["boven"] != "emmer":
		await k.ga("speler", Vector2(112, 312))
		if r.gestopt: return
		_ziet_hem()
		await r.pauze(0.7)
		await k.ga("speler", HIER)
		await r.zeg_zelf("puntkomma", "Vooruit ziet u de sluis; en dan draait u zich om.")
		if not r.gestopt: r.figuur.stand(2)
		return
	r.dan(func() -> void: await k.ga("maatje", Vector2(104, 306), true))
	await k.ga("speler", Vector2(86, 310), achteruit)
	await k.ga("speler", Kade.STREEP, achteruit)
	if r.gestopt: return
	r.hoor("een_voet")
	await k.schuif(r.figuur, Kade.STREEP, 0.4, 5.0, 2)                 # zijn voeten doen het niet meer
	_er = true

func _door_het_gat() -> void:
	if r.gestopt: return
	r.stap("gat")
	r.handen.vind = []
	r.handen.mag_slepen = true
	r.handen.figuur_tik = func() -> void:
		if r.figuur.t["boven"] == "emmer": _omgedraaid = true
		else: _ziet_hem()
	_nu("gat")
	var doe := func() -> void:
		if not r.op_plek(): return
		if r.figuur.t["boven"] == "emmer": r.handen.wijs_tik(r.handen._scherm(r.figuur.vlak()).get_center())
		else: r.handen.doe_voor(r.handen._kring("hand") if r.figuur.t["hand"] == "emmer" else r.handen._vlak_los("emmer_los").get_center(), r.handen._kring("boven"), "emmer")
	await r.wacht_op(func() -> bool: return _omgedraaid, [["gat_in_uw_emmer", doe], ["door_dat_gaatje", doe], doe])
	r.handen.figuur_tik = Callable()
	if r.gestopt: return
	r.hoor("zwiep")
	r.figuur.draai(0)
	r.handen.mag_slepen = false
	await k.oud_bord()
	if r.gestopt: return
	await r.zeg("vorige_week_had_u_gemogen")
	if r.gestopt: return
	if not k._oud.tanden:                                             # onder de letters zitten twee putjes
		_nu("tanden")
		var raak := [false]
		r.handen.vangt = func(p: Vector2) -> bool:
			if is_instance_valid(k._oud) and p.y < r.tas.position.y: raak[0] = k._oud.tik(p) == "tanden" or raak[0]
			return true
		await r.wacht_op(func() -> bool: return raak[0], [func() -> void: if is_instance_valid(k._oud): r.handen.wijs_tik(k._oud.vlak("tanden").get_center())])
		r._wacht = {"soort": "", "wat": ""}
	await r.pauze(1.8)
	if r.gestopt: return
	k.oud_bord_weg()

# ------------------------------------------------------------------ 6. er tikt iets

func _zuidwester() -> void:
	r.stap("zuidwester")
	r.figuur.draai(3)
	for i in 3:
		r.hoor("klop", -3.0)
		await r.pauze(0.4)
	if r.gestopt: return
	r.figuur.haal("boven")
	r.figuur.zet("hand", "emmer")
	k.kijk_door_emmer()
	r.zet_ding("zuidwester", "k_zuidwester", Vector2(158, 326))
	var s: Sprite2D = r.wereld.ding("zuidwester")["s"]
	if not Hoofd.rust:
		var t := s.create_tween()
		t.tween_method(func(g: float) -> void: s.rotation = sin(g * 26.0) * 0.35 * (1.0 - g), 0.0, 1.0, 1.6)
	r.figuur.draai(0)
	r.doe("speler", "schrik", 500)
	r.wijs("zuidwester")
	await r.pauze(2.0)

func vlakken() -> Dictionary:
	var uit := {}
	if is_instance_valid(k.kaart):
		for i in 4: uit["prik%d" % i] = Rect2(k.kaart.prik_op(i) - Vector2(8, 8), Vector2(16, 16))
		uit["midden"] = Rect2(k.kaart.deur_op() - Vector2(8, 8), Vector2(16, 16))
	if is_instance_valid(k._oud):
		uit["oud"] = Rect2(k._oud._midden() - Vector2(10, 10) + Vector2(0, 40), Vector2(20, 20))
		uit["tanden"] = k._oud.vlak("tanden")
		for w: String in ["kade_niemand", "kade_stappen"]: uit["oud:" + w] = k._oud.vlak(w)
	return uit

func kind() -> Array:
	match str(r._wacht["wat"]):
		"omdraaien": return [["tik", "figuur"]]
		"emmer": return [["sleep", "los:emmer_los", "kring:hand"]]
		"spelen": return [["tik", "dier:reiger"], ["sleep", "los:emmers", "doel:otter"]]
		"lijn": return [["tik", "prik0"], ["tik", "prik1"], ["tik", "prik2"], ["tik", "prik3"]]
		"midden": return [["tik", "midden"]]
		"deur": return [["tik", "ding:bord4"]]
		"gat": return [["tik", "figuur"]] if r.figuur.t["boven"] == "emmer" else [["sleep", "hand" if r.figuur.t["hand"] != "" else "los:emmer_los", "kring:boven"]]
		"oudbord": return [["tik", "oud:kade_niemand"], ["tik", "oud"]]
		"tanden": return [["tik", "tanden"]]
	return []
