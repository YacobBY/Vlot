# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://spelletjes/basis.gd"
## Alibi. Jij en Geit aten samen iets op, en burgemeester Reiger vraagt ieder apart waar jullie waren. Jij kiest drie zinnen uit vijf. Die van Geit zie je niet heel: ze schoof ze onder de deur
## door, met een hap eruit. Dan spelen beide verhalen over elkaar heen, dat van jou blauw en dat van haar roze. Waar ze botsen loopt Geit dwars door je heen, of regent het op de halve stad.
## Wat botst rekent zinnen.gd uit. Na een botsing is haar strook weer heel, en mag je andere zinnen kiezen.
const Z := preload("res://spelletjes/alibi/zinnen.gd")
const Strook := preload("res://spelletjes/alibi/strook.gd")
const Tekstvel := preload("res://spelletjes/tekstvel.gd")
const Plekje := preload("res://spelletjes/plekje.gd")
const JIJ := Color(0.55, 0.80, 1.0, 0.74)
const ZIJ := Color(1.0, 0.64, 0.72, 0.74)
const KAT := "poes@speler"
const GEIT := "geit@cafe"
const REIGER := "reiger@ketting"
## Waar je kunt zijn, voor de kat en voor Geit, in pixels van het plein.
const BIJ := {"begin": [Vector2(62, 316), Vector2(178, 322)], "fontein": [Vector2(172, 234), Vector2(208, 240)], "cafe": [Vector2(50, 288), Vector2(92, 276)], "toren": [Vector2(132, 206), Vector2(160, 214)], "cel": [Vector2(168, 306), Vector2(206, 334)]}

var fase := "kies"                        ## kies, film, af
var ronde := {}
var eten := 0
var weer_heel := {}                             ## welke stroken van Geit weer heel zijn
var gekozen: Array = []
var botsingen: Array = []
var _tafel := Control.new()
var _plein: Node2D
var _weer := Node2D.new()
var _reiger: Node2D
var _wie := {}                             ## "kat.jij", "geit.jij", "kat.geit", "geit.geit"
var _mijn: Array = []
var _haar: Array = []
var _zegt := Tekstvel.new()
var _vertel := knop("vertel", "Vertel het!", "", 19)
var _anders := knop("andere", "Andere zinnen", "", 19)
var _nieuw := knop("nieuw", "Iets anders eten", "Zacht", 18)
var _beurt := 0
var _regel := ""
var _lucht := {"jij": {}, "geit": {}}      ## weer en licht, per verhaal
var _woorden: Array = []
var _onder := 0.0
var _bots := {}                             ## de botsing die nu onder het beeld ligt: twee stroken, met een ster ertussen
var _botst_met := {}                        ## welke van jouw zinnen al eens botste: daar staat een sterretje bij
var _b1 := Strook.new()
var _b2 := Strook.new()
var _ster_vlak := Control.new()
var _keer := 0

func opzet(_g: Dictionary) -> void:
	_tafel.z_index = -4060
	_tafel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tafel.draw.connect(func() -> void:
		_tafel.draw_rect(Rect2(Vector2.ZERO, size), Color("a9bde2"))
		_tafel.draw_rect(Rect2(0, _onder, size.x, size.y), Color("8a5f43"))
		_tafel.draw_rect(Rect2(0, _onder, size.x, 4), Color("5f3f33")))
	add_child(_tafel)
	_plein = Plekje.maak("praatplein", ["zeil", "typemachine", "kaartjes"])
	toneel.add_child(_plein)
	_weer.z_index = 3995
	_weer.draw.connect(_teken_weer)
	_plein.add_child(_weer)
	for i in 8:
		var s := Strook.new()
		add_child(s)
		if i < 5: _mijn.append(s)
		else:
			s.kleur = Color("f9dde0")
			_haar.append(s)
	add_child(_b1)
	add_child(_b2)
	_ster_vlak.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ster_vlak.draw.connect(_teken_sterren)
	add_child(_ster_vlak)
	add_child(_zegt)                            # wat er gezegd wordt ligt bovenop
	for b: Button in [_vertel, _anders, _nieuw]:
		b.z_index = 60
		b.hide()
		add_child(b)
	_vertel.pressed.connect(_film)
	_anders.pressed.connect(func() -> void: _kiezen(true))
	_nieuw.pressed.connect(nieuwe_ronde)
	eten = randi() % Z.ETEN.size()
	nieuwe_ronde()

func nieuwe_ronde() -> void:
	ronde = Z.ronde(ronde.get("geit", []))
	eten = (eten + 1 + randi() % (Z.ETEN.size() - 1)) % Z.ETEN.size()
	weer_heel.clear()
	_botst_met.clear()
	_kiezen()
	var z := "Wie heeft %s opgegeten? %s Waar waren jullie?" % [Z.ETEN[eten][0], Z.ETEN[eten][1]]
	_praat(z)
	var nr := _beurt
	if not await lees(leestijd(z)) or nr != _beurt or _regel != z: return
	z = "Psst. Dat waren wij. Ik zeg dit. Verzin jij iets wat daarbij past? Sorry voor de happen."
	_praat(z, GEIT)
	if not await lees(leestijd(z) + 2.0) or nr != _beurt or _regel != z: return
	_praat("")

## Opnieuw kiezen. houd = true: wat niet botste blijft liggen, dan hoef je alleen de ander te ruilen.
func _kiezen(houd := false) -> void:
	_beurt += 1
	fase = "kies"
	var weg: Array = botsingen.map(func(b: Dictionary) -> String: return b["een"][1] if b["ander"][2] == "geit" else b["ander"][1])
	for id: String in weg: _botst_met[id] = true
	gekozen = gekozen.filter(func(i: int) -> bool: return not ronde["jij"][i] in weg) if houd else []
	botsingen.clear()
	_bots = {}
	_woorden.clear()
	_lucht = {"jij": {}, "geit": {}}
	_praat("")
	_zet_dieren(false)
	for b: Button in [_vertel, _anders, _nieuw]: b.hide()
	_leg()

func _zet_dieren(dubbel: bool) -> void:
	for k: String in _wie: if is_instance_valid(_wie[k]): _wie[k].queue_free()
	_wie.clear()
	if _reiger == null: _reiger = _dier(REIGER, Vector2(122, 338), 3)
	for v: String in (["geit", "jij"] if dubbel else ["jij"]):
		_wie["kat." + v] = _dier(KAT, BIJ["begin"][0], 0)
		_wie["geit." + v] = _dier(GEIT, BIJ["begin"][1], 3)

func _dier(id: String, px: Vector2, kijkt: int) -> Node2D:
	var d: Node2D = DierScript.maak(_plein.plek, id, id, Platen.van_plek(_plein.plek, px), kijkt)
	_plein.add_child(d)
	return d

func _praat(z: String, wie := REIGER) -> void:
	_regel = z
	_zegt.verder = z != ""
	if z != "":
		_zegt.praat = true
		Geluid.speel("plop", -9.0)
	_zegt.set_meta("wie", wie)
	if wie == REIGER and z != "" and _reiger != null: _reiger.doe("praat", 1600)
	if wie == GEIT and z != "" and _wie.has("geit.jij") and is_instance_valid(_wie["geit.jij"]): _wie["geit.jij"].doe("praat", 1600)
	_leg()
	var nr := _beurt
	if z == "": return
	if await wacht(1.8) and nr == _beurt and _regel == z: _zegt.praat = false

## Geit zegt iets tussendoor; een tik, of even later, en het is weer weg.
func _even(z: String) -> void:
	_praat(z, GEIT)
	if await lees(leestijd(z) + 2.5) and _regel == z and fase == "kies": _praat("")

# ------------------------------------------------------------------ waar alles staat

func leg() -> void:
	if ronde.is_empty(): return
	var v := veilig()
	_tafel.size = size
	var breed := minf(v.size.x - 16.0, 560.0)
	var x := v.position.x + (v.size.x - breed) * 0.5
	var letter := 17 if not ruim() else 20
	for b: Button in [_vertel, _anders, _nieuw]: b.reset_size()
	var y := v.end.y - 6.0
	if fase == "kies":
		for i in range(4, -1, -1):
			var s: Control = _mijn[i]
			y -= s.zet(Z.ALLE[ronde["jij"][i]][1], breed, letter, 42.0)
			s.position = Vector2(x, y)
			s.gekozen = i in gekozen
			y -= 4.0
		y -= 44.0
		_vertel.position = Vector2(x + breed - _vertel.size.x, y - 3.0)
		_kop2 = Vector2(x + 2.0, y + 27.0)
		for i in range(2, -1, -1):
			var s: Control = _haar[i]
			s.heel = weer_heel.has(i)
			y -= s.zet(Z.ALLE[ronde["geit"][i]][2], breed, letter - 1, 32.0) + 4.0
			s.position = Vector2(x, y + 2.0)
		y -= 6.0
	else: y -= _film_hoog(breed, letter)
	for s: Control in _mijn + _haar: s.visible = fase == "kies"
	_b1.visible = not _bots.is_empty()
	_b2.visible = _b1.visible
	_ster_vlak.size = size
	_ster_vlak.queue_redraw()
	if fase == "film" and _regel == "":
		var yy := y + 9.0
		for i in 8:
			var id: String = ronde["jij"][i] if i < 5 else ronde["geit"][i - 5]
			if i < 5 and not i in gekozen or not Z.ALLE[id][3].keys().any(func(k: String) -> bool: return _nu.any(func(n: String) -> bool: return k.ends_with(n))): continue
			var s: Control = _mijn[i] if i < 5 else _haar[i - 5]
			s.heel = true
			s.gekozen = false
			s.visible = true
			yy += s.zet(Z.ALLE[id][1 if i < 5 else 2], breed, letter - (0 if ruim() else 1), 34.0) + 4.0
			s.position = Vector2(x, yy - s.size.y - 4.0)
	_onder = y
	schaal = size.x / 270.0
	toneel.scale = Vector2(schaal, schaal)
	toneel.position = Vector2((size.x - 270.0 * schaal) * 0.5, y - 352.0 * schaal)
	_zegt.visible = _regel != ""
	if _regel != "":
		var smal := breed if fase != "kies" else breed - 50.0
		_zegt.zet([_regel], smal, 18 if fase != "kies" else 17, str(_zegt.get_meta("wie", REIGER)))
		_zegt.position = Vector2(x + breed - smal, (y + 8.0) if fase != "kies" else v.position.y + 5.0)
	if not _bots.is_empty():
		var bh := _leg_bots(_bots, breed, letter)
		_b1.position = Vector2(x, y + 8.0)
		_b2.position = Vector2(x, y + 8.0 + _b1.size.y + 5.0)
		_zegt.position.y = y + 8.0 + bh + 7.0
	if fase == "af":
		_anders.position = Vector2(x + breed - _anders.size.x, v.end.y - _anders.size.y - 8.0)
		_nieuw.position = Vector2(x, v.end.y - _nieuw.size.y - 8.0)
		if not _anders.visible: _nieuw.position.x = x + breed - _nieuw.size.x
	_tafel.queue_redraw()
	queue_redraw()
var _kop2 := Vector2.ZERO

func _leg_bots(b: Dictionary, breed: float, letter: int) -> float:
	var h := 5.0
	for q: Array in [[_b1, b["een"]], [_b2, b["ander"]]]:
		var van_jou: bool = q[1][2] == "jij"
		q[0].kleur = Color("dcebf7") if van_jou else Color("f9dde0")
		h += q[0].zet(Z.ALLE[q[1][1]][1 if van_jou else 2], breed - 82.0, letter, 34.0)      # rechts blijft plaats voor de ster: die mag niet over een woord
	return h
## Zo hoog is de tafel onder de film: plaats voor de twee stroken die botsen, en voor wat Reiger daarvan zegt. Steeds even hoog, anders springt het beeld.
func _film_hoog(breed: float, letter: int) -> float:
	var h := 178.0
	for b: Dictionary in botsingen: h = maxf(h, _leg_bots(b, breed, letter) + maxf(82.0, _zegt.zet([Z.zegt_reiger(b)], breed, 18, REIGER)) + 30.0)
	return h if fase != "af" or botsingen.is_empty() else h + 50.0

func _teken_sterren() -> void:
	var f := Stijl.KNOP
	if not _bots.is_empty():
		var c := Vector2(_b1.position.x + _b1.size.x + 42.0, _b2.position.y - 2.0)
		_ster_vlak.draw_colored_polygon(_ster(c, 43.0 + sin(t * 6.0) * 2.0), Stijl.RAND)
		_ster_vlak.draw_colored_polygon(_ster(c, 39.0 + sin(t * 6.0) * 2.0), Color("ffe07a"))
		_ster_vlak.draw_string(f, c + Vector2(-f.get_string_size("BOTS", HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x * 0.5, 7.0), "BOTS", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("c24f4a"))
	if fase == "kies" and _wie.has("kat.jij") and is_instance_valid(_wie["kat.jij"]):          # dit ben jij: zonder dat bordje is het zomaar een kat
		var w := op_scherm(kop(_wie["kat.jij"]) + Vector2(-4, -3))
		var b := f.get_string_size("jij", HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		_ster_vlak.draw_colored_polygon(PackedVector2Array([w + Vector2(-7, -9), w + Vector2(7, -9), w + Vector2(0, 1)]), Stijl.RAND)
		_ster_vlak.draw_style_box(PixelVak.maak(Color("dcebf7"), Stijl.RAND, Vector2.ZERO, 0, 3), Rect2(w + Vector2(-b * 0.5 - 9.0, -33), Vector2(b + 18.0, 26)))
		_ster_vlak.draw_string(f, w + Vector2(-b * 0.5, -14), "jij", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Stijl.INKT)
	if fase == "kies": for i in 5: if _botst_met.has(ronde["jij"][i]):                  # deze botste net: dat is geen fout, maar nog eens hoeft niet
		var c: Vector2 = _mijn[i].position + Vector2(_mijn[i].size.x - 17.0, _mijn[i].size.y * 0.5)
		_ster_vlak.draw_colored_polygon(_ster(c, 14.0), Color("e8b64c"))
		_ster_vlak.draw_colored_polygon(_ster(c, 10.0), Color("ffe07a"))

func _draw() -> void:
	if fase != "kies": return
	draw_string(Stijl.KNOP, _kop2, ["Kies er drie die passen:", "Nog twee die passen:", "Nog een die past:", "Dit zeg jij:"][gekozen.size()], HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("fff3dc"))
	# een tabje aan haar bovenste strook: deze zijn van Geit
	var s: Control = _haar[0]
	var f := Stijl.KNOP
	var b := f.get_string_size("Geit zegt:", HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	var v := Rect2(s.position + Vector2(0, -25), Vector2(b + 46.0, 28))
	draw_style_box(PixelVak.maak(Color("f9dde0"), Stijl.RAND, Vector2.ZERO, 0, 3), v)
	var p := Platen.portret("geit", "neutraal", 0, "cafe")
	if p != null:
		var m := 27.0 / p.maat().y
		draw_texture_rect(p.tex, Rect2(v.position + Vector2(4, 1), p.maat() * m), false)
	draw_string(f, v.position + Vector2(36, 20), "Geit zegt:", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Stijl.INKT)

# ------------------------------------------------------------------ kiezen

func _neer(p: Vector2) -> void:
	if fase != "kies":
		schrik_op(p, _wie.values() + [_reiger])
		return
	for i in 5: if Rect2(_mijn[i].position, _mijn[i].size).has_point(p):
		if i in gekozen: gekozen.erase(i)
		else:
			if gekozen.size() == 3: gekozen.pop_front()
			gekozen.append(i)
		Geluid.speel("papier", -6.0)
		for j in 5: _mijn[j].gekozen = j in gekozen
		_vertel.visible = gekozen.size() == 3
		queue_redraw()
		return
	for i in 3: if Rect2(_haar[i].position, _haar[i].size).has_point(p) and not weer_heel.has(i):
		_even("Mmm. Die zin was lekker. Kijk maar wat er over is.")
		return
	schrik_op(p, _wie.values() + [_reiger])

func _hint(nr: int) -> void:
	if fase != "kies" or _regel != "": return
	if nr == 0: _even("Kies zinnen die bij de mijne passen. Anders loop ik straks dwars door je heen.")
	else:
		var i := randi() % 3
		weer_heel[i] = true                         # blijft het stil, dan spuugt ze er een uit
		_even("Ptoe. Deze smaakte naar inkt.")
		Geluid.speel("plop_los")

# ------------------------------------------------------------------ de film

func _film() -> void:
	_beurt += 1
	var nr := _beurt
	fase = "film"
	_vertel.hide()
	_regel = ""
	var jij: Array = gekozen.map(func(i: int) -> String: return ronde["jij"][i])
	var geit: Array = ronde["geit"]
	botsingen = Z.botst(jij, geit)
	_zet_dieren(true)
	_leg()
	Geluid.speel("film_nacht", -6.0)
	_f = [Z.feiten(jij, true), Z.feiten(geit)]
	_meng([])
	if not await lees(0.8) or nr != _beurt: return
	# 1. waar: ieder naar zijn plek. Is Geit in haar verhaal ergens anders, dan loopt ze eerst dwars door jou heen
	_toon_stroken([".plek"])
	for i in 2:
		var w: String = ["kat", "geit"][i]
		var plek := _twee(w + ".plek", "begin")
		for l in 2:
			var naar := Platen.van_plek(_plein.plek, BIJ[plek[l]][i])
			var punten := PackedVector2Array([naar])
			if l == 1 and i == 1 and plek[0] != plek[1]: punten = PackedVector2Array([Platen.van_plek(_plein.plek, BIJ[_twee("kat.plek", "begin")[0]][0]), naar])
			_wie[w + "." + ["jij", "geit"][l]].ga(punten)
	_meng([".plek"])
	if not await lees(3.0) or nr != _beurt: return
	if not await _laat_botsen(["geit.plek", "kat.plek"], nr): return
	# 2. wat ze deden
	if _gaat_over([".doet"]):
		_toon_stroken([".doet"])
		for w: String in ["kat", "geit"]:
			var doet := _twee(w + ".doet", "")
			for l in 2:
				_wie[w + "." + ["jij", "geit"][l]].houding = {"zit": "zit", "slaapt": "slaapt", "danst": "juich"}.get(doet[l], "")
				if doet[l] == "danst": Geluid.speel("tinkel", -6.0)
				if doet[l] == "slaapt": Geluid.speel("snurk", -6.0)
		_meng([".plek", ".doet"])
		if not await lees(1.8) or nr != _beurt: return
		if not await _laat_botsen(["geit.doet", "kat.doet"], nr): return
	# 3. de lucht
	if _gaat_over(["weer", "licht"]):
		_toon_stroken(["weer", "licht"])
		for k: String in ["weer", "licht"]:
			var q := _twee(k, "")
			_lucht["jij"][k] = q[0]
			_lucht["geit"][k] = q[1]
		if "regen" in _twee("weer", ""): Geluid.speel("druppel", -2.0)
		if not await lees(1.8) or nr != _beurt: return
		if not await _laat_botsen(["licht", "weer"], nr): return
	# 4. en wat je hoorde
	_toon_stroken(["geluid"])
	var gj: Array = _f[0].get("geluid", {}).keys()            # elk geluid dat genoemd is: in het midden als jullie het allebei zeggen, anders aan de kant van wie het zegt
	var gg: Array = _f[1].get("geluid", {}).keys()
	for g: String in gj + gg.filter(func(v: String) -> bool: return not v in gj):
		await _hoor(g, "jij" if g in gj else "geit", nr, g in gj and g in gg)
		if nr != _beurt or not is_inside_tree(): return
	if not await _laat_botsen(["geluid", "geit.wakker", "kat.wakker"], nr): return
	_klaar(nr)

## Zei er iemand iets over?
func _gaat_over(keys: Array) -> bool: return (_f[0].keys() + _f[1].keys()).any(func(k: String) -> bool: return keys.any(func(n: String) -> bool: return k.ends_with(n)))

var _f: Array = [{}, {}]
## Wat er over iets gezegd is, in twee lagen. Zegt iedereen hetzelfde (of zegt maar een er iets over), dan zijn ze gelijk.
func _twee(k: String, anders: String) -> Array:
	var w: Array = _f[0].get(k, {}).keys()
	for v: String in _f[1].get(k, {}): if not v in w: w.append(v)
	return [anders, anders] if w.is_empty() else [w[0], w[0]] if w.size() == 1 else [w[0], w[1]]

## De zinnen die je nu ziet gebeuren, onder het beeld.
func _toon_stroken(keys: Array) -> void:
	_nu = keys
	_leg()
var _nu: Array = []

## Zijn de verhalen het eens over iemand, dan is hij gewoon heel. Zijn ze het niet eens, dan loopt hij er twee keer.
func _meng(over: Array) -> void:
	for w: String in ["kat", "geit"]:
		var eens := over.all(func(k: String) -> bool: return _twee(w + k, "")[0] == _twee(w + k, "")[1])
		_wie[w + ".geit"].visible = not eens
		_wie[w + ".jij"].modulate = Color.WHITE if eens else JIJ
		_wie[w + ".geit"].modulate = ZIJ

func _laat_botsen(keys: Array, nr: int) -> bool:
	for b: Dictionary in botsingen:
		if not b["wat"] in keys: continue
		if b["ander"][2] == "geit": weer_heel[ronde["geit"].find(b["ander"][1])] = true
		var bij: Vector2 = Vector2(135, 120)
		if str(b["wat"]).contains("."): bij = _wie[str(b["wat"]).get_slice(".", 0) + ".geit"].position + Vector2(0, -34)
		_woorden.append({"tekst": "BOTS", "p": bij, "t": 0.0, "kleur": Color("d9625c"), "ster": true})
		Geluid.speel("bonk")
		_reiger.doe("schrik", 500)
		var z := Z.zegt_reiger(b)
		_bots = b
		_praat(z)
		if not await lees(leestijd(z) + 1.2) or nr != _beurt: return false
		_bots = {}
		_praat("")
	return nr == _beurt and is_inside_tree()

## Wat je hoort staat als woord in de lucht. Een geluid dat een paar keer klinkt staat als een trapje naar beneden: de woorden drijven omhoog, en zo valt er geen over het vorige
## (eerst stonden drie keer BOINK half over elkaar, en dat las als "BBOINK"). Zegt iedereen hetzelfde, dan staat het in het midden; anders aan de kant van wie het zegt.
func _hoor(g: String, v: String, nr: int, samen: bool = false) -> void:
	var p := Vector2(135, 84) if samen else Vector2(74 if v == "jij" else 196, 84 if g == "klok" else 150)
	var kleur := Color("3f78b5") if v == "jij" else Color("c24f6b")
	match g:
		"klok": for i in 3:
			Geluid.speel("boink" if Geluid.bestaat("boink") else "bord_aan", 0.0)
			_woorden.append({"tekst": "BOINK", "p": p + _trap(i, 3, "BOINK"), "t": 0.0, "kleur": kleur})
			if not await lees(0.6) or nr != _beurt: return
		"stil":
			_woorden.append({"tekst": "(stil)", "p": p, "t": 0.0, "kleur": kleur})
			if not await lees(1.3) or nr != _beurt: return
		"meeuw": for i in 2:
			Geluid.speel("krijs" if Geluid.bestaat("krijs") else "piep", -4.0)
			_woorden.append({"tekst": "KRIEE!", "p": p + _trap(i, 2, "KRIEE!"), "t": 0.0, "kleur": kleur})
			if not await lees(0.6) or nr != _beurt: return
		"toeter": for i in 3:
			Geluid.toon("toeter", [0, 4, -3][i], -3.0)
			_woorden.append({"tekst": "TOET", "p": p + _trap(i, 3, "TOET"), "t": 0.0, "kleur": kleur})
			if not await lees(0.45) or nr != _beurt: return
## Waar het zoveelste woord van een rijtje staat: elk een regel lager en een stukje naar rechts.
static func _trap(i: int, n: int, woord: String) -> Vector2:
	var b := Stijl.KNOP.get_string_size(woord, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	return Vector2((i - (n - 1) * 0.5) * b * 0.5, (i - (n - 1) * 0.5) * 24.0).round()

func _klaar(nr: int) -> void:
	fase = "af"
	if botsingen.is_empty():
		Geluid.speel("gelukt")
		for k: String in _wie: if _wie[k].houding in ["", "zit"]: _wie[k].doe("blij", 1400)
		bewaar("alibis", int(bewaard("alibis", 0)) + 1)
		_anders.hide()
		_nieuw.show()
		_nieuw.theme_type_variation = ""                 # nu is dit de knop om door te gaan
		_leg()
		_praat("Het klopt precies. Dan heeft niemand het gedaan. Dat zeg ik ook altijd.")
		if not await lees(5.0) or nr != _beurt: return
		_praat("Burp.", GEIT)
		_zegt.verder = false
		Geluid.toon("kwak_1", -7, 0.0)
		return
	_anders.show()
	_nieuw.show()
	_nieuw.theme_type_variation = "Zacht"
	_bots = botsingen[0]                            # de eerste blijft liggen: hier kun je iets aan doen
	_praat(BOTSZIN[_keer % BOTSZIN.size()] % ["Een", "Twee", "Drie", "Vier", "Vijf", "Zes"][mini(botsingen.size(), 6) - 1])
	_zegt.verder = false
	_keer += 1
const BOTSZIN := ["%s keer gebotst. Kijk. Deze twee passen niet bij elkaar.", "%s keer gebotst. Bijna geloofde ik jullie. Maar dit kan niet allebei.", "%s keer gebotst. Ik ontken dat ik moest lachen.", "%s keer gebotst. Jullie waren er dus wel. Alleen niet samen."]

func _tel(dt: float) -> void:
	for q: Dictionary in _woorden: q["t"] += dt
	_woorden = _woorden.filter(func(q: Dictionary) -> bool: return q["t"] < 1.9)
	_weer.queue_redraw()
	if not _bots.is_empty(): _ster_vlak.queue_redraw()

# ------------------------------------------------------------------ de lucht, half van jou en half van haar

func _teken_weer() -> void:
	var d := _weer
	for v: String in ["jij", "geit"]:
		var l: Dictionary = _lucht[v]
		if l.is_empty(): continue
		var half := 135.0
		var r := Rect2(-60, -60, half + 60.0, 420) if v == "jij" else Rect2(half, -60, 195, 420)
		if l.get("licht", "") == "nacht":
			d.draw_rect(r, Color(0.12, 0.14, 0.38, 0.55))
			for i in 16: d.draw_rect(Rect2(Vector2(r.position.x + fmod(i * 47.0, r.size.x), -30.0 + fmod(i * 31.0, 150.0)).round(), Vector2(2, 2)), Color(1, 1, 0.85, 0.5 + 0.5 * sin(t * 3.0 + i)))
		elif l.get("licht", "") == "dag": d.draw_rect(r, Color(1.0, 0.86, 0.4, 0.2 + 0.04 * sin(t * 2.0)))
		if l.get("weer", "") == "regen":
			d.draw_rect(r, Color(0.35, 0.42, 0.58, 0.32))
			for i in 46: d.draw_rect(Rect2(Vector2(r.position.x + fmod(i * 37.0 + t * 12.0, r.size.x), r.position.y + fposmod(t * 260.0 + i * 53.0, 410.0)).round(), Vector2(1, 7)), Color(0.86, 0.93, 1.0, 0.85))
	var f := Stijl.KNOP
	for q: Dictionary in _woorden:
		var g: float = minf(1.0, q["t"] * 6.0)
		var mt := 20 if q.has("ster") else 18
		var b := f.get_string_size(q["tekst"], HORIZONTAL_ALIGNMENT_LEFT, -1, mt).x
		var p: Vector2 = q["p"] + Vector2(-b * 0.5, -q["t"] * 9.0)
		if q.has("ster"): d.draw_colored_polygon(_ster(q["p"] + Vector2(0, -7.0 - q["t"] * 9.0), b * 0.78 * g), Color("ffe07a"))
		d.draw_string_outline(f, p, q["tekst"], HORIZONTAL_ALIGNMENT_LEFT, -1, mt, 5, Color("fffaf0", clampf((1.9 - q["t"]) * 3.0, 0, 1)))
		d.draw_string(f, p, q["tekst"], HORIZONTAL_ALIGNMENT_LEFT, -1, mt, Color(q["kleur"], clampf((1.9 - q["t"]) * 3.0, 0, 1)))

static func _ster(c: Vector2, r: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 20: p.append(c + Vector2(r * (1.0 if i % 2 else 0.66), 0).rotated(i * TAU / 20.0) * Vector2(1, 0.62))
	return p

# ------------------------------------------------------------------ voor de proef

func stand() -> Dictionary:
	return {"spel": "alibi", "fase": fase, "jij": ronde.get("jij", []), "geit": ronde.get("geit", []), "past": ronde["goed"][0].map(func(id: String) -> int: return ronde["jij"].find(id)) if not ronde.get("goed", []).is_empty() else [], "gekozen": gekozen, "botst": botsingen.size(), "zegt": _regel}
func vlakken() -> Dictionary:
	var uit := {}
	if fase == "kies": for i in 5: uit["zin%d" % i] = Rect2(_mijn[i].position, _mijn[i].size)
	return uit
## De proef: drie zinnen die passen, of juist niet.
func kies_goed() -> void: _kies_zelf(stand()["past"])
func kies_mis() -> void:
	for nodig: int in [2, 1]:                                  # liefst een drietal dat twee keer botst; is dat er deze ronde niet (een op de vijf), dan een dat een keer botst
		for d: Array in Z.drietallen([0, 1, 2, 3, 4]): if Z.botst(d.map(func(i: int) -> String: return ronde["jij"][i]), ronde["geit"]).size() >= nodig: return _kies_zelf(d)
func _kies_zelf(d: Array) -> void:
	gekozen = d.duplicate()
	for j in 5: _mijn[j].gekozen = j in gekozen
	_vertel.visible = true
	queue_redraw()
