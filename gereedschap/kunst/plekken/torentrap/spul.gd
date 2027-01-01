# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat los is in de toren: het touw, de krakende treden, de spin, de baan licht, het stof, en het witte gat in de vorm van een luiaard.
## Alles komt als plaat terug met zijn hoek op de pixel van het beeld (dx, dy zijn beeldpixels; plek.gd trekt er het voetpunt af).
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const Doek := preload("doek.gd")
const Toren := preload("toren.gd")
const M := preload("maten.gd")
const R := preload("rijen.gd")
const Gat := preload("gat.gd")

static func snij(img: Image, omlijnen := false) -> Art.Plaat:
	var r := img.get_used_rect()
	if omlijnen: r = r.grow(1).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)

## Het klokkentouw door het midden, met onderaan een dikke knoop. 0 hangt recht, 1 zwaait naar links, 2 naar rechts.
static func touw(k: int) -> Art.Plaat:
	var d := Doek.new()
	var uit: float = [0.0, -7.0, 7.0][k]
	for y in range(0, 268):
		var t := y / 268.0
		var x := M.TOUW_X + uit * t * t + sin(t * 7.0 + k) * 0.5
		for i in range(-2, 2):
			var p := posmod(y + i * 1, 5)
			d.zet(roundi(x) + i, y, R.TOUW, (4.4 if i == -2 else (1.6 if p in [0, 1] else (-0.6 if p == 3 else 0.4)) + (0.9 if i == -1 else 0.0)))
		d.zet(roundi(x) + 2, y, R.TOUW, 4.6)
	var m := Vector2(M.TOUW_X + uit, 272)
	for y0: int in [140, 268]:
		var c := Vector2(M.TOUW_X + uit * pow(y0 / 268.0, 2.0), y0 + 2)
		var s := 4.6 if y0 == 268 else 3.6
		d.vorm(Rect2i(int(c.x) - 8, int(c.y) - 8, 17, 17), R.TOUW, func(x: int, y: int) -> bool: return Vector2((x + 0.5 - c.x) / s, (y + 0.5 - c.y) / s).length() < 1.0,
			func(x: int, y: int) -> float: return 1.9 if posmod(x + y, 5) == 0 else (0.0 if posmod(x + y, 5) < 3 else 0.9))
	for i in 9:
		for j in range(4, 15 - absi(i - 4) / 2): if (i + j / 5) % 2 == 0 or j < 7: d.zet(roundi(m.x) - 4 + i + (j / 8) * signi(i - 4), roundi(m.y) + j, R.TOUW, 0.4 if i % 2 else 1.8)
	return snij(d.klaar(func(x: int, y: int) -> float: return Toren.licht(x, y) - 1.4 - (0.8 if Toren.baan(x, y) > 0.0 else 0.0)))

static func kraak(nr: int, k: int) -> Art.Plaat:
	var d := Doek.new()
	var q: Array = M.KRAAK[nr]
	Toren.tree(d, q[0], q[1], k, true)
	return snij(d.klaar(func(x: int, y: int) -> float: return Toren.licht(x, y)))

## De baan licht: half doorzichtig, in strepen, over alles heen.
static func straal() -> Art.Plaat:
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	for y in range(100, 346):
		for x in 270:
			var b := Toren.baan(x, y)
			if b < 0.0: continue
			var f := (y - 104.0) / (M.PLAS.y - 104.0)
			var l := lerpf(203.0, M.PLAS.x - 44.0, f)
			var r := lerpf(226.0, M.PLAS.x + 44.0, f)
			var u := (x - l) / (r - l)
			var streep := 0.38 if (u > 0.10 and u < 0.34) or (u > 0.47 and u < 0.90) else 0.22
			if (u < 0.04 or u > 0.96) and (x + y) % 2: continue
			if f > 0.985 and (x + y) % 2: continue
			img.set_pixel(x, y, Color(R.LICHT[1], snappedf(streep * (1.0 - 0.42 * f), 0.02)))
	return snij(img)

## Stofjes die door het licht zweven. 4 beeldjes.
static func stof(k: int) -> Art.Plaat:
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	for i in 54:
		var f := Ruis.punt(i, 1, 3) * 0.96 + 0.02
		var y: float = lerpf(108.0, 326.0, f) - [0.0, 1.0, 2.0, 1.0][(k + i) % 4]
		var x: float = lerpf(lerpf(206.0, M.PLAS.x - 38.0, f), lerpf(223.0, M.PLAS.x + 38.0, f), Ruis.punt(i, 2, 3)) + [0.0, 1.0, 1.0, 0.0][(k + i / 4) % 4]
		if (i + k) % 5 == 4: continue
		img.set_pixel(int(x), int(y), Color(R.LICHT[0], 0.95 if i % 3 else 0.6))
		if i % 7 == 0: img.set_pixel(int(x) + 1, int(y), Color(R.LICHT[0], 0.6))
	return snij(img)

## Een vriendelijke spin aan een draad. 0, 1, 2: steeds wat lager; 3: schrikt (grote ogen).
static func spin(k: int) -> Art.Plaat:
	var t := Penseel.new(34, 90)
	var y: float = [44.0, 47.0, 50.0, 40.0][k]
	var rij := [Color("#A994B8"), Color("#8C779F"), Color("#705D86"), Color("#57486D"), Color("#443856")]
	for s: float in [-1.0, 1.0]:
		for i in 3:
			var a := Vector2(17 + s * 4.0, y + 1.0 + i * 1.4)
			var knie := Vector2(17 + s * (10.0 + i % 2), y - 5.0 + i * 3.4)
			t.st([[a.x, a.y], [knie.x, knie.y], [knie.x + s * 1.6, knie.y + 5.0]], 1.2, [rij[3]], {"toon": 0, "lijn": false})
	t.ov(17, y + 3, 6.6, 6.2, rij, {"bol": true})
	var iy := int(y)
	for ox: int in [12, 18]:                                   # twee grote ogen, los van elkaar
		t.zet(ox, iy - (1 if k != 3 else 2), [".ww.", "wwww", "wwww", ".ww."] if k != 3 else [".ww.", "wwww", "wwww", "wwww", ".ww."], {"w": Color("#FFFDF6")})
		t.stip([[ox + 1, iy + 1], [ox + 2, iy + 1], [ox + 1, iy], [ox + 2, iy]] if k != 3 else [[ox + 1, iy], [ox + 2, iy]], Color("#3B3048"))
	t.stip([[15, iy + 5], [16, iy + 6], [17, iy + 6], [18, iy + 5]] if k != 3 else [[16, iy + 5], [17, iy + 5], [16, iy + 6], [17, iy + 6]], Color("#F7D9E0"))
	var img := t.klaar()
	for j in int(y) - 3: img.set_pixel(17, j, Color(Color("#F3EBF6"), 0.75))
	return Art.Plaat.new(img, 42, 158)

# ------------------------------------------------------------------ het witte gat

## Het gat: vlak wit, met een gescheurde rand van papier eromheen.
static func gat() -> Art.Plaat:
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	var o: Vector2i = M.LUIAARD + Gat.HOEK
	var binnen := func(x: int, y: int) -> bool: return y >= 0 and y < Gat.VORM.size() and x >= 0 and x < Gat.VORM[0].length() and Gat.VORM[y][x] == "#"
	for y in range(-6, Gat.VORM.size() + 6):
		for x in range(-6, Gat.VORM[0].length() + 6):
			if binnen.call(x, y):
				img.set_pixel(o.x + x, o.y + y, Color("#FFFFFF"))
				continue
			var af := 99.0
			for dy in range(-5, 6): for dx in range(-5, 6): if binnen.call(x + dx, y + dy): af = minf(af, Vector2(dx, dy).length())
			var scheur := 2.7 + (Ruis.vlek(x + 40.0, y + 40.0, 5.0, 3) - 0.5) * 3.2 + (Ruis.punt(x, y, 8) - 0.5) * 1.3
			if af < scheur: img.set_pixel(o.x + x, o.y + y, Color("#F1E5D2") if af < scheur - 1.0 else Color("#DCCAB4"))
	# een dun schaduwrandje: het is een gat in papier
	var bron: Image = img.duplicate()
	for y in range(1, 358):
		for x in range(1, 268):
			if bron.get_pixel(x, y).a > 0.0: continue
			if bron.get_pixel(x + 1, y).a > 0.0 or bron.get_pixel(x, y - 1).a > 0.0: img.set_pixel(x, y, Color("#6E5866"))
			elif bron.get_pixel(x - 1, y).a > 0.0 or bron.get_pixel(x, y + 1).a > 0.0: img.set_pixel(x, y, Color("#AE9489"))
	return snij(img)

## Sporen in het stof op de treden: steeds dezelfde voet, lang en smal, met drie tenen. Tik. Stil. Tik. Stil.
static func sporen() -> Art.Plaat:
	var d := Doek.new()
	for q: Array in [[1, 0], [1, 4], [1, 6], [1, 8], [0, 10], [0, 8], [0, 6], [0, 2]]:
		var t: Array = M.trede(q[0], q[1])
		var s := -1 if q[0] == 0 else 1                              # hij ging naar beneden: de tenen wijzen naar de lage kant
		var c := Vector2i((t[0] + t[1]) / 2, t[2] + 6)
		for p: Array in [[0, 0], [1, 0], [2, 0], [3, 0], [3, -1], [4, -2], [3, 1], [4, 2], [4, 0], [5, 0], [-1, 0], [-2, 0]]: d.zet(c.x + s * (p[0] - 1), c.y + p[1], R.HOUT, 4.2)
	return snij(d.klaar(func(x: int, y: int) -> float: return Toren.licht(x, y)))

# ------------------------------------------------------------------ rommel in de hoek, vast

static func hoekje() -> Art.Plaat:
	var t := Penseel.new(64, 108)
	t.st([[13, 84], [22, 12]], 2.6, R.HOUT.slice(2, 7), {"toon": 1})                         # een bezem
	t.vh([[7, 74], [19, 75], [21, 88], [3, 87]], [R.TOUW[2], R.TOUW[3], R.TOUW[4], R.TOUW[5]], {"toon": 1})
	for i in 5: t.st([[7 + i * 3, 78], [6 + i * 3.4, 87]], 1.0, [R.TOUW[5]], {"toon": 0, "lijn": false})
	t.bk(8, 73, 19, 76, R.STEEN.slice(3, 7), {"toon": 1})
	t.vh([[14, 86], [32, 86], [29, 103], [17, 103]], R.IJZER.slice(1, 6), {"toon": 2})             # en een emmer
	t.ov(23, 86, 9, 2.8, [R.IJZER[5]], {"toon": 0})
	t.ring(23, 86, 9.4, 11, 1.4, R.IJZER.slice(1, 6), {"van": 190, "tot": 350, "toon": 1})
	t.bk(15, 92, 31, 94, R.IJZER.slice(2, 6), {"toon": 0, "op": true})
	return Art.Plaat.new(t.klaar(), 20, 216)
