# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles uit de werkkamer van burgemeester Reiger: het bureau, de drie voorouders, de kast met de la, de haard met de sokken, en het gordijn.
## De sok heeft dezelfde kleuren als die om de klepel (plekken/klokkamer) en die van de reiger zelf (kern/dieren/reiger.gd): oker en blauw.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const H := preload("res://plekken/telefooncel/hulp.gd")
const T := preload("res://plekken/burgemeester/texturen.gd")
const Hof := preload("res://plekken/fonteinhof/modellen.gd")
const P: Array = H.PETROL
const M: Array = H.MESSING
const NOOT: Array = T.NOOT
const WIT: Array = Palet.WITHOUT
const MARMER := [Color("#FFFAF1"), Color("#F1E8DF"), Color("#DDD0CB"), Color("#BFB0B2")]
const OKER := [Color("#FFDC96"), Color("#F0B955"), Color("#D39B4B"), Color("#A97742")]
const BLAUW := [Color("#93B6E6"), Color("#5F8FD0"), Color("#4873AE"), Color("#395A8A")]
const VEER := [Color("#B9C8E0"), Color("#93A6C6"), Color("#7388AE"), Color("#586C92")]
const INKT := Color("#39415F")

static func tabel() -> Dictionary:
	return {"bureau": bureau, "kast": kast, "la": la, "portret": portret, "haard": haard, "vuur": vuur, "sokken": sokken, "gordijn": gordijn, "stempel": stempel, "wetboek": wetboek,
		"papier": papier, "potloden": potloden, "inktpot": inktpot, "viskom": viskom, "pendule": pendule, "kandelaar": kandelaar, "bolboom": bolboom, "koord": koord, "zon": zon, "niets": H.niets}

# ------------------------------------------------------------------ het bureau

static func bureau(_p := {}) -> Array:
	var v: Array = []
	const B := 32
	const D := 17
	Vorm.bx(v, 1, 0, 1, B - 2, 2, D - 2, NOOT[4])
	Vorm.bx(v, 1, 2, 1, B - 2, 12, D - 2, NOOT[3])
	for x in B - 2:                                                            # de voorkant: drie gelijke panelen met een gouden lijn
		for y in range(2, 14):
			var i := posmod(x, 10)
			var k: Color = NOOT[3]
			if i in [0, 9] or y in [2, 13]: k = NOOT[2]
			elif i in [1, 8] or y in [3, 12]: k = M[3]
			v.append({"x": x + 1, "y": y, "z": D - 1, "k": k})
	for z in D - 2:
		for y in range(2, 14):
			var k: Color = NOOT[2]
			if z in [0, D - 3] or y in [2, 13]: k = NOOT[1]
			elif z in [1, D - 4] or y in [3, 12]: k = M[2]
			v.append({"x": B - 1, "y": y, "z": z + 1, "k": k})
	Vorm.bx(v, 0, 14, 0, B + 1, 2, D + 1, NOOT[1])
	for x in range(2, B - 1): for z in range(2, D - 1): v.append({"x": x, "y": 15, "z": z, "k": M[2] if x in [2, B - 2] or z in [2, D - 2] else H.GROEN[2]})
	return v

static func wetboek(_p := {}) -> Array:
	var v: Array = []
	var C := [Color("#9E5560"), Color("#84444F"), Color("#6A3743")]
	Vorm.bx(v, 0, 0, 0, 12, 1, 10, C[1])
	Vorm.bx(v, 1, 1, 1, 11, 4, 8, Color("#F6EBD3"))
	for y: int in [2, 4]: Vorm.bx(v, 1, y, 1, 11, 1, 8, Color("#E5D5B5"))
	Vorm.bx(v, 0, 1, 0, 1, 4, 10, C[2])
	Vorm.bx(v, 0, 5, 0, 12, 1, 10, C[0])
	for x: int in [0, 11]: for z: int in [0, 9]: v.append({"x": x, "y": 5, "z": z, "k": M[1]})
	for x in range(3, 9): for z in range(3, 7): v.append({"x": x, "y": 5, "z": z, "k": M[1] if x in [3, 8] or z in [3, 6] else C[1]})
	Vorm.bx(v, 12, 2, 4, 1, 1, 2, BLAUW[1])
	Vorm.bx(v, 12, 1, 4, 1, 1, 2, BLAUW[1])
	return v

## Een vel papier, precies recht, om op te stempelen.
static func papier(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 11, 1, 9, WIT[0])
	for z in range(1, 7, 2): Vorm.bx(v, 1, 0, z, 7 if z < 5 else 4, 1, 1, Color("#D5CFD8"))
	return v

## De stempel. beeld 0 staat hij naast het papier, 1 drukt hij erop, met een rode kring.
static func stempel(p := {}) -> Array:
	var v: Array = []
	var neer := int(p.get("beeld", 0)) == 1
	var x := 0
	var z := 0
	if neer:
		x = -8
		z = 3
		for i in range(-3, 5): for j in range(-3, 4): if absf(Vector2(i - 0.5, j).length() - 3.3) < 0.7: v.append({"x": x + i, "y": 0, "z": z + j, "k": H.KORAAL[2]})
	Vorm.cil(v, x, 0 + int(neer), z, 2.3, 2, M[2])
	Vorm.cil(v, x, 2 + int(neer), z, 1.1, 2 - int(neer), NOOT[2])
	Vorm.ell(v, x, 6.0, z, 1.9, 2.3, 1.9, NOOT[1], {"e": 2.1, "ymin": 3})
	return v

static func potloden(_p := {}) -> Array:
	var v: Array = []
	for i in 5:
		var k: Color = [H.KORAAL[2], M[1], H.GROEN[1], BLAUW[1], Palet.LILA[3]][i]
		Vorm.bx(v, 0, 0, i, 8 - i, 1, 1, k)
		v.append({"x": 8 - i, "y": 0, "z": i, "k": H.CREME[2]})
	return v

static func inktpot(_p := {}) -> Art.Plaat:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 2.3, 3, INKT)
	Vorm.cil(v, 0, 3, 0, 1.3, 1, M[2])
	var t := Penseel.new(20, 34)
	t.vh([[7, 30], [9, 16], [15, 3], [16.4, 10], [12, 22]], [Color("#FFFDF6"), Color("#EDE8EE"), Color("#CFC8D6")], {"toon": 1})
	t.st([[7, 31], [14, 7]], 1.0, [Color("#B9B0C4")], {"toon": 0, "glad": true, "lijn": false})
	return H.samen([[Art.bak(v), 0, 0], [Art.Plaat.new(t.klaar(), -7, -38), 0, 0]])

# ------------------------------------------------------------------ de voorouders

## Een voorouder op een been, in een gouden lijst. nr 0 met een hoge hoed, 1 met een pruik, 2 met een plooikraag en een kroon. beeld 1: hij heeft zich omgedraaid.
static func portret(p := {}) -> Art.Plaat:
	var nr: int = p.get("nr", 0)
	var t := Penseel.new(28, 48)
	var vast := {"toon": 0, "glad": true, "lijn": false}
	t.bk(0, 0, 28, 48, M, {"toon": 2})
	t.bk(1.5, 1.5, 26.5, 46.5, M, {"toon": 0, "glad": true, "lijn": false})
	t.bk(3, 3, 25, 45, [NOOT[4]], vast)
	var grond_: Color = [Color("#6F8F84"), Color("#8C7BA0"), Color("#B08A5E")][nr]
	t.bk(4, 4, 24, 44, [grond_], vast)
	t.ov(14, 18, 8.0, 11.0, [grond_.lightened(0.16)], vast)
	t.bk(4, 38.4, 24, 44, [grond_.darkened(0.22)], vast)
	for q: Array in [[1.5, 1.5], [26.5, 1.5], [1.5, 46.5], [26.5, 46.5]]: t.ov(q[0], q[1], 2.4, 2.4, M, {"toon": 1})
	var r := Penseel.new(28, 48)                                                # de reiger apart: dan kan hij zich omdraaien
	r.st([[15, 31], [15, 40.4]], 1.5, [OKER[2]], vast)
	r.st([[12.4, 40.6], [18.2, 40.6]], 1.3, [OKER[2]], vast)
	r.st([[11.6, 31], [14.6, 34], [12.2, 36]], 1.2, [OKER[3]], vast)
	r.vh([[5.4, 32], [5.8, 35.6], [13, 31], [10, 26]], VEER, {"toon": 2, "glad": true})
	r.ov(12.6, 27.8, 6.4, 4.5, VEER, {"bol": true, "hoek": -24})
	r.st([[7.4, 30.6], [14, 28.2]], 1.0, [INKT], vast)
	var wit := [Color("#FFFFFF"), Color("#F0EEF2"), Color("#D6D5E0")]
	r.slinger([[16.8, 25.6], [18.8, 21.6], [15.6, 17.6], [17.4, 12.6]], 3.0, wit, {"toon": 1, "glad": true})
	r.ov(17.8, 11.4, 3.0, 2.5, wit, {"toon": 0, "glad": true})
	r.vh([[20.0, 10.0], [24.0, 12.4], [20.0, 13.2]], OKER, {"toon": 1, "glad": true})
	r.st([[16.6, 9.8], [11.0, 8.4]], 1.5, [INKT], vast)
	r.stip([[18, 11], [19, 11]], INKT)
	match nr:
		0:
			r.bk(14.6, 4.0, 20.6, 9.0, [Color("#4A4560")], vast)
			r.st([[13.0, 9.2], [22.2, 9.2]], 1.6, [Color("#3B3750")], vast)
			r.st([[14.6, 7.6], [20.6, 7.6]], 1.2, [H.KORAAL[2]], vast)
		1:
			for q: Array in [[14.6, 8.4], [18, 7.4], [13.6, 11.6], [14.0, 15.0], [20.6, 8.4]]: r.ov(q[0], q[1], 2.3, 2.1, [Color("#FFFDF6"), Color("#EFE8EE"), Color("#CFC6D6")], {"toon": 1, "glad": true})
		2:
			r.ov(17.0, 16.6, 5.0, 2.1, [Color("#FFFDF6"), Color("#EFE8EE")], {"toon": 0})
			for i in 4: r.stip([[13 + i * 2, 17]], Color("#CFC6D6"))
			r.vh([[14.6, 9.4], [15.4, 5.6], [17.2, 8.0], [18.4, 4.8], [19.6, 8.0], [21.2, 5.6], [21.4, 9.4]], [M[1]], vast)
	var img := t.klaar(false)
	var fig := r.klaar(false)
	if int(p.get("beeld", 0)) == 1: fig.flip_x()
	img.blend_rect(fig, Rect2i(0, 0, 28, 48), Vector2i.ZERO)
	return H.op_wand("x", img, 1.0)

# ------------------------------------------------------------------ de kast met de la

const KL := 38
## Een lage kast langs de linker wand (voorkant naar +x), met twee deurtjes, en in het midden de la.
static func kast(_p := {}) -> Array:
	var v: Array = []
	const D := 12
	const HO := 19
	for z: int in [1, KL - 4]: for x: int in [1, D - 4]: Vorm.bx(v, x, 0, z, 3, 2, 3, NOOT[4])
	Vorm.bx(v, 0, 2, 0, D, HO - 2, KL, NOOT[3])
	for z in KL:
		for y in range(2, HO):
			var i := z if z < 12 else (z - 26 if z >= 26 else -1)
			var k: Color = NOOT[2]
			if i >= 0:
				if i in [0, 11] or y in [2, HO - 1]: k = NOOT[2]
				elif i in [1, 10] or y in [3, HO - 2]: k = M[2] if i == 10 or y == 3 else M[3]
				else: k = NOOT[1]
			elif y < 11: k = NOOT[1] if y > 3 and y < 10 and z > 13 and z < 24 else NOOT[2]
			else: k = NOOT[4]                                                     # hier zit de la
			v.append({"x": D, "y": y, "z": z, "k": k})
	for z: int in [9, 28]: Vorm.bx(v, D + 1, 9, z, 1, 3, 1, M[1])
	Vorm.bx(v, 0, HO, -1, D + 2, 2, KL + 2, MARMER[1])
	for z in KL + 2: v.append({"x": D + 1, "y": HO, "z": z - 1, "k": MARMER[2]})
	return v

## De la in het midden van de kast. beeld 0 dicht, 1 open: er hangt een sok uit.
static func la(p := {}) -> Art.Plaat:
	var v: Array = []
	var uit := 9 if int(p.get("beeld", 0)) == 1 else 0
	if uit > 0:
		Vorm.bx(v, 0, 0, 0, uit, 1, 13, NOOT[3])
		for z: int in [0, 12]: Vorm.bx(v, 0, 0, z, uit, 5, 1, NOOT[2])
		Vorm.bx(v, 0, 1, 1, uit, 1, 11, Color("#6B4A44"))
	for z in 13:
		for y in 7: v.append({"x": uit, "y": y, "z": z, "k": NOOT[1] if z in [0, 12] or y in [0, 6] else (M[3] if z in [1, 11] or y in [1, 5] else NOOT[0])})
	Vorm.bx(v, uit + 1, 3, 5, 1, 1, 3, M[1])
	if uit == 0: return Art.bak(v)
	var t := Penseel.new(26, 44)
	_sok(t, [[17, 5], [10, 5.5], [8, 12], [7.6, 20], [7.6, 27]], [[7.8, 29], [14, 33.6]])
	return H.samen([[Art.bak(v), 0, 0], [Art.Plaat.new(t.klaar(), 0, 0), 2, -6]])

## Een lange gestreepte sok langs een lijn, met een blauwe hiel en teen. `voet`: van de hiel naar de teen. De strepen lopen mee met het been.
static func _sok(t: Penseel, been: Array, voet: Array) -> void:
	var lijn: Array = been + voet
	var c := Curve2D.new()
	for i in lijn.size():
		var voor := Vector2(lijn[maxi(0, i - 1)][0], lijn[maxi(0, i - 1)][1])
		var na := Vector2(lijn[mini(lijn.size() - 1, i + 1)][0], lijn[mini(lijn.size() - 1, i + 1)][1])
		c.add_point(Vector2(lijn[i][0], lijn[i][1]), (voor - na) / 6.0, (na - voor) / 6.0)
	var lang := c.get_baked_length()
	var hiel := Vector2(voet[0][0], voet[0][1])
	t.slinger(lijn, 6.6, OKER, {"toon": 1})
	var vak := Rect2(hiel, Vector2.ZERO)
	for q in lijn: vak = vak.expand(Vector2(q[0], q[1]))
	t.verf(Rect2i(vak.grow(5.0)), func(x: int, y: int, k: Color) -> Color:
		var m := Vector2(x + 0.5, y + 0.5)
		if c.get_closest_point(m).distance_to(m) > 3.6: return k
		var l := c.get_closest_offset(m)
		var licht := 0 if k == OKER[0] else (2 if k == OKER[2] else 1)
		if l > lang - 3.4 or m.distance_to(hiel + Vector2(-1.4, 1.6)) < 3.0: return BLAUW[licht]
		return BLAUW[licht] if int(l / 3.2) % 2 == 1 else OKER[licht])

# ------------------------------------------------------------------ op de kast

## Een viskom. Bij een reiger op kantoor is dat geen rustige baan. beeld 0 tot 3: hij zwemt, 4: hij ziet je en verstopt zich achter het plantje.
static func viskom(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(32, 30)
	var g := [Color("#F2FBFA"), Color("#CFE9EC"), Color("#A9D5DF"), Color("#84B9C9")]
	t.ov(16, 27.6, 9, 2.4, NOOT, {"toon": 1})
	t.ov(16, 15, 13.4, 12.6, g, {"toon": 2, "glad": true})
	t.ov(16, 16.4, 12.2, 10.6, [Color("#8CCBD9")], {"toon": 0, "glad": true, "lijn": false})
	t.ov(16, 8.6, 10.4, 2.4, [Color("#BDE5EA")], {"toon": 0, "glad": true, "lijn": false})
	t.ov(16, 24.4, 8.6, 2.4, [H.CREME[3]], {"toon": 0, "glad": true, "lijn": false})
	var vis := func(x: float, y: float, s: float) -> void:
		t.vh([[x - s * 3.4, y], [x - s * 7.4, y - 3], [x - s * 7.4, y + 3]], [Color("#F4A25E")], {"toon": 0, "glad": true, "lijn": false})
		t.ov(x, y, 4.6, 3.1, [Color("#FFC58A"), Color("#F08B4C"), Color("#D56F3E")], {"toon": 1, "glad": true})
		t.stip([[int(x + s * 2.0), int(y - 1)]], Color("#FFFFFF"))
		t.stip([[int(x + s * 3.0), int(y - 1)]], H.OOG)
	if k < 4: vis.call([13.0, 17.0, 19.0, 15.0][k], [16.0, 14.6, 16.4, 17.6][k], [1.0, 1.0, -1.0, -1.0][k])
	else: vis.call(21.5, 18.5, -1.0)
	for i in 4: t.slinger([[21 + i * 1.6, 24], [20.4 + i * 2.0 + (k % 2), 18], [21.6 + i * 1.8, 10.5 + i % 2 * 2]], 1.6, [[H.GROEN[1]], [H.GROEN[2]]][i % 2], {"toon": 0, "glad": true, "lijn": false})
	t.ov(16, 4.0, 9.0, 1.9, g, {"toon": 1, "glad": true})
	for y in range(9, 17): t.stip([[6 - int(y > 12), y], [7 - int(y > 12), y]], Color("#FFFFFF"))
	return Art.Plaat.new(t.klaar(), -16, -28)

static func kandelaar(p := {}) -> Art.Plaat:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 1.9, 1, M[2])
	Vorm.bx(v, 0, 1, 0, 1, 4, 1, M[1])
	Vorm.cil(v, 0, 5, 0, 1.3, 1, M[2])
	Vorm.bx(v, 0, 6, 0, 1, 5, 1, WIT[0])
	if p.get("nacht", false): Vorm.bx(v, 0, 11, 0, 1, 2, 1, Palet.LICHT)
	return Art.bak(v)

static func pendule(_p := {}) -> Art.Plaat:
	var t := Penseel.new(24, 28)
	t.bk(2, 23, 22, 27, MARMER, {"toon": 2})
	t.bk(4, 10, 20, 24, M, {"toon": 2, "rond": 2})
	t.ov(12, 11, 9, 9, M, {"toon": 1})
	t.ov(12, 11, 6.8, 6.8, [Color("#FFFDF6")], {"toon": 0, "glad": true, "lijn": false})
	t.st([[12, 11], [12, 6]], 1.3, [H.OOG], {"toon": 0, "glad": true, "lijn": false})
	t.st([[12, 11], [12.6, 7.4]], 1.3, [H.OOG], {"toon": 0, "glad": true, "lijn": false})
	t.ov(12, 1.8, 2.0, 1.6, M, {"toon": 1})
	return H.op_wand("z", t.klaar(false), 1.5)

# ------------------------------------------------------------------ de haard

const HB := 28
const HH := 28                   ## hoe hoog de schoorsteenmantel is; boven de opening blijft een brede witte band over waar de sokken voor hangen
## Een marmeren haard aan de rechter wand (voorkant naar +z). De opening is 16 breed en 15 hoog.
static func haard(_p := {}) -> Array:
	var v: Array = []
	const D := 6
	for x in HB:
		for y in HH:
			var open := x >= 6 and x < 22 and y < 15 and not (y > 12 and (x < 8 or x > 19))
			if open:
				v.append({"x": x, "y": y, "z": 0, "k": Color("#4B3A40") if (x + y * 2) % 7 else Color("#5B464A")})
				continue
			for z in D + 1:
				if z < D and x > 0 and x < HB - 1 and not ((x in [5, 22] and y < 15) or y == 15 or (y in [13, 14] and x in [6, 7, 20, 21])): continue
				var k: Color = MARMER[1]
				if x in [1, 4, 23, 26] and y > 2 and y < HH - 2: k = MARMER[2]
				elif y > 16 and y < HH - 2 and x > 6 and x < 21: k = MARMER[2] if y in [17, HH - 3] or x in [7, 20] else MARMER[0]
				elif Ruis.vlek(x * 1.0, y * 2.0, 5.0, 4) > 0.72: k = MARMER[0]
				v.append({"x": x, "y": y, "z": z, "k": k})
	Vorm.bx(v, -1, 0, 0, HB + 2, 2, D + 2, MARMER[2])
	for x in range(6, 22): for z in D + 2: v.append({"x": x, "y": 1, "z": z, "k": Color("#6A5557")})
	Vorm.bx(v, -2, HH, 0, HB + 4, 2, D + 3, MARMER[0])
	Vorm.bx(v, -1, HH - 1, 0, HB + 2, 1, D + 2, MARMER[2])
	return v

## Het vuur in de haard. 4 beeldjes.
static func vuur(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(32, 28)
	var vast := {"toon": 0, "glad": true, "lijn": false}
	for q: Array in [[4, 25.4, 28, 22.6], [5, 22.4, 27, 25.6]]: t.st([[q[0], q[1]], [q[2], q[3]]], 3.6, [Color("#8A5F4C"), Color("#6F4B42"), Color("#583B38")], {"toon": 1})
	for laag in 3:
		var kl: Color = [Palet.VUUR, Palet.LICHT_D, Palet.LICHT][laag]
		for i in 6 - laag:
			var x := 6.0 + laag * 2.2 + i * (4.0 - laag * 0.1)
			var hoog: float = [12.0, 17.0, 14.0, 20.0, 15.0, 11.0][(i + k * 2) % 6] * [1.0, 0.66, 0.38][laag]
			var zwaai: float = [-1.5, 0.8, 1.6, -0.6][(i + k) % 4]
			t.vh([[x - 2.9 + laag * 0.5, 24], [x - 2.2, 24 - hoog * 0.45], [x + zwaai, 24 - hoog], [x + 2.2, 24 - hoog * 0.4], [x + 2.9 - laag * 0.5, 24]], [kl], vast)
	return H.op_wand("z", t.klaar(false), 0.0, false)

## Gestreepte sokken aan een lijntje voor het vuur. beeld 1: ze wapperen even.
static func sokken(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(68, 46)
	t.slinger([[2, 4], [34, 8], [66, 4]], 1.4, [H.CREME[2]], {"toon": 0, "glad": true})
	for i in 3:
		var x := 13.0 + i * 19.0
		var y := 6.2 + (1.4 if i == 1 else 0.0)
		var w := (2.2 if i % 2 == 0 else -2.2) if k == 1 else 0.0
		_sok(t, [[x, y], [x + w * 0.4, y + 8], [x + w, y + 15]], [[x + w, y + 16.6], [x + w + 6.4, y + 20.4]])
		for d: float in [-2.2, 2.2]: t.bk(x + d - 0.9, y - 3.4, x + d + 0.9, y + 2.6, H.HONING, {"toon": 1, "glad": true})
	return H.op_wand("z", t.klaar(false), 0.0)

# ------------------------------------------------------------------ het raam

## Zware gordijnen aan een messing roede. beeld 0 dicht, 1 open en opgebonden.
static func gordijn(p := {}) -> Art.Plaat:
	var open := int(p.get("beeld", 0)) == 1
	const B := 27.0
	const HO := 53.0
	return H.wand("z", Rect2(-1, 0, B + 2, HO + 2), func(u: float, v: float):
		if v > HO - 2.0 and v < HO: return M[1] if v > HO - 1.0 else M[3]
		for e: float in [-0.2, B + 0.2]: if Vector2(u - e, v - HO + 1.0).length() < 1.4: return M[1]
		if u < 0.0 or u > B or v > HO - 1.0: return null
		if v > HO - 9.0:                                                         # de val erboven, met franje
			var boog := 1.6 * absf(sin(u / B * PI * 3.0))
			if v < HO - 8.6 + boog * 1.1: return null
			if v < HO - 7.4 + boog * 1.1: return M[1] if int(u * 2.0) % 2 else M[2]
			var q := fposmod(u, 4.5) / 4.5
			return P[1] if q > 0.66 else (P[3] if q < 0.24 else P[2])
		var kant := u if u < B / 2.0 else B - u
		if open:
			var br := 7.6 - 3.4 * exp(-pow((v - 17.0) / 7.0, 2.0)) + (1.4 if v < 8.0 else 0.0)
			if kant > br: return null
			if absf(v - 17.0) < 0.9: return M[1] if v > 17.0 else M[2]
			if v < 17.0 and v > 12.0 and absf(kant - br + 1.0) < 0.6: return M[1]
			var f := fposmod(kant / br * 3.4 + 0.1, 1.0)
			if v < 1.4: return M[2]
			return (P[1] if f > 0.62 else (P[4] if f < 0.20 else P[2])) if u > B / 2.0 else (P[1] if f < 0.34 else (P[4] if f > 0.82 else P[2]))
		if v < 1.4: return M[2]
		if absf(u - B / 2.0) < 0.4: return P[4]
		var f := fposmod(u / 2.9 + 0.25 * sin(v * 0.06), 1.0)
		return P[1] if f > 0.66 else (P[4] if f < 0.18 else (P[3] if f < 0.34 else P[2])), 1.5)

## Het zonlicht door het open gordijn, als losse plaat: gaat het gordijn dicht, dan moet dit weg.
static func zon(_p := {}) -> Art.Plaat:
	var img := H.doek(190, 150)
	for py in 150:
		for px in 190:
			var x := px - 170
			var y := py - 20
			var g := Vector2((y + x / 2.0) / 2.0, (y - x / 2.0) / 2.0)                 # voxels vanaf het punt onder het raam (0, 0)
			var q := Vector2(g.x + 0.10 * g.y, g.y / 1.45)
			if q.x < 0.0 or q.x > 15.0 or q.y < 9.0 or q.y > 45.0: continue
			var roede := absf(q.x - 7.5) < 0.5 or absf(q.y - 21.0) < 0.5 or absf(q.y - 33.0) < 0.5
			if not roede: img.set_pixel(px, py, Color("#FFE9B0", 0.40))
			elif (px + py) % 2: img.set_pixel(px, py, Color("#FFE9B0", 0.18))
	return Art.Plaat.new(img, -170, -20)

## Een boompje in de vorm van een bol, in een witte bak. Er zijn er twee, en ze zijn precies gelijk.
static func bolboom(_p := {}) -> Art.Plaat:
	var v: Array = []
	Vorm.bx(v, -4, 0, -4, 9, 7, 9, MARMER[1])
	Vorm.bx(v, -5, 6, -5, 11, 2, 11, MARMER[0])
	Vorm.bx(v, -5, 0, -5, 11, 1, 11, MARMER[2])
	Vorm.bx(v, -3, 7, -3, 7, 1, 7, Palet.AARDE[4])
	Vorm.bx(v, 0, 8, 0, 1, 10, 1, NOOT[2])
	var img := H.doek(44, 44)
	Hof.loof(img, [[22, 22, 17, 16.5]], 31, {"stap": 3.6, "toon": 0.5, "rij": [Color("#C5DA8C"), Color("#A4C57C"), Color("#85AF70"), Color("#6B996A"), Color("#568366"), Color("#467160"), Color("#3B6058")]})
	return H.samen([[Art.bak(v), 0, 0], [Art.Plaat.new(H.omlijn(img), -21, -64), 0, 0]])

## Vooraan: een koperen paaltje met een fluwelen koord, zodat bezoek niet te dichtbij komt. `om`: het koord gaat naar links in plaats van naar rechts.
static func koord(p := {}) -> Art.Plaat:
	var t := Penseel.new(70, 64)
	var W := [Color("#C77A7C"), Color("#A95E63"), Color("#8C4B55"), Color("#6F3B47")]
	t.slinger([[20, 16], [38, 32], [68, 30]], 5.4, W, {"toon": 1})
	for i in 9: t.st([[22 + i * 5.2, 17 + i * 2.6 + (i % 2)], [24.5 + i * 5.2, 20 + i * 2.2]], 1.0, [W[2]], {"toon": 0, "glad": true, "lijn": false, "op": true})
	t.ov(15, 58, 11, 4.6, M, {"toon": 2})
	t.ov(15, 56.4, 8, 3.2, M, {"toon": 1, "glad": true, "lijn": false})
	t.bk(13, 14, 17, 57, M, {"toon": 2})
	t.bk(11.6, 13, 18.4, 18, M, {"toon": 2, "rond": 1})
	t.ov(15, 8.6, 5.2, 5.2, M, {"bol": true})
	var img := t.klaar()
	if p.get("om", false): img.flip_x()
	return Art.Plaat.new(img, -55 if p.get("om", false) else -15, -58)
