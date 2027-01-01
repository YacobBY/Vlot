# SPDX-License-Identifier: GPL-3.0-or-later
extends "../gedeeld/spelbasis.gd"
## Raaf dicht: jij hangt een regel op, Raaf zoekt er een gat in, en jij plakt er een stukje bij. Net zo lang tot hij er niet meer doorheen komt; dan hangt er een regel die van jou is.
##   zaken.gd   de regels, wat Raaf allemaal kan proberen, en hoe hij zoekt
const Zaken := preload("zaken.gd")
const Plek := preload("../gedeeld/plek.gd")
const RAAF_X := 108.0
const PY := 88.0                          ## hier ligt rij 0 van de sluiskade (kast/plekken/sluiskade)
const WATER := 372.0                      ## tot hier loopt het water; daaronder begint de kade vooraan
const GROND := 414.0
const BODEM := 448.0

var bord := ZinBord.new()
var plek := Plek.new("sluiskade", PY)
var raaf: Node2D
var bever: Node2D
var zaak: Dictionary = {}
var zaak_nr := 0
var stroken: Array = []
var gehad: Array = []
var poging := {}
var fase := "begin"                       ## begin, raaf, kies, dicht
var toeval := RandomNumberGenerator.new()
var _tegels: Array[Control] = []
var _paal: Sprite2D
var _water: Array = []                    ## wat er in de sluis drijft: [Sprite2D, fase]
var _nog: Button
var _ronde := 0
var _vlucht: Array = []                   ## [plaatje, van, naar, tijd, duur]
var _lucht := Node2D.new()
var _au := 0
var _stil_s := 0.0
var _voor := Sprite2D.new()
var _alles := false                       ## een lange regel helemaal laten zien
## Bever zegt of het hielp.
const JA := ["Ha! Dat kunstje is hij kwijt.", "Goed zo. Dat mag nu niet meer.", "Die zit! Wat verzint hij nu weer?", "Mooi. Weer een gat dicht."]
const GAT := "O jee. Nu zit er juist een gat bij."

func bouw(g: Dictionary) -> void:
	toeval.seed = int(g.get("zaad", randi()))
	plek.leg(kunst, 0)
	for q: Array in [["rook", 1], ["deur", 1], ["glinster", 2], ["lantaarn", 319], ["eenden", 355], ["kraan", 384]]: plek.zet(kunst, q[0], q[1])
	_paal = plaatje("kadebord", Vector2(44, GROND - 8.0))
	_paal.z_index = 403
	kunst.add_child(_paal)
	bever = Pop.maak("bever@sluis", Vector2(214, GROND - 4), 3)
	kunst.add_child(bever)
	raaf = Pop.maak("raaf", Vector2(-40, GROND), 0)
	kunst.add_child(raaf)
	_voor.centered = false                          # de rand van de kade nog eens, over wie er in het water ligt
	_voor.region_enabled = true
	_voor.region_rect = Rect2(0, WATER - PY, 270, 360.0 - WATER + PY)
	_voor.position = Vector2(0, WATER)
	_voor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_voor.z_index = 400
	kunst.add_child(_voor)
	_lucht.z_index = 820
	_lucht.draw.connect(_teken_lucht)
	kunst.add_child(_lucht)
	Geluid.sfeer("water")
	bord.maat = 19
	bord.lijn = 25.0
	bord.rand = Color("806eab")
	paneel.add_child(bord)
	bord.gui_input.connect(func(e: InputEvent) -> void:      # een lange regel klapt open en dicht
		if not is_tik(e) or stroken.size() < 4 or fase == "dicht": return
		_alles = not _alles
		Geluid.speel("papier", -8.0)
		_schrijf()
		leg())
	_nog = knop("nog_eens", func() -> void: _begin_zaak(zaak_nr + 1), "Nog een bord", "Button")
	_begin_zaak(0)

func _begin_zaak(nr: int) -> void:
	_ronde += 1
	zaak_nr = nr % Zaken.ZAKEN.size()
	zaak = Zaken.ZAKEN[zaak_nr]
	stroken = []
	gehad = []
	poging = {}
	_au = 0
	for w: Array in _water: w[0].queue_free()
	_water.clear()
	for e in eenden: e.queue_free()
	eenden.clear()
	_gevoerd = 0
	_in_water = false
	plek.dingen["eenden"].visible = zaak.get("soort", "") != "eenden"
	if zaak.get("soort", "") == "eenden": for i in 3:
		var e := Pop.maak("eend", Vector2(140.0 + i * 27.0, 358.0 + (i % 2) * 7.0), 0)
		e.houding = "drijft"
		e.schaduw = false
		kunst.add_child(e)
		eenden.append(e)
	var avond := zaak_nr == 2                         # het derde bord hangt er 's avonds
	bever.position.x = 230.0 if avond else 214.0
	plek.avond(avond)
	_voor.texture = plek.achtergrond("avond" if avond else "achter")
	for p: CanvasItem in [raaf, bever, _paal] + eenden: p.modulate = Color(0.66, 0.70, 0.92) if avond else Color.WHITE
	_alles = false
	raaf.nat = 0.0
	_kleed(raaf, {})
	raaf.halt()
	raaf.position = Vector2(-40, GROND)
	_paal.visible = false
	bord.hide()                                      # Bever moet hem nog ophangen
	fase = "begin"
	_strook_weg()
	_schrijf()
	leg()
	_verhaal(_ronde)

# ------------------------------------------------------------------ het verhaal van een bord

func _verhaal(nr: int) -> void:
	await wacht(0.5)
	for z: String in zaak["begin"]:
		if nr != _ronde or not is_inside_tree(): return
		await wacht(zeg(bever, z, 18, 220.0) + 0.1)
	if nr != _ronde or not is_inside_tree(): return
	_hang_op()
	await wacht(0.4)
	if nr != _ronde or not is_inside_tree(): return
	await raaf.ga(Vector2(RAAF_X, GROND), 1.5)
	if nr != _ronde or not is_inside_tree(): return
	raaf.houding = "leest"
	await wacht(0.9)
	if nr != _ronde or not is_inside_tree(): return
	_probeer(nr)

## Het bord valt op zijn plaats op de kade, en dan staat de regel er ook beneden, om te lezen.
func _hang_op() -> void:
	_paal.visible = true
	bord.show()
	Geluid.speel("regel_hangt" if Geluid.bestaat("regel_hangt") else "bord_neer")
	if Hoofd.rust: return
	_paal.position.y = GROND - 60.0
	create_tween().tween_property(_paal, "position:y", GROND - 8.0, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	bord.pivot_offset = bord.size * 0.5
	bord.scale = Vector2(0.9, 0.6)
	create_tween().tween_property(bord, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Raaf zoekt: wat niet meer mag gooit hij over zijn schouder, en met wat nog wel mag wandelt hij langs het bord.
func _probeer(nr: int) -> void:
	fase = "raaf"
	_strook_weg()
	_in_water = false
	var was: String = poging.get("id", "")
	var u := Zaken.zoek(zaak, stroken, gehad, was)
	var begon := t
	raaf.houding = "rust"
	if not stroken.is_empty() and was != "":                    # Bever zegt of het hielp; hielp het niet, dan zegt Raaf dat zelf
		if Zaken.strook(zaak, stroken[-1]).get("soort", "ook") == "behalve": zeg(bever, GAT, 18, 220.0)
		elif not u.get("zelfde", false):
			bever.spring(8.0)
			zeg(bever, JA[stroken.size() % JA.size()], 18, 220.0)
	if not u.get("zelfde", false) and was != "":
		if ["kop", "boven", "hand", "voet"].any(func(q: String) -> bool: return raaf.draagt(q) != "") or raaf.soort == "raaf@emmer": _gooi(raaf, poging, Vector2(-60, 300))
		_kleed(raaf, {})
	if raaf.position.y < GROND - 6.0:                           # hij lag nog in het water
		await _sprong(Vector2(RAAF_X + 8.0, GROND))
		if _weg(nr): return
	if raaf.position.x != RAAF_X: await raaf.ga(Vector2(RAAF_X, GROND), 1.3)
	if nr != _ronde or not is_inside_tree(): return
	raaf.kijkt = 0
	var weg: Array = u["weg"]
	if not stroken.is_empty():
		for p: Dictionary in weg.slice(0, 2 if not u["poging"].is_empty() else 6):
			_kleed(raaf, p)
			Geluid.speel("tik", -6.0)
			await wacht(0.42)
			if nr != _ronde or not is_inside_tree(): return
			_gooi(raaf, p, Vector2(-60, 300))
			_kleed(raaf, {})
			raaf.doe("sip", 300)
			await wacht(0.22)
			if nr != _ronde or not is_inside_tree(): return
	if praat() and not stroken.is_empty(): await wacht(maxf(0.0, 1.7 - (t - begon)))
	if _weg(nr): return
	if u["poging"].is_empty():
		_dicht(nr)
		return
	poging = u["poging"]
	if not poging["id"] in gehad: gehad.append(poging["id"])
	_kleed(raaf, poging)
	raaf.spring(8.0)
	raaf.houding = "lachje"
	Geluid.speel("vondst" if not u["zelfde"] else "plop", -6.0)
	var z: String = poging["z"] if not u["zelfde"] else "%s. Prima. Maar dit is nog steeds %s." % [_hoofd(Zaken.strook(zaak, stroken[-1])["t"]), poging["naam"]]
	_kies_strook()                                              # de stukjes liggen er meteen: wie het al ziet hoeft niet te wachten
	if not await call("_doe_" + str(zaak.get("soort", "wind")), nr, z): return
	bever.doe("schrik", 700)
	zeg(bever, zaak["au"][_au % zaak["au"].size()], 18, 220.0)
	_au += 1
	raaf.ga(Vector2(RAAF_X, GROND), 1.2)

func _weg(nr: int) -> bool: return nr != _ronde or not is_inside_tree()

## Met iets op zijn hoofd langs het bord; dan komt de wind, en het belandt in de sluis.
func _doe_wind(nr: int, z: String) -> bool:
	await wacht(zeg(raaf, z, 18, 230.0) + 0.1)
	if _weg(nr): return false
	raaf.houding = "rust"
	await raaf.ga(Vector2(150, GROND), 0.8)
	if _weg(nr): return false
	Geluid.speel("windvlaag", -4.0)
	await wacht(0.35)
	if _weg(nr): return false
	_waait_weg()
	raaf.doe("schrik", 800)
	await wacht(0.9)
	return not _weg(nr)

## Het water in, en daar uitleggen waarom het mag.
func _doe_water(nr: int, z: String) -> bool:
	raaf.houding = "rust"
	await raaf.ga(Vector2(128, GROND), 1.1)
	if _weg(nr): return false
	var diep := WATER + 10.0 + float(poging.get("diep", 0))
	if poging.has("voet"): diep = WATER - 6.0
	await _sprong(Vector2(ZWEM_X, diep))
	if _weg(nr): return false
	_spat(Vector2(ZWEM_X, WATER - 6.0))
	raaf.nat = 1.0 if "nat" in poging["eig"] else 0.0
	raaf.houding = "zit" if poging["id"] in ["drijft", "slee"] else "rust"
	_in_water = true
	await wacht(zeg(raaf, z, 18, 230.0) + 0.2)
	if _weg(nr): return false
	raaf.doe("lachje", 900)
	await wacht(0.5)
	_in_water = false
	if _weg(nr): return false
	await _sprong(Vector2(RAAF_X + 8.0, GROND))
	if _weg(nr): return false
	_kleed(raaf, {})
	raaf.houding = "rust"
	return true
var _in_water := false
const ZWEM_X := 154.0

func _sprong(naar: Vector2) -> void:
	raaf.halt()
	if Hoofd.rust:
		raaf.position = naar
		return
	var van: Vector2 = raaf.position
	raaf.spring(34.0, 0.5)
	var tw := create_tween()
	tw.tween_property(raaf, "position", naar, 0.5)
	await tw.finished

func _spat(w: Vector2) -> void:
	Geluid.speel("plons", -3.0)
	for i in 16: _druppels.append([w + Vector2(randf_range(-20, 20), randf_range(-3, 2)), -randf_range(50, 130)])

## De eenden krijgen iets, en worden er elke keer wat ronder van.
func _doe_eenden(nr: int, z: String) -> bool:
	raaf.houding = "rust"
	await raaf.ga(Vector2(RAAF_X + 6.0, GROND), 1.0)
	if _weg(nr): return false
	if poging["id"] in ["zielig"]: for e in eenden: e.doe("sip", 4000)
	await wacht(zeg(raaf, z, 18, 230.0, 46.0) + 0.1)             # hoog: dan zie je de eenden
	if _weg(nr): return false
	var e: Node2D = eenden[_gevoerd % eenden.size()]
	_vlucht.append([raaf.draagt("hand"), raaf.position + raaf.punt("hand"), e.position + Vector2(0, -24), 0.0, 0.6, false])
	raaf.zet_op("", "hand")
	raaf.doe("wijs", 700)
	await wacht(0.62)
	if _weg(nr): return false
	Geluid.speel("hap", -3.0)
	for q in eenden: q.doe("hap" if q == e else "blij", 900)
	_gevoerd += 1
	if not Hoofd.rust: create_tween().tween_property(e, "scale", e.scale * 1.16, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await wacht(0.7)
	return not _weg(nr)
var eenden: Array = []
var _gevoerd := 0

func _dicht(nr: int) -> void:
	fase = "dicht"
	raaf.houding = "leest"
	await wacht(0.7)
	if nr != _ronde or not is_inside_tree(): return
	await wacht(zeg(raaf, "Hm. Hier kom ik niet doorheen. U leest bijna net zo goed als ik.", 18, 230.0))
	if nr != _ronde or not is_inside_tree(): return
	raaf.houding = "rust"
	raaf.doe("buigt" if raaf.heeft("buigtA") else "blij", 1200)
	bever.houding = "juich"
	Geluid.speel("gelukt")
	_schrijf()
	bord.rand = Color("d4943f")
	bord.queue_redraw()
	_nog.show()
	leg()
	await wacht(zeg(bever, "Deze regel is helemaal van u. Leest u hem eens hardop voor?", 18, 230.0) + 1.0)
	if nr == _ronde and is_inside_tree(): bever.houding = "rust"

# ------------------------------------------------------------------ plakken

func _kies_strook() -> void:
	fase = "kies"
	_stil_s = 0.0
	_strook_weg()
	for id: String in Zaken.aanbod(zaak, stroken, poging, toeval):
		var k := Tegel.maak("... " + str(Zaken.strook(zaak, id)["t"]), "strook_" + id)
		k.kleur = Color("fff2c4")
		k.maat = 17
		paneel.add_child(k)
		_tegels.append(k)
		k.getikt.connect(_plak.bind(id))
		k.neer.connect(func(p: Vector2) -> void:
			bord.boven = false
			if bord.get_global_rect().grow(20.0).has_point(p): _plak(id))
	Geluid.speel("papier", -8.0)
	leg()

func _plak(id: String) -> void:
	if fase != "kies": return
	fase = "raaf"
	stil()
	stroken.append(id)
	Geluid.speel("regel_langer" if Geluid.bestaat("regel_langer") else "bord_aan")
	_strook_weg()
	_schrijf()
	leg()
	if not Hoofd.rust:
		bord.pivot_offset = bord.size * 0.5
		bord.scale = Vector2(1.04, 1.06)
		create_tween().tween_property(bord, "scale", Vector2.ONE, 0.2)
	_ronde += 1                                                 # wat er nog liep (de wind, een duik) hoeft niet meer af
	_probeer(_ronde)

func _strook_weg() -> void:
	for k in _tegels: k.queue_free()
	_tegels.clear()

func _schrijf() -> void:
	bord.rand = Color("806eab")
	_nog.hide()
	if stroken.is_empty() or fase == "dicht":
		bord.zet([{"t": Zaken.zin(zaak, stroken)}])
		return
	var delen: Array = [{"t": Zaken.zin(zaak, stroken.slice(0, -1)).trim_suffix(".") + ","}]
	if stroken.size() > 3 and not _alles:                       # een lange regel: het midden is ingeklapt, zodat de letters groot blijven
		delen = [{"t": zaak["basis"] + ","}, {"t": "(en nog %d stukjes)" % (stroken.size() - 2), "id": "meer"}, {"t": str(Zaken.strook(zaak, stroken[-2])["t"]) + ","}]
	bord.zet(delen + [{"t": str(Zaken.strook(zaak, stroken[-1])["t"]) + ".", "nieuw": true}])      # wat er net bij kwam is geel

static func _hoofd(s: String) -> String: return s[0].to_upper() + s.substr(1)

# ------------------------------------------------------------------ wat hij op heeft

func _kleed(p: Node2D, wat: Dictionary) -> void:
	var emmer: bool = wat.get("kop", "") == "emmer"
	p.soort = "raaf@emmer" if emmer and Platen.heeft("dieren", "raaf@emmer/rust/0") else "raaf"
	p.zet_op("" if emmer else wat.get("kop", ""), "kop")
	p.zet_op(wat.get("boven", ""), "boven")
	p.zet_op(wat.get("hand", ""), "hand")
	p.zet_op(wat.get("voet", ""), "voet")

func _sprites(p: Dictionary) -> Array:
	var uit := []
	for plek: String in ["kop", "boven", "hand", "voet"]: if p.has(plek): uit.append([("emmer_leeg" if p[plek] == "emmer" else p[plek]), plek])
	return uit

func _gooi(p: Node2D, wat: Dictionary, naar: Vector2) -> void:
	for q: Array in _sprites(wat): _vlucht.append([q[0], p.position + p.punt(q[1]), naar, 0.0, 0.5, false])

## De wind neemt het mee: het landt in het water en blijft drijven.
func _waait_weg() -> void:
	for q: Array in _sprites(poging): _vlucht.append([q[0], raaf.position + raaf.punt(q[1]), Vector2(112.0 + fmod(_water.size() * 53.0 + 44.0, 136.0), 346.0 + (_water.size() % 3) * 9.0), 0.0, 0.8, true])
	_kleed(raaf, {})

func _process(delta: float) -> void:
	super(delta)
	delta = minf(delta, 0.2)
	if absf(_by - _by_doel) > 0.4:
		_by = lerpf(_by, _by_doel, 1.0 - exp(-delta * 12.0))
		_leg_toneel()
	for v: Array in _vlucht:
		v[3] += delta
		if v[3] >= v[4] and v[5]:
			Geluid.speel("plons", -8.0)
			var s := plaatje(v[0], v[2])
			s.z_index = int(v[2].y)
			s.region_enabled = false
			kunst.add_child(s)
			_water.append([s, randf() * 6.0, v[2].y])
			if _water.size() > 9: _water.pop_front()[0].queue_free()
	_vlucht = _vlucht.filter(func(v: Array) -> bool: return v[3] < v[4])
	for w: Array in _water:
		w[0].position.y = w[2] + roundf(sin(t * 1.6 + w[1]) * 1.6)
		w[0].rotation = sin(t * 1.1 + w[1]) * 0.08
	if raaf.nat > 0.0 and not _in_water: raaf.nat = maxf(0.0, raaf.nat - delta * 0.12)
	if _in_water: raaf.position.x = ZWEM_X + sin(t * 0.9) * 9.0
	for e in eenden: if is_instance_valid(e): e.kijkt = 0 if e.position.x < raaf.position.x else 3
	_lucht.queue_redraw()
	if poging.get("id", "") == "regenhoed" and raaf.draagt("boven") != "" and randf() < 0.5: _druppels.append([raaf.position + raaf.punt("boven") + Vector2(randf_range(8, 20), -4), 0.0])
	for d: Array in _druppels:
		d[1] += 200.0 * delta
		d[0].y += d[1] * delta
	_druppels = _druppels.filter(func(d: Array) -> bool: return d[0].y < GROND)
	if fase == "kies":
		_stil_s += delta
		if _stil_s > 8.0 and fmod(_stil_s, 4.0) < delta and not _tegels.is_empty(): _tegels[randi() % _tegels.size()].wiebel = 0.8
		if _stil_s > 18.0 and fmod(_stil_s, 18.0) < delta and not praat(): zeg(bever, antwoord(bever), 18, 220.0)      # blijft het stil, dan helpt Bever
var _druppels: Array = []

func _teken_lucht() -> void:
	for v: Array in _vlucht:
		var q: float = v[3] / v[4]
		var p: Vector2 = (v[1] as Vector2).lerp(v[2], q) + Vector2(0, -sin(q * PI) * 46.0)
		var pl := Platen.plaat(SPUL, v[0])
		_lucht.draw_set_transform(p.round(), q * 5.0)
		_lucht.draw_texture(pl.tex, pl.schuif + Vector2(0, pl.maat().y * 0.5))
	_lucht.draw_set_transform(Vector2.ZERO)
	for d: Array in _druppels: _lucht.draw_rect(Rect2(d[0].round(), Vector2(1, 3)), Color("8dbce4"))
	for w: Array in _water: _lucht.draw_rect(Rect2(w[0].position + Vector2(-13, 1 + sin(t * 2.0 + w[1])), Vector2(26, 2)).abs(), Color(0.85, 0.95, 1.0, 0.45))

# ------------------------------------------------------------------ leggen

func leg() -> void:
	var v := veilig()
	var b := minf(v.size.x - 16.0, 560.0)
	var x0 := (size.x - b) * 0.5
	var onder := v.end.y - 58.0
	_terug.position = Vector2(x0, onder + 4.0)
	_terug.size = Vector2(52, 50)
	_nog.size = Vector2(minf(230.0, b - 64.0), 50)
	_nog.position = Vector2(x0 + b - _nog.size.x, v.end.y - 6.0 - _nog.size.y)
	var th := 48.0
	var ty := onder - 3 * th
	for i in _tegels.size(): _tegels[i].leg(Rect2(x0, ty + i * th, b, 44.0))
	bord.maat = 19 if size.x < 430.0 else 23
	if fase == "dicht": bord.maat += 1
	var bh := 0.0
	while true:                                # hoe langer de regel, hoe kleiner de letters; er blijft altijd genoeg kade over
		bord.lijn = roundf(bord.maat * 1.3)
		bh = bord.hoogte(b)
		if bh < v.size.y * (0.52 if fase == "dicht" else 0.32) or bord.maat <= 15: break
		bord.maat -= 1
	bord.size = Vector2(b, bh)
	_by_doel = (ty if not _tegels.is_empty() else onder) - bh - 8.0      # liggen er geen stroken, dan is er meer kade te zien
	if _by <= 0.0 or Hoofd.rust: _by = _by_doel
	bord.position.x = x0
	bord._leg()
	_leg_toneel()

func _leg_toneel() -> void:
	bord.position.y = _by
	zet_toneel(0.0, _by + 10.0, BODEM)
	queue_redraw()
var _by := 0.0
var _by_doel := 0.0

## Voor proeven: plak meteen n stroken die helpen.
func proef_snel(n: int) -> void:
	_ronde += 1
	stil()
	_paal.visible = true
	bord.show()
	raaf.position = Vector2(RAAF_X, GROND)
	for i in n:
		var u := Zaken.zoek(zaak, stroken, gehad, poging.get("id", ""))
		if u["poging"].is_empty(): break
		poging = u["poging"]
		gehad.append(poging["id"])
		var goed := Zaken.aanbod(zaak, stroken, poging, toeval).filter(func(id: String) -> bool: return Zaken.verbiedt(zaak, stroken + [id], poging) != "")
		if not goed.is_empty(): stroken.append(goed[0])
	_schrijf()
	leg()
	_probeer(_ronde)

## Raaf zegt nog eens wat hij doet; Bever wijst waar je op moet letten.
func antwoord(p: Node2D) -> String:
	if fase == "kies" and p == raaf: return poging["z"]
	if fase == "kies" and p == bever: return ("Let op zijn hoofd: %s. Welk stukje gaat daarover?" if zaak["id"] == "hoed" else "Let op wat hij doet: %s. Welk stukje gaat daarover?") % poging["naam"]
	return p.grapje() if fase in ["kies", "dicht"] else ""
func tik_ding(p: Vector2) -> bool: return plek.tik(p)

func stand() -> Dictionary: return {"spel": "raaf", "fase": fase, "zaak": zaak.get("id", ""), "stroken": stroken, "poging": poging.get("id", ""), "zin": Zaken.zin(zaak, stroken)}
func _draw() -> void:
	super()
	draw_rect(Rect2(0, toneelvlak.end.y, size.x, size.y), Color("efe3d2"))
	draw_rect(Rect2(0, toneelvlak.end.y, size.x, 3), Stijl.RAND)
