# SPDX-License-Identifier: GPL-3.0-or-later
class_name Regie
extends Node
## Speelt een hoofdstukje. verhaal/hoofdstuk<nr>.gd zegt wat er na elkaar gebeurt; hier staat hoe elk ding gaat.  (Naar de regie van Los.)
##   await r.begin("loketten", {...}, klaarzet)                 naar de plek
##   await r.zeg(["een_vlek", "zonder_naam"])                   iemand zegt iets (verhaal/zinnen.json); een tik, en het gaat verder
##   var s := await r.regel("paraplu", ["stippellijn"], [...])  het bord komt voor je neus, en het wacht tot jouw figuur eraan voldoet; s = waardoor het klopte
##   await r.leer("paraplu", s)                                 de ambtenaar plakt er een strookje bij, en dat geldt vanaf dan ook
##   var wat := await r.leg_op("blad:naam", ["stempel_niemand"], [...])      wacht tot een van deze dingen daar neergelegd is
##   await r.tik("klok", [...])                                 wacht op een tik op dit ding of dier
##   var nr := await r.kies(["Graag.", "Straks."])               onder in beeld staat wat jij kunt zeggen; het kind leest het, en kiest
##   await r.lees([{"t": "..."}])                               een papier voor je neus, tot je erop tikt
## Niets is fout. Blijft het stil (of tikt het kind op Puntkomma), dan komt er een hint; is er dan nog niets gebeurd, dan doet een handje het voor.
## Elke stap houdt meteen op als het verhaal gestopt is (`gestopt`).

const HINT_S := 8.5
const PER_LETTER := 0.06                ## s: zo lang staat een zin zonder stem in beeld
const ADEM_S := 1.3
const ADEM_NA := 0.25                  ## s: zo lang blijft een gezegde zin nog staan, en is het stil, voor de volgende komt
const HOOG := 160.0
const LANG := 236.0

var gestopt := false
var nummer := 1
var wereld: Scherm
var figuur: Figuur
var tas: Tas
signal _nooit()                         ## wordt nooit gegeven: wie hierop wacht staat voorgoed stil (zie tot)
var bord: RegelBord
var blad: Blad
var gesprek: Gesprek
var handen: Handen
var stappen: Array[String] = []         ## alles wat al geweest is, voor proeven
var bij_verandering := Callable()       ## f(): er veranderde iets aan het figuur; het hoofdstukje mag ergens op reageren
var _stap := ""
var _wacht := {"soort": "", "wat": ""}
var _getikt := ""
var _gelegd := []                       ## [id, waar]
var _stil_beeld := -1
var _stil := 0.0                        ## s sinds het kind iets deed
var _beurt := 0
var _verder := false
var bij_tik := Callable()               ## f(wat): een tik op iets van de plek, voor de kleine dingen om te vinden
var _uitgang := ""
var _script: RefCounted
var fluistert := false                 ## op de kade fluistert men

func speel(hoofdstuk: int) -> void:
	nummer = hoofdstuk
	_script = (load(Hoofd.hoofdstuk(hoofdstuk)) as GDScript).new()
	await _script.speel(self)

func stop() -> void:
	if gestopt: return
	gestopt = true
	_wacht = {"soort": "", "wat": ""}
	Geluid.zwijg()
	get_tree().create_timer(4.0).timeout.connect(queue_free)      # wie nog op een tel wacht ziet dan dat het klaar is

func stand() -> Dictionary: return {"kind": _script.kind() if _script != null and _script.has_method("kind") and op_plek() else [], "hoofdstuk": nummer, "stap": _stap, "wacht": _wacht, "zegt": gesprek.tekst if gesprek != null and is_instance_valid(gesprek) and gesprek.visible else "", "t": figuur.t if figuur != null and is_instance_valid(figuur) else {}, "uit": _uitwegen()}

## Alleen voor het nagedane kind in de browser (?weet=1): wat er bij deze regel zou werken, met wat er in de zak zit. Zo kan het de vrije straat uitspelen.
func _uitwegen() -> Array:
	if not Hoofd.weet or _wacht["soort"] != "regel" or tas == null: return []
	return Regels.uitwegen(_wacht["wat"], tas.spullen).map(func(u: Array) -> Dictionary: return u[1])

func vlakken() -> Dictionary:
	var uit := {}
	if not op_plek(): return uit
	if gesprek.visible: uit["gesprek"] = gesprek.get_global_rect()
	else: for id: String in tas.spullen: if not tas.weg.has(id): uit["tas:" + id] = Rect2(tas.global_position + tas.vak(id).position, tas.vak(id).size)
	if figuur != null and is_instance_valid(figuur):
		uit["figuur"] = handen._scherm(figuur.vlak())
		for p: String in Regels.PLEKKEN: uit["kring:" + p] = Rect2(handen._kring(p) - Vector2(4, 4), Vector2(8, 8))
	if bord.visible: for id: String in Regels.alles()["woorden"]: if bord.woord_vlak(id).has_area(): uit["woord:" + id] = bord.woord_vlak(id)
	if bord.visible and bord.klap: uit["lip"] = Rect2(bord.global_position + bord.lip().position, bord.lip().size)
	for n: String in handen.doelen: uit["doel:" + n] = handen.doelen[n].call()
	for id: String in handen.los: uit["los:" + id] = handen._vlak_los(id)
	if figuur != null and is_instance_valid(figuur): for p: String in Regels.PLEKKEN: if figuur.t[p] != "": uit[p] = handen._scherm(figuur.ding_vlak(p))
	if blad.visible: uit["blad"] = blad.get_global_rect()
	if not gesprek.visible: uit["terug"] = Rect2(tas.global_position + tas.terug().position, tas.terug().size)
	if blad.visible and blad.vlak("vlek").has_area(): uit["vlek"] = blad.vlak("vlek")
	if _wacht["soort"] == "tik": uit["doel"] = _vlak_van(_wacht["wat"])
	for id: String in handen.vind: if handen._vlak_los(id).has_area(): uit["ding:" + id] = handen._vlak_los(id)
	for id: String in wereld.dieren(): if id != "speler" and wereld.dier(id).visible: uit["dier:" + id] = handen._scherm(wereld.dier(id).vlak())
	if handen.overal: uit["blad"] = Rect2(wereld.size.x * 0.5 - 20.0, tas.position.y - 60.0, 40, 40)
	if keuze != null and is_instance_valid(keuze): uit.merge(keuze.vlakken(), true)
	if _script != null and _script.has_method("vlakken"): uit.merge(_script.vlakken(), true)
	return uit

func _vlak_van(w: String) -> Rect2:
	var d: Node2D = wereld.dier(w)
	return handen._scherm(d.vlak() if d != null else wereld._vlak_ding(w, true))      # het tikvlak: bij een lamp aan een lang snoer is dat alleen de lamp

func op_plek() -> bool: return not gestopt and wereld != null and is_instance_valid(wereld) and wereld.is_inside_tree()

## De delen van een hoofdstukje, na elkaar. Bij welk deel het kind is blijft bewaard: wie halverwege ophoudt, gaat met Verder bij dat deel weer verder.
## `hoogste` = het laatste deel waar een hoofdstukje los kan beginnen (wat daarna komt heeft nodig wat er net voor gebeurde).
func delen(l: Array, hoogste := 99) -> void:
	hoogste = mini(hoogste, l.size() - 1)
	for i in range(clampi(Hoofd.begin_bij(), 0, hoogste), l.size()):
		if gestopt: return
		bij_deel(mini(i, hoogste))
		await l[i].call()

func bij_deel(i: int) -> void:
	if gestopt or int(Staat.gegevens["deel"]) == i: return
	Staat.gegevens["deel"] = i
	Staat.bewaar()

func stap(naam: String) -> void:
	if gestopt or naam == _stap: return
	_stap = naam
	stappen.append(naam)
	print("[proef] stap ", naam)

# ------------------------------------------------------------------ wachten

## Wacht tot `klaar` waar is, of zoveel tellen. false = te lang, of het verhaal stopte.
func tot(klaar: Callable, seconden := INF) -> bool:
	var t := 0.0
	var was := Time.get_ticks_usec()
	while not gestopt and not klaar.call():
		if t >= seconden: return false
		await get_tree().process_frame
		var nu := Time.get_ticks_usec()
		var dt := minf((nu - was) / 1000000.0, 0.5) if not Hoofd.rust else 0.25
		t += dt
		if Engine.get_process_frames() != _stil_beeld:                 # er wachten er vaak twee tegelijk (het handje dat wijst, en het verhaal): de stilte telt een keer per beeld. Eerst liep hij dan dubbel zo hard, en kwam de hulp al na vier tellen
			_stil_beeld = Engine.get_process_frames()
			_stil += dt
		was = nu
	if gestopt: await _nooit                                         # het verhaal is gestopt en de plek is weg: wie hier wachtte gaat niet meer verder (wat erna komt zou grijpen naar wat er niet meer is)
	return true

func pauze(s: float) -> void: await tot(func() -> bool: return false, s if not Hoofd.vlug else minf(s, 0.12))

## Wacht tot `klaar` waar is, en helpt een handje als het kind een tijd niets doet: eerst de hints, een voor een (een zin of een Callable), en daarna steeds de laatste.
func wacht_op(klaar: Callable, hints: Array = []) -> bool:
	var nr := 0
	_stil = 0.0
	while not gestopt and not klaar.call():
		var geduld := HINT_S if nr < maxi(1, hints.size()) else minf(HINT_S * (1.0 + 1.5 * (nr - hints.size() + 1)), 45.0)      # is alle hulp gezegd, dan komt de laatste steeds later terug: wie nadenkt wil niet om de acht tellen hetzelfde horen
		if await tot(func() -> bool: return klaar.call() or _stil > geduld and handen.sleept == ""): if klaar.call(): break
		if gestopt: return false
		if not hints.is_empty():
			var h: Variant = hints[mini(nr, hints.size() - 1)]
			for q: Variant in (h if h is Array else [h]):
				if q is Callable: await q.call()
				elif not klaar.call():
					_hulp_klaar = klaar                                  # doet het kind het terwijl de hulp nog klinkt, dan houdt de hulp op: anders lijkt het of de tik niet aankwam
					await zeg(q)
					_hulp_klaar = Callable()
			nr += 1
		_stil = 0.0
	return not gestopt

# ------------------------------------------------------------------ de plek

func begin(plek: String, gegevens := {}, klaarzet := Callable()) -> void:
	if gestopt: await _nooit
	var g := {"plek": plek, "speler": "jij", "maatje": "wezel"}
	g.merge(gegevens, true)
	Staat.plek = plek
	wereld = await Hoofd.nu.ga("wereld", g)
	if gestopt: await _nooit
	figuur = wereld.dier("speler")
	handen = Handen.new()
	bord = RegelBord.new()
	blad = Blad.new()
	tas = Tas.new()
	gesprek = Gesprek.new()
	for c: Control in [gesprek, tas, blad, bord, handen]: wereld.hang_op(c)      # hang_op legt elke volgende eronder; de handen moeten juist alles als eerste voelen
	handen.get_parent().move_child(handen, -1)
	handen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for q: Array in [["wereld", wereld], ["figuur", figuur], ["tas", tas], ["bord", bord], ["blad", blad], ["gesprek", gesprek]]: handen.set(q[0], q[1])
	handen.getikt.connect(_op_tik)
	handen.gelegd.connect(func(id: String, waar: String) -> void:
		_stil = 0.0
		_gelegd = [id, waar])
	handen.opgepakt.connect(func(_id: String) -> void: _stil = 0.0)
	wereld.getikt.connect(_op_tik)
	wereld.dier_getikt.connect(_op_tik)
	wereld.uitgang.connect(func(id: String) -> void: _uitgang = id)      # zonder luisteraar zou de wereld zelf naar de volgende plek gaan
	_uitgang = ""
	if figuur != null: figuur.veranderd.connect(_op_verandering)
	wereld.resized.connect(_leg)
	if not Hoofd.nu.randen_veranderd.is_connected(_leg): Hoofd.nu.randen_veranderd.connect(_leg)
	_leg()
	if klaarzet.is_valid(): klaarzet.call()
	_leg()

func _leg() -> void:
	if not op_plek() or tas == null: return
	var maat := wereld.size
	var r := Hoofd.randen
	var px := maat.x / 270.0
	var over := maxf(0.0, maat.y - maat.x * 4.0 / 3.0 - HOOG - r[3])
	var meer := floorf(minf(wereld.lucht_erbij(), maxf(0.0, over - (LANG - HOOG)) / px))      # op een lange telefoon komt er lucht boven de plek, en wordt de tas wat groter
	var hoog := HOOG + r[3] + over - meer * px
	for c: Control in [tas, gesprek]:
		c.position = Vector2(0, maat.y - hoog)
		c.size = Vector2(maat.x, hoog)
	tas.queue_redraw()
	gesprek.leg()
	wereld.zet_meer(meer)
	wereld.zet_vrij(tas.position.y)
	bord.breed = minf(maat.x - 16.0, 480.0)
	bord.leg()
	bord.thuis = r[1] + 8.0
	bord.position = Vector2(roundf((maat.x - bord.breed) * 0.5), bord.rust_y() if bord.visible and bord.zin == "" or not bord.visible or bord._gaat == null or not bord._gaat.is_running() else bord.position.y)
	blad.breed = minf(maat.x - 28.0, 440.0)
	blad.leg()
	blad.position = Vector2(roundf((maat.x - blad.breed) * 0.5), maxf(r[1] + 8.0, tas.position.y - blad.size.y - 12.0) if not blad.bovenaan else r[1] + 8.0)      # onderaan: dan blijf je jezelf en het loket zien

func hoor(naam: String, db := 0.0) -> void: if not gestopt: Geluid.speel(naam, db)
func loop(id: String, waar: Variant) -> void: if op_plek(): await wereld.loop(id, waar)
func doe(id: String, wat: String, ms := 900) -> void: if op_plek() and wereld.dier(id) != null: wereld.dier(id).doe(wat, ms)
func dier_kijkt(id: String, kant: int) -> void: if op_plek() and wereld.dier(id) != null: wereld.dier(id).draai(kant)      # 0 rechts, 3 links, 1 en 2 op de rug gezien
func deeltjes(soort: String, waar: Vector2, n := 8, breed := 12.0) -> void: if op_plek(): wereld.deeltjes().strooi(soort, waar, n, breed)

## Zet iets neer dat niet bij de plek hoort: een ding uit beeld/spul. `waar` in kunstpixels.
func zet_ding(id: String, plaat: String, waar: Vector2, hoog := 0.0, diep := 0.0) -> void:
	if not op_plek(): return
	var v := Platen.van_plek(wereld.plek, waar)
	wereld._maak_ding({"id": id, "atlas": Platen._vel("spul", plaat).get_file(), "plaat": plaat, "beeld": [plaat], "x": v.x, "z": v.y, "y": hoog, "d": diep})
	wereld._beeld_nu(wereld.ding(id), true)

func vul_tas(l: Array) -> void:
	if op_plek():
		tas.vul(l)
		_leg()

## Een ding komt in je zak: het vliegt er vanaf daar heen.
func krijg(id: String, van: Vector2) -> void:
	if not op_plek(): return
	tas.erbij(id)
	if Hoofd.rust: return
	tas.weg[id] = true
	var q := Spullen.plaat(id)
	var s := Sprite2D.new()
	s.texture = q.tex
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.scale = Vector2.ONE * wereld.maat()
	handen.add_child(s)
	var a: Vector2 = wereld.op_scherm(van)
	var b := tas.global_position + tas.vak(id).get_center()
	var t := create_tween()
	t.tween_method(func(g: float) -> void: s.position = a.lerp(b, g) - Vector2(0, sin(g * PI) * 90.0), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_SINE)
	await t.finished
	if gestopt or not is_instance_valid(s): await _nooit
	s.queue_free()
	tas.weg.erase(id)
	tas.schud[id] = 1.0
	hoor("tas_in")

# ------------------------------------------------------------------ praten

func zeg(ids: Variant) -> void:
	for id: String in (ids if ids is Array else [ids]):
		if gestopt: await _nooit
		await _zeg_een(id)
	if gestopt: await _nooit

func wie_is(wie: String) -> Node2D:
	var d: Node2D = wereld.dier(wie)
	return d if d != null or wie != "puntkomma" else wereld.dier("maatje")

## Een zin die de regelmachine zelf maakte; daar is dus geen id van, en (nog) geen stem.
func zeg_zelf(wie: String, tekst: String) -> void:
	_los[tekst] = {"wie": wie, "tekst": tekst}
	await _zeg_een(tekst)
var _los := {}

var _hulp_klaar := Callable()
func _al_gedaan() -> bool: return _hulp_klaar.is_valid() and _hulp_klaar.call()

func _zeg_een(id: String) -> void:
	if not op_plek(): return
	_beurt += 1
	var b := _beurt
	var z: Dictionary = _los[id] if _los.has(id) else Zinnen.van(id)
	_verder = false
	gesprek.fluister = fluistert and z["wie"] != "otter"               # Otter las het bordje niet
	gesprek.zeg(z["wie"], str(z.get("gevoel", "neutraal")), z["tekst"])
	var d := wie_is(z["wie"])
	if d != null and d.visible: d.doe("praat", 260 * str(z["tekst"]).split(" ").size())
	wijs(str(z.get("kijk", "")))
	var duur := ADEM_S + PER_LETTER * str(z["tekst"]).length()
	if Hoofd.vlug: duur = 0.12
	if Hoofd.weet: print("STEM begin %s t=%d%s" % [id, Time.get_ticks_msec(), (" AFGEKAPT %s nog %.1f" % [Geluid._id, Geluid.stem_duur()]) if Geluid.praat() and Geluid.stem_duur() > 0.25 else ""])      # voor het nagedane kind: praat er iemand door een ander heen?
	if ResourceLoader.exists("res://stem/nl/%s.ogg" % id) and not Hoofd.vlug:
		Geluid.stem("nl/" + id)
		await tot(func() -> bool: return _verder or b != _beurt or not Geluid.praat() or _al_gedaan(), 12.0)
		if (_verder or _al_gedaan()) and b == _beurt: Geluid.zwijg()      # weggetikt, of het kind deed al wat de hulp zei: dan praat de stem niet door zonder ballon
		elif b == _beurt: await tot(func() -> bool: return _verder or b != _beurt or _al_gedaan(), ADEM_NA)      # een adem voor de volgende begint: de opnamen zijn strak bijgeknipt, en zonder dit valt de een de ander in de rede
	else: await tot(func() -> bool: return _verder or b != _beurt or _al_gedaan(), duur)
	if Hoofd.weet: print("STEM eind %s t=%d%s" % [id, Time.get_ticks_msec(), " INGEHAALD" if b != _beurt else " TIK" if _verder else ""])
	if gestopt or b != _beurt: return
	if is_instance_valid(gesprek):
		gesprek.hoofd.praat = false
		gesprek.hide()
	_stil = 0.0

## Hier gaat het over: een ring om het ding of het dier.
func wijs(wat: String) -> void:
	if not op_plek() or wat == "" or blad.visible: return
	var dier := wie_is(wat)
	if dier != null: KijkRing.op(wereld, dier.gezicht().get_center() if dier.gezicht().has_area() else dier.vlak().get_center(), 20.0)
	elif not wereld.ding(wat).is_empty():
		var v: Rect2 = wereld._vlak_ding(wat, true)
		KijkRing.op(wereld, v.get_center(), clampf(maxf(v.size.x, v.size.y) * 0.6, 20.0, 60.0))

# ------------------------------------------------------------------ tikken

func _op_tik(w: String) -> void:
	if gestopt: return
	_stil = 0.0
	match w:
		"gesprek":
			if not gesprek.klaar(): gesprek.alles()
			else: _verder = true
		"terug": Hoofd.nu.naar_titel()
		"overal": _getikt = "blad"
		"blad":
			var w2 := blad.tik(handen.laatste - blad.global_position)
			_getikt = "blad" if w2 == "" else "woord:" + w2               # een woord aantikken klapt iets open; het papier blijft
			_leg()
			if bij_tik.is_valid() and not gesprek.visible and w2 != "": bij_tik.call(_getikt)
			if blad.vlak("vlek").has_area() and blad.vlak("vlek").grow(8.0).has_point(handen.laatste) and bij_tik.is_valid(): bij_tik.call("vlek")
		_:
			_getikt = w.trim_prefix("los:").trim_prefix("dier:").trim_prefix("ding:")
			if _getikt in ["maatje", "puntkomma"] and _wacht["soort"] != "": _stil = HINT_S + 1.0      # een tik op Puntkomma is om hulp vragen: dan komt de hint meteen
			if bij_tik.is_valid() and not gesprek.visible and w != "figuur": bij_tik.call(_getikt)

func _op_verandering() -> void:
	_stil = 0.0
	if bij_verandering.is_valid(): bij_verandering.call()

## Wacht op een tik op een dier of een ding van de plek. Blijft het stil, dan komen de hints, en gloeit het.
func tik(wat: String, hints: Array = []) -> void:
	if gestopt: await _nooit
	_wacht = {"soort": "tik", "wat": wat}
	_getikt = ""
	if wereld.dier(wat) != null: wereld.dier(wat).zet_wolk(true)
	else:
		wereld.gegevens["tikbaar"] = [wat]
		wereld.maak_tikbaar()
		wereld.gloei([wat])
	dan(func() -> void:                                              # niet wachten tot het kind vastzit: na een paar tellen wijst het handje al
		await pauze(2.2)
		while op_plek() and _wacht["soort"] == "tik" and _wacht["wat"] == wat and not Hoofd.rust:
			if not gesprek.visible: handen.wijs_tik(_vlak_van(wat).get_center())
			await tot(func() -> bool: return false, 5.0))
	var h := hints.duplicate() if not hints.is_empty() else [func() -> void: pass]
	h[-1] = [h[-1], func() -> void: if op_plek(): handen.wijs_tik(_vlak_van(wat).get_center())]
	await wacht_op(func() -> bool: return _getikt == wat, h)
	if gestopt: return
	if wereld.dier(wat) != null: wereld.dier(wat).zet_wolk(false)
	wereld.gloei([])
	wereld.gegevens["tikbaar"] = []
	_wacht = {"soort": "", "wat": ""}
	hoor("kies")

## Een regel die ergens hangt, om te lezen: hij komt groot voor je neus, en een tik doet hem weer weg. Een woord met een stippellijn klapt open.
func lees_regel(id: String, hints: Array = []) -> void:
	if gestopt: await _nooit
	bord.toon(id)
	_leg()
	await lees_bord(hints)

func lees_bord(hints: Array = []) -> void:
	bord.verder = true
	_wacht = {"soort": "lees", "wat": "blad"}
	_getikt = ""
	await pauze(0.9)                                                  # een tik die nog van het bordje zelf was telt niet
	if gestopt: await _nooit
	_getikt = ""
	handen.overal = true
	await wacht_op(func() -> bool: return _getikt in ["blad", "bord"], hints if not hints.is_empty() else [func() -> void: handen.wijs_tik(Vector2(wereld.size.x * 0.5, tas.position.y - 40.0))])
	handen.overal = false
	bord.verder = false
	_wacht = {"soort": "", "wat": ""}
	bord.weg()

## Wat zeg jij? Onder in beeld staan een paar zinnen (of het begin van een zin, met een paar woorden), het kind leest ze en kiest er een. Geeft het nummer.
var keuze: Keuze
func kies(opties: Array, begin_ := "", hints: Array = []) -> int:
	if not op_plek(): return 0
	keuze = Keuze.new()
	keuze.opties = opties
	keuze.begin = begin_
	keuze.gesprek = gesprek
	wereld.hang_op(keuze)
	keuze.get_parent().move_child(keuze, -1)                         # boven de handen: dit wil zijn eigen tikken
	keuze.leg(Rect2(tas.position, tas.size))
	keuze.terug.connect(func() -> void: Hoofd.nu.naar_titel())
	var k := keuze
	wereld.resized.connect(func() -> void: if is_instance_valid(k) and op_plek(): k.leg(Rect2(tas.position, tas.size)))
	_wacht = {"soort": "kies", "wat": begin_, "n": opties.size()}
	var nr := [0]
	await wacht_op(func() -> bool: return not is_instance_valid(k) or k.nr >= 0, hints + [func() -> void:
		if is_instance_valid(k):                                     # het handje gaat ze langs, een voor een; het zegt niet welke
			k.wijst = nr[0] % opties.size()
			nr[0] += 1])
	_wacht = {"soort": "", "wat": ""}
	var uit := k.nr if is_instance_valid(k) else 0
	if not gestopt: await pauze(0.25)
	if is_instance_valid(k): k.queue_free()
	keuze = null
	return maxi(0, uit)

## De weg naar buiten is open: wacht tot het kind erheen loopt.
func weg_door(uitgang: String, hints: Array = []) -> void:
	if gestopt: await _nooit
	wereld.gegevens["dicht"] = wereld.gegevens.get("dicht", []).filter(func(u: String) -> bool: return u != uitgang)
	_uitgang = ""
	handen.mag_lopen = true
	_wacht = {"soort": "weg", "wat": uitgang}
	await wacht_op(func() -> bool: return _uitgang == uitgang, hints + [func() -> void:
		for u: Dictionary in wereld.plek.get("uitgangen", []): if u["id"] == uitgang: handen.wijs_tik(wereld.op_scherm(Vector2(u["vlak"][0] + u["vlak"][2] * 0.5, u["vlak"][1] + u["vlak"][3] * 0.6)))])
	_wacht = {"soort": "", "wat": ""}

## Alles wat het figuur vasthoudt gaat terug naar waar het hoort.
func handen_leeg() -> void:
	if not op_plek() or figuur == null: return
	for p: String in Regels.PLEKKEN:
		var id := figuur.haal(p)
		if id != "": handen.terug_naar(id)

# ------------------------------------------------------------------ een regel

## Het bord komt voor je neus en blijft er, en de wereld rekent steeds uit of jij eraan voldoet. `af` = het kind gaat iets anders doen (een ander bord); dan is het antwoord leeg. `lezen` = hints zolang het woord met de stippellijn nog niet open is, `doen` = daarna.
func regel(id: String, lezen: Array = [], doen: Array = [], af := Callable()) -> Dictionary:
	if gestopt: await _nooit
	bord.toon(id)
	_leg()
	_wacht = {"soort": "regel", "wat": id}
	handen.mag_slepen = true
	var w: String = Regels.regel(id)["leert"]
	handen.wil = str(Regels.woord(w)["wijst"])
	var goed := func() -> bool: return Regels.mag(id, figuur.t) and handen.sleept == ""
	var nr := [0, 0]
	while not gestopt and not goed.call():
		_stil = 0.0
		await tot(func() -> bool: return goed.call() or af.is_valid() and af.call() or _stil > HINT_S and handen.sleept == "")
		if af.is_valid() and af.call():
			_wacht = {"soort": "", "wat": ""}
			return {}
		if gestopt or goed.call(): break
		if not w in bord.open:
			if nr[0] < lezen.size(): await zeg(lezen[nr[0]])
			if op_plek() and not w in bord.open:
				bord.klap_om(false)
				bord.licht_op(w, 2.0)
				handen.wijs_tik(bord.woord_vlak(w).get_center())
			nr[0] += 1
			if nr[0] > 3: bord.open_woord(w)                          # lang genoeg gewezen: dan gaat het vanzelf open
			continue
		if nr[1] < doen.size(): await zeg(doen[nr[1]])
		if op_plek() and not goed.call() and nr[1] >= mini(1, doen.size()): _doe_voor(id, nr[1])
		nr[1] += 1
	if gestopt: return {}
	var s := Regels.spoor(w, figuur.t) if not Regels.is_vol(w) else {"vol": true}
	_wacht = {"soort": "", "wat": ""}
	await pauze(0.55)                                              # even zien wat je deed
	return s

## Het handje doet het voor: eerst alleen waar, en als het dan nog stil blijft ook met iets dat werkt.
func _doe_voor(id: String, nr: int) -> void:
	var l := Regels.uitwegen(id, tas.spullen.filter(func(d: String) -> bool: return not tas.weg.has(d)) + handen.los.values())
	if l.is_empty(): return
	var q: Array = l[nr % l.size()]
	for p: String in Regels.PLEKKEN: if q[1][p] != "":
		var ding: String = q[1][p]
		var van := tas.global_position + tas.vak(ding).get_center()
		for los: String in handen.los: if handen.los[los] == ding: van = handen._vlak_los(los).get_center()      # het staat op straat
		handen.doe_voor(van, handen._kring(p), ding)
		return
	handen.wijs_tik(handen._scherm(figuur.vlak()).get_center())

## De ambtenaar plakt er een strookje bij over wat je deed.
func leer(id: String, s: Dictionary, zin := "", wie := "reiger") -> void:
	if gestopt: await _nooit
	if s.is_empty() or s.has("vol"): return
	var w: String = Regels.regel(id)["leert"]
	if not Regels.leer(w, s, tas.spullen + handen.los.values()): return
	Staat.leer()
	if bord.visible and bord.regel == id:
		bord.open_woord(w)
		_leg()
	else:
		bord.toon(id)
		bord.open_woord(w)
		_leg()
	hoor("papier")
	bord.plak()
	doe(wie, "krast" if wie == "reiger" else "blij", 900)
	await pauze(0.9)
	if zin != "": await zeg("ik_geef_het_op" if Regels.is_vol(w) else zin)

# ------------------------------------------------------------------ papieren, en iets ergens neerleggen

func toon_blad(l: Array, bovenaan := false) -> void:
	if not op_plek(): return
	if handen.til != "": handen._til_terug()
	blad.toon(l)
	blad.bovenaan = bovenaan
	_leg()
	blad.verschijn()
func blad_weg() -> void: if op_plek(): blad.weg()

## Een papier om te lezen; een tik erop, en het gaat weg.
func lees(l: Array, hints: Array = [], bovenaan := false) -> void:
	toon_blad(l, bovenaan)
	_wacht = {"soort": "lees", "wat": "blad"}
	_getikt = ""
	blad.verder = true
	handen.overal_blad = true                                        # waar je ook tikt: het papier gaat weg (een woord met een stippellijn klapt open)
	await wacht_op(func() -> bool: return _getikt == "blad", hints)
	handen.overal_blad = false
	_wacht = {"soort": "", "wat": ""}
	blad_weg()

## Wacht tot een van `mag` op `waar` gelegd is; geeft welke. Iets anders gaat terug. `waar`: "blad:naam" (stippeltjes of een hokje), "boven", "hand", "voet", een dier of een ding van de plek.
## Op je figuur telt overal: wat om je pols hoort schuift daar zelf heen. `ander` = f(ding, waar): het kind legt het bij iemand anders.
func leg_op(waar: String, mag: Array, hints: Array = [], ander := Callable()) -> String:
	if gestopt: await _nooit
	handen.wil = waar if waar in Regels.PLEKKEN else ""
	handen.enig = waar if mag.size() == 1 else ""
	handen.doelen[waar] = _doel.bind(waar)
	if waar in Regels.PLEKKEN: handen.doelen.erase(waar)
	handen.mag_slepen = true
	_wacht = {"soort": "leg", "wat": waar, "mag": mag}
	_gelegd = []
	_getikt = ""
	var uit := ""
	var doe_het_voor := func() -> void:
		if not op_plek(): return
		var naar: Vector2 = _doel(waar).get_center() if handen.doelen.has(waar) else handen._kring(waar)
		for id: String in mag: if tas.vak(id).has_area() and not tas.weg.has(id): return handen.doe_voor(tas.global_position + tas.vak(id).get_center(), naar, id)
		for p: String in Regels.PLEKKEN: if figuur.t[p] in mag: return handen.doe_voor(handen._kring(p), naar, figuur.t[p])
		for l: String in handen.los: if handen.los[l] in mag: return handen.doe_voor(handen._vlak_los(l).get_center(), naar, handen.los[l])
	var h := (hints.map(func(q: Variant) -> Array: return [q, doe_het_voor]) if mag.size() == 1 else hints) + [doe_het_voor]      # na elke zin meteen het handje; is er iets te kiezen, dan pas aan het eind, want het verklapt het antwoord
	while not gestopt and uit == "":
		await wacht_op(func() -> bool: return not _gelegd.is_empty() or _getikt == "blad" and blad.visible and not waar.begins_with("blad:"), h)
		if gestopt: return ""
		if _gelegd.is_empty():                                         # het briefje is gelezen: het papier gaat weg, en het ding laat zelf zien waar het heen moet
			_getikt = ""
			blad_weg()
			if mag[0] in tas.spullen and not tas.weg.has(mag[0]): handen.til_op(mag[0])
			continue
		var g := _gelegd
		_gelegd = []
		var op_hem: bool = g[1] in Regels.PLEKKEN
		if g[0] in mag and (g[1] == waar or op_hem and waar in Regels.PLEKKEN):
			if g[1] != waar:
				figuur.haal(g[1], false)
				figuur.zet(waar, g[0])
			uit = g[0]
		elif g[1] == waar or not op_hem:
			handen.terug_naar(g[0])
			if g[1] != waar and ander.is_valid(): await ander.call(g[0], g[1])
		elif g[0] in mag:                                              # op jou, maar het moet ergens anders heen: het papier gaat opzij, en het laat zien waarheen
			figuur.haal(g[1], false)
			handen.terug_naar(g[0])
			if not waar.begins_with("blad:"): blad_weg()
			if g[0] in tas.spullen: handen.til_op(g[0])
	handen.doelen.erase(waar)
	handen.wil = ""
	handen.enig = ""
	_wacht = {"soort": "", "wat": ""}
	return uit

func _doel(waar: String) -> Rect2:
	if not op_plek(): return Rect2()
	if waar.begins_with("blad:"): return blad.vlak(waar.trim_prefix("blad:")) if blad.visible else Rect2()
	return _vlak_van(waar)

# ------------------------------------------------------------------ het eind

## Iets dat ernaast loopt: het verhaal wacht er niet op.
func dan(f: Callable) -> void: await f.call()

func klaar(volgende := 0) -> void:
	if gestopt: await _nooit
	stap("klaar")
	Staat.uit(nummer)
	hoor("einde")
	await pauze(0.8)
	if gestopt: return
	if volgende > 0 and Hoofd.is_er(volgende): Hoofd.nu.speel(volgende)
	else: Hoofd.nu.naar_titel()
