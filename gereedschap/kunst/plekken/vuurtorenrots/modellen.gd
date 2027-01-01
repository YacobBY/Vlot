# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat los staat bij de vuurtoren: de deur, het licht dat rondgaat, de vlag, de roeiboot, de golven en het schuim, de bliksem heel ver weg, de mistbel en de zeehond.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const K := preload("res://plekken/onderwater/kwast.gd")
const Vel := preload("res://plekken/onderwater/vel.gd")
const Meer := preload("res://plekken/onderwater/modellen.gd")
const Toren := preload("res://plekken/vuurtorenrots/toren.gd")
const Zee := preload("res://plekken/vuurtorenrots/zee.gd")
const Beesten := preload("res://plekken/vuurtorenrots/beesten.gd")
const Beestjes := preload("res://kern/gasten_beestjes.gd")

static func tabel() -> Dictionary:
	return {"rots_": Toren.rots, "deur_": deur_, "licht_": licht_, "vlag_": vlag_, "boot_": boot_, "plons_": plons_, "bliksem_": bliksem_, "niets": niets,
		"bel_": func(p := {}) -> Art.Plaat: return _beest("bel", p.get("doet", "stil")), "krabje_": func(p := {}) -> Art.Plaat: return Beestjes.plaat("krab", p.get("doet", "rust"), 0), "zeehond_": func(p := {}) -> Art.Plaat: return _beest("zeehond", p.get("doet", "kijkt"))}

static func _beest(naam: String, doet: String) -> Art.Plaat:
	var b = Beesten.new()
	b.naam = naam
	return b.plaat(doet, 0)

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
static func _vlak(_x: int, _y: int) -> float: return 0.0

## De deur van de toren. `stand`: dicht, kier, open. Binnen brandt een lampje, en je ziet de eerste treden van de trap.
static func deur_(p := {}) -> Art.Plaat:
	var v := Vel.new(40, 40)
	var o := Vector2(20, 32)
	var st: String = p.get("stand", "dicht")
	var gat := func(x: float, y: float) -> bool: return absf(x) < 7.6 and y < 1.0 and (y > -15.0 or Vector2(x, y + 15.0).length() < 7.6)
	for y in range(-24, 2):
		for x in range(-8, 9):
			if not gat.call(x + 0.5, y + 0.5): continue
			if st == "dicht":
				var plank := posmod(x + 8, 4)
				v.zet(int(o.x) + x, int(o.y) + y, Toren.DEURBLAUW, clampi((6 if plank == 0 else 3) - (1 if x > 3 else 0) + (1 if x < -3 else 0) + (2 if y in [-17, -5] else 0), 0, 9))
			else:
				var k := [Palet.LICHT, Palet.LICHT_D, Palet.VUUR, Color("#B8765E"), Color("#7C5260")][clampi(int((1 - y) / 5.0 + (0.5 if (x + y) % 2 else 0.0)), 0, 4)] as Color
				if y > -11 and posmod(y, 4) == 0 and x > -6 + (-y) / 2: k = Color("#B8765E")      # treden
				v.kleur(int(o.x) + x, int(o.y) + y, k)
	if st == "dicht":
		v.ov(o.x, o.y - 15, 2.6, 2.8, Toren.K_GLAS, 4, {})
		v.ov(o.x + 4.6, o.y - 7, 1.2, 1.2, K.rij(["#FFF3C2", "#E9BC64", "#A97A45"]), 2, {"lijn": false})
	else:
		var b := 4.0 if st == "kier" else 8.0                     # de deur staat naar buiten open, aan de linkerkant
		if st == "kier": v.vh([[o.x - 8, o.y - 16], [o.x + 4, o.y - 20], [o.x + 4, o.y + 2], [o.x - 8, o.y + 1]], Toren.DEURBLAUW, func(x: int, _y: int) -> int: return 5 if x % 4 == 0 else 3, {})
		else: v.vh([[o.x - 8, o.y - 21], [o.x - 8 - b, o.y - 16], [o.x - 8 - b, o.y + 5], [o.x - 8, o.y + 1]], Toren.DEURBLAUW, func(x: int, _y: int) -> int: return 7 if x % 3 == 0 else 5, {})
	return v.plaat(Vector2i(o), _vlak)

## Het licht van de toren, `stand` 0 tot 3: links, schuin naar je toe links, schuin rechts, rechts achter. In pixels van het beeld.
static func licht_(p := {}) -> Art.Plaat:
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	var s: int = p.get("stand", 0)
	var hoek: float = deg_to_rad([172.0, 128.0, 52.0, -6.0][s])
	var open: float = [0.11, 0.17, 0.17, 0.10][s]
	var m := Toren.LAMP
	for y in 360:
		for x in 270:
			var d := Vector2(x + 0.5, y + 0.5) - m
			var l := d.length()
			var t := 0
			if l < 15.0: t = 3
			elif l < 24.0: t = 2
			elif l < 34.0: t = 1
			var a := absf(wrapf(d.angle() - hoek, -PI, PI)) / open
			if a < 1.0 and l > 10.0:
				var w := clampf(1.25 - l / 330.0, 0.0, 1.0) * (1.0 - a * a * 0.55) * 3.2
				t = maxi(t, mini(3, floori(w + (0.5 if (x + y) % 2 else 0.0))))
			if t > 0: img.set_pixel(x, y, Color(Palet.LICHT, [0.0, 0.14, 0.26, 0.40][t]))
	return Art.Plaat.new(img, 0, 0)

## De vlag op zijn paal, in een harde wind uit zee. Vier beeldjes.
static func vlag_(p := {}) -> Art.Plaat:
	var v := Vel.new(70, 84)
	var k: int = p.get("beeld", 0)
	var o := Vector2(14, 78)
	var doek: Array = K.rij(["#FFF0B4", "#FBD673", "#EDB452", "#C88B4C", "#96674C"])
	var bal: Array = K.rij(["#8FA6CF", "#637BB0", "#495E93", "#394873"])
	v.st([[o.x, o.y], [o.x + 1.5, o.y - 72]], 2.4, Toren.WIT, 3)
	v.ov(o.x + 1.5, o.y - 74, 2.2, 2.2, doek, 2, {"bol": true})
	for x in 42:
		var t := x / 41.0
		var golf := sin(t * 7.5 - TAU * k / 4.0) * (1.0 + 3.4 * t)
		var h := 21.0 * (1.0 - t * 0.42)
		for y in int(h):
			if t > 0.80 and absf(y - h * 0.5) < (t - 0.80) * 42.0: continue          # een zwaluwstaart
			var rij: Array = doek if Vector2(x - 15.0, (y - h * 0.5) * 1.05).length() > 6.0 else bal
			var licht := cos(t * 7.5 - TAU * k / 4.0)
			v.zet(int(o.x + 2.5 + x), int(o.y - 71.0 + golf + y + t * 3.0), rij, clampi(roundi(3.4 + licht * 2.0), 0, 9))
	v.omlijn(7)
	return v.plaat(Vector2i(o), _vlak)

## De roeiboot: de zus van die op de bodem van het meer (zelfde romp, plekken/onderwater/modellen.gd), maar heel en blauw. `beeld` 0 en 1: hij rolt heen en weer. Onder de waterlijn houdt hij op.
static func boot_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	const MAAT := 0.66
	var rol := 9.0 if k == 0 else -7.0
	var stand := Transform3D(Basis.from_euler(Vector3(deg_to_rad(3.5 if k == 0 else -3.0), deg_to_rad(-3.0), deg_to_rad(rol))), Vector3(0, -3.4, 0))
	var terug := stand.affine_inverse()
	var blauw := [Color("#A9D4DC"), Color("#7DB4C4"), Color("#5C95AB"), Color("#47788F")]
	var v: Array = []
	for x in range(-13, 14):
		for z in range(-23, 24):
			for y in range(0, 22):
				var q := terug * Vector3(x, y, z) / MAAT
				var u := 0.5 - q.z / Meer.LANG
				if u < -0.02 or u > 1.02 or not Meer._in_romp(q, 0.0): continue
				var rand := Meer._rand(u) - q.y
				if rand < 0.0: continue
				if Meer._in_romp(q, 2.0):
					var bank := false
					for b: float in [0.22, 0.55, 0.80]: if absf(u - b) * Meer.LANG < 3.2 and rand > 2.4 and rand < 4.6: bank = true
					if bank: v.append({"x": x, "y": y, "z": z, "k": Palet.HOUT[1]})
					elif q.y < 4.0: v.append({"x": x, "y": y, "z": z, "k": Palet.HOUT[5]})
					continue
				var naad := fposmod(rand - 2.0, 4.4) < 1.5
				var c: Color = blauw[2 if naad else 1]
				if rand < 1.7: c = Palet.HOUT[1]
				elif q.x < 0.6 and u > 0.07: c = Palet.HOUT[4 if naad else 3]                # dit is de binnenkant
				elif rand < 5.6: c = Meer.ROOM[2 if naad else 0]
				elif u > 0.965: c = Palet.HOUT[1]
				v.append({"x": x, "y": y, "z": z, "k": c})
	# de riemen liggen erin
	for s: int in [-1, 1]:
		for i in 30:
			var q := stand * (Vector3(s * 4.2, 13.5 + i * 0.10, -17.0 + i * 1.25) * MAAT)
			for w in (3 if i < 7 else 1): v.append({"x": roundi(q.x) + w * s, "y": roundi(q.y), "z": roundi(q.z), "k": Palet.HOUT[0] if i < 7 else Palet.HOUT[2]})
	return Art.bak(v)

## Een golf die tegen de rots slaat: hij komt op, spat uit elkaar en valt terug. Vier beeldjes.
static func plons_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var breed: float = p.get("breed", 60.0)
	var hoog: float = p.get("hoog", 40.0) * [0.30, 0.78, 1.0, 0.55][k]
	var z: int = p.get("zaad", 1)
	var img := Image.create_empty(int(breed * 1.5), 80, false, Image.FORMAT_RGBA8)
	var m := Vector2(breed * 0.75, 66)
	for x in range(int(m.x - breed * 0.5), int(m.x + breed * 0.5) + 1):
		var u := (x - m.x) / (breed * 0.5)
		var top := hoog * pow(maxf(0.0, 1.0 - u * u), 0.8) * (0.45 + 0.75 * Ruis.vlek(x, k * 9.0, 6.0, z))
		for y in range(int(m.y - top), int(m.y + 5.0 * sqrt(maxf(0.0, 1.0 - u * u)))):
			var t := (m.y - y) / maxf(1.0, top)
			var los := Ruis.vlek(x * 1.0, y * 1.0, 3.2, z + k)
			if t > 0.30 and los < 0.16 + 0.62 * (t - 0.30) + (0.16 if k == 3 else 0.0): continue
			K.meng(img, x, y, Color("#FFFFFA") if los > 0.52 or t > 0.72 else (Color("#DCEBE6") if los > 0.28 else Color("#AFCFD0")))
	for i in [6, 20, 34, 24][k]:
		var h := PI * (0.12 + 0.76 * Ruis.punt(i, k, z + 9))
		var r: float = hoog * (0.75 + 0.55 * Ruis.punt(i, k + 5, z))
		var q := m + Vector2(cos(h) * r * breed / 60.0, -sin(h) * r)
		K.meng(img, int(q.x), int(q.y), Color("#FFFFFA"))
		if i % 3 == 0: K.meng(img, int(q.x) + 1, int(q.y), Color("#DCEBE6"))
	return K.plaat(img, int(m.x), int(m.y))

## De bliksem, ver weg achter de bui: een zachte gloed in de wolk en een dun lijntje. `beeld` 0 en 1. In pixels van het beeld.
static func bliksem_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(150, 132, false, Image.FORMAT_RGBA8)
	var m := Vector2(46, 82) if k == 0 else Vector2(72, 76)
	for y in 128: for x in 150:
		var d := Vector2((x - m.x) / 46.0, (y - m.y) / 24.0).length()
		if d < 1.0: img.set_pixel(x, y, Color(Color("#FFF3D6"), [0.40, 0.28, 0.14][clampi(int(d * 3.0 + (0.4 if (x + y) % 2 else 0.0)), 0, 2)]))
	var lijnen: Array = [[[46, 82], [41, 92], [47, 97], [40, 109], [44, 114], [39, 127]], [[72, 76], [78, 88], [72, 94], [79, 106], [75, 127]]]
	var tak: Array = [[[47, 97], [54, 106], [52, 113]], [[72, 94], [64, 102], [66, 110]]]
	for l: Array in [lijnen[k], tak[k]]:
		for i in l.size() - 1:
			var a := Vector2(l[i][0], l[i][1])
			var b := Vector2(l[i + 1][0], l[i + 1][1])
			for j in int(a.distance_to(b)) + 1:
				var q := a.lerp(b, j / maxf(1.0, a.distance_to(b)))
				img.set_pixel(int(q.x), int(q.y), Color(Palet.LICHT, 1.0))
				if l == lijnen[k]: K.meng(img, int(q.x) + 1, int(q.y), Color("#FFFBEA"), 0.6)
	return Art.Plaat.new(img, 0, 0)
