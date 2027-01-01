# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De huizen van Monding: hoge gevels van oude baksteen, een pakhuis met luiken en een takel, en het hotel. Ook voor de regenbrug.
## Raam, deur, luik en de vorm van de top komen uit plekken/markt van Leesspel (zelfde eigenaar, GPL-3.0), hier met andere kleuren en meer steen.
## Een gevel staat met zijn voorkant op z = 0, breed langs x, en het lijf erachter (z onder nul). Met "om": true kijkt hij naar +x (rechtsonder).
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

const WIT: Array = Palet.WITHOUT
const ROOD_STEEN := [Color("#DDA891"), Color("#C78674"), Color("#AF6F64"), Color("#8E5A57"), Color("#704A4C")]
const BRUIN_STEEN := [Color("#B89586"), Color("#9A7A70"), Color("#806460"), Color("#685152"), Color("#524146")]
const OKER_STEEN := [Color("#F0DBB0"), Color("#E2C591"), Color("#CCA877"), Color("#AF8A66"), Color("#8D6E5A")]
const GRIJS_STEEN := [Color("#D3D6D8"), Color("#BAC1C9"), Color("#9EA8B5"), Color("#818C9E"), Color("#677187")]
const IVOOR := [Color("#FFF6E0"), Color("#F8E9CC"), Color("#E9D4B4"), Color("#D2B798"), Color("#B19682")]
const LEI := [Color("#A9B4C9"), Color("#8894AF"), Color("#717E9C"), Color("#5E6A88"), Color("#4D5874")]
const GROEN := [Color("#A8CDB9"), Color("#7FB09D"), Color("#5E9384"), Color("#477769"), Color("#385F56")]      ## deuren en luiken, bijna zwartgroen
const KOPER := [Color("#D5EBD6"), Color("#AFD6C2"), Color("#89BCAA"), Color("#689E92"), Color("#528079")]
const BORDEAUX := [Color("#E8A9A0"), Color("#C9726F"), Color("#A84F57"), Color("#873E4C"), Color("#6A3141")]
const IJZER := [Color("#7E8496"), Color("#636A7E"), Color("#4E556A"), Color("#3E4459")]

static var slaapt := false          ## midden in de nacht: achter geen raam brandt nog licht (de regenbrug)

static func om(v: Array, p: Dictionary) -> Array: return Vorm.draai(v) if p.get("om", false) else v

## Glas: overdag een veeg lucht erin; 's avonds brandt er licht, maar niet overal (`aan`: dit raam wel).
static func glas(nacht: bool, x: int, y: int, aan := true) -> Color:
	if nacht:
		if slaapt or not aan: return Palet.GROT[4]
		return Palet.LICHT if (x + y) % 5 else Palet.LICHT_D
	return Color("#DCEBEE") if posmod(x - y, 7) in [0, 1] else Color("#A9C4D2")

static func raam(v: Array, x: int, y: int, b: int, h: int, nacht: bool, o := {}) -> void:
	var lijst: Array = o.get("lijst", WIT)
	var aan: bool = o.get("aan", Ruis.punt(x, y, o.get("zaad", 1)) < 0.62) and not slaapt
	Vorm.bx(v, x - 1, y - 1, 1, b + 2, h + 2, 1, lijst[1])
	Vorm.bx(v, x - 1, y + h, 1, b + 2, 1, 2, lijst[0])                      # de latei
	for i in b:
		for j in h:
			if i == b / 2 or j == h * 2 / 3: continue
			var k := glas(nacht, x + i, y + j, aan)
			if o.get("gordijn", false) and j < h * 2 / 3 and (i < 1 or i > b - 2): k = WIT[1] if not nacht else (Palet.LICHT_D if aan else Palet.GROT[3])
			Vorm.bx(v, x + i, y + j, 1, 1, 1, 1, k)
	Vorm.bx(v, x - 1, y - 2, 1, b + 2, 1, 2, lijst[1])
	if o.has("luik"):
		for x0 in [x - 5, x + b + 1]: luik(v, x0, y - 1, 4, h + 2, o["luik"])
	if o.has("bloem"):
		Vorm.bx(v, x - 1, y - 3, 2, b + 2, 3, 2, Palet.HOUT[4])
		for i in b + 2: Vorm.bx(v, x - 1 + i, y, 2 + i % 2, 1, 1 + int(i % 3 == 0), 1, [Palet.LOOF[4], o["bloem"][2], Palet.LOOF[3], o["bloem"][1]][Ruis.heel(i, x, 2) % 4])

static func luik(v: Array, x: int, y: int, b: int, h: int, rij: Array) -> void:
	Vorm.bx(v, x, y, 1, b, h, 1, rij[3])
	for i in range(1, b - 1):
		for j in range(1, h - 1):
			if j != h / 2: Vorm.bx(v, x + i, y + j, 1, 1, 1, 1, rij[2])

static func deur(v: Array, x: int, rij: Array, nacht: bool, b := 12) -> void:
	Vorm.bx(v, x, 0, 1, b, 25, 1, WIT[1])
	Vorm.bx(v, x - 1, 24, 1, b + 2, 2, 2, WIT[0])
	Vorm.bx(v, x + 1, 0, 1, b - 2, 19, 1, rij[3])
	for i in range(1, b - 3):
		for j in range(2, 17):
			if j in [8, 9] or i == (b - 2) / 2: continue
			Vorm.bx(v, x + 1 + i, j, 1, 1, 1, 1, rij[2])
	for i in b - 2:
		for j in 3: Vorm.bx(v, x + 1 + i, 20 + j, 1, 1, 1, 1, glas(nacht, i, j))
	Vorm.bx(v, x + b - 4, 9, 2, 1, 2, 1, Palet.GEEL[3])
	Vorm.bx(v, x - 1, 0, 1, b + 2, 2, 3, Palet.STEEN[2])                     # twee treden
	Vorm.bx(v, x - 2, 0, 1, b + 4, 1, 5, Palet.STEEN[1])

static func top(vorm: String, x: int, b: int) -> int:
	var r := mini(x, b - 1 - x)
	match vorm:
		"trap": return mini(r / 3, (b / 2 - 3) / 3) * 4
		"klok":
			var t := (r + 1.0) / (b / 2.0)
			if t < 0.34: return roundi(1 + t * 6.0)
			return roundi(4.0 + 11.0 * sqrt(clampf((t - 0.34) / 0.60, 0.0, 1.0)))
		"tuit": return mini(r + 1, b / 2 - 2)
		"hals": return 14 if r > b / 2 - 6 else mini(3, r / 2)
	return 0

## breed, hoog (muur), top ("trap" "klok" "tuit" "hals" "lijst"), muur, dak, luik (rijen), soort ("pakhuis" of ""), nacht, zaad, schoorsteen, diep.
static func huis(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("breed", 24)
	var h: int = p.get("hoog", 40)
	var vorm: String = p.get("top", "trap")
	var muur: Array = p.get("muur", ROOD_STEEN)
	var dak: Array = p.get("dak", LEI)
	var nacht: bool = p.get("nacht", false)
	var zaad: int = p.get("zaad", 1)
	var diep: int = p.get("diep", 15)
	var c := (b - 1) / 2.0
	var tops := PackedInt32Array()
	var hoogst := h
	for x in b:
		var y := h + top(vorm, x, b)
		tops.append(y)
		hoogst = maxi(hoogst, y)
	# het dak achter de gevel, met de nok naar achteren
	var nok := maxi(hoogst - 4, h + 5)
	for z in range(-diep, 0):
		for x in b:
			var t := 1.0 - absf(x - c) / (c + 0.5)
			var y := h - 3 + roundi(t * (nok - h + 3))
			var k: Color = dak[3] if posmod(z, 4) == 0 else dak[1 + Ruis.heel(x / 3, floori(z / 4.0), zaad) % 2]
			Vorm.bx(v, x, y - 2, z, 1, 3, 1, k)
		Vorm.bx(v, b - 1, 0 if z > -3 else h - 16, z, 1, h - 4 if z > -3 else 12, 1, muur[2])
	# de voorkant: steen voor steen, met hier en daar een donkere of een lichte
	for x in b:
		for y in tops[x]:
			var rij := y / 2
			var t := Ruis.punt(floori((x + (rij % 2) * 2) / 4.0), rij, zaad)
			var k: Color = muur[1]
			if y < 4: k = Palet.STEEN[4] if (x + zaad) % 7 == 0 or y == 3 else Palet.STEEN[3]
			elif t < 0.13: k = muur[2]
			elif t > 0.90: k = muur[0].lerp(muur[1], 0.5)
			elif Ruis.vlek(x + zaad * 40, y, 11.0, zaad) < 0.30: k = muur[1].lerp(muur[2], 0.5)
			v.append({"x": x, "y": y, "z": 0, "k": k})
		var buur := mini(tops[maxi(0, x - 1)], tops[mini(b - 1, x + 1)])
		Vorm.bx(v, x, mini(tops[x] - 2, buur - 1), 1, 1, tops[x] - mini(tops[x] - 2, buur - 1) + 1, 1, WIT[1])
		v.append({"x": x, "y": tops[x], "z": 0, "k": WIT[0]})
	Vorm.bx(v, 0, h - 1, 1, b, 1, 1, WIT[1])
	if vorm == "lijst":
		Vorm.bx(v, -1, h - 3, 1, b + 2, 3, 2, WIT[1])
		Vorm.bx(v, -1, h, 0, b + 2, 1, 4, WIT[0])
		for x in range(0, b, 3): Vorm.bx(v, x, h - 4, 1, 1, 1, 2, WIT[2])
	if p.get("schoorsteen", false):
		Vorm.bx(v, b - 7, h - 2, -10, 5, 14, 5, ROOD_STEEN[2])
		Vorm.bx(v, b - 8, h + 12, -11, 7, 2, 7, Palet.STEEN[2])
	if p.get("soort", "") == "pakhuis":
		_pakhuis(v, b, h, hoogst, p.get("luik", BORDEAUX), nacht, zaad)
		return om(_donker_huis(v), p)
	if hoogst - h > 9:                                                  # een rond raampje in de top
		for x in b:
			for y in range(h, hoogst):
				var d := Vector2(x - c, y - h - 4.0).length()
				if d < 2.3: Vorm.bx(v, x, y, 1, 1, 1, 1, glas(nacht, x, y, zaad % 2 == 0))
				elif d < 3.4: Vorm.bx(v, x, y, 1, 1, 1, 1, WIT[0])
	var l: Array = p.get("luik", GROEN)
	deur(v, b - 14, l, nacht)
	raam(v, 3, 9, 6, 11, nacht, {"zaad": zaad, "gordijn": true, "bloem": p.get("bloem", Palet.ROOD)} if p.has("bloem") else {"zaad": zaad, "gordijn": true})
	raam(v, 3, 28, 5, 8, nacht, {"zaad": zaad + 1, "aan": nacht and zaad % 3 != 0})
	raam(v, b - 8, 28, 5, 8, nacht, {"zaad": zaad + 2, "aan": nacht and zaad % 3 == 0})
	if b > 21: raam(v, b / 2 - 2, 28, 5, 8, nacht, {"zaad": zaad + 3})
	return om(_donker_huis(v), p)

## Waar niemand meer wakker is valt ook de gevel weg in het donker.
static func _donker_huis(v: Array) -> Array:
	if slaapt: for q in v: q["k"] = Color(q["k"].r * 0.58, q["k"].g * 0.60, q["k"].b * 0.70)
	return v

## Een pakhuis: een balk met een takel bovenin, en op elke verdieping een grote deur met luiken in het midden. Smalle raampjes zonder lijst: het is vooral steen.
static func _pakhuis(v: Array, b: int, h: int, hoogst: int, l: Array, nacht: bool, zaad: int) -> void:
	var c := b / 2
	for y0: int in [4, 18, 31]:
		var hh := 11 if y0 < 30 else 9
		for i in 10:
			for j in hh + 2:                                              # een boog van lichte steen om de deur
				if i in [0, 9] or j >= hh: Vorm.bx(v, c - 5 + i, y0 + j, 1, 1, 1, 1, WIT[3] if (i + j) % 3 else WIT[2])
		for i in 8:
			for j in hh:
				var k: Color = l[2] if i != 3 and i != 4 else l[3]
				if j in [2, hh - 3]: k = l[3]
				elif i in [1, 6] and j % 4 == 0: k = l[1]
				if j == hh - 1 and i in [0, 7]: k = WIT[3]
				Vorm.bx(v, c - 4 + i, y0 + j, 1, 1, 1, 1, k)
		Vorm.bx(v, c - 6, y0 - 1, 1, 12, 1, 3, Palet.HOUT[4])
		for x0: int in [3, b - 6]:
			var aan := Ruis.punt(x0, y0, zaad) < 0.6
			for i in 3:
				for j in 7:
					var k := glas(nacht, x0 + i, j, aan)
					if j == 3: k = BRUIN_STEEN[3]
					Vorm.bx(v, x0 + i, y0 + 2 + j, 0, 1, 1, 1, k)
			Vorm.bx(v, x0 - 1, y0 + 1, 1, 5, 1, 1, WIT[2])
			Vorm.bx(v, x0 - 1, y0 + 9, 1, 5, 1, 1, WIT[3])
	Vorm.bx(v, c - 1, hoogst - 4, 1, 2, 2, 6, Palet.HOUT[5])                  # de balk
	Vorm.bx(v, c - 1, hoogst - 6, 5, 2, 2, 2, IJZER[2])                       # de katrol
	for y in range(hoogst - 22, hoogst - 6): Vorm.bx(v, c, y, 6, 1, 1, 1, Palet.ZAND[4] if y % 3 else Palet.ZAND[3])      # het touw, met een haak
	Vorm.bx(v, c, hoogst - 24, 6, 1, 2, 1, IJZER[1])
	for x in range(c - 2, c + 3):
		for y in range(h + 2, h + 6): Vorm.bx(v, x, y, 1, 1, 1, 1, glas(nacht, x, y, true) if x != c else WIT[1])

# ------------------------------------------------------------------ het hotel

const HB := 66          ## breed
const HH := 45          ## tot aan de lijst
const INGANG := 33      ## het midden van de deur, langs de gevel

## Het hotel: gepleisterd, met een plint, een lijst onder het dak, een dak van leisteen met dakkapellen, en op de hoek een torentje met een koepel van groen koper.
static func hotel(p := {}) -> Array:
	var v: Array = []
	var nacht: bool = p.get("nacht", false)
	for x in HB:
		for y in HH:
			var k: Color = IVOOR[1]
			if y < 4: k = Palet.STEEN[3] if y < 3 else Palet.STEEN[2]
			elif y < 20:                                                 # grote blokken
				if y % 4 == 3: k = IVOOR[2]
				elif (x + (y / 4 % 2) * 5) % 10 == 0: k = IVOOR[2]
			elif Ruis.vlek(x + 11, y, 12.0, 5) < 0.28: k = IVOOR[1].lerp(IVOOR[2], 0.45)
			v.append({"x": x, "y": y, "z": 0, "k": k})
	Vorm.bx(v, 0, 20, 1, HB, 2, 1, WIT[1])
	Vorm.bx(v, 0, 22, 1, HB, 1, 2, WIT[0])
	Vorm.bx(v, 0, 34, 1, HB, 1, 1, WIT[1])
	Vorm.bx(v, -1, HH - 3, 1, HB + 1, 2, 2, WIT[1])
	Vorm.bx(v, -1, HH - 1, 0, HB + 1, 1, 4, WIT[0])
	for x in range(1, HB, 3): Vorm.bx(v, x, HH - 4, 1, 1, 1, 2, WIT[2])
	# de vlakke pilasters tussen de ramen
	for x: int in [0, 11, 22, 43, 54, 65]:
		Vorm.bx(v, x, 23, 1, 2 if x < 65 else 1, HH - 26, 1, IVOOR[0])
	# begane grond: hoge ramen met een boog, 's avonds vol licht
	for x: int in [3, 14, 46, 57]:
		Vorm.bx(v, x - 1, 6, 1, 8, 12, 1, WIT[1])
		for i in 6:
			for j in 11:
				if j == 10 and i in [0, 5]: continue
				var k := glas(nacht, x + i, 7 + j)
				if i == 3 and j < 8 or j == 8: k = WIT[1]
				elif j < 6 and i in [0, 5]: k = BORDEAUX[2] if not nacht else Palet.VUUR
				Vorm.bx(v, x + i, 7 + j, 1, 1, 1, 1, k)
		Vorm.bx(v, x - 1, 5, 1, 8, 1, 2, WIT[0])
	# eerste en tweede verdieping
	for x: int in [4, 15, 26, 36, 47, 58]:
		raam(v, x, 25, 5, 7, nacht, {"zaad": x + 2, "gordijn": true})
		raam(v, x, 36, 5, 5, nacht, {"zaad": x + 9})
		if x in [15, 47]:                                                # een balkonnetje met een hekje
			Vorm.bx(v, x - 2, 22, 1, 9, 1, 4, WIT[1])
			for i in range(0, 9, 2): Vorm.bx(v, x - 2 + i, 23, 4, 1, 4, 1, IJZER[2])
			Vorm.bx(v, x - 2, 26, 4, 9, 1, 1, IJZER[1])
	# de ingang: een draaideur van glas en hout onder de luifel
	Vorm.bx(v, INGANG - 8, 0, 1, 16, 19, 1, WIT[1])
	for i in 14:
		for j in range(1, 18):
			var k := glas(nacht, i, j)
			if i in [0, 4, 9, 13] or j in [1, 2, 13]: k = Palet.HOUT[5]
			elif i in [3, 10] and j in [7, 8]: k = Palet.GEEL[3]
			Vorm.bx(v, INGANG - 7 + i, j, 1, 1, 1, 1, k)
	# de loper en twee treden
	Vorm.bx(v, INGANG - 10, 0, 1, 20, 2, 4, Palet.STEEN[1])
	Vorm.bx(v, INGANG - 11, 0, 5, 22, 1, 3, Palet.STEEN[1])
	Vorm.bx(v, INGANG - 4, 2, 1, 8, 1, 4, BORDEAUX[2])
	Vorm.bx(v, INGANG - 4, 1, 5, 8, 1, 3, BORDEAUX[2])
	Vorm.bx(v, INGANG - 4, 0, 8, 8, 1, 6, BORDEAUX[2])
	# het dak: steil, met dakkapellen
	for z in range(0, 9):
		for x in HB:
			var y := HH + roundi(z * 1.5)
			var k: Color = LEI[3] if (y + x / 2) % 4 == 0 else LEI[1 + Ruis.heel(x / 2, y / 2, 4) % 2]
			Vorm.bx(v, x, y - 1, -z, 1, 3, 1, k)
	Vorm.bx(v, 8, HH + 13, -10, HB - 8, 1, 3, LEI[0])
	for x in range(9, HB, 3): Vorm.bx(v, x, HH + 14, -9, 1, 2, 1, IJZER[1])         # het hekje op de nok
	for x: int in [16, 29, 42, 55]:
		Vorm.bx(v, x, HH + 1, -6, 8, 8, 6, WIT[1])
		for i in 4:
			for j in 5: Vorm.bx(v, x + 2 + i, HH + 2 + j, -1, 1, 1, 1, WIT[0] if i == 2 and j != 2 or j == 3 else glas(nacht, x + i, j, x % 4 == 0))
		for i in 5: Vorm.bx(v, x - 1 + i, HH + 9 + i / 2, -7, 10 - i * 2, 1, 8, LEI[2] if i % 2 else LEI[3])
	for x: int in [24, 50]:
		Vorm.bx(v, x, HH + 6, -12, 4, 13, 4, ROOD_STEEN[1])
		Vorm.bx(v, x - 1, HH + 18, -13, 6, 1, 6, WIT[2])
	# het torentje op de hoek
	Vorm.cil(v, 5, HH - 1, -5, 6.4, 1, WIT[0])
	Vorm.cil(v, 5, HH, -5, 5.4, 9, IVOOR[1])
	for q in v.slice(v.size() - 9 * 110):
		if q["y"] in range(HH + 2, HH + 7) and q["y"] >= HH:
			var a := int(rad_to_deg(Vector2(q["x"] - 5.0, q["z"] + 5.0).angle()) + 360.0) % 45
			if a > 12 and a < 34 and Vector2(q["x"] - 5.0, q["z"] + 5.0).length() > 4.4: q["k"] = glas(nacht, q["x"], q["y"])
	Vorm.cil(v, 5, HH + 9, -5, 6.4, 1, WIT[0])
	for j in 7:
		var r := 5.8 * sqrt(1.0 - pow(j / 7.4, 2.0))
		Vorm.cil(v, 5, HH + 10 + j, -5, r, 1, KOPER[2])
	for q in v.slice(v.size() - 700):
		if q["y"] >= HH + 10:
			var a := int(rad_to_deg(Vector2(q["x"] - 5.0, q["z"] + 5.0).angle()) + 360.0) % 40
			q["k"] = KOPER[3] if a < 9 else (KOPER[1] if q["x"] > 5 and a > 26 else KOPER[2])
	Vorm.bx(v, 5, HH + 17, -5, 1, 3, 1, Palet.GEEL[3])
	Vorm.bx(v, 5, HH + 18, -5, 1, 1, 1, Palet.GEEL[2])
	return om(v, p)

## De luifel boven de ingang, met een geschulpte rand en twee koperen palen. (0, 0, 0) is de voet van de gevel, midden voor de deur.
static func luifel(p := {}) -> Array:
	var v: Array = []
	var nacht: bool = p.get("nacht", false)
	for x: int in [-10, 9]:
		Vorm.bx(v, x, 0, 13, 1, 20, 1, Palet.GEEL[3])
		Vorm.bx(v, x, 0, 12, 1, 1, 3, Palet.GEEL[4])
	for z in range(1, 15):
		var y := 24 - z / 3
		for x in range(-12, 12):
			Vorm.bx(v, x, y, z, 1, 1, 1, BORDEAUX[2] if posmod(x, 6) < 3 else BORDEAUX[1].lerp(BORDEAUX[2], 0.45))
			if z == 14:
				Vorm.bx(v, x, y - 2, z, 1, 2, 1, BORDEAUX[2] if posmod(x, 6) < 3 else BORDEAUX[1].lerp(BORDEAUX[2], 0.45))
				Vorm.bx(v, x, y - 3, z, 1, 1, 1, Palet.GEEL[2])
				if posmod(x, 3) != 0: Vorm.bx(v, x, y - 4, z, 1, 1, 1, BORDEAUX[3])
		for x: int in [-12, 11]:                                         # de zijkanten
			Vorm.bx(v, x, y - 2, z, 1, 2, 1, BORDEAUX[3])
			Vorm.bx(v, x, y - 3, z, 1, 1, 1, Palet.GEEL[3])
	for x: int in [-5, 4]:                                               # lampjes onder het doek
		Vorm.bx(v, x, 17, 7, 1, 2, 1, IJZER[2])
		Vorm.bx(v, x, 15, 7, 1, 2, 1, Palet.LICHT if nacht else Palet.GEEL[1])
	return om(v, p)
