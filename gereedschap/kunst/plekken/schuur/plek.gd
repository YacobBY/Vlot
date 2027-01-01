# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De schuur van de tram, van buiten: het eind van de straat. Een hoge houten schuur met twee deuren, een slot zo groot als een brood, en rails die onder de deuren door lopen. Overdag en in de nacht.
## De deuren en de keien zijn die van de remise (dezelfde schuur, maar dan van binnen). Wat er pas later is (de sleutel) begint als `niets`.
const M := preload("res://plekken/remise/maten.gd")
const Schuur := preload("res://plekken/remise/schuur.gd")
const Doek := preload("res://plekken/torentrap/doek.gd")
const Toren := preload("res://plekken/torentrap/toren.gd")
const R := preload("res://plekken/remise/rijen.gd")
const Penseel := preload("res://tas/penseel.gd")
const LAMP := Vector2(246, 128)
const DAG := [Color("#8FB8E8"), Color("#A9C8EE"), Color("#C3D6F2"), Color("#DEE2F0"), Color("#F4E2DC"), Color("#FFE6C6")]
const NACHT := [Color("#1B1F4A"), Color("#232A5C"), Color("#2D386E"), Color("#3B4880"), Color("#4C598F"), Color("#5D6A9C")]

static func _v(px: float, py: float) -> Array:
	var s := py - M.NUL.y
	var q := (px - M.NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

func gegevens() -> Dictionary:
	var staan := {}
	for q: Array in [["speler", 150, 336, 2], ["maatje", 96, 342, 0], ["schildpad", 196, 300, 3], ["bever", 60, 318, 0], ["deur", 135, 282, 1], ["links", -30, 330, 0]]: staan[q[0]] = _v(q[1], q[2]) + [q[3]]
	return {
		"naam": "De schuur", "gebied": "praatum", "binnen": false, "geluid": "wind", "avond": true,
		"vloer": [[10, 290], [260, 290], [262, 352], [8, 352]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "eigen_zit": ["schildpad", "bever", "deur", "links"],
		"uitgangen": [{"id": "straat", "naar": "praatstraat", "vlak": [0, 316, 40, 44], "loop": _v(22, 338), "richting": "links"}, {"id": "deur", "naar": "remise", "vlak": [90, 120, 92, 140], "loop": _v(135, 292), "richting": "achter"}],
		"grapjes": [
			{"id": "slot", "ding": "slot", "geluid": "ratel", "doet": [{"schud": 2}]},
			{"id": "emmer", "ding": "emmer", "geluid": "klonk", "doet": [{"schud": 2}]}],
		"verstop": [],
	}

static func _dak(x: float) -> float: return -52.0 + absf(x - 135.0) * 0.66      ## tot hier komt het dak
func _licht(x: float, y: float) -> float:
	if not avond: return 0.55 + 0.5 * clampf((150.0 - y) / 200.0, 0.0, 1.0)
	var af := Vector2(x - LAMP.x, (y - LAMP.y) * 0.8).length()
	return 6.2 - 4.4 * pow(clampf(1.0 - af / 150.0, 0.0, 1.0), 1.1)

func _lucht(x: int, y: int) -> Color:
	var rij: Array = NACHT if avond else DAG
	var t := clampf((y + 120.0) / 190.0 * 6.0, 0.0, 5.0)
	if t - floorf(t) > 0.8 and (x + y) % 2 == 0: t += 0.3
	var k: Color = rij[mini(int(t), 5)]
	if avond:
		var maan := Vector2(x - 34, y + 46).length()
		if maan < 13.0: k = Color("#FFF6DA") if Vector2(x - 40, y + 50).length() > 11.0 else rij[mini(int(t) + 1, 5)]
		elif maan < 24.0: k = k.lerp(Color("#8C98CC"), 0.28)
		elif Ruis.punt(x, y, 3) < 0.006: k = Color("#F3EFFF")
	elif Ruis.vlek(x * 0.6, y * 1.7, 22.0, 5) > 0.70: k = k.lerp(Color.WHITE, 0.75)
	return k

## De voorgevel: staande planken in verschoten groenblauw, een dikke rand van dakpannen, en daarachter de lucht. `op` = zoveel rijen boven rij 0.
func _gevel(d: Doek, op: int) -> void:
	for y in range(-op, d.h - op):
		for x in d.b:
			var dak := _dak(x)
			if y < dak: d.kleur(x, y + op, _lucht(x, y))
			elif y < dak + 15.0:                                     # het dak, van voren: een rand pannen en een windveer
				var v := y - dak
				if v < 9.0:
					var nr := floori((x + (4 if v > 4.5 else 0)) / 9.0)
					d.zet(x, y + op, R.DAK, 1.0 + 0.5 * (Ruis.heel(nr, int(v > 4.5), 4) % 3 - 1) + (2.0 if fposmod(x + (4.0 if v > 4.5 else 0.0), 9.0) < 1.2 or absf(v - 4.5) < 0.6 else 0.0) - (0.8 if v < 1.2 else 0.0))
				else: d.zet(x, y + op, R.ROOM, [0.6, 1.2, 1.4, 1.8, 2.6, 4.0][clampi(int(v - 9.0), 0, 5)])
			elif y >= 262: Schuur._vloer(d, x, y, op)
			else:
				var a := posmod(x + 3, 15)
				var nr := floori((x + 3) / 15.0)
				var t := 1.9 + 0.35 * (Ruis.heel(nr, 2, 8) % 4 - 1.5)
				if a == 0: t += 2.4
				elif a == 1: t -= 0.8
				elif Ruis.punt(a + nr * 15, floori(y / 17.0), 6) < 0.10: t += 0.7
				elif Ruis.vlek(x, y, 9.0, 11) > 0.80: t -= 0.9               # verschoten verf
				if y - dak < 27.0: t += 1.5 * (1.0 - (y - dak - 15.0) / 12.0)     # schaduw onder het dak
				if y > 246: t += (y - 246) / 16.0 * 1.2                         # opgespat vuil
				d.zet(x, y + op, R.PETROL, t)

func bouw_boven() -> void:
	maat(270, BOVEN)
	var d := Doek.new(270, BOVEN)
	_gevel(d, BOVEN)
	var img := d.klaar(func(x: int, y: int) -> float: return _licht(x, y - BOVEN))
	for y in BOVEN: for x in 270: punt(x, y, img.get_pixel(x, y))

func bouw() -> void:
	maat(270, 360, M.NUL)
	var d := Doek.new()
	_gevel(d, 0)
	_luikje(d)
	_deuren(d)
	for x in 270:                                               # de schuur staat met zijn voet op de keien
		for i in 5: if x < 36 or x > 233: d.tint(x, 262 + i, [1.8, 1.2, 0.8, 0.4, 0.2][i])
		if Ruis.punt(x / 3, 1, 5) < 0.34 and (x < 32 or x > 238 or absi(x - 135) > 92 and Ruis.punt(x, 3, 2) < 0.3): for i in 3 + Ruis.heel(x, 2, 3) % 6: d.kleur(x, 262 - i, Color("#6C9A5E") if not avond else Color("#2B4352"))      # gras langs de muur
	_lamp(d)
	var img := d.klaar(func(x: int, y: int) -> float: return _licht(x, y))
	for y in h: for x in b: punt(x, y, img.get_pixel(x, y))
	beeldje("niets", "niets")
	_los("slot", [_slot()], 262, {"diep": 40})
	_los("emmer", [_emmer(0), _emmer(1)], 296)
	_los("sleutel", [_sleutel()], 298)
	for q in dingen: if q.id == "sleutel": q.merge({"plaat": "niets", "beeld": ["niets"]}, true)
	if avond: lichtjes.append([Vector2(LAMP.x, LAMP.y), 46, Palet.LICHT_D])

## De twee grote deuren: dezelfde als van binnen, maar hier zitten de gehengen aan de buitenkant en staan er schoren in een kruis.
func _deuren(d: Doek) -> void:
	var g := M.DEUR
	for y in range(g.position.y - 7, g.end.y):
		for x in range(g.position.x - 8, g.end.x + 8):
			if x < g.position.x or x >= g.end.x or y < g.position.y:          # het kozijn, in roomwit
				var bb := y - g.position.y + 7 if y < g.position.y else (x - g.position.x + 8 if x < g.position.x else x - g.end.x)
				d.zet(x, y, R.ROOM, [0.3, 0.8, 1.2, 1.4, 1.6, 2.0, 2.8, 4.2][clampi(bb, 0, 7)])
				continue
			var a := (x - g.position.x) % 92
			var v := y - g.position.y
			var nr := a / 11 + (20 if x >= 135 else 0)
			var t := 1.3 + 0.45 * (Ruis.heel(nr, 1, 5) % 3 - 1)
			if a % 11 == 0: t = 3.9
			elif a % 11 == 1: t -= 0.5
			elif Ruis.punt(a + nr * 100, v / 14, 6) < 0.10: t += 0.7
			var rand := a < 7 or a > 84 or v < 8 or v > 203 or absi(v - 106) < 5
			var deel := fposmod(v, 106.0) / 106.0
			var kruis := minf(absf(a - deel * 91.0), absf(a - (1.0 - deel) * 91.0)) < 4.4 and not rand
			if rand or kruis: t = Toren.nerf(x, y, 0.6, 7) + (1.9 if a in [0, 84] or v in [7, 211, 110] or kruis and minf(absf(a - deel * 91.0), absf(a - (1.0 - deel) * 91.0)) > 3.4 else 0.0)
			var buiten := a if x < 135 else 91 - a
			for s: int in [26, 176]: if absi(v - s) < 4 and buiten < 46 - absi(v - s) * 2: t = -9.0 - [3.4, 1.6, 1.2, 1.2, 1.0, 0.6, 0.2][v - s + 3]
			if t <= -9.0: d.zet(x, y, R.IJZER, -t - 9.0 + 0.8)
			else: d.zet(x, y, R.HOUT, t)
	for y in range(g.position.y + 2, g.end.y): for x in [134, 135]: d.zet(x, y, R.HOUT, 8.4)      # de kier tussen de deuren: daar is het donker
	for x in range(g.position.x + 2, g.end.x - 2): d.zet(x, g.end.y - 1, R.HOUT, 8.0)
	for i in 7: for x in range(g.position.x - 8, g.end.x + 8): d.tint(x, g.position.y + i, 1.3 - i * 0.18)

## Boven de deuren zit een rond luikje, met een hijsbalk.
func _luikje(d: Doek) -> void:
	for y in range(6, 42): for x in range(117, 153):
		var l := Vector2(x + 0.5 - 135.0, y + 0.5 - 24.0).length()
		if l < 13.0: d.zet(x, y, R.HOUT, (3.6 if (x - 117) % 7 == 0 else 1.6) if absf(x + 0.5 - 135.0) > 0.9 else 4.4)
		elif l < 16.6: d.zet(x, y, R.ROOM, 0.7 if l < 15.6 else 3.2)

## De lantaarn aan de muur: overdag uit, 's nachts aan.
func _lamp(d: Doek) -> void:
	var p := Vector2i(LAMP)
	d.streep(Vector2(p.x - 2, p.y - 20), Vector2(p.x - 2, p.y - 9), 2.4, R.IJZER, 3.0)
	d.streep(Vector2(p.x - 2, p.y - 20), Vector2(p.x + 10, p.y - 24), 2.4, R.IJZER, 3.0)
	d.vorm(Rect2i(p.x - 10, p.y - 12, 18, 6), R.IJZER, func(x: int, y: int) -> bool: return absi(x - p.x + 1) <= 3 + (y - p.y + 12), 2.4)
	for y in range(-6, 12): for x in range(-7, 6):
		if x in [-7, 5] or y in [-6, 11] or x == -1: d.zet(p.x + x, p.y + y, R.IJZER, 3.2)
		else: d.kleur(p.x + x, p.y + y, (Color("#FFF2B8") if Vector2(x + 1, y - 3).length() < 5.0 else Color("#FFD67E")) if avond else (Color("#DCEAF2") if x + y < 2 else Color("#B7CCDD")))

func _slot() -> Art.Plaat:
	var t := Penseel.new(44, 48)
	var ijzer := [Color("#C9CCDC"), Color("#9EA2BC"), Color("#787C9A"), Color("#575B79"), Color("#3E4159")]
	var messing := [Color("#FFE9A6"), Color("#F0C466"), Color("#CF9A48"), Color("#A47340"), Color("#74503A")]
	t.ring(22, 15, 10, 11, 4.0, ijzer, {"toon": 2})
	t.bk(6, 17, 38, 44, messing, {"toon": 2, "rond": 5})
	t.bk(9, 20, 35, 41, messing, {"toon": 1, "rond": 4, "lijn": false})
	t.ov(22, 28, 3.6, 3.6, [Color("#4A3540"), Color("#3A2A36"), Color("#2A1F2B")], {"toon": 1, "glad": true})
	t.vh([[20, 29], [24, 29], [25.5, 37], [18.5, 37]], [Color("#4A3540"), Color("#3A2A36"), Color("#2A1F2B")], {"toon": 1, "glad": true})
	return Art.Plaat.new(t.klaar(), 113, 146)

## Ondersteboven naast de deur; 1 = opgetild, schuin.
func _emmer(k: int) -> Art.Plaat:
	var t := Penseel.new(44, 44)
	var zink := [Color("#D6DAE8"), Color("#AEB4CC"), Color("#8A90AE"), Color("#6A6F8F"), Color("#50546F")]
	if k == 0:
		t.vh([[11, 12], [33, 12], [37, 36], [7, 36]], zink, {"toon": 2})
		t.ov(22, 12, 11, 3.2, zink, {"toon": 1, "glad": true})
		t.ov(22, 36, 15, 4.0, zink, {"toon": 3, "glad": true})
		for y: int in [19, 29]: t.st([[9.5, y], [34.5, y]], 1.2, zink, {"toon": 3, "lijn": false})
		t.st([[16, 15], [14, 33]], 1.6, zink, {"toon": 0, "lijn": false})
	else:
		t.vh([[8, 14], [27, 4], [40, 24], [14, 38]], zink, {"toon": 2})
		t.vh([[14, 38], [40, 24], [41, 29], [18, 41]], [zink[3], zink[4], Color("#3A3D54")], {"toon": 1})
		t.st([[14, 16], [20, 33]], 1.6, zink, {"toon": 0, "lijn": false})
	return Art.Plaat.new(t.klaar(), 222, 258 if k == 0 else 236)

func _sleutel() -> Art.Plaat:
	var t := Penseel.new(30, 16)
	var k := [Color("#FFE9A6"), Color("#F0C466"), Color("#CF9A48"), Color("#A47340"), Color("#74503A")]
	t.ring(7, 8, 5, 4, 2.4, k, {"toon": 1})
	t.st([[12, 8], [26, 8]], 2.6, k, {"toon": 2})
	t.st([[21, 8], [21, 13]], 2.4, k, {"toon": 2})
	t.st([[25, 8], [25, 12]], 2.4, k, {"toon": 2})
	return Art.Plaat.new(t.klaar(), 230, 286)

func _los(id_: String, rij_: Array, voet: int, op := {}) -> void:
	var w := voxel(M.NUL.x, voet)
	var p := pixel(w.x, w.y)
	for i in rij_.size(): platen["%s#%d" % [id_, i]] = Art.Plaat.new(rij_[i].img, rij_[i].dx - p.x, rij_[i].dy - p.y)
	dingen.append({"id": id_, "plaat": id_ + "#0", "x": w.x, "z": w.y, "y": 0, "d": op.get("diep", 0), "ver": false, "beeld": [id_ + "#0"], "ms": 300, "lus": false})
