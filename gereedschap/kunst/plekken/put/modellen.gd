# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er om de put heen staat en beweegt: de oude boom met zijn tak, de emmer aan het touw, de kikker, de echo, varens en een vogeltje. De put zelf staat in schacht.gd.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Vorm := preload("res://kern/vorm.gd")
const Kwast := preload("res://plekken/stapbeek/kwast.gd")
const Schacht := preload("res://plekken/put/schacht.gd")
const Beestjes := preload("res://kern/gasten_beestjes.gd")
const OOG := Color("#4A3F47")
const BAST := [Color("#D9BFA0"), Color("#BC9A7E"), Color("#9C7A66"), Color("#7E6056"), Color("#63494A"), Color("#4E3A40")]
const TOUW := [Color("#FBEBC6"), Color("#E6CB98"), Color("#C7A574"), Color("#9C7C59")]
const DUIG := [Color("#F3D3A2"), Color("#DEB581"), Color("#C39665"), Color("#A07751"), Color("#7C5B45"), Color("#5F463C")]
const IJZER := [Color("#D9DCEA"), Color("#B3B6CC"), Color("#8A8DA8"), Color("#676A87")]

static func tabel() -> Dictionary:
	return {"put_groot": Schacht.put, "water": Schacht.water, "boom": boom, "emmer_": emmer_, "kikker_": kikker_, "echo": echo, "varen_": varen_, "kroon": kroon, "paddo": paddo, "stofjes": stofjes, "niets": niets,
		"vogel": func(p := {}) -> Art.Plaat: return Beestjes.plaat("vogeltje@mees", ["rust", "kijk", "zingt", "hup"][int(p.get("beeld", 0)) % 4], 0),
		"vlinder": func(p := {}) -> Art.Plaat: return Beestjes.plaat("vlinder@blauw", ["vliegA", "vliegB", "vliegC", "vliegB"][int(p.get("beeld", 0)) % 4], 0)}

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

# ------------------------------------------------------------------ de oude boom

## Een dikke boom aan de linkerkant, met een tak die recht boven de put hangt, en een dak van blad. Voetpunt = het midden van de stam.
static func boom(_p := {}) -> Array:
	var v: Array = []
	for y in 112:
		var mx := 1.6 * sin(y * 0.045)
		var r := 9.4 - y * 0.022 + 6.0 * pow(maxf(0.0, 1.0 - y / 14.0), 2.2)
		var ruim := ceili(r + 3.5)
		for x in range(-ruim, ruim + 1):
			for z in range(-ruim, ruim + 1):
				var q := Vector2(x - mx, z + mx)
				if q.length_squared() < (r - 4.0) * (r - 4.0): continue
				var h := atan2(q.y, q.x)
				var rr := r + 0.8 * sin(h * 6.0 + y * 0.04) + (1.0 * sin(h * 4.0 + 1.0) if y < 12 else 0.0)
				var d := q.length()
				if d > rr or d < rr - 2.4: continue
				var g := Ruis.vlek(h * 9.0 + 40.0, y * 0.13, 1.5, 7)
				var c: Color = BAST[2]
				if g < 0.36: c = BAST[3]
				elif g > 0.70: c = BAST[1]
				if sin(h * 6.0 + y * 0.04) < -0.7: c = BAST[4]
				if y < 22 and Ruis.vlek(x + 30.0, z + y * 0.6, 6.0, 5) > 0.44 + y * 0.022: c = Palet.MOS[3 if Ruis.punt(x, y, 3) > 0.35 else 2]
				v.append({"x": x, "y": y, "z": z, "k": c})
	for q in [[20, 4], [10, 18], [19, -10]]: Vorm.tak(v, Vector3(q[0] * 0.45, 4, q[1] * 0.45), Vector3(q[0], 0, q[1]), 1.9, BAST[3])
	# de tak: dik bij de stam, en dan bijna vlak tot voorbij de put
	var l := [[3, 56, -3, 4.4], [12, 66, -12, 3.8], [24, 72, -24, 3.3], [38, 74, -38, 2.8], [50, 77, -50, 2.1], [58, 82, -58, 1.5]]
	for i in l.size() - 1:
		for s in 9:
			var f := s / 8.0
			var p := Vector3(l[i][0], l[i][1], l[i][2]).lerp(Vector3(l[i + 1][0], l[i + 1][1], l[i + 1][2]), f)
			var r := lerpf(l[i][3], l[i + 1][3], f)
			for x in range(floori(p.x - r), ceili(p.x + r) + 1):
				for y in range(floori(p.y - r), ceili(p.y + r) + 1):
					for z in range(floori(p.z - r), ceili(p.z + r) + 1):
						if Vector3(x, y, z).distance_to(p) > r + 0.2: continue
						var nerf := Ruis.vlek(x - z + 200.0, y * 3.0 + 60.0, 6.0, 6)
						v.append({"x": x, "y": y, "z": z, "k": BAST[1] if nerf > 0.64 else (BAST[2] if nerf > 0.36 else BAST[3])})
	# blad: een dak boven in beeld, en een paar plukken aan de tak
	for q in [[-8, 100, 12, 8], [4, 106, 12, 9], [16, 108, 12, 8], [28, 107, 11, 8], [40, 109, 12, 8], [52, 107, 11, 8], [64, 104, 12, 9], [-2, 88, 8, 6], [60, 88, 8, 6], [66, 94, 9, 7]]:
		Vorm.loof(v, q[0], q[1], -q[0], q[2], q[3], q[2], Palet.LOOF.slice(0, 6), {"zaad": 3 + int(q[0]), "ruw": 0.42})
	return v

## Een pluk blad voor boven het beeld, in dezelfde maat als het dak van de boom.
static func kroon(p := {}) -> Array:
	var v: Array = []
	Vorm.loof(v, 0, 0, 0, 12, 8, 12, Palet.LOOF.slice(0, 6), {"zaad": int(p.get("zaad", 1)), "ruw": 0.42})
	return v

# ------------------------------------------------------------------ de emmer

const HAAK := Vector2(25, -131)                  ## waar het touw om de tak zit, vanaf het midden van de put

static func _touw(t: RefCounted, a: Vector2, b: Vector2, dik: float, donker := 0.0) -> void:
	var n := int(a.distance_to(b))
	for i in n + 1:
		var f := float(i) / n
		var q := a.lerp(b, f)
		var dd := lerpf(dik, dik * 0.55, f) if donker > 0.0 else dik
		for s in ceili(dd):
			var toon := (0 if s == ceili(dd) - 1 else 1) + (1 if (i + s) % 4 == 0 else 0)
			var k: Color = TOUW[clampi(toon, 0, 3)]
			if donker > 0.0: k = k.lerp(Color("#3A4468"), donker * smoothstep(0.50, 1.0, f))
			t._stip(int(q.x) + s, int(q.y), k)

## Een houten emmer aan een touw. 0 omhoog: hij hangt boven de put. 1 omlaag: hij drijft heel diep op het water, heel klein. 2 omhoog, en er zit iemand in.
static func emmer_(p := {}) -> Art.Plaat:
	var omlaag := int(p.get("beeld", 0)) == 1
	var t := Kwast.nieuw(-34, -150, 60, 40)
	for i in 3: t.koker([[HAAK.x - 4 + i * 3.4, HAAK.y - 7], [HAAK.x - 5 + i * 3.4, HAAK.y + 5]], 3.0, TOUW, {"lijn": 0.3})
	# het losse eind hangt links van de tak, met een knoop
	_touw(t, Vector2(HAAK.x - 6, HAAK.y + 4), Vector2(HAAK.x - 9, HAAK.y + 26), 2.0)
	t.bol(HAAK.x - 8, HAAK.y + 27, 2.6, 2.6, TOUW, {"bij": 0.6})
	if omlaag:
		_touw(t, Vector2(HAAK.x, HAAK.y + 4), Vector2(9, 11), 3.0, 0.75)
		t.ring(8, 15, 9, 4.4, 1.0, [Schacht.WATER[0]], {"lijn": false, "glad": true})
		var d := [Color("#8C7A72"), Color("#756767"), Color("#5F5660"), Color("#4B4757"), Color("#3A3A4E")]
		t.vlak([[2.5, 11], [14.5, 11], [13, 17], [4, 17]], d, func(q: Vector2) -> float: return 1.4 - (q.x - 8.0) * 0.12 + (1.0 if fposmod(q.x, 3.0) < 1.0 else 0.0))
		t.schijf(8.5, 11, 6.2, 2.4, d, 1)
		t.schijf(8.5, 11.2, 4.8, 1.5, [Schacht.WATER[3]], 0, {"lijn": 0.0})
		return t.plaat()
	var x := HAAK.x
	_touw(t, Vector2(x, HAAK.y + 4), Vector2(x, -84), 3.0)
	t.ring(x + 1, -66, 14.0, 18.0, 1.8, IJZER, {"van": 180, "tot": 360, "toon": 1})
	t.bol(x + 1, -84, 3.4, 3.2, TOUW, {"bij": 0.6})
	t.schijf(x + 1, -66, 15.6, 5.4, DUIG, 4)
	if int(p.get("beeld", 0)) == 2:
		t.ring(x + 1, -66, 16.0, 5.8, 1.8, DUIG, {"toon": 1, "van": 180, "tot": 360})
		t.bol(x + 1, -68, 11.0, 8.5, KIK, {"bij": 0.5})
		for s in [-1, 1]:
			t.bol(x + 1 + s * 6, -76, 5.2, 5.2, KIK, {"bij": 0.5})
			t.bol(x + 1 + s * 6, -76.4, 3.7, 3.8, [Color.WHITE, Color("#F7F4F0"), Color("#E4DEE4")], {"bij": -0.4})
			t.bol(x + 1 + s * 6, -76, 2.0, 2.5, [OOG], {"lijn": 0.0})
			t.stippen([[x + 1 + s * 6, -77]], Color.WHITE)
		t.koker(Kwast.bocht([[x - 5, -68], [x + 1, -65.6], [x + 7, -68]]), 1.2, [KIK[5]], {"lijn": 0.0})
	t.vlak(Kwast.bocht([[x - 14.6, -66], [x - 13.4, -54], [x - 11.4, -43], [x - 6, -40.4], [x + 1, -39.6], [x + 8, -40.4], [x + 13.4, -43], [x + 15.4, -54], [x + 16.6, -66]]) + [[x + 9, -62], [x + 1, -61], [x - 7, -62]], DUIG, func(q: Vector2) -> float:
		var u := (q.x - x - 1.0) / 15.0
		if fposmod(asin(clampf(u, -1.0, 1.0)) * 5.0 + 20.0, 1.25) < 0.16: return 4.0
		return 2.0 - u * 1.1)
	for y in [-57.0, -46.0]:                                                                            # twee ijzeren banden
		var br := 15.0 if y < -50.0 else 13.2
		var l: Array = []
		for i in 9:
			var h := PI * i / 8.0
			l.append([x + 1 - cos(h) * br, y + sin(h) * 4.6])
		t.koker(l, 2.6, IJZER, {"bij": 0.2, "lijn": 0.3})
	t.ring(x + 1, -66, 16.0, 5.8, 1.8, DUIG, {"toon": 1, "van": 0, "tot": 180 if int(p.get("beeld", 0)) == 2 else 360})
	return t.plaat()

# ------------------------------------------------------------------ de kikker

const KIK := [Color("#EAF7B4"), Color("#C6E88E"), Color("#9FD272"), Color("#7AB865"), Color("#5A985F"), Color("#427858")]

## De kikker kijkt over de rand van de put, van binnenuit. 0 twee ogen, 1 zijn kop, 2 hij kijkt opzij, 3 hij kwaakt terug. Voetpunt = de binnenrand van de put onder zijn kin.
static func kikker_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Kwast.nieuw(-30, -44, 30, 14)
	var y := 8.0 if k == 0 else 0.0
	if k == 3:
		for s in [-1, 1]: t.bol(s * 15, y - 7, 7.0, 6.4, KIK, {"bij": -0.4})
	t.bol(0, y - 10, 17.5, 12.5, KIK, {"bij": 0.5})
	t.schijf(0, y - 4, 13.0, 6.6, KIK, 0, {"lijn": 0.0, "op": true})
	for s in [-1, 1]:
		t.bol(s * 9.5, y - 22, 7.4, 7.4, KIK, {"bij": 0.5})
		t.bol(s * 9.5, y - 22.5, 5.2, 5.4, [Color.WHITE, Color("#F7F4F0"), Color("#E4DEE4")], {"bij": -0.4})
		var dx := 2.4 if k == 2 else 0.0
		t.bol(s * 9.5 + dx, y - 22, 2.9, 3.5, [OOG], {"lijn": 0.0})
		t.stippen([[s * 9.5 + dx + 0.6, y - 24], [s * 9.5 + dx + 0.6, y - 23]], Color.WHITE)
	t.stippen([[-2, y - 13], [2, y - 13]], KIK[5])
	if k > 0: for s in [-1, 1]: t.stippen([[s * 13 - 1, y - 9], [s * 13, y - 9], [s * 13 + 1, y - 9]], Color("#F3B59C"))
	if k == 3:
		t.schijf(0, y - 5, 8.0, 4.6, [Color("#8E3F4A")], 0, {"lijn": 0.4})
		t.schijf(0, y - 2.6, 4.6, 2.0, [Palet.ROZE[2]], 0, {"lijn": 0.0})
	elif k > 0: t.koker(Kwast.bocht([[-9, y - 9], [-5, y - 6], [0, y - 5], [5, y - 6], [9, y - 9]]), 1.2, [KIK[5]], {"lijn": 0.0})
	# wat onder de rand zit zie je niet
	for yy in range(1, 14): for x in range(-30, 30): t._stip(x, yy, null)
	if k > 0:                                                                                            # zijn handen liggen op de rand
		for s in [-1, 1]:
			for i in 3: t.bol(s * 19 + (i - 1) * 3.4, 2.6 + (0.8 if i == 1 else 0.0), 2.2, 2.8, KIK, {"bij": 0.6})
			t.bol(s * 18.6, -0.4, 4.6, 3.0, KIK, {"bij": 0.7})
	return t.plaat()

# ------------------------------------------------------------------ de echo

## Kringen die uit de put omhoog komen, groter en ijler worden en verdwijnen: 0 tot en met 3, steeds weer. Voetpunt = het midden van de put.
static func echo(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(190, 190, false, Image.FORMAT_RGBA8)
	var o := Vector2(95, 150)
	for i in 4:
		var f := (i + k / 4.0) / 4.0
		var m := Vector2(0, lerpf(15.0, -104.0, f))
		var r := Vector2(lerpf(20.0, 82.0, pow(f, 0.75)), lerpf(9.5, 34.0, pow(f, 0.75)))
		var sterk := clampf(1.25 - f * 1.15, 0.0, 1.0) * clampf(f * 9.0, 0.35, 1.0)
		for y in range(maxi(0, int(o.y + m.y - r.y) - 1), mini(190, int(o.y + m.y + r.y) + 2)):
			for x in range(maxi(0, int(o.x - r.x) - 1), mini(190, int(o.x + r.x) + 2)):
				var q := Vector2(x + 0.5, y + 0.5) - o - m
				var uit := (q / r).length()
				if uit > 1.0 or (q / (r - Vector2(3.8, 2.9))).length() < 1.0: continue
				if f > 0.55 and (x + y) % 2 == 0 and f > 0.8: continue
				img.set_pixel(x, y, Color(Color("#F4FFFD") if uit > 0.965 else Color("#BFE9F2"), 0.92 * sterk))
	return Kwast.snij(img, -95, -150)

# ------------------------------------------------------------------ groen en klein leven

const GROEN := [Color("#D9EE9C"), Color("#B0D884"), Color("#86BC74"), Color("#639E69"), Color("#4A7F60"), Color("#3A6456")]

## Een varen: gebogen veren met blaadjes die naar de punt kleiner worden. Naar die in de putbodem van Leesspel (GPL-3.0-or-later, zelfde eigenaar). p: maat, zaad; 1 = hij zwaait.
static func varen_(p := {}) -> Art.Plaat:
	var maat: float = p.get("maat", 1.0)
	var k: int = p.get("beeld", 0)
	var zaad: int = p.get("zaad", 1)
	var t := Kwast.nieuw(-60, -60, 60, 14)
	const VEREN := [[-1.95, 34, 0.55], [-1.20, 34, -0.55], [-2.55, 33, 1.15], [-0.60, 33, -1.15], [-2.20, 38, 1.05], [-0.94, 38, -1.05], [-1.60, 30, 0.2]]
	for i in VEREN.size():
		var l: float = VEREN[i][1] * maat * (0.9 + 0.2 * Ruis.punt(i, 2, zaad))
		var q := Vector2((i % 3 - 1) * 2.0, 0)
		var zwaai: float = [0.0, 0.10, -0.08][k] * (1.0 if i % 2 else 0.7)
		var licht := 0 if i >= 4 else 1
		for j in int(l):
			var f := j / l
			var a: float = VEREN[i][0] + zwaai * f - VEREN[i][2] * f * f * 1.25
			var d := Vector2(cos(a), sin(a))
			q += d
			if j % 3 == 1 and j > 3:
				var bl := (1.0 - f) * 8.0 * maat * minf(1.0, j / 9.0) + 1.5
				for z: float in [-1.0, 1.0]:
					var n := (Vector2(-d.y, d.x) * z * 0.9 + d * 0.5).normalized()
					var zon := n.y < 0.0
					for s in int(bl):
						var w := q + n * (s + 1.0)
						var toon := licht + (1 if zon else 2) - (1 if s >= int(bl) - 1 else 0)
						t._stip(floori(w.x), floori(w.y), GROEN[clampi(toon, 0, 5)])
						if s < bl * 0.72: t._stip(floori(w.x + d.x), floori(w.y + d.y), GROEN[clampi(toon + 1, 0, 5)])
			t._stip(floori(q.x), floori(q.y), GROEN[mini(5, licht + 3)])
	return t.plaat()

## Drie paddenstoelen. 1 en 2: ze duiken weg en komen terug.
static func paddo(p := {}) -> Art.Plaat:
	var zak: float = [0.0, 4.0, 7.0][int(p.get("beeld", 0))]
	var t := Kwast.nieuw(-24, -30, 24, 6)
	var wit := [Color("#FFFDF6"), Color("#F3EADF"), Color("#DCCFCB"), Color("#B9ABB2")]
	var rood := [Color("#FFCBBB"), Color("#F6A08C"), Color("#E87866"), Color("#CB5B57"), Color("#A04A53")]
	for q in [[-11, 0, 6.5, 9], [11, 1, 7.0, 10], [0, 2, 10.0, 15]]:
		var y: float = q[1]
		var h: float = maxf(2.0, q[3] - zak)
		t.koker([[q[0], y], [q[0], y - h]], q[2] * 0.72, wit, {"bij": 0.5})
		t.schets(Rect2(q[0] - q[2] - 1, y - h - q[2], q[2] * 2 + 2, q[2] + 4), func(z: Vector2) -> bool:
			var n := Vector2((z.x - q[0]) / q[2], (z.y - (y - h + 1.0)) / (q[2] * 0.86))
			return n.length() < 1.0 and n.y < 0.16,
			func(z: Vector2) -> float:
				var n := Vector2((z.x - q[0]) / q[2], (z.y - (y - h + 1.0)) / (q[2] * 0.86))
				return 2.0 - n.x * 0.9 + n.y * 1.0 + (1.0 if n.y > 0.0 else 0.0), rood)
		for s in [[-0.45, -0.42, 0.17], [0.25, -0.62, 0.20], [0.55, -0.20, 0.14], [-0.05, -0.20, 0.13]]: t.schijf(q[0] + s[0] * q[2], y - h + 1 + s[1] * q[2] * 0.86, maxf(1.0, s[2] * q[2]), maxf(0.9, s[2] * q[2] * 0.8), [wit[0]], 0, {"lijn": 0.0})
	return t.plaat()

## Stofjes in het licht boven de put: 0 tot en met 3.
static func stofjes(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(130, 130, false, Image.FORMAT_RGBA8)
	for i in 16:
		var f := posmod(k + i, 4)
		if f == 3: continue
		var x := int(4 + 120 * Ruis.punt(i, 1, 12))
		var y := int(8 + 112 * Ruis.punt(i, 2, 12)) - f * 2
		img.set_pixel(x, y, Color("#FFF8D6"))
		if f == 1 and i % 2 == 0:
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: img.set_pixel(x + d.x, y + d.y, Color(Color("#FFF8D6"), 0.55))
	return Art.Plaat.new(img, -65, -130)
