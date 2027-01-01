# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De hoed van de burgemeester. Meer krijg je nooit van hem te zien: een hoge hoed met een gouden band en een oranje kokarde, en een keer een arm met een witte handschoen.
## (0, 0) is steeds het midden van de onderkant van de rand, waar een hoofd zit.
const B := preload("res://onderdelen/bron/basis.gd")
const T7 := preload("res://onderdelen/tas7.gd")
const Art := preload("res://kern/art.gd")

## Het model: draai in `T`, `m` = de maat (0.62 = zoals een dier hem draagt; 1 = groot).
static func model(m: float, T := Transform3D.IDENTITY) -> Art.Plaat:
	var v := T7.Vat.new()
	v.maat = m
	v.T = T
	v.draai(Vector3.ZERO, [[0, 0.2], [4.8, 0.1], [6.5, 0.9], [7.3, 2.0], [6.9, 2.3], [4.8, 1.1], [0, 1.1]], "hoed", "rand", {"rond": 0.16})
	# de pijp: naar boven iets wijder, met een deuk erin
	v.draai(Vector3(0, 0.5, 0), [[0, 11.6], [4.5, 11.9], [5.0, 11.3], [4.2, 6.6], [3.9, 3.0], [4.2, 0.2], [0, 0.2]], "hoed", "pijp", {"rond": 0.16, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if n.y > 0.8: return 1 if Vector2(q.x, q.z).length() < 4.0 else -1
		return -1 if absf(atan2(q.z, q.x) + 0.34) < 0.16 and q.y > 3.6 else 0})       # de glans van zijde
	v.bus(Vector3(0, 2.7, 0), 1.35, 4.5, 4.35, "band", "band", {"rond": 0.1})
	# de kokarde, naar de kijker toe en een beetje naar links
	var k := Vector3(2.4, 3.5, 3.9)
	v.bol(k, Vector3(1.8, 1.8, 1.8), "kokarde", "kokarde")
	v.bol(k + Vector3(0.95, 0.95, 0.95), Vector3(0.85, 0.85, 0.85), "handschoen", "kokarde")
	return v.klaar()

static func kantel(opzij: float, voor := 0.0, om := 0.0, m := Vector3.ZERO) -> Transform3D:
	return Transform3D(Basis(B.VOOR, opzij) * Basis(B.RECHTS, voor) * Basis(Vector3.UP, om), m)

## Zoals hij op een hoofd staat: recht, naar links, naar rechts.
static func op(n: int) -> Art.Plaat: return model(0.62, kantel([0.0, 0.16, -0.16][n]))
## Scheef, boven het publiek uit.
static func scheef(n: int) -> Art.Plaat: return model(0.62, kantel([-0.42, -0.30][n], 0.0, 0.3))
static func groot() -> Art.Plaat: return model(1.0)
## Op straat, op zijn kant: de opening naar je toe.
static func straat() -> Art.Plaat:
	var p := model(0.66, kantel(-1.38, 0.0, 0.5, Vector3(-2.6, 4.9, 2.6)))
	return B.op_grond(p, -1.0, 1.0, 13.0, 4.0)
## In het water, op zijn rand, schommelend; de onderkant zit onder water.
static func drijft(n: int) -> Art.Plaat:
	var k := [0.0, 1.0, 0.0, -1.0]
	var p := model(0.66, kantel(-0.30 + 0.07 * k[n], 0.10, 0.4))
	p = B.schuif(p, 0, [0, 0, 1, 1][n])
	var nat := B.snij(p, func(x: int, y: int) -> bool: return y > 1.5 + sqrt(maxf(0.0, 1.0 - x * x / 190.0)) * 3.2)
	return B.stapel([[B.kringen(13.5, 5.2, n, false, 1.0), 0, 0], [nat, 0, 0], [B.kringen(13.5, 5.2, n, true, 1.0), 0, 0]])

## Een hoed heel ver weg (bij de vuurtoren): zeven pixels.
static func ver(n: int) -> Art.Plaat:
	var rijen: Array = [["..hhh..", "..hlh..", "..hhh..", "..bbo..", "hhhhhhh"], ["..hhh..", "..hlh..", "..hhh.."], ["..hhh.."]][n]
	var img := Image.create_empty(7, 5, false, Image.FORMAT_RGBA8)
	for y in rijen.size(): for x in 7:
		var c: String = rijen[y][x]
		if c != ".": img.set_pixel(x, 5 - rijen.size() + y, {"h": Color("#565070"), "l": Color("#78728F"), "b": Color("#D9AE5C"), "o": Color("#E0885C")}[c])
	return Art.Plaat.new(img, -3, -5)

## Een mouw met een witte handschoen, van achter het publiek omhoog: twee standen om te zwaaien. (0, 0) = de onderkant van de mouw.
static func arm(n: int) -> Art.Plaat:
	var v := T7.Vat.new()
	v.maat = 0.66
	var s: float = [-0.34, 0.22][n]
	var r := B.RECHTS
	var pols := Vector3(0, 11.0, 0) + r * 11.0 * s
	v.staf(Vector3(0, -1, 0), pols, 2.5, 2.1, "mouw", "mouw")
	v.staf(pols - (Vector3(0, 1, 0) + r * s).normalized() * 0.6, pols + (Vector3(0, 1, 0) + r * s).normalized() * 0.9, 2.5, 2.5, "handschoen", "manchet")
	var h := Transform3D(Basis(B.VOOR, -s * 1.25), pols + Vector3(0, 1, 0) + r * s)
	v.T = h
	v.bol(Vector3(0, 2.4, 0), Vector3(2.5, 2.7, 2.5), "handschoen", "hand", {"vloei": 0.5})
	for i in 4:
		var a := (i - 1.5) * 0.24
		v.staf(r * (i - 1.5) * 1.15 + Vector3(0, 3.6, 0), r * ((i - 1.5) * 1.3 + sin(a) * 4.0) + Vector3(0, 7.2 - absf(i - 1.4) * 0.55, 0), 0.95, 0.85, "handschoen", "hand", {"vloei": 0.15})
	v.staf(-r * 1.7 + Vector3(0, 2.0, 0), -r * 4.5 + Vector3(0, 4.3, 0), 1.0, 0.9, "handschoen", "hand", {"vloei": 0.3})
	v.T = Transform3D.IDENTITY
	v.bol(pols * 0.84 + B.VOOR * 2.2, Vector3(0.8, 0.8, 0.8), "band", "knoop")
	return v.klaar()

## Achter het bruggetje van de gracht: wat de spijlen en de leuning bedekken is eruit gehaald. (0, 0) = pixel (152, 139) van de plek. diep = hoe ver hij gezakt is, kant = welke hoed van `op`.
const BRUG := Vector2i(152, 139)
static func brug(diep: int, kant := 0) -> Art.Plaat:
	var achter := B.beeld("plekken/gracht/achter.png")
	return B.snij(B.schuif(op(kant), 0, diep), func(x: int, y: int) -> bool:
		var q := BRUG + Vector2i(x, y)
		if q.y >= 141: return true
		return q.y >= 133 and achter.get_pixelv(q).get_luminance() < 0.40)

static func dingen() -> Dictionary:
	var d := {"hoed": op.bind(0), "hoed#links": op.bind(1), "hoed#rechts": op.bind(2), "hoed_scheef#0": scheef.bind(0), "hoed_scheef#1": scheef.bind(1), "hoed_groot": groot, "hoed_straat": straat}
	for n in 4: d["hoed_drijft#%d" % n] = drijft.bind(n)
	for n in 3: d["hoed_ver#%d" % n] = ver.bind(n)
	for n in 2: d["arm#%d" % n] = arm.bind(n)
	for n in 4: d["hoed_brug#%d" % n] = brug.bind([0, 5, 12, 19][n])
	d["hoed_brug#links"] = brug.bind(0, 1)
	d["hoed_brug#rechts"] = brug.bind(0, 2)
	return d
