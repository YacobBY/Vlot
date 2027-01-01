# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De klokkamer, boven in de toren van Praatum, recht van voren. Een enorme bronzen klok, drie open bogen met de daken en de rivier, links de
## tandwielen, rechtsvoor het trapgat. Laat in de middag vallen er lange banen zon op de vloer, met de schaduw van de klok erin; in de nacht de maan.
## De sok om de klepel begint als `niets`: zet_beeld("klepel_sok", "klepel_sok#0") en zet_beeld("klepel", "niets").
const M := preload("maten.gd")
const Zaal := preload("zaal.gd")
const Klok := preload("klok.gd")
const R := preload("res://plekken/torentrap/rijen.gd")
const DAG := [Color("#9DB6E2"), Color("#B3C2E6"), Color("#CCCCE6"), Color("#E6D3DC"), Color("#F8DBCB"), Color("#FFE2B6"), Color("#FFE9AE")]
const AVOND := [Color("#2A3268"), Color("#343E7C"), Color("#434D8E"), Color("#565F9F"), Color("#6E74AE"), Color("#8B8ABB"), Color("#A8A1C6")]

static func _v(px: float, py: float) -> Array:
	var s := py - M.NUL.y
	var q := (px - M.NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

func gegevens() -> Dictionary:
	var staan := {}
	for q: Array in [["speler", 156, 326, 2], ["maatje", 100, 334, 0], ["klepel", 120, 282, 1], ["raderen", 58, 314, 2], ["reiger", 172, 276, 3], ["luiaard", 42, 322, 0], ["trap", 186, 336, 2]]:
		staan[q[0]] = _v(q[1], q[2]) + [q[3]]
	return {
		"naam": "De klokkamer", "gebied": "praatum", "binnen": true, "geluid": "wind", "grond": "hout", "avond": true,
		"vloer": [[94, 258], [188, 258], [188, 346], [14, 346], [14, 314], [88, 304]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "eigen_zit": ["klepel", "raderen", "reiger", "luiaard", "trap"],
		"uitgangen": [{"id": "trap", "naar": "torentrap", "vlak": [190, 290, 68, 52], "loop": _v(182, 326), "richting": "rechts"}],
		"grapjes": [
			{"id": "klok", "ding": "klok", "vlak": [70, 52, 130, 118], "geluid": "bonk", "doet": [{"schud": 1}, {"deeltjes": "stof"}]},
			{"id": "klepel", "ding": "klepel", "vlak": [114, 176, 42, 46], "geluid": "tik", "doet": [{"beeld": "klepel#1", "ms": 260}, {"beeld": "klepel#0", "ms": 140}, {"beeld": "klepel#2", "ms": 260}, {"beeld": "klepel#0", "ms": 100}]},
			{"id": "raderen", "ding": "raderen", "vlak": [10, 156, 76, 104], "geluid": "ratel", "doet": [{"schud": 1}, {"deeltjes": "ster"}]},
			{"id": "duif", "ding": "duif", "vlak": [190, 170, 42, 40], "geluid": "vleugels", "doet": [{"beeld": "duif#2", "ms": 160}, {"hop": 6}, {"beeld": "duif#2", "ms": 160}, {"beeld": "duif#1", "ms": 700}, {"beeld": "duif#0", "ms": 100}],
				"derde": [{"beeld": "duif#2", "ms": 120}, {"schuif": [30, -90], "ms": 600}, {"weg": true}, {"wacht": 1400}, {"terug": true}, {"beeld": "duif#1", "ms": 500}, {"beeld": "duif#0", "ms": 100}]},
			{"id": "uitzicht", "vlak": [32, 72, 36, 76], "geluid": "wind", "doet": [{"deeltjes": "blad"}]}],
		"verstop": [
			{"id": "bij_raderen", "x": _v(92, 300)[0], "z": _v(92, 300)[1], "y": 0, "achter": ""},
			{"id": "onder_klok", "x": _v(140, 268)[0], "z": _v(140, 268)[1], "y": 0, "achter": ""},
			{"id": "voor_links", "x": _v(40, 336)[0], "z": _v(40, 336)[1], "y": 0, "achter": ""},
			{"id": "bij_trapgat", "x": _v(182, 300)[0], "z": _v(182, 300)[1], "y": 0, "achter": ""}],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	var img := Zaal.dak(BOVEN).klaar(func(_x: int, y: int) -> float: return 2.0 + (BOVEN - y) / 60.0)
	for y in BOVEN: for x in 270:
		punt(x, y, img.get_pixel(x, y))
		if avond: _kl[y * b + x] = _avondkleur(_kl[y * b + x], x, y)

func bouw() -> void:
	maat(270, 360, M.NUL)
	_uitzicht()
	var d := Zaal.teken()
	_rek(d)
	var img := d.klaar(func(x: int, y: int) -> float: return Zaal.licht(x, y, avond, d.staat(x, y)))
	for y in h: for x in b:
		var c := img.get_pixel(x, y)
		if c.a < 0.5: continue
		if avond and y >= Zaal.plint(x) and not d.staat(x, y):                            # maanlicht is wit, en in de nacht valt het op
			var z := Zaal.zon(x, y)
			c = c.lerp(Color("#FFFFFF"), 0.62 * z) if z > 0.0 else c.darkened(0.16)
		punt(x, y, c)
		_laag[y * b + x] = MUUR
	beeldje("niets", "niets")
	_los("raderen", [0, 1, 2, 3].map(func(k: int) -> Art.Plaat: return Klok.raderen(k)), {"ver": true, "ms": 240, "rij": [0, 1, 2, 3]})
	_los("duif", [0, 1, 2].map(func(k: int) -> Art.Plaat: return Klok.duif(k)), {"ver": true, "ms": 1400, "rij": [0, 0, 1]})
	_los("klepel", [0, -1, 1].map(func(k: int) -> Art.Plaat: return Klok.klepel(k, false)), {"ver": true})
	_los("klepel_sok", [0, -1, 1].map(func(k: int) -> Art.Plaat: return Klok.klepel(k, true)), {"ver": true})
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)
	_los("klok", [0, -1, 1].map(func(k: int) -> Art.Plaat: return Klok.klok(k)), {"ver": true})
	if not avond: _nachtplaten()

## In de nacht glijdt het maanlicht over het brons: daarvoor heeft elk beeldje een eigen plaat, <naam>@avond.
func _nachtplaten() -> void:
	var maak := {"raderen": func(k: int) -> Art.Plaat: return Klok.raderen(k, true), "klok": func(k: int) -> Art.Plaat: return Klok.klok([0, -1, 1][k], true),
		"klepel": func(k: int) -> Art.Plaat: return Klok.klepel([0, -1, 1][k], false, true), "klepel_sok": func(k: int) -> Art.Plaat: return Klok.klepel([0, -1, 1][k], true, true)}
	for id_: String in maak:
		for k in (4 if id_ == "raderen" else 3):
			var q: Art.Plaat = maak[id_].call(k)
			platen["%s#%d@avond" % [id_, k]] = Art.Plaat.new(q.img, q.dx - M.NUL.x, q.dy - M.NUL.y)
	for d in dingen: if maak.has(d.id) and d.beeld[0] != "niets": d["avond"] = d.beeld[0] + "@avond"

## Wat je door de bogen ziet: heuvels, velden, de rivier met een bocht, en vlakbij de daken van Praatum.
func _uitzicht() -> void:
	lucht(DAG, M.EINDER + 4, {"avond": AVOND, "zon": M.ZON, "maan": M.MAAN})
	if not avond:
		wolk(62, 92, 34, 4)
		wolk(206, 84, 26, 9)
	var nk := Color("#FBE0C4") if not avond else Color("#8D8AC0")
	verte("heuvels/ver", M.EINDER + 4, 16, {"nevel": 0.35, "zaad": 3, "schuif": 10, "nevelkleur": nk})
	verte("veld", 236, 92, {"nevel": 0.10, "nevelkleur": nk})
	verte("bos", M.EINDER + 7, 5, {"zaad": 4, "nevel": 0.25, "nevelkleur": nk})
	verte("huizen", 160, 13, {"zaad": 21, "schuif": 36, "nevel": 0.16, "nevelkleur": nk})
	for x in b:                                                 # de rivier: links ver weg en smal, rechts breed en dichtbij
		var m := 158.0 + (x - 31.0) * 0.045 + sin(x * 0.045) * 1.4
		var br := 2.6 + maxf(0.0, x - 31.0) * 0.030
		for y in range(floori(m - br), ceili(m + br) + 1):
			var af := (y - m) / br
			var k := Color("#FBE6C4") if af < -0.1 else Color("#CFDCD8")
			if absf(x - M.ZON.x) < 4.0 + 9.0 * Ruis.punt(x / 3, y, 6) and Ruis.punt(x / 4, y, 9) < 0.55: k = Color("#FFF8DE") if not avond else Palet.LICHT
			elif Ruis.punt(x / 5, y, 4) < 0.18: k = Color("#FFF6DC") if not avond else Color("#E4E4F6")
			if af > 0.86: k = Color("#C8B58C")
			punt(x, y, k)
	_plak(Modellen_bootje(), 196, 157)
	for q: Array in [[150, 176, 20, false, Palet.BLAUW, 1], [44, 176, 17, true, Palet.DAKPAN, 2], [118, 180, 17, true, Palet.BAKSTEEN, 3], [74, 183, 17, false, Palet.LILA, 4], [236, 174, 18, true, Palet.DAKPAN, 5], [196, 181, 19, false, Palet.BAKSTEEN, 6], [158, 190, 15, true, Palet.DAKPAN, 7]]: _dak(q)

func Modellen_bootje() -> Image:
	return Teken.vel(["....w...", "...ow...", "..oow...", ".ooowww.", "...e....", "aaaaaaa.", ".AAAAA.."], {"o": Color("#F8D8B0"), "w": Color("#FFFDF6")}).img

## Een dak van Praatum, van dichtbij: [midden, nok, halve breedte, puntgevel naar voren?, pannen, zaad].
func _dak(q: Array) -> void:
	var half: float = q[2]
	var hoogte_: float = half * 0.95
	var pan: Array = q[4]
	var wand: Color = [Palet.PLEISTER[0], Palet.PLEISTER[1], Palet.BAKSTEEN[0], Color("#F6DDB0")][int(q[5]) % 4]
	for y in range(int(q[1]) - 9, 212):
		for x in range(int(q[0]) - int(half) - 3, int(q[0]) + int(half) + 4):
			var dx: float = x - float(q[0])
			var t: float = (y - float(q[1])) / hoogte_
			var k := Color(0, 0, 0, 0)
			var sx := dx - half * (0.5 if int(q[5]) % 2 else -0.45)                # de schoorsteen
			if absf(sx) < 2.6 and y > int(q[1]) - 8 and t < 0.75: k = Palet.BAKSTEEN[2 if sx > 0.0 else 3] if y > int(q[1]) - 6 else Palet.BAKSTEEN[4]
			if q[3]:
				if t >= 0.0 and t <= 1.0 and absf(dx) <= (half + 2.0) * t + 1.0:
					var rand := (half + 2.0) * t + 1.0 - absf(dx)
					k = (pan[1] if dx > 0.0 else pan[2]) if rand < 3.4 else wand
					if rand >= 3.4 and Vector2(dx, (t - 0.66) * hoogte_).length() < 3.0: k = Palet.LICHT if avond else Color("#9FB6C9")
				elif t > 1.0 and absf(dx) < half - 1.0: k = wand if dx < half - 3.0 else Palet.PLEISTER[3]
			elif t >= 0.0 and t <= 1.0 and absf(dx) <= half * (0.76 + 0.24 * t):
				k = pan[1].lerp(pan[2], 0.3 if dx > 0.0 else 0.7)
				var r := y - int(q[1])
				if r == 0: k = pan[0]
				elif r % 4 == 3 or (x + (r / 4) * 3) % 6 == 0 and r % 4 == 1: k = pan[2].lerp(pan[3], 0.35)
			elif t > 1.0 and absf(dx) < half * 0.92:
				k = wand
				if fposmod(dx + half, 9.0) < 4.0 and y > int(q[1]) + hoogte_ + 3.0: k = Palet.LICHT if avond else Color("#9FB6C9")
			if k.a > 0.0: punt(x, y, k)

## Het houten rek van de tandwielen, links tegen de muur, met een gewicht aan een ketting.
func _rek(d) -> void:
	d.merk = 1
	for x0: int in [8, 74]:
		for y in range(150, 296):
			for i in 8: d.zet(x0 + i, y, R.HOUT, Zaal.Toren.nerf(y, x0 + i, [4.2, 2.0, 1.4, 1.2, 1.2, 0.9, 0.4, 0.0][i], 3))
		d.blok(x0 - 3, 290, x0 + 11, 298, R.HOUT, func(x: int, y: int) -> float: return 0.2 if y == 290 else (1.8 if y < 296 else 4.2))
	for y0: int in [150, 262]:
		for x in range(4, 86):
			for i in 8: d.zet(x, y0 + i, R.HOUT, Zaal.Toren.nerf(x, y0 + i, [-0.2, 0.8, 1.2, 1.4, 1.4, 1.6, 2.6, 4.4][i], 8))
	d.merk = 0
	for x in range(0, 92): for i in 5: d.tint(x, 298 + i, 1.6 - i * 0.3)
	for y in range(158, 262):                                     # achter de wielen is het donker
		for x in range(16, 74): if d.vol(x, y): d.tint(x, y, 0.9)

## Een los ding met zijn platen, die hun hoek in beeldpixels hebben.
func _los(id_: String, rij_: Array, op := {}) -> void:
	var w := voxel(M.NUL.x, op.get("voet", 240))
	var p := pixel(w.x, w.y)
	var namen: Array = []
	for i in rij_.size():
		var q: Art.Plaat = rij_[i]
		platen["%s#%d" % [id_, i]] = Art.Plaat.new(q.img, q.dx - p.x, q.dy - p.y)
		namen.append("%s#%d" % [id_, i])
	var beeld: Array = op["rij"].map(func(i: int) -> String: return namen[i]) if op.has("rij") else [namen[0]]
	dingen.append({"id": id_, "plaat": namen[0], "x": w.x, "z": w.y, "y": 0, "d": op.get("diep", 0), "ver": op.get("ver", false), "beeld": beeld, "ms": op.get("ms", 300), "lus": beeld.size() > 1})
