# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het Letterpad zelf: de lucht, de scheve huizen in drie lagen (ver, midden, dichtbij), de kronkelende keien, en het laagje gevallen letters. Laat op een herfstmiddag; in de avond branden er ramen.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const Huis := preload("huis.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")

const HEMEL: Array = [Color("#7FA9D2"), Color("#94B8DA"), Color("#ACC8DF"), Color("#C6D6DF"), Color("#DFDFD6"), Color("#F2E2C6"), Color("#FCDFB0"), Color("#FFD9A0"), Color("#FFE3B4")]
const NACHT: Array = [Color("#1D2453"), Color("#252E61"), Color("#303C72"), Color("#3F4C84"), Color("#555F94"), Color("#756FA0"), Color("#9B83A9"), Color("#C39CAC"), Color("#E3B6A6")]

static func hemel(x: int, y: int, avond: bool) -> Color:
	var t := 1.2 + 6.9 * pow(clampf((y + 60.0) / 250.0, 0.0, 1.0), 1.15) + minf(0.0, y + 60.0) / 60.0
	return (NACHT if avond else HEMEL)[clampi(Vel.trap(t, x, y), 0, 8)]

# ------------------------------------------------------------------ licht

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func _om(x: float, y: float, m: Vector2, r: Vector2) -> float: return _val(Vector2((x - m.x) / r.x, (y - m.y) / r.y).length())

## De huizen: de zon staat laag, rechts achter. Links vangen de gevels hem bovenaan, rechts staan ze in hun eigen schaduw.
static func licht(x: int, y: int) -> float:
	if y > vloerrij(x): return grondlicht(x, y)
	var l := 2.0
	if x < 139: l -= 1.9 * clampf((150.0 - x * 0.55 - y) / 14.0, 0.0, 1.0)
	else: l += 0.5 - 1.0 * clampf((40.0 - y) / 90.0, 0.0, 1.0)
	l -= 0.7 * _om(x, y, Vector2(139, 190), Vector2(60, 60))
	return l

static func vloerrij(x: int) -> int: return 263 if x < 76 else 268 if x > 205 else 196

static func grondlicht(x: int, y: int) -> float:
	var l := 2.1
	l -= 1.5 * clampf((26.0 - absf(x + (y - 300.0) * 1.3 - 138.0)) / 9.0, 0.0, 1.0) * clampf((y - 232.0) / 40.0, 0.0, 1.0)
	l -= 0.9 * _om(x, y, Vector2(140, 206), Vector2(46, 26))
	l += 0.9 * clampf((y - 326.0) / 50.0, 0.0, 1.0)
	l += 0.5 * clampf((40.0 - x) / 60.0, 0.0, 1.0)
	return l

# ------------------------------------------------------------------ de lagen

## De doeken, van ver naar dichtbij, met hoeveel nevel eroverheen ligt.
static func lagen(avond: bool) -> Array:
	var o := M.BOVEN
	var uit := []
	for q: Array in [[_vloer, 0.0], [_ver, 0.34], [_midden, 0.12], [_dichtbij, 0.0]]:
		var v := Vel.new(270, 360 + o)
		q[0].call(v, o, avond)
		uit.append([v, q[1]])
	return uit

static func _vloer(v: Vel, o: int, _avond: bool) -> void:
	grond(v, o)
	schaduwen(v, o)
	letters(v, o)

static func _ver(v: Vel, o: int, avond: bool) -> void:
	# het huisje dat de steeg afsluit, met een poortje erdoorheen
	Huis.new({"voet": 206, "top": 82.0, "l": [[0, 92], [40, 93], [120, 102]], "r": [[0, 128], [40, 130], [120, 141]], "rij": R.ROZE, "toon": 2, "kap": "punt", "kaph": 32.0, "kaprij": R.PAPIER, "zaad": 4, "avond": avond,
		"vloeren": [36.0], "ramen": [{"u": 13.0, "w": 48.0, "b": 9.0, "h": 15.0, "brandt": true}, {"u": 14.0, "w": 86.0, "b": 7.0, "h": 9.0}]}).teken(v, o)
	Huis.new({"voet": 203, "top": 60.0, "l": [[0, 122], [60, 120], [100, 124]], "r": [[0, 166], [60, 166], [100, 162]], "rij": R.ZANDSTEEN, "toon": 2, "kap": "dak", "kaph": 30.0, "kaprij": R.POT, "zaad": 8, "avond": avond,
		"ramen": [{"u": 6.0, "w": 34.0, "b": 9.0, "h": 13.0, "brandt": true}, {"u": 27.0, "w": 34.0, "b": 9.0, "h": 13.0}]}).teken(v, o)
	v.blok(131, 98 + o, 139, 122 + o, R.BAKSTEEN, 3)                                 # de schoorsteen
	v.blok(130, 96 + o, 140, 100 + o, R.BAKSTEEN, 2)
	# het poortje: je ziet er nog net licht doorheen
	for y in range(177, 203): for x in range(131, 153):
		var d := x + 0.5 - 142.0
		var r := 10.0
		if y < 187 and Vector2(d, y - 187.0).length() > r or absf(d) > r: continue
		var rand := absf(d) > r - 2.0 or y < 187 and Vector2(d, y - 187.0).length() > r - 2.0
		if rand: v.zet(x, y + o, R.MARMER, 2)
		else: v.kleur(x, y + o, (Palet.LICHT_D if avond else Color("#FFF0C8")) if d > -3.0 and y > 185 else Color("#8F7C96"))
	Huis.new({"voet": 211, "top": 98.0, "l": [[0, 161], [50, 157], [130, 149]], "r": [[0, 204], [50, 200], [130, 191]], "rij": R.WAND, "toon": 2, "kap": "trap", "kaph": 30.0, "kaprij": R.PAPIER, "zaad": 6, "avond": avond,
		"vloeren": [44.0], "ramen": [{"u": 8.0, "w": 54.0, "b": 9.0, "h": 15.0, "brandt": true}, {"u": 25.0, "w": 54.0, "b": 9.0, "h": 15.0}, {"u": 16.0, "w": 86.0, "b": 9.0, "h": 12.0}, {"u": 6.0, "w": 16.0, "b": 10.0, "h": 17.0}]}).teken(v, o)

static func _midden(v: Vel, o: int, avond: bool) -> void:
	# links: geel pleisterwerk met vakwerk, dat naar de steeg toe valt
	Huis.new({"voet": 231, "top": 150.0, "l": [[0, 48], [62, 52], [62, 46], [118, 53], [118, 48], [230, 66]], "r": [[0, 103], [62, 108], [62, 112], [118, 119], [118, 123], [230, 139]], "rij": R.ZANDSTEEN, "toon": 2, "kap": "punt", "kaph": 52.0, "kaprij": R.NOOT,
		"zaad": 12, "avond": avond, "vloeren": [60.0, 116.0, 150.0], "zij": {"breed": 10, "kant": 1, "vp": M.VP, "krimp": 0.20, "toon": -1}, "onder": 8.0, "onderrij": R.BAKSTEEN,
		"balken": [[2, 0, 2, 200, 3.4], [53, 0, 53, 200, 3.4], [27.5, 62, 27.5, 118, 3.0], [4, 62, 24, 90, 2.6], [51, 62, 31, 90, 2.6], [27.5, 150, 27.5, 200, 3.0], [8, 152, 24, 176, 2.6], [47, 152, 31, 176, 2.6]],
		"ramen": [{"u": 8.0, "w": 94.0, "b": 14.0, "h": 17.0, "rij": R.PAPIER, "brandt": true}, {"u": 33.0, "w": 90.0, "b": 15.0, "h": 21.0, "rij": R.PAPIER, "brandt": true, "bak": R.NOOT}, {"u": 21.0, "w": 124.0, "b": 13.0, "h": 18.0, "luik": R.PETROL, "brandt": true}]}).teken(v, o)
	# rechts: baksteen, smal en hoog, met een trapgevel
	Huis.new({"voet": 240, "top": 168.0, "l": [[0, 172], [70, 168], [70, 164], [140, 157], [240, 144]], "r": [[0, 230], [70, 227], [70, 231], [140, 225], [240, 211]], "rij": R.BAKSTEEN, "stof": "steen", "toon": 2, "kap": "trap", "kaph": 50.0, "kaprij": R.ZANDSTEEN,
		"zaad": 21, "avond": avond, "vloeren": [68.0], "balkrij": R.ZANDSTEEN, "zij": {"breed": 9, "kant": -1, "vp": M.VP, "krimp": 0.18, "toon": 2},
		"ramen": [{"u": 10.0, "w": 86.0, "b": 13.0, "h": 24.0, "luik": R.GROEN, "brandt": true}, {"u": 38.0, "w": 86.0, "b": 13.0, "h": 24.0, "luik": R.GROEN}, {"u": 10.0, "w": 132.0, "b": 12.0, "h": 20.0}, {"u": 36.0, "w": 132.0, "b": 12.0, "h": 20.0, "brandt": true},
			{"u": 23.0, "w": 176.0, "b": 12.0, "h": 16.0, "vorm": "boog"}]}).teken(v, o)
	_deurtje(v, o, 184, 200, 204, 239, R.GROEN)
	_deurtje(v, o, 74, 190, 94, 230, R.ROOD)
	# een klimplant langs het rode huis, half al rood
	for i in 190:
		var t := Ruis.punt(i, 1, 51)
		var y := 234 - int(t * t * 128.0)
		var x := 174 + int((Ruis.punt(i, 2, 51) - 0.5) * (15.0 - 9.0 * t)) - int((240 - y) * 0.06)
		var k: Array = [R.GROEN, R.GROEN, R.GOUD, R.KOPER, R.GROEN][Ruis.heel(i, 3, 2) % 5]
		for q: Array in [[0, 0, 0], [1, 0, 0], [0, 1, 1], [1, 1, 1], [-1, 1, 1], [0, 2, 2]]: v.zet(x + q[0], y + q[1] + o, k, 3 + q[2])

## Een deurtje in de verte: [links, boven, rechts, onder], met een ronde bovenkant en een stoepje.
static func _deurtje(v: Vel, o: int, x0: int, y0: int, x1: int, y1: int, rij: Array) -> void:
	var m := (x0 + x1) * 0.5
	var r := (x1 - x0) * 0.5
	for y in range(y0 - 2, y1): for x in range(x0 - 2, x1 + 2):
		var d := Vector2(x + 0.5 - m, minf(0.0, y + 0.5 - y0 - r)).length() - r
		if d > 2.0: continue
		if d > 0.0: v.zet(x, y + o, R.ZANDSTEEN, 1 + int(x < m))
		else: v.zet(x, y + o, rij, (5 if posmod(x - x0, 5) == 0 else 3) + int(d > -1.0) * 2)
	v.zet(x1 - 4, (y0 + y1) / 2 + 3 + o, R.GOUD, 1)
	v.blok(x0 - 3, y1 - 2 + o, x1 + 3, y1 + 2 + o, R.MARMER, 3)

static func _dichtbij(v: Vel, o: int, avond: bool) -> void:
	# het huis van Uil: twee ronde ramen als ogen, een luifel als snavel, en boven op het dak twee pluimen
	Huis.new({"voet": 263, "top": 292.0, "l": [[0, -30], [88, -28], [88, -34], [170, -27], [380, -6]], "r": [[0, 66], [88, 69], [88, 75], [170, 82], [380, 106]], "rij": R.KAFT, "toon": 1, "kap": "oren", "kaph": 60.0, "kaprij": R.NOOT,
		"zaad": 31, "avond": avond, "vloeren": [86.0, 168.0, 290.0], "zij": {"breed": 13, "kant": 1, "vp": M.VP, "krimp": 0.24, "toon": -1}, "onder": 15.0, "onderrij": R.ZANDSTEEN,
		"balken": [[94, 15, 94, 292, 4.0], [32, 88, 32, 170, 3.4], [88, 88, 88, 170, 3.0], [60, 126, 60, 170, 3.0], [32, 170, 32, 292, 3.4], [66, 170, 66, 292, 3.4], [34, 172, 64, 220, 3.0]],
		"ramen": [{"u": 34.5, "w": 101.0, "b": 22.0, "h": 22.0, "vorm": "rond", "rij": R.NOOT, "ruit": 2, "brandt": true}, {"u": 63.5, "w": 101.0, "b": 22.0, "h": 22.0, "vorm": "rond", "rij": R.NOOT, "ruit": 2, "brandt": true},
			{"u": 39.0, "w": 196.0, "b": 20.0, "h": 30.0, "luik": R.PETROL}]}).teken(v, o)
	huis_raaf(avond).teken(v, o)
	_bij_uil(v, o)
	_bij_raaf(v, o)

## De omlijsting van de deur van Uil, met een luifel die op een snavel lijkt, een stoepje en een brievenbus.
static func _bij_uil(v: Vel, o: int) -> void:
	var d: Array = M.DEUR
	var m: float = (d[0] + d[2]) * 0.5
	var r: float = (d[2] - d[0]) * 0.5
	for y in range(d[1] - 4, d[3]): for x in range(d[0] - 4, d[2] + 4):
		var af := Vector2(x + 0.5 - m, minf(0.0, y + 0.5 - d[1] - r)).length() - r
		if af > 4.0: continue
		if af > 0.0: v.zet(x, y + o, R.NOOT, 2 + int(x < m) + int(af > 3.0) * 2 + int(af < 1.0) * 2)
		else: v.zet(x, y + o, R.NOOT, 8)
	# de snavel: een luifel van leien, met een punt naar beneden
	v.vh([[m - 15, 176 + o], [m + 19, 175 + o], [m + 13, 184 + o], [m + 3, 194 + o], [m - 9, 185 + o]], R.GOUD, func(x: int, y: int) -> int: return 4 + int(posmod(y, 4) == 0) + int(x < m) - int(y < 178 + o))
	# zijn brievenbus: er steekt nog post uit
	v.vh([[58, 219 + o], [63, 212 + o], [67, 219 + o]], R.NOOT, 3)
	v.blok(56, 219 + o, 69, 233 + o, R.ROOD, 4, {"rond": 1.0})
	v.blok(58, 221 + o, 67, 223 + o, R.NOOT, 8, {"kant": false, "lijn": false})
	v.vh([[60, 222 + o], [60, 215 + o], [66, 216 + o], [66, 222 + o]], R.PAPIER, 1)
	v.blok(60, 226 + o, 65, 229 + o, R.PAPIER, 2, {"kant": false, "lijn": false})
	v.blok(d[0] - 8, d[3] - 3 + o, d[2] + 8, d[3] + 3 + o, R.ZANDSTEEN, 2)
	for x in range(d[0] - 7, d[2] + 7): v.zet(x, d[3] - 3 + o, R.ZANDSTEEN, 1)

## Het huis van Raaf: donkere planken, bijna zwart. Zijn eerste raam is donker, want hij is uit; is hij thuis, dan ligt er een verlicht raam overheen (los.gd, raamraaf).
static func huis_raaf(avond: bool) -> Huis:
	return Huis.new({"voet": 269, "top": 250.0, "l": [[0, 211], [84, 206], [84, 200], [172, 190], [380, 166]], "r": [[0, 302], [84, 300], [84, 302], [172, 296], [380, 284]], "rij": R.IJZER, "stof": "latten", "toon": 3, "kap": "dak", "kaph": 50.0, "kaprij": R.PRUIM,
		"zaad": 41, "avond": avond, "vloeren": [82.0, 168.0], "balkrij": R.NOOT, "zij": {"breed": 12, "kant": -1, "vp": M.VP, "krimp": 0.22, "toon": 2}, "onder": 12.0, "onderrij": R.LILA,
		"ramen": [{"u": 16.0, "w": 100.0, "b": 18.0, "h": 30.0, "rij": R.GOUD, "ruit": 2}, {"u": 47.0, "w": 100.0, "b": 18.0, "h": 30.0, "rij": R.GOUD, "ruit": 2}, {"u": 18.0, "w": 190.0, "b": 18.0, "h": 26.0, "rij": R.GOUD}]})

static func _bij_raaf(v: Vel, o: int) -> void:
	var d: Array = M.DEURRAAF
	v.blok(d[0] - 4, d[1] - 4 + o, d[2] + 4, d[3] + o, R.NOOT, 5)
	v.blok(d[0], d[1] + o, d[2], d[3] + o, R.PRUIM, 8, {"kant": false})
	# boven de deur een plank om op te landen, met wat hij onderweg gevonden heeft: een sleutel, een lepel en een knoop
	v.blok(d[0] - 8, 190 + o, d[2] + 10, 193 + o, R.NOOT, 3)
	for x: int in [d[0] - 4, d[2] + 5]: v.st([[x, 193 + o], [x + (3 if x < 240 else -3), 197 + o]], 1.6, R.IJZER, 3, {"kant": false})
	v.ov(d[0] + 1, 186 + o, 2.6, 2.6, R.GOUD, 1); v.ov(d[0] + 1, 186 + o, 1.0, 1.0, R.NOOT, 6, {"kant": false, "lijn": false})
	v.st([[d[0] + 3, 188 + o], [d[0] + 10, 188.6 + o]], 1.6, R.GOUD, 2)
	v.ov(d[2] - 6, 187.6 + o, 2.8, 1.8, R.IJZER, 0); v.st([[d[2] - 4, 188 + o], [d[2] + 5, 188.6 + o]], 1.4, R.IJZER, 1)
	v.ov(d[2] + 8, 187.4 + o, 2.0, 2.2, R.ROOD, 2)
	v.blok(d[0] - 7, d[3] - 3 + o, d[2] + 7, d[3] + 3 + o, R.LILA, 3)
	for x in range(d[0] - 6, d[2] + 6): v.zet(x, d[3] - 3 + o, R.LILA, 2)

## Onder en links van wat er staat is de grond donkerder.
static func schaduwen(v: Vel, o: int) -> void:
	for x in range(0, 82): for y in range(263, 274): v.tint(x, y + o, 2 if y < 267 else 1)
	for x in range(196, 270): for y in range(269, 281): v.tint(x, y + o, 2 if y < 273 else 1)
	for q: Array in [[M.BAK.x - 4, M.BAK.y - 1, 15, 4], [M.TAFEL.x - 4, M.TAFEL.y, 17, 5], [M.LANTAARN.x - 5, M.LANTAARN.y, 11, 4], [M.HOOP.x - 4, M.HOOP.y - 3, 26, 7]]:
		for y in range(q[1] - q[3], q[1] + q[3] + 1): for x in range(q[0] - q[2], q[0] + q[2] + 1):
			var af := Vector2((x + 0.5 - q[0]) / float(q[2]), (y + 0.5 - q[1]) / float(q[3])).length()
			if af < 1.0: v.tint(x, y + o, 1 if af > 0.74 else 2)
	for i in 30: for j in 2: v.tint(M.LANTAARN.x - 4 - i, M.LANTAARN.y + i / 3 + j + o, 1)

# ------------------------------------------------------------------ de grond

## Keien in rijen die met de steeg mee buigen, met een gootje in het midden.
static func grond(v: Vel, o: int) -> void:
	for y in range(194, 360):
		var z := M.z(y + 0.5)
		var s := M.F / z
		var midden := M.midden(y)
		for x in 270:
			var wx := (x + 0.5 - midden) / s
			var goot := absf(wx)
			var rij: Array = R.STOEP
			var t := 3
			var buig := z + absf(wx) * 0.16 + 4.0 * sin(wx * 0.05)
			var rijnr := floori(buig / 10.5)
			var fz := fposmod(buig / 10.5, 1.0)
			var breed := 15.0 + Ruis.heel(rijnr, 3, 8) % 4
			var kx := wx / breed + 0.5 * (rijnr & 1) + Ruis.punt(rijnr, 5, 2)
			var fx := fposmod(kx, 1.0)
			var k := Ruis.heel(floori(kx), rijnr, 17)
			if goot < 4.6:
				rij = R.STOEP
				t = 5 if goot < 2.0 else 4
				if fposmod(buig / 9.0, 1.0) < 0.16: t += 1
			else:
				if k % 9 == 0: rij = R.KLINKER
				t = 2 + [0, 0, 1, 0, 1, 1, 0][k % 7]
				var px := 1.0 / s / breed
				var pz := z * z / M.DIEP / 10.5
				var hoek := Vector2(maxf(0.0, absf(fx - 0.5) - 0.34) / 0.16, maxf(0.0, absf(fz - 0.5) - 0.26) / 0.24).length()
				if y > 212:
					if fx < px * 1.0 or fz < pz * 0.9 or hoek > 1.05: t += 2
					elif fz > 1.0 - pz * 1.2 and y > 250: t -= 1
			v.zet(x, y + o, rij, t)

## Kleine krulletjes, haakjes en stukjes van gevallen letters: nooit een hele. a = de letter zelf, b = zijn donkere kant. KRUL is voor ver weg, GROOT voor vooraan.
const KRUL: Array = [
	[".aa...", "a..ab.", "....ab"], ["aab", "..a", ".ab"], [".a", "ab", "ab", ".a"], ["a.", "ba", "ba", "a."], ["aa.", "aab", ".a.", "a.."], ["a...a", ".aab."], ["aa", "ab"], ["..a", ".ab", "a.."],
	[".aaa", "ab..", "a..."], ["aaaa", "...b"], ["a", "b"], [".aa.", "a..b"], ["aaa.", "b..a", "...a"], ["..aa", "ab.."], ["ab", ".a", ".a", "ba"]]
const GROOT: Array = [
	[".aaa....", "aabaa..a", "a...baab", ".....ab."], ["aaab..", "...aa.", "....aa", "....ab", "...ab."], ["..aa", ".ab.", "aab.", "aa..", "aab.", ".ab.", "..aa"], [".aa.", "aaab", "aaab", ".aab", "..a.", ".ab.", "ab.."],
	["aa.....", ".aab...", "...aaa.", ".....ab"], ["aaaaab", "....ab", "...ab."], ["a......", "aab..a.", "..aaab."], ["...aa", "..ab.", ".ab..", "aab..", "aa..."], [".aab", "aaaa", "aaab", ".ab."], ["..aaa.", ".aab.a", "aab...", "ab...."]]
const KLEUREN: Array = [[R.GOUD, 2], [R.GOUD, 3], [R.KOPER, 2], [R.KOPER, 3], [R.ROOD, 4], [R.POT, 3], [R.PRUIM, 4], [R.KAFT, 3], [R.GOUD, 4]]

static func krul(v: Vel, x: int, y: int, nr: int, kleur_: int, om := false, groot := false) -> void:
	var rij: Array = GROOT if groot else KRUL
	var s: Array = rij[posmod(nr, rij.size())]
	var k: Array = KLEUREN[posmod(kleur_, KLEUREN.size())]
	for j in s.size():
		for i in s[j].length():
			var q: String = s[j][s[j].length() - 1 - i if om else i]
			if q != ".": v.zet(x + i, y + j, k[0], k[1] + (1 if q == "b" else 0))

## Hoe dik de letters liggen, 0 tot 1: in hoopjes tegen de gevels, en weinig in het midden waar je loopt.
static func dichtheid(x: float, y: float) -> float:
	var d := 0.012 + 0.07 * smoothstep(0.52, 0.85, Ruis.vlek(x * 0.8, y * 1.9, 26.0, 5))
	var links_ := 70.0 + maxf(0.0, 263.0 - y) * 0.62
	var rechts_ := 208.0 - maxf(0.0, 269.0 - y) * 0.52
	if y < 263.0: d += 0.34 * pow(clampf(1.0 - (x - links_) / 15.0, 0.0, 1.0), 1.5)
	else: d += 0.46 * pow(clampf(1.0 - (y - 263.0) / 15.0, 0.0, 1.0), 1.5) * clampf((84.0 - x) / 10.0, 0.0, 1.0) * float(x < 6.0 or x > 54.0)
	if y < 269.0: d += 0.34 * pow(clampf(1.0 - (rechts_ - x) / 15.0, 0.0, 1.0), 1.5)
	else: d += 0.46 * pow(clampf(1.0 - (y - 269.0) / 16.0, 0.0, 1.0), 1.5) * clampf((x - 192.0) / 10.0, 0.0, 1.0) * float(x < 220.0 or x > 262.0)
	d += 0.10 * _om(x, y, Vector2(M.HOOP.x - 4, M.HOOP.y - 2), Vector2(60, 20)) + 0.14 * _om(x, y, Vector2(M.LANTAARN), Vector2(20, 10))
	return d

static func letters(v: Vel, o: int) -> void:
	for y in range(200, 352):
		var schaal := clampf((y - 190.0) / 70.0, 0.25, 1.0)
		var groot := y > 276
		for x in range(-2, 268):
			var kans := Ruis.punt(x, y, 77)
			if kans > 0.25 or kans > dichtheid(x, y) * (0.13 if groot else 0.34): continue
			var h := Ruis.heel(x, y, 78)
			if schaal < 0.75:
				var k: Array = KLEUREN[h % 9]
				for i in 1 + h % 2: v.zet(x + i, y + o, k[0], k[1] + i)
				continue
			for i in 6 if groot else 3: v.tint(x + i - 1, y + (5 if groot else 3) + o, 1)
			krul(v, x, y + o, h >> 3, h >> 9, (h >> 6) & 1 == 1, groot)
