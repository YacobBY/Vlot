# SPDX-License-Identifier: GPL-3.0-or-later
class_name Regie
extends Node
## Speelt een hoofdstukje van een zaak. verhaal/hoofdstuk<nr>.gd zegt wat er na elkaar gebeurt; hier staat hoe elk ding gaat.  (De opzet komt uit Los; het kunstje is van Klopt.)
##   await r.begin("praatplein", {}, klaarzet)                  naar de plek
##   await r.zeg(["kwart_over_drie", "ik_geloof_er_niets_van"]) iemand zegt iets (verhaal/zinnen.json); een tik op het praatvak gaat sneller
##   var wat := await r.tik(["cel"], ["hint_de_cel"])           wacht op een tik op een van deze dieren, dingen of vakken; blijft het stil, dan komen de hints
##   await r.lees_vel("brief_luiaard")                          het kind leest een vel (verhaal/vellen/<id>.json); daarna zit het in het dossier
##   await r.in_versie("meeuwen")                               het leest een verklaring, en de plek wordt die versie
##   await r.veeg(["hint_met_je_vinger"])                       wacht tot het kind het vel heen en weer schoof
##   await r.zoek("geit")                                       het kind zoekt wat er wringt en kiest de zin die niet kan; dan scheurt de versie
##   r.vak("torendeur", Rect2(...))    r.vondst("bogen", f)     een plek zonder eigen ding, en iets kleins om te vinden
## Elke stap houdt meteen op als het verhaal gestopt is (`gestopt`).

const Dier := preload("res://schermen/wereld/dier.gd")
const HINT_S := 11.0
const PER_LETTER := 0.072               ## s: zo lang staat een zin zonder opname in beeld: het kind moet hem zelf kunnen lezen ...
const BASIS_S := 1.2                    ## ... en dit komt erbij
const ADEM_S := 0.15
const GENOEG := 0.6                     ## zoveel van de woorden gehoord: dan is de zin gelezen

var gestopt := false
var nummer := 1
var zaak: Scherm
var doek: Doek
var echt: Toneel
var versie: Toneel
var haak: Node2D
var vakken := {}                        ## id -> Rect2 in kunstpixels
var vondsten := {}                      ## id -> Callable
var stappen: Array[String] = []
var gelezen: Array[String] = []
var _stap := ""
var _wacht := {"soort": "", "wat": ""}
var _spreekt := ""
var _beurt := 0
var _sneller := false
var _getikt := ""
var _script: RefCounted
var _vondst_bezig := false
var _vlucht: Tween

func speel(hoofdstuk: int) -> void:
	nummer = hoofdstuk
	_script = (load(Hoofd.hoofdstuk(hoofdstuk)) as GDScript).new()
	await _script.speel(self)

## Bij welk deel begint dit hoofdstukje? Bij het begin, of waar het kind ophield (het kruisje, of de telefoon die uitging). ?vanaf=3 gaat voor.
func vanaf(aantal: int) -> int:
	var u := Brug.uit_adres("vanaf")
	return clampi(int(u) if u != "" else int(Staat.gegevens["waar"].get(str(nummer), 0)), 0, aantal - 1)

## Speelt de delen na elkaar, en onthoudt steeds waar we zijn.
func speel_delen(delen: Array[Callable], van: int) -> void:
	for i in range(van, delen.size()):
		if gestopt: return
		Staat.gegevens["waar"][str(nummer)] = i
		Staat.bewaar()
		await delen[i].call()

func stop() -> void:
	if gestopt: return
	gestopt = true
	_wacht = {"soort": "", "wat": ""}
	Oor.stop()
	Geluid.zwijg()
	get_tree().create_timer(4.0).timeout.connect(queue_free)      # wie nog op een tel wacht ziet dan dat het klaar is

func op_plek() -> bool: return not gestopt and zaak != null and is_instance_valid(zaak) and zaak.is_inside_tree()

func stap(naam: String) -> void:
	if gestopt or naam == _stap: return
	_stap = naam
	stappen.append(naam)
	print("[proef] stap ", naam)

## Het hoofdstukje is uit.
func klaar() -> void:
	if gestopt: return
	Staat.gegevens["waar"].erase(str(nummer))
	Staat.uit(nummer)
	stap("uit")
	var verder := 0
	if not Hoofd.rust and not Hoofd.vlug and op_plek():
		var k := Kaart.maak(nummer)
		zaak.boven.add_child(k)
		_wacht = {"soort": "kaart", "wat": str(nummer)}
		var keus := [-1]
		k.gekozen.connect(func(n: int) -> void: keus[0] = n)
		await tot(func() -> bool: return keus[0] >= 0)
		if gestopt: return
		verder = keus[0]
	Hoofd.nu.regie = null
	stop()
	if verder > 0: Hoofd.nu.speel(verder)
	else: Hoofd.nu.ga("titel")

# ------------------------------------------------------------------ voor de proefspeler

func stand() -> Dictionary: return {"hoofdstuk": nummer, "stap": _stap, "wacht": _wacht, "zin": _spreekt, "gelezen": gelezen}

func vlakken() -> Dictionary:
	var uit := {}
	if not op_plek(): return uit
	if _wacht["soort"] == "tik" and echt.dingen.has("vel_meeuwen"): uit["vel_meeuwen"] = doek.vlak_op_scherm(vlak_van("vel_meeuwen"))
	if _wacht["soort"] in ["zoek", "pas"]: uit["greep"] = doek.greep_vlak()
	if _wacht["soort"] == "tik": uit["doel"] = doek.vlak_op_scherm(vlak_van(str(_wacht["wat"]).get_slice("|", 0)))
	if _wacht["soort"] in ["veeg", "zoek"]:
		uit["greep"] = doek.greep_vlak()
		uit["doek"] = doek.get_global_rect()
	if str(_wacht.get("doel", "")) != "": uit["doel"] = doek.vlak_op_scherm(vlak_van(str(_wacht["doel"])))
	if stroken != null and is_instance_valid(stroken):
		for i in stroken.stroken.size(): uit["strook_%d%s" % [i + 1, "_goed" if stroken_van(str(_wacht["wat"]))["zinnen"][i].get("klopt_niet", false) else ""]] = stroken.stroken[i].get_global_rect()
		if stroken.hand != null and not stroken.bezig: uit["hand"] = stroken.hand.get_global_rect()
	if filmblad != null and is_instance_valid(filmblad) and not filmblad.bezig: uit.merge(filmblad.strook_vlakken())
	if typen != null and is_instance_valid(typen) and not typen.bezig:
		var t := typen.toetsen()
		for k: String in t: uit["typ_" + (k if k != " " else "spatie")] = Rect2(typen.global_position + (t[k] as Rect2).position, (t[k] as Rect2).size)
	if stapel != null and is_instance_valid(stapel): uit.merge(stapel.vlakken())
	if briefje != null and is_instance_valid(briefje) and not briefje.bezig: for id: String in briefje.los(): uit["brief_" + id] = briefje.strook_vlak(id)
	if mos != null and is_instance_valid(mos) and not mos.nog().is_empty(): uit["mosregel"] = mos.rij_vlak(mos.nog()[0])
	if _wacht["soort"] == "wis": uit["ding"] = doek.vlak_op_scherm(vlak_van(str(_wacht["wat"])))
	if haakjes != null and is_instance_valid(haakjes) and not haakjes.bezig: for n: int in haakjes.open_(): uit["haak_%d" % n] = haakjes.vlak(n)
	if baanstuk != null and is_instance_valid(baanstuk) and not baanstuk.bezig: for id: String in baanstuk.volgorde: uit["stuk_" + id] = baanstuk.stuk_vlak(id)
	if bladen != null and is_instance_valid(bladen) and not bladen.bezig:
		for id: String in bladen.volgorde: uit["blad_" + id] = bladen.blad_vlak(id)
	if _wacht["soort"] == "sleep":
		uit["ding"] = doek.vlak_op_scherm(vlak_van(str(_wacht["wat"])))
		uit["doel"] = doek.vlak_op_scherm(vlak_van(str(_wacht["op"])))
	if _wacht["soort"] in ["pas", "leg"]:
		uit["bakje"] = zaak.bakje.vlak_van(str(_wacht["wat"]).get_slice("|", 0))
		uit["doel"] = doek.vlak_op_scherm(vlak_van(str(_wacht["op"])))
	return uit

func vlak_van(id: String) -> Rect2:
	if vakken.has(id): return vakken[id]
	if id == "haak" and haak != null: return haak.vlak()
	for t: Toneel in ([versie, echt] if doek.aan else [echt]):
		var r := t.vlak_van(id)
		if r.size.x > 1.0: return r
	return Rect2()

# ------------------------------------------------------------------ wachten

## Wacht tot `klaar_` waar is, of zoveel tellen. false = te lang, of het verhaal stopte.
func tot(klaar_: Callable, seconden := INF) -> bool:
	var t := 0.0
	var was := Time.get_ticks_usec()
	while not gestopt and not klaar_.call():
		if t >= seconden: return false
		await get_tree().process_frame
		var nu := Time.get_ticks_usec()
		t += minf((nu - was) / 1000000.0, 0.5) if not Hoofd.rust else 0.25
		was = nu
	return not gestopt

func pauze(s: float) -> void: await tot(func() -> bool: return false, s * (0.3 if Hoofd.vlug else 1.0))

# ------------------------------------------------------------------ de plek

func begin(plek: String, gegevens := {}, klaarzet := Callable()) -> void:
	if gestopt: return
	var g := {"plek": plek}
	g.merge(gegevens, true)
	vakken = {}
	vondsten = {}
	knipsel_vondst = Callable()
	zaak = await Hoofd.nu.ga("zaak", g)
	if gestopt: return
	doek = zaak.doek
	echt = doek.echt
	versie = doek.versie
	haak = null
	Geluid.sfeer({"praatplein": "nacht" if gegevens.get("avond", false) else "water", "torentrap": "wind", "klokkamer": "wind", "telefooncel": "binnen"}.get(plek, ""))
	doek.getikt.connect(_op_tik)
	zaak.praat.verder.connect(func() -> void:                  # er praat iemand: vlugger. Is het stil: wat moet ik doen?
		if _spreekt != "": _sneller = true
		else: _vraag = true)
	zaak.dossier.connect(_open_dossier)
	zaak.bakje.losgelaten.connect(_op_knipsel)
	zaak.bakje.getikt.connect(func(_id: String) -> void: _vraag = _wacht["soort"] in ["pas", "leg"])
	_vul_bakje()
	zaak.terug_van = func() -> bool:
		if stroken == null or not is_instance_valid(stroken): return false
		stroken.tik_ernaast()
		return true
	if klaarzet.is_valid(): klaarzet.call()

func px(x: float, y: float) -> Vector2: return Platen.van_plek(echt.plek, Vector2(x, y))

func hoor(naam: String, db := 0.0) -> void: if not gestopt: Geluid.speel(naam, db)
func vak(id: String, r: Rect2) -> void: vakken[id] = r
## Iets kleins om te vinden: een tik erop, en `f` speelt, als er niets anders bezig is.
func vondst(id: String, f: Callable) -> void: vondsten[id] = f

func doe(id: String, wat: String, ms := 900) -> void:
	if not op_plek(): return
	var d: Node2D = haak if id == "haak" else echt.dier(id)
	if d != null: d.doe(wat, ms)
func houding(id: String, wat: String) -> void:
	if not op_plek(): return
	var d: Node2D = haak if id == "haak" else echt.dier(id)
	if d != null: d.houding = wat

# ------------------------------------------------------------------ Haak: hij blijft altijd voor het papier

func zet_haak(waar: Vector2, kijkt := 3) -> void:
	if not op_plek(): return
	if haak != null and is_instance_valid(haak): haak.queue_free()
	haak = Dier.maak(echt.plek, "haak", "ekster", Vector2.ZERO, kijkt)
	doek.voor.add_child(haak)
	haak.position = waar
	haak.z_index = 0
	for k in haak.get_children(): if k is Sprite2D and not k.z_as_relative:      # zijn schaduw ligt anders over de vellen heen
		k.z_as_relative = true
		k.z_index = 0

## Haak vliegt ergens heen, met een boog.
func haak_naar(waar: Vector2, s := 0.0) -> void:
	if not op_plek() or haak == null: return
	var van := haak.position
	var ver := van.distance_to(waar)
	if ver < 3.0: return
	if _vlucht != null and _vlucht.is_valid(): _vlucht.kill()
	haak.draai(0 if waar.x > van.x else 3)
	if Hoofd.rust or not is_inside_tree():
		haak.position = waar
		return
	if s <= 0.0: s = clampf(ver / 260.0, 0.28, 0.8)
	hoor("vleugels", -8.0)
	haak.vast(true)
	haak.zet_schaduw(false)
	var t := create_tween()
	_vlucht = t
	t.tween_method(func(g: float) -> void:
		if not is_instance_valid(haak): return
		haak.toon("vliegA" if int(g * s * 14.0) % 2 == 0 else "vliegB")
		haak.position = (van.lerp(waar, g) - Vector2(0, sin(g * PI) * minf(46.0, ver * 0.34))).round(), 0.0, 1.0, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tot(func() -> bool: return not t.is_running(), s + 0.5)
	if is_instance_valid(haak) and _vlucht == t:
		haak.position = waar
		haak.vast(false)
		haak.zet_schaduw(true)

# ------------------------------------------------------------------ praten

func zeg(ids: Variant) -> void:
	for id: String in (ids if ids is Array else [ids]):
		if gestopt: return
		await _zeg_een(id)

func _dieren_van(wie: String) -> Array:
	if not op_plek(): return []
	if wie == "haak": return [haak] if haak != null else []
	var uit := []
	for t: Toneel in [echt, versie]: if t.dier(wie) != null and (t == echt or doek.aan): uit.append(t.dier(wie))
	return uit

func _zeg_een(id: String) -> void:
	if _haast: return                                        # een vondst die nog praatte terwijl het verhaal al verder gaat
	_beurt += 1
	var b := _beurt
	var z := Zinnen.van(id)
	var wie := str(z["wie"])
	_spreekt = id
	_sneller = false
	zaak.praat.zeg(wie, str(z.get("gevoel", "neutraal")), str(z["tekst"]))
	if str(z.get("kijk", "")) != "": wijs(str(z["kijk"]), wie)
	var praters := _dieren_van(wie)
	var was := praters.map(func(d: Node2D) -> String: return d.houding)
	for d: Node2D in praters:
		if d.houding.begins_with("hangt"): d.houding = "hangt_praat"
		elif d.houding != "" and (d.heeft(d.houding + "_praat") or d.heeft(d.houding + "_praatA")): d.houding += "_praat"      # breien, liggen of een blad omhoog houden gaat gewoon door
		elif not d.houding in ["zit", "slaapt", "knipper"]: d.houding = "haakjes_praat" if wie == "haak" and d.kant() in [0, 3] else "praat"
	var lang := BASIS_S + PER_LETTER * str(z["tekst"]).length()
	if Geluid.stem("nl/" + id) and not Hoofd.vlug: lang = Geluid.stem_duur() + 0.2
	zaak.praat.hoofd.praat = true
	var mond := lang * 0.62
	await tot(func() -> bool: return _sneller or b != _beurt, minf(0.12, lang) if Hoofd.vlug else mond)
	if is_instance_valid(zaak) and b == _beurt: zaak.praat.hoofd.praat = false
	for i in praters.size(): if is_instance_valid(praters[i]) and (praters[i].houding == "praat" or praters[i].houding.ends_with("_praat")): praters[i].houding = was[i]
	if gestopt or b != _beurt: return
	zaak.praat.klaar = true
	if not Hoofd.vlug: await tot(func() -> bool: return _sneller or b != _beurt, lang - mond)
	if gestopt or b != _beurt: return
	zaak.praat.klaar = false
	await pauze(ADEM_S)
	if b == _beurt: _spreekt = ""

## Hier gaat het over: een ring eromheen, en Haak kijkt erheen.
func wijs(wat: String, wie := "") -> void:
	if not op_plek() or wat == wie or Hoofd.rust: return
	var r := vlak_van(wat)
	if r.size.x < 2.0: return
	var k := KijkRing.new()
	k.position = r.get_center()
	k.straal = clampf(maxf(r.size.x, r.size.y) * 0.6, 18.0, 46.0)
	doek.voor.add_child(k)
	if haak != null: haak.kijk_naar(r.get_center())

# ------------------------------------------------------------------ tikken

var _alvast: Array = []
var _voor := ""
## Hierop mag het kind al tikken terwijl er nog gepraat wordt: dan houdt dat op, en gaat het verhaal meteen verder.
func alvast(ids: Array) -> void:
	_alvast = ids
	_voor = ""

var _haast := false
## Het verhaal gaat verder, en iets kleins was nog bezig: dat houdt nu op, anders praten ze door elkaar.
func _vondst_uit() -> void:
	if not _vondst_bezig: return
	_haast = true
	_beurt += 1
	await tot(func() -> bool: return not _vondst_bezig, 3.0)
	_haast = false

## Hierop wachtte het verhaal: wie nog een hint zegt houdt meteen op, en het gaat door.
var gat_stil := false                   ## het kind heeft het lopende gat te pakken: het blijft staan
func _raak(id: String) -> void:
	_getikt = id
	gat_stil = versie.gaten.has(id)
	_beurt += 1
	_spreekt = ""

func _op_tik(p: Vector2, in_versie_: bool) -> void:
	if gestopt: return
	var t := versie if in_versie_ else echt
	if _wacht["soort"] == "tik":
		for id: String in str(_wacht["wat"]).split("|"):
			var g := versie if doek.aan else t                 # een gat dat loopt is lastig te raken: in de buurt is goed, en dan staat het meteen stil
			var loopt: bool = g.gaten.has(id) and not g.gaten[id]["uit"] and g.vlak_van(id).get_center().x < doek.scheur + 12.0 and g.vlak_van(id).grow(46.0).has_point(p)
			if loopt or vakken.has(id) and (vakken[id] as Rect2).grow(6.0).has_point(p) or id == "haak" and haak != null and haak.vlak().has_point(p):
				_raak(id)
				return
		var raak := t.wie_op(p, Array(str(_wacht["wat"]).split("|")))
		if raak != "":
			_raak(raak.get_slice(":", 1))
			return
	if _wacht["soort"] in ["pas", "leg"] and zaak.bakje.gekozen != "":      # tik op het knipsel, tik op het dier: dat mag ook, zonder slepen
		_op_knipsel(zaak.bakje.gekozen, doek.op_scherm(p))
		zaak.bakje.gekozen = ""
		return
	if _wacht["soort"] == "sleep" and _sleep_gekozen and vlak_van(str(_wacht["op"])).grow(12.0).has_point(p):
		_sleep_klaar = true
		return
	if not _alvast.is_empty() and _wacht["soort"] == "":
		var al := t.wie_op(p, _alvast).get_slice(":", 1)
		if al != "":
			_voor = al
			_haast = true
			_beurt += 1
			return
	if _spreekt != "":                                       # er praat iemand: een tik op de plek gaat dan sneller
		_sneller = true
		return
	if stroken != null and is_instance_valid(stroken):
		stroken.tik_ernaast()
		return
	if _wacht["soort"] == "zoek" and _plek.is_empty():
		var wie := t.wie_op(p)
		var vak_ := ""
		for q: String in vakken: if (vakken[q] as Rect2).has_point(p): vak_ = q
		var bij: Array = _wacht.get("bij", [])
		if in_versie_ and _wacht.get("echt", false) and wie != "" and not wie.begins_with("gat:"):
			_beurt += 1
			_spreekt = ""
			_plek = {"id": "?versie", "p": p}
			return
		if wie.get_slice(":", 1) in bij or vak_ in bij or in_versie_ and wie != "" and not _wacht.get("echt", false):
			var r := t.vlak_van(wie.get_slice(":", 1)) if wie != "" else Rect2(p, Vector2.ZERO)
			_beurt += 1
			_spreekt = ""
			_plek = {"id": wie.get_slice(":", 1) if wie != "" else vak_, "p": Vector2(r.get_center().x, clampf(p.y, r.position.y + 12.0, maxf(r.position.y + 12.0, r.end.y - 12.0))) if r.size.x < 70.0 else p}
			return
		haak_naar(Vector2(clampf(p.x, 24.0, 246.0), clampf(p.y + 20.0, 60.0, 340.0)))
	await _klein(p, t)

## Iets kleins: een vondst van dit hoofdstukje, een grapje van de plek, of anders een wolkje stof.
func _klein(p: Vector2, t: Toneel) -> void:
	if _vondst_bezig: return
	_mis += 1
	await _klein_zelf(p, t)
	_afgeleid = true

func _klein_zelf(p: Vector2, t: Toneel) -> void:
	var id := t.wie_op(p).get_slice(":", 1)
	for q: String in vondsten:
		if q == id or vakken.has(q) and (vakken[q] as Rect2).has_point(p):
			_vondst_bezig = true
			await vondsten[q].call()
			_vondst_bezig = false
			return
	if haak != null and haak.vlak().grow(-4.0).has_point(p):
		doe("haak", "haakjes", 1100)
		_vraag = true                                          # Haak weet het wel
		return
	if t.dier(id) != null:
		t.dier(id).doe(["kijk", "wuif", "blij"][randi() % 3], 900)
		hoor("plop", -8.0)
		return
	if t.grapje(id, p): return
	t.deel.strooi("stof", p, 4, 6.0)

# ------------------------------------------------------------------ helpen: niemand zit vast

var _vraag := false                     ## het kind tikte op het praatvak of op Haak: zeg het nog eens
var _afgeleid := false                  ## er gebeurde net iets anders: dan is de hint weg, en moet hij gauw terugkomen
var _mis := 0                           ## zo vaak tikte het ergens anders op
var _hand: Handje

## Wacht tot `klaar_` waar is. Is het praatvak leeg, dan komt de eerste hint bijna meteen; daarna komen ze steeds opnieuw, en na de tweede doet een hand het voor (`voor`).
## `toon` = zet eerst in beeld waar de hint over gaat (bij de tweede hint, of als het kind al ergens anders tikte).
func _hints(klaar_: Callable, hints: Array, voor := Callable(), toon := Callable()) -> bool:
	var nr := 0
	var zei := false                                          # er staat een hulpzin in het praatvak
	_vraag = false
	_afgeleid = false
	_mis = 0
	var wacht := 2.6 if zaak.praat.leeg() else HINT_S - 2.0
	while not gestopt and not klaar_.call():
		await tot(func() -> bool: return klaar_.call() or _vraag or _afgeleid, wacht)
		if gestopt: return false
		if klaar_.call(): break
		if _afgeleid and not _vraag:
			_afgeleid = false
			wacht = 4.0 if _mis < 3 else 1.5
			continue
		if _vraag and _spreekt == "" and not _vondst_bezig: zaak.praat.stil()      # het kind tikte de oude zin weg
		_vraag = false
		if _vondst_bezig:
			wacht = 2.0
			continue
		if toon.is_valid() and (nr >= 1 or _mis >= 1): await toon.call()
		if not hints.is_empty():
			var h: Variant = hints[nr % hints.size()]
			if h is Callable: await h.call()
			else:
				zei = true
				await zeg(h)
		nr += 1
		if gestopt: return false
		if klaar_.call(): break
		if voor.is_valid() and (nr >= 2 or _mis >= 2 or hints.size() < 2): await voor.call()
		wacht = 8.0
	_hand_weg()
	if zei and not gestopt: zaak.praat.stil()                # het kind deed het: de hulpzin gaat weg (bij de schuur stond de zin over de sleutel er nog toen de hand al op het slot tikte)
	return not gestopt

func _hand_weg() -> void:
	if _hand != null and is_instance_valid(_hand): _hand.queue_free()
	_hand = null

## Een hand tikt op het eerste van deze dat er is; het ding zelf wiebelt, en ligt het onder het vel (of juist niet), dan schuift het vel opzij.
func _doe_voor(ids: Array) -> void:
	if not op_plek() or Hoofd.rust: return
	for id: String in ids:
		if vlak_van(id).size.x < 2.0: continue
		await _laat_zien(id)
		if not op_plek(): return
		_hand_weg()
		_hand = Handje.bij(func() -> Vector2:
			var r := vlak_van(id)
			return r.get_center() if r.size.x > 1.0 else Vector2.INF)
		doek.voor.add_child(_hand)
		_wiebel(id)
		return

func _laat_zien(id: String) -> void:
	if not doek.aan or id == "haak": return
	var v := versie.vlak_van(id).size.x > 1.0
	var e := echt.vlak_van(id).size.x > 1.0
	if v == e: return
	var x := vlak_van(id).get_center().x
	if v and x > doek.scheur - 16.0: await doek.naar(Doek.DICHT, 0.7)
	elif e and x < doek.scheur + 16.0: await doek.naar(Doek.WEG, 0.7)

func _wiebel(id: String) -> void:
	for t: Toneel in [echt, versie]:
		if t.dier(id) != null: t.dier(id).doe("wuif", 1000)
		elif t.dingen.has(id):
			for i in 12:
				if not op_plek() or not t.dingen.has(id): return
				t.schuif(id, Vector2(sin(i * 1.9) * 2.0, 0))
				await pauze(0.045)
			if op_plek(): t.schuif(id, Vector2.ZERO)

## Wacht op een tik op een van deze. Blijft het stil, dan komen de hints (een id uit zinnen.json, of een Callable die iets laat zien), steeds opnieuw; daarna doet een hand het voor bij het eerste uit de rij. Geeft waarop getikt is.
func tik(wat: Variant, hints: Array = []) -> String:
	if gestopt: return ""
	var rij: Array = wat if wat is Array else [wat]
	var al := _voor
	alvast([])
	_haast = false
	if al in rij:                                             # het kind was ons voor
		hoor("kies")
		return al
	_wacht = {"soort": "tik", "wat": "|".join(PackedStringArray(rij))}
	_getikt = ""
	gat_stil = false
	await _hints(func() -> bool: return _getikt != "", hints, func() -> void: await _doe_voor(rij), func() -> void:
		for id: String in rij: if vlak_van(id).size.x > 1.0:
			await _laat_zien(id)
			return)
	if gestopt: return ""
	_wacht = {"soort": "", "wat": ""}
	hoor("kies")
	var wie := _getikt
	await _vondst_uit()
	_beurt += 1                                              # wie nog praatte houdt op: er gebeurt iets nieuws
	_spreekt = ""
	return wie

# ------------------------------------------------------------------ lezen

static var _vellen := {}
static func vel_van(id: String) -> Dictionary:
	if id == "eigen": return {"soort": "getypt", "naam": "Wat jij typte", "knop": "In het dossier", "regels": [str(Staat.gegevens["eigen"])]}      # op de machine, in zaak 2
	if not _vellen.has(id): _vellen[id] = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/vellen/%s.json" % id))
	return _vellen[id]

## De verklaring zoals hij als stroken terugkomt. Is hij lang, dan staat er in het vel "stroken": [4, 5, 6, 7]: alleen deze zinnen gaan over de plek waar het wringt. De rest staat in het dossier.
static func stroken_van(id: String) -> Dictionary:
	var g := vel_van(id)
	if not g.has("stroken"): return g
	return g.merged({"zinnen": g["stroken"].map(func(n: float) -> Dictionary: return g["zinnen"][int(n) - 1]), "nummers": g["stroken"]}, true)

func _toon_vel(id: String, hoe: String) -> void:
	var v := Vel.maak(vel_van(id))
	zaak.boven.add_child(v)
	_wacht = {"soort": "vel", "wat": id}
	var af := [false]
	v.gelezen.connect(func() -> void: af[0] = true)
	await tot(func() -> bool: return af[0])
	_wacht = {"soort": "", "wat": ""}
	if gestopt or not is_instance_valid(v): return
	gelezen.append(id)
	Staat.pak("vel/" + id)
	await v.weg(hoe)

func lees_vel(id: String) -> void:
	if not op_plek(): return
	await _toon_vel(id, "map")
	if op_plek(): hoor("tas_in")

## Het kind leest een verklaring, en dan schuift die over de plek heen: dit is hoe het was, als het waar is.
func in_versie(id: String, klaarzet := Callable()) -> void:
	_maak_versie(id, klaarzet)
	await _toon_vel(id, "links")
	if not op_plek(): return
	await doek.leg_vel()

## Het vel is al gelezen: nu schuift het over deze plek heen.
func leg_versie(id: String, klaarzet := Callable()) -> void:
	_maak_versie(id, klaarzet)
	if op_plek(): await doek.leg_vel()

func _maak_versie(id: String, klaarzet: Callable) -> void:
	if not op_plek(): return
	var g := vel_van(id)
	versie.zet(str(g.get("versie", {}).get("plek", Staat.plek)), bool(g.get("versie", {}).get("avond", false)))      # een verhaal speelt soms ergens anders dan waar je staat
	Versie.zet(versie, g.get("versie", {}))
	if klaarzet.is_valid(): klaarzet.call()

## Wacht tot het kind het vel zelf een keer heen en weer schoof.
func veeg(hints: Array = []) -> void:
	if not op_plek(): return
	_wacht = {"soort": "veeg", "wat": ""}
	var laagst := [doek.scheur]
	var terug := func() -> bool:
		laagst[0] = minf(laagst[0], doek.scheur)
		return laagst[0] < 90.0 and doek.scheur > laagst[0] + 70.0
	var nr := 0
	while not gestopt and not await tot(terug, HINT_S):
		if gestopt: return
		if laagst[0] < 90.0 and nr > 0: break                  # het kind ziet de echte plek al: dat is genoeg
		if nr < hints.size():
			if hints[nr] is Callable: await hints[nr].call()
			else: await zeg(hints[nr])
		nr += 1
	_wacht = {"soort": "", "wat": ""}

# ------------------------------------------------------------------ zeggen wat niet klopt

var stroken: Stroken
var _plek := {}                         ## waar het kind tikte: {"id", "p"}

## Het kind schuift het vel heen en weer, tikt op de plek waar het wringt, en kiest de zin die niet kan.
##   o: "raak" = f(): wat er gebeurt als het kind het echte ding aanraakt, en "versie" = de zin als het op het verhaal tikt in plaats van op het echte ding (zaak 2);  "zoom" = zo dichtbij
##      "bij" = op deze dingen komen de stroken; "hints" bij het rondkijken (daarna wijst een hand, en dan komen de stroken vanzelf); "stroken_hints" bij de stroken; "wenk" = [strooknummers]; "doel" = waar het wringt
func zoek(id: String, o := {}) -> void:
	if not op_plek(): return
	var g := stroken_van(id)
	var hints: Array = o.get("hints", [])
	var waar := Vector2.ZERO
	var geraakt := false
	while not gestopt:
		_plek = {}
		_wacht = {"soort": "zoek", "wat": id, "bij": o.get("bij", []), "doel": o.get("doel", ""), "echt": o.has("raak")}
		var doel := str(o.get("doel", ""))
		var hulp := [0]
		await _hints(func() -> bool: return not _plek.is_empty(), hints, func() -> void:
			hulp[0] += 1
			if hulp[0] < 3: await _doe_voor([doel])
			else: _plek = {"id": doel, "p": vlak_van(doel).get_center()})      # dan komen de stroken vanzelf
		if gestopt: return
		if o.has("raak"):
			var hier := _plek
			_wacht = {"soort": "", "wat": ""}
			_hand_weg()
			if hier["id"] == "?versie":
				await zeg(o["versie"])
				if op_plek() and doek.scheur > 30.0: await doek.naar(Doek.WEG, 0.6)      # lag het er nog overheen, dan schuift het nu vanzelf opzij
				continue
			if not geraakt: await o["raak"].call()
			geraakt = true
			if gestopt: return
			_plek = hier
		waar = _plek["p"]
		if await _met_stroken(id, g, o): break
	if gestopt: return
	_wacht = {"soort": "", "wat": ""}
	Staat.pak("strook/" + id)
	await doek.scheur_kapot(waar)
	_vul_bakje()

func _met_stroken(id: String, g: Dictionary, o: Dictionary) -> bool:
	var p: Vector2 = _plek["p"]
	hoor("kies")
	_hand_weg()
	await _vondst_uit()
	_beurt += 1
	_spreekt = ""
	p = o.get("kijk", {}).get(_plek["id"], p)
	_plek["p"] = p
	haak_naar(p + Vector2(-96.0 if p.x > 150.0 else 96.0, 6.0))      # uit de weg: hier moet je kunnen vergelijken
	var onder := clampf(zaak.size.y * 0.30, 180.0, 300.0) + Hoofd.randen[1]
	doek.kijk_op(p, float(o.get("zoom", 2.0)), (onder * 0.54) / doek.size.y, 0.45, onder / doek.size.y)
	await doek.naar(p.x, 0.5)                                 # de scheurlijn loopt dwars door de plek: links zijn versie, rechts hoe het is
	if gestopt: return false
	doek.wieg(p.x, 17.0)
	zaak.bakje.hide()
	await zaak.praat_weg()
	if not op_plek(): return false
	var s := Stroken.maak(g, onder)
	stroken = s
	zaak.boven.add_child(s)
	_wacht = {"soort": "stroken", "wat": id}
	var keus := [-1]
	var weg := [false]
	s.gekozen.connect(func(n: int) -> void: keus[0] = n)
	s.dicht.connect(func() -> void: weg[0] = true)
	var hints: Array = o.get("stroken_hints", [])
	var nr := 0
	var goed := false
	while not gestopt and not goed and not weg[0]:
		if not await tot(func() -> bool: return keus[0] >= 0 or weg[0], HINT_S + 4.0):
			if gestopt: return false
			if s.hand != null: continue                       # het kind leest
			if nr < hints.size():
				if hints[nr] is Array: s.wenk(hints[nr])
				else: await _even_zeggen(s, [hints[nr]])
			else:
				for i in g["zinnen"].size(): if g["zinnen"][i].get("klopt_niet", false): s.wenk([int(g["nummers"][i]) - 1 if g.has("nummers") else i])
			nr += 1
			continue
		if gestopt or weg[0]: break
		var z: Dictionary = g["zinnen"][keus[0]]
		keus[0] = -1
		gelezen.append("%s:%d" % [id, s.hand_nr + 1])
		if z.get("klopt_niet", false):
			goed = true
			await s.hand.scheur()
			break
		await s.hand.veert()
		s.leg_terug()
		if o.has("heel"):                                       # deze getuige liegt niet: welke zin het ook is, het papier blijft heel
			doek.bol()
			await _even_zeggen(s, o["heel"])
			weg[0] = true
		elif z.has("letterlijk"):
			doek.bol()
			await _even_zeggen(s, z["letterlijk"])
		else: await _even_zeggen(s, [z.get("haak", "haak_niet_deze")])
		if is_instance_valid(s): s.bezig = false
	stroken = null
	if op_plek(): doek.wieg()
	if gestopt: return false
	_wacht = {"soort": "zoek", "wat": id}
	if Oor.bezig(): Oor.stop()
	if is_instance_valid(s):
		if not Hoofd.rust:
			var t := create_tween()
			t.tween_property(s, "position:y", zaak.size.y - onder, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
			await t.finished
		s.queue_free()
	if not op_plek(): return false
	zaak.praat.stil()
	zaak.praat_terug()
	await doek.kijk_op()
	zaak.zet_bakje()
	if not goed: await doek.naar(Doek.DICHT, 0.4)
	return goed

## Iemand zegt iets terwijl de stroken er liggen: het praatvak komt er even overheen.
func _even_zeggen(s: Control, ids: Array) -> void:
	var was: bool = s.get("bezig") == true
	s.set("bezig", true)
	await zaak.praat_kom()
	await zeg(ids)
	if op_plek(): await zaak.praat_weg()
	Vinger.doof()                                             # wie de ballon wegtikte koos anders per ongeluk een strook
	if is_instance_valid(s): s.set("bezig", was)

## De stroken komen er, maar het hoeft niet te scheuren: een eerlijke getuige. `heel` = wat er dan gezegd wordt.
func probeer(id: String, waar: Vector2, heel: Array) -> void:
	if not op_plek(): return
	_plek = {"id": "", "p": waar}
	await _met_stroken(id, stroken_van(id), {"heel": heel})
	_plek = {}
	gat_stil = false
	_wacht = {"soort": "", "wat": ""}

## Een losse strook die het kind mag laten spelen: hardop lezen, of omhoog vegen. true = het deed het; false = het wilde niet, of het bleef lang stil.
func losse_strook(id: String, hints: Array = []) -> bool:
	if not op_plek(): return false
	zaak.bakje.hide()
	await zaak.praat_weg()
	if not op_plek(): return false
	var s := Stroken.maak(vel_van(id), maxf(zaak.size.y * 0.62, zaak.vlak.end.y - 90.0))
	stroken = s
	zaak.boven.add_child(s)
	_wacht = {"soort": "stroken", "wat": id}
	var keus := [-1]
	var weg := [false]
	s.gekozen.connect(func(n: int) -> void: keus[0] = n)
	s.dicht.connect(func() -> void: weg[0] = true)
	var nr := 0
	while not gestopt and keus[0] < 0 and not weg[0]:
		if not await tot(func() -> bool: return keus[0] >= 0 or weg[0], HINT_S + 4.0):
			if gestopt: return false
			if s.hand != null: continue
			if nr < hints.size(): await _even_zeggen(s, [hints[nr]])
			elif nr > hints.size(): break
			else: s.wenk([0])
			nr += 1
	if gestopt: return false
	stroken = null
	_wacht = {"soort": "", "wat": ""}
	if is_instance_valid(s):
		if keus[0] >= 0: hoor("klik")
		s.queue_free()
	zaak.praat.stil()
	zaak.praat_terug()
	zaak.zet_bakje()
	return keus[0] >= 0

## Waar het rijm stopt: het laatste woord valt van het blad, en het kind zegt of schrijft wat er hoort. `anders` = f(woord): het was iets anders.
var rijmblad: Rijm
func rijm(a: String, b: String, fout: String, goed: String, waar: Vector2, hints: Array, anders: Callable) -> void:
	if not op_plek(): return
	var onder := maxf(zaak.size.y - 330.0 - Hoofd.randen[3], zaak.size.y * 0.36)
	haak_naar(waar + Vector2(104.0, 20.0))
	doek.kijk_op(waar, 2.0, (onder * 0.55) / doek.size.y)
	zaak.bakje.hide()
	await zaak.praat_weg()
	if not op_plek(): return
	var q := Rijm.maak(a, b, fout, onder)
	rijmblad = q
	zaak.boven.add_child(q)
	var w := [""]
	q.geschreven.connect(func(t: String) -> void: w[0] = t)
	await pauze(0.7)
	if is_instance_valid(q): await q.val()
	_wacht = {"soort": "rijm", "wat": goed}
	var nr := 0
	while not gestopt:
		if not await tot(func() -> bool: return w[0] != "", HINT_S + 3.0):
			if gestopt: return
			if q.woord == "" and nr % 3 < hints.size(): await _even_zeggen(q, [hints[nr % 3]])
			if nr >= 1: q.wenk(goed)                              # de letters die je nodig hebt lichten een voor een op
			nr += 1
			continue
		if gestopt: return
		var t: String = w[0]
		w[0] = ""
		gelezen.append("rijm:" + t)
		if t == goed: break
		await anders.call(t, q)
		if is_instance_valid(q): q.leeg()
	_wacht = {"soort": "", "wat": ""}
	if is_instance_valid(q):
		hoor("belletje")
		await q.goed()
		q.queue_free()
	rijmblad = null
	if not op_plek(): return
	zaak.praat.stil()
	zaak.praat_terug()
	await doek.kijk_op()

# ------------------------------------------------------------------ zo was het

var filmblad: Film
## Het kind legt stroken in een rij, en de film speelt wat er ligt. `f` = verhaal/film.gd. Klaar als de rij loopt zonder sprong; er is geen andere volgorde die loopt.
func film(f: RefCounted, hints: Array, springt: String) -> void:
	if not op_plek(): return
	zaak.bakje.hide()
	await zaak.praat_weg()
	if not op_plek(): return
	var b := Film.maak(f.STROKEN, clampf(roundf(zaak.size.y * 0.41), 250.0, 400.0))
	filmblad = b
	if haak != null: haak.hide()
	var s := minf(b.onder / 332.0, zaak.size.x / 270.0)        # het beeld wordt kleiner (een randje lucht valt eraf): eronder moeten de rij en de stroken passen
	doek.vast = true
	doek.leg(Rect2(0, 0, zaak.size.x, b.onder), s, 360.0)
	b.zijkant = (zaak.size.x - 270.0 * s) * 0.5
	zaak.boven.add_child(b)
	zaak.knoppen_boven(true)                                  # het kruisje en het mapje blijven te zien
	doek.aan = true
	doek.scheur = Doek.DICHT
	f._plek("praatplein")
	var nieuw := [""]
	var alles := [false]
	b.gelegd.connect(func(id: String) -> void: nieuw[0] = id)
	b.speel.connect(func() -> void: alles[0] = true)
	_wacht = {"soort": "film", "wat": ""}
	var nr := 0
	var mis := 0
	while not gestopt:
		if not await tot(func() -> bool: return nieuw[0] != "" or alles[0], 6.0 if nr == 0 and b.rij.is_empty() else HINT_S):
			if gestopt: return
			if nr % 3 < hints.size(): await _even_zeggen(b, [hints[nr % 3]])
			for id: String in f.GOED: if not id in b.rij:
				b.wenk(id)
				break
			nr += 1
			continue
		if gestopt: return
		b.bezig = true
		if nieuw[0] != "":                                   # deze ene speelt meteen
			b.toon_bezig(b.rij.size() - 1)
			var id: String = nieuw[0]
			nieuw[0] = ""
			await f.speel(id, func() -> bool: return true)
			if gestopt: return
			b.toon_bezig(-1)
			if b.rij.size() < Film.AANTAL:
				b.bezig = false
				continue
		alles[0] = false
		gelezen.append("film:" + ">".join(PackedStringArray(b.rij)))
		var sprong := -1
		for i in b.rij.size():                               # en dan alles achter elkaar: precies wat er ligt
			if i > 0 and f.NAAR.get(b.rij[i - 1], "") != f.VAN.get(b.rij[i], "?") and sprong < 0: sprong = i
			if i > 0 and f.NAAR.get(b.rij[i - 1], "") != f.VAN.get(b.rij[i], "?"): b.springt(i)
			b.toon_bezig(i)
			await f.speel(b.rij[i], func() -> bool: return true)
			if gestopt: return
		b.toon_bezig(-1)
		if b.rij == f.GOED:
			b.goud()
			hoor("gelukt")
			await pauze(1.4)
			break
		b.bezig = false
		if sprong < 0 and f.VAN.get(b.rij[0], "") != "buiten": sprong = 0
		if sprong >= 0:
			b.springt(sprong)
			mis += 1
			if mis <= 2 or mis % 2 == 0: await _even_zeggen(b, [springt])
	_wacht = {"soort": "", "wat": ""}
	filmblad = null
	if not op_plek(): return
	if is_instance_valid(b): b.queue_free()
	zaak.knoppen_boven(false)
	if haak != null: haak.show()
	doek.vast = false
	doek.scheur = Doek.WEG
	doek.aan = false
	zaak.praat.stil()
	zaak._leg()
	zaak.praat_terug()
	zaak.zet_bakje()

# ------------------------------------------------------------------ het witte gat: uitknippen en passen

var _knipsel := {}                      ## waar het net losgelaten is: {"id", "p"}

func _vul_bakje() -> void:
	if not op_plek(): return
	if nummer > 10:                                           # zaak 3: de witte stukken straat
		zaak.bakje.bovenaan = true
		for d: String in Staat.gegevens["tas"]: if d.begins_with("baan/") and nummer < 13 and not Staat.heeft("baan_ligt"): zaak.bakje.erbij(d.get_file(), Toneel.knipsel(Platen.plaat("klopt_tram", "baan")))
		zaak.zet_bakje()
		return
	if nummer > 5:                                            # zaak 2: wat het kind uit de versies knipte
		zaak.bakje.bovenaan = true
		for d: String in Staat.gegevens["tas"]: if d.begins_with("knip/") and not Staat.heeft("zeil/" + d.get_file()) and (nummer < 8 or d == "knip/lijn") and nummer < 10:
			zaak.bakje.erbij(d.get_file(), Toneel.knipsel(Platen.plaat("klopt_ding", deel_plaat(d.get_file())), d.get_file() != "lijn"))
		zaak.zet_bakje()
		return
	for d: String in Staat.gegevens["tas"]: if d.begins_with("strook/"): zaak.bakje.erbij("stroken")
	if Staat.heeft("knipsel/lang"): zaak.bakje.erbij("lang", Toneel.knipsel(Platen.dier("reiger", "sluipM", 0, "kettingsok")))      # het lange, smalle knipsel van de trap
	zaak.zet_bakje()

static func deel_plaat(id: String) -> String: return "snoer" if id == "lijn" else "i_" + id

## Wacht tot het kind op het gat tikt; een schaar knipt langs de rand, en het stuk valt in het bakje.
func knip(gat: String, hints: Array = []) -> void:
	if not op_plek(): return
	if doek.scheur < 200.0: await doek.naar(Doek.DICHT, 0.5)
	_wacht = {"soort": "tik", "wat": gat}
	await tik(gat, hints)
	if gestopt or not versie.gaten.has(gat): return
	await schaar(gat, Toneel.knipsel(versie.plaat_van_gat(gat)))

## De schaar langs de rand van dit gat, en het stuk (`k`) in het bakje.
func schaar(gat: String, k: Platen.Plaat) -> void:
	if not op_plek() or not versie.gaten.has(gat): return
	var q := versie.plaat_van_gat(gat)
	var s: Sprite2D = versie.gaten[gat]["s"]
	var vlak := Rect2(s.position + s.offset, q.maat())
	var knip_s := 1.6 if nummer < 6 else 1.0                  # in zaak 2 knipt het kind veel vaker
	var mes := Sprite2D.new()
	mes.texture = Platen.plaat("klopt", "schaar").tex
	doek.voor.add_child(mes)
	var rand := _omtrek(s, vlak)
	if not Hoofd.rust:
		for i in int(knip_s * 5.6): get_tree().create_timer(i * 0.17).timeout.connect(func() -> void: hoor("knip", -4.0))
		var t := create_tween()
		t.tween_method(func(g: float) -> void:
			if not is_instance_valid(mes): return
			var i := mini(int(g * rand.size()), rand.size() - 1)
			mes.position = rand[i]
			mes.rotation = (rand[(i + 6) % rand.size()] - rand[i]).angle()
			mes.scale = Vector2(1, 1.0 - 0.35 * absf(sin(g * 40.0))), 0.0, 1.0, knip_s)
		await t.finished
	mes.queue_free()
	if not op_plek(): return
	if _ruim_op != null and is_instance_valid(_ruim_op): _ruim_op.queue_free()
	_ruim_op = null
	if onderblad == null: zaak.praat.stil()
	versie.knip_uit(gat)                                      # nu is het een echt gat: je ziet erdoorheen hoe het is
	var los := Sprite2D.new()
	los.texture = k.tex
	los.position = vlak.get_center()
	doek.voor.add_child(los)
	hoor("vel_valt", -4.0)
	zaak.bakje.erbij(gat, k)
	zaak.zet_bakje()
	var naar := doek.naar_kunst(zaak.bakje.vlak_van(gat).get_center() - doek.global_position)
	zaak.bakje.terug = {"plaat": k, "van": Vector2(-999, -999), "t": -3.0, "id": gat}      # het ligt er pas in als het er is
	if not Hoofd.rust:
		var t := create_tween()
		t.tween_property(los, "position:y", los.position.y - 12.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_interval(0.25)
		t.set_parallel()
		t.chain().tween_property(los, "position", naar, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		t.tween_property(los, "scale", Vector2(0.45, 0.45), 0.6)
		t.tween_property(los, "rotation", 0.5, 0.3)
		t.chain().tween_property(los, "rotation", 0.0, 0.1)
		await t.finished
	los.queue_free()
	if op_plek(): zaak.bakje.terug = {}
	hoor("tas_in")

# ------------------------------------------------------------------ zaak 2: uitknippen wat er op het blad staat

var onderblad: Onderblad
## Onder de tekening ligt het getypte blad. Wat erop staat (`goed` = {ding: zin}) knipt het kind uit de versie, en het valt in het bakje; wat de getuige erbij bedacht (`bedacht` = {ding: zin})
## verkreukelt tot een propje. `romp` = {ding: zin}: daar zegt Haak alleen iets over. Klaar als alles wat erop staat is uitgeknipt.
func knip_delen(vel: String, goed: Dictionary, bedacht: Dictionary, romp: Dictionary, hints: Array) -> void:
	if not op_plek(): return
	if doek.scheur < 200.0: await doek.naar(Doek.DICHT, 0.5)
	onderblad = Onderblad.maak(vel_van(vel))
	zaak.leg_onder(onderblad)
	zaak.praat.stil()
	while not gestopt:
		var over := goed.keys().filter(func(id: String) -> bool: return versie.heeft(id))
		if over.is_empty(): break
		var id := await tik(over + (bedacht.keys() + romp.keys()).filter(func(d: String) -> bool: return versie.heeft(d)), hints)
		if gestopt: return
		_wacht = {"soort": "", "wat": ""}
		if goed.has(id):
			await _knip_ding(id)
			if str(goed[id]) != "": await zeg(goed[id])
		elif bedacht.has(id):
			await verkreukel(id)
			await zeg(bedacht[id])
		else: await zeg(romp[id])
	if is_instance_valid(onderblad): onderblad.weg()
	onderblad = null

## Een onderdeel uit de versie: nu zit er een gat in het papier, in de vorm van dat onderdeel.
func _knip_ding(id: String) -> void:
	var d: Dictionary = versie.dingen[id]
	var q := Platen.plaat(str(d["vel"]), str(d["naam"]))
	var wat := str(d["naam"]).trim_prefix("i_")
	var k := Toneel.knipsel(q, true)
	versie.zet_gat(wat, {"vel": d["vel"], "plaat": d["naam"], "px": [d["px"].x, d["px"].y], "laag": d["s"].z_index})
	_ruim_op = d["s"]                                         # de tekening blijft te zien tot er omheen geknipt is
	_ruim_op.z_index += 1
	versie.dingen.erase(id)
	await schaar(wat, k)
	Staat.pak("knip/" + wat)

var _ruim_op: Sprite2D
## Bedacht: het papier verkreukelt tot een propje, en rolt weg.
func verkreukel(id: String) -> void:
	if not op_plek() or not versie.dingen.has(id): return
	var d: Dictionary = versie.dingen[id]
	var s: Sprite2D = d["s"]
	var q := Sprite2D.new()                                   # om zijn eigen midden, en niet om zijn voet
	q.texture = s.texture
	q.position = s.position + s.offset + s.texture.get_size() * 0.5
	q.z_index = 3900
	versie.add_child(q)
	versie.weg_ding(id)
	hoor("ritsel")
	if not Hoofd.rust:
		for i in 4:
			q.scale = Vector2(1, 1) * [0.82, 0.6, 0.4, 0.24][i]
			q.rotation = [0.16, -0.22, 0.3, -0.1][i]
			if i == 2: hoor("papier", -4.0)
			await pauze(0.09)
			if not op_plek(): return
	q.texture = Platen.plaat("klopt_ding", "prop").tex
	q.scale = Vector2(1.6, 1.6)
	var van := q.position
	var grond := maxf(van.y + 20.0, 292.0)
	var kant := -1.0 if van.x < 135.0 else 1.0
	if not Hoofd.rust:
		var t := create_tween()
		t.tween_method(func(g: float) -> void:
			if not is_instance_valid(q): return
			var b := absf(cos(g * PI * 1.5)) * (1.0 - g)        # twee keer stuiteren
			q.position = Vector2(van.x + kant * 74.0 * g, grond - (grond - van.y) * b).round()
			q.rotation = kant * snappedf(g * 9.0, PI * 0.25), 0.0, 1.0, 0.75)
		t.tween_property(q, "modulate:a", 0.0, 0.25)
		get_tree().create_timer(0.25).timeout.connect(func() -> void: hoor("plop", -6.0))
		await t.finished
	if is_instance_valid(q): q.queue_free()

## Het dunne witte lijntje, in elke versie: wie het ziet knipt het uit.
func knip_lijn() -> void:
	if Staat.heeft("knip/lijn"):
		zaak.bakje.wiebel = 0.8
		hoor("schuif", -8.0)
		await pauze(0.5)
		return
	await schaar("lijn", Toneel.knipsel(versie.plaat_van_gat("lijn")))
	Staat.pak("knip/lijn")

## Wacht tot het kind deze knipsels uit het bakje op `op` heeft gelegd (een ding of een vak). Na elk knipsel: `f.call(id, p)`. De volgorde kiest het zelf.
func leg(ids: Array, op: String, hints: Array, f: Callable) -> void:
	var over := ids.duplicate()
	while op_plek() and not over.is_empty():
		_wacht = {"soort": "leg", "wat": "|".join(PackedStringArray(over)), "op": op}
		zaak.bakje.voordoen_wat = str(over[0])
		zaak.bakje.voordoen = func() -> Vector2: return doek.op_scherm(vlak_van(op).get_center()) if op_plek() else Vector2.INF
		_knipsel = {}
		await _hints(func() -> bool: return not _knipsel.is_empty(), hints)
		if gestopt: return
		var q := _knipsel
		_knipsel = {}
		if not q["id"] in over or not vlak_van(op).grow(26.0).has_point(q["p"]): continue
		_beurt += 1
		_spreekt = ""
		_wacht = {"soort": "", "wat": ""}
		zaak.bakje.voordoen = Callable()
		zaak.bakje.terug = {}
		over.erase(q["id"])
		zaak.bakje.weg(q["id"])
		zaak.zet_bakje()
		await f.call(q["id"], q["p"])
	if op_plek(): zaak.bakje.voordoen = Callable()
	_wacht = {"soort": "", "wat": ""}

## Het kind sleept een ding op de plek naar een ander ding of een vak (de stekker naar het stopcontact). Aantikken en dan de plek aantikken mag ook. `los` = f(v) tijdens het slepen: zo ver is het van zijn plek.
var _sleep_klaar := false
var _sleep_gekozen := false
func sleep_ding(id: String, op: String, hints: Array, los := Callable()) -> void:
	if not op_plek(): return
	_wacht = {"soort": "sleep", "wat": id, "op": op}
	_sleep_klaar = false
	_sleep_gekozen = false
	var beet := [Vector2.INF, Vector2.ZERO]
	var zet_ := func(v: Vector2) -> void:
		echt.schuif(id, v)
		if los.is_valid(): los.call(v)
	doek.pak = func(p: Vector2, fase: String) -> bool:
		if fase == "neer":
			if not echt.vlak_van(id).grow(14.0).has_point(p): return false
			beet[0] = p
			_hand_weg()
			hoor("blad")
			return true
		if beet[0] == Vector2.INF: return true
		beet[1] = p - beet[0]
		if fase == "sleep": zet_.call(beet[1])
		else:
			if (beet[1] as Vector2).length() < 3.0: _sleep_gekozen = true      # aangetikt
			elif echt.vlak_van(id).get_center().distance_to(vlak_van(op).get_center()) < 14.0: _sleep_klaar = true
			else:
				hoor("plof", -10.0)
				if Hoofd.rust: zet_.call(Vector2.ZERO)
				else: create_tween().tween_method(func(g: float) -> void: zet_.call((beet[1] as Vector2) * (1.0 - g)), 0.0, 1.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			beet[0] = Vector2.INF
		return true
	await _hints(func() -> bool: return _sleep_klaar, hints, func() -> void:
		if not op_plek() or Hoofd.rust: return
		_hand_weg()
		var t0 := Time.get_ticks_msec()
		_hand = Handje.bij(func() -> Vector2: return vlak_van(id).get_center().lerp(vlak_van(op).get_center(), smoothstep(0.2, 0.7, fmod((Time.get_ticks_msec() - t0) / 1900.0, 1.0))))
		doek.voor.add_child(_hand))
	if op_plek(): doek.pak = Callable()
	_wacht = {"soort": "", "wat": ""}

var typen: Typen
## Het kind typt zelf op de machine. Geeft wat het schreef ("" = niets).
func typ() -> String:
	if not op_plek(): return ""
	var boven := clampf(zaak.size.y * 0.27, 150.0, 300.0) + Hoofd.randen[1]
	doek.kijk_op(Vector2(104, 234), 1.9, boven * 0.5 / doek.size.y, 0.5, boven / doek.size.y)
	zaak.bakje.hide()
	await zaak.praat_weg()
	if not op_plek(): return ""
	var t := Typen.maak(boven)
	typen = t
	zaak.boven.add_child(t)
	var uit := [""]
	var af := [false]
	var haak_ := [0]
	t.klaar.connect(func(s: String) -> void:
		uit[0] = s
		af[0] = true)
	t.haakt.connect(func() -> void: haak_[0] += 1)
	_wacht = {"soort": "typ", "wat": ""}
	while not gestopt and not af[0]:
		await tot(func() -> bool: return af[0] or haak_[0] > 0)
		if haak_[0] > 0 and not af[0]:
			haak_[0] = 0
			await _even_zeggen(t, ["meeuw_dat_stond_bij_ons"])
			t._vast.clear()
	_wacht = {"soort": "", "wat": ""}
	typen = null
	if is_instance_valid(t): t.queue_free()
	if not op_plek(): return ""
	zaak.praat.stil()
	zaak.praat_terug()
	return uit[0]

var bladen: Bladen
## Het kind legt de bladen van de machine op volgorde en draait aan de slinger, tot elk stuk heel is. `waar` = hier kijken we intussen naar. `na` = f(beurt, heel, beter) na elke keer draaien.
## De hints komen om de beurt, als het stil blijft of als het drie keer niet beter wordt.
func leg_bladen(rij: Array, waar: Vector2, na: Callable, hints: Array) -> void:
	if not op_plek(): return
	zaak.bakje.hide()
	var boven := clampf(zaak.size.y * 0.235, 136.0, 280.0) + Hoofd.randen[1]
	doek.kijk_op(waar, 2.0, boven * 0.56 / doek.size.y, 0.5, boven / doek.size.y)
	await zaak.praat_weg()
	if not op_plek(): return
	var b := Bladen.maak(rij, boven)
	bladen = b
	zaak.boven.add_child(b)
	var heel := [-1]
	var wil := [""]
	var viel := [0]
	b.gedraaid.connect(func(n: int) -> void: heel[0] = n)
	b.wil_lezen.connect(func(id: String) -> void: wil[0] = id)
	b.viel.connect(func(n: int) -> void: viel[0] = n)
	await pauze(0.5)
	b.draai(true)                                             # het kind draaide al: dit is wat eruit komt
	var beurt := 0
	var beste := 0
	var zonder := 0
	var nr := 0
	while not gestopt:
		_wacht = {"soort": "bladen", "wat": ",".join(PackedStringArray(b.volgorde))}
		if not await tot(func() -> bool:
				_wacht["wat"] = ",".join(PackedStringArray(b.volgorde))
				return heel[0] >= 0 or wil[0] != "" or viel[0] > 0, HINT_S + 6.0 if b.ooit else 6.0):
			if gestopt: return
			if b.bezig or not b._druk.is_empty(): continue
			if b.verlegd: await b.wenk_slinger()                # het ligt anders, maar er is nog niet gedraaid
			elif not b.ooit:                                    # het kind weet nog niet dat je de bladen kunt verslepen
				await _even_zeggen(b, ["hint_sleep_ze"])
				b.doe_voor()
				await pauze(2.7)
			else: await _even_zeggen(b, [hints[nr % hints.size()]])
			nr += 1
			continue
		if gestopt: return
		if wil[0] != "":                                      # een tik op een blad: het hele blad om te lezen
			var v := Vel.maak(vel_van("blad_" + str(wil[0])).merged({"knop": "Leg terug"}, true))
			wil[0] = ""
			zaak.boven.add_child(v)
			_wacht = {"soort": "vel", "wat": "blad"}
			var uit := [false]
			v.gelezen.connect(func() -> void: uit[0] = true)
			await tot(func() -> bool: return uit[0])
			if is_instance_valid(v): await v.weg()
			continue
		if viel[0] > 0:
			if viel[0] >= 3: await _even_zeggen(b, ["u_i_t", "dat_zijn_letters"])
			viel[0] = 0
			continue
		beurt += 1
		gelezen.append("bladen:%d" % heel[0])
		if heel[0] == 5: break
		var beter: bool = heel[0] > beste
		beste = maxi(beste, heel[0])
		zonder = 0 if beter else zonder + 1
		await na.call(beurt, heel[0], beter and beurt > 1)
		heel[0] = -1
		if zonder >= 3:
			zonder = 0
			await _even_zeggen(b, [hints[nr % hints.size()]])
			nr += 1
	_wacht = {"soort": "", "wat": ""}
	if gestopt: return
	await b.bijna()
	bladen = null
	if is_instance_valid(b): b.queue_free()
	if not op_plek(): return
	zaak.praat.stil()
	zaak.praat_terug()
	zaak.zet_bakje()
	await doek.kijk_op()

## Iemand zegt iets terwijl de bladen er liggen.
func bij_de_bladen(ids: Array) -> void: if bladen != null and is_instance_valid(bladen): await _even_zeggen(bladen, ids)

var haakjes: Haakjes
## Het blad van Luiaard onder zijn versie: het kind klapt de haakjes dicht, en boven verspringt wat hij zag. `f.call(stap)` laat dat zien. Klaar als ze alle vier dicht zijn.
func klap_haakjes(f: Callable, hints: Array) -> void:
	if not op_plek(): return
	var boven := clampf(zaak.size.y * 0.44, 240.0, 460.0)
	zaak.bakje.hide()
	doek.kijk_op(Vector2(150, 214), 1.18, boven * 0.52 / doek.size.y, 0.5, boven / doek.size.y)
	await zaak.praat_weg()
	if not op_plek(): return
	var h := Haakjes.maak(boven)
	haakjes = h
	zaak.boven.add_child(h)
	var dicht := [0]
	h.dicht.connect(func(nr: int) -> void: dicht[0] = nr)
	var nr := 0
	while not gestopt:
		var over := h.open_()
		if over.is_empty() and dicht[0] == 0: break
		_wacht = {"soort": "haakjes", "wat": "|".join(PackedStringArray(over.map(func(n: int) -> String: return str(n))))}
		if not await tot(func() -> bool: return dicht[0] > 0, 6.0 if nr == 0 else HINT_S):
			if gestopt: return
			if nr % 2 == 0 and not hints.is_empty(): await _even_zeggen(h, [hints[(nr / 2) % hints.size()]])
			else: h.klepper()
			nr += 1
			continue
		if gestopt: return
		_wacht = {"soort": "", "wat": ""}
		var n: int = dicht[0]
		dicht[0] = 0
		gelezen.append("haakjes:%d" % n)
		h.bezig = true
		await f.call(n)
		if is_instance_valid(h): h.bezig = false
	_wacht = {"soort": "", "wat": ""}
	await pauze(0.8)
	haakjes = null
	if is_instance_valid(h): h.queue_free()
	if not op_plek(): return
	zaak.praat.stil()
	zaak.praat_terug()
	zaak.zet_bakje()
	await doek.kijk_op()

## Iemand zegt iets terwijl het blad met de haakjes er ligt.
func bij_de_haakjes(ids: Array) -> void: if haakjes != null and is_instance_valid(haakjes): await _even_zeggen(haakjes, ids)

var baanstuk: Baanstuk
## De witte stukken straat op volgorde, aan hun gescheurde randen.
func leg_baan(rij: Array, waar: Vector2, hints: Array) -> void:
	if not op_plek(): return
	var boven := clampf(zaak.size.y * 0.46, 240.0, 480.0)
	zaak.bakje.hide()
	doek.kijk_op(waar, 1.2, boven * 0.5 / doek.size.y, 0.5, boven / doek.size.y)
	await zaak.praat_weg()
	if not op_plek(): return
	var b := Baanstuk.maak(rij, boven)
	baanstuk = b
	zaak.boven.add_child(b)
	var af := [false]
	b.heel.connect(func() -> void: af[0] = true)
	var nr := 0
	while not gestopt and not af[0]:
		_wacht = {"soort": "baan", "wat": ""}
		if await tot(func() -> bool:
				_wacht["wat"] = ",".join(PackedStringArray(b.volgorde))
				return af[0], HINT_S): break
		if gestopt: return
		if b._pak == "" and not hints.is_empty() and nr % 2 == 0: await _even_zeggen(b, [hints[(nr / 2) % hints.size()]])
		elif b._pak == "": b.wenk()                               # om en om: de hint, en twee randen die passen lichten op (er kwam alleen steeds dezelfde zin)
		nr += 1
	_wacht = {"soort": "", "wat": ""}
	if gestopt: return
	await pauze(0.5)
	baanstuk = null
	if is_instance_valid(b): b.queue_free()
	if not op_plek(): return
	zaak.praat.stil()
	zaak.praat_terug()
	zaak.zet_bakje()
	await doek.kijk_op()

var mos: Mos
## Het kind veegt iets schoon waar tekst onder zit: mos op een stenen rand, of bast over een bord. `f.call(nr)` na elke regel die vrijkomt.
func veeg_schoon(regels: Array, soort: String, waar: Vector2, f: Callable, hints: Array) -> void:
	if not op_plek(): return
	var boven := clampf(zaak.size.y * 0.36, 200.0, 420.0)
	zaak.bakje.hide()
	doek.kijk_op(waar, 1.9, boven * 0.5 / doek.size.y, 0.5, boven / doek.size.y)
	await zaak.praat_weg()
	if not op_plek(): return
	var m := Mos.maak(regels, soort, boven)
	mos = m
	zaak.boven.add_child(m)
	var af := [false]
	var rij: Array[int] = []
	m.klaar.connect(func() -> void: af[0] = true)
	m.vrij.connect(func(n: int) -> void: rij.append(n))
	var nr := 0
	while not gestopt and not af[0]:
		_wacht = {"soort": "mos", "wat": "|".join(PackedStringArray(m.nog().map(func(n: int) -> String: return str(n))))}
		if await tot(func() -> bool: return af[0] or not rij.is_empty(), 5.0 if nr == 0 else HINT_S):
			if gestopt: return
			while not rij.is_empty():
				var n: int = rij.pop_front()
				gelezen.append("mos:%d" % n)
				await f.call(n)
			continue
		if gestopt: return
		if m.nog().is_empty(): continue                          # alles is vrij: het kind leest
		if nr % 2 == 0 and not hints.is_empty(): await _even_zeggen(m, [hints[(nr / 2) % hints.size()]])
		m.doe_voor()
		nr += 1
	_wacht = {"soort": "", "wat": ""}
	if gestopt: return
	mos = null
	if is_instance_valid(m): m.queue_free()
	if not op_plek(): return
	zaak.praat.stil()
	zaak.praat_terug()
	zaak.zet_bakje()
	await doek.kijk_op()

func bij_het_mos(ids: Array) -> void: if mos != null and is_instance_valid(mos): await _even_zeggen(mos, ids)

var _wis_klaar := false
var _wis_stil := false                  ## er gebeurt even iets anders: dan veegt de vinger niet
## Het kind veegt een ding op de plek weg (stof van de tram, zand uit de groeven): waar zijn vinger komt verdwijnt het. Klaar als er bijna niets meer van over is. `f.call(snelheid, deel, p)` tijdens het vegen.
func veeg_weg(id: String, straal: float, hints: Array, f := Callable(), genoeg := 0.80) -> void:
	if not op_plek() or not echt.dingen.has(id): return
	var s: Sprite2D = echt.dingen[id]["s"]
	var at := s.texture as AtlasTexture
	var img := Toneel._uit_bestand(at.atlas).get_region(Rect2i(at.region))
	img.convert(Image.FORMAT_RGBA8)
	var tex := ImageTexture.create_from_image(img)
	s.texture = tex
	var cellen := {}                                          # elke vierde pixel: zo weten we hoeveel er nog ligt zonder alles te tellen
	for y in range(0, img.get_height(), 4): for x in range(0, img.get_width(), 4): if img.get_pixel(x, y).a > 0.4: cellen[Vector2i(x, y)] = true
	var heel := cellen.size()
	var was := [Vector2.INF, Time.get_ticks_msec()]
	var r_ := int(straal)
	_wis_klaar = false
	_wacht = {"soort": "wis", "wat": id}
	doek.pak = func(p: Vector2, fase: String) -> bool:
		if fase == "op":
			was[0] = Vector2.INF
			return true
		if fase == "neer" and not vlak_van(id).grow(20.0).has_point(p) or _wis_stil: return false
		_hand_weg()
		var van: Vector2 = was[0] if was[0] != Vector2.INF else p
		var o := s.position + s.offset
		var n := int(van.distance_to(p) / (straal * 0.5)) + 1
		for i in range(1, n + 1):
			var c := Vector2i((van.lerp(p, i / float(n)) - o).floor())
			for dy in range(-r_, r_ + 1):
				var b := int(sqrt(float(r_ * r_ - dy * dy)))
				img.fill_rect(Rect2i(c.x - b, c.y + dy, b * 2 + 1, 1), Color(0, 0, 0, 0))
			for y in range((c.y - r_) / 4 * 4, c.y + r_ + 4, 4): for x in range((c.x - r_) / 4 * 4, c.x + r_ + 4, 4): if Vector2(x - c.x, y - c.y).length() <= straal: cellen.erase(Vector2i(x, y))
		tex.update(img)
		var dt := maxf(0.008, (Time.get_ticks_msec() - int(was[1])) / 1000.0)
		var deel := 1.0 - cellen.size() / maxf(1.0, heel)
		if f.is_valid(): f.call(van.distance_to(p) / dt if was[0] != Vector2.INF else 0.0, deel, p)
		if randf() < 0.25: echt.deel.strooi("stof", p, 1, 6.0)
		was[0] = p
		was[1] = Time.get_ticks_msec()
		if deel > genoeg: _wis_klaar = true
		return true
	await _hints(func() -> bool: return _wis_klaar, hints, func() -> void:
		if not op_plek() or Hoofd.rust: return
		_hand_weg()
		_hand = Handje.bij(func() -> Vector2:
			var r := vlak_van(id)
			var g := Time.get_ticks_msec() / 900.0
			return r.get_center() + Vector2(sin(g) * r.size.x * 0.28, cos(g * 0.5) * r.size.y * 0.25))
		doek.voor.add_child(_hand))
	if op_plek(): doek.pak = Callable()
	_wacht = {"soort": "", "wat": ""}
	if gestopt or not op_plek(): return
	echt.weg_ding(id)

var briefje: Briefje
## Het kind schrijft met stroken een briefje of een rapport. `mag.call(id)` zegt of een strook erop mag (en zegt er zelf iets bij); `klaar_.call(ids)` of het zo af is. Zonder knop is het af zodra er een strook ligt.
func schrijf_briefje(o: Dictionary, mag: Callable, klaar_: Callable, hints: Array) -> Array:
	if not op_plek(): return []
	zaak.bakje.hide()
	await zaak.praat_weg()
	if not op_plek(): return []
	var b := Briefje.maak(o)
	briefje = b
	zaak.boven.add_child(b)
	var legt := [""]
	var af := [false]
	b.legt.connect(func(id: String) -> void:
		b._wacht_op = id
		legt[0] = id)
	b.af.connect(func() -> void: af[0] = true)
	var uit := []
	var nr := 0
	var hand: Array = [null]
	while not gestopt:
		_wacht = {"soort": "briefje", "wat": "|".join(PackedStringArray(b.los())), "ligt": b.ligt()}
		if not await tot(func() -> bool: return legt[0] != "" or af[0], 6.0 if nr == 0 else HINT_S):
			if gestopt: return []
			if b._pak == "" and not hints.is_empty(): await _even_zeggen(b, [hints[nr % hints.size()]])
			nr += 1
			if nr >= 2 and is_instance_valid(b) and (hand[0] == null or not is_instance_valid(hand[0])):      # twee keer gezegd en nog niets: een hand tikt op een strook die erop hoort (`hulp` in de opdracht)
				hand[0] = Handje.bij(func() -> Vector2:
					for id: String in o.get("hulp", []): if id in b.los(): return b.strook_vlak(id).get_center() - b.global_position
					return Vector2.INF)
				b.add_child(hand[0])
			continue
		if hand[0] != null and is_instance_valid(hand[0]): hand[0].queue_free()
		hand[0] = null
		if gestopt: return []
		_wacht = {"soort": "", "wat": ""}
		if af[0]:
			af[0] = false
			if await klaar_.call(b.ligt()):
				uit = b.ligt()
				break
			continue
		var id: String = legt[0]
		legt[0] = ""
		gelezen.append("briefje:" + id)
		if await mag.call(id): b.neem(id)
		else:
			b.haak_op(id)
			await pauze(0.5)
			await mag.call("?" + id)                            # nu hij erop zit zegt hij waarom
			if is_instance_valid(b): b.weiger(id)
			continue
		if o.get("knop", "") == "":
			uit = b.ligt()
			await pauze(1.2)
			break
	_wacht = {"soort": "", "wat": ""}
	if gestopt: return []
	briefje = null
	if is_instance_valid(b): b.queue_free()
	if not op_plek(): return uit
	zaak.praat.stil()
	zaak.praat_terug()
	zaak.zet_bakje()
	return uit

func bij_het_briefje(ids: Array) -> void: if briefje != null and is_instance_valid(briefje): await _even_zeggen(briefje, ids)

var stapel: Stapel
## Vijf bladen liggen door elkaar. Het kind legt ze op elkaar: ze zijn precies gelijk.
func leg_op_elkaar(van_wie: Array, hints: Array) -> void:
	if not op_plek(): return
	zaak.bakje.hide()
	await zaak.praat_weg()
	if not op_plek(): return
	var s := Stapel.maak(van_wie)
	stapel = s
	zaak.boven.add_child(s)
	var af := [false]
	s.klaar.connect(func() -> void: af[0] = true)
	_wacht = {"soort": "stapel", "wat": ""}
	var nr := 0
	while not gestopt and not af[0]:
		if await tot(func() -> bool: return af[0], 7.0): break
		if gestopt: return
		if nr % 2 == 0 and not hints.is_empty(): await _even_zeggen(s, [hints[0]])
		else: s.schuif_zelf()
		nr += 1
	_wacht = {"soort": "", "wat": ""}
	if gestopt: return
	await pauze(1.3)
	stapel = null
	if is_instance_valid(s): await s.weg()
	if not op_plek(): return
	zaak.praat.stil()
	zaak.praat_terug()
	zaak.zet_bakje()

## De schaar langs iets wits dat op de echte plek is blijven liggen; het gaat in het bakje. (In een versie doet `schaar` dat.)
func knip_los(id: String, k: Platen.Plaat, als: String) -> void:
	if not op_plek() or not echt.dingen.has(id): return
	var s: Sprite2D = echt.dingen[id]["s"]
	var vlak := Rect2(s.position + s.offset, s.texture.get_size())
	var mes := Sprite2D.new()
	mes.texture = Platen.plaat("klopt", "schaar").tex
	doek.voor.add_child(mes)
	var rand := _omtrek(s, vlak)
	if not Hoofd.rust:
		for i in 6: get_tree().create_timer(i * 0.17).timeout.connect(func() -> void: hoor("knip", -4.0))
		var t := create_tween()
		t.tween_method(func(g: float) -> void:
			if not is_instance_valid(mes): return
			var i := mini(int(g * rand.size()), rand.size() - 1)
			mes.position = rand[i]
			mes.rotation = (rand[(i + 6) % rand.size()] - rand[i]).angle(), 0.0, 1.0, 1.0)
		await t.finished
	mes.queue_free()
	if not op_plek(): return
	echt.weg_ding(id)
	await naar_bakje(als, k, vlak.get_center())

## Een plaatje vliegt van deze plek (kunstpixels) naar het bakje.
func naar_bakje(id: String, k: Platen.Plaat, van: Vector2) -> void:
	if not op_plek(): return
	var los := Sprite2D.new()
	los.texture = k.tex
	los.position = van
	doek.voor.add_child(los)
	hoor("vel_valt", -6.0)
	zaak.bakje.erbij(id, k)
	zaak.zet_bakje()
	zaak.bakje.terug = {"plaat": k, "van": Vector2(-999, -999), "t": -3.0, "id": id}
	var naar := doek.naar_kunst(zaak.bakje.vlak_van(id).get_center() - doek.global_position)
	if not Hoofd.rust:
		var t := create_tween()
		t.tween_property(los, "position", naar, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		t.parallel().tween_property(los, "scale", Vector2(0.4, 0.4), 0.55)
		await t.finished
	los.queue_free()
	if op_plek(): zaak.bakje.terug = {}
	hoor("tas_in")

## Even een paar woorden midden in beeld: wat voor dag het is.
func bordje(t: String, s := 1.5, hoog := 0.0) -> void:
	if not op_plek() or Hoofd.rust: return
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", Stijl.TYP)
	l.add_theme_font_size_override("font_size", 30)
	l.add_theme_color_override("font_color", Color("fff4dc"))
	l.add_theme_color_override("font_outline_color", Color("3d3245"))
	l.add_theme_constant_override("outline_size", 10)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zaak.praat_laag.add_child(l)
	l.position = Vector2(0, 12.0 + Hoofd.randen[1] if hoog <= 0.0 else zaak.vlak.end.y * hoog)
	l.size = Vector2(zaak.size.x, 40)
	l.visible_ratio = 0.0
	var tw := create_tween()
	for i in t.length():
		tw.tween_callback(func() -> void:
			l.visible_characters = i + 1
			hoor("tik", -8.0))
		tw.tween_interval(0.09)
	tw.tween_interval(s)
	tw.tween_property(l, "modulate:a", 0.0, 0.4)
	tw.tween_callback(l.queue_free)

## Het kind knipte dit gat al uit, voor het ophield: het knipsel ligt in het bakje, en het gat is open.
func al_geknipt(gat: String) -> void:
	if not op_plek() or not versie.gaten.has(gat): return
	zaak.bakje.erbij(gat, Toneel.knipsel(versie.plaat_van_gat(gat)))
	versie.knip_uit(gat)
	zaak.zet_bakje()

## De punten langs de buitenkant van een vorm, met de klok mee.
func _omtrek(s: Sprite2D, vlak: Rect2) -> PackedVector2Array:
	var uit := PackedVector2Array()
	var c := vlak.get_center()
	for i in 64:
		var r := Vector2.from_angle(i / 64.0 * TAU - PI * 0.5)
		var ver := 2.0
		for d in range(int(vlak.size.length() * 0.5), 2, -2): if Toneel.raakt(s, c + r * d):
			ver = d + 3.0
			break
		uit.append(c + r * ver)
	return uit

var knipsel_vondst := Callable()         ## f(id, p): het kind hield een knipsel ergens tegenaan terwijl het verhaal daar niet op wachtte
func _op_knipsel(id: String, p: Vector2) -> void:
	_knipsel = {"id": id, "p": doek.naar_kunst(p - doek.global_position)}
	if not _wacht["soort"] in ["pas", "leg"] and knipsel_vondst.is_valid() and not _vondst_bezig:
		_vondst_bezig = true
		await knipsel_vondst.call(id, _knipsel["p"])
		_vondst_bezig = false

## Wacht tot het knipsel past op dit dier. `anders` = f(id): het kind hield het ergens anders tegenaan.
## `voor_op` = bij wie de hand het voordoet (om de beurt); leeg = meteen bij de goede. In hoofdstuk 5 mag de hand niet verklappen wie het was.
func pas(gat: String, op: String, hints: Array = [], anders := Callable(), voor_op: Array = []) -> void:
	if not op_plek(): return
	_wacht = {"soort": "pas", "wat": gat, "op": op}
	var gezien := [false]
	zaak.bakje.voordoen_wat = gat
	zaak.bakje.voordoen = func() -> Vector2:                   # een hand sleept het knipsel naar wie het past, steeds opnieuw, tot het kind het zelf doet
		if not op_plek(): return Vector2.INF
		var d := echt.dier(op if voor_op.is_empty() else voor_op[(Time.get_ticks_msec() / int(Bakje.LUS * 1000.0)) % voor_op.size()])
		if d != null and doek.aan and not gezien[0] and doek.scheur < d.vlak().get_center().x - 24.0 and _spreekt == "" and not zaak.praat.leeg():
			gezien[0] = true                                     # "veeg eens terug" is gedaan: dan gaat die zin ook weg
			zaak.praat.stil()
		return doek.op_scherm(d.vlak().get_center()) if d != null else Vector2.INF
	while not gestopt:
		_knipsel = {}
		await _hints(func() -> bool: return not _knipsel.is_empty(), hints, func() -> void: await _laat_zien(op))
		if gestopt: return
		var p: Vector2 = _knipsel["p"]
		_knipsel = {}
		_beurt += 1
		_spreekt = ""
		var d := echt.dier(op)
		if d != null and (not doek.aan or p.x > doek.scheur - 12.0) and p.distance_to(d.vlak().get_center()) < 34.0:
			zaak.bakje.terug = {}
			zaak.bakje.voordoen = Callable()
			var q := Sprite2D.new()                          # het past: even ligt het wit er precies overheen
			q.texture = zaak.bakje.spullen.filter(func(s: Dictionary) -> bool: return s["id"] == gat)[0]["plaat"].tex
			q.position = d.vlak().get_center()
			doek.voor.add_child(q)
			hoor("past")
			echt.deel.strooi("ster", d.vlak().get_center(), 12, 30.0)
			if not Hoofd.rust:
				var t := create_tween()
				t.tween_property(q, "scale", Vector2(1.12, 1.12), 0.09)
				t.tween_property(q, "scale", Vector2.ONE, 0.12)
				t.tween_interval(0.7)
				t.tween_property(q, "modulate:a", 0.0, 0.5)
				await t.finished
			q.queue_free()
			break
		if anders.is_valid():
			var wie := "haak" if haak != null and haak.vlak().has_point(p) else (versie if doek.in_versie(p) else echt).wie_op(p).get_slice(":", 1)
			await anders.call(wie)
	_wacht = {"soort": "", "wat": ""}

func _open_dossier() -> void:
	if gestopt or _wacht["soort"] == "vel" or zaak.boven.get_child_count() > 0: return
	var ids: Array = Staat.gegevens["tas"].filter(func(t: String) -> bool: return t.begins_with("vel/")).map(func(t: String) -> String: return t.get_file())
	if ids.is_empty():
		hoor("tik")
		return
	var v := Dossier.maak(ids)
	zaak.boven.add_child(v)

# ------------------------------------------------------------------ voor proeven

## Het nagedane kind doet wat hier gevraagd wordt: eerst een strook die niet klopt, en dan de goede.
func proef_stap() -> void:
	match _wacht["soort"]:
		"zoek": if _plek.is_empty() and stroken == null and _wacht.get("doel", "") != "":
			var r := vlak_van(str(_wacht["doel"]))
			_plek = {"id": _wacht["doel"], "p": r.get_center()}
		"stroken": if stroken != null and is_instance_valid(stroken) and not stroken.bezig:
			var z: Array = stroken_van(str(_wacht["wat"]))["zinnen"]
			var goed := 0
			for i in z.size(): if z[i].get("klopt_niet", false): goed = i
			if stroken.hand == null: stroken.pak(goed if gelezen.any(func(q: String) -> bool: return q.begins_with(str(_wacht["wat"]) + ":")) else posmod(goed - 2, z.size()))
			else: stroken._kies()
		"rijm": if rijmblad != null and is_instance_valid(rijmblad) and not rijmblad.bezig:
			var al := gelezen.filter(func(q: String) -> bool: return q.begins_with("rijm:"))
			rijmblad.kies(["mok", "tas", str(_wacht["wat"])][mini(al.size(), 2)])
		"film": if filmblad != null and is_instance_valid(filmblad) and not filmblad.bezig:
			var goed: Array = load("res://verhaal/film.gd").GOED
			if filmblad.rij.size() == Film.AANTAL:                # de eerste keer lag er iets raars bij: eruit, en opnieuw
				while not filmblad.rij.is_empty(): filmblad.haal_uit(0)
			var al := gelezen.any(func(q: String) -> bool: return q.begins_with("film:"))
			filmblad.leg_neer((goed if al else ["twaalf", "geit", "boven", "wacht", "sok", "tik"])[filmblad.rij.size()])
		"bladen": if bladen != null and is_instance_valid(bladen) and not bladen.bezig:
			if gelezen.any(func(q: String) -> bool: return q.begins_with("bladen:")): bladen.volgorde = Bladen.GOED.duplicate()      # eerst zoals ze lagen, dan goed
			bladen.draai(false)
		"mos": if mos != null and is_instance_valid(mos):
			if mos.nog().is_empty(): mos.klaar.emit()
			else: mos.maak_vrij(mos.nog()[0])
		"wis": _wis_klaar = true
		"briefje": if briefje != null and is_instance_valid(briefje) and not briefje.bezig:
			if briefje._knop.visible and "uur" in briefje.ligt() and "niets" in briefje.ligt(): briefje.af.emit()
			elif not briefje.los().is_empty(): briefje.bied(briefje.los()[gelezen.filter(func(q: String) -> bool: return q.begins_with("briefje:")).size() % briefje.los().size()])
		"haakjes": if haakjes != null and is_instance_valid(haakjes) and not haakjes.bezig and not haakjes.open_().is_empty(): haakjes.klap(haakjes.open_()[0])
		"baan": if baanstuk != null and is_instance_valid(baanstuk) and not baanstuk.bezig:
			baanstuk.volgorde = Array(Baanstuk.GOED)
			baanstuk.kijk()
		"stapel": if stapel != null and is_instance_valid(stapel): stapel.leg(stapel.volgende())
		"sleep": _sleep_klaar = true
		"typ": if typen != null and is_instance_valid(typen) and not typen.bezig:
			for k: String in "hoi praatum": typen.sla(k)
			typen.sla("klaar")
		"leg": if _knipsel.is_empty() and not _vondst_bezig: _knipsel = {"id": str(_wacht["wat"]).get_slice("|", 0), "p": vlak_van(str(_wacht["op"])).get_center()}
		"pas":
			var d := echt.dier(str(_wacht["op"]))
			if doek.scheur > 100.0: doek.scheur = 0.0
			if d != null and nummer == 3:                         # zonder slepen: een tik op het knipsel, en een tik op het dier
				zaak.bakje.gekozen = str(_wacht["wat"])
				_op_tik(d.vlak().get_center(), false)
			elif d != null: _knipsel = {"id": _wacht["wat"], "p": d.vlak().get_center()}
