# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Ramen van dichtbij, 's avonds (Bron): *In de gracht zit een...*, en achter elke ruit vult iemand zelf in wat. Ook voor het gedicht dat de volgende ochtend achter een raam hangt.
## Elk raam is 176 x 132, (0, 0) = het midden; het glas in het midden (GLAS) is rustig en licht, daar past tekst. `<wie>#donker` en `<wie>#aan`.
##   hotel (mevrouw van kamer 4, een das)  pakhuis (een hamster en een plant)  dak (een haas onder de pannen)  wulp (weduwe Wulp, het laatste huis aan de overkant)
##   stuurhut (Otter, op de pont)  stadhuis (Reiger)  kamer7 (een jongen van vier: je ziet alleen zijn oren, en zijn tekening)  enzo (hij hangt er zelf)
const B := preload("res://onderdelen/bron/basis.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const BX := 88
const BY := 66
const GLAS := Rect2i(-58, -38, 116, 78)
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
const LICHT := ["#FFF8DC", "#FFF0BF", "#FFE19A", "#F8C97C", "#E3A765", "#BD8258"]
const SCHIM := ["#C9935F", "#AD7650", "#8F5F4A", "#744C45"]
const NACHT := ["#5A5F92", "#4A4E80", "#3B3E6C", "#2F315B", "#25264A"]
const WIE := {
	"hotel": {"muur": ["#9C97BC", "#8580A8", "#6F6A94", "#5B567F", "#48446A"], "steen": [22, 44], "lijst": ["#D9D4E6", "#B9B3CF", "#9690B2", "#6F6A92"], "gordijn": ["#C2636A", "#9A4455", "#743446", "#542738"], "boog": 20.0},
	"pakhuis": {"muur": ["#7A5A68", "#684B5C", "#573E50", "#473343", "#382937"], "steen": [7, 16], "lijst": ["#7FA08F", "#5E8377", "#456860", "#324E4B"], "gordijn": ["#E8D9B8", "#CDB58F", "#A48A70", "#7C6659"], "boog": 0.0, "luik": ["#8E4454", "#743648", "#5A2B3C", "#432130"]},
	"dak": {"muur": ["#6E789E", "#5C6589", "#4B5375", "#3C4361", "#2F354F"], "steen": [9, 14], "lijst": ["#D3CEDF", "#B1ABC6", "#8D87A8", "#68638A"], "gordijn": ["#A9C7B6", "#84A896", "#62867A", "#48665F"], "boog": 12.0, "pan": true},
	"wulp": {"muur": ["#B09AA8", "#988290", "#806C7D", "#69586A", "#534657"], "steen": [60, 400], "lijst": ["#9FC0D0", "#7C9DB2", "#5D7C94", "#435C75"], "gordijn": ["#F2EAD8", "#9DB9D6", "#C9BDB2", "#8A94AC"], "boog": 0.0, "ruit": true},
	"stuurhut": {"muur": ["#C2A274", "#A5835E", "#876A51", "#6B5345", "#523F3A"], "steen": [13, 400], "lijst": ["#FBD98C", "#DDAE5C", "#B08249", "#7C5A3E"], "gordijn": [], "boog": 26.0},
	"stadhuis": {"muur": ["#A9ABC0", "#9092AB", "#777995", "#60627E", "#4B4D67"], "steen": [26, 58], "lijst": ["#CFD0DE", "#ADAFC4", "#898BA6", "#64668A"], "gordijn": ["#8C9A6C", "#6E7C58", "#556247", "#3F4A39"], "boog": 30.0},
	"kamer7": {"muur": ["#9C97BC", "#8580A8", "#6F6A94", "#5B567F", "#48446A"], "steen": [22, 44], "lijst": ["#D9D4E6", "#B9B3CF", "#9690B2", "#6F6A92"], "gordijn": ["#8FB0D8", "#6C8DB9", "#506E99", "#3A5277"], "boog": 20.0},
	"enzo": {"muur": ["#7A5A68", "#684B5C", "#573E50", "#473343", "#382937"], "steen": [7, 16], "lijst": ["#D3CEDF", "#B1ABC6", "#8D87A8", "#68638A"], "gordijn": [], "boog": 20.0},
}

static func _uit(rij: Array, toon: float, x: int, y: int) -> Color:
	var d: float = (BAYER[posmod(y, 4) * 4 + posmod(x, 4)] + 0.5) / 16.0
	return Color(rij[clampi(floori(toon + d), 0, rij.size() - 1)])

static func _top(W: Dictionary, x: float, breed: float) -> float:
	var b: float = W["boog"]
	return GLAS.position.y + (b * (1.0 - sqrt(maxf(0.0, 1.0 - pow(x / breed, 2)))) if b > 0.0 else 0.0)

static func raam(wie: String, aan: bool) -> Art.Plaat:
	var W: Dictionary = WIE[wie]
	var img := Image.create_empty(BX * 2, BY * 2, false, Image.FORMAT_RGBA8)
	var schim := _schim(wie)
	for j in BY * 2: for i in BX * 2:
		var x := i - BX
		var y := j - BY
		var d: float = (BAYER[posmod(j, 4) * 4 + posmod(i, 4)] + 0.5) / 16.0
		# naar de rand lost de muur op
		var weg := maxf((absf(x + 0.5) - 72.0) / 16.0, (absf(y + 0.5) - 52.0) / 14.0)
		if weg > d: continue
		var l := Rect2i(GLAS.position - Vector2i(7, 7), GLAS.size + Vector2i(14, 14))
		var in_glas := absf(x + 0.5) < 58.0 and y < 40 and y >= _top(W, x + 0.5, 58.0)
		var in_lijst := absf(x + 0.5) < 65.0 and y < 47 and y >= _top(W, x + 0.5, 65.0) - 7.0
		if in_glas: img.set_pixel(i, j, _glas(wie, W, x, y, aan, schim))
		elif in_lijst:
			var diep := maxf(absf(x + 0.5) - 58.0, maxf(y - 39.0, _top(W, x + 0.5, 58.0) - y)) / 7.0
			var t := 0.8 + (1.5 if diep > 0.84 or diep < 0.16 else 0.0) + 0.8 * clampf(0.5 - x / 90.0, 0.0, 1.0) - (0.7 if diep > 0.34 and diep < 0.5 else 0.0)
			img.set_pixel(i, j, _uit(W["lijst"], t, i, j))
		elif y >= 47 and y < 53 and absf(x + 0.5) < 71.0: img.set_pixel(i, j, _uit(W["lijst"], [0.0, 0.6, 1.2, 1.4, 2.8, 3.2][y - 47], i, j))
		elif W.has("luik") and absf(x + 0.5) > 66.0 and y > -44 and y < 46:
			var u := fposmod(absf(x + 0.5) - 66.0, 30.0)
			img.set_pixel(i, j, _uit(W["luik"], 1.0 + (1.4 if u < 1.5 or posmod(y + 44, 9) == 0 else 0.0) - (0.8 if posmod(y + 44, 9) == 1 else 0.0) + (0.7 if x < 0 else 0.0), i, j))
		else: img.set_pixel(i, j, _muur(W, x, y, aan, i, j))
	return Art.Plaat.new(img, -BX, -BY)

static func _muur(W: Dictionary, x: int, y: int, aan: bool, i: int, j: int) -> Color:
	var h: int = W["steen"][0]
	var b: int = W["steen"][1]
	var rij := floori((y + 200) / float(h))
	var s := b / 2 if posmod(rij, 2) == 0 else 0
	var t := 2.2 + (Ruis.punt(rij, floori((x + s + 400.0) / b), 7) - 0.5) * 1.1
	if W.has("pan"):                                                                   # leipannen, onderaan rond
		var px := fposmod(x + s + 400.0, b) - b * 0.5
		var py := posmod(y + 200, h)
		if py > h - 3 and absf(px) > b * 0.5 - 3.0: t += 1.5
		elif py == 0: t += 1.3
		elif py == 1: t -= 0.9
	elif posmod(y + 200, h) == 0 or posmod(x + s + 400, b) == 0: t += 1.1
	elif posmod(y + 200, h) == 1: t -= 0.6
	if aan:                                                                            # het licht valt op de muur eronder en ernaast
		var af := Vector2(maxf(absf(x) - 64.0, 0.0), maxf(absf(y + 4.0) - 48.0, 0.0)).length()
		t -= clampf(1.0 - af / 16.0, 0.0, 1.0) * 1.1
	return _uit(W["muur"], t, i, j)

static func _glas(wie: String, W: Dictionary, x: int, y: int, aan: bool, schim: Dictionary) -> Color:
	var g: Array = W["gordijn"]
	if g.size() > 0 and wie != "wulp":
		var breed := 13.0 + 5.0 * clampf((-y - 10.0) / 28.0, 0.0, 1.0) - 4.0 * exp(-pow((y - 12.0) / 7.0, 2))
		if absf(x + 0.5) > 58.0 - breed: return _uit(g, 0.8 + 1.3 * absf(sin((absf(x) + y * 0.06) * 0.75)) + (0.0 if aan else 1.2), x + BX, y + BY)
		if g.size() > 0 and y < _top(W, x, 58.0) + 6.0 + 2.0 * cos(x * 0.35): return _uit(g, 1.4 + (0.0 if aan else 1.0), x + BX, y + BY)
	elif wie == "wulp" and y < -20 + int(2.5 * absf(sin(x * 0.22))):                      # een half gordijntje met blauwe ruiten
		var a := posmod(x + 60, 10) < 4
		var c := posmod(y + 60, 10) < 4
		return _uit([g[1], g[3]] if a != c else ([g[3], "#6A7690"] if a else [g[0], g[2]]), 0.1 + (0.0 if aan else 0.9) + 0.3 * absf(sin(x * 0.22)), x + BX, y + BY)
	if wie == "kamer7" and x > 20 and x < 43 and y > 8 and y < 25:                        # zijn tekening, met plakband, te laag voor grote mensen
		var q := Vector2i(x - 20, y - 8)
		if q.y < 4 and (q.x < 5 or q.x > 18): return Color("#E9DDB0")
		if q.y in [7, 8] and q.x > 3 and q.x < 20 and posmod(q.x + q.y, 7) != 0: return Color("#6FAE74")
		if q.y in [11, 12] and q.x > 2 and q.x < 19 and posmod(q.x, 6) != 0: return Color("#5C8CC2")
		if q.y in [4, 5] and q.x in [8, 9, 14, 15]: return Color("#F0B840")
		return Color("#FFFDF4") if aan else Color("#B9B8CE")
	var k := Vector2i(x, y)
	if aan:
		if schim.has(k): return _uit(SCHIM, schim[k], x + BX, y + BY)
		return _uit(LICHT, 0.1 + maxf(0.0, Vector2(x / 46.0, (y + 2.0) / 34.0).length() - 0.55) * 2.6 + (0.5 if y > 33 else 0.0), x + BX, y + BY)
	var gl := fposmod(x + y * 0.8 + 300.0, 74.0)
	return _uit(NACHT, 1.5 + (y + 38) / 60.0 - (1.0 if gl < 10.0 or (gl > 15.0 and gl < 19.0) else 0.0) + (0.7 if schim.has(k) else 0.0), x + BX, y + BY)

## Wie er achter de ruit staat, als schim: laag in een hoek, zodat het midden vrij blijft. {pixel: toon}
static func _schim(wie: String) -> Dictionary:
	var uit := {}
	match wie:
		"hotel": _dier(uit, "das", "rust", 3, Vector2i(32, 62), 1.2)
		"pakhuis":
			_dier(uit, "hamster", "rust", 0, Vector2i(-34, 50), 1.1)
			for q: Array in [[30, 24, 3, 12], [26, 18, 9, 4], [35, 15, 9, 4], [30, 9, 4, 9], [22, 26, 6, 3], [39, 24, 6, 3]]: _ovaal(uit, q)
			for y in range(30, 41): for x in range(23 + (y - 30) / 4, 39 - (y - 30) / 4): uit[Vector2i(x, y)] = 1.6
		"dak": _dier(uit, "haas", "kijk", 0, Vector2i(-32, 58), 1.15)
		"wulp":                                                                            # een wulp: een klein hoofd, en een lange snavel die naar beneden krult
			for q: Array in [[32, 36, 17, 13], [28, 20, 7, 9], [25, 11, 7, 6.5]]: _ovaal(uit, q)
			for i in 30:
				var t := i / 29.0
				var p := Vector2(19.0 - t * 27.0, 12.0 + t * t * 12.0)
				for dx in range(-1, 2): for dy in range(-1, 1 if t > 0.5 else 2): uit[Vector2i(roundi(p.x) + dx, roundi(p.y) + dy)] = 1.4
			for y in range(1, 7): for x in range(19, 32): if absf(x - 25.5) < 6.5 - absf(y - 5) * 0.8: uit[Vector2i(x, y)] = 2.2      # een mutsje van kant
			for q: Array in [[-38, 22, 3, 7], [-38, 33, 6, 5]]: _ovaal(uit, q)                     # haar olielamp
		"stuurhut":
			_dier(uit, "otter@pont", "rust", 0, Vector2i(33, 60), 1.15)
			for y in range(4, 41): for x in range(-58, -18):                                   # het stuurrad
				var q := Vector2(x + 42.0, y - 30.0)
				var l := q.length()
				var spaak := fposmod(q.angle() * 8.0 / TAU + 0.5, 1.0)
				if absf(l - 17.0) < 2.0 or l < 4.0 or (l < 24.0 and absf(spaak - 0.5) * l < 1.3 * 8.0 / TAU): uit[Vector2i(x, y)] = 1.2
		"stadhuis": _dier(uit, "reiger", "rust", 3, Vector2i(34, 64), 1.15)
		"kamer7": _dier(uit, "haas", "rust", 3, Vector2i(-30, 84), 1.0)
		"enzo": _dier(uit, "vleermuis", "rust", 0, Vector2i(33, 44), 1.3)
	return uit

static func _ovaal(uit: Dictionary, q: Array) -> void:
	for y in range(floori(q[1] - q[3]), ceili(q[1] + q[3]) + 1): for x in range(floori(q[0] - q[2]), ceili(q[0] + q[2]) + 1):
		if pow((x - float(q[0])) / float(q[2]), 2) + pow((y - float(q[1])) / float(q[3]), 2) <= 1.0: uit[Vector2i(x, y)] = 1.3 + (y - float(q[1])) / float(q[3]) * 0.5

static func _dier(uit: Dictionary, wie: String, houding: String, kijkt: int, voet: Vector2i, maal: float) -> void:
	var p: Art.Plaat = B.uit_kast("beeld/dieren/" + wie, "%s/%s/%d" % [wie, houding, kijkt])
	for y in roundi(p.img.get_height() * maal): for x in roundi(p.img.get_width() * maal):
		if p.img.get_pixel(mini(int(x / maal), p.img.get_width() - 1), mini(int(y / maal), p.img.get_height() - 1)).a > 0.0: uit[Vector2i(roundi(p.dx * maal) + x, roundi(p.dy * maal) + y) + voet] = 1.5 + y / (p.img.get_height() * maal) * 0.6

static func dingen() -> Dictionary:
	var d := {}
	for w: String in WIE: for a in 2: d["%s#%s" % [w, ["donker", "aan"][a]]] = raam.bind(w, a == 1)
	return d
