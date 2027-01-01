# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://spelletjes/basis.gd"
## De tekening van de dader. Een getuige vertelt waar hij op leek ("oren als lepels"), het kind stelt hem samen, en dan loopt hij echt door de straat, op zijn eigen manier, en groet iedereen hem.
## Lijkt hij op wie de getuige zag, dan bekent hij. Lijkt hij er niet op, dan was hij het niet, maar hij woont vanaf nu wel in Praatum: je komt hem later weer tegen.
## Je kunt ook zelf iemand verzinnen. Dan schrijft het spel op hoe hij eruitziet.
const Figuur := preload("res://spelletjes/figuur/figuur.gd")
const B := preload("res://spelletjes/figuur/beschrijf.gd")
const Tekstvel := preload("res://spelletjes/tekstvel.gd")
const Plekje := preload("res://spelletjes/plekje.gd")
const VEL := "figuur/beeld"
const SOORTEN: Array[String] = ["lijf", "kleur", "oren", "neus", "hoed", "staart", "loop"]
const LOOPNAAM := {"sluip": "sluipt", "stamp": "stampt", "stuiter": "stuitert", "waggel": "waggelt", "glij": "glijdt", "achteruit": "achteruit"}
const AARDIG: Array[String] = ["Aardige man. Maar hij was het niet.", "Dag meneer! Nee, een ander.", "Die zag ik niet. Wel leuk om hem te leren kennen.", "Bijna. Maar niet helemaal."]
const TABNAAM := {"lijf": "vorm", "kleur": "kleur", "oren": "oren", "neus": "neus", "hoed": "hoed", "staart": "staart", "loop": "loopt"}
const STAAN := [Vector2(74, 346), Vector2(140, 322), Vector2(214, 296)]      ## twee die groeten, en de getuige

var fase := "intro"                        ## intro (de getuige in de straat), teken, straat, af
var zelf := false
var getuige := "geit@cafe"
var doel := {}
var verhaal := {}
var zaak: Array = []
var fig: Node2D
var soort := "lijf"
var _tafel := Control.new()
var _tekst := Tekstvel.new()
var _straat: Node2D
var _mensen: Array = []
var _wandelaar: Node2D
var _oud: Node2D
var _loop := knop("lopen", "Lopen!", "", 22)
var _wissel := knop("zelf", "Zelf verzinnen", "Zacht", 16)
var _teken := knop("tekenen", "Ik teken hem", "", 22)
var _nog := knop("nog_een", "Nog een getuige", "", 19)
var _volg := knop("volgende_zin", "", "", 20)
var _zin := 0                              ## de getuige vertelt een zin tegelijk; die hoort bij het tabje dat open is
var _haast := false                        ## er is op straat getikt: hij stapt even door
var _vel := Rect2()
var _tabs: Array = []
var _keuzes: Array = []
var _beurt := 0
var _bibber := ""
var _bibbertot := 0.0
var _plof := 0.0
var _streek := 1.0

func opzet(g: Dictionary) -> void:
	_tafel.z_index = -4060
	_tafel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tafel.draw.connect(_teken_tafel)
	add_child(_tafel)
	add_child(_tekst)
	for b: Button in [_loop, _wissel, _teken, _nog, _volg]:
		b.z_index = 60
		b.hide()
		add_child(b)
	_volg.pressed.connect(_volgende_zin)
	_volg.draw.connect(func() -> void:
		var c := _volg.size * 0.5 + Vector2(1, 2.0 if _volg.is_pressed() else 0.0)
		_volg.draw_polyline(PackedVector2Array([c + Vector2(-5, -10), c + Vector2(5, 0), c + Vector2(-5, 10)]), Stijl.RAND, 4.5))
	_loop.pressed.connect(_ga_lopen)
	_wissel.pressed.connect(func() -> void:
		if zelf: nieuwe_zaak()
		else: _zelf())
	_teken.pressed.connect(_ga_tekenen)
	_nog.pressed.connect(nieuwe_zaak)
	if g.get("zelf", "") != "": _zelf()
	else: nieuwe_zaak()

func terug() -> bool:
	if fase == "straat" and not zelf or fase == "straat":
		_ga_tekenen()
		return true
	klaar.emit({})
	return true

# ------------------------------------------------------------------ een getuige

func nieuwe_zaak() -> void:
	zelf = false
	var was := getuige
	while getuige == was: getuige = B.GETUIGEN[randi() % B.GETUIGEN.size()]
	doel = Figuur.wie_dan_ook()
	verhaal = B.verklaring(doel, getuige)
	zaak = B.ZAAK[randi() % B.ZAAK.size()]
	fase = "intro"
	_opruimen()
	_maak_straat()
	_mensen[2].doe("praat", 2600)
	soort = "lijf"
	_leg()
	var nr := _beurt
	_tekst.praat = true
	if not await wacht(3.0) or nr != _beurt: return
	_tekst.praat = false

## De volgende zin van de getuige, en het tabje dat erbij hoort. Na de laatste begint hij weer vooraan.
func _volgende_zin() -> void:
	_zeg_over(SOORTEN[(SOORTEN.find(soort) + 1) % SOORTEN.size()])
	Geluid.speel("blad", -6.0)
func _zeg_over(s: String, wijs := false) -> void:
	soort = s
	if not zelf:
		_zin = verhaal["waar"][s]
		_tekst.praat = true
		_praat_tot = t + 1.3
	_leg()
	if not zelf: _tekst.wijs(0 if wijs else -1)
var _praat_tot := 0.0

func _zelf() -> void:
	zelf = true
	doel = {}
	_opruimen()
	_ga_tekenen()

func _opruimen() -> void:
	_beurt += 1
	_regel = ""
	zwijg()
	_tekst.wijs(-1)
	_tekst.praat = false
	for n: Variant in [_straat, fig]: if n != null and is_instance_valid(n): n.queue_free()
	_straat = null
	fig = null
	_mensen.clear()
	_wandelaar = null
	_oud = null
	_haast = false
	_tekst.verder = false
	for b: Button in [_loop, _wissel, _teken, _nog, _volg]: b.hide()

func _ga_tekenen() -> void:
	var was: Dictionary = fig.keus if fig != null and is_instance_valid(fig) else Figuur.leeg()
	if _wandelaar != null and is_instance_valid(_wandelaar): was = _wandelaar.keus
	_opruimen()
	fase = "teken"
	fig = Figuur.new()
	fig.keus = was.duplicate()
	toneel.add_child(fig)
	Geluid.speel("papier", -4.0)
	_loop.show()
	_wissel.show()
	_wissel.text = "Zelf verzinnen" if not zelf else "Naar een getuige"
	_volg.visible = not zelf
	if zelf:
		_schrijf_op()
		_leg()
	else: _zeg_over(soort)

func _schrijf_op() -> void:
	verhaal = B.schrijf(fig.keus)

func _kies(s: String, id: String) -> void:
	soort = s
	fig.keus[s] = id
	fig.keus = fig.keus
	_plof = 1.0
	Geluid.speel("stift_%d" % (1 + randi() % 3), -8.0)
	_tekst.wijs(-1)
	if zelf:
		_schrijf_op()
		_leg()
		_tekst.wijs(verhaal["waar"][s])
	else:                                                                       # die heb je: kom maar met de volgende zin
		_bibber = "volgende" if s != SOORTEN[-1] else "lopen"
		_bibbertot = t + 1.2
	_tafel.queue_redraw()

# ------------------------------------------------------------------ waar alles staat

func leg() -> void:
	var v := veilig()
	_tafel.size = size
	var breed := minf(v.size.x - 16.0, 560.0)
	var x := v.position.x + (v.size.x - breed) * 0.5
	for b: Button in [_loop, _wissel, _teken, _nog]: b.reset_size()
	if fase == "teken":
		var h := 0.0
		if zelf:
			var letter := 18 if not ruim() else 21
			h = _tekst.zet(verhaal["zinnen"], breed, letter)
			while h > v.size.y * 0.37 and letter > 16:
				letter -= 1
				h = _tekst.zet(verhaal["zinnen"], breed, letter)
		else:                                                                     # het vak is zo hoog als de langste zin: dan springt het beeld niet als je bladert
			for z: String in verhaal["zinnen"]: h = maxf(h, _tekst.zet([z], breed - 54.0, 20 if not ruim() else 23, getuige))
			_tekst.zet([verhaal["zinnen"][_zin]], breed - 54.0, 20 if not ruim() else 23, getuige)
			_tekst.size.y = h
			_volg.size = Vector2(50, h)
			_volg.position = Vector2(x + breed - 50.0, v.position.y + 6.0)
		_tekst.position = Vector2(x, v.position.y + 6.0)
		var ho := 96.0
		var ht := 58.0
		var b0 := v.end.y - ho - 6.0
		_keuzes.clear()
		_tabs.clear()
		for i in SOORTEN.size(): _tabs.append([SOORTEN[i], Rect2(x + i * breed / 7.0, b0 - ht - 4.0, breed / 7.0, ht)])
		var opties: Array = Figuur.KEUZES[soort]
		var per := opties.size() if opties.size() <= 6 and soort != "loop" else 4 if soort == "kleur" else 3
		var rijen := ceili(opties.size() / float(per))
		for i in opties.size(): _keuzes.append([opties[i], Rect2(x + (i % per) * breed / per, b0 + (i / per) * ho / rijen, breed / per, ho / rijen)])
		_vel = Rect2(x, _tekst.position.y + h + 6.0, breed, b0 - ht - 10.0 - (_tekst.position.y + h + 6.0))
		var groot := minf(5.0, minf((_vel.size.y - 26.0) / 93.0, _vel.size.x / 100.0))
		schaal = heel_px(groot)
		if schaal < groot * 0.8: schaal = groot
		toneel.scale = Vector2(schaal, schaal)
		toneel.position = Vector2(_vel.position.x + _vel.size.x * 0.39, _vel.end.y - 13.0)
		terugknop.position = _vel.position + Vector2(6, 6)
		_wissel.position = Vector2(_vel.end.x - _wissel.size.x - 6.0, _vel.position.y + 6.0)
		_loop.position = Vector2(_vel.end.x - _loop.size.x - 6.0, _vel.end.y - _loop.size.y - 6.0)
	else:
		var onder := 104.0
		if fase == "straat": _tekst.zet([_regel] if _regel != "" else [""], breed, 20, _spreker)
		if fase == "intro": onder = _tekst.zet(["(%s %s)" % [zaak[0], verhaal["open"]]] if getuige == "ekster" else [zaak[0], verhaal["open"] if verhaal["open"] != "" else "Ik heb het gezien. In stappen."], breed, 20, getuige) + 74.0
		if fase == "af": onder = _tekst.zet(["Ja, ik was het.", zaak[1], "Ik zet het morgen terug."] if not zelf else ["Dat was %s." % B.naam(_wandelaar.keus), "Hij woont nu in Praatum."], breed, 20) + 74.0
		var top := size.y - onder - Hoofd.randen[3]
		schaal = maxf(size.x / 270.0, (top - 60.0) / 360.0 if size.x < 420.0 else 0.0)
		schaal = minf(schaal, size.x / 235.0)
		toneel.scale = Vector2(schaal, schaal)
		toneel.position = Vector2((size.x - 270.0 * schaal) * 0.5, top - 360.0 * schaal)
		_tekst.position = Vector2(x, top + 8.0)
		for b: Button in [_teken, _nog]: b.position = Vector2(x + breed - b.size.x, v.end.y - b.size.y - 8.0)
		_wissel.position = Vector2(x, v.end.y - _wissel.size.y - 8.0)
		_teken.visible = fase == "intro"
		_wissel.visible = fase == "intro" or fase == "af"
		_wissel.text = "Zelf verzinnen"
		_nog.visible = fase == "af"
	_tekst.visible = fase != "straat" or _regel != ""
	_tafel.queue_redraw()

## Wat een bewoner zegt staat onderaan, met zijn portret: een ballon zou net degene bedekken om wie het gaat.
var _regel := ""
var _spreker := ""
func _praat(d: Node2D, z: String, hoe := "praat") -> void:
	_regel = z
	_spreker = d.plaat if d != null else ""
	if d != null: d.doe(hoe, 1500)
	_tekst.praat = true
	_tekst.verder = true
	_leg()
	Geluid.speel("plop", -8.0)
func _stil() -> void:
	_regel = ""
	_tekst.praat = false
	_tekst.verder = false
	_leg()

# ------------------------------------------------------------------ de straat

func _maak_straat() -> void:
	_straat = Plekje.maak("praatstraat", ["kar", "streep", "pijpen"])
	toneel.add_child(_straat)
	var anderen: Array = B.GETUIGEN.filter(func(w: String) -> bool: return w != getuige or zelf)
	anderen.shuffle()
	var wie: Array = [anderen[0], anderen[1], getuige if not zelf else anderen[2]]
	for i in 3:
		var d := zet_dier(wie[i], STAAN[i], 3 if i > 0 else 0, _straat)
		d.z_index = _straat.laag_van(STAAN[i])
		_mensen.append(d)

func _pad(x: float) -> Vector2: return Vector2(x, 322.0 - 0.48 * x)

func _ga_lopen() -> void:
	var k: Dictionary = fig.keus.duplicate()
	_opruimen()
	fase = "straat"
	_maak_straat()
	_leg()
	var nr := _beurt
	_wandelaar = Figuur.new()
	_wandelaar.keus = k
	_wandelaar.position = _pad(-22.0)
	_straat.add_child(_wandelaar)
	_wandelaar.stapt.connect(func() -> void: Geluid.speel("stap_steen" if k["loop"] != "stuiter" else "boing", -14.0 if k["loop"] != "stamp" else -3.0))
	_bewaar_figuur(k)
	_laat_oude_lopen(nr)
	for i in 3:
		if not await _loop_tot(STAAN[i].x - (34.0 if i == 2 else 6.0), nr): return
		if i == 2: break
		var d: Node2D = _mensen[i]
		_wandelaar.groet()
		var z := B.groet(d.plaat, k)
		_praat(d, z, "wuif")
		if not await lees(leestijd(z)) or nr != _beurt: return
		_stil()
	await _oordeel(k, nr)

func _boven_mens(d: Node2D) -> Vector2: return op_scherm(kop(d))

func _loop_tot(x: float, nr: int) -> bool:
	_wandelaar.loopt = true
	_wandelaar.kijkt = -1 if _wandelaar.keus["loop"] == "achteruit" else 1
	while _wandelaar.position.x < x:
		if Hoofd.rust: _wandelaar.position = _pad(x)
		if not is_inside_tree(): return false
		await get_tree().process_frame
		if not is_inside_tree() or nr != _beurt or not is_instance_valid(_wandelaar): return false
		_wandelaar.position = _pad(minf(x, _wandelaar.position.x + _wandelaar.tempo() * (1.25 if not _haast else 3.4) * minf(get_process_delta_time(), 0.05)))
		_wandelaar.z_index = _straat.laag_van(_wandelaar.position)
		_wandelaar.position = Vector2(_wandelaar.position.x, roundf(_wandelaar.position.y))
	_wandelaar.loopt = false
	_haast = false
	return true

## Iemand die je eerder maakte komt aan de overkant voorbij.
func _laat_oude_lopen(nr: int) -> void:
	var rij: Array = bewaard("figuren", [])
	if rij.size() < 2: return
	var k: Dictionary = rij[randi() % (rij.size() - 1)]
	if not k.has("lijf"): return
	_oud = Figuur.new()
	_oud.keus = k
	_oud.kijkt = -1 if k["loop"] != "achteruit" else 1
	_oud.loopt = true
	_oud.position = Vector2(296, 150)
	_straat.add_child(_oud)
	while is_inside_tree() and nr == _beurt and is_instance_valid(_oud) and _oud.position.x > -30.0:
		_oud.position.x -= _oud.tempo() * get_process_delta_time()
		_oud.position.y = roundf(286.0 - 0.45 * _oud.position.x)
		_oud.z_index = _straat.laag_van(_oud.position)
		await get_tree().process_frame

func _bewaar_figuur(k: Dictionary) -> void:
	var rij: Array = bewaard("figuren", []).duplicate()
	rij.erase(k)
	rij.append(k)
	bewaar("figuren", rij.slice(-12))

func _oordeel(k: Dictionary, nr: int) -> void:
	var d: Node2D = _mensen[2]
	if zelf:
		_wandelaar.groet()
		_praat(d, B.groet(d.plaat, k), "wuif")
		if not await lees(leestijd(B.groet(d.plaat, k)) + 0.6) or nr != _beurt: return
		fase = "af"
		_tekst.verder = false
		_tekst.praat = false
		_leg()
		Geluid.speel("vondst", -4.0)
		return
	var anders: Array = SOORTEN.filter(func(s: String) -> bool: return k[s] != doel[s])
	if anders.is_empty():
		Geluid.speel("gelukt")
		_praat(d, {"ekster": "(Dat is hem. Ik zei het toch. Zachtjes.)", "bever": "Stap 1: wijzen. Stap 2: dat is hem!", "reiger@ketting": "Dat is hem! Ik heb hem nooit gezien!"}.get(d.plaat, "Dat is hem! Precies zo!"), "juich")
		if not await lees(3.0) or nr != _beurt: return
		bewaar("daders", int(bewaard("daders", 0)) + 1)
		fase = "af"
		_tekst.verder = false
		_tekst.praat = false
		_leg()
		return
	# hij was het niet: de getuige vertelt een ding nog eens, in andere woorden
	var s: String = anders[0]
	for q: String in anders: if q != "loop" and q != "kleur": s = q
	var z: String = AARDIG[randi() % AARDIG.size()] if anders.size() > 1 else AARDIG[3]
	var z2 := B.nog_eens(s, doel)
	if d.plaat == "ekster":
		z = "(%s)" % z
		z2 = "(%s)" % z2
	elif d.plaat == "bever": z2 = "Stap 1: kijk. Stap 2: %s%s" % [z2.left(1).to_lower(), z2.substr(1)]
	_praat(d, z)
	if not await lees(leestijd(z)) or nr != _beurt: return
	_praat(d, z2)
	if not await lees(leestijd(z2) + 0.6) or nr != _beurt: return
	soort = s
	_ga_tekenen()
	_zeg_over(s, true)

# ------------------------------------------------------------------ de vinger

func _neer(p: Vector2) -> void:
	if fase != "teken":
		var wg := op_toneel(p) - _wandelaar.position if _wandelaar != null and is_instance_valid(_wandelaar) else Vector2.INF
		if absf(wg.x) < 20.0 and wg.y > -72.0 and wg.y < 5.0:                    # hij groet terug
			_wandelaar.groet()
			Geluid.speel("boing", -10.0)
		elif schrik_op(p, _mensen) == null and fase == "straat" and _regel == "": _haast = true
		return
	if not zelf and Rect2(_tekst.position, _tekst.size).has_point(p):             # tik op wat hij zegt, en hij vertelt verder
		_volgende_zin()
		return
	for q: Array in _tabs: if q[1].has_point(p):
		_zeg_over(q[0])
		Geluid.speel("blad", -6.0)
		return
	for q: Array in _keuzes: if q[1].has_point(p):
		_kies(soort, q[0])
		return
	var raak := _raak(op_toneel(p))
	if raak == "": return
	_plof = 1.0
	Geluid.speel("plop", -8.0)
	_zeg_over(raak)

## Waar op zijn lijf tikte je? Wat het dichtst bij is telt, en een neus is iets groter dan hij eruitziet: een snavel steekt ver uit.
func _raak(w: Vector2) -> String:
	if fig.kijkt < 0: w.x = -w.x
	var k: Dictionary = Figuur.PLEK[fig.keus["lijf"]]
	var midden: Vector2 = Vector2(0, lerpf(-12.0, k["hoed"].y, 0.4))
	var best := 1.0
	var uit := "kleur" if absf(w.x) < 21.0 and w.y > k["hoed"].y and w.y < -8.0 else ""
	for q: Array in [["hoed", k["hoed"] + Vector2(0, -11), 15.0], ["oren", k["oor"] + Vector2(6, -3), 11.0], ["oren", k["oor"] * Vector2(-1, 1) + Vector2(-6, -3), 11.0], ["neus", k["neus"] + Vector2(6, 1), 14.0],
		["staart", k["staart"] + Vector2(-10, -4), 15.0], ["loop", Vector2(0, -3), 15.0], ["kleur", midden, 13.0]]:
		var af: float = w.distance_to(q[1]) / q[2]
		if af < best:
			best = af
			uit = q[0]
	return uit

func _hint(_nr: int) -> void:
	if fase != "teken" or zelf: return
	for s in SOORTEN: if fig.keus[s] != doel[s]:
		_zeg_over(s, true)
		_bibber = s
		_bibbertot = t + 2.5
		Geluid.speel("hint", -10.0)
		return
	_bibber = "lopen"
	_bibbertot = t + 2.5

func _tel(dt: float) -> void:
	_plof = move_toward(_plof, 0.0, dt * 4.0)
	if fase == "teken" and fig != null:
		fig.loopt = soort == "loop"
		fig.kijkt = 1 if fig.keus["loop"] != "achteruit" or soort != "loop" else -1
		fig.scale = Vector2(1.0 + 0.06 * _plof, 1.0 - 0.06 * _plof)
		if _bibbertot > t or soort == "loop": _tafel.queue_redraw()
		if not zelf and _tekst.praat and t > _praat_tot: _tekst.praat = false
	_volg.modulate = Color(1, 1, 1).lerp(Color(1.16, 1.12, 0.94), 0.5 + 0.5 * sin(t * 14.0)) if _bibber == "volgende" and _bibbertot > t else Color.WHITE
	_loop.rotation = sin(t * 30.0) * 0.03 if _bibber == "lopen" and _bibbertot > t else 0.0

# ------------------------------------------------------------------ tekenen

func _teken_tafel() -> void:
	var d := _tafel
	if fase != "teken":
		d.draw_rect(Rect2(0, 0, size.x, size.y), Color("8fb0d8"))
		d.draw_rect(Rect2(0, toneel.position.y + 360.0 * schaal, size.x, size.y), Color("8a5f43"))
		d.draw_rect(Rect2(0, toneel.position.y + 360.0 * schaal, size.x, 4), Color("5f3f33"))
		return
	d.draw_rect(Rect2(0, 0, size.x, size.y), Color("b98a63"))
	for y in range(0, int(size.y), 46):
		d.draw_rect(Rect2(0, y, size.x, 2), Color("a2744f"))
		d.draw_rect(Rect2(fmod(y * 7.3, size.x), y + 20, 40, 2), Color("ad7e58"))
	d.draw_style_box(PixelVak.maak(Color("f7f4ea"), Stijl.RAND, Vector2.ZERO, 3, 3), _vel)
	var r := _vel.grow(-7.0)
	for x in range(1, int(r.size.x / 22.0) + 1): d.draw_rect(Rect2(r.position.x + x * 22.0, r.position.y, 1, r.size.y - 4.0), Color("7fb0c8", 0.22))
	for y in range(1, int(r.size.y / 22.0) + 1): d.draw_rect(Rect2(r.position.x, r.position.y + y * 22.0, r.size.x, 1), Color("7fb0c8", 0.22))
	for q: Array in _tabs:
		var v: Rect2 = q[1].grow(-2.0)
		var aan: bool = q[0] == soort
		if _bibber == q[0] and _bibbertot > t: v.position.x += sin(t * 30.0) * 2.0
		if aan: v = Rect2(v.position - Vector2(0, 3), v.size + Vector2(0, 7))
		d.draw_style_box(PixelVak.maak(Color("ffe9a8") if aan else Color("efe3cf"), Stijl.RAND, Vector2.ZERO, 0 if aan else 2, 3), v)
		_plaatje(d, q[0], fig.keus[q[0]] if fig != null else "", Rect2(v.position + Vector2(0, 2), v.size - Vector2(0, 17)), 1.0, true)
		var woord: String = TABNAAM[q[0]]                                          # zonder woord was de helft van de tabjes raden
		var mt := 15 if not ruim() else 18
		while Stijl.KNOP.get_string_size(woord, HORIZONTAL_ALIGNMENT_LEFT, -1, mt).x > v.size.x - 5.0: mt -= 1
		d.draw_string(Stijl.KNOP, Vector2(v.get_center().x - Stijl.KNOP.get_string_size(woord, HORIZONTAL_ALIGNMENT_LEFT, -1, mt).x * 0.5, q[1].end.y - 8.0), woord, HORIZONTAL_ALIGNMENT_LEFT, -1, mt, Stijl.INKT)
	for q: Array in _keuzes:
		var v: Rect2 = q[1].grow(-2.5)
		var aan: bool = fig != null and fig.keus[soort] == q[0]
		d.draw_style_box(PixelVak.maak(Color("ffe9a8") if aan else Stijl.PAPIER, Stijl.RAND, Vector2.ZERO, 0 if aan else 3, 3), v)
		_plaatje(d, soort, q[0], v, 1.4 if not ruim() else 2.2, false)

func _plaatje(d: Control, s: String, id: String, v: Rect2, px: float, tab: bool) -> void:
	var k: Color = Figuur.KLEUR[fig.keus["kleur"]] if fig != null else Color.WHITE
	var c := v.get_center() - Vector2(0, 1)
	if s == "kleur":
		d.draw_circle(c, minf(v.size.y, v.size.x) * 0.3 + 2.0, Stijl.RAND)
		d.draw_circle(c, minf(v.size.y, v.size.x) * 0.3, Figuur.KLEUR[id])
		return
	if s == "loop":
		if tab:
			for i in 3: Vel.teken(d, VEL, "spoor/kat#4", c + Vector2(-13.0 + i * 13.0, -4.0 + (i % 2) * 9.0), Vector2(1, 1), Color(0.55, 0.45, 0.6))
			return
		var f := Stijl.KNOP
		var w: String = LOOPNAAM[id]
		d.draw_string(f, c + Vector2(-f.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x * 0.5, 6.0), w, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Stijl.INKT)
		return
	if id == "geen" or id == "":
		var ro := 13.0 if not tab else 9.0
		d.draw_arc(c, ro, 0, TAU, 24, Color(Stijl.RAND, 0.5), 2.5)
		d.draw_line(c + Vector2(-ro, ro) * 0.7, c + Vector2(ro, -ro) * 0.7, Color(Stijl.RAND, 0.5), 2.5)
		return
	var naam := {"oren": "oor"}.get(s, s) + "/" + id as String
	var p := Vel.plaat(VEL, naam)
	var b := p.maat() * (Vector2(2.1, 1) if s == "oren" else Vector2.ONE)
	var past := minf(px if not tab else 1.0, minf((v.size.x - 8.0) / b.x, (v.size.y - (8.0 if not tab else 2.0)) / b.y))
	var m := minf(heel_px(past), past)                                   # een lang lijf past anders niet in zijn tabje
	if s == "oren":
		for om: float in [-1.0, 1.0]:
			var w := c + Vector2(om * p.maat().x * 0.56 * m, -(p.schuif.y + p.maat().y * 0.5) * m)
			w.x -= om * (p.schuif.x + p.maat().x * 0.5) * m
			Vel.teken(d, VEL, naam, w, Vector2(om * m, m), k)
			Vel.teken(d, VEL, "oorin/" + id, w, Vector2(om * m, m))
		return
	d.draw_texture_rect(p.tex, Rect2(c - p.maat() * m * 0.5, p.maat() * m), false, k if s in ["lijf", "staart"] else Color.WHITE)

# ------------------------------------------------------------------ voor de proef

func stand() -> Dictionary: return {"spel": "dader", "fase": fase, "zelf": zelf, "soort": soort, "keus": fig.keus if fig != null and is_instance_valid(fig) else {}, "doel": doel, "getuige": getuige, "zegt": _regel if fase != "teken" or zelf else str(verhaal["zinnen"][_zin])}
func vlakken() -> Dictionary:
	var uit := {}
	if fase != "teken": return uit
	for q: Array in _tabs: uit["tab_" + q[0]] = q[1]
	for q: Array in _keuzes: uit["kies_" + q[0]] = q[1]
	return uit
## De proef: alles goed zetten, zoals de getuige het zag.
func zet_goed() -> void:
	for s in SOORTEN: _kies(s, doel[s])
	_leg()
