# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in het cafe van Geit staat en hangt. De stoel is die van het terras (plekken/praatplein), en de taart staat ook in de telefooncel.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const H := preload("res://plekken/telefooncel/hulp.gd")
const Kantoor := preload("res://plekken/telefooncel/modellen.gd")
const Hof := preload("res://plekken/fonteinhof/modellen.gd")
const G: Array = H.GROEN
const WIT: Array = Palet.WITHOUT
const STEEN: Array = [Color("#FFFAF0"), Color("#F5EBDC"), Color("#E0D3C6"), Color("#C2B4AE")]
const TOUW: Array = [Color("#F6E6BE"), Color("#E5CB98"), Color("#CBAA78"), Color("#A98660"), Color("#86694F")]
const EMAIL: Array = [Color("#BBD9EC"), Color("#86B4D8"), Color("#5E8FBE"), Color("#47719C")]

static func tabel() -> Dictionary:
	return {"bar": bar, "krukken": krukken, "krukkenvorm": krukkenvorm, "stoelenvorm": stoelenvorm, "touw": touw, "menubord": menubord, "kat": kat, "taart": Kantoor.taart, "mond_vol_tanden": mond_vol_tanden,
		"stoelen": stoelen, "tafel": tafel, "tafelvorm": tafelvorm, "kopje": kopje, "raambank": raambank, "deurpaneel": deurpaneel, "voorbij": voorbij, "muis": muis, "voorplant": voorplant, "niets": H.niets}

# ------------------------------------------------------------------ de bar

const LANG := 52
const BLAD := 12                 ## zo hoog is de bar: laag genoeg om Geit erachter te zien
## Langs de linker wand, voorkant naar +x: houten panelen, een steunstang van messing, en een dik blad van lichte steen.
static func bar(_p := {}) -> Array:
	var v: Array = []
	var C: Array = H.HONING
	const T := BLAD - 2
	Vorm.bx(v, 0, 0, 0, 8, 2, LANG, C[5])
	Vorm.bx(v, 0, 2, 0, 8, T - 2, LANG, C[3])
	for z in LANG:
		var i := posmod(z, 13)
		for y in range(2, T):
			var k: Color = C[3].lerp(C[2], 0.5)
			if i == 0: k = C[4]
			elif i in [1, 12] or y in [2, T - 1]: k = C[2]
			elif i in [2, 11] or y in [3, T - 2]: k = C[4] if i == 2 or y == T - 2 else C[1]
			v.append({"x": 8, "y": y, "z": z, "k": k})
	for x in range(0, 9): for y in range(2, T): v.append({"x": x, "y": y, "z": LANG - 1, "k": C[2] if x in [0, 8] or y in [2, T - 1] else C[3]})
	for z in range(0, LANG + 1): Vorm.bx(v, -2, T, z - 1, 13, 2, 1, STEEN[1])
	for z in LANG + 2: v.append({"x": 11, "y": T, "z": z - 1, "k": H.MESSING[2] if z % 9 else H.MESSING[1]})
	for x in 13: v.append({"x": x - 2, "y": T, "z": LANG + 1, "k": H.MESSING[2]})
	for z in LANG: v.append({"x": 10, "y": 3, "z": z, "k": H.MESSING[1]})
	for z: int in [2, 15, 28, 41, LANG - 2]: Vorm.bx(v, 9, 3, z, 1, 1, 1, H.MESSING[3])
	return v

## Drie krukken met een koraalrode zitting.
static func krukken(p := {}) -> Art.Plaat: return H.met_schaduw(krukkenvorm(p))

static func krukkenvorm(_p := {}) -> Array:
	var v: Array = []
	for z: int in [0, 14, 28]:
		Vorm.cil(v, 0, 0, z, 3.2, 1, G[3])
		Vorm.bx(v, 0, 1, z, 1, 7, 1, G[2])
		for q: Array in [[-2, 0], [2, 0], [0, -2], [0, 2], [-1, -1], [1, 1], [-1, 1], [1, -1]]: v.append({"x": q[0], "y": 3, "z": z + q[1], "k": G[1]})
		Vorm.cil(v, 0, 7, z, 3.6, 1, G[1])
		Vorm.cil(v, 0, 8, z, 3.6, 2, H.KORAAL[1])
	return v

## Een glas vol gebitten, op de bar. beeld 1 en 2: ze klapperen.
static func mond_vol_tanden(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(34, 44)
	var glas := [Color("#E9F6F4"), Color("#CFE7E8"), Color("#B3D4DA"), Color("#93BBC7")]
	t.bk(4, 11, 30, 41, glas, {"rond": 6, "toon": 1, "glad": true})
	t.ov(17, 38.5, 13, 4.0, glas, {"toon": 2, "glad": true, "lijn": false})
	var tand := [Color("#FFFFFF"), Color("#F2EEF2"), Color("#D9D2DE")]
	var roze := [Color("#F9BFC0"), Color("#EE9C9F"), Color("#D57C86")]
	var rij := [[11, 34, 0], [23, 33, 1], [15, 26, 1], [24, 24, 0], [11, 18, 0], [21, 17, 1]]
	for i in rij.size():
		var q: Array = rij[i]
		var x := float(q[0])
		var y := float(q[1]) + (-1.0 if k > 0 and (i + k) % 2 == 0 else 0.0)
		var open := 1.6 if k > 0 and (i + k) % 2 == 0 else 0.0
		t.ov(x, y - 2.4 - open, 6.0, 2.6, roze, {"toon": 1, "glad": true})
		t.ov(x, y + 2.6 + open, 6.0, 2.6, roze, {"toon": 1, "glad": true})
		if open > 0.0: t.bk(x - 5, y - 2, x + 5, y + 2, [Color("#7A4B5A")], {"toon": 0, "glad": true, "lijn": false})
		t.bk(x - 5, y - 2.0 - open, x + 5, y - open, tand, {"toon": 0, "glad": true, "lijn": false})
		t.bk(x - 5, y + open, x + 5, y + 2.0 + open, tand, {"toon": 1, "glad": true, "lijn": false})
		for j in 4: t.stip([[int(x) - 4 + j * 2 + int(q[2]), int(y - 1 - open)], [int(x) - 4 + j * 2 + int(q[2]), int(y + 1 + open)]], tand[2])
	# het glas eroverheen: een rand, een glans, en het water
	t.ov(17, 11.0, 13, 3.4, glas, {"toon": 2, "glad": true, "lijn": false})
	t.ov(17, 10.8, 11.4, 2.4, glas, {"toon": 0, "glad": true, "lijn": false})
	for y in range(15, 36): t.stip([[6, y], [7, y]], Color("#FFFFFF") if y < 24 else Color("#DDEFF0"))
	for y in range(16, 38): t.stip([[28, y]], glas[3])
	return Art.Plaat.new(t.klaar(), -17, -40)

# ------------------------------------------------------------------ de kassa met de kat

static func _kassa(open: bool) -> Array:
	var v: Array = []
	var C: Array = H.PRUIM
	var M: Array = H.MESSING
	Vorm.bx(v, -5, 0, -6, 11, 4, 13, C[3])
	Vorm.bx(v, 6, 1, -5, 1 + (4 if open else 0), 2, 11, C[1])
	Vorm.bx(v, 7 + (4 if open else 0), 1, 0, 1, 1, 2, M[1])
	if open: for q: Array in [[7, -4], [8, 0], [9, 3], [7, 4]]: v.append({"x": q[0], "y": 3, "z": q[1], "k": M[1]})
	for y in range(4, 9):
		var diep := 5 - (y - 4) / 2
		Vorm.bx(v, -5, y, -5, 5 + diep, 1, 11, C[2])
		if y in [5, 7]: for z in range(-4, 5, 2): v.append({"x": diep, "y": y, "z": z, "k": WIT[0] if z != 2 else H.KORAAL[1]})
	Vorm.bx(v, -5, 9, -6, 9, 1, 13, M[2])
	return v

## Een ouderwetse kassa, en daarop slaapt de kat. beeld 0 en 1: hij ademt. 2: de la schiet open en hij doet een oog open.
static func kat(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(56, 44)
	var V := [Color("#FBD9A8"), Color("#F2BE84"), Color("#E5A569"), Color("#CB8753"), Color("#A86A48")]
	var S := [Color("#CB8753"), Color("#B8744A")]
	var W := [Color("#FFF8EA"), Color("#F7E6CF"), Color("#E6CDB4")]
	var d := 0.8 if k == 1 else 0.0
	t.slinger([[9, 20], [4, 26], [5, 34], [9 if k != 1 else 7, 39]], 5.0, V, {"toon": 2})            # de staart hangt omlaag
	for q: Array in [[3, 27], [4, 32]]: t.st([[q[0] - 1, q[1]], [q[0] + 4, q[1] + 1]], 1.6, S, {"toon": 0, "glad": true, "lijn": false, "op": true})
	t.ov(21, 18 - d * 0.5, 16.5, 10.0 + d, V, {"bol": true})
	for i in 4: t.slinger([[12 + i * 5.5, 7.5 - d + absf(i - 1.5) * 1.4], [10.5 + i * 5.5, 12 - d], [11.5 + i * 5.5, 16 - d]], 2.0, S, {"toon": 0, "glad": true, "lijn": false, "op": true})
	t.ov(26, 26.5, 6.0, 2.8, V, {"toon": 1})
	t.ov(43, 28.5, 4.2, 3.0, W, {"toon": 0})                                                           # een poot over de rand
	t.vh([[32, 14], [32.6, 5.5], [39, 11]], V, {"toon": 2})                                           # de oren
	t.vh([[42, 11], [48.6, 6], [48.6, 15]], V, {"toon": 2})
	t.vh([[33.6, 12], [34, 8.4], [37, 11]], [Color("#F4B3A8")], {"toon": 0, "glad": true, "lijn": false})
	t.vh([[44, 11], [47.2, 8.6], [47.2, 13]], [Color("#F4B3A8")], {"toon": 0, "glad": true, "lijn": false})
	t.ov(40.5, 18.5, 9.4, 8.2, V, {"bol": true})
	for i in 3: t.st([[38.4 + i * 2.4, 11], [38.6 + i * 2.2, 14]], 1.3, S, {"toon": 0, "glad": true, "lijn": false, "op": true})
	t.ov(42, 22, 5.0, 3.4, W, {"toon": 0, "glad": true, "lijn": false})
	t.stip([[42, 20], [43, 20], [42, 21]], Color("#DB7F80"))
	t.stip([[41, 23], [42, 22], [43, 23], [44, 23]], Color("#B98A72"))
	for x0: int in [34, 45]:                                                                          # dichte ogen, of een oog open
		if k == 2 and x0 == 45:
			t.ov(46.5, 17.5, 2.2, 2.4, [H.OOG], {"toon": 0, "glad": true, "lijn": false})
			t.stip([[47, 16]], Color("#FFFFFF"))
		else: t.stip([[x0, 18], [x0 + 1, 19], [x0 + 2, 19], [x0 + 3, 18]], Color("#7C5440"))
	return H.samen([[Art.bak(_kassa(k == 2)), 0, 0], [Art.Plaat.new(t.klaar(), -27, -47), 0, 0]])

# ------------------------------------------------------------------ stoelen en tafels

## Een stoel van het terras, op zijn poten of op zijn kop. `kant` 0: leuning bij -x, 1: bij +z, 2: bij +x, 3: bij -z.
static func _stoel(v: Array, x: int, y: int, z: int, kant: int, om := false) -> void:
	var s: Array = []
	for q: Array in [[0, 0], [7, 0], [0, 7], [7, 7]]: Vorm.bx(s, q[0], 0, q[1], 1, 7, 1, G[3])
	Vorm.bx(s, 0, 7, 0, 8, 1, 8, G[1])
	Vorm.bx(s, 1, 8, 1, 6, 1, 6, H.KORAAL[1])
	for z0: int in [0, 7]: Vorm.bx(s, 0, 8, z0, 1, 9, 1, G[2])
	Vorm.bx(s, 0, 17, 1, 1, 1, 6, G[1])
	Vorm.bx(s, 0, 16, 0, 1, 1, 8, G[2])
	Vorm.bx(s, 0, 12, 1, 1, 1, 6, G[2])
	for q in s:
		var a: int = q["x"]
		var c: int = q["z"]
		var n := [[a, c], [c, 7 - a], [7 - a, 7 - c], [7 - c, a]][kant] as Array
		v.append({"x": x + int(n[0]), "y": y + (17 - int(q["y"]) if om else int(q["y"])), "z": z + int(n[1]), "k": q["k"]})

## De stoelen van een tafel; beeld 0 op hun kop op de tafel, 1 gewoon. "wie": "rechts" of "links".
static func stoelen(p := {}) -> Art.Plaat:
	var v := stoelenvorm(p)
	return Art.bak(v) if int(p.get("beeld", 0)) == 0 else H.met_schaduw(v)

static func stoelenvorm(p := {}) -> Array:
	var v: Array = []
	var op := int(p.get("beeld", 0)) == 0
	if p.get("wie", "rechts") == "rechts":
		if op:
			_stoel(v, -12, 5, -3, 0, true)
			_stoel(v, 5, 5, -5, 2, true)
		else:
			_stoel(v, -19, 0, -2, 0)
			_stoel(v, 10, 0, -6, 2)
	else:
		if op:
			_stoel(v, -3, 5, -12, 3, true)
			_stoel(v, -4, 5, 5, 1, true)
		else:
			_stoel(v, -4, 0, -19, 3)
			_stoel(v, -2, 0, 11, 1)
	return v

static func tafelvorm(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 4.0, 1, G[3])
	Vorm.cil(v, 0, 1, 0, 1.5, 11, G[2])
	Vorm.cil(v, 0, 12, 0, 9.0, 1, G[2])
	return v

static func tafel(_p := {}) -> Art.Plaat:
	var t := Penseel.new(60, 40)
	t.ov(30, 20.4, 26.4, 13.2, H.MESSING, {"toon": 3, "glad": true})
	t.ov(30, 19.0, 26.4, 13.2, H.MESSING, {"toon": 1, "glad": true, "lijn": false})
	t.ov(30, 17.6, 26.0, 13.0, STEEN, {"toon": 0, "glad": true, "lijn": false})
	for q: Array in [[14, 16, 22, 13], [30, 24, 41, 20], [37, 11, 46, 14], [22, 27, 29, 28]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.0, [STEEN[1]], {"toon": 0, "glad": true, "lijn": false, "op": true})
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 4.0, 1, G[3])
	Vorm.cil(v, 0, 1, 0, 1.5, 11, G[2])
	return H.samen([[Art.bak(v), 0, 0], [Art.Plaat.new(t.klaar(), -30, -44), 0, 0]])

## Een kopje thee dat dampt. 4 beeldjes.
static func kopje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(24, 18)
	t.ov(12, 12, 10.5, 4.8, WIT, {"toon": 1, "glad": true})
	t.ov(12, 11.3, 8.0, 3.2, WIT, {"toon": 0, "glad": true, "lijn": false})
	t.ring(18.6, 7.4, 3.2, 3.0, 1.4, H.KORAAL, {"toon": 2})
	t.vh([[5.6, 4.4], [18.4, 4.4], [16.4, 11.6], [7.6, 11.6]], H.KORAAL, {"toon": 1})
	t.ov(12, 4.6, 6.4, 2.4, H.KORAAL, {"toon": 0, "glad": true})
	t.ov(12, 4.8, 4.9, 1.5, H.HONING, {"toon": 4, "glad": true, "lijn": false})
	var img := H.doek(16, 22)
	for i in 2:
		for y in 20:
			if (y + k * 2 + i * 5) % 8 > 5: continue
			var x := 5 + i * 5 + roundi(sin((y + k * 5.0) / 20.0 * TAU + i * 2.0) * 1.5)
			H.px(img, x, 21 - y, Color(1, 1, 1, [0.5, 0.75, 0.75, 0.5, 0.25][mini(4, y / 4)]))
	return H.samen([[Art.Plaat.new(t.klaar(), -12, -12), 0, 0], [Art.Plaat.new(img, -8, -29), 0, 0]])

# ------------------------------------------------------------------ aan de wand

## Het menubord: groot, licht en leeg, met een geschilderd kopje erboven.
static func menubord(_p := {}) -> Art.Plaat:
	const B := 35.0
	const HO := 21.0
	var plaat := H.wand("x", Rect2(0, 0, B, HO), func(u: float, v: float):
		var d := minf(minf(u, B - u), minf(v, HO - v))
		var hoek := Vector2(minf(u, B - u), minf(v, HO - v))
		if hoek.x < 2.0 and hoek.y < 2.0 and hoek.x + hoek.y < 2.0: return null
		if d < 1.6: return G[3] if d < 0.6 else G[2]
		if d < 2.6 and d >= 2.1: return H.MESSING[2]
		return Color("#FFF7E4") if Ruis.wolk(u, v, 8.0, 5) < 0.62 else Color("#FBEFD4"), 1.0)
	return plaat

## De vensterbank met drie potten.
static func raambank(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 32, 1, 5, H.HONING[1])
	Vorm.bx(v, 0, -1, 0, 32, 1, 4, H.HONING[3])
	for q: Array in [[4, H.KORAAL[1], 0], [28, EMAIL[1], 1]]:
		Vorm.cil(v, q[0], 1, 2, 1.6, 3, q[1], 2.0)
		match q[2]:
			0: Vorm.loof(v, q[0], 6.0, 2, 2.6, 2.6, 2.4, Palet.LOOF, {"zaad": 3})
			1: for i in 5: Vorm.tak(v, Vector3(q[0], 4, 2), Vector3(q[0] + [-2, -1, 0, 1, 2][i], 8 + [0, 2, 3, 1, 0][i], 2 + [1, -1, 0, 1, 0][i]), 0.0, Palet.LOOF[2 + i % 2])
			2: Vorm.loof(v, q[0], 5.6, 2, 2.8, 2.0, 2.4, Palet.LOOF, {"zaad": 8})
		if q[2] != 1: for i in 4: v.append({"x": q[0] + [-1, 1, 0, 2][i], "y": 7 - int(q[2] == 2) + i % 2, "z": 4, "k": [Palet.ROOD[1], Palet.GEEL[1]][int(q[2]) / 2]})
	return v

static func deurpaneel(_p := {}) -> Art.Plaat:
	return H.wand("z", Rect2(0, 0, 15, 22), func(u: float, v: float):
		if v > 12.6: return (H.MESSING[1] if u < 2.6 else H.MESSING[3]) if u > 1.4 and u < 3.0 and v > 14.5 and v < 18.0 else null
		if v > 11.6: return G[0]
		var d := minf(minf(u, 15.0 - u), minf(v, 11.6 - v))
		if d > 2.0 and d < 2.6: return G[1] if u > 12.0 or v < 2.7 else G[4]
		return G[2] if d <= 2.0 else G[3], 0.5)

## Er loopt iemand langs het raam: eerst een kuif, dan een lange snavel, en weg is hij. beeld 0 niemand. In voxels van het raam.
static func voorbij(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	if k == 0: return Art.Plaat.new(H.doek(1, 1), 0, 0)
	var x := [0.0, 27.0, 20.0, 13.0, 6.0][k] as float
	return H.wand("z", Rect2(3, 3, 25, 21), func(u: float, v: float):
		var q := Vector2(u - x, v - 15.0)
		if absf(u - 9.33) < 0.5 or absf(u - 18.66) < 0.5 or absf(v - 12.0) < 0.5: return null
		if q.distance_to(Vector2(-0.6, 0.6)) < 0.6: return H.OOG
		if H.lijnstuk(q, Vector2(-1.5, 0), Vector2(-7.5, -0.8)) < 0.95 - absf(q.x) * 0.05: return Palet.GEEL[3]
		if H.lijnstuk(q, Vector2(0.4, 1.9), Vector2(5.5, 1.2)) < 0.8: return Color("#4B5570")
		if q.length() < 2.4: return Color("#F4F3F2")
		if H.lijnstuk(q, Vector2(0.4, -1.5), Vector2(1.6, -9.0)) < 1.5: return Color("#E3E5EC")
		if Vector2((q.x - 2.4) / 5.0, (q.y + 13.0) / 4.5).length() < 1.0: return Color("#8698BC")
		return null, 0.0, false)

## Een gaatje in het beschot. beeld 0 leeg, 1 een snuit, 2 de hele muis met een kruimel.
static func muis(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	return H.wand("z", Rect2(-4, 0, 8, 8), func(u: float, v: float):
		var q := Vector2(u, v)
		var boog := absf(u) < 3.2 and (v < 3.4 or q.distance_to(Vector2(0, 3.4)) < 3.2)
		if not boog: return null
		if k > 0:
			var y := 2.0 if k == 2 else 1.0
			for e: float in [-1.5, 1.5]:
				if q.distance_to(Vector2(e * 0.55, y + 0.4)) < 0.5: return H.OOG
			if q.distance_to(Vector2(0, y - 0.6)) < 0.5: return H.KORAAL[1]
			if k == 2 and q.distance_to(Vector2(0, y - 1.7)) < 0.8: return Palet.GEEL[2]
			if q.distance_to(Vector2(0, y)) < 1.9: return Color("#D9CFD8")
			for e: float in [-1.7, 1.7]: if q.distance_to(Vector2(e, y + 2.1)) < 1.15: return Color("#EFC2C4")
		return Color("#3F4A48"), 0.0, false)

## Vooraan: een pot paardenbloemen. Van een paar is alleen de steel nog over; Geit heeft er altijd een in haar bek.
static func voorplant(_p := {}) -> Art.Plaat:
	var t := Penseel.new(96, 104)
	t.vh([[22, 66], [74, 66], [68, 102], [28, 102]], EMAIL, {"toon": 1})
	t.bk(18, 60, 78, 69, EMAIL, {"toon": 1, "rond": 2})
	t.st([[24, 78], [72, 78]], 1.6, [EMAIL[0]], {"toon": 0, "glad": true, "lijn": false, "op": true})
	var img := t.klaar()
	var blad := H.doek(96, 104)
	Hof.loof(blad, [[48, 52, 32, 17], [30, 46, 16, 14], [66, 48, 17, 14]], 41, {"stap": 4.2, "toon": 0.4})
	var g := Penseel.new(96, 104)
	for q: Array in [[20, 30, 30, 50, 1], [34, 16, 40, 48, 1], [52, 24, 50, 48, 0], [62, 12, 58, 46, 1], [78, 26, 68, 48, 1], [44, 32, 46, 50, 0], [88, 42, 76, 54, 1]]:
		g.st([[q[2], q[3]], [(q[0] + q[2]) / 2.0 + 1, (q[1] + q[3]) / 2.0], [q[0], q[1]]], 1.8, [Palet.LOOF[2], Palet.LOOF[3], Palet.LOOF[4]], {"toon": 1})
		if q[4] == 0: continue                                                   # opgegeten
		g.ov(q[0], q[1], 6.0, 4.6, [Color("#FFE680"), Color("#F9CB55"), Color("#E2A443")], {"bol": true})
		for i in 6: g.stip([[int(q[0]) - 5 + i * 2, int(q[1]) - 4 + i % 2]], Color("#FFF0A8"))
		g.ov(q[0], q[1] + 0.6, 2.4, 1.6, [Color("#E2A443")], {"toon": 0, "glad": true, "lijn": false})
	return H.samen([[Art.Plaat.new(g.klaar(), 0, 0), -48, -102], [Art.Plaat.new(img, 0, 0), -48, -102], [Art.Plaat.new(H.omlijn(blad), 0, 0), -48, -102]])

# ------------------------------------------------------------------ het touw langs het plafond

const A := Vector2(10, 12)                        ## de haak links, in beeldpunten van de plaat
const Z := Vector2(252, 22)                       ## en rechts
static func _op_touw(t: float, zak := 19.0) -> Vector2: return A.lerp(Z, t) + Vector2(0, zak * 4.0 * t * (1.0 - t))

static func _koord(t: Penseel, punten: Array) -> void:
	t.slinger(punten, 3.0, TOUW, {"toon": 2, "glad": true})
	var c := Curve2D.new()
	for q in punten: c.add_point(Vector2(q[0], q[1]))
	var w := 0.0
	while w < c.get_baked_length():
		var m := c.sample_baked(w)
		t.stip([[int(m.x), int(m.y) - 1]], TOUW[0])
		t.stip([[int(m.x) + 1, int(m.y)]], TOUW[1])
		t.stip([[int(m.x) + 2, int(m.y) + 1]], TOUW[3])
		w += 5.0

## beeld 0 heel, 1 doorgebeten, 2 en 3: het schommelt.
static func touw(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(266, 232 if k == 1 else 92)
	var M: Array = H.MESSING
	if k != 1:
		var s := [0.0, 0.0, 3.0, -3.0][k] as float
		var lijn: Array = []
		for i in 13: lijn.append([_op_touw(i / 12.0).x, _op_touw(i / 12.0).y])
		_koord(t, lijn)
		for q: Array in [["bel", 0.085], ["ui", 0.20], ["pot", 0.345], ["laars", 0.45], ["kop", 0.565], ["lepels", 0.68], ["lantaarn", 0.79], ["paraplu", 0.915]]:
			var m := _op_touw(q[1])
			_ding(t, q[0], m.x, m.y + 1, s * (1.0 if int(float(q[1]) * 100.0) % 2 else -1.0))
	else:
		_koord(t, [[A.x, A.y], [13, 40], [9, 70], [14, 104], [11, 122]])
		_koord(t, [[Z.x, Z.y], [249, 50], [253, 80], [248, 108], [251, 126]])
		for q: Array in [[11, 122], [251, 126]]:                                   # rafels, met tandafdrukken
			for i in 4: t.st([[q[0], q[1]], [q[0] - 4 + i * 2.6, q[1] + 6 + i % 2 * 2]], 1.0, [TOUW[1 + i % 2]], {"toon": 0, "glad": true, "lijn": false})
		_ding(t, "bel", 13, 34, 0.0)
		_ding(t, "ui", 10, 62, 0.0)
		_ding(t, "pot", 14, 92, 0.0)
		_ding(t, "paraplu", 250, 42, 0.0)
		_ding(t, "kop", 250, 88, 0.0)
		t.schuif = Vector2(150, 206)                                                  # wat er op de grond viel
		_laars(t, 0, 0, true)
		t.schuif = Vector2(176, 214)
		_lepels(t, 0, -4)
		t.schuif = Vector2(120, 196)
		_lantaarn(t, 0, -2)
		t.schuif = Vector2.ZERO
	for q: Vector2 in [A, Z]: t.ring(q.x, q.y - 3.0, 4.0, 4.0, 1.8, M, {"toon": 3, "lijn": false})
	return Art.Plaat.new(t.klaar(), 0, 0)

static func _ding(t: Penseel, wat: String, x: float, y: float, zwaai: float) -> void:
	t.st([[x, y], [x + zwaai * 0.5, y + 5]], 1.2, [TOUW[3]], {"toon": 0, "glad": true, "lijn": false})
	t.schuif = Vector2(roundi(x + zwaai), roundi(y + 5))
	match wat:
		"bel":
			t.vh([[-4, 9], [-2.6, 2], [2.6, 2], [4, 9]], H.MESSING, {"toon": 1})
			t.ov(0, 9.5, 5.2, 1.8, H.MESSING, {"toon": 2})
			t.ov(0, 11.6, 1.5, 1.4, H.MESSING, {"toon": 3})
		"ui":
			for q: Array in [[-3.4, 4], [3.2, 5], [-1, 9], [3.6, 11.5], [-3.8, 12.5], [0, 16]]: t.ov(q[0], q[1], 3.5, 3.2, [Color("#FBEFF2"), Color("#EBD6DE"), Color("#CFB2C3"), Color("#AE8FA8")], {"bol": true})
		"pot": _pot(t)
		"laars": _laars(t, 0, 0, false)
		"lantaarn": _lantaarn(t, 0, 0)
		"lepels": _lepels(t, 0, 0)
		"kop":
			for q: Array in [[-4.5, 5, H.KORAAL], [5, 9, [WIT[0], WIT[1], WIT[2], WIT[3]]]]:
				t.ring(q[0] - 4.0, q[1] + 0.4, 2.8, 2.8, 1.2, q[2], {"toon": 2})
				t.bk(q[0] - 4, q[1] - 3, q[0] + 4, q[1] + 4, q[2], {"rond": 1.6, "toon": 1})
		"paraplu":
			t.ring(0, 2.4, 2.8, 2.8, 1.5, H.HONING, {"toon": 3, "van": 150, "tot": 400})
			t.vh([[-4.5, 6], [4.5, 6], [1.4, 30], [-0.6, 30]], H.KORAAL, {"toon": 1})
			t.st([[0.3, 7], [0.5, 29]], 1.0, [H.KORAAL[3]], {"toon": 0, "glad": true, "lijn": false})
			t.st([[-2.6, 7], [-0.6, 26]], 1.0, [H.KORAAL[0]], {"toon": 0, "glad": true, "lijn": false})
			t.st([[0.5, 30], [0.5, 34]], 1.4, H.MESSING, {"toon": 2, "glad": true})
	t.schuif = Vector2.ZERO

static func _pot(t: Penseel) -> void:
	t.ring(0, 5, 6.5, 6, 1.6, EMAIL, {"toon": 2, "van": 180, "tot": 360})
	t.st([[7, 14], [13, 8]], 3.0, EMAIL, {"toon": 2})
	t.ov(0, 13, 9.0, 7.4, EMAIL, {"bol": true})
	t.ov(0, 6.8, 5, 1.8, EMAIL, {"toon": 3})
	t.ov(0, 4.8, 1.6, 1.4, H.MESSING, {"toon": 1})
	for q: Array in [[-3, 11], [3, 13], [-1, 16]]: t.stip([[q[0], q[1]], [int(q[0]) + 1, q[1]]], Color("#FFFFFF"))

static func _laars(t: Penseel, x: float, y: float, plat: bool) -> void:
	var L := [Color("#FFE08A"), Color("#F5C65F"), Color("#DBA04C"), Color("#B57B45")]
	if plat:
		t.bk(x - 10, y - 9, x + 6, y - 1, L, {"rond": 2, "toon": 1})
		t.bk(x + 2, y - 15, x + 9, y - 1, L, {"rond": 2.6, "toon": 1})
		t.st([[x + 9, y - 14], [x + 9, y - 1]], 1.6, [H.HONING[4]], {"toon": 0, "glad": true})
		t.ov(x - 10, y - 5, 2.0, 4, [Color("#8A6244")], {"toon": 0, "glad": true})
		return
	t.bk(x - 4.5, y + 1, x + 4, y + 16, L, {"rond": 1, "toon": 1})
	t.bk(x - 4.5, y + 11, x + 10, y + 19, L, {"rond": 3, "toon": 1})
	t.st([[x - 4, y + 19.4], [x + 9.5, y + 19.4]], 1.8, [H.HONING[4]], {"toon": 0, "glad": true})
	t.bk(x - 5, y, x + 4.6, y + 3, L, {"toon": 2})
	t.st([[x + 1, y], [x + 2, y - 5]], 1.0, [Palet.LOOF[4]], {"toon": 0, "glad": true, "lijn": false})
	t.ov(x + 2, y - 6, 2.6, 2.4, [WIT[0]], {"toon": 0, "glad": true})
	t.ov(x + 2, y - 6, 1.0, 1.0, [Palet.GEEL[2]], {"toon": 0, "glad": true, "lijn": false})

static func _lantaarn(t: Penseel, x: float, y: float) -> void:
	t.ring(x, y + 3, 3.6, 3.4, 1.4, G, {"toon": 3, "van": 170, "tot": 370})
	t.vh([[x - 6, y + 8], [x, y + 3], [x + 6, y + 8]], G, {"toon": 2})
	t.bk(x - 5, y + 8, x + 5, y + 19, [Palet.LICHT], {"toon": 0, "glad": true})
	t.bk(x - 1.6, y + 12, x + 1.6, y + 18, [Palet.VUUR], {"toon": 0, "glad": true, "lijn": false})
	for q: float in [-5, 0, 5]: t.st([[x + q, y + 8], [x + q, y + 19]], 1.0 if q == 0 else 1.6, [G[2]], {"toon": 0, "glad": true, "lijn": false})
	t.bk(x - 6.4, y + 18.6, x + 6.4, y + 21.4, G, {"toon": 2})

static func _lepels(t: Penseel, x: float, y: float) -> void:
	var K := [Color("#FFD9B0"), Color("#F2B184"), Color("#D98B62"), Color("#B56B50")]
	t.st([[x - 3, y + 1], [x - 3.6, y + 15]], 1.8, K, {"toon": 2})
	t.ov(x - 3.8, y + 18, 4.0, 3.6, K, {"bol": true})
	t.st([[x + 3, y + 1], [x + 3.4, y + 10]], 1.6, [Color("#E9E6EE"), Color("#CFCBD8"), Color("#B3AEC0")], {"toon": 1})
	for i in 3: t.ring(x + 3.4, y + 14, 3.4 - i * 1.1, 5.0, 0.9, [Color("#D9D6E0"), Color("#BDB9C9")], {"toon": 1, "glad": true, "lijn": false})
