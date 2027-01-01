# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Wat een proefspeler van 9 op 1 januari 2027 tegenkwam, nagespeeld met echte tikken:  godot --headless --path spel --script res://spelletjes/tests/proefkind.gd
##   eindigt met GOED en code 0
var sch: Control
var spel: Control
var mis := 0
func _initialize() -> void:
	root.size = Vector2i(360, 640)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED              # zonder beeld is het venster 64 pixels groot, en dan rekent heel_px met een tiende
	await process_frame
	root.get_node("Staat").pad = "user://proefkind.json"
	root.get_node("Staat").begin_opnieuw()
	Engine.time_scale = 8.0
	for welk: String in ["machine", "dader", "alibi", "sporen"]:
		if not OS.get_cmdline_user_args().is_empty() and not welk in OS.get_cmdline_user_args(): continue
		sch = (load("res://schermen/spelletjes/spelletjes.gd") as GDScript).new()
		root.add_child(sch)
		sch.size = Vector2(360, 640)
		sch.begin({"spel": welk})
		spel = sch.spel
		spel.size = Vector2(360, 640)
		await process_frame
		await call("_" + welk)
		sch.queue_free()
		await process_frame
	print("PROEFKIND %s" % ("GOED" if mis == 0 else "MIS %d" % mis))
	quit(0 if mis == 0 else 1)
func _eis(goed: bool, wat: String) -> void:
	if goed: return
	mis += 1
	print("  MIS: ", wat)
func _tot(f: Callable, s := 60.0) -> bool:
	var t := 0.0
	while not f.call() and t < s:
		await process_frame
		t += root.get_process_delta_time()
	return f.call()
func _even(s := 0.5) -> void: await create_timer(s).timeout
func _tik(p: Vector2) -> void:
	for neer: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = neer
		e.position = p
		spel._gui_input(e)
		await process_frame
func _vak(naam: String) -> Vector2:
	var v: Dictionary = spel.vlakken()
	for k: String in v: if k == naam or k.contains("_" + naam): return v[k].get_center()
	_eis(false, "geen vak " + naam)
	return Vector2.ZERO

func _machine() -> void:
	var V: GDScript = load("res://spelletjes/machine/recepten.gd")
	spel.begin_recept(V.ALLE[0])
	await _even(0.1)
	spel._hint(0)
	_eis(spel.papier.wijst() == 0, "de hint wijst stap 1 niet aan")
	await _tik(_vak("trechter"))
	_eis(spel.papier.wijst() == -1, "de trechter staat erop, en stap 1 licht nog op")
	await _tik(_vak("spot_op"))                                             # en dan op de kist, om hem daar te zetten
	_eis(spel.s["plek"]["op"] == "trechter", "twee tikken: de trechter is weer weg")
	await _tik(_vak("spot_op"))
	_eis(spel.s["plek"]["op"] == "", "wie nog eens tikt krijgt hem niet los")
	await _tik(_vak("trechter"))
	await _tik(_vak("pijp"))
	for d: String in ["rood", "geel", "groen"]: await _tik(_vak(d))
	await _tik(_vak("wiel") + Vector2(12, 0))
	spel._haal_over()
	await _tot(func() -> bool: return spel.klaar_ == "na")
	_eis(spel.stand()["goed"], "de sokkenmachine doet het niet")
	await _tik(Vector2(180, 480))                                            # een ongeduldige tik, midden in beeld
	await _tik(_vak("rood"))
	_eis(spel.klaar_ == "na" and spel._verder.visible, "na een tik is alles weg, en 'volgende' ook")
	var p: Vector2 = spel._verder.position + spel._verder.size * 0.5            # twee keer vlug op "Volgende": de tweede tik pakt niets bij de volgende machine
	spel._verder.pressed.emit()
	await _tik(p)
	_eis(spel.r["id"] == "brood" and spel.hand.is_empty() and spel.s["erin"].is_empty() and spel.s["plek"]["op"] == "" and spel.s["plek"]["rechts"] == "", "een dubbele tik op de knop pakt iets bij de volgende machine")
	await _tik(_vak("trechter"))                                            # maar vlug iets anders aanraken mag
	_eis(spel.s["plek"]["op"] == "trechter", "een vlugge tik ergens anders telt niet")
	spel.begin_recept(V.ALLE[0])
	spel._verder.show()
	spel.terug()
	await _even(3.0)
	_eis(not spel._verder.visible and not spel._nog.visible, "de knoppen staan over het menu")
	spel.begin_recept(V.ALLE[0])
	spel._zeg_bever("Stap 5: klaar.")
	spel.begin_recept(V.ALLE[1])
	_eis(spel.zegt("bever") == "", "de oude ballon staat er nog bij de nieuwe machine")
	for m: Vector2 in [Vector2(360, 640), Vector2(360, 780), Vector2(540, 720), Vector2(600, 800)]:        # "Kijk uit het raam": dan moet je de lucht ook zien
		spel.size = m
		spel.begin_recept(V.ALLE[5])
		_eis(spel.op_scherm(spel._raam - Vector2(0, 24)).y > spel.papier.position.y + spel.papier.size.y, "het raam hangt achter het vel op %s" % str(m))
		_eis(spel._raam.y < 205.0, "het raam hangt op zijn hoofd op %s: %d" % [str(m), spel._raam.y])
	spel.size = Vector2(360, 640)
	spel.begin_recept(V.WERKBANK)
	await _even(0.5)
	for d: String in ["ei", "blauw", "deeg", "deeg"]: await _tik(_vak(d))
	_eis(spel._meegeschreven() == ["Leg er een ei in, dan de blauwe bol, dan een bol deeg, en nog een."], "Bever schrijft op: " + str(spel._meegeschreven()))

func _dader() -> void:
	var F: GDScript = load("res://spelletjes/figuur/figuur.gd")
	spel._ga_tekenen()
	await process_frame
	var gezien := {}
	for i in 7:
		var z: String = spel.stand()["zegt"]
		gezien[z] = true
		_eis(z.length() < 110, "een zin is te lang: " + z)
		_eis(spel.verhaal["waar"][spel.soort] == spel._zin, "de zin hoort niet bij het tabje " + spel.soort)
		spel._volgende_zin()
	_eis(gezien.size() == 7, "er zijn geen zeven zinnen: %d" % gezien.size())
	for l: String in F.KEUZES["lijf"]: for n: String in F.KEUZES["neus"]:            # de neus is te raken, ook vooraan op een snavel
		spel.fig.keus = {"lijf": l, "kleur": "geel", "oren": "hang", "neus": n, "hoed": "pan", "staart": "geen", "loop": "sluip"}
		for dx: float in [0.0, 6.0, 12.0]: _eis(spel._raak(F.PLEK[l]["neus"] + Vector2(dx, 1)) == "neus", "tik op %s van %s (+%d) is %s" % [n, l, int(dx), spel._raak(F.PLEK[l]["neus"] + Vector2(dx, 1))])
	for s: String in spel.SOORTEN: spel._kies(s, spel.doel[s])
	spel._kies("loop", "sluip" if spel.doel["loop"] != "sluip" else "glij")
	spel._ga_lopen()
	_eis(await _tot(func() -> bool: return spel.fase == "teken"), "hij komt niet terug bij de tekening")
	_eis(spel.soort == "loop" and spel._tekst._wijst == 0, "de getuige wijst de zin over lopen niet aan")

func _alibi() -> void:
	spel.kies_mis()
	var eerst: Array = spel.gekozen.duplicate()
	spel._film()
	var af := func() -> bool: return spel.fase == "af"
	var t0 := Time.get_ticks_msec()
	while not af.call() and Time.get_ticks_msec() - t0 < 20000:                    # wie tikt hoeft niet te wachten
		await _tik(Vector2(180, 20))
		await _even(0.4)
	_eis(af.call(), "de film loopt niet af")
	_eis(not spel._bots.is_empty() and spel._b1.visible and spel._b2.visible, "je ziet niet welke zinnen botsten")
	_eis(spel._b2.position.y + spel._b2.size.y < spel._zegt.position.y and spel._zegt.position.y + spel._zegt.size.y <= spel._anders.position.y + 1.0, "de stroken, Reiger en de knoppen liggen over elkaar")
	var weg: Array = spel.botsingen.map(func(b: Dictionary) -> String: return b["een"][1] if b["ander"][2] == "geit" else b["ander"][1])
	spel._anders.pressed.emit()
	await process_frame
	_eis(spel.gekozen.all(func(i: int) -> bool: return i in eerst and not spel.ronde["jij"][i] in weg) and spel.gekozen.size() == 3 - eerst.filter(func(i: int) -> bool: return spel.ronde["jij"][i] in weg).size(), "wat niet botste is niet blijven liggen")
	_eis(not spel._b1.visible, "de botsing ligt nog op tafel")

func _sporen() -> void:
	spel._neer(spel.op_scherm(Vector2(60, 320)))
	for q in 20: spel._sleep(spel.op_scherm(Vector2(60 + q * 8, 320 - q * 2)))
	spel._los(Vector2.ZERO)
	_eis(not spel._weg.get_rect().intersects(Rect2(0, spel._onder - 130, 360, 130)), "'nieuwe sneeuw' ligt over het spoor")
	var n: int = spel.stempels.size()
	spel._neer(Vector2(180, spel._onder + 5.0))                                # een veeg die net op de tafel begint
	for q in 12: spel._sleep(Vector2(180 - q * 9, spel._onder + 4.0 - q * 8))
	spel._los(Vector2.ZERO)
	_eis(spel.stempels.size() > n, "een veeg vanaf de rand van de tafel doet niets")
	spel.stap = 0
	for i in 8:                                                               # en met kleine stappen blijft vegen ook iets doen
		n = spel.stempels.size()
		spel._neer(spel.op_scherm(Vector2(30, 300 + i * 6)))
		for q in 20: spel._sleep(spel.op_scherm(Vector2(30 + q * 9, 300 + i * 6)))
		spel._los(Vector2.ZERO)
		_eis(spel.stempels.size() > n, "veeg %d doet niets meer (%d afdrukken)" % [i, n])
	spel._leeg()
	spel.stap = 1
	spel._neer(spel.op_scherm(Vector2(60, 320)))
	for q in 20: spel._sleep(spel.op_scherm(Vector2(60 + q * 8, 320 - q * 2)))
	spel._los(Vector2.ZERO)
	spel._hint(0)
	_eis(spel._bibber.has("klaar"), "de hint wijst 'Briefje erbij' niet aan")
	spel._naar_briefje()
	spel.wie = "eend"
	spel.hoe = "dans"
	spel._komt_langs()
	_eis(await _tot(func() -> bool: return spel._schets != null), "de getuige tekent niets")
	_eis(spel._schets.scale.x >= 2.0, "de tekening is te klein")
	_eis(await _tot(func() -> bool: return spel._loper != null), "hij loopt niet")
	_eis(spel._gelukt == (spel._gemeten()["poot"] == "beer" and spel.wens["hoe"] == "dans"), "Haak ziet het verkeerd")
	spel.opnieuw()                                                           # en meteen nog eens: nu doen wat hij vraagt, drie keer, en steeds iets meer
	for i in 3:
		spel.poot = spel.wens["poot"]
		spel.stap = spel.wens.get("lang", 1)
		spel.staart = spel.wens.get("staart", 0)
		spel._neer(spel.op_scherm(Vector2(60, 320)))
		for q in 30: spel._sleep(spel.op_scherm(Vector2(60 + q * 6, 320 - q * 2)))
		spel._los(Vector2.ZERO)
		spel._naar_briefje()
		spel.wie = spel.wens["wie"]
		spel.hoe = spel.wens["hoe"]
		_eis(spel._anders(spel._gemeten()) == "", "gedaan wat Haak vroeg, en toch zegt hij: " + spel._anders(spel._gemeten()))
		var was: Dictionary = spel.wens
		spel._komt_langs()
		_eis(await _tot(func() -> bool: return spel._fluister.begins_with("(") and spel.fase == "loopt"), "Haak zegt niets na keer %d" % i)
		spel.opnieuw()
		_eis(spel.wens != was, "Haak vraagt na een gelukte fop hetzelfde")
	_eis(spel.wens.has("staart") and spel.wens.has("lang"), "de opdracht wordt niet moeilijker")
