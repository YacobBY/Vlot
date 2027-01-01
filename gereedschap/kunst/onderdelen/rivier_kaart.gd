# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De kaart van de rivier, voor het startblad: van de bron tot de zee, met zes plaatsen. Een bron, twee bladen:
##   staand    330 breed, voor een telefoon: de rivier loopt van boven naar beneden
##   liggend   2460 breed, voor een breed scherm: van links naar rechts, met de einder erboven
## Elke plaats is een functie (hup, los, leesspel, klopt, tenzij, bron) die alles neerzet om een midden C, in pixels. In C loopt de rivier precies langs een as
## van het rooster, zodat een brug of een sluis altijd past: bij hup, leesspel en tenzij naar rechtsonder (x), bij los, klopt en bron naar linksonder (z).
## Daarom zijn de plaatsen op beide bladen dezelfde, en loopt alleen de rivier ertussen anders.
## Wat beweegt (wieken, rook, vlaggen, boot, sluisdeuren, maatjes) staat niet op het blad: dat tekent startblad/kaart.js, op de punten uit `los_`.
const Modellen := preload("res://onderdelen/rivier_modellen.gd")

const BLAD := {
	"staand": {"maat": [330, 2236], "einder": 138,
		"midden": {"hup": [165, 300], "los": [165, 604], "leesspel": [165, 908], "klopt": [165, 1216], "tenzij": [165, 1530], "bron": [165, 1856]},
		"rivier": [[44, 176, 2.2], [52, 200, 2.6], [40, 226, 3.2], [72, 254, 4.0], [165, 300, 4.6], [248, 342, 4.8], [276, 396, 5.0], [278, 470, 5.2], [248, 562, 5.6], [165, 604, 5.8], [82, 646, 6.0], [54, 700, 6.2],
			[50, 776, 6.6], [82, 866, 7.0], [165, 908, 7.4], [248, 950, 7.8], [278, 1010, 8.2], [278, 1086, 8.6], [246, 1176, 9.2], [165, 1216, 9.6], [84, 1256, 10.0], [54, 1318, 10.4], [54, 1398, 10.8], [78, 1486, 11.0],
			[165, 1530, 11.0], [252, 1574, 11.4], [276, 1640, 12.0], [272, 1720, 12.6], [240, 1818, 13.4], [165, 1856, 14.4], [96, 1892, 16.0], [70, 1950, 19.0], [84, 2030, 24.0], [150, 2110, 26.0], [214, 2190, 26.0], [262, 2290, 26.0]]},
	"liggend": {"maat": [2600, 440], "einder": 128,
		"midden": {"hup": [262, 290], "los": [620, 300], "leesspel": [1032, 290], "klopt": [1424, 302], "tenzij": [1846, 292], "bron": [2240, 300]},
		"rivier": [[44, 158, 2.2], [64, 178, 2.6], [88, 206, 3.2], [170, 244, 4.0], [262, 290, 4.6], [350, 334, 4.8], [440, 366, 5.0], [530, 345, 5.4], [620, 300, 5.8], [708, 256, 6.0], [826, 220, 6.4], [942, 245, 7.0],
			[1032, 290, 7.4], [1120, 334, 7.8], [1232, 368, 8.4], [1334, 347, 9.0], [1424, 302, 9.6], [1512, 258, 10.0], [1634, 220, 10.4], [1754, 246, 11.0], [1846, 292, 11.0], [1938, 338, 11.6], [2044, 368, 12.4], [2154, 343, 13.4],
			[2240, 300, 14.4], [2320, 262, 16.0], [2400, 250, 20.0], [2490, 256, 26.0], [2570, 280, 26.0], [2680, 320, 26.0]]},
}
const O_HEEL := Vector2i(164, 0)        ## hier ligt voxel (0, 0, 0) op het hele blad; gp() rekent in pixels van het hele blad, ook als je maar een stuk bakt
const AS := {"hup": "x", "los": "z", "leesspel": "x", "klopt": "z", "tenzij": "x", "bron": "z"}

var blad := "staand"
var C := Vector2i.ZERO                 ## het midden van de plaats die nu getekend wordt, in pixels van het hele blad
var vak_ := Rect2i()                   ## het stuk dat je bakt (om vlug te kijken); leeg = alles
var los_ := {}                         ## alles wat kaart.js nodig heeft
var _over := PackedByteArray()         ## 1 = hier staat iets voor het water: een boot hoort erachter
var _huizen: Array = []                ## [Rect2i] op het scherm: hier komt geen boom voor
var _loop: Array = []                  ## de rivier als fijne lijn: [px, py, halve breedte in voxels]
var _dag := PackedInt32Array()

func _tabel_eigen() -> Dictionary:
	if _eigen_modellen == null: _eigen_modellen = Modellen.tabel()
	return _eigen_modellen

# ------------------------------------------------------------------ punten

## De voxel onder een pixel van het hele blad.
func gp(px: float, py: float) -> Array:
	var s := py - O_HEEL.y
	var d := (px - O_HEEL.x) / 2.0
	return [roundf(s + d) / 2.0, roundf(s - d) / 2.0]

func gc(dx: float, dy: float) -> Array: return gp(C.x + dx, C.y + dy)
func rij_(punten: Array) -> Array: return punten.map(func(q): return gc(q[0], q[1]))

func in_beeld(px: float, py: float, marge := 130.0) -> bool:
	return Rect2(vak_).grow(marge).has_point(Vector2(px, py))

## Zet iets neer, in pixels vanaf het midden van de plaats.
func n(naam: String, dx: float, dy: float, p := {}, op := {}) -> void:
	if not in_beeld(C.x + dx, C.y + dy): return
	var q := gc(dx, dy)
	zet(naam, q[0], q[1], op.merged({"p": p, "los": false, "blok": false}))
	if naam in ["boom", "den", "populier", "riet", "stapsteen", "haag", "hekje", "schaap"]: return
	var pl := _plaat(naam, p)
	_huizen.append(Rect2i(C.x + int(dx) + pl.dx, C.y + int(dy) + pl.dy, pl.img.get_width(), pl.img.get_height()))

func heuvel(dx: float, dy: float, rx: float, rz: float, px: int, glooi: float, op := {}) -> void:
	var q := gc(dx, dy)
	verhoog(ovaal(q[0], q[1], rx, rz).ruw(2.0), px, glooi, op)

func weg(punten: Array, breed := 4.0, stof := "aarde/pad", op := {}) -> void:
	pad(_bocht(rij_(punten)), breed, stof, op)

func plein(dx: float, dy: float, rx: float, rz: float, stof := "steen/plavei", op := {}) -> void:
	var q := gc(dx, dy)
	vlak(ovaal(q[0], q[1], rx, rz), stof, {"rand": "aarde/pad", "randbreed": 1.5, "rafel": 0.2}.merged(op, true))

func veldje(punten: Array, stof: String, op := {}) -> void:
	vlak(veelhoek(rij_(punten)).ruw(0.8), stof, {"rand": "gras/bos", "randbreed": 1.0}.merged(op, true))

## Een punt dat kaart.js moet weten: waar rook uit komt, waar een vlag staat ...
func merk(soort: String, dx: float, dy: float, hoog := 0.0, erbij := {}) -> void:
	var q := gc(dx, dy)
	var y := hoog * 2.0 + maxf(0.0, hoogte(q[0], q[1]))
	if not los_.has(soort): los_[soort] = []
	los_[soort].append({"x": C.x + int(dx), "y": C.y + int(dy) - int(y)}.merged(erbij))

func lamp(dx: float, dy: float, hoog := 4.0, straal := 30, kleur := Palet.LICHT_D) -> void:
	var q := gc(dx, dy)
	lichtje(q[0], q[1], hoog + maxf(0.0, hoogte(q[0], q[1])) / 2.0, straal, kleur)

## Punten in een vloeiende bocht (Catmull-Rom).
static func _bocht(p: Array, stap := 5.0) -> Array:
	var uit: Array = []
	var m: int = p[0].size()
	for i in p.size() - 1:
		var a: Array = p[maxi(0, i - 1)]
		var b_: Array = p[i]
		var c: Array = p[i + 1]
		var d: Array = p[mini(p.size() - 1, i + 2)]
		var k := maxi(1, int(Vector2(c[0] - b_[0], c[1] - b_[1]).length() / stap))
		for j in k:
			var t := float(j) / k
			var q: Array = []
			for w in m: q.append(0.5 * (2.0 * b_[w] + (c[w] - a[w]) * t + (2.0 * a[w] - 5.0 * b_[w] + 4.0 * c[w] - d[w]) * t * t + (3.0 * b_[w] - a[w] - 3.0 * c[w] + d[w]) * t * t * t))
			uit.append(q)
	uit.append(p[p.size() - 1])
	return uit

# ------------------------------------------------------------------ de rivier

func _stroom(zee: Gebied) -> void:
	var beste := {}
	var pt: Array = []
	for q in _loop:
		var v := gp(q[0], q[1])
		pt.append(Vector3(v[0], v[1], q[2]))
	for k in pt.size() - 1:
		var a := Vector2(pt[k].x, pt[k].y)
		var c := Vector2(pt[k + 1].x, pt[k + 1].y)
		if not in_beeld(_loop[k][0], _loop[k][1], 90.0): continue
		var r := maxf(pt[k].z, pt[k + 1].z) + 5.0
		var d := c - a
		for x in range(floori(minf(a.x, c.x) - r), ceili(maxf(a.x, c.x) + r) + 1):
			for z in range(floori(minf(a.y, c.y) - r), ceili(maxf(a.y, c.y) + r) + 1):
				if not _in(x, z): continue
				var q := Vector2(x, z)
				var t := clampf((q - a).dot(d) / d.length_squared(), 0.0, 1.0)
				var af := q.distance_to(a + d * t) - lerpf(pt[k].z, pt[k + 1].z, t)
				var i := _i(x, z)
				if af < beste.get(i, 9.0): beste[i] = af
	var zeecel := {}
	if zee != null:
		var k := zee.kader
		for x in range(maxi(_x0, floori(k.position.x) - 14), mini(_x0 + _nx, ceili(k.end.x) + 14)):
			for z in range(maxi(_z0, floori(k.position.y) - 14), mini(_z0 + _nz, ceili(k.end.y) + 14)):
				var i := _i(x, z)
				if _mt[i] < 0: continue
				var af := zee.af(x, z)
				if af < beste.get(i, 14.0): beste[i] = af
				if af < -2.0 + Ruis.punt(x >> 1, z >> 1, 9) * 3.0: zeecel[i] = true
	var beek := _stof("water/beek")
	var breed := _stof("water")
	var zout := _stof("water/zee")
	for m in [beek, breed, zout]: _stoffen[m]["water"] = true
	var zand := _stof("zand")
	var gras := _stof("gras/nat")
	var steen := _stof("steen/plavei")
	for i: int in beste:
		if _mt[i] < 0: continue
		var x := i / _nz + _x0
		var z := i % _nz + _z0
		var in_stad: bool = _kade.has(i)
		var af: float = beste[i] + (0.0 if in_stad else (Ruis.wolk(x + 500.0, z + 500.0, 9.0, 5) - 0.5) * 2.2)
		if af < 0.0:
			_mt[i] = zout if zeecel.has(i) else beek if _ver(x, z) < 0.36 else breed
			_hg[i] = -4 if in_stad else -3
			_oev[i] = clampi(int(-af * 4.0) + 1, 1, 255)
		elif _is_water(i): pass
		elif in_stad:
			if af < 2.2: _mt[i] = steen
			_zy[i] = _stof("steen/blok")
		elif zee != null and zee.af(x, z) < 7.5 + Ruis.vlek(x, z, 11.0, 14) * 5.0 and af < 9.0:
			_mt[i] = zand
			if af < 2.0: _hg[i] = mini(_hg[i], 0)
		elif af < 1.5 + Ruis.punt(x, z, 7):
			_mt[i] = zand if zee != null and zee.af(x, z) < 6.0 or Ruis.vlek(x, z, 17.0, 12) > 0.42 else gras
			_hg[i] = mini(_hg[i], 0)

## Hoe ver stroomafwaarts, 0 tot 1.
func _ver(x: float, z: float) -> float:
	var p := pixel(x, z) + vak_.position
	return float(p.y) / BLAD[blad].maat[1] if blad == "staand" else float(p.x) / BLAD[blad].maat[0]

var _kade := {}                 ## cellen waar de oever van steen is

func kade(g: Gebied) -> void:
	_elke(g, 0.0, func(i: int, _a: float, _x: int, _z: int) -> void: _kade[i] = true)

# ------------------------------------------------------------------ het hele blad

func bouw() -> void:
	var bl: Dictionary = BLAD[blad]
	var heel := Rect2i(0, 0, bl.maat[0], bl.maat[1])
	if vak_.size == Vector2i.ZERO: vak_ = heel
	maat(vak_.size.x, vak_.size.y, O_HEEL - vak_.position)
	_over.resize(b * h)
	_loop = _bocht(bl.rivier, 7.0)
	los_ = {"maat": bl.maat, "einder": bl.einder, "midden": bl.midden, "as": AS, "bord": BORD, "rivier": _loop.map(func(q): return [snappedf(q[0], 0.1), snappedf(q[1], 0.1), snappedf(q[2], 0.1)])}
	_hemel(bl.einder)
	grond("gras", bl.einder - vak_.position.y, {"golf": 2.0})
	for p: String in bl.midden:
		C = Vector2i(bl.midden[p][0], bl.midden[p][1])
		if not in_beeld(C.x, C.y, 260.0): continue
		call(p + "_grond")
	_stroom(_zee())
	for p: String in bl.midden:
		C = Vector2i(bl.midden[p][0], bl.midden[p][1])
		if not in_beeld(C.x, C.y, 260.0): continue
		call(p)
	C = Vector2i.ZERO
	_bron()
	_bos()
	_strooi_alles()
	na_grond(_glans)

func _zee() -> Gebied:
	if blad == "staand": return veelhoek([[-60, 2030], [-20, 1986], [40, 1968], [96, 1976], [150, 2000], [200, 2020], [262, 2022], [330, 1996], [420, 1980], [420, 2420], [-60, 2420]].map(func(q): return gp(q[0], q[1]))).ruw(2.0, 12.0)
	return veelhoek([[2376, 110], [2370, 170], [2386, 206], [2408, 232], [2402, 268], [2416, 308], [2402, 352], [2380, 392], [2366, 460], [2380, 560], [2900, 560], [2900, 110]].map(func(q): return gp(q[0], q[1]))).ruw(2.0, 12.0)

## De lucht, en wat er aan de einder ligt. De zon, de maan en de wolken tekent kaart.js.
func _hemel(einder: int) -> void:
	if vak_.position.y > einder + 10: return
	lucht("dag", einder + 2)
	if blad == "staand":
		verte("bergen", einder - 2, 42, {"nevel": 0.42, "zaad": 11, "schuif": 24})
		verte("heuvels/ver", einder + 2, 24, {"nevel": 0.25, "zaad": 5, "schuif": 40})
		verte("heuvels", einder + 4, 13, {"zaad": 9})
		return
	# liggend: links bergen, dan heuvels en velden, en rechts de zee
	_verte("bergen", einder - 2, 62, {"nevel": 0.38, "zaad": 11}, func(x: float) -> float: return clampf(1.15 - x / 900.0, 0.0, 1.0))
	_verte("heuvels/ver", einder + 1, 30, {"nevel": 0.3, "zaad": 5}, func(x: float) -> float: return clampf((2370.0 - x) / 260.0, 0.0, 1.0))
	_verte("huizen", einder + 2, 13, {"nevel": 0.45, "zaad": 3}, func(x: float) -> float: return 1.0 if x > 1180 and x < 1290 or x > 1590 and x < 1690 or x > 2010 and x < 2080 else 0.0)
	_verte("heuvels", einder + 3, 15, {"zaad": 9}, func(x: float) -> float: return clampf((2390.0 - x) / 200.0, 0.0, 1.0))
	_verte("zee", einder + 6, 8, {"zaad": 4}, func(x: float) -> float: return 1.0 if x > 2362 else 0.0)

## verte(), maar met een hoogte die langs het beeld verandert.
func _verte(naam: String, voet: int, hoog: int, opties: Dictionary, f: Callable) -> void:
	var s: Dictionary = _stoffen[_stof(naam, opties)]
	var nevel: float = opties.get("nevel", 0.0)
	var nk := Art.rgb(Color("#DDEBF2"))
	for x in b:
		var wx := x + vak_.position.x
		var hh := int(hoog * float(f.call(float(wx))))
		for y in hh:
			var py := voet - 1 - y - vak_.position.y
			if py < 0 or py >= h: continue
			var c := _kleur(s, Vector2i(wx, y + hoog - hh if naam.begins_with("bergen") or naam.begins_with("heuvels") else y), Vector2i(wx, hoog))
			if c < 0: continue
			_kl[py * b + x] = _meng(c, nk, nevel) if nevel > 0.0 else c
			_laag[py * b + x] = VERTE

## Hier begint hij: een plasje tussen de stenen, op een heuvel met dennen.
func _bron() -> void:
	var q: Array = BLAD[blad].rivier[0]
	C = Vector2i(q[0], q[1])
	for r in [[-9, -3, 5.0, 1.3], [7, -7, 4.2, 1.5], [-2, -9, 5.4, 1.7], [13, 1, 3.0, 0.9], [-13, 5, 2.8, 0.8]]: n("rots", r[0], r[1], {"r": r[2], "hoog": r[3], "zaad": int(r[2] * 10)})
	for r in [[-26, -4, 17, 1], [-34, 8, 20, 2], [24, -8, 15, 3], [34, 0, 19, 4], [-20, 16, 13, 5]]: n("den", r[0], r[1], {"h": r[2], "zaad": r[3]})
	merk("bron", 2, 4)

# ------------------------------------------------------------------ 1. Hup: het weggetje langs de beek

func hup_grond() -> void:
	heuvel(104, -70, 30, 30, 22, 26.0)
	weg([[-150, 96], [-104, 70], [-58, 50], [-24, 26], [0, 2], [26, -18], [62, -26], [92, -40], [104, -62]], 3.8)
	weg([[62, -26], [30, -48], [34, -72]], 2.8)
	_bloemen(66, 74, 20, 16)
	_bloemen(-120, 4, 15, 13)
	_bloemen(30, -46, 9, 9)
	_bloemen(120, -14, 12, 12)

func hup() -> void:
	for z in [-7, -3.4, 0.2, 3.8, 7.2]:
		var q := gc(0, 0)
		var p := pixel(q[0], q[1] + z) + vak_.position
		n("stapsteen", p.x - C.x, p.y - C.y, {"r": 2.6 if int(z) % 2 else 2.9}, {"y": -1})
	n("huis", 104, -70, {"b": 11, "d": 10, "h": 9, "muur": "creme", "dak": "rood", "schoorsteen": true})
	merk("rook", 97, -73, 19)
	merk("soep", 104, -70)
	lamp(114, -66, 4, 34)
	n("slakhuis", 34, -84)
	lamp(42, -80, 3, 18)
	n("rabarber", -84, -74, {"r": 9.0})
	n("rabarber", -60, -62, {"r": 6.0})
	n("put", 66, -56, {"dak": "lila"})
	n("waslijn", 62, 8)
	n("geit", 88, 18, {"draai": 3})
	n("koe", 34, 92, {})
	n("koe", 62, 104, {"draai": 3})
	n("hooi", 92, 84, {"zaad": 3})
	n("schaap", 136, -24, {})
	n("hekje", 128, -34, {"lang": 16})
	n("reigertje", -44, -32, {}, {"y": -1})
	_riet([[-22, -24, 1], [30, 2, 2], [-40, -30, 3], [70, 46, 4], [-98, -60, 5], [88, 30, 6]])

func _bloemen(dx: float, dy: float, rx: float, rz: float) -> void:
	var q := gc(dx, dy)
	vlak(ovaal(q[0], q[1], rx, rz).ruw(3.0), "gras/bloem", {"rafel": 0.5})

func _riet(lijst: Array) -> void:
	for r in lijst: n("riet", r[0], r[1], {"zaad": r[2]}, {"y": 0})

# ------------------------------------------------------------------ 2. Los: het dorp aan de beek

func los_grond() -> void:
	plein(-74, -34, 17, 17, "steen/plavei")
	weg([[-150, -4], [-110, -20], [-74, -34], [-34, -14], [0, 0], [40, 20], [84, 30], [150, 40]], 4.4)
	weg([[-74, -34], [-66, -66], [-30, -92], [30, -112]], 3.6)
	veldje([[36, 92], [88, 104], [72, 134], [14, 122]], "aarde/akker")
	_bloemen(-20, 74, 16, 14)
	var q := gc(24, -62)
	water(ovaal(q[0], q[1], 13, 11).ruw(1.6), {"diep": 3, "oever": "zand", "oeverbreed": 1.4})

func los() -> void:
	n("brug", 0, 0, {"lang": 21, "soort": "hout"}, {"y": 0})
	n("kerk", -88, -78, {"muur": "creme", "dak": "rood"})
	lamp(-66, -72, 4, 30)
	for q in [[-122, -52, {"b": 9, "d": 9, "h": 8, "muur": "geel", "dak": "rood"}], [-126, -22, {"b": 9, "d": 9, "h": 8, "muur": "creme", "dak": "steen", "nok": "z", "schoorsteen": true}],
		[-38, -54, {"b": 9, "d": 8, "h": 8, "muur": "blauw", "dak": "rood", "nok": "z"}], [-96, -4, {"b": 10, "d": 9, "h": 8, "muur": "roze", "dak": "rood"}],
		[-58, -2, {"b": 9, "d": 8, "h": 8, "muur": "mint", "dak": "steen", "nok": "z", "schoorsteen": true}]]:
		n("huis", q[0], q[1], q[2])
		lamp(q[0] + 10, q[1] + 4, 4, 28)
	merk("rook", -131, -25, 17)
	merk("rook", -63, -5, 17)
	n("lantaarn", -74, -26)
	lamp(-74, -26, 11, 30)
	n("bankje", -84, -36, {"draai": 3})
	n("steiger", 40, -58, {"lang": 9, "draai": 0}, {"y": 0})
	n("reigertje", 14, -60, {}, {"y": -1})
	n("bus", -132, -6, {"draai": 1}, {})
	n("ton", -46, -18)
	n("schaap", 124, -12)
	n("schaap", 138, 0, {"draai": 3})
	n("hooi", 104, 104, {"zaad": 4})
	n("hooi", 118, 96, {"zaad": 5})
	_riet([[38, -76, 5], [0, -66, 6], [-28, 30, 7], [30, -18, 8], [-58, 46, 9], [56, -52, 10]])

# ------------------------------------------------------------------ 3. Leesspel: Klaverdal

func leesspel_grond() -> void:
	heuvel(96, -84, 32, 32, 24, 28.0)
	plein(40, -42, 15, 15)
	weg([[-150, 92], [-96, 70], [-46, 40], [0, 0], [40, -42], [66, -54], [90, -66], [100, -76]], 4.2)
	weg([[40, -42], [20, -74], [-20, -98], [-60, -112]], 3.4)
	weg([[40, -42], [84, -22], [130, 10], [160, 22]], 3.4)
	veldje([[-112, -62], [-74, -84], [-40, -66], [-78, -44]], "aarde/kiem")
	_bollen([[-160, 4], [-128, -12], [-98, 4], [-134, 24]], [Palet.LILA[1], Palet.LILA[3]])
	_bollen([[14, 76], [56, 56], [96, 76], [50, 100]], [Palet.ROZE[2], Palet.GEEL[2], Palet.ROOD[1]])
	veldje([[-22, 112], [14, 94], [46, 110], [6, 134]], "gras/wei")

## Banen bloembollen.
func _bollen(punten: Array, kleuren: Array) -> void:
	var g := veelhoek(rij_(punten)).ruw(0.6)
	vlak(g, "aarde/akker", {"rand": "gras/kort", "randbreed": 1.5})
	_velden.append([g, kleuren])

var _velden: Array = []

func leesspel() -> void:
	n("brug", 0, 0, {"lang": 25, "soort": "wit", "hoog": 4.0, "draai": 1}, {"y": 0})
	n("molen", 94, -86)
	merk("wieken", 114, -76, NAAF - 0.0, {"als": "wieken"})
	lamp(112, -78, 4, 34)
	for q in [[4, -78, {"b": 10, "d": 9, "h": 9, "muur": "mint", "dak": "rood"}], [44, -84, {"b": 10, "d": 9, "h": 9, "muur": "blauw", "dak": "blauw", "post": true}],
		[-8, -46, {"b": 10, "d": 9, "h": 9, "muur": "geel", "dak": "rood", "nok": "z", "schoorsteen": true}], [74, -34, {"b": 10, "d": 10, "h": 9, "muur": "roze", "dak": "rood", "luifel": "roze"}]]:
		n("huis", q[0], q[1], q[2])
		lamp(q[0] + 10, q[1] + 4, 4, 30)
	merk("rook", -14, -49, 18)
	n("put", 32, -38)
	n("kraam", 54, -50)
	lamp(56, -44, 5, 24)
	n("lantaarn", 22, -24)
	lamp(22, -24, 11, 28)
	for q in [[136, -34, 0], [122, -24, 3], [146, -18, 0], [-98, 104, 0], [-82, 114, 3], [-112, 116, 0]]: n("schaap", q[0], q[1], {"draai": q[2]})
	for q in [[0, 108], [14, 114], [28, 121], [-12, 116], [2, 123], [16, 130]]: n("koren", q[0], q[1], {"zaad": q[0]})
	n("hooi", -46, -84, {"zaad": 1})
	n("hooi", -60, -92, {"zaad": 2})
	n("reigertje", -52, -34, {}, {"y": -1})
	_riet([[-34, -30, 9], [62, 14, 10], [-84, -52, 11], [84, 60, 12]])

const NAAF := 41

# ------------------------------------------------------------------ 4. Klopt: het stadje Praatum

func klopt_grond() -> void:
	var q := gc(-74, -48)
	vlak(vak(q[0] - 26, q[1] - 30, q[0] + 27, q[1] + 22).ruw(0.5), "steen/klinker", {"rand": "steen/plavei", "randbreed": 1.5})
	plein(-62, -40, 15, 15, "steen/plavei", {"rand": "steen/blok"})
	kade(vak(q[0] - 30, q[1] - 30, q[0] + 60, q[1] + 24))
	weg([[-34, -18], [0, 0], [40, 20], [96, 34], [150, 42]], 5.0, "steen/plavei")
	weg([[-150, -34], [-112, -44], [-74, -48]], 4.0, "steen/plavei")
	_bloemen(20, 84, 14, 12)
	_bloemen(112, -30, 14, 12)

func klopt() -> void:
	n("boogbrug", 0, 0, {"lang": 30, "bogen": 2, "breed": 9}, {"y": 0})
	lamp(-20, -14, 8, 22)
	lamp(20, 14, 8, 22)
	for q in [[-20, -100, {"muur": "lila", "dak": "lei", "gevel": "klok", "zaad": 1, "h": 12, "draai": 3}], [-40, -110, {"muur": "geel", "dak": "rood", "gevel": "trap", "zaad": 2, "h": 14, "draai": 3}],
		[-60, -120, {"muur": "mint", "dak": "lei", "gevel": "punt", "zaad": 3, "h": 11, "draai": 3}], [-80, -112, {"muur": "rood", "dak": "lila", "gevel": "trap", "zaad": 4, "h": 15}],
		[-102, -100, {"muur": "creme", "dak": "rood", "gevel": "klok", "zaad": 5, "h": 12, "winkel": "groen"}], [-122, -88, {"muur": "blauw", "dak": "lei", "gevel": "trap", "zaad": 6, "h": 14}],
		[-136, -66, {"muur": "perzik", "dak": "rood", "gevel": "punt", "zaad": 7, "h": 11, "winkel": "rood"}]]:
		n("gevel", q[0], q[1], q[2])
		lamp(q[0] + 8, q[1] + 6, 4, 24)
	n("klokkentoren", -76, -54)
	merk("klok", -76, -54, 30)
	lamp(-64, -46, 28, 24)
	n("fontein", -36, -46)
	n("terras", -104, -50)
	n("parasol", -104, -56, {"kleur": "groen"})
	n("parasol", -96, -46, {"kleur": "groen"})
	n("telefooncel", -46, -20)
	lamp(-42, -16, 6, 22)
	n("lantaarn", -96, -28)
	lamp(-96, -28, 11, 30)
	n("gevel", -118, -18, {"muur": "zee", "dak": "rood", "gevel": "klok", "zaad": 8, "h": 11, "draai": 3})
	lamp(-122, -8, 4, 24)
	n("tram", -136, -36, {"kleur": "rood", "draai": 1}, {})
	lamp(-140, -30, 3, 22)
	n("reigertje", 44, -36, {}, {"y": -1})
	_riet([[52, -6, 12], [84, -28, 13], [-40, 46, 14], [30, 4, 15]])
	n("bankje", 96, 10)
	n("lantaarn", 106, 20)
	lamp(106, 20, 11, 26)

# ------------------------------------------------------------------ 5. Tenzij: Regelrecht, bij de grote sluis. Alles staat recht.

func tenzij_grond() -> void:
	var q := gc(84, -54)
	vlak(vak(q[0] - 30, q[1] - 34, q[0] + 30, q[1] + 20), "steen/tegel", {"rand": "steen/plavei", "randbreed": 1.5})
	kade(vak(q[0] - 60, q[1] - 30, q[0] + 62, q[1] + 90))
	var r := gc(0, 0)
	vlak(vak(r[0] - 30, r[1] + 10, r[0] + 30, r[1] + 19), "steen/tegel", {"rand": "gras/kort", "randbreed": 1.5})
	vlak(vak(r[0] - 30, r[1] - 19, r[0] + 30, r[1] - 10), "steen/tegel")
	weg([[-150, 78], [-110, 58], [-60, 32]], 4.0, "steen/plavei")
	for k in 4:
		var s := gc(-34 + k * 32, 94 + k * 16)
		vlak(vak(s[0] - 6, s[1] - 7, s[0] + 6, s[1] + 7), ["aarde/kiem", "gras/kort", "aarde/kiem", "gras/kort"][k], {"rand": "gras/bos", "randbreed": 1.0})

func tenzij() -> void:
	n("sluis", 0, 0, {"breed": 22, "lang": 54}, {"y": 0})
	merk("sluisdeur", -36, -18, 0, {"als": "sluisdeur"})
	merk("sluisdeur", 36, 18, 0, {"als": "sluisdeur"})
	n("huis", -10, -34, {"b": 9, "d": 8, "h": 7, "muur": "wit", "dak": "groen", "nok": "z", "schoorsteen": true})
	lamp(0, -30, 4, 24)
	n("stadhuis", 84, -66)
	lamp(112, -56, 6, 44)
	for q in [[10, -92, 1], [-12, -81, 2], [-34, -70, 3], [-56, -59, 4]]:
		n("gevel", q[0], q[1], {"b": 9, "d": 9, "h": 18, "muur": "steen" if q[2] % 2 else "donker", "dak": "lei", "gevel": "lijst", "zaad": q[2]})
		lamp(q[0] + 12, q[1] + 6, 5, 26)
	for q in [[40, -107, 5], [62, -118, 6], [84, -129, 7]]:
		n("gevel", q[0], q[1], {"b": 9, "d": 9, "h": 18, "muur": "donker" if q[2] % 2 else "steen", "dak": "lei", "gevel": "lijst", "zaad": q[2]})
	for q in [[138, -52], [150, -46], [126, -46], [138, -40]]: n("populier", q[0], q[1], {"h": 16, "zaad": 1})
	for q in [[60, -20, 3, 4], [22, -18, 5, 3], [-62, 4, 7, 3], [100, 2, 9, 4], [36, 54, 11, 3], [132, 22, 2, 3], [-120, 56, 4, 3], [0, 44, 6, 2], [-2, 76, 12, 2]]: n("bordenpaal", q[0], q[1], {"zaad": q[2], "n": q[3]})
	for q in [[46, -12], [84, 6]]:
		n("lantaarn", q[0], q[1])
		lamp(q[0], q[1], 11, 28)
	n("tram", 110, -14, {"kleur": "groen"})
	lamp(128, -6, 3, 22)
	for q in [[-20, 88], [12, 104], [44, 120], [76, 136]]: n("haag", q[0], q[1], {"lang": 11})
	for q in [[16, 78], [40, 90], [64, 102], [88, 114]]: n("populier", q[0], q[1], {"h": 15, "zaad": 1})
	n("reigertje", -84, -62, {}, {"y": -1})

# ------------------------------------------------------------------ 6. Bron: Monding, aan zee

func bron_grond() -> void:
	var q := gc(-78, -50)
	vlak(vak(q[0] - 36, q[1] - 34, q[0] + 30, q[1] + 30).ruw(0.5), "steen/klinker", {"rand": "steen/plavei", "randbreed": 2.0})
	vlak(vak(q[0] + 24, q[1] - 62, q[0] + 36, q[1] + 20).ruw(0.5), "steen/klinker", {"rand": "steen/plavei", "randbreed": 2.0})
	kade(vak(q[0] - 40, q[1] - 74, q[0] + 47, q[1] + 34))
	weg([[20, 10], [60, 30], [110, 40], [160, 46]], 5.0, "steen/plavei")

func bron() -> void:
	n("boogbrug", 0, 0, {"lang": 42, "bogen": 3, "breed": 9, "soort": "baksteen"}, {"y": 0})
	lamp(-32, -20, 8, 22)
	lamp(0, 0, 8, 22)
	lamp(32, 20, 8, 22)
	n("hotel", -84, -72)
	lamp(-58, -56, 6, 40)
	n("krant", -40, -92)
	lamp(-40, -92, 36, 34, Palet.LICHT)
	lamp(-24, -82, 4, 26)
	for q in [[14, -76, 1], [37, -88, 2], [60, -100, 3]]: n("pakhuis", q[0], q[1], {"zaad": q[2], "muur": "donker" if q[2] % 2 else "steen", "luik": "groen" if q[2] == 2 else "blauw", "b": 12, "d": 11, "h": 14})
	for q in [[28, -68], [52, -80], [74, -92]]: lamp(q[0], q[1], 4, 24)
	for q in [[-128, -86, {"muur": "blauw", "dak": "rood", "gevel": "klok", "zaad": 11, "h": 13}], [-146, -70, {"muur": "geel", "dak": "lei", "gevel": "trap", "zaad": 12, "h": 12}],
		[-112, -110, {"muur": "wit", "dak": "lei", "gevel": "trap", "zaad": 13, "h": 15}], [-82, -122, {"muur": "perzik", "dak": "rood", "gevel": "punt", "zaad": 14, "h": 13}]]:
		n("gevel", q[0], q[1], q[2])
		lamp(q[0] + 8, q[1] + 6, 4, 24)
	n("snackbar", -36, -36, {})
	lamp(-26, -30, 5, 26)
	n("kraan", -116, 2, {"draai": 3})
	n("lantaarn", -66, -24)
	lamp(-66, -24, 11, 30)
	for q in [[-82, -6], [-76, -3], [-148, -36], [-140, -34]]: n("ton", q[0], q[1])
	n("reigertje", 52, -44, {}, {"y": -1})
	if blad == "staand": _haven_staand()
	else: _haven_liggend()

func _haven_staand() -> void:
	n("vuurtoren", 118, 156, {}, {"y": 1})
	for r in [[104, 158, 4.0], [132, 162, 3.4], [116, 168, 3.0]]: n("rots", r[0], r[1], {"r": r[2], "hoog": 0.7, "zaad": int(r[2] * 10)}, {"y": -2})
	merk("vuurtoren", 118, 156, 41)
	lamp(118, 156, 40, 60)
	n("schip", -96, 64, {"draai": 1, "kleur": "blauw"}, {"y": -2})
	merk("pont", -20, 190)
	for q in [[-4, 134, "rood"], [-26, 122, "geel"]]:
		n("parasol", q[0], q[1], {"kleur": q[2]})
		n("stoel", q[0] + 10, q[1] + 2, {"kleur": "blauw"})
	n("steiger", 26, 176, {"lang": 15, "draai": 1}, {"y": -1})
	for q in [[40, 246], [-70, 292]]: n("boei", q[0], q[1], {}, {"y": -2})

func _haven_liggend() -> void:
	n("vuurtoren", 196, 78, {}, {"y": 1})
	for r in [[182, 80, 4.0], [210, 84, 3.4], [194, 90, 3.0]]: n("rots", r[0], r[1], {"r": r[2], "hoog": 0.7, "zaad": int(r[2] * 10)}, {"y": -2})
	merk("vuurtoren", 196, 78, 41)
	lamp(196, 78, 40, 60)
	n("schip", 92, -62, {"draai": 1, "kleur": "blauw"}, {"y": -2})
	merk("pont", 236, 20)
	for q in [[126, 84, "rood"], [120, 108, "geel"]]:
		n("parasol", q[0], q[1], {"kleur": q[2]})
		n("stoel", q[0] + 10, q[1] + 2, {"kleur": "blauw"})
	n("steiger", 150, 50, {"lang": 20}, {"y": -1})
	for q in [[280, -60], [300, 60]]: n("boei", q[0], q[1], {}, {"y": -2})

# ------------------------------------------------------------------ bomen en bloemen, waar plaats is

const BOMEN := {"hup": ["loof", "loof", "bloesem", "geel"], "los": ["herfst", "loof", "goud", "loof", "herfst"], "leesspel": ["loof", "bloesem", "appel", "geel"], "klopt": ["loof", "goud", "loof"],
	"tenzij": ["loof", "loof", "mint"], "bron": ["geel", "mint", "loof"]}

func _dichtbij(p: Vector2) -> String:
	var wie := ""
	var af := 1e9
	for m: String in BLAD[blad].midden:
		var d := p.distance_to(Vector2(BLAD[blad].midden[m][0], BLAD[blad].midden[m][1]))
		if d < af:
			af = d
			wie = m
	return wie

## Waar het bord staat (de voet van de palen), vanaf het midden, en hoe lang de palen zijn. Het maatje zit erop; Enzo hangt eronder.
const BORD := {"hup": [-62, 56, 12], "los": [64, 54, 12], "leesspel": [-62, 62, 12], "klopt": [64, 68, 12], "tenzij": [-66, 98, 12], "bron": [66, 112, 54]}

## De plaats van het bord en het maatje: daar blijft het leeg.
func bordvak(m: String) -> Rect2i:
	var c: Array = BLAD[blad].midden[m]
	return Rect2i(c[0] + BORD[m][0] - 56, c[1] + BORD[m][1] - 86, 112, 94)

func _bos() -> void:
	var bl: Dictionary = BLAD[blad]
	var bord: Array = bl.midden.keys().map(func(m): return bordvak(m))
	var staat: Array = []
	var bezet := _huizen.duplicate()
	var aantal := int(bl.maat[0] * bl.maat[1] / (620.0 if blad == "staand" else 760.0))
	C = Vector2i.ZERO
	for i in aantal:
		var px: float = Ruis.punt(i, 1, 61) * bl.maat[0]
		var py: float = bl.einder + 8 + Ruis.punt(i, 2, 61) * (bl.maat[1] - bl.einder + 10)
		if not in_beeld(px, py, 60.0): continue
		var q := gp(px, py)
		if not _in(roundi(q[0]), roundi(q[1])): continue
		var cel := _i(roundi(q[0]), roundi(q[1]))
		if _mt[cel] < 0 or not _stoffen[_mt[cel]].naam == "gras" or _stoffen[_mt[cel]].soort in ["bloem", "kort", "nat"]: continue
		var wie := _dichtbij(Vector2(px, py))
		var dicht := Ruis.wolk(px, py * 1.6, 70.0, 33)            # bosjes en open plekken
		if dicht < 0.47 and Ruis.punt(i, 3, 61) > 0.16: continue
		var den_ := Ruis.punt(i, 4, 61) < (0.34 if wie == "hup" else 0.22 if wie in ["leesspel", "bron"] else 0.06)
		var r := 3.4 + Ruis.punt(i, 5, 61) * 2.6
		var half := r * 2.3
		var hoog := (16.0 + 8.0 * Ruis.punt(i, 5, 61)) * 2.0 if den_ else r * 5.2
		var vlak_ := Rect2i(int(px - half), int(py - hoog), int(half * 2), int(hoog) + 3)
		if bord.any(func(t): return t.intersects(vlak_)): continue
		if bezet.any(func(t): return t.intersects(vlak_)): continue
		var te := false
		for s: Vector3 in staat: if absf(s.x - px) < (s.z + half) * 0.62 and absf(s.y - py) < 9.0: te = true
		if te: continue
		# niet in de weg of in het water
		var nat := false
		for k in [[-4, 0], [4, 0], [0, -4], [0, 4], [3, 3], [-3, -3]]:
			var c2 := _i(roundi(q[0]) + k[0], roundi(q[1]) + k[1])
			if not _in(roundi(q[0]) + k[0], roundi(q[1]) + k[1]) or _mt[c2] < 0: continue
			if _stoffen[_mt[c2]].naam != "gras": nat = true
		# en niet met zijn kruin voor de rivier
		for k: float in [0.3, 0.6, 0.9]:
			var c3 := gp(px, py - hoog * k)
			if _in(roundi(c3[0]), roundi(c3[1])) and _is_water(_i(roundi(c3[0]), roundi(c3[1]))) and Ruis.punt(i, 11, 61) < 0.86: nat = true
		if nat: continue
		staat.append(Vector3(px, py, half))
		var soort: String = BOMEN[wie][Ruis.heel(i, 6, 61) % BOMEN[wie].size()]
		if py < bl.einder + 34 and (den_ or Ruis.punt(i, 9, 61) < 0.55) and px > 90: continue
		if den_: n("den", px, py, {"h": 14 + int(Ruis.punt(i, 5, 61) * 3.0) * 4, "zaad": i % 4})
		elif wie == "tenzij" and Ruis.punt(i, 8, 61) < 0.5: n("populier", px, py, {"h": 14, "zaad": 1})
		else: n("boom", px, py, {"r": snappedf(r, 0.6), "kleur": soort, "zaad": i % 5})

func _strooi_alles() -> void:
	strooi(["spriet", "pol"], _heel(), int(b * h / 2300.0), {"op": ["gras"], "zaad": 5})
	strooi(["madelief_klein", "boterbloem", "klaproos", "klaver"], _heel(), int(b * h / 7000.0), {"op": ["gras"], "groep": 4, "zaad": 21})

func _heel() -> Gebied:
	var p := vak_.position
	var s := vak_.size
	return veelhoek([gp(p.x, p.y), gp(p.x + s.x, p.y), gp(p.x + s.x, p.y + s.y), gp(p.x, p.y + s.y)])

## De bollenvelden krijgen hun kleur pas als de grond er ligt.
func _glans() -> void:
	for v: Array in _velden:
		var g: Gebied = v[0]
		for x in range(floori(g.kader.position.x), ceili(g.kader.end.x)):
			for z in range(floori(g.kader.position.y), ceili(g.kader.end.y)):
				if g.af(x, z) > -1.0 or posmod(z, 4) == 3: continue
				var p := pixel(x, z)
				var k: Color = v[1][posmod(floori(z / 4.0), v[1].size())]
				var los := Ruis.punt(x, z, 3)
				for q in [[-1, 0], [0, 0], [-2, 1], [-1, 1], [0, 1], [1, 1]]:
					if Ruis.punt(x * 5 + q[0], z * 3 + q[1], 8) < 0.16: punt(p.x + q[0], p.y + q[1], Palet.LOOF[3])
					else: punt(p.x + q[0], p.y + q[1], k.lightened(0.2) if los > 0.6 and q[1] == 0 else k)

# ------------------------------------------------------------------ afmaken

## Zoals in plekbouw, maar onthoudt ook waar iets voor het water staat.
func _plak(img: Image, x0: int, y0: int, laag := -1, keer := Vector3.ONE) -> void:
	var px := img.get_data().to_int32_array()
	var ib := img.get_width()
	for y in range(maxi(0, -y0), mini(img.get_height(), h - y0)):
		for x in range(maxi(0, -x0), mini(ib, b - x0)):
			var c := px[y * ib + x]
			if (c >> 24 & 255) < 128: continue
			var i := (y + y0) * b + x + x0
			var k := (c & 255) << 16 | (c >> 8 & 255) << 8 | (c >> 16 & 255)
			_kl[i] = k if keer == Vector3.ONE else Art._donker(k, keer)
			if laag >= 0:
				if _laag[i] == WATER: _over[i] = 1
				_laag[i] = laag

## Dag en nacht uit dezelfde tekening: [dag, nacht, water, ervoor].
func maak_bladen() -> Array:
	avond = false
	var dag := maak_af()
	var nat := _masker(func(i: int) -> bool: return _laag[i] == WATER)
	var voor := _masker(func(i: int) -> bool: return _over[i] == 1)
	_nacht()
	return [dag, _naar_image(), nat, voor]

func _masker(f: Callable) -> Image:
	var uit := PackedInt32Array()
	uit.resize(b * h)
	for i in b * h: uit[i] = 0xFFFFFFFF if f.call(i) else 0
	return Image.create_from_data(b, h, false, Image.FORMAT_RGBA8, uit.to_byte_array())

const NACHT := Vector3(0.40, 0.47, 0.74)

func _nacht() -> void:
	var einder: int = BLAD[blad].einder - vak_.position.y
	# de lucht
	var rij: Array = Palet.LUCHT["nacht"].map(func(k): return Art.rgb(k))
	for y in mini(h, einder + 6):
		var t := float(maxi(0, y)) / einder * rij.size()
		var i := mini(int(t), rij.size() - 1)
		var rest := t - i
		for x in b:
			if _laag[y * b + x] != LUCHT: continue
			var j := i
			if i + 1 < rij.size() and ((rest > 0.86 and (x + y) % 2 == 0) or (rest > 0.72 and y % 2 == 0 and x % 4 == (y / 2 % 2) * 2)): j = i + 1
			_kl[y * b + x] = rij[j]
	for i in b * maxi(0, einder) / 560:
		var x := Ruis.heel(i, 3, 2) % b
		var y := Ruis.heel(i, 4, 2) % maxi(1, einder - 22)
		if _laag[y * b + x] == LUCHT: punt(x, y, Color("#FFF6D8"), 0.9 if i % 3 == 0 else 0.45)
	# de lampen: eerst per pixel de sterkste, dan de kleur
	var sterk := PackedFloat32Array()
	sterk.resize(b * h)
	var wie := PackedInt32Array()
	wie.resize(b * h)
	for k in lichtjes.size():
		var l: Array = lichtjes[k]
		var s: float = l[1]
		for y in range(maxi(0, int(l[0].y - s / 1.3)), mini(h, int(l[0].y + s / 1.3) + 1)):
			for x in range(maxi(0, int(l[0].x - s)), mini(b, int(l[0].x + s) + 1)):
				var a: float = 1.0 - Vector2(x - l[0].x, (y - l[0].y) * 1.3).length() / s
				if a > sterk[y * b + x]:
					sterk[y * b + x] = a
					wie[y * b + x] = k
	tint = NACHT
	_avondkleur(0, 0, 0)                                  # vult _gloei
	for i in b * h:
		if _laag[i] == LUCHT: continue
		var c := _kl[i]
		if _gloei.has(c): continue
		var d := Art._donker(c, tint) + 0x0A0818
		if sterk[i] > 0.0:
			var t := ceilf(sterk[i] * 5.0 + ((i % b + i / b) % 2) * 0.34) / 5.0
			d = _meng(d, _verlicht(c, lichtjes[wie[i]][2]), minf(0.95, 0.1 + t))
		_kl[i] = d
