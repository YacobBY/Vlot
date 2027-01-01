# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De tekening bij het stuk (Bron, verhaal 2): de oude brug, vijftig jaar geleden, met pen en een beetje waterverf. 130 x 168, dus twee passen er naast elkaar. Van onder naar boven:
##   leeg, regen of helder          de tekening zelf: nog geen nacht, de nacht van maandag op dinsdag, of die van dinsdag op woensdag
##   tram#0 tot #2                  alleen bij helder: het licht van de laatste tram rijdt weg
##   huib en siem                   Huib links, kletsnat; Siem rechts, met zijn trommeltje: ze kijken allebei naar waar de ander vandaan moet komen. huib_droog en siem_nat: voor als het kind het andersom probeert
##   regen_valt#0 tot #2            alleen bij regen, over alles heen
## Alles heeft (0, 0) linksboven in de tekening.  week (262 x 30): vier dagen met een nacht ertussen, zonder letters; in `week` staat waar welk vak ligt. week_gloed = een nacht die oplicht.
const B := preload("res://onderdelen/bron/basis.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const W := 130
const H := 168
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
const PAPIER := ["#FDF6E6", "#F7EDD8", "#ECDFC6", "#D8C6AA"]
const WAS := ["#F4ECDD", "#DEDADB", "#C2C2CF", "#A0A4BC", "#7F84A4", "#61668A"]
const INKT := "#473E50"
const INKT_L := "#857C8E"
const LICHT := ["#FFF6CF", "#FFE7A2", "#F9CF7C"]
const LAMP := Vector2(65, 49)
## De vakken van de weekstrook: [x, breed]; de oneven zijn nachten.
const WEEK := [[3, 46], [49, 24], [73, 46], [119, 24], [143, 46], [189, 24], [213, 46]]

static func _uit(rij: Array, toon: float, x: int, y: int) -> Color:
	var d: float = (BAYER[posmod(y, 4) * 4 + posmod(x, 4)] + 0.5) / 16.0
	return Color(rij[clampi(floori(toon + d), 0, rij.size() - 1)])

static func _lijn(img: Image, a: Vector2, b: Vector2, k: String, zaad := 1, los := 0.0) -> void:
	var n := maxi(ceili(a.distance_to(b)), 1)
	for i in n + 1:
		var q := a.lerp(b, i / float(n))
		if los > 0.0 and Ruis.punt(i / 3, zaad, 41) < los: continue
		var w := roundf((Ruis.vlek(i * 0.12, zaad * 3.7, 1.0, 9) - 0.5) * 1.5)           # de hand trilt een beetje
		var p := Vector2i(roundi(q.x + (w if absf(b.y - a.y) > absf(b.x - a.x) else 0.0)), roundi(q.y + (w if absf(b.y - a.y) <= absf(b.x - a.x) else 0.0)))
		if p.x >= 0 and p.y >= 0 and p.x < img.get_width() and p.y < img.get_height(): img.set_pixelv(p, Color(k))

static func _binnen(x: int, y: int) -> bool: return x >= 6 and x < W - 6 and y >= 6 and y < H - 6

static func brug(weer: String) -> Art.Plaat:
	var img := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	var nat := weer == "regen"
	var nacht := weer != "leeg"
	for y in H: for x in W:
		var rafel := 1.6 * (Ruis.vlek(x * 0.3, y * 0.3, 1.2, 5) - 0.5)
		if minf(minf(x, W - 1 - x), minf(y, H - 1 - y)) + rafel < 0.4: continue
		var papier := _uit(PAPIER, 0.4 + (Ruis.vlek(x * 0.10, y * 0.10, 2.0, 3) - 0.5) * 1.3, x, y)
		img.set_pixel(x, y, papier)
		if not _binnen(x, y): continue
		var arceer := posmod(x + y, 5) == 0 and Ruis.punt((x - y) / 9, (x + y) / 5, 12) > 0.18
		var l := Vector2(x, y).distance_to(LAMP)
		var boog := Vector2((x - 65.0) / 47.0, (y - 172.0) / 27.0).length()
		var t := 0.0
		if y < 94:                                                            # de lucht
			if not nacht:
				if arceer and Ruis.punt(x / 14, y / 14, 7) > 0.5: img.set_pixel(x, y, Color("#D9D0CC"))
				continue
			if nat:
				t = 2.3 + (0.9 if Ruis.vlek(x * 0.16, y * 0.34, 2.6, 15) > 0.56 else 0.0) - y * 0.006
				t -= clampf(1.0 - l / 44.0, 0.0, 1.0) * 2.0 + (0.7 if absf(l - 30.0) < 2.0 else 0.0)            # een waas om de lamp
			else: t = 4.2 - y * 0.022 - clampf(1.0 - l / 26.0, 0.0, 1.0) * 3.0
			if arceer and l > 14.0: t += 1.1
		elif y < 112: t = 1.0 + (1.0 if nacht else -0.4) + (0.6 if y < 97 else 0.0)        # de verre leuning
		elif y < 139:                                                         # het dek, met licht van de lamp erop
			t = 0.7 + (0.9 if nacht else -0.5) + absf(x - 65.0) / 60.0 - (0.9 if nacht and absf(x - 65.0) < 10.0 + (y - 112) * 0.7 else 0.0)
			if nat and Ruis.vlek(x * 0.12, y * 0.5, 2.0, 22) > 0.62: t += 0.9                          # plassen
		elif y < 145: t = 0.2 if y < 142 else 2.6
		elif boog < 1.0: t = (4.2 if nacht else 2.2) - (1.2 if posmod(y, 4) == 0 and Ruis.punt(x / 6, y, 4) > 0.4 else 0.0)
		else: t = 1.3 + (0.9 if nacht else -0.3) + (0.8 if arceer and x > 90 else 0.0)
		img.set_pixel(x, y, _uit(WAS, maxf(t, 0.0), x, y))
	# de huizen in de verte, en de sterren
	if nacht and not nat:
		for i in 30:
			var s := Vector2i(8 + int(Ruis.punt(i, 2, 33) * 113.0), 8 + int(Ruis.punt(i, 6, 33) * 66.0))
			if Vector2(s).distance_to(LAMP) < 20.0: continue
			img.set_pixelv(s, Color("#FFFDF0"))
			if i % 4 == 0: for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: img.set_pixelv(s + o, Color("#E8E4E4"))
	var h := 86.0
	for i in 9:
		var x0 := 7.0 + i * 13.0
		var top := h - 3.0 - 6.0 * Ruis.punt(i, 4, 18)
		for q: Array in [[Vector2(x0, 94), Vector2(x0, top + 3)], [Vector2(x0, top + 3), Vector2(x0 + 6, top)], [Vector2(x0 + 6, top), Vector2(x0 + 12, top + 3)], [Vector2(x0 + 12, top + 3), Vector2(x0 + 12, 94)]]: _lijn(img, q[0], q[1], INKT_L, i, 0.16)
	# de leuning, het dek, de boog
	_lijn(img, Vector2(6, 95), Vector2(123, 95), INKT, 2)
	_lijn(img, Vector2(6, 98), Vector2(123, 98), INKT_L, 3, 0.2)
	_lijn(img, Vector2(6, 112), Vector2(123, 112), INKT, 4)
	for i in 12: _lijn(img, Vector2(10 + i * 10 - (5 if i % 2 else 0), 99), Vector2(10 + i * 10 - (5 if i % 2 else 0), 111), INKT_L, 5 + i, 0.25)
	_lijn(img, Vector2(6, 105), Vector2(123, 105), INKT_L, 6, 0.4)
	for i in 4: _lijn(img, Vector2(6, 116 + i * 6), Vector2(123, 116 + i * 6), INKT_L, 20 + i, 0.55)
	for i in 14: _lijn(img, Vector2(65 + (i - 6.5) * 9.0, 113), Vector2(65 + (i - 6.5) * 13.0, 138), INKT_L, 30 + i, 0.5)
	_lijn(img, Vector2(6, 139), Vector2(123, 139), INKT, 7)
	_lijn(img, Vector2(6, 145), Vector2(123, 145), INKT, 8)
	for i in 41:
		var a := PI + PI * i / 40.0
		var b := PI + PI * (i + 1) / 40.0
		for r: float in [1.0, 1.16]:
			var p := Vector2(65 + cos(a) * 47.0 * r, 172 + sin(a) * 27.0 * r)
			var q := Vector2(65 + cos(b) * 47.0 * r, 172 + sin(b) * 27.0 * r)
			if p.y < H - 6 and q.y < H - 6 and p.y > 145 and p.x > 6 and p.x < 123 and q.x > 6 and q.x < 123: _lijn(img, p, q, INKT if r == 1.0 else INKT_L, 9)
	# de lantaarn
	for y in range(57, 112): for d in range(-1, 3): img.set_pixel(64 + d, y, Color(INKT) if d in [-1, 2] else _uit(WAS, 3.0 if d == 0 else 2.0, 64 + d, y))
	for y in range(106, 112): for d in range(-3, 5): img.set_pixel(64 + d, y, Color(INKT) if d in [-3, 4] or y == 106 else _uit(WAS, 2.6, 64 + d, y))
	for y in range(36, 58):
		var half: int = [1, 2, 4, 6, 8, 9][y - 36] if y < 42 else (7 if y < 54 else (5 if y < 56 else 3))
		for d in range(-half, half + 1):
			var k := Color(INKT)
			if absi(d) < half and y > 42 and y < 54: k = _uit(LICHT, Vector2(d, y - 49).length() * 0.24, 65 + d, y) if nacht else Color(PAPIER[0])
			elif absi(d) < half and y in [39, 40]: k = Color(WAS[4])
			if y > 42 and y < 54 and d == 0: k = Color(INKT_L)
			img.set_pixel(65 + d, y, k)
	if nacht: for y in range(113, 138): for d in range(-6, 7):                       # de lamp op de natte stenen
		if nat and Ruis.punt(d / 2, y / 2, 8) < 0.5 and absf(d) < 2.0 + (y - 112) * 0.16: img.set_pixel(65 + d, y, Color(LICHT[1]))
	# het kader: twee keer langs de liniaal
	for k: Array in [[5, INKT, 0.0], [3, INKT_L, 0.3]]:
		var r: int = k[0]
		for q: Array in [[Vector2(r, r), Vector2(W - 1 - r, r)], [Vector2(W - 1 - r, r), Vector2(W - 1 - r, H - 1 - r)], [Vector2(W - 1 - r, H - 1 - r), Vector2(r, H - 1 - r)], [Vector2(r, H - 1 - r), Vector2(r, r)]]: _lijn(img, q[0], q[1], k[1], r, k[2])
	return Art.Plaat.new(img, 0, 0)

static func regen(n: int) -> Art.Plaat:
	var img := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	for i in 58:
		var x := 8.0 + Ruis.punt(i, 1, 50) * 118.0
		var y := 7.0 + fposmod(Ruis.punt(i, 5, 50) * 140.0 + n * 47.0, 140.0)
		var l := 7.0 + 5.0 * Ruis.punt(i, 9, 50)
		for k in int(l):
			var p := Vector2i(roundi(x - k * 0.34), roundi(y + k))
			if _binnen(p.x, p.y) and p.y < 160: img.set_pixelv(p, Color("#F7F2E8") if i % 3 == 0 else Color("#6F7494"))
	for i in 12:                                                              # spatten op het dek
		var p := Vector2i(10 + int(Ruis.punt(i, n, 61) * 108.0), 116 + int(Ruis.punt(i, n + 9, 61) * 20.0))
		for o: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(0, 0)]: img.set_pixelv(p + o, Color("#F7F2E8"))
	return Art.Plaat.new(img, 0, 0)

static func tram(n: int) -> Art.Plaat:
	var img := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	var x := [88, 101, 113][n] as int
	var b := [10, 7, 4][n] as int
	var h := [7, 5, 3][n] as int
	for y in range(93 - h - 2, 94): for d in range(-1, b + 1):
		if x + d >= W - 7: continue
		var rand := d in [-1, b] or y in [93 - h - 2, 93]
		img.set_pixel(x + d, y, Color(INKT) if rand else (Color(LICHT[1]) if y < 92 and (d + 1) % 4 != 0 else Color(WAS[3])))
	for d in range(7, x - 2): if d % 4 == 0: img.set_pixel(d, 93, Color(LICHT[2]))
	return Art.Plaat.new(img, 0, 0)

## Een dier uit de kast, nagetekend: de lijnen in inkt, de kleuren als waterverf.
static func broer(wie: String, houding: String, kijkt: int, voet: Vector2i, nat := false) -> Art.Plaat:
	var p: Art.Plaat = B.uit_kast("beeld/dieren/" + wie, "%s/%s/%d" % [wie, houding, kijkt])
	var b := p.img.get_width()
	var h := p.img.get_height()
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for y in h: for x in b:
		var k := p.img.get_pixel(x, y)
		if k.a == 0.0: continue
		var l := k.get_luminance()
		var rand := false
		for o: Vector2i in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]:
			var q := Vector2i(x, y) + o
			if q.x < 0 or q.y < 0 or q.x >= b or q.y >= h or p.img.get_pixelv(q).a == 0.0: rand = true
		if rand or l < 0.20:
			img.set_pixel(x, y, Color(INKT))
			continue
		var d: float = (BAYER[posmod(y, 4) * 4 + posmod(x, 4)] + 0.5) / 16.0 - 0.5
		var w := Color(k.r, k.g, k.b).lerp(Color("#FBF1DE"), 0.36 if not nat else 0.24)
		w = w.lerp(Color(l, l, l * 1.04), 0.16)
		var lw := maxf(w.get_luminance(), 0.05)                                    # alleen het licht gaat in trapjes, de kleur blijft heel
		var trap := (roundf(lw * 6.0 + d * 0.8) / 6.0) / lw
		w = Color(clampf(w.r * trap, 0.0, 1.0), clampf(w.g * trap, 0.0, 1.0), clampf(w.b * trap, 0.0, 1.0))
		if x + 1 < b and p.img.get_pixel(x + 1, y).a > 0.0 and l - p.img.get_pixel(x + 1, y).get_luminance() > 0.17: w = Color(INKT_L)
		if nat and posmod(x * 2 + y, 7) == 0 and l > 0.3: w = w.lerp(Color(WAS[4]), 0.45)
		img.set_pixel(x, y, w)
	if nat:                                                                  # het druipt van hem af
		var uit := Image.create_empty(b, h + 4, false, Image.FORMAT_RGBA8)
		uit.blit_rect(img, Rect2i(0, 0, b, h), Vector2i.ZERO)
		for i in 7:
			var x := 6 + i * (b - 12) / 7
			for y in range(h - 1, 0, -1):
				if img.get_pixel(x, y).a > 0.0:
					for e in 3: if y + 1 + e < h + 4: uit.set_pixel(x, y + 1 + e, Color("#6F7494"))
					break
		img = uit
	return Art.Plaat.new(img, p.dx + voet.x, p.dy + voet.y)

static func week() -> Art.Plaat:
	var img := Image.create_empty(262, 30, false, Image.FORMAT_RGBA8)
	for y in 30: for x in 262:
		if minf(minf(x, 261 - x), minf(y, 29 - y)) + 1.4 * (Ruis.vlek(x * 0.3, y * 0.3, 1.2, 8) - 0.5) < 0.3: continue
		img.set_pixel(x, y, _uit(PAPIER, 0.4 + (Ruis.vlek(x * 0.1, y * 0.1, 2.0, 4) - 0.5) * 1.2, x, y))
	for i in WEEK.size():
		var v: Array = WEEK[i]
		if i % 2 == 1:
			for y in range(4, 26): for x in range(v[0], v[0] + v[1]): img.set_pixel(x, y, _uit(WAS, 4.4 - (y - 4) * 0.03 + (0.9 if posmod(x + y, 5) == 0 else 0.0), x, y))
			var m := Vector2(v[0] + v[1] * 0.5, 13.0)
			for y in range(6, 22): for x in range(v[0] + 2, v[0] + v[1] - 2):
				var q := Vector2(x + 0.5, y + 0.5) - m
				if q.length() < 5.0 and (q - Vector2(2.4, -1.6)).length() > 4.3: img.set_pixel(x, y, Color("#FFF3C8"))
			for s: Array in [[4, 7], [19, 9], [6, 21], [18, 20]]: img.set_pixel(v[0] + s[0], s[1], Color("#FFFDF0"))
		if i > 0: _lijn(img, Vector2(v[0], 4), Vector2(v[0], 25), INKT, 40 + i)
	for y: int in [3, 26]: _lijn(img, Vector2(3, y), Vector2(258, y), INKT, 50 + y)
	_lijn(img, Vector2(3, 3), Vector2(3, 26), INKT, 52)
	_lijn(img, Vector2(258, 3), Vector2(258, 26), INKT, 53)
	return Art.Plaat.new(img, 0, 0)

static func gloed() -> Art.Plaat:
	var img := Image.create_empty(34, 32, false, Image.FORMAT_RGBA8)
	for y in 32: for x in 34:
		var d := maxf(absf(x - 16.5) - 12.0, absf(y - 15.5) - 11.0)
		if d > 0.0 and d < 4.0 and d / 4.0 < 1.0 - (BAYER[posmod(y, 4) * 4 + posmod(x, 4)] + 0.5) / 16.0 * 0.8: img.set_pixel(x, y, Color(1.0, 0.85, 0.5, 0.9 if d < 2.0 else 0.6))
	return Art.Plaat.new(img, -5, -1)

static func dingen() -> Dictionary:
	var d := {"leeg": brug.bind("leeg"), "regen": brug.bind("regen"), "helder": brug.bind("helder"), "week": week, "week_gloed": gloed,
		"huib": broer.bind("schildpad@rood", "natA", 0, Vector2i(33, 134), true), "huib_droog": broer.bind("schildpad@rood", "rust", 0, Vector2i(33, 134)),
		"siem": broer.bind("schildpad@trommel", "rust", 3, Vector2i(97, 134)), "siem_nat": broer.bind("schildpad@trommel", "sip", 3, Vector2i(97, 134), true)}
	for n in 3:
		d["regen_valt#%d" % n] = regen.bind(n)
		d["tram#%d" % n] = tram.bind(n)
	return d
