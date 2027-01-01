# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Proeven zonder beeld: kloppen de regels van de spelletjes, en raakt er niemand vast?      -- vaart | mits | raaf | dubbelzin | wensen | terug      (zonder naam: alles)   Zie proef.sh.
var fout := 0

func _initialize() -> void:
	await process_frame
	var wat := OS.get_cmdline_user_args()
	root.size = Vector2i(360, 640)
	root.get_node("Staat").pad = "user://proef_spelletjes.json"
	load("res://hoofd.gd").set("rust", true)
	for n: String in ["vaart", "mits", "raaf", "dubbelzin", "wensen", "tik", "terug"]: if (wat.is_empty() or n in wat) and has_method("_" + n): await call("_" + n)
	print("ALLES GOED" if fout == 0 else "FOUT: %d" % fout)
	quit(0 if fout == 0 else 1)

func klopt(ja: bool, wat: String) -> void:
	if ja: return
	fout += 1
	if fout < 20: print("FOUT  ", wat)

func open(naam: String, g := {}) -> Control:
	var h: Node = current_scene
	if h == null:
		h = load("res://hoofd.tscn").instantiate()
		root.add_child(h)
		current_scene = h
		for i in 5: await process_frame
	await h.ga("spelletjes")
	h.scherm.open(naam, g)
	for i in 2: await process_frame
	return h.scherm.spel

func _mits() -> void:
	var Wet: GDScript = load("res://spelletjes/mits/wet.gd")
	var verwacht := {"als": [false, true], "mits": [false, true], "tenzij": [true, false], "omdat": [true, true], "hoewel": [true, true], "zodat": [true, true], "totdat": [true, false], "voordat": [true, false]}
	for w: String in Wet.WOORDEN:
		var q: RefCounted = Wet.new(w)
		klopt(q.doet() == verwacht[w][0], w + " zolang het niet zo is")
		q.zet_q(true)
		klopt(q.doet() == verwacht[w][1], w + " als het zo is")
		q.zet_q(false)
		if w in ["totdat", "voordat"]: klopt(not q.doet(), w + " blijft op")
	var B: GDScript = load("res://spelletjes/mits/borden.gd")
	var lang := ""
	for h: String in B.HOOFD: for b: String in B.BIJZIN: for w: String in Wet.WOORDEN: for ja: bool in [true, false]:
		var z: String = B.zeg(h, w, b, ja, false)
		if z.length() > lang.length(): lang = z
		klopt(not z.contains("%") and not z.contains("  "), z)
	print("mits: 512 zinnen, langste uitleg: ", lang)
	var s := await open("mits")
	for nr in B.BORDEN.size() + 1:
		s._naar(nr)
		for w: String in Wet.WOORDEN:
			s._kies(w)
			for i in 6: s.toneel._process(0.05)
	await _dicht()

func _dicht() -> void:
	current_scene.scherm.dicht()
	await process_frame

func _vaart() -> void:
	var R: GDScript = load("res://spelletjes/sluizenvaart/regels.gd")
	var t := RandomNumberGenerator.new()
	t.seed = 7
	var gezien := {}
	var lang := ""
	for i in 1500:
		var boot := {"vlag": ["nat", "droog"][t.randi() % 2], "lamp": ["aan", "uit"][t.randi() % 2], "mast": ["omhoog", "omlaag"][t.randi() % 2]}
		var liever: String = ["links", "rechts", ""][t.randi() % 3]
		var r: Dictionary = R.maak(i % 3, boot, liever, t)
		klopt(not r.is_empty() and R.beide(r), "bord zonder keus: %s" % [r])
		gezien[r["tekst"]] = true
		if r["tekst"].length() > lang.length(): lang = r["tekst"]
		klopt(not r["tekst"].contains("%") and not r["tekst"].contains("  ") and r["tekst"].ends_with("."), r["tekst"])
	print("vaart: %d verschillende borden in 1500, langste (%d letters): %s" % [gezien.size(), lang.length(), lang])
	for z: String in gezien.keys().slice(0, 14): print("   ", z)
	var s := await open("sluizenvaart", {"zaad": 3})
	var einden := {}
	var goed := 0
	for tocht in 24:
		s._vertrek(tocht % 6)
		var begin := Time.get_ticks_msec()
		while s.fase != "einde" and Time.get_ticks_msec() - begin < 4000:
			if s.fase == "wacht":
				var wil: String = s._liever()
				for v: String in ["nat", "droog"]: for l: String in ["aan", "uit"]: for m: String in ["omhoog", "omlaag"]:
					if R.kant(s.regel, s.boot) == wil or wil == "": break
					for q: Array in [["vlag", v], ["lamp", l], ["mast", m]]: if s.boot[q[0]] != q[1]: s._om(q[0])
				s._op_toeter()
			await process_frame
		klopt(s.fase == "einde", "de tocht komt niet aan: %s" % [s.stand()])
		einden[s.volgorde[s.plek]] = true
		goed += int(s.volgorde[s.plek] == tocht % 6)
		s._begin_kies()
	klopt(goed == 24, "wie leest komt waar hij heen wil: %d van 24" % goed)
	print("vaart: 24 tochten, %d verschillende plekken, %d keer waar het kind heen wilde" % [einden.size(), goed])
	await _dicht()

func _raaf() -> void:
	var Z: GDScript = load("res://spelletjes/raaf/zaken.gd")
	var t := RandomNumberGenerator.new()
	for zaak: Dictionary in Z.ZAKEN:
		klopt(Z.verbiedt(zaak, [], {"eig": [zaak["raakt"]]}) == "basis", zaak["id"] + ": de regel zelf doet niets")
		var rondes := []
		var lang := ""
		for spel in 60:                                # een kind dat maar wat plakt, en een dat steeds het goede plakt
			t.seed = spel
			var stroken: Array = []
			var gehad: Array = []
			var nu := ""
			var n := 0
			while n < 40:
				var u: Dictionary = Z.zoek(zaak, stroken, gehad, nu)
				if u["poging"].is_empty(): break
				nu = u["poging"]["id"]
				if not nu in gehad: gehad.append(nu)
				var keus: Array = Z.aanbod(zaak, stroken, u["poging"], t)
				klopt(not keus.is_empty(), "%s: niets meer om te plakken bij %s na %s" % [zaak["id"], nu, stroken])
				if keus.is_empty(): break
				klopt(keus.any(func(id: String) -> bool: return Z.verbiedt(zaak, stroken + [id], u["poging"]) != ""), "%s: niets helpt tegen %s na %s (%s)" % [zaak["id"], nu, stroken, keus])
				var goed: Array = keus.filter(func(id: String) -> bool: return Z.verbiedt(zaak, stroken + [id], u["poging"]) != "")
				stroken.append(goed[0] if spel % 2 == 0 and not goed.is_empty() else keus[t.randi() % keus.size()])
				n += 1
			klopt(n < 40, zaak["id"] + ": Raaf blijft er altijd doorheen komen")
			rondes.append(n)
			if Z.zin(zaak, stroken).length() > lang.length(): lang = Z.zin(zaak, stroken)
		rondes.sort()
		print("raaf %s: dicht na %d tot %d stroken (meestal %d). Langste regel (%d letters): %s" % [zaak["id"], rondes[0], rondes[-1], rondes[30], lang.length(), lang])
	var s := await open("raaf", {"zaad": 5})
	for nr in Z.ZAKEN.size():
		var begin := Time.get_ticks_msec()
		while s.fase != "dicht" and Time.get_ticks_msec() - begin < 6000:
			await process_frame
			if s.fase == "kies" and not s._tegels.is_empty(): s._tegels[0].getikt.emit()
		klopt(s.fase == "dicht", "Raaf komt niet tot een eind: %s" % [s.stand()])
		for i in 30: await process_frame
		s._begin_zaak(nr + 1)
	await _dicht()

func _dubbelzin() -> void:
	var Z: GDScript = load("res://spelletjes/dubbelzin/zinnen.gd")
	var Basisspel: GDScript = load("res://spelletjes/gedeeld/spelbasis.gd")
	for st: String in Z.STAART: klopt(Platen.heeft(Basisspel.SPUL, Z.STAART[st]["ding"]), "geen plaatje van " + st)
	for q: Dictionary in Z.LIJST:
		klopt(q["z"][0] != q["z"][2] and q["uit"].size() == 2, str(q))
		print("   ", Z.zin(q["z"]))
	var s := await open("dubbelzin")
	for nr in Z.LIJST.size() + 1:
		s._naar(nr)
		for kant in 2:
			s.geef(kant)
			var n := 0
			while s.bezig and n < 200:
				await process_frame
				n += 1
			klopt(s.fotos[kant] != null, "geen foto bij zin %d, kant %d" % [nr, kant])
			for i in 4: await process_frame
	for i in 40: s._op_bord(str(i % 4))
	klopt(s.eigen[0] != s.eigen[2], "twee keer dezelfde")
	await _dicht()

## Elke wens van Puntkomma is te vervullen: met dit woordje, in de tijd die een ronde duurt (de klok loopt tien keer zo vlug).
func _wensen() -> void:
	load("res://hoofd.gd").set("rust", false)
	var B: GDScript = load("res://spelletjes/mits/borden.gd")
	var woorden: Array = B.HULP
	Engine.time_scale = 10.0
	var s := await open("mits")
	for nr in woorden.size():
		for w in woorden[nr].size():
			s._naar(nr)
			s.wens_nr = w
			s._zet_wens()
			s._kies(woorden[nr][w])
			var som := 0.0
			while s._stempel <= 0.0 and som < 24.0:
				await process_frame
				som += root.get_process_delta_time()
			klopt(s._stempel > 0.0, "bord %d, wens %d gaat niet met %s: %s" % [nr + 1, w + 1, woorden[nr][w], s.toneel._duurt])
			if s._stempel > 0.0: print("   bord %d, %s: na %.0f tellen  (%s)" % [nr + 1, woorden[nr][w], som, s._wenstekst])
	Engine.time_scale = 1.0
	load("res://hoofd.gd").set("rust", true)

## Wat de proefspeler vond: overal tikken mag, bladeren gaat niet rond, een verkeerde toeter wordt een keer tegengehouden, en "nog een tocht" komt niet onder een vinger die nog tikt.
func _tik() -> void:
	var t := RandomNumberGenerator.new()
	t.seed = 11
	for naam: String in ["mits", "sluizenvaart", "raaf", "dubbelzin"]:
		var s := await open(naam, {"zaad": 4})
		var praatte := 0
		for i in 160:
			s.raak(Vector2(t.randf() * s.size.x, t.randf() * s.toneelvlak.size.y), t.randf() < 0.7)
			praatte += int(s.praat())
			if i % 5 == 0: await process_frame
		klopt(is_instance_valid(s) and current_scene.scherm.spel == s, naam + " overleeft het tikken niet")
		klopt(praatte > 0, naam + ": niemand zegt iets terug")
		await _dicht()
	for naam: String in ["mits", "dubbelzin"]:
		var s := await open(naam)
		s._naar(-1)
		klopt(s.nr == 0 and not s._vorige.visible and s._volgende.visible, naam + ": voor het eerste bord is er niets")
		for i in 20: s._naar(s.nr + 1)
		klopt(s.zelf() and s._vorige.visible and not s._volgende.visible, naam + ": na het laatste bord begint hij niet opnieuw")
		for i in 6:
			s.hoek.getikt.emit()
			klopt(s.hoek.tekst != "", naam + ": Puntkomma zwijgt")
		await _dicht()
	var R: GDScript = load("res://spelletjes/sluizenvaart/regels.gd")
	var s := await open("sluizenvaart", {"zaad": 3})
	var gewaarschuwd := 0
	for doel in 6:
		s._vertrek(doel)
		for keer in 400:
			if s.fase == "wacht": break
			await process_frame
		var wil: String = s._liever()
		klopt(wil != "", "bij de eerste sluis maakt het niet uit welke kant je kiest (doel %d)" % doel)
		if wil != "":
			for v: String in ["nat", "droog"]: for l: String in ["aan", "uit"]: for m: String in ["omhoog", "omlaag"]:
				if R.kant(s.regel, s.boot) != wil: break
				for q: Array in [["vlag", v], ["lamp", l], ["mast", m]]: if s.boot[q[0]] != q[1]: s._om(q[0])
			s._op_toeter()
			for i in 4: await process_frame
			klopt(s.fase == "wacht" and s.stap == 0, "een verkeerde toeter gaat er meteen door")
			gewaarschuwd += 1
		s._op_toeter()
		for keer in 400:
			if s.stap == 1 and s.fase == "wacht": break
			await process_frame
		klopt(s.stap == 1, "wie toch toetert, mag gewoon door")
		s._begin_kies()
	klopt(gewaarschuwd > 0, "geen enkele tocht met een keus aan het begin")
	s.proef_einde(5)
	s._uitgepraat = true
	s._stil_s = 0.0
	s._process(0.5)
	klopt(not s._nog.visible, "nog een tocht staat er al terwijl het kind nog tikt")
	s._process(0.6)
	klopt(s._nog.visible, "nog een tocht komt niet")
	await _dicht()

## De terugknop van de telefoon: uit een spelletje naar de wegwijzer, en dan pas naar het beginscherm.
func _terug() -> void:
	await open("raaf")
	var h: Node = current_scene
	h._op_bericht("terug", {})
	for i in 5: await process_frame
	klopt(h.naam == "spelletjes" and h.scherm.spel == null and h.blad() == null, "terug komt niet bij de wegwijzer: %s" % h.naam)
	h._op_bericht("terug", {})
	for i in 20: await process_frame
	klopt(h.naam == "titel", "nog een keer terug komt niet bij het begin: %s" % h.naam)
