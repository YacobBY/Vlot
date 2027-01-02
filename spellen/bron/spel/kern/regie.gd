# SPDX-License-Identifier: GPL-3.0-or-later
class_name Regie
extends Node
## Speelt een hoofdstuk. verhaal/hoofdstuk<nr>.gd zegt wat er na elkaar gebeurt; hier staat hoe elk ding gaat.  (Naar Los; het kunstje is anders, dus dit is een eigen, kleinere regie.)
##   await r.begin("redactie", {...}, klaarzet)             naar een plek
##   r.zet("meeuw", Vector2(150, 250))                      iemand erbij, in kunstpixels van de plek
##   await r.zeg(["nog_leeg", "op_de_trap"])                iemand zegt iets (verhaal/zinnen.json); een tik op de ballon en het gaat door
##   await r.tik("foto", ["kijken_gratis"])                 wacht op een tik op dit dier of ding; blijft het stil, dan eerst een gebaar en dan de hints
##   await r.lees("gastenboek")                             een stuk lezen, over de plek heen
##   var k := await r.bureau({...})                         het bureau: knippen en plakken (schermen/krant/krant.gd)
##   var krant := await r.druk("1")                         wacht tot het kind aan de hendel trekt, en bewaart de krant
##   await r.ochtend(krant)                                 de volgende ochtend: de gracht zoals de kop hem maakte (kern/tafereel.gd), om in rond te kijken
##   var vraag := await r.draad([...])                      het prikbord: twee stukken met een draad verbinden
## Niets is fout en niemand zit vast: overal kun je door, en blijft het stil dan wijst het spel het aan. Elke stap houdt meteen op als het verhaal gestopt is (`gestopt`).
const HINT_S := 9.0
const ADEM_S := 0.16
const LETTER_S := 0.06                  ## een zin zonder opname blijft zo lang per letter in beeld

var gestopt := false
var nummer := 1
var wereld: Scherm
var paneel: Paneel
var tafel: Scherm                       ## het bureau, als je daar bent
var stappen: Array[String] = []
var _boven := Control.new()
var _stap := ""
var _wacht := {"soort": "", "wat": ""}
var _spreekt := ""
var _beurt := 0
var verborgen: Array = []               ## wie praat zonder dat je hem ziet: dan staat er geen gezicht bij (de stem boven het luik)
var _getikt := ""
var _vrij := {}                         ## dingen en dieren die altijd iets zeggen of doen als je erop tikt: id -> Callable of zinnen
var _verder := false
var _script: RefCounted
signal _nooit()                          ## wordt nooit gegeven: wie hierop wacht staat voorgoed stil (zie tot)
var _van := 1                           ## bij dit deel begint het hoofdstuk: vooraan, of waar het kind de vorige keer ophield

# ------------------------------------------------------------------ de delen van een hoofdstuk

## Een hoofdstuk bestaat uit genummerde delen (de hal, het prikbord, het bureau, de ochtend ...). Bij welk deel het kind is blijft bewaard: wie halverwege ophoudt, gaat daar verder.
## Wat een later deel van een eerder deel nodig heeft staat in Staat (onthoud, kranten, eigen stukken), niet in het hoofdstuk zelf.
##   var van := r.van()            bij dit deel beginnen: ?vanaf= uit het adres (voor proeven), of waar het kind was
##   if van <= 2: r.deel(2) ...    het kind is nu bij deel 2
func van() -> int:
	var a := int(Brug.uit_adres("vanaf"))
	return a if a > 0 else _van
func deel(n: int) -> void:
	if gestopt or nummer <= 0 or int(Staat.gegevens["deel_van"]) == nummer and int(Staat.gegevens["deel"]) == n: return
	Staat.gegevens["deel_van"] = nummer
	Staat.gegevens["deel"] = n
	Staat.bewaar()
	print("[proef] deel ", n)
## Het bureau is deel `n`, de ochtend erna deel n + 1. Wie na het drukken ophield, krijgt bij terugkomst de krant die hij toen drukte (`dag`: alleen als het die krant is).
func krant_van(n: int, bij: String, maak: Callable, dag := "") -> Dictionary:
	var oud := Staat.krant(bij)
	if van() > n and not oud.is_empty() and (dag == "" or str(oud.get("dag", "")) == dag) and int(Brug.uit_adres("vanaf")) == 0: return oud
	deel(n)
	var k: Dictionary = await maak.call()
	if not gestopt and not k.is_empty(): deel(n + 1)
	return k

func speel(hoofdstuk: int) -> void:
	nummer = hoofdstuk
	_van = maxi(1, int(Staat.gegevens["deel"])) if hoofdstuk > 0 and int(Staat.gegevens["deel_van"]) == hoofdstuk else 1
	Stad.verhaal = 3 if hoofdstuk > 10 else 2 if hoofdstuk > 5 else 1
	_script = (load(Hoofd.hoofdstuk(hoofdstuk)) as GDScript).new()
	await _script.speel(self)

func stop() -> void:
	if gestopt: return
	gestopt = true
	_wacht = {"soort": "", "wat": ""}
	Geluid.zwijg()
	get_tree().create_timer(4.0).timeout.connect(queue_free)      # wie nog op een tel wacht ziet dan dat het klaar is

func stand() -> Dictionary: return {"hoofdstuk": nummer, "deel": int(Staat.gegevens["deel"]), "stap": _stap, "wacht": _wacht, "zin": _spreekt}
func vlakken() -> Dictionary:
	var uit := {}
	if op_plek() and _wacht["soort"] == "tik": uit["doel"] = Rect2(wereld.op_scherm(_raak[_wacht["wat"]].position), _raak[_wacht["wat"]].size * wereld.maat()) if _raak.has(_wacht["wat"]) else _vlak_van(_wacht["wat"])
	for id: String in _keuzes: if op_plek() and _raak.has(id): uit["keus:" + id] = Rect2(wereld.op_scherm(_raak[id].position), _raak[id].size * wereld.maat())
	if op_plek() and _wacht["soort"] == "kijk":
		for id: String in _vrij:
			if _raak.has(id): uit["kijk:" + id] = Rect2(wereld.op_scherm(_raak[id].position), _raak[id].size * wereld.maat())
			elif wereld.dier(id) != null or not wereld.ding(id).is_empty(): uit["kijk:" + id] = _vlak_van(id)
	return uit
func _vlak_van(w: String) -> Rect2:
	var d: Node2D = wereld.dier(w)
	if d != null: return Rect2(wereld.op_scherm(_van_dier(d).position), _van_dier(d).size * wereld.maat())
	return wereld.ding_vlak(w)
## Zijn gezicht, of zijn hele lijf als hij met zijn rug naar je toe staat.
func _van_dier(d: Node2D) -> Rect2: return d.gezicht() if d.gezicht().size.x > 1.0 else d.vlak()

func op_plek() -> bool: return not gestopt and wereld != null and is_instance_valid(wereld) and wereld.is_inside_tree()
func op_bureau() -> bool: return not gestopt and tafel != null and is_instance_valid(tafel) and tafel.is_inside_tree()

func stap(naam: String) -> void:
	if gestopt or naam == _stap: return
	_stap = naam
	stappen.append(naam)
	print("[proef] stap ", naam)

# ------------------------------------------------------------------ wachten

## Wacht tot `klaar` waar is, of zoveel tellen. false = te lang. Stopte het verhaal, dan komt hij niet meer terug.
func tot(klaar: Callable, seconden := INF) -> bool:
	var t := 0.0
	var was := Time.get_ticks_usec()
	while not gestopt and not klaar.call():
		if t >= seconden: return false
		await get_tree().process_frame
		var nu := Time.get_ticks_usec()
		t += minf((nu - was) / 1000000.0, 0.5) if not Hoofd.rust else 0.25
		was = nu
	if gestopt: await _nooit                                     # het verhaal is gestopt en de plek is weg: wie hier wachtte gaat niet meer verder (wat erna komt zou grijpen naar wat er niet meer is)
	return true
func pauze(s: float) -> void: await tot(func() -> bool: return false, s if not Hoofd.vlug else minf(s, 0.25))
func hoor(naam: String, db := 0.0) -> void: if not gestopt: Geluid.speel(naam, db)

# ------------------------------------------------------------------ de plek

func begin(plek: String, gegevens := {}, klaarzet := Callable()) -> void:
	if gestopt: return
	var g := {"plek": plek, "speler": "", "maatje": "", "uitgangen": []}
	g.merge(gegevens, true)
	Staat.plek = plek
	_vrij = {}
	_raak = {}
	_punten = {}
	_enzo_px = Vector2.INF
	tafel = null
	wereld = await Hoofd.nu.ga("wereld", g)
	if gestopt: return
	_boven = Control.new()
	_boven.name = "boven"
	_boven.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paneel = Paneel.new()
	paneel.nacht = g.get("avond", false)
	wereld.hang_op(_boven)
	wereld.hang_op(paneel)
	_boven.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	paneel.getikt.connect(_op_paneel)
	wereld.resized.connect(_leg)
	if not Hoofd.nu.randen_veranderd.is_connected(_leg): Hoofd.nu.randen_veranderd.connect(_leg)
	wereld.getikt.connect(_op_tik)
	wereld.dier_getikt.connect(_op_tik)
	wereld.gegevens["tikbaar"] = []
	wereld.verschoven.connect(_leg_raak)                         # de tikvlakken schuiven mee: anders lagen ze nog waar het toneel stond toen ze gemaakt werden
	_leg()
	if klaarzet.is_valid(): klaarzet.call()

func _leg() -> void:
	if not op_plek() or paneel == null: return
	var over := paneel.leg(wereld.size, wereld.lucht_erbij())      # op een lange telefoon komt er lucht boven de plek
	wereld.zet_meer(over)
	wereld.zet_vrij(paneel.position.y)
	_leg_raak.call_deferred()

## Iemand erbij. `px` = waar hij staat, in kunstpixels van de plek; `hoog` = zoveel voxels boven de vloer. `hangt` = Enzo: px is dan waar hij aan hangt.
func zet(wie: String, px: Vector2, kijkt := 0, houding := "", hoog := 0.0, plaat := "") -> Node2D:
	if not op_plek(): return null
	var naar := px + Vector2(0, 59) if wie == "enzo" else px
	var v := Platen.van_plek(wereld.plek, naar + Vector2(0, hoog * 2.0))
	var n: Node2D = wereld.zet_dier({"id": wie, "plaat": plaat if plaat != "" else PratendPortret.plaat(wie), "x": v.x, "z": v.y, "kijkt": kijkt, "houding": houding})
	n.hoogte = hoog
	n.zet_neer(v)
	if wie == "enzo":                                            # hij hangt ergens aan: voor alles langs, en zonder schaduw
		n.zet_schaduw(false)
		n.diep = 40.0
		n.zet_neer(v)
		_enzo_px = px
		_enzo_staat = n.position
		_hang_enzo()
	return n

## Op een laag scherm (een laptop, een liggende tablet) schuift het toneel omhoog tot de vloer boven de balk staat, en valt de bovenkant van de plek weg. Hing Enzo daar
## (aan de rand van het prikbord, aan het raam boven de brug), dan zag je hem niet en kon je hem niet aantikken. Dan hangt hij aan de rand van het scherm. Vliegt of valt hij, dan blijven we eraf.
var _enzo_px := Vector2.INF
var _enzo_staat := Vector2.INF
func _hang_enzo() -> void:
	if not op_plek() or _enzo_px == Vector2.INF: return
	var n: Node2D = wereld.dier("enzo")
	if n == null or n.position != _enzo_staat: return
	var boven: float = -wereld.op_scherm(Vector2.ZERO).y / maxf(0.01, wereld.maat())      # zoveel kunstpixels van de plek vallen nu boven het scherm
	var naar := Platen.van_plek(wereld.plek, Vector2(_enzo_px.x, maxf(_enzo_px.y, boven + 4.0) + 59.0))
	if naar.is_equal_approx(n.voxel): return
	var z := n.z_index                                           # het hoofdstuk zette hem soms voor iets anders langs (de kroonluchter)
	n.zet_neer(naar)
	n.z_index = z
	_enzo_staat = n.position
func haal_weg(wie: String) -> void: if op_plek(): wereld.haal_weg(wie)
func toon(ding: String, ja := true) -> void: if op_plek() and not wereld.ding(ding).is_empty(): wereld.toon_ding(ding, ja)
func beeld(ding: String, naam: String, lus := false) -> void: if op_plek() and not wereld.ding(ding).is_empty(): wereld.zet_beeld(ding, naam, lus)
func doe(id: String, wat: String, ms := 900) -> void: if op_plek() and wereld.dier(id) != null: wereld.dier(id).doe(wat, ms)
func houding(id: String, wat: String) -> void: if op_plek() and wereld.dier(id) != null: wereld.dier(id).houding = wat

## Iemand komt aanvliegen, van buiten het beeld.
func vlieg_in(wie: String, px: Vector2, van: Vector2, s := 0.8, kijkt := 0) -> void:
	var n := zet(wie, px, kijkt)
	if n == null or Hoofd.rust: return
	hoor("vleugels")
	var hier: Vector2 = n.position
	var t := n.create_tween()
	t.tween_method(func(g: float) -> void:
		n.position = hier + van * (1.0 - g) * (1.0 - g) + Vector2(0, sin(g * PI) * -8.0)
		n.toon(("loopA" if fmod(g * 9.0, 1.0) < 0.5 else "loopB")), 0.0, 1.0, s)
	await t.finished
	if is_instance_valid(n):
		n.position = hier
		n.zet_neer(n.voxel)
		n.doe("rust", 50)

# ------------------------------------------------------------------ praten

func zeg(ids: Variant) -> void:
	for id: String in (ids if ids is Array else [ids]):
		if gestopt: return
		if op_bureau(): await tafel.zeg(id)
		elif op_plek(): await _zeg_een(id)

func _zeg_een(id: String) -> void:
	_beurt += 1
	var b := _beurt
	var z := Zinnen.van(id)
	var wie := str(z["wie"])
	_spreekt = id
	_verder = false
	paneel.zeg(wie if not wie in verborgen else "krant", str(z.get("gevoel", "neutraal")), z["tekst"])
	var d: Node2D = wereld.dier(wie)
	if d != null:
		d.houding = "praat" if d.houding in ["", "praat"] else d.houding
		d.zet_wolk(true)
	if str(z.get("kijk", "")) != "": wijs(z["kijk"])
	paneel.hoofd.praat = true
	var er := Geluid.stem("nl/" + id)
	var klaar := [not er]
	var af := func(uit: String) -> void: if uit == "nl/" + id: klaar[0] = true
	if er: Geluid.stem_klaar.connect(af)
	var lang := 0.0 if Hoofd.rust or Hoofd.vlug else 0.8 + LETTER_S * str(z["tekst"]).length()
	await tot(func() -> bool: return _verder or b != _beurt, lang * 0.7)
	if is_instance_valid(paneel): paneel.hoofd.praat = false
	if is_instance_valid(d) and d.houding == "praat": d.houding = ""
	await tot(func() -> bool: return _verder or b != _beurt, lang * 0.3)
	if er:
		await tot(func() -> bool: return klaar[0] or _verder or b != _beurt, 12.0)
		Geluid.stem_klaar.disconnect(af)
	if is_instance_valid(d): d.zet_wolk(false)
	if gestopt or b != _beurt: return
	await pauze(ADEM_S)
	if b == _beurt:
		_spreekt = ""
		if is_instance_valid(paneel) and _wacht["soort"] != "kijk": paneel.stil()

## Hier gaat het over: een ring om het ding of het dier.
func wijs(wat: String) -> void:
	if op_bureau(): return tafel.wijs(wat)
	if not op_plek(): return
	var waar := Vector2.INF
	var straal := 24.0
	var dier: Node2D = wereld.dier(wat)
	if dier != null: waar = _van_dier(dier).get_center()
	elif not wereld.ding(wat).is_empty():
		var v: Rect2 = wereld.vlak_van(wat)
		waar = v.get_center()
		straal = clampf(maxf(v.size.x, v.size.y) * 0.62, 18.0, 52.0)
	elif _punten.has(wat): waar = _punten[wat]
	if waar == Vector2.INF: return
	KijkRing.op(wereld, waar, straal)
	for wie: String in wereld.dieren(): if wie != wat and not wereld.dier(wie).loopt() and wie != "enzo": wereld.dier(wie).kijk_naar(waar)
var _punten := {}                       ## plekjes zonder eigen ding, in kunstpixels: {"deur": Vector2(...)}
func punt(naam: String, px: Vector2) -> void: _punten[naam] = px

func _op_paneel(wat: String) -> void:
	match wat:
		"terug": Hoofd.nu.naar_titel()
		"ballon", "verder": _verder = true
		"leeg":                                               # hier praatte net iemand, maar nu moet je ergens anders zijn
			_verder = true
			if _spreekt == "" and _wacht["soort"] == "tik": tik_voor(_wacht["wat"])

## Een hand tikt op wat je moet hebben.
func tik_voor(wat: String) -> void:
	if not op_plek(): return
	var r := Rect2(wereld.op_scherm(_raak[wat].position), _raak[wat].size * wereld.maat()) if _raak.has(wat) else _vlak_van(wat)
	if r.size.x > 0.0: Voordoen.op(_boven, r.get_center() + Vector2(0, 4), Vector2.INF, 2)

# ------------------------------------------------------------------ tikken

func _op_tik(id: String) -> void:
	if gestopt: return
	_getikt = id
	if _spreekt != "" and not _vrij.has(id): _verder = true
	if _wacht["soort"] in ["kijk", "tik"] and _vrij.has(id) and _wacht["wat"] != id: _doe_vrij(id)

## Dit dier of ding doet altijd iets als je erop tikt: zinnen, of een Callable.
func vrij(id: String, wat: Variant) -> void:
	_vrij[id] = wat
	if op_plek() and wereld.dier(id) == null:
		wereld.gegevens["tikbaar"] = wereld.gegevens.get("tikbaar", []) + [id]
		wereld.maak_tikbaar()

## Een stukje van de plek dat zelf geen ding is (een bord dat het spel erbij zette): een onzichtbaar vlak om op te tikken, in kunstpixels.
var _raak := {}
func raakvlak(id: String, vlak: Rect2, wat: Callable) -> void:
	_vrij[id] = wat
	_raak[id] = vlak
	_punten[id] = vlak.get_center()
	if op_plek(): wereld.zet_raakvlak(id, vlak)
	var k := Control.new()
	k.name = "raak_" + id
	k.mouse_filter = Control.MOUSE_FILTER_STOP
	k.set_meta("vlak", vlak)
	k.gui_input.connect(func(e: InputEvent) -> void: if Scherm.is_tik(e) and not gestopt and _wacht["soort"] in ["kijk", "tik"]:
		k.accept_event()
		hoor("kies", -6.0)
		_doe_vrij(id))
	_boven.add_child(k)
	_leg_raak()
## Een bordje dat even opduikt en weer weggaat.
func even_bord(tekst: String, px: Vector2, s := 2.6) -> void:
	if not op_plek(): return
	var b := Bordje.maak(tekst, "wit", 0.0)
	b.position = px
	b.z_index = 3000
	wereld.toneel().add_child(b)
	hoor("plak", -6.0)
	await pauze(s)
	if is_instance_valid(b): b.queue_free()

func _leg_raak() -> void:
	if not op_plek(): return
	_hang_enzo()
	for k: Node in _boven.get_children(): if k.has_meta("vlak"):
		var v: Rect2 = k.get_meta("vlak")
		k.size = (v.size * wereld.maat()).max(Vector2(60, 60))      # nooit kleiner dan een vingertop
		k.position = wereld.op_scherm(v.get_center()) - k.size * 0.5

## Er ligt iets om te pakken: een plaatje in de plek (of alleen een vlak). Wacht tot het kind het pakt; blijft het stil, dan beweegt het, en dan komen de hints.
const HEET := {"gastenboek": "het gastenboek", "folder": "het foldertje", "vel": "het vel van Reiger", "havenboek": "het havenboek", "kaartje": "het kaartje", "brieven": "de brieven", "brood": "de doek over het brood", "foto": "de foto", "raampje": "het raampje van de boot",
	"vraagkaart": "het kaartje met de vraag", "schrift": "het schrift van moeder", "knipsel": "het knipsel", "boek": "het havenboek", "zak": "de linkerzak van de jas", "briefje": "het briefje", "trommel": "het trommeltje", "post": "de post", "krant": "de krant", "stapel": "de stapel oude kranten", "stempels": "de stempels", "raam": "het raam", "lijst": "de lijst aan de balk", "fles": "de fles",  "map": "de map", "tekening": "de tekening", "papiertje": "het papiertje", "verklaring": "het vel van Reiger", "leuning": "de leuning van de brug",
	"nat": "het natte vel", "touw0": "het touw", "touw1": "het touw, nog een keer", "touw2": "het touw, en nog een keer"}
func pak(id: String, vlak: Rect2, hints: Array = [], plaatje: Node2D = null) -> void:
	if not op_plek(): return
	var gloed := Gloed.new()
	gloed.r = self
	gloed.px = vlak.get_center()
	gloed.ding = plaatje
	gloed.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boven.add_child(gloed)
	_dan(func() -> void:                                         # en blijft het stil, dan staat het ook in de balk: daar kijkt een kind het eerst
		await pauze(2.2)
		if is_instance_valid(gloed) and op_plek() and _spreekt == "" and HEET.has(id): paneel.opdracht("Tik op %s." % HEET[id]))
	var gepakt := [false]
	raakvlak(id, vlak, func() -> void: gepakt[0] = true)
	wereld.zet_raakvlak(id, vlak, true)                          # wat je nu moet pakken blijft in beeld: op een laag scherm hingen de knipsels van het prikbord boven de rand, en dan zat je vast (hoofdstuk 10)
	_wacht = {"soort": "tik", "wat": id}
	var nr := 0
	while not gestopt and not gepakt[0]:
		if await tot(func() -> bool: return gepakt[0], 1.6 if nr == 0 else HINT_S * 0.8): break
		if gestopt or not op_plek(): return
		if plaatje != null and is_instance_valid(plaatje):
			var t := plaatje.create_tween()
			t.tween_property(plaatje, "position:y", plaatje.position.y - 5.0, 0.16)
			t.tween_property(plaatje, "position:y", plaatje.position.y, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		wijs(id)
		tik_voor(id)
		if nr > 0 and nr - 1 < hints.size(): await zeg(hints[nr - 1])
		nr += 1
	_wacht = {"soort": "", "wat": ""}
	haal_raak(id)
	if is_instance_valid(gloed): gloed.queue_free()
	if op_plek(): paneel.opdracht("")

## Blijft het stil, dan staat in de balk wat er te doen is.
var _opdracht := ""
func opdracht_straks(tekst: String, na := 2.4) -> void:
	_opdracht = tekst
	await pauze(na)
	if _opdracht == tekst and op_plek() and _spreekt == "": paneel.opdracht(tekst)
func opdracht_weg() -> void:
	_opdracht = ""
	if op_plek(): paneel.opdracht("")

## Iets dat ernaast loopt: het verhaal wacht er niet op.
func _dan(f: Callable) -> void: await f.call()

## Er zijn er twee (of meer), en het kind kiest: {"rood": [Rect2, plaatje of null], "blauw": [...]}. Geeft welke. Blijft het stil, dan eerst de gebaren en zinnen uit `hints`, een voor een.
var _keuzes: Array = []
func kies(opties: Dictionary, hints: Array = []) -> String:
	if not op_plek(): return ""
	_keuzes = opties.keys()
	var gekozen := [""]
	var gloed: Array = []
	for id: String in opties:
		var g := Gloed.new()
		g.r = self
		g.px = (opties[id][0] as Rect2).get_center()
		g.ding = opties[id][1]
		g.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_boven.add_child(g)
		gloed.append(g)
		raakvlak(id, opties[id][0], func() -> void: if gekozen[0] == "": gekozen[0] = id)
		wereld.zet_raakvlak(id, opties[id][0], true)
	_wacht = {"soort": "tik", "wat": opties.keys()[0]}
	var nr := 0
	while not gestopt and op_plek() and gekozen[0] == "":
		if await tot(func() -> bool: return gekozen[0] != "", 6.0 if nr == 0 else HINT_S): break
		if gestopt or not op_plek(): return ""
		if nr < hints.size():
			if hints[nr] is Callable: hints[nr].call()
			else: await zeg(hints[nr])
		for id: String in opties: if gekozen[0] == "": tik_voor(id)
		nr += 1
	_wacht = {"soort": "", "wat": ""}
	for g: Variant in gloed: if is_instance_valid(g): g.queue_free()
	for id: String in opties: haal_raak(id)
	_keuzes = []
	return gekozen[0]

## Dit tikvlak is er niet meer.
func haal_raak(id: String) -> void:
	_vrij.erase(id)
	_raak.erase(id)
	if op_plek(): wereld.zet_raakvlak(id)
	if op_plek(): for k: Node in _boven.get_children(): if k.name == "raak_" + id: k.queue_free()

## Iemand loopt naar een plek, in zijn eigen tempo: `s` tellen. In kunstpixels van de plek.
func loop(wie: String, px: Vector2, s := 2.0, kijkt := -1) -> void:
	if not op_plek() or wereld.dier(wie) == null: return
	var n: Node2D = wereld.dier(wie)
	var van: Vector2 = n.position
	var k := Platen.richting(px.x - van.x + (px.y - van.y) * 2.0, (px.y - van.y) * 2.0 - (px.x - van.x))
	n.kijkt = k
	if not Hoofd.rust:
		var t := n.create_tween()
		var stap_ := [0]
		t.tween_method(func(g: float) -> void:
			n.position = van.lerp(px, g).round()
			n.toon(["loopA", "loopM", "loopB", "loopM"][int(g * s * 4.0) % 4])
			n.z_index = wereld.laag(n.position)
			if int(g * s * 2.0) > stap_[0]:
				stap_[0] = int(g * s * 2.0)
				hoor("stap_hout" if Staat.plek == "redactie" else "stap_steen", -16.0), 0.0, 1.0, s if not Hoofd.vlug else minf(s, 0.35))
		await t.finished
	if not op_plek() or not is_instance_valid(n): return
	n.zet_neer(Platen.van_plek(wereld.plek, px))
	if kijkt >= 0: n.kijkt = kijkt
	n.doe("rust", 50)

## Een gloed om wat je kunt pakken; het ding zelf wipt om de paar tellen op.
class Gloed extends Control:
	var r: Regie
	var px := Vector2.ZERO
	var ding: Node2D
	var _t := 0.0
	var _op := Vector2.ZERO
	func _process(delta: float) -> void:
		_t += delta
		if not r.op_plek(): return
		position = r.wereld.op_scherm(px)
		if is_instance_valid(ding):
			if _op == Vector2.ZERO: _op = ding.scale
			var w := fmod(_t, 1.9)
			ding.scale = _op * (1.0 + 0.16 * maxf(0.0, sin(w * 9.0)) * clampf(1.0 - w, 0.0, 1.0))
			ding.rotation = sin(w * 22.0) * 0.10 * clampf(1.0 - w, 0.0, 1.0)
		queue_redraw()
	func _draw() -> void:
		var a := 0.5 + 0.5 * sin(_t * 4.2)
		for i in 4: draw_circle(Vector2.ZERO, 40.0 - i * 7.0 + a * 4.0, Color(1.0, 0.86, 0.36, 0.10 + 0.05 * a))
		draw_arc(Vector2.ZERO, 34.0 + a * 4.0, 0.0, TAU, 40, Color(1.0, 0.9, 0.5, 0.55 + 0.35 * a), 3.0)

## Een tekening uit beeld/bron_spul of beeld/bron_straat ("kroonluchter#0", "mand#dicht"), met zijn voetpunt op `px`; of een eigen plaatje (beeld/krant/<naam>.png), met `px` midden onderaan.
static func plaat_van(naam: String) -> Platen.Plaat:
	for vel: String in ["bron_spul", "bron_straat", "bron_broers", "bron_papier", "klein"]: if Platen.heeft(vel, naam): return Platen.plaat(vel, naam)
	return null
func spul(naam: String, px: Vector2, voor := 0.0) -> Sprite2D:
	if not op_plek(): return null
	var s := Sprite2D.new()
	s.centered = false
	var q := plaat_van(naam)
	if q != null:
		s.texture = q.tex
		s.offset = q.schuif
		s.position = px
	else:
		s.texture = load("res://beeld/krant/%s.png" % naam)
		s.position = (px - Vector2(s.texture.get_width() * 0.5, s.texture.get_height())).round()
	s.z_index = wereld.laag(px + Vector2(0, voor))
	wereld.toneel().add_child(s)
	return s
## Hetzelfde plaatje in een andere stand: "mand#dicht" wordt "mand#open".
func wissel(s: Sprite2D, naam: String) -> void:
	var q := plaat_van(naam)
	if q == null or not is_instance_valid(s): return
	s.texture = q.tex
	s.offset = q.schuif
func zet_op(wie: String, staplek: String, houding_ := "", plaat := "") -> void: if op_plek(): wereld.zet_dier({"id": wie, "plaat": plaat if plaat != "" else PratendPortret.plaat(wie), "staplek": staplek, "houding": houding_})

var _bezocht := {}
func _doe_vrij(id: String) -> void:
	_bezocht[id] = int(_bezocht.get(id, 0)) + 1
	var w: Variant = _vrij[id]
	if w is Callable: w.call()
	elif w is Array: zeg(w[(_bezocht[id] - 1) % w.size()])
	else: zeg(w)

## Wacht op een tik op een dier of een ding. Blijft het stil, dan eerst een gebaar (het gloeit), dan de hints.
func tik(wat: String, hints: Array = [], gebaar := Callable()) -> void:
	if gestopt or not op_plek(): return
	_wacht = {"soort": "tik", "wat": wat}
	_getikt = ""
	if wereld.dier(wat) != null: wereld.dier(wat).zet_wolk(true)
	else:
		wereld.gegevens["tikbaar"] = wereld.gegevens.get("tikbaar", []) + [wat]
		wereld.maak_tikbaar()
	var nr := 0
	while not gestopt and _getikt != wat:
		if await tot(func() -> bool: return _getikt == wat, HINT_S if nr > 0 else 6.0): break
		if gestopt: return
		if gebaar.is_valid(): gebaar.call()
		tik_voor(wat)
		if wereld.dier(wat) == null: wereld.gloei([wat])
		else: wereld.dier(wat).doe("wuif", 1000)
		if nr > 0 and nr - 1 < hints.size(): await zeg(hints[nr - 1])
		nr += 1
	if gestopt or not op_plek(): return
	if wereld.dier(wat) != null: wereld.dier(wat).zet_wolk(false)
	wereld.gloei([])
	_wacht = {"soort": "", "wat": ""}
	hoor("kies")

# ------------------------------------------------------------------ lezen, over de plek heen

## Een stuk (id uit verhaal/stukken.json, of een eigen stuk). Het kind leest zolang het wil, en legt het dan weg.
func lees(id: String, stuk := {}) -> void:
	if gestopt: return
	var was := _wacht                                            # wie tijdens het rondkijken iets leest, kijkt daarna weer verder
	_wacht = {"soort": "lees", "wat": id}
	hoor("papier")
	await Hoofd.nu.vraag("lees", {"id": id, "stuk": stuk})
	if stuk.is_empty(): Staat.heeft_gelezen(id)
	_wacht = was

## De eerste letters van een stuk: langs de kantlijn vegen (schermen/kantlijn/kantlijn.gd).
func kantlijn(id: String, zin: String, zegt := "", stil := false) -> void:
	if gestopt: return
	_wacht = {"soort": "lees", "wat": id}
	hoor("papier")
	await Hoofd.nu.vraag("kantlijn", {"id": id, "zin": zin, "zegt": zegt, "stil": stil})
	Staat.heeft_gelezen(id)
	_wacht = {"soort": "", "wat": ""}

# ------------------------------------------------------------------ het bureau

## Alles wat je tot en met dit hoofdstuk gelezen hebt mag in de krant: het nieuwe vooraan, de rest in de la.
## In verhaal 3 zijn het er te veel: dan alleen wat er nieuw is, en de oude stukken waar je nog iets aan hebt.
const OUD3 := ["friet", "siem_blad", "pogingen", "havenboek", "havenboek31"]
static func stukken_tot(hoofdstuk: int) -> Array:
	var alle := Vel.stukken()
	var uit: Array = []
	for h in range(hoofdstuk, 10 if hoofdstuk > 10 else 0, -1): uit += alle.keys().filter(func(id: String) -> bool: return int(alle[id]["hoofdstuk"]) == h)
	return uit + (OUD3 if hoofdstuk > 10 else [])

var _gebeurd: Array = []
func bureau(gegevens: Dictionary) -> Scherm:
	if gestopt: return null
	wereld = null
	_gebeurd = []
	tafel = await Hoofd.nu.ga("krant", gegevens)
	tafel.gebeurd.connect(func(wat: String, waarde: Variant) -> void:
		_gebeurd.append([wat, waarde])
		if wat == "open" and waarde != "krant": Staat.heeft_gelezen(waarde))
	return tafel

## Wacht tot er iets gebeurt aan het bureau: tot(["geknipt"]) -> waarde. `hints` = [[na zoveel tellen, wat te wijzen, of een zin], ...]
func gebeurt(wat: Array, hints: Array = [], klopt := Callable()) -> Variant:
	var vanaf := _gebeurd.size()
	var mijn := {"soort": "bureau", "wat": "|".join(PackedStringArray(wat))}
	_wacht = mijn
	var nr := 0
	var t := 0.0
	var uit := [null, false]
	while not gestopt and op_bureau() and not uit[1]:
		await get_tree().process_frame
		t += get_process_delta_time() if not Hoofd.rust else 0.5
		while vanaf < _gebeurd.size():
			var g: Array = _gebeurd[vanaf]
			vanaf += 1
			t = 0.0
			if g[0] in wat and (not klopt.is_valid() or klopt.call(g[1])):
				uit = [g[1], true]
				break
		if not uit[1] and op_bureau() and nr < hints.size() and t > float(hints[nr][0]):
			var h: String = hints[nr][1]
			if h.begins_with("voor:"): tafel.doe_voor(h.trim_prefix("voor:"))
			elif Zinnen.alle().has(h): tafel.zeg(h)
			else: tafel.wijs(h)
			nr += 1
			t = 0.0
		elif not uit[1] and op_bureau() and nr >= hints.size() and t > 14.0 and not Hoofd.rust:      # de hints zijn op en het blijft stil: de hand doet het nog eens voor, zo lang als het duurt
			var voor := hints.filter(func(q: Array) -> bool: return str(q[1]).begins_with("voor:"))
			if not voor.is_empty(): tafel.doe_voor(str(voor[-1][1]).trim_prefix("voor:"))
			else: tafel.doe_wat_nu()                                  # er was geen gebaar bij de aanwijzingen (hoofdstuk 2 en verder): dan wat er nu het eerst te doen is
			t = 0.0
	if is_same(_wacht, mijn): _wacht = {"soort": "", "wat": ""}      # wie ernaast meeloopt (de hints) mag niet wissen waar het verhaal intussen op wacht
	if op_bureau(): tafel.wijs("")
	return uit[0]

## Wacht tot er gedrukt is, en bewaart de krant.
func druk(bij: String, hints: Array = []) -> Dictionary:
	var k: Variant = await gebeurt(["gedrukt"], hints)
	if gestopt or k == null: return {}
	if int(k["uitslag"].get("verhaal", 1)) == 2 and k["uitslag"]["soort2"] == "vraag" and ["knoop", "knopen", "losgeslagen", "schuld"].any(func(w: String) -> bool: return w in k["uitslag"]["woorden"]): Staat.onthoud("knoop_gevraagd", true)
	Staat.druk(k, bij)
	return k

# ------------------------------------------------------------------ de volgende ochtend

## De krant valt op de mat, en daar is de stad: zoals jouw kop hem maakte. Het kind kijkt rond tot het verder wil.
func ochtend(krant: Dictionary, knop := "verder") -> void:
	if gestopt: return
	if int(krant["uitslag"].get("verhaal", 1)) == 2:             # de broers: uit het raam, over de brug
		await BrugOchtend.speel(self, krant, knop)
		return
	if int(krant["uitslag"].get("verhaal", 1)) == 3:
		await Ochtend3.speel(self, krant, knop)
		return
	var t := Tafereel.van(krant, nummer)
	await begin(t.plek(), t.gegevens(), func() -> void: t.zet_klaar(self))
	stap("ochtend_" + str(krant["uitslag"]["tafereel"]))
	if not op_plek(): return
	await KrantVal.laat(_boven, krant, self)
	if op_plek() and not krant.get("stil", false): paneel.leg_krant(krant)
	t.leef(self)
	await rondkijken(knop, t.hints())

## Het kind tikt op wie het wil. De knop om verder te gaan komt als het er twee gehoord heeft, of na een tijdje.
func rondkijken(knop := "verder", hints: Array = [], minstens := 2) -> void:
	if not op_plek(): return
	_wacht = {"soort": "kijk", "wat": ""}
	_bezocht = {}
	_verder = false
	var er := false
	var s := 0.0
	var nr := 0
	while not gestopt and op_plek():
		await get_tree().process_frame
		s += get_process_delta_time() if not Hoofd.rust else 0.5
		if not er and (_bezocht.size() >= mini(minstens, _vrij.size()) and _spreekt == "" or s > 26.0):
			er = true
			_verder = false
			paneel.verder(knop)
		if er and _verder and _spreekt == "": break
		if er and _verder: _verder = false
		if s > 7.0 + nr * 9.0 and _bezocht.size() < 2 and nr < _vrij.size():      # blijft het stil, dan zwaait er iemand die je nog niet gehoord hebt
			var over := _vrij.keys().filter(func(q: String) -> bool: return not _bezocht.has(q))
			if not over.is_empty(): wijs(over[0])
			nr += 1
	_wacht = {"soort": "", "wat": ""}
	if op_plek():
		paneel.verder("")
		paneel.stil()

# ------------------------------------------------------------------ de draad

## Het prikbord: twee knipsels die niet allebei waar kunnen zijn verbinden (schermen/draad/draad.gd). Geeft de vragen die het kind vond.
var bord: Scherm
func draad(gegevens: Dictionary, zin := "") -> Array:
	if gestopt: return []
	wereld = null
	tafel = null
	bord = await Hoofd.nu.ga("draad", gegevens)
	_wacht = {"soort": "draad", "wat": ""}
	var uit := [null]
	bord.gereed.connect(func(p: Array) -> void: uit[0] = p)
	if zin != "": bord.zeg(zin)
	await tot(func() -> bool: return uit[0] != null or not is_instance_valid(bord) or not bord.is_inside_tree())
	_wacht = {"soort": "", "wat": ""}
	return uit[0] if uit[0] != null else []

# ------------------------------------------------------------------ het eind

func klaar() -> void:
	if gestopt: return
	stap("klaar")
	if int(Staat.gegevens["deel_van"]) == nummer:                 # uit: de volgende keer begint het weer vooraan
		Staat.gegevens["deel_van"] = 0
		Staat.gegevens["deel"] = 0
	Staat.uit(nummer)
	hoor("einde")
	await pauze(0.8)
	if gestopt: return
	Hoofd.nu.naar_titel()
