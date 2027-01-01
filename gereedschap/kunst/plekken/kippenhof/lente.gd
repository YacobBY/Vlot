# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Gedeeld gereedschap van de vier lenteplekken van Los (kippenhof, lentewei, molenberg, spoorlijn): punten in pixels, schaduw in de plaat zelf,
## de lucht boven het beeld, bloesem, en de molen in de verte.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")

const OOG := Color("#4A3F47")
const SCHADUW := Color(0.15, 0.09, 0.36, 0.25)
const WIT: Array = Palet.WITHOUT
const HOUT: Array = Palet.HOUT
## Stempels voor strooi(): losse bloesemblaadjes op de grond.
const BLAADJES := ["blaadje_roze", "blaadje_wit"]

## De voxel bij een pixel op de grond.
static func v(px: float, py: float, o: Vector2i) -> Array:
	var s := py - o.y
	var d := (px - o.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]

static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

## De slagschaduw van voxels op de grond (y = 0), net zo gericht als die in plekbouw.gd. Uit plekken/weg van Los.
static func schaduw(vox: Array, y0 := 0.0) -> Art.Plaat:
	var cel := {}
	for q in vox: cel[Vector2i(roundi(q["x"] - 0.14 * (q["y"] + y0 + 1.0)), roundi(q["z"] + 0.36 * (q["y"] + y0 + 1.0)))] = true
	var r := Rect2i(Vector2i.ZERO, Vector2i.ONE)
	for c: Vector2i in cel: r = r.expand(Vector2i((c.x - c.y) * 2 - 3, c.x + c.y - 1)).expand(Vector2i((c.x - c.y) * 2 + 3, c.x + c.y + 3))
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for c: Vector2i in cel:
		var p := Vector2i((c.x - c.y) * 2, c.x + c.y) - r.position
		img.fill_rect(Rect2i(p.x - 1, p.y, 2, 1), SCHADUW)
		img.fill_rect(Rect2i(p.x - 2, p.y + 1, 4, 1), SCHADUW)
	return Art.Plaat.new(img, r.position.x, r.position.y)

## Platen op elkaar, van onder naar boven; elk is [Plaat, dx, dy].
static func stapel(l: Array) -> Art.Plaat:
	var r := Rect2i(l[0][0].dx + l[0][1], l[0][0].dy + l[0][2], 1, 1)
	for q in l: r = r.merge(Rect2i(q[0].dx + q[1], q[0].dy + q[2], q[0].img.get_width(), q[0].img.get_height()))
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for q in l: img.blend_rect(q[0].img, Rect2i(Vector2i.ZERO, q[0].img.get_size()), Vector2i(q[0].dx + q[1], q[0].dy + q[2]) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

## Voxels met hun schaduw in de plaat.
static func met_schaduw(vox: Array) -> Art.Plaat: return stapel([[schaduw(vox), 0, 0], [Art.bak(vox), 0, 0]])

static func leeg(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

static func stip(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

## De lucht boven het beeld, op een plek met de lucht "dag" (en 's avonds "avond"). Aanroepen vanuit bouw_boven().
static func boven(p, wolken := []) -> void:
	p.maat(270, p.BOVEN)
	p.lucht([Color("#74B4E6"), Color("#80BDEA"), Palet.LUCHT["dag"][0]], p.BOVEN, {"avond": [Color("#464B8D"), Color("#525798"), Palet.LUCHT["avond"][0]]})
	for w in wolken: p.wolk(w[0], p.BOVEN - w[1], w[2], w[3])

## Damp: dunne sliertjes die omhoog kringelen en boven oplossen. `k` = 0 tot n - 1 van n beeldjes. `sliert`: [x, hoogte, fase].
static func damp(k: int, n: int, slierten: Array, kleur := Color("#FFFFFF"), rand := Color("#D9DCE8")) -> Art.Plaat:
	var b := 0
	var h := 0
	for s in slierten:
		b = maxi(b, absi(s[0]) + 9)
		h = maxi(h, s[1] + 2)
	var img := leeg(b * 2 + 1, h)
	for s in slierten:
		for y in int(s[1]):
			var t: float = float(y) / float(s[1])
			var gang: float = y * 0.33 - float(k) / n * TAU + s[2]
			var x: float = b + s[0] + sin(gang) * (1.0 + 2.6 * t)
			var dik := 2.4 * sin(PI * clampf(t * 0.9 + 0.1, 0.0, 1.0)) + 0.4
			# naar boven toe vallen er gaatjes in
			if t > 0.62 and fposmod(y - k * 9.0 / n, 9.0) < (t - 0.62) * 16.0: continue
			for xx in range(floori(x - dik), ceili(x + dik)):
				var q := img.get_height() - 1 - y
				var op := 0.88 if t < 0.6 else 0.62
				stip(img, xx, q, Color(rand if xx < x - dik * 0.35 else kleur, op))
	return Art.Plaat.new(img, -b, -img.get_height() + 1)

## Een pootafdrukje van een heel klein vosje, 5 x 5: vier teentjes en een kussentje.
const POOT := [["a.a..", "a.a.a", "...a.", ".aaa.", ".aa.."], ["..a.a", "a.a.a", ".a...", ".aaa.", "..aa."]]

## De molen van het dorp, van ver. 0 tot 5: de wieken draaien een kwart rond. Die van plekken/weg (Los).
static func molen(p := {}) -> Art.Plaat:
	var t := Penseel.new(72, 76)
	t.schuif = Vector2(36, 64)
	var muur := [Color("#FBE6D2"), Color("#F2D3BC"), Color("#E6BEA8"), Color("#D3A496"), Color("#B98A86")]
	t.vh([[-10, 4], [10, 4], [6, -27], [-6, -27]], muur, {"toon": 1})
	t.vh([[-10, 4], [-3, 4], [-3, -27], [-6, -27]], muur, {"toon": 3, "lijn": false, "glad": true})
	t.bk(-12, -10, 12, -7.5, Palet.HOUT, {"toon": 2})
	t.bk(1, -21, 4, -17, Palet.BLAUW, {"toon": 3, "lijn": false})
	t.bk(-1, -4, 4, 4, Palet.MINT, {"toon": 4, "lijn": false})
	t.vh([[-8, -26], [8, -26], [5, -33], [0, -36], [-5, -33]], Palet.DAKPAN, {"toon": 1})
	var naaf := Vector2(0, -29)
	for i in 4:
		var g := deg_to_rad(i * 90.0 + int(p.get("beeld", 0)) * 15.0 + 12.0)
		var d := Vector2(cos(g), sin(g))
		var n := Vector2(-d.y, d.x)
		var h := func(u: float, w: float) -> Array:
			var q := naaf + d * u + n * w
			return [q.x, q.y]
		t.vh([h.call(6, 0), h.call(25, 0), h.call(25, 5.5), h.call(6, 5)], Palet.WITHOUT, {"toon": 0})
		t.st([h.call(0, 0), h.call(26, 0)], 1.6, Palet.HOUT, {"toon": 4, "lijn": false})
		for u in [12, 18]: t.st([h.call(u, 0), h.call(u, 5)], 0.9, Palet.HOUT, {"toon": 2, "lijn": false})
	t.ov(0, -29, 2.0, 2.0, Palet.HOUT, {"toon": 4})
	var img := t.klaar()
	img = img.get_region(Rect2i(0, 0, 72, 67))
	return Art.Plaat.new(img, -36, -64)

## Een boom vol bloesem met takken die je ziet: witroze van boven, dieper roze in de schaduw. maat, zaad, wit (true).
static func bloesem(p := {}) -> Array:
	var vx: Array = []
	var m: float = p.get("maat", 1.0)
	var zaad: int = p.get("zaad", 1)
	var hoog: float = 26.0 * m
	var top := Vector3(1.0 * m, hoog, -1.0 * m)
	for y in int(hoog * 0.62) + 1:
		var t := y / (hoog * 0.62)
		var r := lerpf(2.9, 1.7, minf(1.0, t * 1.4)) * m + (1.3 * m if y < 2 else 0.0)
		for x in range(-5, 6):
			for z in range(-5, 6):
				if Vector2(x - t * m, z + t * m).length() <= r + 0.15: vx.append({"x": x, "y": y, "z": z, "k": HOUT[4 + Ruis.heel(x - z, y / 3, zaad) % 2]})
	var knoop := Vector3(m, hoog * 0.58, -m)
	var ballen := [[0, 9, 0, 9.6, 7.4], [9, 3, -4, 7.4, 5.8], [-7, 3, 7, 7.6, 5.8], [5, 3, 7, 7.0, 5.4], [-8, 4, -5, 7.0, 5.6], [3, 14, -2, 6.6, 5.0], [12, 7, 3, 5.0, 4.0], [-3, 11, 7, 5.6, 4.4]]
	for q in ballen: Vorm.tak(vx, knoop, Vector3(q[0] * m, hoog + (q[1] - 3) * m, q[2] * m), 0.9 * m, HOUT[5])
	var rij: Array = [Color("#FFF7F6"), Color("#FEE6EA"), Color("#FBD3DD"), Color("#F4BBCB"), Color("#E7A1B8")]
	if p.get("wit", false): rij = [Color("#FFFFFB"), Color("#FBF6F2"), Color("#F1EAEC"), Color("#E0D8E2"), Color("#CBC2D2")]
	for q in ballen: Vorm.loof(vx, q[0] * m, hoog + q[1] * m, q[2] * m, q[3] * m, q[4] * m, q[3] * m, rij, {"zaad": zaad + int(q[0]) + int(q[2]) * 3, "ruw": 0.42, "licht": 0.05})
	return vx

## Bloesemblaadjes die voorbij waaien. `sporen`: [[x, y], ...] waar een rij blaadjes begint (pixels, vanaf het voetpunt); elk blaadje gaat per beeldje `stap` verder, en na `n` beeldjes sluit het rond.
static func waait(k: int, n: int, sporen: Array, lang: int, stap: Vector2, zaad := 1) -> Art.Plaat:
	var r := Rect2i(sporen[0][0], sporen[0][1], 1, 1)
	for q in sporen:
		r = r.expand(Vector2i(q[0], q[1])).expand(Vector2i(roundi(q[0] + stap.x * lang), roundi(q[1] + stap.y * lang)))
	r = r.grow(9)
	var img := leeg(r.size.x, r.size.y)
	var kl := [Color("#FFF1F3"), Color("#FBD3DD"), Color("#F0AFC2"), Color("#D98AA6")]
	for j in sporen.size():
		var fase := Ruis.heel(j, 3, zaad) % n
		for s in range(0, lang):
			if posmod(s + fase, n) != k: continue
			var x := roundi(sporen[j][0] + stap.x * s + sin(s * 0.9 + j) * 1.5) - r.position.x
			var y := roundi(sporen[j][1] + stap.y * s + sin(s * 0.62 + j * 1.7) * 5.0) - r.position.y
			var vorm: Array = [["ab..", "bbc.", ".ccd"], [".ab", "abc", "bc.", "d.."], [".aa.", "abbc", ".cd."], ["a..", "bb.", "bcc", ".cd"]][posmod(s + j, 4)]
			for yy in vorm.size(): for xx in vorm[yy].length(): if vorm[yy][xx] != ".": stip(img, x + xx, y + yy, kl["abcd".find(vorm[yy][xx])])
	return Art.Plaat.new(img, r.position.x, r.position.y)

## Een los bloemblaadje: smal aan de voet, rond aan de top, met een lichte kant en een donker randje.
static func blaadje(img: Image, m: Vector2, draai: float, lang: float, breed: float, rij: Array) -> void:
	var r := ceili(lang) + 1
	for y in range(-r, r + 1):
		for x in range(-r, r + 1):
			var q := (Vector2(roundi(m.x) + x, roundi(m.y) + y) - m).rotated(-draai)
			var u := (q.x + lang) / (2.0 * lang)                 # 0 bij de voet, 1 aan de top
			if u < 0.0 or u > 1.0: continue
			var half := breed * sin(PI * pow(u, 1.35))
			if absf(q.y) > half: continue
			var rand := absf(q.y) > half - 1.0 or u > 0.93
			stip(img, roundi(m.x) + x, roundi(m.y) + y, rij[2] if rand else (rij[0] if q.y < -half * 0.05 else rij[1]))

## Een storm van bloesem over het hele beeld en de lucht erboven (270 x 480), voor het slot van verhaal 3: 0 de eerste blaadjes, 1 tot 3 steeds meer, 4 alles is wit. Voetpunt: het midden van het beeld.
static func storm(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := leeg(270, 480)
	var kl := [[Color("#FFFFFF"), Color("#FFEFF3"), Color("#F0B4C5")], [Color("#FFF1F4"), Color("#FBD6DF"), Color("#E59DB3")], [Color("#FFFFFF"), Color("#FDE4EA"), Color("#F3C3D0")]]
	if k == 4:
		img.fill(Color("#FFFAFB"))
		kl = [[Color("#FFFFFF"), Color("#FFF6F8"), Color("#FCE3E9")], [Color("#FFF8F9"), Color("#FDEBEF"), Color("#F8D5DE")], [Color("#FFFFFF"), Color("#FFF2F5"), Color("#FBDDE5")]]
	var n: int = [60, 160, 330, 740, 170][k]
	for i in n:
		var ver := Ruis.punt(i, 1, 30 + k)                       # wat dichtbij is, is groot en komt het laatst
		var diepte := float(i) / n
		var lang := lerpf(3.4, [8.0, 11.0, 15.0, 21.0, 16.0][k], diepte * diepte) * (0.8 + 0.4 * ver)
		var m := Vector2(Ruis.punt(i, 2, 30 + k) * 290.0 - 10.0, Ruis.punt(i, 3, 30 + k) * 500.0 - 10.0)
		var draai := -0.35 + (Ruis.punt(i, 4, 30 + k) - 0.5) * 2.2      # ze waaien naar linksonder
		blaadje(img, m, draai, lang, lang * (0.42 + 0.26 * Ruis.punt(i, 5, 30 + k)), kl[i % 3])
	return Art.Plaat.new(img, -135, -300)

## Een bui bloesem uit een boom waar op getikt wordt: 10 beeldjes, van de eerste blaadjes tot de laatste. Voetpunt: het midden van de kruin.
## breed en hoog = de kruin, diep = zo ver dwarrelen ze (pixels). beeld -1 is leeg: zo staat het ding er als er niets valt.
static func bui(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	if k < 0: return Art.Plaat.new(leeg(1, 1), 0, 0)
	var breed: float = p.get("breed", 64.0)
	var hoog: float = p.get("hoog", 40.0)
	var diep: float = p.get("diep", 84.0)
	var b := int(breed / 2.0) + 14
	var img := leeg(b * 2 + 1, int(hoog + diep) + 12)
	var kl := [Color("#FFF1F3"), Color("#FBD3DD"), Color("#F0AFC2"), Color("#D98AA6")]
	var vormen := [["ab..", "bbc.", ".ccd"], [".ab", "abc", "bc.", "d.."], [".aa.", "abbc", ".cd."], ["a..", "bb.", "bcc", ".cd"]]
	for i in int(p.get("n", 58)):
		var t: float = (k - 4.2 * Ruis.punt(i, 1, 6)) / 5.6
		if t < 0.0 or t > 1.0: continue
		var x := (Ruis.punt(i, 2, 6) - 0.5) * breed + sin(t * 7.0 + i) * 5.0 - t * 8.0
		var y := (Ruis.punt(i, 3, 6) * 0.55 - 0.08) * hoog + t * diep * (0.66 + 0.34 * Ruis.punt(i, 4, 6))      # de meeste komen onder uit de kruin
		var vorm: Array = vormen[(i + k) % 4]
		for yy in vorm.size(): for xx in vorm[yy].length(): if vorm[yy][xx] != ".": stip(img, roundi(x) + b + xx - 2, roundi(y + hoog / 2.0) + 4 + yy, kl["abcd".find(vorm[yy][xx])])
	return Art.Plaat.new(img, -b, -int(hoog / 2.0) - 4)

## Een groen heuveltje in de verte, getekend na verte(): (cx, voet) in pixels, `half` breed naar elke kant.
static func heuveltje(p, cx: int, voet: int, half: int, hoog: int, nevel := 0.10) -> void:
	var g: Array = Palet.GRAS
	var mist := Color("#DDEBF2") if not p.avond else Color("#B493BC")
	for x in range(cx - half, cx + half + 1):
		var t := float(x - cx) / half
		var top := hoog * pow(maxf(0.0, cos(t * PI / 2.0)), 1.25)
		for y in roundi(top):
			var diep := top - y
			var w := Ruis.wolk(x, y * 2.2, 13.0, 6)
			var k: Color = g[1] if diep < 1.6 else (g[2] if t > -0.1 + (w - 0.5) * 0.9 else g[3])
			if diep >= 1.6 and w > 0.66: k = g[1]
			p.punt(x, voet - 1 - y, k.lerp(mist, nevel))
			if voet - 1 - y >= 0 and x >= 0 and x < p.b: p._laag[(voet - 1 - y) * p.b + x] = p.VERTE

const STEEL := [Color("#A9D686"), Color("#8ABF74"), Color("#6FA76B"), Color("#578C63"), Color("#45735A")]

## Een bosje lentebloemen tussen lange grassprieten, plat getekend. Voetpunt: middenonder. Groot voor vooraan (vooraan()), klein voor in de wei (zet()).
## Onderaan loopt het rond, zoals een pol op de grond staat. zacht (true): zonder donkere rand, dan hoort het bij het gras.
## breed, hoog (pixels), zaad, bloemen: rij van "tulp" "narcis" "madelief" "klaproos" "druifje", om en om; n = hoeveel; kop = hoe groot een bloem is (1,0).
static func bosje(p := {}) -> Art.Plaat:
	var breed: float = p.get("breed", 44.0)
	var hoog: float = p.get("hoog", 30.0)
	var zaad: int = p.get("zaad", 1)
	var soorten: Array = p.get("bloemen", ["tulp"])
	var n: int = p.get("n", 7)
	var kop: float = p.get("kop", 1.0)
	var zacht: bool = p.get("zacht", false)
	var b := int(breed) + 34
	var h := int(hoog) + 22
	var t := Penseel.new(b, h)
	t.schuif = Vector2(b / 2, h - 2)
	var half := breed / 2.0
	var spriet := func(i: int, rij: int) -> void:
		var x: float = lerpf(-half, half, (i + 0.5) / (breed / 3.4)) + (Ruis.punt(i, rij, zaad) - 0.5) * 4.0
		var rand: float = 1.0 - pow(absf(x) / (half + 2.0), 3.0)
		var l: float = hoog * (0.36 + 0.34 * Ruis.punt(i, rij + 9, zaad)) * (0.45 + 0.55 * rand) * (1.0 if rij == 0 else 0.72)
		var schuin: float = x * 0.22 + (Ruis.punt(i, rij + 5, zaad) - 0.5) * 9.0
		var y0: float = 1.0 - hoog * 0.15 * pow(absf(x) / half, 2.0) - (hoog * 0.10 if rij == 0 else 0.0)
		var d: float = 0.72 if zacht else 1.0
		t.vh([[x - 1.7 * d, y0], [x + schuin * 0.35 - 1.1 * d, y0 - l * 0.55], [x + schuin, y0 - l], [x + schuin * 0.45 + 1.3 * d, y0 - l * 0.5], [x + 1.7 * d, y0]], STEEL, {"toon": ((3 if i % 2 else 2) if rij == 0 else (1 if i % 3 else 2)) - int(zacht), "lijn": not zacht})
	for i in int(breed / 3.4): spriet.call(i, 0)
	var volgorde: Array = range(n)
	volgorde.sort_custom(func(a: int, c: int) -> bool: return Ruis.punt(a, 31, zaad) > Ruis.punt(c, 31, zaad))
	for i: int in volgorde:
		var x := lerpf(-half * 0.86, half * 0.86, (i + 0.5) / n) + (Ruis.punt(i, 21, zaad) - 0.5) * 5.0
		var top := -hoog * (0.62 + 0.38 * Ruis.punt(i, 31, zaad)) * (1.0 - 0.28 * pow(absf(x) / half, 2.0))
		var tx := x + x * 0.16 + (Ruis.punt(i, 23, zaad) - 0.5) * 4.0
		t.st([[x, -hoog * 0.1], [lerpf(x, tx, 0.4), top * 0.5], [tx, top]], maxf(1.3, 1.8 * kop), STEEL, {"toon": 2, "lijn": not zacht})
		bloemkop(t, Vector2(tx, top), soorten[i % soorten.size()], Ruis.heel(i, 25, zaad), kop)
	for i in int(breed / 3.4): if Ruis.punt(i, 41, zaad) < 0.72: spriet.call(i, 1)
	return Art.Plaat.new(t.klaar(not zacht), -b / 2, -h + 2)

static func bloemkop(t: Penseel, m: Vector2, soort: String, toeval: int, s := 1.0) -> void:
	match soort:
		"tulp":
			var rij: Array = [Palet.ROOD, Palet.GEEL, Palet.ROZE, Palet.ROOD, Palet.ROZE, Palet.GEEL, Palet.LILA][toeval % 7]
			var pt := func(l: Array) -> Array: return l.map(func(q): return [m.x + q[0] * s, m.y + q[1] * s])
			t.vh(pt.call([[-4.4, -3], [-4.8, -8], [-3.4, -11], [0, -8], [3.4, -11], [4.8, -8], [4.4, -3], [0, 1.6]]), rij, {"toon": 3})
			t.vh(pt.call([[-2.8, -2], [-2.6, -8], [0, -12], [2.6, -8], [2.8, -2], [0, 1.6]]), rij, {"toon": 2})
			t.st(pt.call([[1, -2], [1, -8]]), 1.0 * s, rij, {"toon": 1, "lijn": false, "glad": true, "op": true})
		"narcis":
			var wit: bool = toeval % 3 == 0
			for i in 6:
				var g := TAU * i / 6.0 + 0.3
				t.ov(m.x + cos(g) * 3.6 * s, m.y + sin(g) * 3.3 * s, 2.9 * s, 1.9 * s, Palet.WITHOUT if wit else Palet.GEEL, {"hoek": rad_to_deg(g), "toon": 1 if sin(g) < 0.2 else 2})
			t.ov(m.x, m.y, 2.5 * s, 2.3 * s, Palet.HERFST, {"toon": 2})
			t.ov(m.x + 0.3 * s, m.y, 1.1 * s, 1.0 * s, Palet.HERFST, {"toon": 3, "lijn": false, "glad": true})
		"madelief":
			for i in 8:
				var g := TAU * i / 8.0 + 0.2
				t.ov(m.x + cos(g) * 3.3 * s, m.y + sin(g) * 3.0 * s, 2.0 * s, 1.3 * s, Palet.WITHOUT, {"hoek": rad_to_deg(g), "toon": 0 if sin(g) < 0.4 else 1, "lijn": i == 0})
			t.ov(m.x, m.y, 1.9 * s, 1.8 * s, Palet.GEEL, {"toon": 2})
		"klaproos":
			for q in [[0, -2.8, 4.2, 3.2, 2], [-3.0, 0.2, 3.3, 3.2, 2], [3.0, 0.2, 3.3, 3.2, 1], [0, 2.0, 3.6, 2.6, 2]]: t.ov(m.x + q[0] * s, m.y + q[1] * s, q[2] * s, q[3] * s, Palet.ROOD, {"toon": q[4]})
			t.ov(m.x, m.y, 1.5 * s, 1.4 * s, [Color("#6B5160"), Color("#5B4A55")], {"toon": 1, "lijn": false, "glad": true})
		"druifje":
			for i in 11:
				var y := -7.0 + i * 0.8
				var w := 2.6 * sin(PI * clampf((i + 2.0) / 13.0, 0.0, 1.0))
				t.ov(m.x + (w if i % 3 == 0 else (-w if i % 3 == 1 else 0.0)) * s, m.y + y * s, 1.6 * s, 1.5 * s, Palet.BLAUW, {"toon": 2 + i % 2, "lijn": false})

## Een vel heeft hoogstens 256 kleuren. Zijn het er meer, dan voegt dit samen wat op elkaar lijkt, steeds naar de dichtstbijzijnde, en blijft bij de zon, de maan en de
## lampen vandaan: anders wordt de zon roze, of brandt er 's nachts een geel dat toevallig op een lamp lijkt. Naar plekken/dashuis/kleur.gd, maar sneller.
## zuinig(beeld) doet de achtergrond, minder(plek) de losse platen (elk vel apart). Ze horen in maak_af() en naar_voren() van de plek.
static func zuinig(img: Image, hoeveel := 250) -> Image:
	img.convert(Image.FORMAT_RGBA8)
	var d := img.get_data().to_int32_array()
	var naar := _kaart([d], hoeveel)
	if naar.is_empty(): return img
	for i in d.size(): d[i] = naar[d[i]]
	return Image.create_from_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, d.to_byte_array())

static func minder(plek, hoeveel := 250) -> void:
	if plek.avond: return
	var vellen := [[], []]
	for n: String in plek.platen: vellen[1 if plek.later.any(func(b: String) -> bool: return n.begins_with(b)) else 0].append(n)
	for namen: Array in vellen:
		namen.sort()
		var data: Array = namen.map(func(n: String) -> PackedInt32Array:
			plek.platen[n].img.convert(Image.FORMAT_RGBA8)
			return plek.platen[n].img.get_data().to_int32_array())
		var naar := _kaart(data, hoeveel)
		if naar.is_empty(): continue
		for j in namen.size():
			var d: PackedInt32Array = data[j]
			for i in d.size(): if (d[i] >> 24 & 255) > 0: d[i] = naar[d[i]]
			var img: Image = plek.platen[namen[j]].img
			img.set_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, d.to_byte_array())

## {kleur: kleur die het wordt}, of leeg als het er niet te veel zijn.
static func _kaart(data: Array, hoeveel: int) -> Dictionary:
	var vrij := {Art.rgb(Color.WHITE): true, Art.rgb(Color("#FFF9E4")): true, Art.rgb(Color("#FFF3CF")): true, Art.rgb(Color("#EFE0C4")): true}
	for k in Palet.GLOEI: for f in [Art._licht(Art.rgb(k), Art.P_TOP), Art._donker(Art.rgb(k), Art.P_RECHTS), Art._donker(Art.rgb(k), Art.P_LINKS), Art.rgb(k)]: vrij[f] = true
	var tel := {}
	for d: PackedInt32Array in data: for c in d: if (c >> 24 & 255) > 0: tel[c] = tel.get(c, 0) + 1
	var kleuren: Array = tel.keys()
	if kleuren.size() <= hoeveel: return {}
	kleuren.sort_custom(func(a, b): return tel[a] > tel[b] if tel[a] != tel[b] else a < b)
	var vast := {}
	for c: int in kleuren: if vrij.has((c & 255) << 16 | (c & 0xFF00) | (c >> 16 & 255)): vast[c] = true
	var grens := 24
	while true:
		var naar := {}
		var over := PackedInt32Array()
		for c: int in kleuren:
			var wie := c
			if not vast.has(c):
				var beste := grens + 1
				var r := c & 255
				var g := c >> 8 & 255
				var b := c >> 16 & 255
				var a := c >> 24 & 255
				for k in over:
					var dg := g - (k >> 8 & 255)
					if 3 * dg * dg >= beste: continue
					var dr := r - (k & 255)
					var db := b - (k >> 16 & 255)
					var da := a - (k >> 24 & 255)
					var af := 2 * dr * dr + 3 * dg * dg + db * db + 4 * da * da
					if af < beste:
						beste = af
						wie = k
				if wie == c: over.append(c)
			naar[c] = wie
		if over.size() + vast.size() <= hoeveel:
			if OS.has_environment("BAK_PRAAT"): print("kleuren samen ", kleuren.size(), " -> ", over.size() + vast.size(), " grens ", grens)
			return naar
		grens = int(grens * 1.4)
	return {}
