# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de tuin van Das staat: het schuurtje, het hekje, de rand van de vijver, het bloembed, en de doos die er groeit. Plat getekende dingen staan in plat.gd.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Natuur := preload("res://voorwerpen/natuur.gd")
const Erf := preload("res://voorwerpen/erf.gd")
const Plat := preload("res://plekken/dorpstuin/plat.gd")
const Plaatwerk := preload("res://plekken/dashuis/plaatwerk.gd")

const HOUT: Array = Palet.HOUT
const WIT: Array = Palet.WITHOUT
const DONKER := Color("#4F4254")
const VERF := [Color("#A8CBE6"), Color("#7FAED6"), Color("#6595C2"), Color("#4F7AA8")]      ## het blauw van de deur van Das
const IJZER := [Color("#8E889C"), Color("#6F6A82"), Color("#57536C")]

static func tabel() -> Dictionary:
	return {"schuurtje": schuurtje, "schuurdeur": schuurdeur, "hekje": hekje, "steenrand": steenrand, "perk": perk, "doos": doos, "regenton": regenton,
		"molshoop": molshoop, "lelieblad": lelieblad, "vogeltje": vogeltje,
		"roos": Plat.roos, "bloem": Plat.bloem, "boem": Plat.boem, "vis": Plat.vis, "kringen": Plat.kringen, "muts": Plat.muts, "maan": Plat.maan, "haan": Plat.haan, "vuurvlieg": Plat.vuurvlieg, "gieter": Plat.gieter}

# ------------------------------------------------------------------ het schuurtje

const SX := 11
const SZ := 13
const SH := 22

static func _plank(a: int, y: int, zaad: int) -> Color:
	var nr := floori((a + 60) / 4.0)
	if posmod(a + 60, 4) == 0: return HOUT[5]
	var t := Ruis.punt(nr, 2, zaad)
	var c: Color = HOUT[3].lerp(HOUT[4], t * 0.9)
	if Ruis.punt(a, y >> 2, zaad + 1) < 0.14: c = c.lerp(HOUT[5], 0.4)
	return c.lerp(Palet.MOS[4], 0.30) if y < 3 + Ruis.heel(a >> 1, 1, zaad) % 3 else c

## Een schuurtje van planken met een rood pannendak vol mos. De deur (en wie daarachter zit) is een los ding.
static func schuurtje(_p := {}) -> Array:
	var v: Array = []
	for y in SH:
		for z in range(-SZ, SZ + 1):
			if z >= -7 and z <= 5 and y < 19: v.append({"x": SX - 3, "y": y, "z": z, "k": DONKER})
			else: v.append({"x": SX, "y": y, "z": z, "k": _plank(z, y, 3)})
		for x in range(-SX, SX): v.append({"x": x, "y": y, "z": SZ, "k": _plank(x + 40, y, 5)})
		if y < 19: for x in range(SX - 2, SX): v.append({"x": x, "y": y, "z": -8, "k": HOUT[5]})
	for x in range(SX - 2, SX + 1): for z in range(-7, 6): v.append({"x": x, "y": 0, "z": z, "k": HOUT[5]})
	for j in SZ + 1: for z in range(-SZ + j, SZ - j + 1): v.append({"x": SX, "y": SH + j, "z": z, "k": _plank(z, SH + j, 3)})
	# een wit kozijn om de deur, en een rond raampje in de punt
	for y in 20:
		for z in [-8, 6]: v.append({"x": SX + 1, "y": y, "z": z, "k": WIT[1]})
	for z in range(-8, 7): v.append({"x": SX + 1, "y": 19, "z": z, "k": WIT[0]})
	for y in range(-4, 5):
		for z in range(-4, 5):
			var d := Vector2(y, z).length()
			if d < 4.3: v.append({"x": SX + 1, "y": 26 + y, "z": z, "k": WIT[0] if d > 2.9 or y == 0 or z == 0 else Palet.LICHT})
	# het dak
	for k in SZ + 5:
		for x in range(-SX - 3, SX + 4):
			var y := SH + SZ + 2 - k
			var mos := Ruis.wolk(x + 30, k * 1.6, 8.0, 7)
			var c: Color = Palet.DAKPAN[3] if k % 3 == 2 else Palet.DAKPAN[1 + Ruis.heel(x / 3 + 20 + (k / 3 & 1), k / 3, 2) % 2]
			if mos > 0.62: c = Palet.MOS[2 if k % 3 < 2 else 3]
			if x >= SX + 2: c = WIT[1] if x == SX + 3 else WIT[2]
			for z: int in [k, -k]:
				v.append({"x": x, "y": y, "z": z, "k": c})
				v.append({"x": x, "y": y - 1, "z": z, "k": c if x < SX + 2 else WIT[2]})
	Vorm.bx(v, -SX - 3, SH + SZ + 2, -1, SX * 2 + 7, 1, 3, Palet.DAKPAN[3])
	# een lampje naast de deur
	Vorm.bx(v, SX + 1, 18, -11, 3, 1, 1, IJZER[2])
	Vorm.bx(v, SX + 2, 13, -12, 3, 4, 3, Palet.LICHT)
	Vorm.bx(v, SX + 2, 17, -12, 3, 1, 3, IJZER[1])
	Vorm.bx(v, SX + 2, 12, -12, 3, 1, 3, IJZER[1])
	# een bezem en een hark tegen de zijkant
	Vorm.tak(v, Vector3(-5, 0, SZ + 4), Vector3(-5, 19, SZ + 1), 0.4, HOUT[2])
	Vorm.bx(v, -8, 18, SZ + 1, 7, 2, 1, IJZER[0])
	return v

## De deur van het schuurtje. 0 dicht, 1 op een kier met twee ogen, 2 er zijn er meer, 3 wijd open: het licht gaat aan en ze schrikken van jou.
static func schuurdeur(p := {}):
	var v: Array = []
	var k := int(p.get("beeld", 0))
	if k >= 1: for y in 19: for z in range(-7, 6): v.append({"x": -2, "y": y, "z": z, "k": Palet.LICHT_D if k == 3 else DONKER})
	for a in 13:
		for y in 19:
			var c: Color = VERF[1] if (a / 3) % 2 else VERF[1].lerp(VERF[2], 0.5)
			if a % 3 == 2: c = VERF[2]
			if a == 0 or a == 12 or y in [0, 18]: c = VERF[3]
			if y in [4, 5, 13, 14]: c = IJZER[1] if y in [5, 14] and a < 9 else (IJZER[2] if a < 9 else c)
			var voor: int = 1 if y in [4, 5, 13, 14] and a < 9 else 0
			if a == 10 and y in [9, 10]:
				c = Palet.GEEL[2]
				voor = 2
			match k:                                                # het scharnier zit rechts
				0: v.append({"x": voor, "y": y, "z": a - 7, "k": c})
				1: v.append({"x": roundi(a * 0.45) + voor, "y": y, "z": roundi(a * 0.86) - 7, "k": c})
				2: v.append({"x": roundi(a * 0.84) + voor, "y": y, "z": roundi(a * 0.50) - 7, "k": c})
				3: v.append({"x": a, "y": y, "z": -8 + voor, "k": c})
	if k == 0: return v
	var l: Array = [[Art.bak(v), 0, 0]]
	var ogen := func(x: int, y: int) -> Array: return [Teken.vel(["ww.ww", "wk.wk"], {"w": Color("#FFF6CC"), "k": Color("#8D7B6C")}), x, y]
	match k:
		1: l += [ogen.call(-6, -16)]
		2: l += [ogen.call(-6, -16), ogen.call(-1, -25), ogen.call(-7, -5)]
		3: l += [[Plaatwerk.muis(2), 5, -14], [Plaatwerk.mol(), -1, -2]]
	return Plaatwerk.stapel(l)

# ------------------------------------------------------------------ hek, vijver, bloembed

## Een wit hekje. lang, om (true: langs z). Ronde latten om en om iets hoger.
static func hekje(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 24)
	for a in lang:
		for y in [4, 9]: Vorm.bx(v, a, y, 0, 1, 1, 1, WIT[2])
	for a in range(0, lang, 4):
		var h := 12 + (a / 4) % 2
		if a % 24 == 0: Vorm.bx(v, a, 0, -1, 2, 15, 2, WIT[1])
		else:
			Vorm.bx(v, a, 1, 1, 2, h - 1, 1, WIT[0])
			Vorm.bx(v, a, h, 1, 1, 1, 1, WIT[1])
	return Vorm.draai(v) if p.get("om", false) else v

## De rand van ronde keien om de vijver.
static func steenrand(p := {}) -> Array:
	var v: Array = []
	var r: float = p.get("straal", 21.0)
	var n := 30
	for i in n:
		var h := TAU * i / n
		var w := Ruis.punt(i, 1, 4)
		var m := Vector2(cos(h), sin(h)) * (r + 1.4 + w * 0.8)
		var k: Color = [Palet.STEEN[1], Palet.STEEN[2], Palet.ROTS[1], Palet.ROTS[2], Palet.STEEN[2]][Ruis.heel(i, 2, 4) % 5]
		var van := v.size()
		Vorm.ell(v, m.x, 0.2 + w, m.y, 2.6 + w * 0.8, 2.3 + w, 2.6 + (1.0 - w) * 0.8, k, {"e": 2.3, "ymin": -3})
		if Ruis.punt(i, 3, 4) < 0.3: for j in range(van, v.size()): if v[j]["y"] >= 1: v[j]["k"] = Palet.MOS[2]
	return v

## Het bloembed: een lage rand van planken met donkere aarde erin. b (langs x), d (langs z).
static func perk(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("b", 34)
	var d: int = p.get("d", 14)
	for x in b:
		for z in d:
			var rand := x in [0, b - 1] or z in [0, d - 1]
			for y in (4 if rand else 3):
				if not rand and y < 2: continue
				v.append({"x": x - b / 2, "y": y, "z": z - d / 2, "k": (HOUT[2] if y == 3 else HOUT[3]) if rand else [Palet.AARDE[4], Palet.AARDE[3], Palet.AARDE[4], Palet.AARDE[5]][Ruis.heel(x >> 1, z, 3) % 4]})
	for q in [[0, d - 1], [b - 1, d - 1], [b - 1, 0]]: Vorm.bx(v, int(q[0]) - b / 2 - (1 if q[0] else 0), 0, int(q[1]) - d / 2 - (1 if q[1] else 0), 2, 5, 2, HOUT[4])
	return v

## Een kartonnen doos die groeit: op een steel, met blaadjes, en zijn kleppen open als een bloem.
static func doos(_p := {}) -> Art.Plaat:
	var v: Array = []
	const K := [Color("#F0D2A2"), Color("#DFB883"), Color("#CBA06C"), Color("#B0855A")]
	const Y := 14
	for x in range(-6, 7):
		for y in 10:
			for z in range(-5, 6):
				if absi(x) < 6 and absi(z) < 5 and y > 0: continue
				var c: Color = K[1] if y > 1 else K[2]
				if absi(z) < 2 and x in [-6, 6]: c = K[0]                     # plakband
				v.append({"x": x, "y": Y + y, "z": z, "k": c})
	for x in range(-5, 6): for z in range(-4, 5): v.append({"x": x, "y": Y + 1, "z": z, "k": K[3]})
	for i in 4:                                                            # vier kleppen, half open
		for x in range(-6, 7):
			v.append({"x": x, "y": Y + 10 + i / 2, "z": 6 + i, "k": K[0]})
			v.append({"x": x, "y": Y + 10 + i, "z": -6 - i / 2, "k": K[1]})
		for z in range(-5, 6):
			v.append({"x": 7 + i, "y": Y + 10 + i / 2, "z": z, "k": K[0]})
			v.append({"x": -7 - i / 2, "y": Y + 10 + i, "z": z, "k": K[1]})
	for q in [[-3, 4], [2, 4]]:                                             # twee pijltjes: deze kant boven
		Vorm.bx(v, q[0], Y + 2, 6, 1, 5, 1, Palet.HOUT[4])
		Vorm.bx(v, int(q[0]) - 1, Y + 5, 6, 3, 1, 1, Palet.HOUT[4])
	var s := preload("res://tas/penseel.gd").new(44, 40)
	Plat._steel(s, 22, 39, 4)
	return Plaatwerk.stapel([[Art.Plaat.new(s.klaar(), -23, -37), 0, 0], [Art.bak(v), 0, 2]])

# ------------------------------------------------------------------ kleine dingen die iets doen

static func regenton(_p := {}) -> Array:
	var v: Array = []
	for y in 15: Vorm.cil(v, 0, y, 0, 5.2 + sin(PI * y / 14.0) * 1.2, 1, IJZER[1] if y in [2, 12] else HOUT[4])
	for q in v: if q["k"] == HOUT[4] and posmod(int(q["x"]) - int(q["z"]), 4) == 0: q["k"] = HOUT[5]
	Vorm.cil(v, 0, 14, 0, 4.4, 1, Color("#B4ABD8"))
	return v

## Een hoop aarde in het gras. 0 stil, 1 hij beweegt, 2 een mol, 3 de mol heeft de bloem van de buren op zijn hoofd.
static func molshoop(p := {}):
	var v: Array = []
	var k := int(p.get("beeld", 0))
	for x in range(-8, 9):
		for z in range(-8, 9):
			var d := Vector2(x, z).length() / 7.6
			var h := roundi((1.0 - d * d) * (5.0 if k != 1 else 6.4) + (Ruis.punt(x, z, 6 + k) - 0.5) * 2.0)
			if d > 1.0: h = 1 if Ruis.punt(x, z, 9) < 0.25 and d < 1.15 else 0
			for y in h: v.append({"x": x, "y": y, "z": z, "k": Palet.AARDE[2 + Ruis.heel(x >> 1, z + y, 3) % 3]})
	if k < 2: return v
	var l: Array = [[Art.bak(v), 0, 0], [Plaatwerk.mol(), 0, -6]]
	if k == 3:
		var b := Plat.bloem()
		l.append([Art.Plaat.new(b.img.get_region(Rect2i(4, 3, 36, 35)), -18, -34), 0, -16])
	return Plaatwerk.stapel(l)

## Een lelieblad met een kikker erop. 0 zit, 1 knippert, 2 kwaakt, 3 springt.
static func lelieblad(p := {}) -> Art.Plaat:
	return Plaatwerk.stapel([[Art.bak(Natuur.lelie({"maat": 5.6})), 0, 0], [Plaatwerk.kikker(int(p.get("beeld", 0))), 0, 2 - (16 if int(p.get("beeld", 0)) == 3 else 0)]])

## Het roodborstje van de weg (uit plekken/weg/leven.gd van Los). 0 zit, 1 zingt, 2 en 3 vliegt even op.
static func vogeltje(p := {}) -> Art.Plaat:
	var kl := {"n": HOUT[5], "b": HOUT[3], "d": HOUT[4], "o": Palet.HERFST[2], "O": Palet.HERFST[3], "w": WIT[0], "W": WIT[2], "k": Color("#4A3F47"), "y": HOUT[6]}
	return [Teken.vel(["......nnnn...", ".....nbbbbn..", ".....nbkoony.", "....nbbooon..", "...nbbboooon.", "..nbddbooOn..", ".nbdddbwwWn..", "nbdnnbwwWn...", "nn...nnnn....", "......y.y...."], kl, -7, -9),
		Teken.vel([".......nnn.y.", "......nbbbny.", ".....nbbkoo..", "....nbboooony", "...nbbbooooon", "..nbddboooOn.", ".nbdddbwwwWn.", "nbdnnbwwwWn..", "nn...nnnnn...", "......y.y...."], kl, -7, -9),
		Teken.vel(["..nn....nn....", ".nbdn..ndbn...", ".nbddnnddbnn..", "..nbbbbbbbkon.", "...nbbbboooony", "..nbbboooooon.", ".nbdnwwwwWnn..", "nbdn.nnnnn....", "nn............"], kl, -7, -21),
		Teken.vel(["..............", "......nnnn....", "..nnnnbbbkon..", "nnbbbbbboooony", "nbdnnbbooooon.", "nn.nbdwwwwWn..", "..nbddnnnnn...", "..nbdn........", "...nn........."], kl, -7, -21)][int(p.get("beeld", 0)) % 4]
