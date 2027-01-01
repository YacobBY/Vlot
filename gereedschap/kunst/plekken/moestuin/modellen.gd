# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er vast staat in de moestuin: de muur met zijn deurtje en klimop, en de ronde bedden. De losse dingen staan in spullen.gd.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Kwast := preload("res://plekken/stapbeek/kwast.gd")
const Spul := preload("res://plekken/moestuin/spullen.gd")
const Steen := preload("res://texturen/baksteen.gd")
const Beestjes := preload("res://kern/gasten_beestjes.gd")

const AARDE := [Color("#CFA27C"), Color("#B98A68"), Color("#A3775A"), Color("#8A624E"), Color("#714F45")]
const KEI := [Color("#FBF6EE"), Color("#E9E0DC"), Color("#D0C6CC"), Color("#AFA5B4"), Color("#8C8299")]
const KEI2 := [Color("#FDF1E2"), Color("#EEDCCB"), Color("#D5BFB0"), Color("#B49C95"), Color("#907B80")]
const BLAD := [Color("#E6F3AE"), Color("#C6E494"), Color("#A3D081"), Color("#82B974"), Color("#64A06B"), Color("#4B8364")]

static func tabel() -> Dictionary:
	return {"muur": muur, "deur": deur, "klimop": klimop, "bed": bed, "pol": load("res://plekken/stapbeek/modellen.gd").pol,
		"bij": func(p := {}) -> Art.Plaat: return Beestjes.plaat("bij", ["vliegA", "vliegB"][int(p.get("beeld", 0)) % 2], 3)}.merged(Spul.tabel())

# ------------------------------------------------------------------ de muur

## De tuinmuur, recht van voren: oude, warme steen met een lichte rand erop. Voetpunt: linksonder.
static func muur(_p := {}) -> Art.Plaat:
	const B := 270
	const H := 58
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	for y in H:
		for x in B:
			var van := H - 1 - y
			var c: Color
			if y < 7:                                                            # de deksteen: brede, lichte platen
				c = Palet.ROTS[0] if y < 2 else (Palet.ROTS[1] if y < 5 else Palet.ROTS[3])
				if posmod(x + 7, 31) == 0 and y < 5: c = Palet.ROTS[2]
			else:
				c = Steen.kleur(Vector2i(x / 2, van / 2), Vector2i(x, van), 4, "oud")
				if y < 10: c = c.darkened(0.16)
				elif van < 5: c = c.lerp(Palet.MOS[3], 0.22 + 0.2 * Ruis.punt(x / 3, 1, 5))
			img.set_pixel(x, y, c)
	return Art.Plaat.new(img, 0, -H + 1)

## Het deurtje in de muur: rond van boven. 0 dicht, 1 op een kier, 2 open: daar is het ook zomer. Voetpunt = midden onder.
static func deur(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Kwast.nieuw(-24, -60, 24, 8)
	var boog := func(q: Vector2, r: float, h: float) -> bool: return absf(q.x) < r and q.y < 1.0 and (q.y > -h or Vector2(q.x, q.y + h).length() < r)
	# de stenen boog
	t.schets(Rect2(-22, -58, 44, 62), func(q: Vector2) -> bool: return boog.call(q, 20.0, 31.0), func(q: Vector2) -> float:
		var a := atan2(q.y + 31.0, q.x) if q.y < -31.0 else 0.0
		var voeg := fposmod(a * 20.0 + 3.0, 9.0) < 1.0 if q.y < -31.0 else fposmod(q.y + 0.5, 9.0) < 1.0
		return 3.0 if voeg else (0.6 if q.x > 0.0 else 1.4), KEI2)
	if k > 0:                                                                     # wat je erachter ziet: een licht pad en struiken
		t.schets(Rect2(-16, -50, 32, 54), func(q: Vector2) -> bool: return boog.call(q, 14.5, 30.5), func(q: Vector2) -> float:
			if q.y < -27.0 + 2.0 * sin(q.x * 0.7): return 0.0 if q.y < -33.0 else 1.0
			if absf(q.x + (q.y + 4.0) * 0.10) < 3.0 + (q.y + 27.0) * 0.28: return 5.0
			return 2.0 + (1.0 if Ruis.punt(int(q.x) / 2, int(q.y) / 2, 3) < 0.3 else 0.0), [Color("#DDF3F8"), BLAD[0], BLAD[1], BLAD[2], BLAD[3], Color("#FBEFCF")])
	var hout: Array = Palet.MINT
	var blad := 14.5 if k == 0 else (9.0 if k == 1 else 4.0)                       # hoe breed je de deur nog ziet: hij draait naar binnen, scharnier links
	t.schets(Rect2(-16, -50, 32, 54), func(q: Vector2) -> bool: return boog.call(q, 14.5, 30.5) and q.x < -14.5 + blad * 2.0, func(q: Vector2) -> float:
		var u := (q.x + 14.5) / (blad * 2.0) * 29.0
		if fposmod(u, 6.0) < 1.0: return 4.0
		return 1.9 + (0.0 if k == 0 else 1.0) - (0.8 if u > 20.0 else 0.0), hout)
	for y in [-34, -10]: t.koker([[-13, y], [-14.5 + blad * 1.35, y]], 2.0, [Palet.STEEN[3], Palet.STEEN[4], Palet.STEEN[5]], {"lijn": 0.2})
	t.ring(-14.5 + blad * 1.72, -20, 2.6, 2.9, 1.2, [Palet.GEEL[2], Palet.GEEL[3]], {"toon": 0})
	t.bk(-22, 0, 22, 4, KEI, {"toon": 1, "rond": 1.0})                              # de stoep
	return t.plaat()

const KLIM := [Color("#CDE79A"), Color("#A9D386"), Color("#86BD78"), Color("#68A470"), Color("#4E8867"), Color("#3E6F5E")]
const BLAADJE := [[".ab.", "abbc", ".bc."], ["ab.", "bbc", ".cc"], [".ab", "abc", "bc."]]

## Klimop die over de muur hangt: een dichte vacht bovenop, en ranken die naar beneden steeds dunner worden. p.ranken = [[punten], breedte]; 0 tot en met 3 wuift.
static func klimop(p := {}) -> Art.Plaat:
	var waai: float = [0.0, 0.8, 1.4, 0.7][int(p.get("beeld", 0)) % 4]
	var t := Kwast.nieuw(-76, -30, 76, 64)
	for laag in 3:                                                                  # donker onderop, dan blaadjes, dan blaadjes in de zon
		var nr := 0
		for rank: Array in p.ranken:
			var l := Kwast.bocht(rank[0], 2.0)
			for i in l.size():
				var f := float(i) / l.size()
				var br: float = rank[1] * (1.0 if rank[1] > 5.0 else 1.0 - 0.72 * f)
				for z in (1 if laag == 0 else 2):
					nr += 1
					var n := Ruis.heel(nr, laag * 7 + z, 9)
					var q := Vector2(l[i][0] + (float(n % 101) / 50.0 - 1.0) * br + waai * f * 1.6, l[i][1] + (float(n / 101 % 101) / 50.0 - 1.0) * minf(br, 4.0))
					if laag == 0:
						t.schijf(l[i][0] + waai * f * 1.6, l[i][1], br * 0.9 + 0.6, minf(br, 4.5) + 0.6, KLIM, 3, {"lijn": 0.0})
						continue
					var toon := (1 if laag == 1 else 0) + n / 20000 % 2
					t.zet(int(q.x) - 2, int(q.y) - 1, BLAADJE[n / 11 % 3], {"a": KLIM[toon], "b": KLIM[toon + 1], "c": KLIM[mini(5, toon + 2)]})
	return t.plaat()

# ------------------------------------------------------------------ de bedden

## Een rond bed met een krans van keien. p: rx, ry, soort (wortel pompoen aardbei bloem kiem), zaad; `beeld` laat het blad wuiven. Voetpunt = midden.
static func bed(p := {}) -> Art.Plaat:
	var rx: float = p.rx
	var ry: float = p.ry
	var zaad: int = p.get("zaad", 1)
	var k: int = p.get("beeld", 0)
	var t := Kwast.nieuw(-int(rx) - 9, -int(ry) - 34, int(rx) + 9, int(ry) + 11)
	t.schets(Rect2(-rx, -ry, rx * 2, ry * 2), func(q: Vector2) -> bool: return (q / Vector2(rx, ry)).length() < 1.0, func(q: Vector2) -> float:
		var n := q / Vector2(rx, ry)
		if Ruis.punt(floori(q.x / 2.0), floori(q.y), zaad) < 0.10: return 2.9
		return 1.5 + (1.0 if fposmod(q.y + sin(q.x * 0.12 + zaad) * 1.3 + 40.0, 7.0) < 2.0 else 0.0) + (0.7 if n.length() > 0.84 else 0.0) - n.x * 0.3, AARDE)
	var n := int(TAU * sqrt((rx * rx + ry * ry) / 2.0) / 7.6)
	var kei := func(voor: bool) -> void:
		for i in n:
			var h := TAU * i / n
			if (sin(h) > -0.12) != voor: continue
			var r := 3.7 + Ruis.punt(i, 2, zaad) * 1.5
			t.bol(cos(h) * rx, sin(h) * ry + 0.5 + Ruis.punt(i, 4, zaad), r, r * 0.76, KEI if Ruis.heel(i, 3, zaad) % 3 else KEI2, {"bij": 0.35 + Ruis.heel(i, 5, zaad) % 3 * 0.35})
	kei.call(false)
	_planten(t, rx, ry, p.soort, zaad, k)
	kei.call(true)
	return Kwast.stapel([[Spul.schaduw(rx + 6, ry + 5, -2), 0, 2], [t.plaat(), 0, 0]])

static func _planten(t: RefCounted, rx: float, ry: float, soort: String, zaad: int, k: int) -> void:
	var waai: float = [0.0, 0.9, 1.6, 0.8][k % 4]
	match soort:
		"wortel":
			for rij in 2:
				for i in 5 - rij:
					var x := -rx * 0.68 + (i + 0.5 * rij) * rx * 0.34
					var y := -3.0 + rij * 10.0
					t.bol(x, y, 4.0, 3.2, Spul.ORANJE, {"bij": 0.7})
					t.stippen([[x - 2, y], [x - 1, y + 1], [x + 1, y]], Spul.ORANJE[4])
					for j in [0, 4, 1, 3, 2]:                                     # vijf zachte pluimen, de middelste voorop
						var u: float = (j - 2) * 3.0
						var lang := 15.0 - absf(u) * 0.7 + Ruis.punt(i * 7 + j, rij, zaad) * 2.0
						var top := Vector2(x + u * 1.25 + waai, y - 1.0 - lang)
						var bodem := Vector2(x + u * 0.1, y - 1.5)
						t.schets(Rect2(minf(top.x, bodem.x) - 5, top.y - 1, absf(top.x - bodem.x) + 10, lang + 3), func(q: Vector2) -> bool:
							var f := clampf((bodem.y - q.y) / lang, 0.0, 1.0)
							var w := (3.0 * sin(pow(f, 0.8) * PI) + 0.5) * (1.0 if fposmod(bodem.y - q.y, 3.0) < 1.6 else 0.62)
							return q.y < bodem.y and q.y > top.y and absf(q.x - lerpf(bodem.x, top.x, f * f * 0.5 + f * 0.5)) < w,
							func(q: Vector2) -> float:
								var f := clampf((bodem.y - q.y) / lang, 0.0, 1.0)
								var opzij := q.x - lerpf(bodem.x, top.x, f * f * 0.5 + f * 0.5)
								return 1.4 + (0.9 if opzij < -0.3 else 0.0) + (0.9 if j in [0, 4] else 0.0) + (0.8 if f < 0.25 else 0.0), BLAD, {"lijn": 0.20})
		"pompoen":
			t.koker(Kwast.bocht([[-rx * 0.72, 4], [-rx * 0.3, -6], [rx * 0.2, 5], [rx * 0.74, -3]]), 1.8, BLAD, {"bij": 1.8})
			for q in [[-24, 4, 6.6], [-6, 8, 6.0], [10, -7, 6.0], [27, 2, 6.4], [-14, -7, 5.4]]: t.bol(q[0], q[1], q[2], q[2] * 0.6, BLAD, {"bij": 0.6})
			if k > 0:                                                                # 1: er steken twee lange oren achter de pompoenen uit, 2: een konijntje kijkt wie daar is
				var vacht := [Color("#FFFDFA"), Color("#F2EAEC"), Color("#DCD1DA"), Color("#BBAFC0"), Color("#978BA2")]
				var y := 2.0 if k == 1 else -11.0
				for o in [[4, -3], [13, 3]]:
					t.koker(Kwast.bocht([[o[0], y - 5], [o[0] + o[1] * 0.3, y - 12], [o[0] + o[1], y - 20]]), 5.6, vacht, {"punt": 4.4, "bij": 0.5})
					t.koker(Kwast.bocht([[o[0], y - 7], [o[0] + o[1] * 0.3, y - 12], [o[0] + o[1] * 0.9, y - 18]]), 2.2, [Palet.ROZE[1]], {"lijn": 0.0})
				t.bol(8, y, 8.5, 7.6, vacht, {"bij": 0.2})
				for o in [4, 11]: t.zet(o, y - 2, ["wk", "kk", "kk"], {"k": Spul.OOG, "w": Color.WHITE})
				t.stippen([[8, y + 2], [9, y + 2]], Palet.ROZE[3])
			for q in [[-17, 1, 9.5], [18, 1, 8.0], [2, 5, 11.5]]: _pompoen(t, q[0], q[1], q[2])
		"aardbei":
			for q in [[-26, -3], [-9, -7], [10, -7], [27, -3], [-18, 6], [0, 5], [18, 6]]:
				for b in [[-5, -3, -20], [5, -3, 20], [0, -6, 0], [0, 0, 0]]: t.bol(q[0] + b[0] + waai * 0.4, q[1] + b[1], 5.0, 3.5, BLAD, {"hoek": b[2], "bij": 0.5 + absf(b[0]) * 0.1, "lijn": 0.24})
				var n := Ruis.heel(int(q[0]), 2, zaad)
				if n % 3 == 0:
					for h in 5: t.schijf(q[0] + cos(h * TAU / 5) * 1.8, q[1] - 5 + sin(h * TAU / 5) * 1.6, 1.5, 1.4, [Color.WHITE], 0, {"lijn": 0.0})
					t.stippen([[q[0], q[1] - 5]], Palet.GEEL[3])
				for b in [[-4, 2.6], [5, 1.6]]:
					if (n + int(b[0])) % 4 == 0: continue
					t.bol(q[0] + b[0], q[1] + b[1], 2.7, 3.2, Spul.ROOD, {"bij": 1.1})
					t.stippen([[q[0] + b[0], q[1] + b[1]], [q[0] + b[0] - 1.6, q[1] + b[1] + 1]], Palet.GEEL[1])
		"bloem":
			for q in [[-22, -4, 0], [-4, -6, 1], [15, -5, 2], [-13, 5, 2], [6, 5, 0], [23, 4, 1]]:
				for b in [[-4, 0, -30], [4, 0, 30]]: t.bol(q[0] + b[0], q[1] + b[1], 4.6, 2.4, BLAD, {"hoek": b[2], "bij": 1.0})
				var top := Vector2(q[0] + waai, q[1] - 11)
				t.koker([[q[0], q[1]], [top.x, top.y]], 1.8, BLAD, {"bij": 1.8, "lijn": 0.1})
				var rij: Array = [Palet.BLAUW, Palet.ROZE, Palet.GEEL][q[2]]
				for h in 6: t.schijf(top.x + cos(h * TAU / 6) * 3.4, top.y + sin(h * TAU / 6) * 3.0, 2.5, 2.3, rij, 1 if sin(h * TAU / 6) < 0.3 else 2, {"lijn": 0.16})
				t.schijf(top.x, top.y, 2.2, 2.0, [Palet.GEEL[2] if q[2] != 2 else Palet.HERFST[3]], 0, {"lijn": 0.16})
		"kiem":                                                                   # erwtjes die net boven komen
			for q in [[-23, -4], [-9, -6], [5, -6], [19, -4], [-19, 5], [-4, 5], [12, 5], [25, 4]]:
				var n := Ruis.heel(int(q[0]) + 40, 3, zaad)
				var h := 6.0 + n % 4
				t.koker([[q[0], q[1]], [q[0] + waai * 0.4, q[1] - h]], 1.8, BLAD, {"bij": 1.8, "lijn": 0.1})
				t.bol(q[0] - 3.4 + waai * 0.4, q[1] - h - 1.5, 4.2, 2.5, BLAD, {"hoek": 32, "bij": 0.5, "lijn": 0.2})
				t.bol(q[0] + 3.4 + waai * 0.4, q[1] - h - 1.5, 4.2, 2.5, BLAD, {"hoek": -32, "bij": 0.1, "lijn": 0.2})
				if n % 2: t.bol(q[0] + waai * 0.4, q[1] - h - 4, 2.0, 2.4, BLAD, {"bij": -0.2, "lijn": 0.2})

static func _pompoen(t: RefCounted, x: float, y: float, r: float) -> void:
	t.koker(Kwast.bocht([[x, y - r * 0.6], [x + 1, y - r * 1.0], [x + 3.4, y - r * 1.1]]), 2.6, BLAD, {"bij": 2.0})
	for d in [-0.62, 0.62, -0.32, 0.32, 0.0]: t.bol(x + d * r, y, r * (0.42 if absf(d) > 0.5 else 0.40), r * 0.74 - absf(d) * 1.8, Spul.ORANJE, {"bij": 1.1 - d * 0.7, "lijn": 0.16, "sterk": 0.8})
