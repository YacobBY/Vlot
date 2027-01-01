# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://onderdelen/los/basis.gd"
## Wat er op het winterplein bij komt (verhaal 2): de post, de soep die zakt, de grote afdruk, de wekkers in de sneeuw, en de sneeuw op de toren.
const S: Array = Palet.SNEEUW
const BOUILLON := [Color("#FFD98C"), Color("#F7BE62"), Color("#EFA54C"), Color("#DD8B42"), Color("#B96C3C")]      ## die van plekken/dorpsplein/modellen.gd
const BODEM := [Color("#CDBBA4"), Color("#B9A48F"), Color("#A28C7E"), Color("#857070")]
const INKT := Color("#4A3F47")

static func _omlijn(img: Image, k := Color(0, 0, 0, 0)) -> Image:
	var uit: Image = img.duplicate()
	for y in img.get_height(): for x in img.get_width():
		if img.get_pixel(x, y).a > 0.0: continue
		for q: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
			var a := Vector2i(x, y) + q
			if a.x < 0 or a.y < 0 or a.x >= img.get_width() or a.y >= img.get_height() or img.get_pixelv(a).a < 0.9: continue
			var c := img.get_pixelv(a)
			uit.set_pixel(x, y, k if k.a > 0.0 else Color(c.r * Art.P_OMLIJN, c.g * Art.P_OMLIJN, c.b * Art.P_OMLIJN))
			break
	return uit

# ------------------------------------------------------------------------------------------ de post

## Een kaart, als blaadje in de lucht: vier hoeken [linksboven, rechtsboven, rechtsonder, linksonder] om het midden.
static func _kaart(h: Array, achterkant := false) -> Penseel:
	var t := Penseel.new(40, 34)
	var q: Array = h.map(func(p: Array) -> Array: return [20 + p[0], 17 + p[1]])
	var papier := [Color("#FFFDF6"), Color("#FFF6E4"), Color("#F0E2CC"), Color("#D9C7B4")]
	t.vh(q, papier, {"toon": 1 if not achterkant else 2})
	var op := func(u: float, v: float) -> Vector2:
		var a := Vector2(q[0][0], q[0][1]).lerp(Vector2(q[1][0], q[1][1]), u)
		return a.lerp(Vector2(q[3][0], q[3][1]).lerp(Vector2(q[2][0], q[2][1]), u), v)
	if achterkant: return t
	var z: Array = []
	for p: Array in [[0.70, 0.12], [0.92, 0.12], [0.92, 0.46], [0.70, 0.46]]: z.append([op.call(p[0], p[1]).x, op.call(p[0], p[1]).y])
	t.vh(z, [Color("#EC8078"), Color("#E0685E"), Color("#B94D4E")], {"toon": 1, "op": true})
	for r: Array in [[0.10, 0.56, 0.58], [0.10, 0.48, 0.76]]:
		var a: Vector2 = op.call(r[0], r[2])
		var b: Vector2 = op.call(r[1], r[2])
		t.st([[a.x, a.y], [b.x, b.y]], 1.0, [Color("#B9AEC2")], {"toon": 0, "glad": true, "lijn": false, "op": true})
	return t

## De kaart dwarrelt omlaag: vier standen. (0, 0) = het midden.
static func kaart(k: int) -> Art.Plaat:
	var h: Array = [[[-11, -6], [10, -8], [12, 6], [-9, 8]], [[-12, -2], [9, -7], [13, 1], [-8, 7]], [[-10, -8], [11, -5], [9, 8], [-12, 5]], [[-13, 2], [6, -6], [12, -1], [-6, 7]]][k]
	return van_beeld(_kaart(h, k == 3).klaar(), -20, -17)

## Op de rug van Punt: hij steekt schuin op zijn stekels, en drie ervan komen erdoorheen. (0, 0) = het punt `rug` van egel@punt.
static func kaart_rug() -> Art.Plaat:
	var t := _kaart([[-12, -9], [9, -12], [12, 2], [-9, 6]])
	for q: Array in [[12, 13], [20, 18], [27, 10]]:
		t.stip([[q[0], q[1]], [q[0] + 1, q[1]], [q[0], q[1] - 1]], Color("#8A7263"))
		t.stip([[q[0] + 1, q[1] - 2], [q[0] + 1, q[1] - 3]], Color("#C9B29A"))
		t.stip([[q[0] - 1, q[1] + 1], [q[0], q[1] + 1]], Color("#D9C7B4"))
	return van_beeld(t.klaar(), -20, -17)

# ------------------------------------------------------------------------------------------ de soep die opgaat

const SL := 62
const SD := 12
static func _af(x: float, z: float) -> float: return maxf(maxf(-x, x - SL + 1.0), maxf(-z, z - SD + 1.0)) + (Ruis.wolk(x + 40, z + 20, 6.0, 3) - 0.5) * 4.0

## Dezelfde plas als `soep` op het dorpsplein, maar leger. hoog: 1 = half (je ziet de bodem al), 0 = leeg, een kale geul. Zelfde nulpunt als het ding `soep`.
static func soepbak(hoog: int, k := 0) -> Art.Plaat:
	var x0 := -2 * (SD + 4)
	var b := 2 * (SL + SD + 9)
	var h := SL + SD + 12
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var diep := 6 if hoog == 0 else 4
	for j in h: for i in b:
		var py := j - 5 + 0.5
		var px := i + x0 + 0.5
		var x := (py + px * 0.5) * 0.5
		var z := (py - px * 0.5) * 0.5
		if _af(x, z) > 1.6: continue
		var wand := -1
		for s in range(1, diep + 1): if _af(x - s * 0.5, z - s * 0.5) > 1.6: wand = s; break
		var c: Color
		if wand >= 0: c = S[2] if wand <= 1 else (BODEM[3] if wand < diep else BODEM[2])
		else:
			c = BODEM[1] if Ruis.vlek(x, z * 1.4, 4.0, 3) > 0.42 else BODEM[0]
			if Ruis.punt(floori(x * 0.9), floori(z * 0.9), 8) > 0.90: c = BODEM[2]
			if hoog == 1:
				var af := _af(x, z) + (Ruis.wolk(x + k * 0.8, z * 1.4 - k * 0.6, 5.0, 7) - 0.5) * 2.4
				if af < -2.6: c = BOUILLON[0] if af > -3.2 else (BOUILLON[2] if Ruis.vlek(x + k * 1.3, z * 1.6 - k, 6.0, 9) > 0.4 else BOUILLON[1])
			elif Ruis.vlek(x * 1.3 + 5, z * 1.5, 5.0, 12) > 0.74: c = BOUILLON[1].lerp(BODEM[0], 0.45)      # wat er aan de bodem plakte
		img.set_pixel(i, j, c)
	img = _omlijn(img, Color("#A9A2BC"))
	var l: Array = [[van_beeld(img, x0, -5), 0, 0]]
	if hoog == 1:
		for i in 7:
			var x := 7.0 + i * 8.0 + Ruis.heel(i, 1, 6) % 3
			var z := 5.0 + Ruis.heel(i, 2, 6) % 3
			var v := V.Vat.new()
			if i % 2 == 0: v.bus(Vector3(0, 0.8, 0), 0.8, 1.35, 1.35, "wortel", "w", {"rond": 0.25, "toon": -1})
			else: v.bus(Vector3(0, 0.5, 0), 0.5, 1.25, 1.25, "prei", "p", {"rond": 0.3})
			l.append([v.klaar(), roundi((x - z) * 2), roundi(x + z) + (1 if (i + k) % 3 == 0 else 0)])
	return stapel(l)

## Soep om de enkels van Vos: over hem heen getekend, op zijn voetpunt (houding rust, kijkt rechtsonder; anders gespiegeld). 3 beeldjes.
static func enkels(k: int) -> Art.Plaat:
	var t := Penseel.new(50, 34)
	for q: Array in [[-6, -7, 5.0, 2.6], [-12.5, -2.0, 7.4, 3.4], [13.0, 1.6, 7.0, 3.3], [3.6, 6.6, 7.8, 3.6]]:
		var g := 0.5 * ((k + int(q[0] + 20)) % 3)
		t.ov(25 + q[0], 17 + q[1] + 0.6, q[2] + g, q[3] + g * 0.5, [BOUILLON[2], BOUILLON[2], BOUILLON[3]], {"toon": 0, "glad": true, "lijn": false})
		t.ring(25 + q[0], 17 + q[1] + 0.6, q[2] + g, q[3] + g * 0.5, 1.0, [BOUILLON[0]], {"toon": 0, "glad": true, "lijn": false, "van": 10, "tot": 170})
	return van_beeld(t.klaar(false), -25, -17)

## Een spat soep, op de eerste k van het bordje van Koe.
static func spat() -> Art.Plaat:
	return Teken.vel([".oO..", "oOOo.", "OOOOo", ".oOo.", "..o.o"], {"o": BOUILLON[2], "O": BOUILLON[1]})

# ------------------------------------------------------------------------------------------ de grote afdruk

## Een kuil in de sneeuw met een wand aan de achterkant en een randje aan de voorkant. vormen: [midden x, y, straal x, y].
static func _kuil(b: int, h: int, vormen: Array, diep: int) -> Image:
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var in_ := func(x: float, y: float, ruim := 0.0) -> bool:
		for q: Array in vormen:
			var w := (Ruis.wolk(x + 30, y * 1.6 + 30, 8.0, 5) - 0.5) * 0.10
			if Vector2((x - q[0]) / (q[2] + ruim), (y - q[1]) / (q[3] + ruim * 0.6)).length() < 1.0 + w: return true
		return false
	for y in h: for x in b:
		var px := x + 0.5
		var py := y + 0.5
		if in_.call(px, py):
			var wand := false
			for s in range(1, diep + 1): if not in_.call(px - s * 0.25, py - s): wand = true; break
			var rand: bool = not in_.call(px - 0.25, py - 1.4)
			img.set_pixel(x, y, Color("#8FA3CE") if rand else Color("#A4B6DA") if wand else (Color("#C6D3EA") if Ruis.vlek(px, py * 1.8, 7.0, 4) > 0.45 else Color("#BBCAE5")))
		elif in_.call(px, py - 2.0, 1.4) or in_.call(px - 1.5, py - 1.0, 1.2): img.set_pixel(x, y, Color("#FFFFFF"))
		elif in_.call(px, py, 2.6) and not in_.call(px, py + 3.0, 1.0): img.set_pixel(x, y, Color("#D9E2F2"))
	return img

## De afdruk van dichtbij, zo groot als een bad: er past een poes languit in, en een vos. Met de bril op heeft hij vier tenen; zonder is het gewoon een kuil. (0, 0) = het midden van de hak.
static func afdruk(tenen: bool) -> Art.Plaat:
	var vormen: Array = [[62, 52, 44, 21]]
	if tenen: vormen += [[17, 23, 13, 9.5], [45, 13, 14, 10.0], [78, 12, 14, 10.0], [106, 21, 13, 9.5]]
	return van_beeld(_kuil(124, 78, vormen, 6), -62, -52)

## De rij kuilen over het plein zoals je ze zonder bril ziet: geen tenen. Zelfde nulpunt als het ding `poten` op het dorpsplein; kijkt het kind door de bril, dan komt dat ervoor in de plaats.
static func kuilen() -> Art.Plaat:
	var vormen: Array = []
	for q: Array in [[38, 12, 0.72], [66, 30, 0.80], [44, 56, 0.90], [80, 80, 1.0], [50, 108, 1.1], [92, 136, 1.2]]: vormen.append([q[0], q[1], 11.6 * q[2], 6.6 * q[2]])
	return van_beeld(_kuil(150, 160, vormen, 2), 0, 0)

## Een heel kleine, van Punt: hij past er precies in.
static func afdruk_punt() -> Art.Plaat: return van_beeld(_kuil(22, 15, [[11, 9.0, 6.0, 3.6], [4.4, 5.6, 1.9, 1.6], [9.0, 3.6, 1.9, 1.6], [13.6, 3.6, 1.9, 1.6], [17.8, 5.4, 1.9, 1.6]], 2), -11, -9)

# ------------------------------------------------------------------------------------------ klokken en vlokken

## Een wekkertje, groot genoeg om op te tikken: k 0 en 1 tikt hij, 2 rinkelt hij. half = hij steekt half in de sneeuw.
static func wekker(k: int, kleur := Color("#C9656A"), half := true) -> Art.Plaat:
	var t := Penseel.new(30, 34)
	var rij := [kleur.lightened(0.24), kleur, kleur.darkened(0.18), kleur.darkened(0.32)]
	var goud := [Color("#FBDD8C"), Color("#F2C04E"), Color("#CF933C")]
	var s: float = [-1.0, 1.0, 0.0][k]
	t.st([[9, 27], [7, 31]], 2.4, rij, {"toon": 2})
	t.st([[21, 27], [23, 31]], 2.4, rij, {"toon": 2})
	t.st([[15, 8], [15 + s, 4]], 1.8, goud, {"toon": 2})
	t.ov(9, 9 - (1 if k == 2 else 0), 4.6, 3.8, goud, {"bol": true, "toon": 1, "hoek": -34})
	t.ov(21, 9 + (1 if k == 2 else 0), 4.6, 3.8, goud, {"bol": true, "toon": 1, "hoek": 34})
	t.ov(15, 20, 10.5, 10.2, rij, {"bol": true, "toon": 1})
	t.ov(15, 20, 7.8, 7.6, [Color("#FFFDF6"), Color("#F1EAF0")], {"toon": 0, "glad": true})
	for q: Array in [[15, 13.6], [21.2, 20], [15, 26.2], [8.8, 20]]: t.stip([[int(q[0]), int(q[1])]], Color("#B9AEC2"))
	t.st([[15, 20], [15, 15.4]], 1.6, [INKT], {"toon": 0, "glad": true, "lijn": false})
	t.st([[15, 20], [18.4 + s, 21.5]], 1.6, [INKT], {"toon": 0, "glad": true, "lijn": false})
	var l: Array = [[van_beeld(t.klaar(), -15, -31), 0, 0]]
	if half: l = [[tot(van_beeld(t.klaar(), -15, -27), 0), 0, 0], [_hoopje(36, 9, 5), 0, 2]]
	if k == 2: for q: Array in [[-17, -30], [17, -30], [-19, -22], [19, -22]]: l.append([Teken.vel(["g"], {"g": goud[1]}), q[0], q[1]])
	return stapel(l)

## Een wekkertje van elf pixels, zoals ze op het plein vallen: voor op de bril van Das en op de stekels van Punt.
static func wekkertje(k: int) -> Art.Plaat:
	var kl := {"y": Color("#F5C95C"), "Y": Color("#D99B3C"), "n": Color("#5E8FC4"), "w": Color("#FFFDF6"), "k": INKT}
	var p := Teken.vel(["..yy...yy..", ".yYYn.nYYy.", ".nnnnnnnnn.", "..nwwwwwn..", ".nwwwkwwwn.", ".nwwwkwwwn.", ".nwwwkkkwn.", ".nwwwwwwwn.", "..nwwwwwn..", "...nnnnn...", "..nn...nn.."] if k == 0 else
		["...yy...yy.", "..yYYn.nYYy", "..nnnnnnnnn", "..nwwwwwn..", ".nwwwkwwwn.", ".nwwwkwwwn.", ".nwwwkkkwn.", ".nwwwwwwwn.", "..nwwwwwn..", "...nnnnn...", ".nn...nn..."], kl)
	return van_beeld(p.img, -5, -11)

## Een hoopje sneeuw van b breed en h hoog; (0, 0) = midden op de grond.
static func _hoopje(b: int, h: int, zaad := 3) -> Art.Plaat:
	var img := Image.create_empty(b + 4, h + 4, false, Image.FORMAT_RGBA8)
	for y in h + 2: for x in b:
		var u := (x + 0.5) / b * 2.0 - 1.0
		var top := (1.0 - pow(absf(u), 2.4)) * h * (0.74 + 0.34 * Ruis.wolk(x + zaad * 9, 2.0, 7.0, zaad))
		var v := h + 1 - y
		if v > top or (y > h - 1 and absf(u) > 0.86): continue
		img.set_pixel(x + 2, y + 2, S[0] if v > top - 2.2 else (S[1] if u > -0.1 and v > top * 0.45 else S[2] if v > top * 0.25 else S[3]))
	return van_beeld(_omlijn(img, Color("#A9B4CF")), -b / 2 - 2, -h - 1)

## Een rond brok sneeuw dat door de lucht valt.
static func _brok(r: int) -> Art.Plaat:
	var t := Penseel.new(r * 2 + 4, r * 2 + 4)
	t.ov(r + 2, r + 2, r, r * 0.84, [S[0], S[1], S[2], S[3]], {"bol": true, "toon": 1})
	return van_beeld(t.klaar(), -r - 2, -r - 2)

static func vlok(maat: int) -> Art.Plaat:
	var wit := {"w": Color("#FFFFFF"), "l": Color("#DCE8F7"), "b": Color("#9FB6DC")}
	if maat == 0: return van_beeld(Teken.vel(["..b.b..", ".bwbwb.", "bwlwlwb", ".bwwwb.", "bwlwlwb", ".bwbwb.", "..b.b.."], wit).img, -3, -3)
	var rijen := [".....bwb.....", "..b..bwb..b..", ".bwb.bwb.bwb.", "..bwbwwwbwb..", "...bwlwlwb...", "bbbbwwwwwbbbb", "wwwwlwbwlwwww", "bbbbwwwwwbbbb", "...bwlwlwb...", "..bwbwwwbwb..", ".bwb.bwb.bwb.", "..b..bwb..b..", ".....bwb....."]
	return van_beeld(Teken.vel(rijen, wit).img, -6, -6)

## Een plukje sneeuw op iets: op het glas van een bril, op een neus, op een pet.
static func plukje(b: int, h: int) -> Art.Plaat: return schuif(_hoopje(b, h, 6), 0, 1)

# ------------------------------------------------------------------------------------------ de toren

## De sneeuw die de staart verbergt: 0 alles wit, 1 en 2 hij glijdt, 3 een hoop aan de voet. Zelfde nulpunt als het ding `staart` op het dorpsplein (pixel 146,102).
static func torensneeuw(k: int) -> Art.Plaat:
	var b := 76
	var h := 112
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var af: float = [0.0, 24.0, 54.0, 0.0][k]                 # zoveel is er boven al af
	if k < 3:
		for y in h: for x in b:
			var px := x + 0.5
			var py := y + 0.5
			# een dikke lap tegen de rechter muur: van het raam tot op de grond, onderaan breder; de muur loopt schuin omhoog naar links
			var boven := 12.0 + af + absf(px - 38.0) * 0.16 + (Ruis.wolk(px + k * 17, 3.0, 9.0, 4) - 0.5) * (9.0 if k == 0 else 16.0)
			var onder := 92.0 - (px - 38.0) * -0.10 + (Ruis.wolk(px, 9.0, 8.0, 6) - 0.5) * 8.0
			var half := 20.0 + maxf(0.0, py - 40.0) * 0.17 + (Ruis.wolk(3.0, py, 9.0, 8) - 0.5) * 7.0
			if py < boven or py > onder or absf(px - 38.0) > half: continue
			var d := Ruis.wolk(px * 1.1, py * 2.0, 12.0, 15)
			var rand := minf(half - absf(px - 38.0), minf(py - boven, onder - py))
			var c: Color = S[0] if d > 0.46 else S[1]
			if d < 0.30 or px < 38.0 - half + 5.0: c = S[2]
			if onder - py < 5.0: c = S[3] if onder - py < 2.5 else S[2]
			if rand < 1.2 and px > 38: c = S[0]
			img.set_pixel(x, y, c)
		img = _omlijn(img, Color("#A9B4CF"))
	var l: Array = []
	if k < 3: l.append([van_beeld(img, -38, -14), 0, 0])
	if k == 0: return stapel(l)
	l.append([_hoopje([0, 56, 66, 74][k], [0, 11, 15, 18][k], 8), 0, 84])
	if k in [1, 2]: for q: Array in [[-27, 30, 5], [28, 42, 7], [-30, 58, 6], [30, 66, 4], [-12, 12, 4], [14, 18, 6]]: l.append([_brok(q[2]), q[0], q[1] + k * 9])
	return stapel(l)

## In het donkere raam boven in de toren: twee ogen, half achter haar. 0 open, 1 dichtgeknepen. (0, 0) = het midden van het raam (pixel 141,110). Het raam loopt schuin, dus het rechteroog zit een beetje hoger.
static func raamogen(k: int) -> Art.Plaat:
	var haar := {"h": Color("#7F93BD"), "H": Color("#9DB0D4"), "d": Color("#5E6F9B"), "w": Color("#FFFFFF"), "z": Color("#2F2738"), "l": Color("#F4F7FF")}
	var open_ := ["........hHh", "...hHh.hHdh", ".hHhdhHhdhH", "hHdhhHdhhdh", "dhhdhhdlzzl", "hdhlzzdhzwz", ".hdzwzh.zzz", ".h.zzz..lzl", "....zl....."]
	var dicht := ["........hHh", "...hHh.hHdh", ".hHhdhHhdhH", "hHdhhHdhhdh", "dhhdhhdhhdh", "hdhhdhdhl.l", ".hdh.hh..l.", ".h.l.l.....", "....l......"]
	return van_beeld(Teken.vel(open_ if k == 0 else dicht, haar).img, -5, -5)

## Hetzelfde in het linkerraam van de toren, waar overdag een blauw luik voor zit: het luik staat open, en er kijkt iemand. 0 open ogen, 1 dicht. (0, 0) = het midden van dat raam (pixel 100,110).
## De vorm van het raam komt uit het beeld van het dorpsplein zelf: alle blauwe pixels daar.
static func luikogen(k: int) -> Art.Plaat:
	var bron := Image.load_from_file(map_() + "plekken/dorpsplein/achter.png")
	var img := Image.create_empty(30, 40, false, Image.FORMAT_RGBA8)
	var x0 := 85
	var y0 := 90
	var in_ := func(x: int, y: int) -> bool:
		var c := bron.get_pixel(x + x0, y + y0)
		return c.b > c.r + 0.16 and x > 4 and x < 27 and y > 3 and y < 38
	for y in 40: for x in 30:
		if not in_.call(x, y): continue
		var rand: bool = not in_.call(x - 1, y) or not in_.call(x, y - 1)
		img.set_pixel(x, y, Color("#3F3550") if rand else Color("#56496A"))
	# haar dat ervoor hangt, met de helling van de muur mee (elke twee pixels een omlaag)
	var ogen := [[10, 21], [17, 24]]
	for q: Array in ogen:
		if k == 0:
			for d: Array in [[-2, -1], [-2, 0], [-2, 1], [-1, -2], [-1, -1], [-1, 0], [-1, 1], [-1, 2], [0, -2], [0, -1], [0, 0], [0, 1], [0, 2], [1, -2], [1, -1], [1, 0], [1, 1], [1, 2], [2, -1], [2, 0], [2, 1]]: img.set_pixel(q[0] + d[0], q[1] + d[1], Color("#F4F7FF"))
			for d: Array in [[0, -1], [0, 0], [0, 1], [1, -1], [1, 0], [1, 1]]: img.set_pixel(q[0] + d[0], q[1] + d[1], Color("#2F2738"))
			img.set_pixel(q[0] + 1, q[1] - 1, Color.WHITE)
		else: for d: Array in [[-2, -1], [-1, 0], [0, 1], [1, 0], [2, -1]]: img.set_pixel(q[0] + d[0], q[1] + d[1], Color("#E9EFFA"))
	for x in range(4, 27):
		var lang := 7 + int(Ruis.punt(x, 3, 5) * 8.0) + (3 if k == 1 else 0)
		for y in 40:
			if not in_.call(x, y): continue
			var boven := 0
			while boven < 40 and not in_.call(x, boven): boven += 1
			if y - boven < lang: img.set_pixel(x, y, [Color("#7F93BD"), Color("#9DB0D4"), Color("#62749F")][int(Ruis.punt(x, 9, 5) * 2.99)])
	return van_beeld(img, x0 - 100, y0 - 110)

## De lap sneeuw die van de kap van de lantaarn glijdt: 0 hij hangt, 1 hij valt, 2 in stukken. (0, 0) = de kap van de lantaarn (pixel 246,142); `plukje_pet` ligt daarna op de pet van Das.
static func kapsneeuw(k: int) -> Art.Plaat:
	if k == 0: return schuif(_hoopje(30, 8, 4), 0, 0)
	if k == 1: return stapel([[_hoopje(26, 9, 4), -6, 22], [_hoopje(6, 4, 2), 8, 10], [_hoopje(5, 3, 1), -16, 8]])
	return stapel([[_hoopje(14, 7, 4), -12, 44], [_hoopje(12, 6, 2), 6, 46], [_hoopje(6, 4, 1), -2, 34], [_hoopje(5, 3, 3), 12, 30]])

## Punt onder een hoop sneeuw: alleen zijn neus steekt eruit. 1 = hij snuift.
static func hoop_punt(k: int) -> Art.Plaat:
	var n := Teken.vel(["..bbb..", ".bNNNb.", "bNNnnNb", "bNNNnNb", "bNNNNNb", ".bNNNb.", "..bbb.."] , {"N": Color("#4A3B3F"), "n": Color("#9A868A"), "b": Color("#E8CDB9")})
	var l: Array = [[_hoopje(54, 27, 9), 0, 4], [n, 7, -10 - k]]
	if k == 1: for q: Array in [[17, -10], [20, -12], [21, -7]]: l.append([Teken.vel(["ww", "ww"] if q[0] == 20 else ["w"], {"w": Color("#FFFFFF")}), q[0], q[1]])
	return stapel(l)

# ------------------------------------------------------------------------------------------ de bril

const MONTUUR := [Color("#EE8077"), Color("#D9534A"), Color("#A83A3C")]
static func _glas(t: Penseel, x: float, y: float, r: float, rand: float) -> void:
	t.ring(x, y, r, r, rand, MONTUUR, {"toon": 1})
	for i in 3: t.stip([[int(x + r * 0.30) + i, int(y - r * 0.55) + i]], Color("#F7FCFF"))

## De bril van Das. "los": in een poot, of op de grond; "kat": op de neus van Kat, over haar heen op haar voetpunt (houding rust, kijkt rechtsonder; anders gespiegeld).
static func bril(hoe: String) -> Art.Plaat:
	if hoe == "los":
		var t := Penseel.new(46, 24)
		t.st([[6, 9], [2, 7]], 2.0, MONTUUR, {"toon": 2})
		t.st([[38, 9], [43, 7]], 2.0, MONTUUR, {"toon": 2})
		t.st([[18, 10], [26, 10]], 2.2, MONTUUR, {"toon": 1})
		for x: float in [12.5, 31.5]:
			t.ov(x, 12, 7.0, 7.0, [Color("#DCEFF6")], {"toon": 0, "glad": true, "lijn": false})
			_glas(t, x, 12, 8.4, 2.0)
		return van_beeld(t.klaar(), -22, -12)
	var t := Penseel.new(40, 24)
	t.st([[3, 9], [7, 12]], 1.6, MONTUUR, {"toon": 2})
	_glas(t, 23.2, 11.2, 5.8, 1.6)
	_glas(t, 12, 13, 6.7, 1.7)
	return van_beeld(t.klaar(), -2, -30)

## Wat je ziet als je erdoor kijkt: twee ronde glazen over het hele beeld (270 x 360); eromheen is het donker. Een eigen vel, want hij is groot: los_bril.
static func brilkijk() -> Art.Plaat:
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	var donker := Color(0.20, 0.16, 0.24, 0.72)
	for y in 360: for x in 270:
		var af := 999.0
		for m: Vector2 in [Vector2(67, 182), Vector2(203, 182)]: af = minf(af, Vector2(x + 0.5, y + 0.5).distance_to(m))
		var c := donker
		if af < 58.0: c = Color(0, 0, 0, 0)
		elif af < 68.0: c = MONTUUR[0] if af < 60.0 and y < 182 else (MONTUUR[2] if af > 66.0 or (af < 60.0 and y >= 182) else MONTUUR[1])
		elif af < 69.2: c = Color("#6E2A30")
		if x > 118 and x < 152 and absf(y - 172.0 + cos((x - 135) * 0.09) * 5.0) < 5.0 and af >= 66.0: c = MONTUUR[1]
		if (x < 4 or x > 265) and absf(y - 176.0) < 5.0: c = MONTUUR[2]
		for m: Vector2 in [Vector2(67, 182), Vector2(203, 182)]:
			var q := Vector2(x, y) - m
			if q.length() < 55.0 and (absf(q.x - q.y - 46.0) < 5.0 or absf(q.x - q.y - 60.0) < 1.6) and q.y < 4.0: c = Color(1, 1, 1, 0.34)
		img.set_pixel(x, y, c)
	return van_beeld(img, 0, 0)

# ------------------------------------------------------------------------------------------ de staart tilt Kat op

## De staart uit de toren, met een lus eronder waar Kat in zit. "achter" gaat achter Kat langs, "voor" ervoor, met de strik. 2 beeldjes. (0, 0) = het voetpunt van Kat (houding zit); erboven loopt de staart 96 pixels omhoog.
static func staartlus(deel: String, k: int) -> Art.Plaat:
	var v := V.Vat.new()
	var z := 0.8 if k == 1 else 0.0
	var haar := func(q: Vector3, _n: Vector3) -> Variant:
		var n := Ruis.punt(floori((q.x - q.z) * 1.1 + 40), floori(q.y * 0.34 + 40), 5)
		return ["wit", 4] if n > 0.90 else (1 if n < 0.28 else (-1 if n > 0.66 else 0))
	var w := func(x: float, y: float, d: float) -> Vector3: return V.RECHTS * x + Vector3(0, y, 0) + V.VOOR * d
	if deel == "achter":
		v.draad([w.call(-1.0, 48, -6), w.call(-2.0 + z, 38, -6), w.call(-7.0 + z, 28, -6), w.call(-11.0, 17, -4), w.call(-11.5, 8, -2), w.call(-8.0, 1.6, 0)], 2.9, "vacht", "staart", {"kl": haar})
		v.draad([w.call(8.0, 1.6, 0), w.call(11.0, 6, -3), w.call(9.0, 12, -6), w.call(3.0, 15, -7)], 2.5, "vacht", "staart", {"kl": haar})
		return v.klaar()
	v.draad([w.call(-10.6, 5, 0), w.call(-7.0, 0.8, 4), w.call(0, -0.8, 6), w.call(7.0, 0.8, 4), w.call(10.6, 5, 0)], 2.8, "vacht", "staart", {"kl": haar})
	var geel := "pengoud"
	for s: float in [-1.0, 1.0]:
		v.bol(w.call(-7.5 + s * 3.4, 3.4, 7.0), Vector3(2.7, 1.9, 1.4), geel, "lus%d" % s, {"as": Basis(V.RECHTS, Vector3.UP, V.VOOR) * Basis(Vector3.BACK, s * 0.35)})
		v.staf(w.call(-7.5, 2.6, 7.4), w.call(-7.5 + s * 2.4, -2.0, 7.6), 0.8, 1.1, geel, "slip%d" % s)
	v.bol(w.call(-7.5, 3.0, 8.2), Vector3(1.3, 1.3, 1.3), geel, "knoop")
	return v.klaar()

static func dingen() -> Dictionary:
	var d := {}
	for n in 4: d["kaart#%d" % n] = kaart.bind(n)
	d["kaart_rug"] = kaart_rug
	for n in 3: d["soep_laag#%d" % n] = soepbak.bind(1, n)
	d["geul"] = soepbak.bind(0)
	for n in 3: d["enkels#%d" % n] = enkels.bind(n)
	d["spat"] = spat
	d["kuilen"] = kuilen
	d["kuil"] = afdruk.bind(false)
	d["afdruk"] = afdruk.bind(true)
	d["afdruk_punt"] = afdruk_punt
	for n in 3: d["wekker#%d" % n] = wekker.bind(n)
	for n in 3: d["wekker_blauw#%d" % n] = wekker.bind(n, Color("#5E8FC4"))
	for n in 3: d["wekker_groen#%d" % n] = wekker.bind(n, Color("#5FA58C"))
	for n in 2: d["wekkertje#%d" % n] = wekkertje.bind(n)
	d["vlok"] = vlok.bind(1)
	d["vlok_klein"] = vlok.bind(0)
	d["plukje_glas"] = plukje.bind(7, 4)
	d["plukje_pet"] = plukje.bind(24, 9)
	for n in 4: d["torensneeuw#%d" % n] = torensneeuw.bind(n)
	for n in 2: d["raamogen#%d" % n] = raamogen.bind(n)
	for n in 2: d["luikogen#%d" % n] = luikogen.bind(n)
	for n in 3: d["kapsneeuw#%d" % n] = kapsneeuw.bind(n)
	for n in 2: d["hoop_punt#%d" % n] = hoop_punt.bind(n)
	for h in ["los", "kat"]: d["bril_" + h] = bril.bind(h)
	for n in 2: for h in ["achter", "voor"]: d["staartlus_%s#%d" % [h, n]] = staartlus.bind(h, n)
	return d
