# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Vouwpapier: platte vlakken in de ruimte, voor alles wat gevouwen is (de boot van Haas, zijn hoed, een kaartje). Zelfde maat, licht en lijntjes als het `Vat` in onderdelen/tas7.gd:
## x naar rechtsonder, y omhoog, z naar linksonder; pixel = (x - z) * 2, x + z - 2y. Elk vlak krijgt een tint uit de rij van zijn stof; waar twee vlakken elkaar raken zie je zo de vouw.
##   var v := Vouw.new()
##   v.vlak([a, b, c, d], "papier_w", "romp")       een plat vlak (bol, op volgorde); opties: toon (erbij), kl(p, px) -> null, toon of [stof, toon]
##   v.lijn(a, b, 1)                                een vouw: de pixels langs deze lijn worden zoveel donkerder (of lichter)
##   v.klaar()                                      de plaat; (0, 0) = het nulpunt
const Art := preload("res://kern/art.gd")
const T7 := preload("res://onderdelen/tas7.gd")

var T := Transform3D.IDENTITY
var water := -1e9                       ## alles lager dan deze y staat onder water, en zie je niet
var _vlak: Array = []
var _lijn: Array = []
var _groep := {}

static func px(q: Vector3) -> Vector2: return Vector2((q.x - q.z) * 2.0, q.x + q.z - 2.0 * q.y)

func vlak(punten: Array, stof: String, g: String, o := {}) -> void:
	if not _groep.has(g): _groep[g] = _groep.size()
	var p := PackedVector3Array()
	for q: Vector3 in punten: p.append(T * q)
	var n := Vector3.ZERO
	for i in range(1, p.size() - 1): n += (p[i] - p[0]).cross(p[i + 1] - p[0])
	n = n.normalized()
	if n.x + n.y + n.z < 0.0: n = -n
	_vlak.append({"p": p, "n": n, "st": T7.Stof.haal(stof), "toon": o.get("toon", 0), "g": _groep[g], "kl": o.get("kl", Callable())})

func lijn(a: Vector3, b: Vector3, toon := 1) -> void: _lijn.append([T * a, T * b, toon])

func klaar() -> Art.Plaat:
	var doos := Rect2(px(_vlak[0]["p"][0]), Vector2.ZERO)
	for w: Dictionary in _vlak: for q: Vector3 in w["p"]: doos = doos.expand(px(q))
	var x0 := floori(doos.position.x) - 3
	var y0 := floori(doos.position.y) - 3
	var b := ceili(doos.end.x) - x0 + 4
	var h := ceili(doos.end.y) - y0 + 4
	var diep := PackedFloat32Array()
	diep.resize(b * h)
	diep.fill(-1e9)
	var wie := PackedInt32Array()
	wie.resize(b * h)
	wie.fill(-1)
	var toon := PackedInt32Array()
	toon.resize(b * h)
	var stof: Array = []
	stof.resize(b * h)
	for k in _vlak.size():
		var w: Dictionary = _vlak[k]
		var p: PackedVector3Array = w["p"]
		for i in range(1, p.size() - 1):
			var a := px(p[0])
			var c := px(p[i])
			var d := px(p[i + 1])
			var opp := (c - a).cross(d - a)
			if absf(opp) < 1e-4: continue
			var r := Rect2(a, Vector2.ZERO).expand(c).expand(d)
			for y in range(maxi(0, floori(r.position.y) - y0), mini(h, ceili(r.end.y) - y0 + 1)):
				for x in range(maxi(0, floori(r.position.x) - x0), mini(b, ceili(r.end.x) - x0 + 1)):
					var q := Vector2(x + x0 + 0.5, y + y0 + 0.5)
					var u := (c - q).cross(d - q) / opp
					var v := (d - q).cross(a - q) / opp
					var t := 1.0 - u - v
					if u < -0.002 or v < -0.002 or t < -0.002: continue
					var pp := p[0] * u + p[i] * v + p[i + 1] * t
					if pp.y < water: continue
					var z := pp.x + pp.y + pp.z
					var j := y * b + x
					if z <= diep[j]: continue
					diep[j] = z
					wie[j] = k
					var st: T7.Stof = w["st"]
					var tt: int = w["toon"]
					if (w["kl"] as Callable).is_valid():
						var kk: Variant = (w["kl"] as Callable).call(pp, Vector2i(x + x0, y + y0))
						if kk is int: tt += kk
						elif kk is Array:
							st = T7.Stof.haal(kk[0])
							tt = int(kk[1]) - 3
					stof[j] = st
					toon[j] = clampi(T7.Vat.trap(st, w["n"], 0.0) + tt, 0, 7)
	for l: Array in _lijn:
		var a := px(l[0])
		var c := px(l[1])
		var n := ceili(maxf(absf(c.x - a.x), absf(c.y - a.y)))
		for i in n + 1:
			var t := float(i) / maxi(1, n)
			var q := a.lerp(c, t)
			var z3 := (l[0] as Vector3).lerp(l[1], t)
			var j := (floori(q.y) - y0) * b + floori(q.x) - x0
			if j < 0 or j >= b * h or wie[j] < 0 or diep[j] > z3.x + z3.y + z3.z + 1.2: continue
			toon[j] = clampi(toon[j] + int(l[2]), 0, 7)
	var uit := PackedInt32Array()
	uit.resize(b * h)
	uit.fill(-1)
	var rand := PackedInt32Array()
	rand.resize(b * h)
	rand.fill(-1)
	for y in range(1, h - 1): for x in range(1, b - 1):
		var j := y * b + x
		if wie[j] < 0: continue
		var tt := toon[j]
		for o: int in [1, -1, b, -b]:
			if wie[j + o] >= 0 and _vlak[wie[j + o]]["g"] != _vlak[wie[j]]["g"] and diep[j + o] - diep[j] > 0.8:
				tt = mini(tt + 3, 7)
				break
		uit[j] = (stof[j] as T7.Stof).rij[tt]
		rand[j] = (stof[j] as T7.Stof).rand[0 if toon[j] <= 3 else 1]
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for y in h: for x in b:
		var j := y * b + x
		var c := uit[j]
		if c < 0:
			if y + 1 < h and rand[j + b] >= 0: c = rand[j + b]
			elif y > 0 and rand[j - b] >= 0: c = rand[j - b]
			elif x + 1 < b and rand[j + 1] >= 0: c = rand[j + 1]
			elif x > 0 and rand[j - 1] >= 0: c = rand[j - 1]
			else: continue
		img.set_pixel(x, y, Color8(c >> 16 & 255, c >> 8 & 255, c & 255))
	var r := img.get_used_rect()
	if r.size.x == 0: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	return Art.Plaat.new(img.get_region(r), x0 + r.position.x, y0 + r.position.y)
