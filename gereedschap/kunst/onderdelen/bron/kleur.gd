# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Spullen in vijf kleuren voor *Erbij geweest* (Bron): wie had wat, en welke kleur was het? `<ding>_<kleur>` met rood, geel, groen, blauw, paars.
## Op de grond: koffer, bal, emmer. In een poot of boven een kop, (0, 0) = de hand: paraplu, ballon, vlaggetje. Op een kop, (0, 0) = de kruin: hoedje. Ver op zee, (0, 0) = de waterlijn: zeil.
const B := preload("res://onderdelen/bron/basis.gd")
const T7 := preload("res://onderdelen/tas7.gd")
const Art := preload("res://kern/art.gd")
const KLEUREN := {"rood": "rood", "geel": "geel", "groen": "groen_d", "blauw": "blauw_d", "paars": "paars"}
const PLAT := PI / 4

static func vat(m := 1.0) -> Object:
	var v := T7.Vat.new()
	v.maat = m
	return v

static func koffer(k: String) -> Art.Plaat:
	var v := vat(0.78)
	v.T = Transform3D(Basis(Vector3.UP, 0.1), Vector3(0, 4.6, 0))
	v.doos(Vector3.ZERO, Vector3(5.8, 4.2, 2.1), k, "koffer", {"rond": 0.8, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if absf(absf(q.x) - 3.6) < 0.5: return ["hout_d", 3]
		if absf(q.y - 0.6) < 0.22 and n.y < 0.5: return -2
		return ["goud", 3] if absf(q.x) < 0.8 and absf(q.y - 0.6) < 0.8 and n.z > 0.4 else 0})
	for s: float in [-1.0, 1.0]: v.staf(Vector3(s * 1.6, 4.0, 0), Vector3(s * 1.4, 5.6, 0), 0.5, 0.5, "hout_d", "hengsel")
	v.staf(Vector3(-1.4, 5.6, 0), Vector3(1.4, 5.6, 0), 0.6, 0.6, "hout_d", "hengsel", {"vloei": 0.2})
	return B.op_grond(v.klaar(), -2.0, 0.5, 10.0, 4.0)

static func bal(k: String) -> Art.Plaat:
	var v := vat(0.78)
	v.bol(Vector3(0, 4.0, 0), Vector3(4.0, 4.0, 4.0), k, "bal", {"kl": func(q: Vector3, _n: Vector3) -> Variant:
		var p := q.rotated(Vector3(1, 0, 0), 0.5).rotated(Vector3(0, 0, 1), 0.4)
		if absf(p.y) < 0.8: return ["wit", 3]
		return ["wit", 2] if p.y > 3.2 else 0})
	return B.op_grond(v.klaar(), -2.0, 0.5, 8.0, 3.4)

static func emmer(k: String) -> Art.Plaat:
	var v := vat(0.72)
	v.draai(Vector3.ZERO, [[0, 0.1], [3.6, 0.0], [4.8, 6.6], [5.2, 7.0], [4.5, 7.1], [4.2, 5.4], [0, 5.2]], k, "emmer", {"rond": 0.2, "kl": func(q: Vector3, n: Vector3) -> Variant: return ["water", 2 if n.y > 0.7 else 4] if Vector2(q.x, q.z).length() < 4.2 and q.y > 4.8 else (-1 if absf(q.y - 5.4) < 0.3 else 0)})
	v.draad([B.RECHTS * -5.0 + Vector3(0, 6.6, 0), B.RECHTS * -3.6 + Vector3(0, 10.4, 0), Vector3(0, 11.8, 0), B.RECHTS * 3.6 + Vector3(0, 10.4, 0), B.RECHTS * 5.0 + Vector3(0, 6.6, 0)], 0.35, "ijzer", "hengsel")
	return B.op_grond(v.klaar(), -2.0, 0.5, 9.0, 4.0)

static func paraplu(k: String) -> Art.Plaat:
	var v := vat(0.80)
	v.staf(Vector3(0, -1.0, 0), Vector3(0, 15.0, 0), 0.5, 0.5, "hout", "stok")
	v.draad([Vector3(0, -0.6, 0), Vector3(0, -2.4, 0) + B.RECHTS * 0.5, Vector3(0, -2.8, 0) + B.RECHTS * 1.9, Vector3(0, -1.6, 0) + B.RECHTS * 2.6], 0.6, "hout_d", "haak")
	v.eigen(Vector3(0, 9.4, 0), func(q: Vector3) -> float:
		var a := atan2(q.z, q.x)
		var r := Vector2(q.x, q.z).length()
		var schulp := 0.55 * absf(cos(a * 4.0))
		var h := 6.2 * sqrt(maxf(0.0, 1.0 - pow(r / 9.0, 2))) + schulp * r / 9.0
		return maxf(absf(q.y - h + 0.3) - 0.35, r - 8.9 + schulp * 0.6) * 0.5, 11.0, k, "doek", {"kl": func(q: Vector3, _n: Vector3) -> Variant:
		var a := fposmod(atan2(q.z, q.x) / TAU * 8.0, 1.0)
		if minf(a, 1.0 - a) < 0.045: return -2
		return 1 if posmod(floori(atan2(q.z, q.x) / TAU * 8.0 + 8.0), 2) == 0 else 0})
	v.staf(Vector3(0, 15.2, 0), Vector3(0, 16.8, 0), 0.5, 0.3, "ijzer", "punt")
	return v.klaar()

static func ballon(k: String) -> Art.Plaat:
	var v := vat(0.80)
	v.bol(Vector3(0, 20.0, 0), Vector3(4.6, 5.5, 4.6), k, "ballon", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return ["wit", 1] if Vector3(q.x - 2.0, q.y - 2.6, q.z + 0.6).length() < 1.3 and q.x > 0.0 else 0})
	v.bus(Vector3(0, 14.6, 0), 0.5, 1.0, 0.5, k, "knoop", {"toon": 1})
	var img := Image.create_empty(7, 24, false, Image.FORMAT_RGBA8)               # een draadje van een pixel
	for y in 24: img.set_pixel(3 + roundi(sin(y * 0.28) * 1.2 * (y / 24.0)), y, Color("#6E6880"))
	return B.stapel([[Art.Plaat.new(img, -3, -23), 0, 0], [v.klaar(), 0, 0]])

static func vlaggetje(k: String) -> Art.Plaat:
	var v := vat(0.80)
	v.staf(Vector3(0, -2.0, 0), Vector3(0, 13.0, 0), 0.5, 0.5, "hout", "stok")
	v.eigen(B.RECHTS * 4.6 + Vector3(0, 9.8, 0), func(q: Vector3) -> float:
		var s := q.dot(B.RECHTS)
		var d := q.dot(B.VOOR) - 0.7 * sin(s * 0.8)
		return maxf(maxf(absf(s) - 4.4, absf(q.y) - 2.9), absf(d) - 0.3) * 0.7, 6.0, k, "doek", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return ["wit", 2] if Vector2(q.dot(B.RECHTS) + 0.2, q.y).length() < 1.3 else 0})
	v.bol(Vector3(0, 13.4, 0), Vector3(0.8, 0.8, 0.8), "goud", "knop")
	return v.klaar()

static func hoedje(k: String) -> Art.Plaat:
	var v := vat(0.72)
	v.T = Transform3D(Basis(B.VOOR, -0.14), Vector3(0, -0.8, 0))
	v.draai(Vector3.ZERO, [[0, 0.3], [5.0, 0.2], [7.0, 1.2], [6.7, 1.7], [4.6, 1.1], [4.3, 3.6], [3.2, 5.0], [0, 5.4]], k, "hoed", {"rond": 0.2, "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["wit", 3] if q.y > 1.2 and q.y < 2.5 and Vector2(q.x, q.z).length() < 4.9 else 0})
	return v.klaar()

## Een bootje ver op zee, met een gekleurd zeil; twee beeldjes.
static func zeil(k: String, n: int) -> Art.Plaat:
	var s: Object = T7.Stof.haal(k)
	var img := Image.create_empty(22, 26, false, Image.FORMAT_RGBA8)
	var r := func(i: int) -> Color:
		var c: int = s.rij[i]
		return Color((c >> 16 & 255) / 255.0, (c >> 8 & 255) / 255.0, (c & 255) / 255.0)
	for y in range(2, 20):
		for x in range(11, 11 + int((y - 1) * 0.46) + 1): img.set_pixel(x, y, r.call(2 if x < 15 else 1))
		if y > 5: for x in range(9 - int((y - 5) * 0.34), 9): img.set_pixel(x, y, r.call(4))
		img.set_pixel(10, y, Color("#8F6B4F"))
	for y in range(20, 24): for x in range(3 + (y - 20), 20 - (y - 20)): img.set_pixel(x, y, Color("#F4ECDC") if y == 20 else Color("#8A5E48") if x > 8 else Color("#6F4B41"))
	for x in range(2, 21): if (x + n * 2) % 5 < 3: img.set_pixel(x, 24, Color("#EAF6F2"))
	var uit := img.duplicate() as Image
	return Art.Plaat.new(uit, -11, -24 + n)

static func dingen() -> Dictionary:
	var d := {}
	for naam: String in KLEUREN:
		var k: String = KLEUREN[naam]
		for q: Array in [["koffer", koffer], ["bal", bal], ["emmer", emmer], ["paraplu", paraplu], ["ballon", ballon], ["vlaggetje", vlaggetje], ["hoedje", hoedje]]: d["%s_%s" % [q[0], naam]] = (q[1] as Callable).bind(k)
		for n in 2: d["zeil_%s#%d" % [naam, n]] = zeil.bind(k, n)
	return d
