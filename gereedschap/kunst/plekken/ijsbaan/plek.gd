# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De ijsbaan: een bevroren vaart in de polder, laat op een wintermiddag. Links de koek-en-zopietent, daarnaast de vaart die naar de einder loopt, rechtsachter een rij stoeltjes met schoenen eronder.
## Het vreemde: rechts ligt een deurmat voor een wak, er steekt een kachelpijp uit het ijs, en onder het ijs branden lampen. Daar woont iemand.
##   modellen.gd  de tent, de stoeltjes, de slee, de palen      plat.gd  de molen, het wak met wie erin woont, de hengel, de muts, de krassen, de lampjes      texturen.gd  sneeuw en ijs
## `krassen` begint leeg (`niets`): krassen#0 tot krassen#3 is een spoor dat steeds langer wordt. Het ijs daaronder is leeg, tussen [58, 196] en [176, 292].
const Plat := preload("res://plekken/ijsbaan/plat.gd")
const Mod := preload("res://plekken/ijsbaan/modellen.gd")
const Tex := preload("res://plekken/ijsbaan/texturen.gd")
const Kleur := preload("res://plekken/dashuis/kleur.gd")
const Weer := preload("res://plekken/gracht/weer.gd")

const O := Vector2i(135, 110)
const ZON := Vector2i(216, 80)
const LANG := 2.1                  ## zoveel langer zijn de schaduwen: de zon staat laag
const TENT := Vector2i(44, 196)
const WAK := Vector2i(222, 262)
const RAMEN := [[0.21, 0.50], [0.58, 0.50]]      ## de dakramen: hoe ver langs de nok, en hoe ver naar de goot
const DAG := [Color("#86ACDB"), Color("#9DBBE0"), Color("#B9C9E4"), Color("#D5D2E3"), Color("#EBD5DA"), Color("#F8D6C6"), Color("#FFDCB0"), Color("#FFE6B4")]
const AVOND := [Color("#2F3871"), Color("#3E4580"), Color("#56538F"), Color("#75659D"), Color("#9A7BA6"), Color("#C294A6"), Color("#E6AEA0"), Color("#F8C79C")]

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [(s + d) / 2.0, (s - d) / 2.0]

static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%s" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	return {
		"naam": "De ijsbaan", "gebied": "later", "geluid": "winter", "avond": true, "vloer_op_water": true,
		"vloer": [v(100, 214), v(150, 176), v(188, 172), v(262, 206), v(262, 342), v(20, 342), v(20, 282), v(66, 258)],
		"staan": {"speler": v(100, 318) + [1], "maatje": v(156, 330) + [2], "tent": v(92, 246) + [2], "wak": v(164, 282) + [0], "stoelen": v(212, 206) + [1], "ver": v(146, 184) + [0]},
		"eigen_zit": ["wak", "ver"],
		"uitgangen": [
			{"id": "vaart", "naar": "dorpsplein", "vlak": [138, 112, 48, 46], "loop": v(160, 182), "richting": "achter"},
			{"id": "kant", "naar": "", "vlak": [0, 262, 36, 48], "loop": v(28, 290), "richting": "links"}],
		"grapjes": [
			{"id": "tent", "ding": "tent", "vlak": [16, 128, 84, 92], "geluid": "doek", "doet": [{"schud": 1}, {"beeld": "tent#dicht", "ms": 700}, {"beeld": "tent#kier", "ms": 1100}, {"beeld": "tent#open", "ms": 100}]},
			{"id": "wak", "ding": "wak", "vlak": [194, 240, 50, 42], "geluid": "plop",
				"doet": b_("wak", [["bel", 300], ["0", 200], ["bel", 260], ["1", 900], ["2", 160], ["1", 900], ["0", 100]]),
				"derde": b_("wak", [["bel", 300], ["1", 700], ["3", 260], ["4", 260], ["3", 260], ["4", 260], ["1", 400], ["0", 100]])},
			{"id": "hengel", "ding": "hengel", "vlak": [232, 200, 38, 38], "geluid": "plop", "doet": b_("hengel", [["1", 200], ["0", 260], ["2", 420], ["1", 200], ["2", 700], ["0", 100]])},
			{"id": "muts", "ding": "muts", "geluid": "giechel", "doet": b_("muts", [["1", 700], ["2", 220], ["1", 500], ["3", 200], ["2", 200], ["3", 300], ["0", 100]])},
			{"id": "slee", "ding": "slee", "geluid": "schuif", "doet": [{"schuif": [8, 4], "ms": 220}, {"schuif": [6, 3], "ms": 300}, {"wacht": 400}, {"terug": true}]},
			{"id": "stoeltje", "ding": "stoeltje", "geluid": "schuif", "doet": b_("stoeltje", [["1", 160], ["2", 160], ["3", 160], ["0", 160], ["1", 200], ["2", 240], ["3", 300], ["0", 100]])},
			{"id": "pijp", "ding": "rook", "vlak": [162, 158, 36, 50], "geluid": "poef", "doet": [{"beeld": "rook#kring", "ms": 900}, {"beeld": "rook#0", "ms": 100}, {"deeltjes": "stof"}]}],
		"verstop": [
			{"id": "bij_tent", "x": v(100, 226)[0], "z": v(100, 226)[1], "y": 0, "achter": ""},
			{"id": "bij_mat", "x": v(190, 290)[0], "z": v(190, 290)[1], "y": 0, "achter": ""},
			{"id": "onder_stoel", "x": v(238, 204)[0], "z": v(238, 204)[1], "y": 0, "achter": ""},
			{"id": "vooraan", "x": v(214, 334)[0], "z": v(214, 334)[1], "y": 0, "achter": ""}],
	}

func los(ding_id: String, naam: String, px: float, py: float, beeld := 1, op := {}) -> void:
	var w := v(px, py)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id, "blok": false}.merged(op, true))

func op_sneeuw(naam: String, px: float, py: float, op := {}) -> void:
	var w := v(px, py + BANK)
	zet(naam, w[0], w[1], {"y": BANK / 2.0, "los": false}.merged(op, true))

const BANK := 6                    ## zo hoog ligt de sneeuw boven het ijs, in pixels

func bouw_boven() -> void:
	maat(270, BOVEN)
	lucht([Color("#6F97CC"), Color("#7AA1D3"), DAG[0]], BOVEN, {"avond": [Color("#1C234F"), Color("#252D60"), AVOND[0]]})
	if not avond: Weer.veeg(self, 90, 84, 130, 5, Color("#F4E4E6"), 0.5)

func bouw() -> void:
	maat(270, 360, O)
	var n := avond
	tint = Vector3(0.46, 0.52, 0.80)
	# --- de lucht en wat je ver weg ziet
	lucht(DAG, 112, {"avond": AVOND, "zon": ZON, "maan": Vector2i(70, 34)})
	var wk := Color("#FFE9DC") if not n else Color("#8C77A6")
	for q: Array in [[62, 24, 150, 2], [196, 40, 120, 4], [110, 58, 90, 7], [236, 62, 70, 9]]: Weer.veeg(self, q[0], q[1], q[2], q[3], wk, 0.7)
	var nk := Color("#FBDCC4") if not n else Color("#A58BB0")
	verte("bos/ver", 108, 9, {"zaad": 5, "nevel": 0.50, "nevelkleur": nk, "schuif": 20})
	verte("huizen/toren", 109, 15, {"zaad": 9, "nevel": 0.34, "nevelkleur": nk, "schuif": 128})
	# --- sneeuw, en het ijs erin
	grond("eigen/sneeuw", 112, {"zij": "eigen/sneeuw"})
	var ijs := veelhoek([v(157, 110), v(148, 119), v(160, 128), v(148, 140), v(112, 152), v(94, 172), v(96, 204), v(84, 232), v(52, 250), v(-20, 262), v(-20, 336), v(36, 350), v(70, 380), v(212, 380), v(238, 352), v(290, 332),
		v(290, 178), v(236, 164), v(190, 152), v(176, 140), v(188, 128), v(172, 119), v(163, 110)]).ruw(2.2, 11.0, 3)
	water(ijs, {"diep": 0, "soort": "eigen/ijs", "oever": "", "glooi": false})
	verhoog(zonder(overal(), ijs), BANK, 2.6)
	vlak(strook([v(36, 252), v(70, 236), v(104, 222)], 13).ruw(3), "eigen/pad", {"rafel": 0.8})
	na_grond(_grond_af)
	# --- links: de molen en de tent
	op_sneeuw("molen", 118, 112, {"ver": true, "p": {"nacht": n}})
	var w := v(118, 112 + BANK)
	ding("wieken", "wieken", w[0], w[1], 4, {"y": BANK / 2.0, "ver": true, "ms": 420, "als": "wieken"})
	for q: Array in [[26, 124, 0.50, 3], [56, 118, 0.36, 5], [192, 118, 0.36, 7], [208, 125, 0.52, 2], [232, 136, 0.78, 4]]: op_sneeuw("wilg_", q[0], q[1], {"p": {"maat": q[2], "zaad": q[3], "nacht": n}})
	ding("schaatsers", "schaatsers", v(158, 132)[0], v(158, 132)[1], 6, {"als": "schaatsers", "ver": true, "ms": 420})
	_tent()
	# --- rechtsachter: de rij stoeltjes, met schoenen die wachten
	for q: Array in [[184, 153, 3], [205, 168, 0], [229, 180, 1], [253, 192, 2]]:
		zet("stoel_", v(q[0], q[1])[0], v(q[0], q[1])[1], {"blok": true, "p": {"kleur": q[2]}})
	op_sneeuw("paal_", 262, 156, {"p": {"hoog": 34}})
	# --- het huis onder het ijs: de pijp, de mat, het wak
	zet("pijp", v(176, 210)[0], v(176, 210)[1])
	los("rook", "rook", 176, 186, 4, {"ms": 360, "d": 24})
	beeldje("rook#kring", "rook", {"kring": true})
	zet("mat_", v(191, 279)[0], v(191, 279)[1], {"ver": true})
	for k: String in ["0", "1", "2", "3", "4", "bel"]: beeldje("wak#" + k, "wak", {"doet": k})
	var ww := v(WAK.x, WAK.y)
	dingen.append({"id": "wak", "plaat": "wak#0", "x": ww[0], "z": ww[1], "y": 0, "d": -8, "ver": false, "beeld": ["wak#0"], "ms": 400, "lus": false})
	los("hengel", "hengel", 256, 278, 3, {"lus": false})
	# --- los op het ijs
	los("stoeltje", "stoel_", 130, 202, 4, {"lus": false, "p": {"kleur": 4, "draait": true}, "schaduw": true})
	los("slee", "slee_", 42, 312, 1)
	los("muts", "muts", 212, 326, 4, {"lus": false})
	los("krassen", "krassen", 0, 0, 4, {"ver": true, "lus": false})
	_plat_op("krassen")
	platen["niets"] = Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	dingen[-1].beeld = ["niets"]
	dingen[-1].plaat = "niets"
	# --- lampjes van de tent naar de paal
	for k: String in ["uit", "aan"]: beeldje("lampjes#" + k, "lampjes", {"aan": k == "aan"})
	dingen.append({"id": "lampjes", "plaat": "lampjes#" + ("aan" if n else "uit"), "x": 0.0, "z": 0.0, "y": 0, "d": 0, "ver": false, "beeld": ["lampjes#uit"], "ms": 400, "lus": false})
	_plat_op("lampjes")
	dingen[-1].d = 36
	los("ganzen", "ganzen", 0, 0, 4, {"ver": true, "ms": 300})
	_plat_op("ganzen")
	los("glinster", "glinster", 0, 0, 4, {"ver": true, "ms": 420})
	_plat_op("glinster")
	vooraan("riet_", 262, 364, {"zaad": 2})
	vooraan("riet_", 6, 368, {"zaad": 5, "kort": true})
	# --- licht
	lichtje(v(70, 200)[0], v(70, 200)[1], 12, 58)
	lichtje(v(92, 232)[0], v(92, 232)[1], 0, 44)
	lichtje(v(262, 156)[0], v(262, 156)[1], 32, 34)
	lichtje(v(206, 262)[0], v(206, 262)[1], 6, 30)
	Kleur.minder(self)

## Dit ding is getekend op een doek zo groot als het beeld: zijn voetpunt is de hoek linksboven.
func _plat_op(wie: String) -> void:
	for d in dingen: if d.id == wie:
		d["x"] = (0.0 - O.y + (0.0 - O.x) / 2.0) / 2.0
		d["z"] = (0.0 - O.y - (0.0 - O.x) / 2.0) / 2.0

func _tent() -> void:
	var w := v(TENT.x, TENT.y + BANK)
	for k: String in ["open", "kier", "dicht"]: beeldje("tent#" + k, "tent_", {"stand": k, "nacht": false})
	ding("tent", "tent_", w[0], w[1], 1, {"als": "tent", "y": BANK / 2.0, "p": {"stand": "open", "nacht": avond}, "spiegel": true, "d": 6})
	dingen[-1].beeld = ["tent#open"]
	dingen[-1].plaat = "tent#open"
	platen.erase("tent#0")
	los("damp", "damp", 84, 176, 4, {"ms": 300, "d": 60})

# ------------------------------------------------------------------ op de grond, als die klaar is

func _grond_af() -> void:
	_verte()
	_onder_ijs()
	_sporen()

## 's Avonds: het licht uit de dakramen trekt door het ijs, en het maanlicht ligt op de vaart.
func maak_af() -> Image:
	var img := super()
	if not avond: return img
	for y in range(196, 280):
		for x in range(140, 250):
			if _laag[y * b + x] != WATER: continue
			var beste := 9.0
			for r: Array in RAMEN:
				var m := Vector2(170, 211) + Vector2(58, 29) * float(r[0]) + Vector2(-21, 24) * float(r[1])
				beste = minf(beste, Vector2((x - m.x) / 30.0, (y - m.y) / 20.0).length())
			if beste > 1.0 or _gloei.has(_kl[y * b + x]): continue
			var t := ceilf((1.0 - beste) * 6.0 + ((x + y) % 2) * 0.4) / 6.0
			punt(x, y, Color("#FFC873"), 0.52 * t)
	for y in range(116, 200):
		for x in range(120, 200):
			if _laag[y * b + x] == WATER and y % 2 == 0 and Ruis.punt(x / 5, y, 8) < 0.34 - absf(x - 158.0) * 0.006: punt(x, y, Color("#FFE9C4"), 0.5)
	return _naar_image()

## Hoe verder weg, hoe meer de sneeuw de kleur van de lucht krijgt; en een baan licht van de zon op het ijs.
func _verte() -> void:
	var gloed := Color("#FFE0BC") if not avond else Color("#C79CAB")
	for y in range(104, 240):
		for x in b:
			var i := y * b + x
			if _laag[i] == GROND:
				var t := clampf((150.0 - y) / 62.0, 0.0, 0.6)
				if t > 0.0: punt(x, y, gloed, floorf(t * 8.0 + ((x + y) % 2) * 0.5) / 8.0)
			elif _laag[i] == WATER and not avond:
				var af := absf(x - ZON.x + (y - 112) * 0.10) / (6.0 + (y - 112) * 0.20)
				if af < 1.0 and y % 2 == 0 and Ruis.punt(x / 5, y, 3) < 0.80 - af * 0.62 - (y - 112) * 0.0038: punt(x, y, Color("#FFF1CE"), 0.80)
	# slootjes en hekjes in de verte
	for q: Array in [[8, 120, 60], [206, 117, 262], [20, 130, 48]]:
		for x in range(q[0], q[2]): if Ruis.punt(x / 3, q[1], 2) < 0.8: punt(x, q[1] + int(sin(x * 0.07) * 1.5), Color("#B9B6D2") if not avond else Color("#6E6391"), 0.8)

## Het dak onder het ijs: donker en wazig, met twee dakramen waar licht brandt. De pijp komt eruit, en het wak ligt ernaast: dat is de voordeur.
func _onder_ijs() -> void:
	const NOK_A := Vector2(170, 211)
	const LANGS := Vector2(58, 29)                                        # zo loopt de nok
	const VOOR := Vector2(-21, 24)                                        # en zo ver komt het dak naar je toe
	const ACHTER := Vector2(13, -8)
	for y in range(190, 276):
		for x in range(136, 252):
			if _laag[y * b + x] != WATER: continue
			var q := Vector2(x + (Ruis.vlek(x, y * 2.0, 9.0, 21) - 0.5) * 3.4, y + (Ruis.vlek(x, y * 2.0, 7.0, 22) - 0.5) * 2.4) - NOK_A
			var kant: Vector2 = VOOR
			var t := 0.58
			var det := LANGS.x * VOOR.y - LANGS.y * VOOR.x
			var w := (LANGS.x * q.y - LANGS.y * q.x) / det                      # dwars: 0 op de nok, 1 aan de goot
			if w < 0.0:
				kant = ACHTER
				t = 0.40
				det = LANGS.x * ACHTER.y - LANGS.y * ACHTER.x
				w = (LANGS.x * q.y - LANGS.y * q.x) / det
			var u := (q - kant * w).dot(LANGS) / LANGS.length_squared()          # langs de nok
			var af := maxf(maxf(-u, u - 1.0) * 62.0, maxf(w - 1.0, 0.0) * kant.length())
			if af > 4.0 or w > 1.2: continue
			if af > 0.0:
				if (x + y) % 2 == 0: punt(x, y, Color("#4C7C96"), 0.30 * (1.0 - af / 4.0))
				continue
			punt(x, y, Color("#3F718E"), t)
			if w < 0.06: punt(x, y, Color("#D8ECEA"), 0.45)
			elif kant == VOOR:
				var rij := posmod(int(w * 24.0), 6)
				if rij == 0 or (rij < 4 and posmod(int(u * 62.0) + int(w * 4.0) * 3, 7) == 0): punt(x, y, Color("#2F5C7A"), 0.34)
			for r: Array in RAMEN:                       # de dakramen
				if kant != VOOR: continue
				var d := maxf(absf(u - r[0]) / 0.115, absf(w - r[1]) / 0.27)
				if d < 1.0:
					var kruis := absf(u - r[0]) < 0.014 or absf(w - r[1]) < 0.035
					punt(x, y, Color("#E0A766") if kruis else (Palet.LICHT if d < 0.66 else Palet.LICHT_D), 1.0 if avond else 0.96)
				elif d < 1.22: punt(x, y, Color("#2F5C7A"), 0.5)
				elif d < 2.0: punt(x, y, Color("#FFDD9A"), (0.34 if d < 1.55 else 0.18) * (1.0 if (x + y) % 2 == 0 else 0.5))

## Oude krassen van schaatsen, zachtjes, en niet waar het spel tekent; en een sneeuwrandje dat iemand heeft weggeveegd.
func _sporen() -> void:
	var wit := Color("#F2FAF8") if not avond else Color("#C9D4EC")
	for q: Array in [[150, 150, 40, 14, 0.2, 2.6], [176, 178, 46, 16, 2.9, 5.4], [30, 300, 60, 20, -1.3, 0.9], [236, 316, 44, 20, 1.9, 4.3], [96, 340, 90, 16, 3.5, 5.8], [224, 290, 30, 12, 3.4, 6.1], [60, 276, 50, 10, 3.6, 5.6]]:
		var stap := int(absf(q[5] - q[4]) * q[2])
		for i in stap:
			var a: float = lerpf(q[4], q[5], float(i) / stap)
			var x := roundi(q[0] + cos(a) * q[2])
			var y := roundi(q[1] + sin(a) * q[3])
			if x < 0 or y < 0 or x >= b or y >= h or _laag[y * b + x] != WATER or Ruis.punt(i / 9, int(q[0]), 5) < 0.18: continue
			punt(x, y, wit, 0.62)
			if y + 1 < h: punt(x, y + 1, Color("#5F93AB"), 0.20)
	# een barst
	var p := Vector2(262, 250)
	for i in 64:
		p += Vector2(-1.0 - 0.3 * Ruis.punt(i, 1, 4), (Ruis.punt(i / 4, 2, 4) - 0.42) * 1.9)
		if p.x < 0 or p.y >= h or _laag[int(p.y) * b + int(p.x)] != WATER: continue
		if p.x < 200: break
		punt(int(p.x), int(p.y) + 30, wit, 0.8)
		punt(int(p.x), int(p.y) + 31, Color("#5F93AB"), 0.25)

## Het ijs is geen water: wat erin spiegelt is wazig, en verdwijnt gauw.
func _spiegel(naam: String, x: float, z: float, op: Dictionary) -> void:
	var vx = _model(naam, op.get("p", {}))
	if not vx is Array or vx.is_empty() or naam in ["pijp", "slee_"]: return
	var om_: Array = []
	for q in vx: om_.append({"x": q["x"], "y": -q["y"], "z": q["z"], "k": q["k"]})
	var pl: Art.Plaat = Art.bak(om_, false)
	var bij := pixel(x, z, -float(op.get("y", 0.0)) - 1.0)
	var top := -1
	for yy in pl.img.get_height():
		var py := bij.y + pl.dy + yy
		if py < 0 or py >= h: continue
		for xx in range(1, pl.img.get_width() - 1):
			var px := bij.x + pl.dx + xx
			if px < 0 or px >= b or _laag[py * b + px] != WATER: continue
			if top < 0: top = py
			var som := Color(0, 0, 0, 0)
			for d: int in [-1, 0, 1]:
				var c := pl.img.get_pixel(xx + d, yy)
				if c.a > 0.5: som += c
			if som.a < 2.5: continue
			var t := 0.34 * (1.0 - clampf((py - top) / 54.0, 0.0, 1.0))
			if t > 0.03: punt(px, py, Color(som.r / 3.0 * 0.85, som.g / 3.0 * 0.92, som.b / 3.0 * 0.96), floorf(t * 16.0 + ((px + py) % 2) * 0.5) / 16.0)

## De zon staat laag: langere schaduwen dan in plekbouw.gd.
func _schaduw_en_blok(naam: String, x: float, z: float, op: Dictionary, p: Dictionary) -> void:
	super(naam, x, z, op, p)
	if op.get("ver", false) or not op.get("schaduw", true): return
	var vx = _model(naam, p)
	if not vx is Array: return
	var y0: float = op.get("y", 0.0)
	for q in vx:
		var y: float = q["y"] + y0
		if y < 0.0 or (int(q["x"]) + int(q["y"]) + int(q["z"])) & 1: continue      # de helft is genoeg: de buren vullen het op
		for f: float in [1.3, 1.65, LANG]:
			var xi := roundi(x + q["x"] + SCHADUW_X * f * (y + 1.0))
			var zi := roundi(z + q["z"] + SCHADUW_Z * f * (y + 1.0))
			if _in(xi, zi): _sch[_i(xi, zi)] = 1

## Wat licht geeft krijgt ook een avondplaat, met de lampen aan.
func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	if avond_ == null: return
	for d in dingen:
		if not d.id in ["tent", "lampjes", "wak"]: continue
		for naam: String in platen.keys():
			if not naam.begins_with(d.id + "#") or naam.contains("@"): continue
			var bron: Art.Plaat = avond_._plaat("tent_", {"stand": naam.split("#")[1], "nacht": true}) if d.id == "tent" else platen[naam]
			platen[naam + "@avond"] = avond_.nachtplaat(bron, avond_.pixel(d.x, d.z, d.y))
		d["avond"] = ("lampjes#aan" if d.id == "lampjes" else d.beeld[0]) + "@avond"
