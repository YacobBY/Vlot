# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Het plein voor de poort: vijf dieren in een rij, en de wereld doet precies wat er op het bord staat.
##   toneel.bord("binnen", "regen")      toneel.woord("tenzij")      toneel.klik()  = het kind verandert het weer (of Reiger, of Geit)
##   toneel.gezegd(pop, tekst)           iemand uit de rij legt uit wat er gebeurt           toneel.gelukt()  = de wens van Puntkomma is uit
const Wet := preload("wet.gd")
const Borden := preload("borden.gd")
const Pop := preload("../gedeeld/pop.gd")
const Basisspel := preload("../gedeeld/spelbasis.gd")
const Plek := preload("../gedeeld/plek.gd")
signal gezegd(pop: Node2D, tekst: String)
signal gelukt()
signal niet_gelukt()                  ## een hele ronde voorbij, en de wens is nog niet uit
signal omgeslagen()

const PY := 100.0                     ## hier ligt rij 0 van de stadspoort (kast/plekken/stadspoort): zijn voet staat op 338
const RAMEN := [[149, 96, 5, 7], [2, 100, 5, 7], [101, 100, 5, 7], [25, 106, 6, 7], [69, 107, 4, 15], [78, 107, 4, 15], [87, 107, 4, 15], [42, 108, 6, 10], [55, 108, 6, 10], [148, 110, 6, 10], [8, 114, 6, 10], [95, 114, 6, 10], [107, 114, 6, 10], [119, 122, 6, 10], [168, 124, 6, 10]]
const WIE := ["otter", "eend", "haas", "bever@sluis", "raaf"]
const RIJ_X := [158.0, 125.0, 93.0, 60.0, 26.0]
const RIJ_Y := [394.0, 391.0, 395.0, 392.0, 394.0]
const HOEDEN := ["op_hoed_hoog", "op_hoed_kijker", "op_hoed_punt", "op_hoed_imker", "op_pet"]
const WIJSJE := [0, 4, 7, 12, 7, 4, 2, 5, 9, 14, 9, 5, 4, 7, 12, 16, 12, 7, 7, 11, 14, 11, 7, 5]

var wet: RefCounted = Wet.new("")
var hoofd := "binnen"
var bij := "regen"
var wens: Variant = null             ## wat Puntkomma wil zien, zie borden.gd
var wereld := Node2D.new()
var plek := Plek.new("stadspoort", PY)
var rij: Array[Node2D] = []
var qs := 0.0                         ## hoe ver het weer al om is, 0 tot 1
var t := 0.0
var _weer := Node2D.new()
var _hemel := Node2D.new()
var _grond := Node2D.new()
var _wolken: Array[Sprite2D] = []
var _luik: Sprite2D
var _reiger: Node2D
var _wolk: Sprite2D
var _plassen: Sprite2D
var _touw: Sprite2D
var _poort_open := true
var _orgel: Sprite2D
var _kar: Sprite2D
var _geit: Node2D
var _ronde := 0.0                     ## s in deze ronde
var _rondes := 0
var _hand := 0.0                      ## zo lang is het kind de baas over het weer
var _doet := false
var _deed: Array = []
var _volgende := 0.0
var _binnen: Array = []               ## of het regende toen ze binnenkwamen
var _stil := 0.0
var _noot := 0.0
var _nr := 0
var _deel: Array = []                 ## kleine dingen die vliegen: [plaat, plek, vaart, zwaarte, tijd]
var _duurt := {}
var _gedaan := false
var _terug_knal := 0.0
var _sneeuw := 0.0
var _gegeten := 0

func _ready() -> void:
	add_child(wereld)
	plek.leg(wereld, 0)
	_hemel.z_index = 1
	_hemel.draw.connect(_teken_hemel)
	wereld.add_child(_hemel)
	for i in 3:
		var w := Basisspel.plaatje("wolk%d" % i, Vector2([46, 200, 128][i], [224, 196, 120][i]))
		w.z_index = 2
		_wolken.append(w)
		wereld.add_child(w)
	_wolk = plek.zet(wereld, "regenwolk", 2, "regenwolk")
	plek.zet(wereld, "stad", 3)                                # de stad en de toren nog eens: zo gaan zon, maan en wolken erachter langs
	plek.zet(wereld, "vlag", 4)
	plek.zet(wereld, "bel", 5)
	plek.zet(wereld, "poort", 5, "poort#open")
	_plassen = plek.zet(wereld, "plassen", 6, "plassen#0")
	plek.zet(wereld, "duif", 7)
	_touw = plek.zet(wereld, "touw", 300)
	plek.stil = ["poort"]
	_raam()
	var raam := Control.new()
	raam.position = Vector2(84, 250)
	raam.size = Vector2(50, 53)
	raam.clip_contents = true
	raam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raam.z_index = 4
	wereld.add_child(raam)
	_reiger = Pop.maak("reiger", Vector2(22, 92), 0)
	_reiger.schaduw = false
	raam.add_child(_reiger)
	_luik = Basisspel.plaatje("luik_dicht", Vector2(108, 303))
	_luik.z_index = 200
	wereld.add_child(_luik)
	_orgel = Basisspel.plaatje("orgel#0", Vector2(42, 358))
	_orgel.z_index = 300
	wereld.add_child(_orgel)
	_kar = Basisspel.plaatje("ijskar", Vector2(152, 360))
	_kar.z_index = 300
	wereld.add_child(_kar)
	for i in 5:
		var p := Pop.maak(WIE[i], Vector2(RIJ_X[i], RIJ_Y[i]), 0)
		rij.append(p)
		wereld.add_child(p)
	_grond.z_index = 6
	_grond.draw.connect(_teken_grond)
	wereld.add_child(_grond)
	_weer.z_index = 900
	_weer.draw.connect(_teken_weer)
	add_child(_weer)

## Het raam van Reiger, in de muur: een lijst van steen, en daarbinnen is het donker.
func _raam() -> void:
	for q: Array in [[Rect2(87, 257, 42, 47), Color("8f7f92")], [Rect2(88, 258, 40, 45), Color("e6dccf")], [Rect2(91, 261, 34, 42), Color("3a2b35")], [Rect2(84, 302, 48, 6), Color("8f7f92")], [Rect2(85, 302, 46, 4), Color("f4ecdf")]]:
		var r := ColorRect.new()
		r.position = q[0].position
		r.size = q[0].size
		r.color = q[1]
		r.z_index = 3
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wereld.add_child(r)

# ------------------------------------------------------------------ het bord

func bord(hoofd_: String, bij_: String) -> void:
	hoofd = hoofd_
	bij = bij_
	_orgel.visible = bij == "muziek"
	_kar.visible = hoofd == "ijs"
	_touw.visible = not _orgel.visible and not _kar.visible
	woord(wet.woord)

func woord(w: String) -> void:
	wet = Wet.new(w)
	_rondes = 0
	_gedaan = false
	_hand = 0.0
	_begin()

func klik() -> void:
	if _terug_knal > 0.0: return
	_hand = 9.0
	_zet_q(not wet.q)
	if not wet.q and wet.feit(): _terug_knal = 1.0             # het staat er: dus is het zo

func _begin() -> void:
	_rondes += 1
	_ronde = 0.0
	_stil = 0.0
	_volgende = 0.5
	_binnen.clear()
	_duurt.clear()
	_gegeten = 0
	wet.begin()
	if wet.q: wet.zet_q(false)
	wet.geweest = false
	if _geit != null: _geit_weg()
	Basisspel.wissel(_luik, "luik_dicht")                      # een nieuw woordje terwijl Reiger keek: dan kijkt hij nu niet meer
	for i in 5:
		var p := rij[i]
		if not p.visible or p.position.x > 190.0 or p.position.x < -10.0:
			p.halt()
			p.position = Vector2(-26.0 - i * 30.0, RIJ_Y[i])
		p.visible = true
		p.modulate.a = 1.0
		p.scale = Vector2.ONE
		p.set_meta("fase", "")
		_gewoon(p)
		p.zet_op(HOEDEN[i] if hoofd == "hoed" else "")
		p.zet_op("", "hand")
		if hoofd != "achteruit": p.ga(Vector2(RIJ_X[i], RIJ_Y[i]), 1.5)
	_doet = false
	_deed = [false, false, false, false, false]
	if wet.woord == "": _zeg_straks = 1.6
	elif wet.feit(): _zeg_straks = 99.0
	else: _zeg_straks = 0.5

var _zeg_straks := 99.0
func _gewoon(p: Node2D) -> void:
	p.houding = "rust"
	p.vast = false
	p.op_kop = false
	p.tril = 0.0
	p.hoog = 0.0
	p.mopper = false
	p.ms_keer = 1.0
	p.achteruit = false

func _spreker() -> Node2D:
	var kan := rij.filter(func(p: Node2D) -> bool: return p.visible and p.position.x > 16.0 and p.position.x < 180.0)
	return kan[randi() % kan.size()] if not kan.is_empty() else null

func _zeg(begin := false) -> void:
	if _rondes > 3 and wet.woord != "": return
	var s := _spreker()
	if s != null: gezegd.emit(s, Borden.zeg(hoofd, wet.woord, bij, wet.q, begin))

func _zet_q(w: bool) -> void:
	if wet.q == w: return
	wet.zet_q(w)
	omgeslagen.emit()
	match bij:
		"regen": Geluid.speel("windvlaag" if w else "druppel_1", -10.0)
		"reiger":
			Geluid.speel("deur", -8.0)
			Basisspel.wissel(_luik, "luik_open" if w else "luik_dicht")
			if w:
				_reiger.doe("kijk", 1200)
				_reiger.hoog = -20.0
				create_tween().tween_property(_reiger, "hoog", 0.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		"geit":
			if w: _geit_kom()
			elif _geit != null: _geit_weg()
		"wind": Geluid.speel("windvlaag" if w else "zwiep", -6.0)
		"donker": Geluid.speel("uil" if w else "haan_kraait", -12.0)
		"sneeuw": Geluid.speel("glinster" if w else "druppel_2", -8.0)
		"bel": _nr = 0
	if wet.woord != "": _zeg_straks = 0.45

# ------------------------------------------------------------------ de tijd

func _process(delta: float) -> void:
	var n := clampi(ceili(delta / 0.05), 1, 8)                # ook op een trage telefoon loopt de tijd gewoon door
	for i in n: _stap(minf(delta / n, 0.05))
	_weer.queue_redraw()
	_hemel.queue_redraw()
	_grond.queue_redraw()

func _stap(delta: float) -> void:
	t += delta
	_ronde += delta
	qs = move_toward(qs, 1.0 if wet.q else 0.0, delta * 1.8)
	_zeg_straks -= delta
	if _zeg_straks <= 0.0:
		_zeg_straks = 99.0
		_zeg()
	_draai_weer(delta)
	_leef(delta)
	_kijk_wens(delta)
	_ding(delta)
	var tint := Color.WHITE
	if bij == "regen": tint = tint.lerp(Color(0.70, 0.76, 0.90), qs)
	elif bij == "donker": tint = tint.lerp(Color(0.33, 0.36, 0.64), qs)
	elif bij == "sneeuw": tint = tint.lerp(Color(0.86, 0.91, 1.0), qs)
	wereld.modulate = tint

## Het weer (of wie er langskomt) wisselt vanzelf, zodat te zien is wat het woordje doet. Het kind kan er altijd tussen komen.
func _draai_weer(delta: float) -> void:
	if _terug_knal > 0.0:
		_terug_knal -= delta
		if _terug_knal <= 0.0:
			_zet_q(true)
			var s := _spreker()
			if s != null: gezegd.emit(s, "Nee hoor. Er staat: %s. Dus dat is zo." % Borden.BIJZIN[bij]["t"])
			_zeg_straks = 99.0
		return
	if wet.woord == "": return
	if _hand > 0.0:
		_hand -= delta
		return
	var klaar := 12.5
	var langer := 6.0 if bij == "geit" else 0.0                # Geit moet de hele rij langs kunnen, en onderweg wat eten
	match wet.woord:
		"als", "mits":
			if _ronde > 2.8 and _ronde < 9.5 + langer: _zet_q(true)
			elif _ronde >= 9.5 + langer: _zet_q(false)
			klaar = 12.5 + langer
		"tenzij":
			if _wil("droog"): _zet_q(_ronde > 9.5)                     # de bui wacht tot iedereen droog binnen is
			elif _ronde > 4.2 - langer * 0.25 and _ronde < 8.0 + langer: _zet_q(true)
			elif _ronde >= 8.0 + langer: _zet_q(false)
			klaar = 12.5 + langer
		"omdat", "hoewel":
			if _ronde > 0.5: _zet_q(true)
			klaar = 11.0 + langer
		"totdat":
			if _ronde > 4.0: _zet_q(true)
			klaar = 11.0 + langer
		"voordat":
			if _klaar() and _ronde > 2.5 or _ronde > 6.5: _zet_q(true)
			klaar = 11.5 + langer
		"zodat":
			if _deed.has(true) and _ronde > 1.8: _zet_q(true)
			klaar = 11.5 + langer
	if bij == "geit" and _geit != null: klaar += 3.0
	_leeg = _leeg + delta if _binnen.size() == 5 and not rij.any(func(p: Node2D) -> bool: return p.visible) else 0.0
	if _ronde > klaar or _leeg > 2.4 and not _gedaan:         # iedereen is binnen: dan komt de volgende rij er vast aan
		if wet.q and not wet.feit(): _zet_q(false)
		if wens != null and not _gedaan and _rondes == 1: niet_gelukt.emit()
		_begin()

func _wil(wat: String) -> bool: return wens is Array and wens[1] is String and wens[1] == wat and not _gedaan

## Hebben ze allemaal al gedaan wat er staat?
func _klaar() -> bool: return _binnen.size() == 5 if hoofd == "binnen" else _ronde > 4.5

# ------------------------------------------------------------------ de rij

func _leef(delta: float) -> void:
	var nu: bool = wet.doet() and (_ronde > 0.9) and not (wet.feit() and qs < 0.3)
	var om := nu != _doet
	_doet = nu
	for i in 5:
		var p := rij[i]
		p.mopper = wet.mopper() and nu and p.visible
		if bij == "regen": p.nat = move_toward(p.nat, 1.0 if qs > 0.5 and p.visible else 0.0, delta * (0.45 if qs > 0.5 else 0.25))
		else: p.nat = move_toward(p.nat, 0.0, delta)
		if nu: _deed[i] = true
	if wet.woord == "":
		for p in rij: if not p.loopt() and randf() < delta * 0.5: p.doe("kijk", 900)
		return
	call("_doe_" + hoofd, delta, nu, om)

func _doe_binnen(delta: float, nu: bool, _om: bool) -> void:
	_volgende -= delta
	for i in 5:
		var p := rij[i]
		var fase: String = p.get_meta("fase")
		if fase == "":
			if nu and _volgende <= 0.0 and (i == 0 or rij[i - 1].get_meta("fase") != "") and not p.loopt():
				_volgende = 0.35 if wet.haast() else 0.62
				p.set_meta("fase", "loopt")
				_naar_poort(p)
			elif not nu and not p.loopt(): p.houding = "sip" if bij == "regen" and qs > 0.5 else "rust"
		elif fase == "loopt":
			if not nu:
				if p.loopt():
					p.halt()
					p.vast = true
			elif not p.loopt():
				p.vast = false
				_naar_poort(p)
	if _binnen.size() == 5 and not _gedaan_alles:
		_gedaan_alles = true
		Geluid.speel("gelukt", -8.0)
	elif _binnen.is_empty(): _gedaan_alles = false
var _gedaan_alles := false
var _leeg := 0.0

func _naar_poort(p: Node2D) -> void:
	var hard := 2.3 if wet.haast() else 1.15 if wet.mopper() else 1.7
	if p.position.y > 372.0 and p.position.x < 200.0: if not await p.ga(Vector2(203, 374), hard): return
	if not await p.ga(Vector2(220, 343), hard): return
	p.set_meta("fase", "in")
	_binnen.append(wet.q)
	Geluid.speel("stap_steen_1", -6.0)
	var tw := create_tween()
	tw.tween_property(p, "position:y", 326.0, 0.45)
	tw.parallel().tween_property(p, "scale", Vector2(0.7, 0.7), 0.45)
	tw.parallel().tween_property(p, "modulate:a", 0.0, 0.2).set_delay(0.25)
	tw.tween_callback(func() -> void:
		p.visible = false
		p.scale = Vector2.ONE)

func _doe_dans(_delta: float, nu: bool, om: bool) -> void:
	if om: for p in rij:
		p.vast = not nu
		p.houding = "juich" if nu else "rust"
	if not nu:
		for p in rij: if not p.loopt() and _ronde > 1.0: p.vast = true
		return
	var tel := fmod(t, 0.48) / 0.48
	for i in 5:
		var p := rij[i]
		if p.loopt(): continue
		p.houding = "juich" if not wet.mopper() else "sip"
		p.hoog = absf(sin(tel * PI)) * (9.0 if not wet.mopper() else 3.0) * (1.6 if wet.haast() else 1.0)
		p.position.x = RIJ_X[i] + sin(t * 3.3 + i * 0.3) * 5.0
		p.kijkt = 0 if sin(t * 3.3 + i) > 0.0 else 3

func _doe_lach(_delta: float, nu: bool, _om: bool) -> void:
	for i in 5:
		var p := rij[i]
		if p.loopt(): continue
		p.houding = "knipper" if nu else "juich"
		p.tril = 0.8 if nu and fmod(t + i * 0.37, 1.4) < 0.7 else 0.0
		p.hoog = 0.0 if nu else absf(sin(t * 9.0 + i)) * 4.0
		if not nu and randf() < 0.035: _deel.append(["ha", p.position + p.punt("boven") + Vector2(randf_range(-6, 10), -4), Vector2(randf_range(-12, 12), -26), 0.0, 1.1])
		elif nu and randf() < 0.012: _deel.append(["stof#1", p.position + p.punt("hand"), Vector2(randf_range(8, 18), -6), 0.0, 0.5])

func _doe_hoed(_delta: float, nu: bool, _om: bool) -> void:
	for i in 5:
		var p := rij[i]
		if p.loopt(): continue
		p.houding = "wuifA" if nu and p.draagt() != "" else ("sip" if p.draagt() == "" else "rust")
		if nu or p.draagt() == "": continue
		if bij == "wind" and qs > 0.6 and randf() < 0.02: _waai_hoed(p)
	if bij == "wind" and not rij.any(func(p: Node2D) -> bool: return p.draagt() != "") and _ronde > 9.0: _gegeten = 5

func _waai_hoed(p: Node2D) -> void:
	_deel.append([p.draagt(), p.position + p.punt("kop"), Vector2(-70, -60), 30.0, 3.0])
	p.zet_op("")
	p.doe("schrik", 900)
	Geluid.speel("zwiep", -8.0)
	_gegeten += 1

func _doe_slaap(_delta: float, nu: bool, om: bool) -> void:
	for i in 5:
		var p := rij[i]
		if p.loopt(): continue
		p.houding = "slaapt" if nu else "rust"
		if nu and randf() < 0.012: _deel.append(["z", p.position + Vector2(10, -24), Vector2(7, -15), 0.0, 1.8])
		if om and not nu: p.spring(8.0)
	if om and nu and _ronde > 1.0: Geluid.speel("gaap", -10.0)

func _doe_kop(delta: float, nu: bool, om: bool) -> void:
	for i in 5:
		var p := rij[i]
		if p.loopt(): continue
		if om:
			p.spring(20.0, 0.4)
			Geluid.speel("boing", -12.0)
			p.op_kop = nu
		p.houding = "juich" if nu and not wet.mopper() else "rust"
		if nu and bij == "wind" and qs > 0.5:                     # op je kop in de wind: dan zeil je weg
			p.position.x -= delta * 26.0 * (0.6 + 0.3 * (i % 3))
			p.hoog = absf(sin(t * 7.0 + i)) * 4.0
			if p.position.x < -30.0: p.position.x = 300.0
		elif p.position.x != RIJ_X[i]: p.position.x = move_toward(p.position.x, RIJ_X[i], delta * 90.0)

func _doe_ijs(_delta: float, nu: bool, om: bool) -> void:
	for i in 5:
		var p := rij[i]
		if p.loopt(): continue
		if nu and p.draagt("hand") == "" and fmod(_ronde, 0.5) < 0.05 and randf() < 0.5:
			var van := _kar.position + Vector2(0, -34)
			var naar: Vector2 = p.position + p.punt("hand")
			_deel.append(["ijsje%d" % (i % 3), van, Vector2((naar.x - van.x) / 0.5, (naar.y - van.y) / 0.5 - 75.0), 300.0, 0.5, p])
			p.zet_op("ijsje%d" % (i % 3), "hand").visible = false
			Geluid.toon("plop", i, -10.0)
		elif not nu and om and p.draagt("hand") != "":
			_deel.append([p.draagt("hand"), p.position + p.punt("hand"), Vector2(_kar.position.x - p.position.x, -60.0) / 0.5 * Vector2(1, 1.4), 180.0, 0.5])
			p.zet_op("", "hand")
		p.houding = "hap" if p.draagt("hand") != "" and not wet.mopper() else ("sip" if not nu and _ronde > 1.0 or wet.mopper() else "rust")
		if nu and bij == "sneeuw" and qs > 0.6: p.tril = 0.7         # brr

func _doe_achteruit(_delta: float, nu: bool, om: bool) -> void:
	for i in 5:
		var p := rij[i]
		if om or not p.loopt():
			if om: p.halt()
			p.achteruit = nu
			if nu and p.position.x < -30.0: p.position.x = 304.0 + i * 2.0
			elif not nu and p.position.x > 300.0: p.position.x = -34.0
			p.ga(Vector2(-40.0 if nu else 306.0, RIJ_Y[i]), (0.7 if wet.mopper() else 0.95) + i * 0.01)

# ------------------------------------------------------------------ Geit

func _geit_kom() -> void:
	if _geit != null: return
	_geit = Pop.maak("geit", Vector2(306, 424), 3)
	wereld.add_child(_geit)
	_geit_loop(_geit)

func _geit_loop(g: Node2D) -> void:
	while is_instance_valid(g) and g == _geit:
		var x: float = g.position.x
		var prooi: Node2D = null
		if hoofd == "hoed":
			for p in rij: if p.draagt() != "" and p.position.x < x - 6.0 and (prooi == null or p.position.x > prooi.position.x): prooi = p
		if not await g.ga(Vector2(prooi.position.x + 24.0 if prooi != null else -50.0, 424), 0.95): return
		if not is_instance_valid(g) or g != _geit: return
		if prooi == null: break
		if prooi.houding != "wuifA" and prooi.draagt() != "":
			g.doe("hap", 900)
			_deel.append([prooi.draagt(), prooi.position + prooi.punt("kop"), Vector2(g.position.x - 22.0 - prooi.position.x, 10) / 0.3 * Vector2(1, 1), 160.0, 0.3])
			prooi.zet_op("")
			prooi.doe("schrik", 1000)
			Geluid.speel("hap", -3.0)
			_gegeten += 1
			await get_tree().create_timer(0.55).timeout
		else:
			g.doe("kijk", 420)
			await get_tree().create_timer(0.42).timeout
			if not is_instance_valid(g) or g != _geit: return
			if not await g.ga(Vector2(prooi.position.x - 8.0, 424), 0.95): return
	if is_instance_valid(g) and g == _geit:
		if hoofd == "hoed" and _gegeten == 0: _duurt["gered"] = true
		_geit = null
		g.queue_free()

func _geit_weg() -> void:
	var g := _geit
	_geit = null
	if not is_instance_valid(g): return
	g.halt()
	await g.ga(Vector2(-50.0 if g.position.x < 135.0 else 310.0, 424), 2.2)
	if is_instance_valid(g): g.queue_free()

## De poort gaat dicht zodra het van het bord niet mag: wie nog moet, staat ervoor.
func _zet_poort(open: bool) -> void:
	if open == _poort_open: return
	_poort_open = open
	plek.stil = ["poort"] if open else []                     # het luikje zit in de dichte deur
	plek.beeld("poort", "poort#open" if open else "poort#dicht")
	Geluid.speel("sluisdeur" if open else "deur", -8.0)

# ------------------------------------------------------------------ de wens

func _kijk_wens(delta: float) -> void:
	if wens == null or _gedaan or wet.woord == "": return
	var w: Array = wens
	var ok := false
	var naam := "%s/%s" % [_doet, wet.q and qs > 0.8]
	_duurt[naam] = float(_duurt.get(naam, 0.0)) + delta
	if w[1] is String:
		match w[1]:
			"droog": ok = _binnen.size() == 5 and not _binnen.has(true)
			"nat": ok = _binnen.size() == 5 and not _binnen.has(false)
			"half":
				_stil = _stil + delta if not _doet and _binnen.size() > 0 and _binnen.size() < 5 else 0.0
				ok = _stil > 2.4
			"stiekem": ok = float(_duurt.get("false/false", 0.0)) > 1.8 and float(_duurt.get("true/true", 0.0)) > 1.8 and float(_duurt.get("false/true", 0.0)) < 0.9
			"redden": ok = _duurt.has("gered")
			"op": ok = _gegeten >= 5
	else:
		if w.size() > 3 and w[3] != null and w[3] != wet.mopper(): return
		ok = float(_duurt.get("%s/%s" % [w[1], w[2]], 0.0)) > 2.6
	if ok:
		_gedaan = true
		_feest()
		gelukt.emit()

## Ook als het plein leeg is ziet iemand het: Reiger, vanachter zijn luik.
func _reiger_kijkt() -> void:
	Geluid.speel("luikje_open", -8.0)
	Basisspel.wissel(_luik, "luik_open")
	_reiger.hoog = -20.0
	create_tween().tween_property(_reiger, "hoog", 0.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_reiger.doe("blij", 2200)
	await get_tree().create_timer(2.4).timeout
	if is_inside_tree() and bij != "reiger": Basisspel.wissel(_luik, "luik_dicht")

## De wens is uit: wie er nog staat juicht, en er dwarrelen snippers van een formulier.
func _feest() -> void:
	Geluid.speel("juich", -8.0)
	if bij != "reiger": _reiger_kijkt()
	for p in rij: if p.visible and not p.loopt() and p.houding != "slaapt": p.doe("juich", 1500)
	for i in 34: _deel.append(["snipper", Vector2(randf_range(10, 260), randf_range(190, 300)), Vector2(randf_range(-16, 16), randf_range(-60, 10)), 46.0, randf_range(1.4, 2.6), i % 4])

func opnieuw_kijken() -> void:
	_gedaan = false
	_duurt.clear()
	_binnen.clear()
	_gegeten = 0
	_stil = 0.0
	if wet.woord != "": _begin()

# ------------------------------------------------------------------ tekenen

var _belde := false
func _ding(delta: float) -> void:
	_wolk.modulate.a = qs if bij == "regen" else 0.0
	if _plassen.modulate.a > 0.0: plek.beeld("plassen", "plassen#%d" % (int(t * 6.0) % 4))
	_plassen.modulate.a = move_toward(_plassen.modulate.a, 1.0 if bij == "regen" and qs > 0.9 else 0.0, delta * 0.35)
	_zet_poort(hoofd != "binnen" or wet.woord == "" or _doet or rij.any(func(p: Node2D) -> bool: return p.visible and p.position.x > 205.0 and p.position.y < 372.0))
	for i in 3: _wolken[i].position.x += delta * ([2.2, 1.6, 2.8][i] + (40.0 * qs if bij == "wind" else 0.0))
	for w in _wolken:
		if w.position.x > 330.0: w.position.x = -60.0
		w.self_modulate = Color.WHITE.lerp(Color(0.62, 0.66, 0.78), qs if bij == "regen" else 0.0)
	if bij == "muziek" and wet.q:
		_noot -= delta
		if _noot <= 0.0:
			_noot = 0.24
			_nr += 1
			Basisspel.wissel(_orgel, "orgel#%d" % (_nr % 2))
			Geluid.toon("noot_1", WIJSJE[_nr % WIJSJE.size()] - 5, -13.0)
			if _nr % 2 == 0: _deel.append(["noot#%d" % (_nr % 3), _orgel.position + Vector2(randf_range(-18, 22), -62), Vector2(randf_range(-10, 14), -24), 0.0, 1.5])
	if bij == "bel":
		if wet.q:
			_noot -= delta
			if _noot <= 0.0:
				_noot = 0.3
				_nr += 1
				if _nr % 2 == 1: Geluid.toon("belletje", -5, -10.0)
			plek.beeld("bel", "bel#%d" % [1, 0, 2, 0][_nr % 4])
		elif _belde: plek.beeld("bel", "bel#0")
		_belde = wet.q
	if bij == "sneeuw": _sneeuw = move_toward(_sneeuw, qs, delta * 0.25)
	else: _sneeuw = 0.0
	for d: Array in _deel:
		d[4] -= delta
		d[2].y += float(d[3]) * delta
		d[1] += d[2] * delta
		if d[4] <= 0.0 and d.size() > 5 and d[5] is Node2D and is_instance_valid(d[5]) and d[5].stuk("hand") != null: d[5].stuk("hand").visible = true
	_deel = _deel.filter(func(d: Array) -> bool: return d[4] > 0.0)

func _teken_hemel() -> void:
	var nacht := qs if bij == "donker" else 0.0
	var dicht := qs if bij in ["regen", "sneeuw"] else 0.0
	var z := plek.plaat("zon#%d" % (int(t * 1.9) % 3))
	var m := Platen.plaat(Basisspel.SPUL, "maan")
	_hemel.draw_texture(z.tex, Vector2(128, 166 + nacht * 48.0) + z.schuif, Color(1, 1, 1, (1.0 - dicht) * (1.0 - nacht)))      # niet lager: dan komt hij voor de muur
	if nacht > 0.0:
		_hemel.draw_rect(Rect2(0, -200, 270, PY + 341), Color(0.05, 0.06, 0.22, 0.62 * nacht))
		for i in 34: if fmod(i * 7.13 + t, 5.0) > 0.4: _hemel.draw_rect(Rect2(fmod(i * 61.7, 270.0), fmod(i * 37.3, 232.0), 1 + i % 2, 1 + i % 2), Color(2.2, 2.2, 1.9, nacht))
		_hemel.draw_texture(m.tex, Vector2(128, 212 - nacht * 52.0) + m.schuif, Color(2.4, 2.3, 2.0, nacht))
	if dicht > 0.0: _hemel.draw_rect(Rect2(0, -200, 270, PY + 341), Color(0.62, 0.68, 0.78, 0.6 * dicht))

## Sneeuw die blijft liggen: eerst in plukjes, dan over het hele plein.
func _teken_grond() -> void:
	if _sneeuw <= 0.0: return
	for i in 190:
		if float(i) / 190.0 > _sneeuw: break
		var q := Vector2(fposmod(sin(i * 12.9898) * 43758.5, 1.0) * 268.0, 341.0 + fposmod(sin(i * 78.233) * 12543.1, 1.0) * 89.0).round()      # door elkaar: anders liggen er strepen
		var b := 11.0 + i % 11
		_grond.draw_rect(Rect2(q, Vector2(b, 1)), Color(0.96, 0.98, 1.0, 0.85))
		_grond.draw_rect(Rect2(q + Vector2(2, -1), Vector2(b - 4.0, 3)), Color(0.96, 0.98, 1.0, 0.85))
func _teken_weer() -> void:
	var w := _weer
	if bij == "donker" and qs > 0.0:                          # licht achter de ramen, en de lantaarn
		for r: Array in RAMEN: w.draw_rect(Rect2(r[0], r[1] + PY, r[2], r[3]), Color(1.0, 0.84, 0.48, 0.9 * qs))
		for i in 4: w.draw_circle(Vector2(220, 306), 14.0 + i * 12.0, Color(1.0, 0.80, 0.42, 0.08 * qs))
		if not _doet or hoofd != "slaap": for p in rij: if p.visible and not p.loopt() and not p.op_kop and p.houding != "slaapt":     # ogen in het donker
			var o: Vector2 = p.position + p.punt("kop") + Vector2(0, 8)
			w.draw_rect(Rect2(o.round() + Vector2(-3, 0), Vector2(2, 2)), Color(1, 1, 0.8, 0.9 * qs))
			w.draw_rect(Rect2(o.round() + Vector2(5, 1), Vector2(2, 2)), Color(1, 1, 0.8, 0.9 * qs))
	if _sneeuw > 0.0:
		w.draw_rect(Rect2(0, 239, 174, 1 + 3 * _sneeuw), Color(1, 1, 1, 0.95 * _sneeuw))
		for i in 6: w.draw_rect(Rect2(169 + i * 18, 144, 13, 1 + 2 * _sneeuw), Color(1, 1, 1, 0.95 * _sneeuw))
	if bij == "regen" and qs > 0.02:
		for i in int(95 * qs):
			var x := fmod(i * 53.7 + t * -38.0, 300.0)
			var y := fmod(i * 91.3 + t * 430.0, 330.0) + 100.0
			if x < 0.0: x += 300.0
			w.draw_line(Vector2(x, y).round(), Vector2(x - 2.0, y + 8.0).round(), Color(0.80, 0.90, 1.0, 0.62), 1.0)
		for i in int(26 * qs):
			var k := fmod(t * 2.6 + i * 0.37, 1.0)
			var q := Vector2(fmod(i * 71.3 + floorf(t * 2.6 + i * 0.37) * 31.0, 270.0), 342.0 + fmod(i * 29.7, 86.0)).round()
			w.draw_rect(Rect2(q + Vector2(-k * 3.0, -k * 2.0), Vector2(1, 1)), Color(0.9, 0.96, 1.0, 1.0 - k))
			w.draw_rect(Rect2(q + Vector2(k * 3.0, -k * 2.0), Vector2(1, 1)), Color(0.9, 0.96, 1.0, 1.0 - k))
	if bij == "sneeuw" and qs > 0.02:
		for i in int(70 * qs):
			var y := fmod(i * 47.9 + t * (26.0 + i % 5 * 5.0), 330.0) + 100.0
			w.draw_rect(Rect2(Vector2(fmod(i * 61.1 + sin(t * 1.3 + i) * 7.0 + 300.0, 274.0), y).round(), Vector2(2, 2) if i % 3 else Vector2(3, 3)), Color(1, 1, 1, 0.95))
	if bij == "wind" and qs > 0.02:
		for i in 9:
			var x := 320.0 - fmod(i * 97.0 + t * (210.0 + i * 9.0), 400.0)
			var y := 250.0 + fmod(i * 41.0, 170.0)
			for j in 12: w.draw_rect(Rect2(Vector2(x + j * 3.0, y + sin(j * 0.5 + t * 3.0 + i) * 3.0).round(), Vector2(3, 1)), Color(1, 1, 1, 0.55 * qs * sin(j / 11.0 * PI)))
		for i in 8:
			var b := Platen.plaat(Basisspel.SPUL, "blad#%d" % (i % 3))
			w.draw_texture(b.tex, Vector2(310.0 - fmod(i * 77.0 + t * 130.0, 360.0), 270.0 + fmod(i * 53.0, 140.0) + sin(t * 4.0 + i) * 9.0).round(), Color(1, 1, 1, qs))
	for d: Array in _deel:
		var a := clampf(float(d[4]) * 3.0, 0.0, 1.0)
		if d[0] == "snipper": w.draw_rect(Rect2((d[1] + Vector2(sin(d[4] * 5.0 + d[5]) * 4.0, 0)).round(), Vector2(4 if fmod(d[4], 0.5) < 0.25 else 2, 3)), Color([Color("fffdf2"), Color("ffe9a0"), Color("c2e8d6"), Color("dacbf0")][d[5]], a))
		elif d[0] == "ha": w.draw_string(Stijl.KNOP, d[1].round(), "ha", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.98, 0.9, a))
		elif d[0] == "z": w.draw_string(Stijl.KNOP, d[1].round(), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 0.98, 0.9, a))
		else:
			var q := Platen.plaat(Basisspel.SPUL, d[0])
			if q != null: w.draw_texture(q.tex, (d[1] + q.schuif).round(), Color(1, 1, 1, a))
