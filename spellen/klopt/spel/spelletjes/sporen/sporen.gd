# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://spelletjes/basis.gd"
## Valse sporen. Het kind trekt met zijn vinger een spoor door de sneeuw (welk pootje, hoe grote stappen, een slepende staart) en schrijft erbij wie het was, met losse woorden.
## Haak fluistert wie de getuige moet geloven ("een kip met laarzen, die moest dansen"); dat hoeft niet, maar dan weet je waar je het voor doet.
## Dan komt er een getuige langs. Die kijkt goed, gelooft alles wat hij ziet, en denkt na: grote poten, kleine stapjes, en er staat "een eend". Dus tekent hij een eend met berenpoten.
## En die loopt daarna echt over het plein, precies over jouw spoor. Wie je eerder maakte sluit achteraan: zo wordt de optocht elke keer langer.
const Loper := preload("res://spelletjes/sporen/loper.gd")
const Tekstvel := preload("res://spelletjes/tekstvel.gd")
const Plekje := preload("res://spelletjes/plekje.gd")
const VEL := "figuur/beeld"
const POTEN: Array[String] = ["beer", "eend", "hoef", "kat", "vogel", "laars"]
const STAP := [10.0, 19.0, 38.0]
const WIE := [["eend", "een eend"], ["geit@cafe", "Geit"], ["reiger@ketting", "de burgemeester"], ["kip", "een kip"], ["bever", "Bever"], ["meeuw", "een meeuw"]]
const HOE := [["haast", "haast had"], ["tas", "een zware tas droeg"], ["achteruit", "achteruit liep"], ["stiekem", "stiekem deed"], ["dans", "moest dansen"]]
const GETUIGEN: Array[String] = ["ekster", "meeuw", "bever", "geit@cafe"]
const VAN := {"beer": ["Grote poten, met nagels. Een beer dus.", "berenpoten"], "eend": ["Platte poten, met vliezen ertussen.", "eendenpoten"], "hoef": ["Hoefjes. Netjes gepoetst.", "hoefjes"], "kat": ["Zachte ronde pootjes.", "kattenpootjes"], "vogel": ["Dunne tenen, net takjes.", "vogelpoten"], "laars": ["Laarzen! Maat veertig.", "laarzen"]}
const STAPNAAM: Array[String] = ["klein", "gewoon", "groot"]
const STAARTNAAM: Array[String] = ["geen", "dun", "plat"]
## Wiens poten het zelf zijn: die vraagt Haak nooit, want dat is geen grap.
const EIGEN := {"eend": "eend", "geit@cafe": "hoef", "reiger@ketting": "vogel", "kip": "vogel", "bever": "beer", "meeuw": "eend"}
const LANG := {0: "korte beentjes", 2: "lange benen"}
const SLEEPT := {1: "een dunne staart", 2: "een platte staart"}
const HAAK := "ekster"
const GEFOPT: Array[String] = ["(Gefopt! %s gelooft het echt.)", "(Gefopt. En wij weten van niets.)", "(Kijk. %s vertelt het nu aan iedereen.)", "(Gefopt! Ik geloofde het zelf bijna.)"]
const VERTREK := Vector2(-30, 300)
const VEL_GETUIGE := Rect2(78, 152, 184, 184)      ## hierop tekent de getuige wie hij bedacht, in pixels van het plein

var fase := "stempel"                       ## stempel, briefje, getuige, tekening, loopt
var poot := "beer"
var stap := 1
var staart := 0
var wie := ""
var hoe := ""
var lijnen: Array = []                      ## elke veeg is een rij punten, in pixels van het plein
var stempels: Array = []                    ## [plek, beeldje, pootje, hoeveelste langs het spoor]
var getuige := ""
var _veeg: Array = []
var _rest := 0.0
var _om := false
var _tafel := Control.new()
var _plein: Node2D
var _grond := Node2D.new()
var _man: Node2D
var _loper: Node2D
var _schets: Node2D
var _zegt := Tekstvel.new()
var _haak := Tekstvel.new()                 ## bovenin: wat Haak fluistert
var _fluister := ""
var wens := {}                              ## wie de getuige moet geloven: wie, poot, hoe, en later ook lang en staart
var _mis := 0                               ## zo vaak werd het iemand anders; na twee keer verzint Haak iets nieuws
var _gelukt := false
var _stoet: Array = []                      ## wie er achteraan lopen
var _bibber := {}
var _haast := false                         ## er is getikt terwijl hij loopt: dan loopt hij door
var _vakken: Array = []
var _onder := 0.0
var _beurt := 0
var _regel := ""
var _klaar := knop("klaar", "Briefje erbij", "", 19)
var _weg := knop("veeg_weg", "Nieuwe sneeuw", "Zacht", 16)
var _zet := knop("zet_neer", "Zet het neer", "", 20)
var _nog := knop("nog_een", "Nog een spoor", "", 20)
var _papier := 0.0
var _af := 999.0                            ## tot zover zijn de stempels te zien als de loper ze opnieuw maakt

func opzet(_g: Dictionary) -> void:
	_tafel.z_index = -4060
	_tafel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tafel.draw.connect(func() -> void:
		_tafel.draw_rect(Rect2(Vector2.ZERO, size), Color("a9bde2"))
		_tafel.draw_rect(Rect2(0, _onder, size.x, size.y), Color("8a5f43"))
		_tafel.draw_rect(Rect2(0, _onder, size.x, 4), Color("5f3f33")))
	add_child(_tafel)
	_plein = Plekje.maak("praatplein", ["zeil", "typemachine", "kaartjes", "mussen", "fontein", "stoelen", "vast_5"])
	(_plein.get_child(0) as Sprite2D).texture = load("res://spelletjes/sporen/sneeuw.png")
	toneel.add_child(_plein)
	_grond.z_index = 3
	_grond.draw.connect(_teken_grond)
	_plein.add_child(_grond)
	add_child(_zegt)
	add_child(_haak)
	for b: Button in [_klaar, _weg, _zet, _nog]:
		b.z_index = 60
		b.hide()
		add_child(b)
	_klaar.pressed.connect(_naar_briefje)
	_weg.pressed.connect(_leeg)
	_zet.pressed.connect(_komt_langs)
	_nog.pressed.connect(opnieuw)
	opnieuw()

func opnieuw() -> void:
	_beurt += 1
	fase = "stempel"
	wie = ""
	hoe = ""
	_regel = ""
	_af = 999.0
	for n: Variant in [_man, _loper, _schets] + _stoet: if n != null and is_instance_valid(n): n.queue_free()
	_stoet.clear()
	if wens.is_empty() or _gelukt or _mis >= 2: _nieuwe_wens()
	_fluister = _wens_zin()
	_man = null
	_loper = null
	_schets = null
	_leeg()
	_leg()

## Steeds iets meer om te lezen: eerst wiens poten, dan ook hoe lang zijn benen zijn, dan ook zijn staart.
func _nieuwe_wens() -> void:
	var n := int(bewaard("gefopt", 0))
	var was := wens
	_gelukt = false
	_mis = 0
	for poging in 40:
		wens = {"wie": WIE[randi() % WIE.size()][0], "poot": POTEN[randi() % POTEN.size()], "hoe": HOE[randi() % HOE.size()][0]}
		if EIGEN[wens["wie"]] != wens["poot"] and wens["wie"] != was.get("wie", "") and wens["poot"] != was.get("poot", ""): break
	if n == 0: wens = {"wie": "eend", "poot": "beer", "hoe": "haast"}            # de eerste keer staat de berenpoot al klaar
	if n >= 1: wens["lang"] = [0, 2][randi() % 2]
	if n >= 3: wens["staart"] = 1 + randi() % 2

static func _naam_van(rij: Array, id: String) -> String: return rij.filter(func(q: Array) -> bool: return q[0] == id)[0][1]
func _wens_zin() -> String:
	var k: Array = [VAN[wens["poot"]][1]]
	if wens.has("lang"): k.append(LANG[wens["lang"]])
	if wens.has("staart"): k.append(SLEEPT[wens["staart"]])
	var wat := "%s met %s" % [_naam_van(WIE, wens["wie"]), k[0] if k.size() < 2 else ", ".join(k.slice(0, -1)) + " en " + k[-1]]
	var deed := _naam_van(HOE, wens["hoe"])
	if int(bewaard("gefopt", 0)) == 0: return "(Zo komt er iemand langs. Fop hem! Hij moet denken: dit was %s, die %s.)" % [wat, deed]
	return "(En nu: %s, die %s.)" % [wat, deed]

## Wat is er anders dan Haak vroeg? "" = niets.
func _anders(m: Dictionary) -> String:
	if m["poot"] != wens["poot"]: return VAN[wens["poot"]][1]
	if wie != wens["wie"]: return _naam_van(WIE, wens["wie"])
	if wens.has("lang") and m["lang"] != wens["lang"]: return LANG[wens["lang"]] + (", met kleine stappen" if wens["lang"] == 0 else ", met grote stappen")
	if wens.has("staart") and m["staart"] != wens["staart"]: return SLEEPT[wens["staart"]]
	if hoe != wens["hoe"]: return "iemand die " + _naam_van(HOE, wens["hoe"])
	return ""

func _leeg() -> void:
	lijnen.clear()
	stempels.clear()
	_om = false
	Geluid.speel("poef", -8.0)
	_ververs()

func _ververs() -> void:
	_klaar.visible = fase == "stempel" and stempels.size() >= 4
	_weg.visible = fase == "stempel" and not stempels.is_empty()
	_zet.visible = fase == "briefje" and wie != "" and hoe != ""
	_nog.visible = fase == "loopt" and _loper != null
	_grond.queue_redraw()
	queue_redraw()

# ------------------------------------------------------------------ waar alles staat

func leg() -> void:
	var v := veilig()
	_tafel.size = size
	var breed := minf(v.size.x - 16.0, 560.0)
	var x := v.position.x + (v.size.x - breed) * 0.5
	var woorden := _woorden(x, breed) if fase == "briefje" else []
	var hoog: float = 158.0 if fase == "stempel" else 118.0
	if fase == "briefje": hoog = woorden[-1][2].end.y + 12.0
	elif fase != "stempel" and _regel != "": hoog = maxf(118.0, _zegt.zet([_regel], breed, 19 if not ruim() else 21, getuige) + 20.0)
	var y := v.end.y - hoog
	_onder = y
	schaal = size.x / 270.0
	toneel.scale = Vector2(schaal, schaal)
	toneel.position = Vector2(0, y - 360.0 * schaal)
	for b: Button in [_klaar, _weg, _zet, _nog]: b.reset_size()
	_haak.visible = _fluister != ""
	var top := v.position.y + 5.0
	if _fluister != "":
		_haak.zet([_fluister], breed - 52.0, 17 if not ruim() else 20, HAAK)
		_haak.position = Vector2(x + 52.0, top)
		top += _haak.size.y + 6.0
	_klaar.position = Vector2(x + breed - _klaar.size.x, top)              # bovenin: onderaan lagen ze over de sneeuw, en dan deed een veeg niets
	_weg.position = Vector2(x, maxf(top, v.position.y + 57.0))
	_zet.position = Vector2(x + breed - _zet.size.x, y - _zet.size.y - 8.0)
	_nog.position = Vector2(x + breed - _nog.size.x, top)
	_vakken.clear()
	if fase == "stempel":
		for i in POTEN.size(): _vakken.append(["poot", POTEN[i], Rect2(x + i * breed / 6.0, y + 7.0, breed / 6.0, 62.0)])
		for i in 3: _vakken.append(["stap", i, Rect2(x + i * breed / 6.0, y + 90.0, breed / 6.0, 62.0)])
		for i in 3: _vakken.append(["staart", i, Rect2(x + (i + 3) * breed / 6.0, y + 90.0, breed / 6.0, 62.0)])
	for q: Array in woorden: _vakken.append([q[0], q[1], Rect2(q[2].position + Vector2(0, y), q[2].size), q[3]])
	_zegt.visible = _regel != ""
	if _regel != "": _zegt.position = Vector2(x, y + 9.0)
	_tafel.queue_redraw()
	_ververs()

## De losse woorden, in rijen onder de zin; de hoogte telt vanaf de bovenkant van de tafel.
func _woorden(x: float, breed: float) -> Array:
	var uit: Array = []
	var px := x
	var py := ZIN_H + 18.0
	for q: Array in WIE.map(func(w: Array) -> Array: return ["wie", w[0], w[1]]) + [[]] + HOE.map(func(w: Array) -> Array: return ["hoe", w[0], w[1]]):
		if q.is_empty():
			px = x
			py += 53.0
			continue
		var b := Stijl.LEES.get_string_size(q[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 20.0
		if px + b > x + breed:
			px = x
			py += 46.0
		uit.append([q[0], q[1], Rect2(px, py, b, 44.0), q[2]])
		px += b + 4.0
	return uit
const ZIN_H := 64.0
const MEEST := 260                          ## zoveel afdrukken passen er: met kleine stappen is dat een veeg of twaalf

# ------------------------------------------------------------------ stempelen

func _neer(p: Vector2) -> void:
	for q: Array in _vakken: if q[2].has_point(p):
		match str(q[0]):
			"poot": poot = q[1]
			"stap": stap = q[1]
			"staart": staart = q[1]
			"wie": wie = q[1]
			"hoe": hoe = q[1]
		Geluid.speel("plop_los" if fase == "stempel" else "papier", -7.0)
		_ververs()
		return
	for l: Variant in [_loper] + _stoet: if l != null and is_instance_valid(l) and l.visible and op_toneel(p).distance_to(l.position + Vector2(0, -28)) < 26.0:        # hij springt van schrik, en loopt weer door
		l.hup = 1.0
		Geluid.speel("boing", -6.0)
		return
	if fase != "stempel" and schrik_op(p, [_man]) == null and fase == "loopt": _haast = true
	_van_tafel = fase == "stempel" and p.y > _onder
	if fase == "stempel" and not _van_tafel: _begin_veeg(p)

var _van_tafel := false                     ## de veeg begon op de tafel, naast een knopje: hij telt zodra hij in de sneeuw komt
func _begin_veeg(p: Vector2) -> void:
	_van_tafel = false
	_veeg = [_klem(op_toneel(p))]
	lijnen.append({"p": _veeg, "staart": staart})
	_rest = STAP[stap] * 0.5

func _klem(q: Vector2) -> Vector2:
	# niet over de huizen: het veld begint onder de lijn van de gevels
	var boven := 236.0 - q.x * 0.26 if q.x < 118.0 else 196.0 - (q.x - 118.0) * 0.2 if q.x < 160.0 else 170.0 + (q.x - 160.0) * 0.32
	return Vector2(clampf(q.x, 4.0, 266.0), clampf(q.y, boven + 8.0, 352.0))

func _sleep(p: Vector2) -> void:
	if fase == "stempel" and _van_tafel and p.y <= _onder: _begin_veeg(p)
	if fase != "stempel" or _veeg.is_empty(): return
	var q := _klem(op_toneel(p))
	var van: Vector2 = _veeg[-1]
	var d := q - van
	if d.length() < 2.0: return
	var gelopen := 0.0
	while _rest + gelopen <= d.length() and stempels.size() < MEEST:
		gelopen += _rest
		_stempel(van + d.normalized() * gelopen, d)
		_rest = STAP[stap]
	_rest -= d.length() - gelopen
	_veeg.append(q)
	_ververs()

func _stempel(w: Vector2, d: Vector2) -> void:
	_om = not _om
	var opzij := d.normalized().orthogonal() * (4.5 if poot in ["beer", "laars", "eend"] else 3.2) * (1.0 if _om else -1.0)
	stempels.append([w + opzij * Vector2(1, 0.8), posmod(roundi(rad_to_deg(d.angle() + PI * 0.5) / 22.5), 16), poot, stempels.size()])
	Geluid.speel("stap_gras", -9.0)

func _los(_p: Vector2) -> void:
	if fase == "stempel" and not _veeg.is_empty() and _veeg.size() < 2 and lijnen[-1]["p"].size() < 2:            # een tik: een losse poot
		_stempel(_veeg[0], Vector2(0, -1) if stempels.is_empty() else _veeg[0] - stempels[-1][0])
	_veeg = []
	_van_tafel = false
	if fase == "stempel" and stempels.size() >= MEEST: Geluid.speel("boing", -8.0)      # het plein is vol
	_ververs()

func _hint(_nr: int) -> void:
	if not fase in ["stempel", "briefje"]: return
	Geluid.speel("hint", -10.0)
	_haak.wijs(0)
	get_tree().create_timer(2.5).timeout.connect(func() -> void: if is_inside_tree(): _haak.wijs(-1))
	_bibber.clear()
	if fase == "briefje":
		for k: String in ["wie", "hoe"]: if get(k) != wens[k]: _bibber["%s_%s" % [k, wens[k]]] = t + 2.0
		if _zet.visible: _bibber["zet"] = t + 2.0
	elif stempels.size() >= 4: _bibber["klaar"] = t + 2.0
	else:
		_wijst = t
		for k: String in ["poot", "lang", "staart"]: if wens.has(k) and get("stap" if k == "lang" else k) != wens[k]: _bibber["%s_%s" % ["stap" if k == "lang" else k, wens[k]]] = t + 2.0
var _wijst := -9.0

func _naar_briefje() -> void:
	fase = "briefje"
	_bibber.clear()
	Geluid.speel("papier")
	_leg()

func terug() -> bool:
	if fase != "stempel":
		opnieuw()
		return true
	klaar.emit({})
	return true

# ------------------------------------------------------------------ er komt iemand langs

func _lengte() -> float:
	var som := 0.0
	for l: Dictionary in lijnen: for i in range(1, l["p"].size()): som += l["p"][i - 1].distance_to(l["p"][i])
	return som

## Wat er echt in de sneeuw staat: gemeten, niet onthouden.
func _gemeten() -> Dictionary:
	var som := 0.0
	var n := 0
	var bocht := 0.0
	for i in range(1, stempels.size()):
		var d: float = stempels[i][0].distance_to(stempels[i - 1][0])
		if d < 70.0:
			som += d
			n += 1
	for l: Dictionary in lijnen:
		var p: Array = l["p"]
		for i in range(8, p.size() - 8, 8): bocht += absf((p[i] - p[i - 8]).angle_to(p[i + 8 if i + 8 < p.size() else -1] - p[i]))
	var tel := {}
	for s: Array in stempels: tel[s[2]] = tel.get(s[2], 0) + 1
	var meest := "beer"
	for k: String in tel: if tel[k] > tel.get(meest, 0): meest = k
	var gem := som / maxi(n, 1)
	return {"poot": meest, "soorten": tel.size(), "lang": 0 if gem < 15.0 else 1 if gem < 29.0 else 2, "bocht": bocht, "sprong": lijnen.filter(func(l: Dictionary) -> bool: return l["p"].size() > 1).size() - 1, "staart": lijnen.map(func(l: Dictionary) -> int: return l["staart"]).max() if not lijnen.is_empty() else 0}

func _komt_langs() -> void:
	_beurt += 1
	var nr := _beurt
	var m := _gemeten()
	var naam: String = WIE.filter(func(q: Array) -> bool: return q[0] == wie)[0][1]
	var deed: String = HOE.filter(func(q: Array) -> bool: return q[0] == hoe)[0][1]
	var wat := GETUIGEN.filter(func(g: String) -> bool: return g != wie)
	wat = wat.filter(func(g: String) -> bool: return g != getuige and g != HAAK)      # Haak fluistert al; en steeds een ander
	getuige = wat[randi() % wat.size()]
	fase = "getuige"
	_fluister = ""
	_leg()
	Geluid.speel("bord_neer")
	_man = DierScript.maak(_plein.plek, "getuige", getuige, Platen.van_plek(_plein.plek, VERTREK), 0)
	_plein.add_child(_man)
	await _man.ga(PackedVector2Array([Platen.van_plek(_plein.plek, Vector2(44, 322))]))
	if nr != _beurt or not is_inside_tree(): return
	var z: Array = [VAN[m["poot"]][0] if m["soorten"] < 3 else "Wat een poten! En allemaal anders."]
	z.append(["Kleine stapjes. Korte beentjes, denk ik.", "Gewone stappen. Dat zegt niks. Verdacht.", "Wat een stappen! Die heeft benen als stelten."][m["lang"]])
	if m["staart"] > 0: z.append(["", "Er sleepte een staartje achteraan.", "En er sleepte iets plats en zwaars achteraan."][m["staart"]])
	elif m["sprong"] > 0: z.append("Hier houdt het op, en daar gaat het verder. Hij kan dus springen.")
	elif m["bocht"] > 5.0: z.append("Hij liep rondjes. Hij was iets kwijt, of hij was duizelig.")
	z.append("En hier staat het gewoon: het was %s." % naam)
	for q: String in z:
		_zeg(q)
		if not await lees(leestijd(q)) or nr != _beurt: return
	# en hij tekent wat hij bedacht
	fase = "tekening"
	_schets = Loper.new()
	_stel_in(_schets, m)
	_schets.z_index = 4001
	_schets.position = Vector2(VEL_GETUIGE.get_center().x, VEL_GETUIGE.end.y - 15.0)
	_schets.scale = Vector2(2, 2)                                            # groot: hier gaat het om
	_plein.add_child(_schets)
	_papier = 0.0
	_schets.modulate = Color(0.78, 0.76, 0.9, 0.0)
	create_tween().tween_property(self, "_papier", 1.0, 2.2 if not Hoofd.rust else 0.0)
	create_tween().tween_property(_schets, "modulate:a", 1.0, 2.2 if not Hoofd.rust else 0.0)
	for i in 3: get_tree().create_timer(i * 0.7).timeout.connect(func() -> void: if nr == _beurt and is_inside_tree(): Geluid.speel("stift_%d" % (i + 1), -3.0))      # je hoort hem tekenen
	var zo := "Dus het was zo iemand: %s met %s%s, die %s." % [naam, VAN[m["poot"]][1], ["", "", " en lange benen"][m["lang"]], deed]
	_zeg(zo)
	if not await lees(leestijd(zo) + 1.5) or nr != _beurt: return
	_schets.queue_free()
	_schets = null
	_papier = 0.0
	await _laat_lopen(m, nr)

func _zeg(z: String) -> void:
	_regel = z if getuige != "ekster" else "(%s)" % z
	_man.doe("praat", 1500)
	_zegt.praat = true
	_zegt.verder = fase != "loopt"
	_leg()

func _stel_in(l: Node2D, m: Dictionary) -> void:
	l.wie = wie
	l.poot = m["poot"]
	l.lang = m["lang"]
	l.hoe = hoe
	l.staart = m["staart"]

## Hij loopt precies over jouw spoor, en zet het opnieuw.
func _laat_lopen(m: Dictionary, nr: int) -> void:
	fase = "loopt"
	_man.doe("schrik", 900)
	_zeg({"haast": "Daar is hij! En weg is hij weer!", "tas": "Daar is hij! Wat zou er in die tas zitten?", "achteruit": "Daar is hij! Of gaat hij net weg?", "stiekem": "Sst. Daar is hij. Doe of je niets ziet.", "dans": "Daar is hij! Op de maat!"}[hoe].replace(" hij", " ze" if wie in ["geit@cafe", "bever", "kip"] else " hij"))
	var ander := _anders(m)                                                 # wat Haak ervan vindt staat nu al vast: ook wie meteen "Nog een spoor" tikt is verder
	_gelukt = ander == ""
	if not _gelukt: _mis += 1
	var gefopt := int(bewaard("gefopt", 0))
	if _gelukt: bewaar("gefopt", gefopt + 1)
	_loper = Loper.new()
	_stel_in(_loper, m)
	_plein.add_child(_loper)
	_ververs()
	var snel: float = {"haast": 96.0, "tas": 26.0, "stiekem": 24.0}.get(hoe, 44.0) * [0.75, 1.0, 1.45][m["lang"]]
	var gezet := 0
	_af = 0.0
	for l: Dictionary in lijnen:
		var p: Array = l["p"]
		if p.size() < 2: continue
		_loper.position = p[0]
		_loper.loopt = true
		for i in range(1, p.size()):
			while _loper.position.distance_to(p[i]) > 0.6:
				await get_tree().process_frame
				if nr != _beurt or not is_inside_tree(): return
				_stap_naar(_loper, p[i], snel * (1.0 if not _haast else 3.0) * minf(get_process_delta_time(), 0.05))
			while gezet < stempels.size() and stempels[gezet][0].distance_to(_loper.position) < 14.0:
				gezet += 1
				_af = gezet
				Geluid.speel("stap_gras", -12.0)
			_grond.queue_redraw()
	_af = 999.0
	_haast = false
	_grond.queue_redraw()
	_loper.loopt = false
	_zeg("Zie je wel. Ik zei het toch.")
	_man.doe("blij", 1200)
	var rij: Array = bewaard("sporen", []).duplicate()
	var eerder: Array = rij.slice(-4)
	rij.append([wie, m["poot"], m["lang"], hoe, m["staart"]])
	bewaar("sporen", rij.slice(-8))
	if not await lees(1.8) or nr != _beurt: return
	if _gelukt:
		_fluister = GEFOPT[gefopt % GEFOPT.size()].replace("%s", "Hij" if getuige == "meeuw" else "Ze")      # Geit en Bever zijn een zij
		Geluid.speel("gelukt", -3.0)
		get_tree().create_timer(0.9).timeout.connect(func() -> void: if nr == _beurt and is_inside_tree(): Geluid.speel("giechel_1", -4.0))
	else:
		_fluister = "(Ik bedoelde %s. Maar deze is ook mooi.)" % ander
		Geluid.speel("plop", -6.0)
	_leg()
	await _optocht(nr, snel, eerder)

func _stap_naar(l: Node2D, naar: Vector2, ver: float) -> void:
	var d := naar - l.position
	if absf(d.x) > 0.8: l.kijkt = (1 if d.x > 0.0 else -1) * (-1 if l.hoe == "achteruit" else 1)
	l.position = l.position.move_toward(naar, ver)
	l.gang += ver / maxf(8.0, STAP[l.lang])
	l.z_index = _plein.laag_van(l.position)

## Iedereen die je eerder maakte sluit achter hem aan, over hetzelfde spoor.
func _optocht(nr: int, snel: float, eerder: Array) -> void:
	var weg: Array = []                                                     # [punt, zo ver langs het spoor, hier begint een nieuwe veeg]
	var som := 0.0
	for l: Dictionary in lijnen: if l["p"].size() > 1: for i in l["p"].size():
		if i > 0: som += l["p"][i - 1].distance_to(l["p"][i])
		weg.append([l["p"][i], som, i == 0])
	if weg.size() < 2: return
	for k: Array in eerder:
		if k.size() < 5 or not Loper.LIJF.has(k[0]): continue
		var l := Loper.new()
		l.wie = k[0]
		l.poot = k[1]
		l.lang = int(k[2])
		l.hoe = k[3]
		l.staart = int(k[4])
		l.hide()
		_plein.add_child(l)
		_stoet.push_front(l)                                                  # de nieuwste loopt vooraan
	if not await lees(1.6) or nr != _beurt: return
	if not _stoet.is_empty(): _zeg("Daar komt er nog een! Het is een optocht!" if _stoet.size() == 1 else "Daar komt de rest! Het is een optocht!")
	var alle: Array = [_loper] + _stoet
	var tussen := 34.0
	while nr == _beurt and is_inside_tree():
		var s := 0.0
		while s < som + tussen * alle.size():
			await get_tree().process_frame
			if nr != _beurt or not is_inside_tree(): return
			var ver := clampf(snel, 34.0, 60.0) * minf(get_process_delta_time(), 0.05)
			s += ver
			for i in alle.size():
				var op := s - i * tussen
				alle[i].visible = op >= 0.0 and op <= som
				alle[i].loopt = alle[i].visible
				if not alle[i].visible: continue
				for j in range(1, weg.size()): if weg[j][1] >= op and not weg[j][2]:
					var naar: Vector2 = weg[j - 1][0].lerp(weg[j][0], (op - weg[j - 1][1]) / maxf(0.01, weg[j][1] - weg[j - 1][1]))
					if alle[i].position.distance_to(naar) > 24.0: alle[i].position = naar - Vector2(0.1, 0)      # naar de volgende veeg springt hij
					_stap_naar(alle[i], naar, ver * 2.0)
					break
		if not await wacht(0.8) or nr != _beurt: return

func _tel(_dt: float) -> void:
	for k: String in ["zet", "klaar"]: (_zet if k == "zet" else _klaar).rotation = sin(t * 30.0) * 0.03 if _bibber.get(k, 0.0) > t else 0.0
	if fase == "stempel" or fase == "tekening" or t - _wijst < 4.0:
		_grond.queue_redraw()
		queue_redraw()

# ------------------------------------------------------------------ tekenen

func _teken_grond() -> void:
	var d := _grond
	for l: Dictionary in lijnen:
		if l["staart"] == 0 or l["p"].size() < 2 or _af < 900.0: continue
		d.draw_polyline(PackedVector2Array(l["p"]), Color("b4c6e0"), 2.0 if l["staart"] == 1 else 9.0)
		if l["staart"] == 2: d.draw_polyline(PackedVector2Array(l["p"]), Color("c8d6ea"), 5.0)
	for s: Array in stempels: if s[3] < _af or _af >= 900.0: Vel.teken(d, VEL, "spoor/%s#%d" % [s[2], s[1]], (s[0] as Vector2).round())
	if fase == "stempel" and stempels.is_empty() and (t < 7.0 or t - _wijst < 4.0):            # een vinger doet voor hoe je een spoor trekt
		var g := fmod(t, 2.6) / 2.2
		if g < 1.0:
			for i in int(g * 7.0) + 1: Vel.teken(d, VEL, "spoor/%s#3" % poot, Vector2(60.0 + i * 22.0, 322.0 - i * 9.0 + (5.0 if i % 2 else -4.0)), Vector2.ONE, Color(1, 1, 1, 0.45))
			var p := Vector2(60.0 + g * 150.0, 326.0 - g * 60.0)
			d.draw_circle(p + Vector2(0, 8), 9.0, Color("d9a07a"))
			d.draw_circle(p + Vector2(0, 8), 7.5, Color("f7cfae"))
			d.draw_rect(Rect2(p + Vector2(-6, 8), Vector2(13, 20)), Color("f7cfae"))
	if fase in ["getuige", "tekening", "loopt"] and not stempels.is_empty():                 # het briefje staat in de sneeuw, waar het spoor begint
		var q: Vector2 = Vector2(96, 346)
		d.draw_rect(Rect2(q + Vector2(-2, -14), Vector2(4, 16)), Color("8a5f43"))
		d.draw_rect(Rect2(q + Vector2(-17, -32), Vector2(34, 20)), Color("6b5876"))
		d.draw_rect(Rect2(q + Vector2(-15, -30), Vector2(30, 16)), Color("fffaf0"))
		for i in 3: d.draw_rect(Rect2(q + Vector2(-12, -27 + i * 4), Vector2(24 - i * 5, 1)), Color("4b3f52"))
	if fase == "tekening":                                                                                 # het vel van de getuige
		var r := VEL_GETUIGE
		d.z_index = 4000
		d.draw_rect(Rect2(r.position + Vector2(3, 4), r.size), Color(0.2, 0.25, 0.4, 0.3))
		d.draw_rect(r, Color("6b5876"))
		d.draw_rect(r.grow(-2.0), Color("fffaf0"))
		for i in 16: d.draw_rect(Rect2(r.position.x + 6.0, r.position.y + 10.0 + i * 11.0, r.size.x - 12.0, 1), Color("d8e2ee"))
	else: d.z_index = 3

func _draw() -> void:
	var f := Stijl.KNOP
	if fase == "briefje":
		var v := veilig()
		var breed := minf(v.size.x - 16.0, 560.0)
		var r := Rect2(v.position.x + (v.size.x - breed) * 0.5, _onder + 9.0, breed, ZIN_H)
		draw_style_box(PixelVak.maak(Color("fffaf0"), Stijl.RAND, Vector2.ZERO, 3, 3), r)
		var mt := 19 if breed < 400.0 else 22
		var l := Stijl.LEES
		var delen: Array = [["Dit was", ""]] + _in_woorden(WIE, wie, "wie") + [["die", ""]] + _in_woorden(HOE, hoe, "hoe")
		delen[-1][0] += "."
		var x := r.position.x + 12.0
		var spatie := l.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, mt).x
		var som := 0.0
		for q: Array in delen: som += l.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, mt).x + spatie
		var yy := r.position.y + (6.0 if som > breed - 20.0 else 18.0)
		for q: Array in delen:
			var b := l.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, mt).x
			if x + b > r.end.x - 10.0:
				x = r.position.x + 12.0
				yy += 26.0
			if q[1] != "": draw_rect(Rect2(x - 2.0, yy, b + spatie, 24.0), Color("ffe493", 1.0 if not q[0].begins_with("....") else 0.5 + 0.3 * sin(t * 4.0)))
			draw_string(l, Vector2(x, yy + 18.0), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, mt, Stijl.INKT)
			x += b + spatie
	if fase == "stempel":                                                    # de onderste rij was zonder woorden niet te raden
		for q: Array in [["stappen", 1], ["staart", 4]]:
			var bv: Rect2 = _vakken[6 + q[1]][2]
			draw_string(f, Vector2(bv.get_center().x - f.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x * 0.5, bv.position.y - 5.0), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("fff3dc"))
	for q: Array in _vakken:
		var v: Rect2 = (q[2] as Rect2).grow(-2.0)
		if _bibber.get("%s_%s" % [q[0], q[1]], 0.0) > t: v.position.x += sin(t * 30.0) * 2.5
		var aan: bool = {"poot": poot, "stap": stap, "staart": staart, "wie": wie, "hoe": hoe}[q[0]] == q[1]
		draw_style_box(PixelVak.maak(Color("ffe493") if aan else Stijl.PAPIER, Stijl.RAND, Vector2.ZERO, 0 if aan else 3, 3), v)
		var c := v.get_center()
		if fase == "stempel":
			var woord: String = q[1] if q[0] == "poot" else STAPNAAM[q[1]] if q[0] == "stap" else STAARTNAAM[q[1]]
			var mt := 15 if not ruim() else 18
			while f.get_string_size(woord, HORIZONTAL_ALIGNMENT_LEFT, -1, mt).x > v.size.x - 7.0: mt -= 1
			draw_string(f, Vector2(c.x - f.get_string_size(woord, HORIZONTAL_ALIGNMENT_LEFT, -1, mt).x * 0.5, v.end.y - 9.0), woord, HORIZONTAL_ALIGNMENT_LEFT, -1, mt, Stijl.INKT)
			c.y -= 9.0
		match str(q[0]):
			"poot":
				var m := heel_px(1.7)
				Vel.teken(self, VEL, "spoor/%s#0" % q[1], c, Vector2(m, m), Color(0.72, 0.68, 0.86))
			"stap":                                  # twee afdrukken, dichtbij of ver uit elkaar
				var w: float = [6.0, 11.0, 18.0][q[1]]
				for z: float in [-1.0, 1.0]: Vel.teken(self, VEL, "spoor/kat#4", c + Vector2(z * w, -z * 4.0), Vector2.ONE, Color(0.72, 0.68, 0.86))
			"staart":
				var k := Color("8c9fc0")
				if q[1] == 0:
					draw_arc(c, 12.0, 0, TAU, 24, Color(Stijl.RAND, 0.4), 2.5)
					draw_line(c + Vector2(-8, 8), c + Vector2(8, -8), Color(Stijl.RAND, 0.4), 2.5)
				else: draw_polyline(PackedVector2Array([c + Vector2(-18, 8), c + Vector2(-6, -2), c + Vector2(6, 4), c + Vector2(18, -8)]), k, 2.5 if q[1] == 1 else 11.0)
			_: draw_string(Stijl.LEES, Vector2(v.position.x + 7.0, c.y + 6.0), q[3], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Stijl.INKT)

static func _in_woorden(rij: Array, id: String, soort: String) -> Array:
	for q: Array in rij: if q[0] == id: return Array(str(q[1]).split(" ")).map(func(w: String) -> Array: return [w, soort])
	return [["........", soort]]

# ------------------------------------------------------------------ voor de proef

func stand() -> Dictionary: return {"spel": "sporen", "fase": fase, "poot": poot, "stempels": stempels.size(), "wie": wie, "hoe": hoe, "gemeten": _gemeten() if not stempels.is_empty() else {}, "zegt": _regel, "haak": _fluister, "wens": wens}
func vlakken() -> Dictionary:
	var uit := {"veld_a": Rect2(op_scherm(Vector2(40, 330)), Vector2(4, 4)), "veld_b": Rect2(op_scherm(Vector2(236, 262)), Vector2(4, 4)), "veld_c": Rect2(op_scherm(Vector2(120, 250)), Vector2(4, 4))}
	for q: Array in _vakken: uit["%s_%s" % [q[0], q[1]]] = q[2]
	return uit
