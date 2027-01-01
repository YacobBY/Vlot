# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er op de bodem van het meer ligt en zwemt: de gezonken roeiboot, de schatkist, de linten die buigen, het schooltje vissen, de bellen en het licht.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const K := preload("res://plekken/onderwater/kwast.gd")
const Vel := preload("res://plekken/onderwater/vel.gd")
const Diep := preload("res://plekken/onderwater/diep.gd")
const Beesten := preload("res://plekken/onderwater/beesten.gd")

const ROMP := [Color("#F2A08B"), Color("#E0806F"), Color("#C9685F"), Color("#A85459"), Color("#84465A")]
const ROOM := [Color("#FFF6DF"), Color("#F3E4C4"), Color("#DCC9A9"), Color("#B9A891"), Color("#8F867F")]
const ALG := [Color("#CBDD92"), Color("#A5C67F"), Color("#7FA973"), Color("#5E8A6A")]
const ZAND := [Color("#F7EBBD"), Color("#EADAA8"), Color("#D9CB9C"), Color("#BFBE97")]
static var PLANT: Array = K.rij(["#EDF7A8", "#CDE88E", "#A4D480", "#7BBB78", "#5A9F76", "#458676", "#386F73", "#2F5D70"])
static var WIER: Array = K.rij(["#DDF0B8", "#AFDCA6", "#7FC29B", "#5AA593", "#45898C", "#387283", "#2F5F78"])
static var VIS: Array = K.rij(["#FFFFFF", "#F1F8F3", "#D5E8E8", "#AFCFD9", "#86AFC6", "#6790B2", "#50759B"])

static var _beesten = null
static func beest(naam: String, doet: String, rot := 0) -> Art.Plaat:
	var b = Beesten.new()
	b.naam = naam
	return b.plaat(doet, rot)

static func tabel() -> Dictionary:
	return {"wrak": wrak, "riem": riem, "schat": schat, "linten": linten, "vissen": vissen, "bellen": bellen, "snoek_": snoek_, "laars_": laars_, "anker_": anker_, "niets": niets,
		"pompeblad": pompeblad, "eend_": eend_, "ladder_": ladder_, "waterpest": waterpest, "haak_": haak_, "zandje": zandje}

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

# ------------------------------------------------------------------ de boot

const LANG := 62.0
const BREED := 11.5
const DIEP_ := 15.0
const GAT := Vector3(0.55, 7.6, 0.0)             ## het gat: waar langs de boot (0 achter, 1 voor) en hoe hoog
const GATMAAT := Vector2(9.6, 6.4)

static func stand() -> Transform3D: return Transform3D(Basis.from_euler(Vector3(deg_to_rad(13.0), deg_to_rad(-4.0), deg_to_rad(13.0))), Vector3(0, 0.6, 0))

## Waar het midden van het gat op het scherm zit, in pixels vanaf het voetpunt van de boot.
static func gat_px() -> Vector2:
	var q := stand() * Vector3(_half(GAT.x) * pow(GAT.y / _rand(GAT.x), 0.34), GAT.y, (0.5 - GAT.x) * LANG)
	return Vector2((q.x - q.z) * 2.0, q.x + q.z - 2.0 * q.y)

static func _half(u: float) -> float: return BREED * (0.74 + 0.26 * sin(minf(1.0, u / 0.42) * PI * 0.5)) if u < 0.42 else BREED * sqrt(maxf(0.0, 1.0 - pow((u - 0.42) / 0.585, 2.3)))
static func _rand(u: float) -> float: return DIEP_ + 1.0 * pow(1.0 - u, 2.0) + 7.0 * pow(u, 2.6)
static func _kiel(u: float) -> float: return 6.0 * pow(maxf(0.0, (u - 0.76) / 0.24), 2.0)

static func _in_romp(q: Vector3, krimp: float) -> bool:
	var u := 0.5 - q.z / LANG
	if u < krimp / LANG or u > 1.0 - krimp / LANG: return false
	var k := _kiel(u) + krimp
	if q.y < k: return false
	var t := clampf((q.y - k) / maxf(1.0, _rand(u) - k), 0.0, 1.0)
	return absf(q.x) <= maxf(0.0, _half(u) - krimp) * pow(t, 0.34) + (0.3 if krimp == 0.0 else 0.0)

static func _in_gat(q: Vector3) -> bool:
	var u := 0.5 - q.z / LANG
	var d := Vector2((u - GAT.x) * LANG / GATMAAT.x, (q.y - GAT.y) / GATMAAT.y)
	return q.x > 2.0 and d.length() < 1.0 + (Ruis.vlek(q.z + 40.0, q.y + 9.0, 2.2, 8) - 0.5) * 0.45

## De roeiboot, met zijn boeg omhoog naar het licht en zijn achterkant in het zand. De lange kant met het gat kijkt naar +x. Rood geverfd, met een lichte band; de verf laat los, en er groeit alg op.
static func wrak(_p := {}) -> Array:
	var v: Array = []
	var terug := stand().affine_inverse()
	for x in range(-19, 20):
		for z in range(-35, 36):
			for y in range(0, 42):
				var q := terug * Vector3(x, y, z)
				var u := 0.5 - q.z / LANG
				if u < -0.02 or u > 1.02: continue
				if not _in_romp(q, 0.0): continue
				var rand := _rand(u) - q.y
				if rand < 0.0: continue
				if _in_romp(q, 2.5):
					# de bankjes, en zand op de bodem
					var bank := false
					for b: float in [0.22, 0.55, 0.80]: if absf(u - b) * LANG < 2.4 and rand > 1.6 and rand < 3.2: bank = true
					if bank: v.append({"x": x, "y": y, "z": z, "k": Palet.HOUT[1]})
					elif q.y < 2.6 + 9.0 * maxf(0.0, 0.40 - u): v.append({"x": x, "y": y, "z": z, "k": ZAND[1]})
					continue
				if _in_gat(q): continue
				var k: Color
				var buiten := not _in_romp(q, 1.25)
				if rand < 1.5: k = Palet.HOUT[1] if q.x > 0.0 else Palet.HOUT[0]
				elif not buiten: k = Palet.HOUT[4] if fposmod(rand, 3.6) < 1.1 else Palet.HOUT[3]        # binnen: kaal hout
				else:
					var naad := fposmod(rand - 1.5, 3.1) < 0.9
					var gang := floori((rand - 1.5) / 3.1)
					k = ROOM[2 if naad else 0] if gang == 0 else ROMP[3 if naad else 1 if gang < 3 else 2]
					var n := Ruis.vlek(q.z + 70.0, q.y * 1.5, 7.0, 11)
					if n > 0.70: k = Palet.HOUT[4 if naad else 2]                          # kaal hout
					var g := Ruis.vlek(x + 30.0, z + y * 0.8 + 30.0, 6.0, 17)
					if y < 5 and g > 0.50 - (5 - y) * 0.03: k = ALG[1 if g > 0.70 else 2]
				if rand < 2.4 and Ruis.vlek(q.z + 11.0, x * 1.0, 5.0, 23) > 0.72: k = ALG[1]   # mos op de rand
				if u > 0.968: k = Palet.HOUT[1 if rand > 1.5 else 0]                             # de voorsteven
				v.append({"x": x, "y": y, "z": z, "k": k})
	# achter het gat is het donker
	for x in range(-19, 20):
		for z in range(-18, 24):
			for y in range(1, 24):
				var q := terug * Vector3(x, y, z)
				var u := 0.5 - q.z / LANG
				if q.x > 0.0 and _in_romp(q, 2.5) and not _in_romp(q, 5.0) and _rand(u) - q.y > 3.4 and Vector2((u - GAT.x) * LANG / (GATMAAT.x + 3.0), (q.y - GAT.y) / (GATMAAT.y + 2.4)).length() < 1.0: v.append({"x": x, "y": y, "z": z, "k": Color("#3B3F5C")})
	return v

## Een roeispaan, schuin tegen de boot.
static func riem(p := {}) -> Array:
	var v: Array = []
	var a := Vector3(p.get("ax", 0), 0, p.get("az", 0))
	var b := Vector3(p.get("bx", -12), p.get("by", 24), p.get("bz", 6))
	Vorm.tak(v, a + (b - a) * 0.28, b, 0.9, Palet.HOUT[2])
	var d := (b - a).normalized()
	for i in 22:
		var q := a + d * i * 0.5
		var w := 2.6 if i > 1 and i < 18 else 1.6
		for z in range(-3, 4): if absf(z) <= w: v.append({"x": roundi(q.x), "y": roundi(q.y), "z": roundi(q.z) + z, "k": Palet.HOUT[1] if z != 0 else Palet.HOUT[3]})
	return v

# ------------------------------------------------------------------ de schat

## De kist, een beetje scheef in het zand. `stand`: dicht, kier, open. Er liggen geen munten in, maar alles wat er ooit in het meer viel: knikkers, een lepel, een kroontje, een snoer pareltjes.
static func schat(p := {}) -> Art.Plaat:
	var v: Array = []
	var st: String = p.get("stand", "dicht")
	var draai := Transform3D(Basis.from_euler(Vector3(deg_to_rad(-6.0), 0, deg_to_rad(5.0))), Vector3(0, -1.0, 0))
	var hout := [Color("#C68A60"), Color("#AD744E"), Color("#925E46"), Color("#754A41")]
	var goud := [Color("#FFEFB0"), Color("#F5D078"), Color("#DDAA54"), Color("#B58248")]
	const HX := 6.0
	const HZ := 9.0
	const BAK := 8.0
	var los := {}
	var zet := func(q: Vector3, k: Color) -> void:
		var w := draai * q
		var i := Vector3i(roundi(w.x), roundi(w.y), roundi(w.z))
		if i.y >= 0: los[i] = k
	var band := func(z: float) -> bool: return absf(absf(z) - 5.5) < 0.8
	for xi in range(-12, 13):
		for zi in range(-18, 19):
			for yi in range(0, 17):
				var q := Vector3(xi, yi, zi) * 0.5
				if not (absf(q.x) > HX - 1.2 or absf(q.z) > HZ - 1.2 or q.y < 1.0): continue
				var k: Color = hout[1 if fposmod(q.y, 2.7) > 0.7 else 3]
				if band.call(q.z) or (absf(q.x) > HX - 0.8 and absf(q.z) > HZ - 0.8) or q.y > BAK - 1.0: k = goud[1 if absf(q.x) > HX - 0.8 else 2]
				elif Ruis.vlek(q.z + 30.0, q.y + q.x, 4.0, 3) > 0.74: k = ALG[2]
				zet.call(q, k)
	var op: float = deg_to_rad({"dicht": 0.0, "kier": 20.0, "open": 100.0}[st])
	var draaipunt := Vector2(-HX, BAK)
	for zi in range(-18, 19):
		var z := zi * 0.5
		for g in range(0, 49):
			for dik in 3:
				var a := PI * g / 48.0
				var r := HX + 0.3 - dik * 0.6
				var q := Vector3(cos(a) * r, BAK + 0.6 + sin(a) * r * 0.86, z)
				var k: Color = hout[3 if g % 12 < 2 else 0 if g < 30 else 1]
				if band.call(z) or absf(z) > HZ - 0.8: k = goud[1]
				if dik == 2: k = hout[3]
				elif Ruis.vlek(z + 9.0, g * 0.5, 4.0, 6) > 0.74: k = ALG[1]
				if st != "dicht":
					var s := (Vector2(q.x, q.y) - draaipunt).rotated(op) + draaipunt
					q = Vector3(s.x, s.y, z)
				zet.call(q, k)
		if absf(z) > HZ - 1.0:                                                         # de zijkanten van het deksel
			for g in range(0, 25): for r2 in range(0, 13):
				var a := PI * g / 24.0
				var s := Vector2(cos(a) * r2 * 0.5, BAK + 0.6 + sin(a) * r2 * 0.5 * 0.86)
				if st != "dicht": s = (s - draaipunt).rotated(op) + draaipunt
				zet.call(Vector3(s.x, s.y, z), goud[1] if r2 > 10 else hout[0] if (r2 + 1) % 5 else hout[2])
	if st != "open":
		var s := Vector2(0, 0)
		for z in range(-2, 2): for y in range(4, 10): zet.call(Vector3(HX + 0.9 + s.x, y, z + 0.5), (goud[0] if y > 7 else goud[1]) if not (z in [-1, 0] and y == 6) else Color("#6B4A42"))
	if st != "dicht":
		for x in range(-4, 5): for z in range(-7, 8): zet.call(Vector3(x, BAK - 1.6, z), Palet.LICHT if Ruis.heel(x, z, 3) % 3 else Palet.LICHT_D)
	for q: Vector3i in los: v.append({"x": q.x, "y": q.y, "z": q.z, "k": los[q]})
	var pl := Art.bak(v)
	if st == "dicht": return pl
	# de gloed die eruit komt
	var img := Image.create_empty(110, 100, false, Image.FORMAT_RGBA8)
	var m := Vector2(55, 78 - 20)
	for y in 100: for x in 110:
		var d := Vector2((x - m.x) / 1.25, (y - m.y) if y < m.y else (y - m.y) * 1.8).length() / (40.0 if st == "open" else 24.0)
		if d < 1.0: img.set_pixel(x, y, Color(Palet.LICHT, [0.50, 0.34, 0.18][clampi(int(d * 3.0 + (0.3 if (x + y) % 2 else 0.0)), 0, 2)]))
	var delen: Array = [K.plaat(img, 55, 78), pl]
	if st == "open": delen.append(_spulletjes())
	return K.stapel(delen)

## Wat er in de kist ligt, in pixels: het hoopje ligt op de rand van de bak.
static func _spulletjes() -> Art.Plaat:
	var t := Vel.new(70, 60)
	var o := Vector2(35, 46)                                   # het voetpunt van de kist
	var zilver: Array = K.rij(["#FFFFFF", "#E6ECF2", "#BCC6D6", "#8C97AE"])
	var g: Array = K.rij(["#FFF6C4", "#FFDF86", "#EFB857", "#C08944"])
	# de lepel staat rechtop achterin, en het kroontje hangt eraan
	t.st([[o.x - 12, o.y - 18], [o.x - 15, o.y - 31]], 1.8, zilver, 2)
	t.ovs(o.x - 16, o.y - 35, 2.8, 4.4, -14.0, zilver, 1, {"bol": true})
	t.vh([[o.x + 6, o.y - 20], [o.x + 5, o.y - 30], [o.x + 9, o.y - 26], [o.x + 12, o.y - 32], [o.x + 15, o.y - 26], [o.x + 19, o.y - 30], [o.x + 18, o.y - 20]], g, 2)
	for q: Array in [[7, -23, "#EF7F7C"], [12, -23, "#8CC6F0"], [16, -23, "#EF7F7C"]]: for i in 2: t.kleur(int(o.x + q[0]) + i, int(o.y + q[1]), Color(q[2]))
	# knikkers
	for q: Array in [[-5, -21, 4.6, ["#E3F3FF", "#96CBF2", "#5E9AD2", "#456FA6"]], [3, -17, 4.2, ["#FFE3EA", "#F5A4B8", "#DB7793", "#A95676"]], [-10, -16, 4.0, ["#E4F8E6", "#9CDBB2", "#63B18F", "#457F74"]], [11, -18, 3.6, ["#FFE8CC", "#FFBB7C", "#E68A55", "#AE6250"]], [-2, -13, 3.8, ["#F1E7FF", "#C9B2F0", "#9A82CC", "#6D5A9C"]]]:
		t.ov(o.x + q[0], o.y + q[1], q[2], q[2], K.rij(q[3]), 4, {"bol": true})
		t.kleur(int(o.x + q[0] + q[2] * 0.3), int(o.y + q[1] - q[2] * 0.5), Color.WHITE)
	# een snoer pareltjes over de rand
	for i in 8:
		var x := o.x + 6.0 + i * 1.9
		var y := o.y - 11.0 - i * 0.9 + 5.0 * sin(PI * i / 7.0)
		for a in 2: for b in 2: t.kleur(int(x) + a, int(y) + b, Color("#FFFFFF") if a == 1 and b == 0 else Color("#DDE6F0"))
	t.omlijn(7)
	return t.plaat(Vector2i(o), func(_x: int, _y: int) -> float: return 0.0)

# ------------------------------------------------------------------ planten

## Een bosje lange linten. `stelen`: [[x, lang, breed, buig, toon], ...]; beeld 0 tot 3.
static func linten(p := {}) -> Art.Plaat:
	var hoog: int = p.get("hoog", 120)
	var breed: int = p.get("breed", 80)
	var vel := Vel.new(breed, hoog + 6)
	var k: int = p.get("beeld", 0)
	var i := 0
	for s: Array in p["stelen"]:
		K.lint(vel, breed * 0.5 + s[0], hoog + (s[5] if s.size() > 5 else 0), s[1], s[2], p.get("zwaai", 5.0) * s[1] / 90.0, k / 4.0 + i * 0.13, WIER if p.get("blauw", false) else PLANT, s[4], s[3])
		i += 1
	vel.omlijn(6)
	return vel.plaat(Vector2i(breed / 2, hoog), func(_x: int, y: int) -> float: return 1.6 * clampf((y - hoog * 0.45) / (hoog * 0.55), 0.0, 1.0) + p.get("donker", 0.0))

## Waterpest: een laag, zacht bosje, met belletjes lucht aan de blaadjes.
static func waterpest(p := {}) -> Art.Plaat:
	var vel := Vel.new(70, 54)
	var k: int = p.get("beeld", 0)
	var z: int = p.get("zaad", 1)
	for i in 7:
		var a := (i - 3.0) / 3.0
		var lang := 31.0 - 13.0 * absf(a) + Ruis.heel(i, 3, z) % 7
		for j in range(0, int(lang), 2):
			var t := j / lang
			var x := 35.0 + a * (5.0 + 15.0 * t) + 2.0 * t * sin(TAU * (k / 4.0 + i * 0.17 - t * 0.5))
			var w := (2.6 if j % 4 == 0 else 1.5) * (1.0 - t * 0.45)
			vel.ov(x, 48.0 - j, w + 0.6, 1.5, PLANT, (6 if t < 0.25 else 5 if t < 0.5 else 4 if t < 0.8 else 2) + (i + j / 2) % 2, {"lijn": false, "kant": false})
	vel.omlijn(7)
	for i in 3:
		var q := Vector2i(24 + i * 9 + Ruis.heel(i, 5, z) % 4, 24 + Ruis.heel(i, 6, z) % 14)
		if vel.vol(q.x, q.y): vel.kleur(q.x, q.y, Color("#F4FFFB"))
	return vel.plaat(Vector2i(35, 48), func(_x: int, _y: int) -> float: return p.get("donker", 0.0))

## Drie pompebladen, van onderen gezien: donkere schijven op het licht, met hun lange stelen naar de bodem.
static func pompeblad(_p := {}) -> Art.Plaat:
	var vel := Vel.new(150, 240)
	for s: Array in [[36, 26, 14, 190, 5], [70, 42, 30, 214, -7], [92, 15, 44, 200, 9]]:
		var a := Vector2(s[0], s[1])
		var b := Vector2(s[2], s[3])
		vel.slinger([[a.x, a.y], [a.x + s[4], a.y + (b.y - a.y) * 0.3], [b.x - s[4] * 1.6, a.y + (b.y - a.y) * 0.68], [b.x, b.y]], 2.2, WIER, func(_x: int, y: int) -> int: return 3 if y < 60 else 4 if y < 130 else 5, {"lijn": false, "kant": false})
	for s: Array in [[36, 26, 25, 7.5, 0.4], [70, 42, 19, 5.0, 2.4], [92, 15, 30, 10.0, 1.2]]:
		vel.ov(s[0], s[1], s[2], s[3], WIER, func(x: int, y: int) -> Variant:
			var q := Vector2((x + 0.5 - s[0]) / s[2], (y + 0.5 - s[1]) / s[3])
			var h := fposmod(q.angle() - s[4], TAU)
			if h < 0.34 and q.length() > 0.14: return null                 # de inkeping
			var nerf := fposmod(h / TAU * 11.0, 1.0)
			return 3 if q.length() > 0.90 else 4 if nerf < 0.10 and q.length() > 0.2 else 6 if q.y < -0.2 else 5, {"kant": false})
	return vel.plaat(Vector2i(0, 0), func(_x: int, _y: int) -> float: return 0.0)

# ------------------------------------------------------------------ wat zwemt

static func _vis(v: Vel, x: float, y: float, l: float, slag: float, kant: float, op: float) -> void:
	var h := l * 0.46
	var vin: Array = K.rij(["#FFC3A0", "#F58F72", "#DD6A5C", "#B24F55"])
	# de staart zwiept
	var s := Vector2(x - kant * l, y)
	v.vh([[s.x + kant * l * 0.22, s.y], [s.x - kant * l * 0.44, s.y - h * 0.86 + slag * 1.3], [s.x - kant * l * 0.22, s.y + slag], [s.x - kant * l * 0.44, s.y + h * 0.86 + slag * 1.3]], vin, 4, {"lijn": false})
	v.vh([[x - kant * l * 0.3, y - h * 0.6], [x + kant * l * 0.2, y - h * 0.8], [x - kant * l * 0.28, y - h * 1.55]], vin, 4, {"lijn": false})
	v.vh([[x - kant * l * 0.1, y + h * 0.7], [x + kant * l * 0.22, y + h * 0.7], [x - kant * l * 0.16, y + h * 1.45]], vin, 4, {"lijn": false})
	v.ov(x, y, l, h, VIS, func(px: int, py: int) -> int:
		var u := (py + 0.5 - y) / h
		var schub := 1 if (px + py * 2) % 5 == 0 and u > -0.5 and u < 0.4 else 0
		return (6 if u < -0.45 else 3 if u < -0.05 else 1 if u < 0.5 else 2) + schub, {"lijn": false})
	var oog := Vector2i(int(x + kant * l * 0.62), int(y - h * 0.16))
	for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]: v.kleur(oog.x + q.x, oog.y + q.y, Color("#4A3F47"))
	v.kleur(oog.x + 1, oog.y, Color("#FFFFFF"))

## Het schooltje: zeven voorntjes met rode vinnen, allemaal dezelfde kant op, behalve de laatste. Die kijkt achterom.
static func vissen(p := {}) -> Art.Plaat:
	var vel := Vel.new(120, 74)
	var k: int = p.get("beeld", 0)
	var kl: Array = [[92, 16, 9.0], [72, 31, 8.0], [99, 38, 8.6], [50, 17, 7.4], [47, 46, 7.6], [76, 55, 8.2], [20, 33, 7.0]]
	for i in kl.size():
		var q: Array = kl[i]
		var h := TAU * (k / 4.0 + i * 0.29)
		_vis(vel, q[0] + cos(h) * 1.2, q[1] + sin(h) * 1.1, q[2], sin(h * 1.0 + 1.0) * 1.9, -1.0 if i == 6 else 1.0, 0.0)
	vel.omlijn(6)
	return vel.plaat(Vector2i(60, 37), func(_x: int, _y: int) -> float: return 0.0)

## Een sliert bellen die opstijgt: vier beeldjes, en dan zit elke bel op de plek van de volgende.
static func bellen(p := {}) -> Art.Plaat:
	var hoog: int = p.get("hoog", 130)
	var n: int = p.get("n", 5)
	var img := Image.create_empty(44, hoog + 12, false, Image.FORMAT_RGBA8)
	for i in n + 1:
		var t: float = (i + p.get("beeld", 0) / 4.0) / n
		if t > 1.0: continue
		var r: float = lerpf(p.get("klein", 1.1), p.get("groot", 4.2), minf(1.0, t * 1.25)) * (0.8 + 0.35 * Ruis.punt(n - i, 2, 5) if false else 1.0)
		if t > 0.94: continue
		var y := hoog + 4 - t * hoog
		var x := 22.0 + sin(t * 9.0 + p.get("zaad", 1)) * (1.5 + 5.0 * t)
		K.bel(img, x, y, r)
		if t > 0.16 and t < 0.86: K.bel(img, x + 6.0 * sin(t * 17.0 + 1.0), y + hoog / float(n) * 0.46, r * 0.42)
	return K.plaat(img, 22, hoog + 4)

## Snoek in het gat. Zijn voetpunt is het midden van het gat. Wat nog binnen zit zie je alleen door het gat zelf.
static func snoek_(p := {}) -> Art.Plaat:
	var pl := beest("snoek", p.get("doet", "loert"), 0)
	var hart := Vector2(-3, -13)                     # waar zijn hals op zijn eigen plaatje zit
	var img: Image = pl.img.duplicate()
	for y in img.get_height(): for x in img.get_width():
		if img.get_pixel(x, y).a == 0.0: continue
		var q := Vector2(x + pl.dx + 0.5, y + pl.dy + 0.5) - hart
		var zicht := q.x > 5.0 and q.y > -16.0 - q.x * 0.3
		for uit in range(0, 44):
			var r := q - Vector2(2.0, 1.0) * uit
			var dz := -r.x / 2.0
			if Vector2(dz / (GATMAAT.x - 0.6), ((dz - r.y) / 2.0) / (GATMAAT.y - 0.4)).length() < 1.0:
				zicht = true
				break
		if not zicht: img.set_pixel(x, y, Color(0, 0, 0, 0))
	return Art.Plaat.new(img, pl.dx - int(hart.x), pl.dy - int(hart.y))

static func laars_(p := {}) -> Art.Plaat: return beest("laars", p.get("doet", "leeg"), 0)
static func anker_(_p := {}) -> Art.Plaat: return beest("anker", "rust", 0)

## De buik van een eend, van onder water gezien: twee oranje poten die peddelen. `doet`: A, B, en kop (zijn kop komt onder water, op zijn kop, en kijkt je aan).
static func eend_(p := {}) -> Art.Plaat:
	var vel := Vel.new(70, 64)
	var doet: String = p.get("doet", "A")
	var room: Array = K.rij(["#FFFDF2", "#F4EEDD", "#DCD8CC", "#B6BDBE", "#8AA0AC", "#64839A"])
	var bruin: Array = K.rij(["#E3BE97", "#C39874", "#9F785F", "#7C6157", "#5C5560"])
	var oranje: Array = K.rij(["#FFD28F", "#FBB05E", "#E98A4A", "#BE6A4C", "#8D5654"])
	var groen: Array = K.rij(["#A9DEC0", "#6FBE9F", "#4B9C86", "#3C7D76", "#33636A"])
	var geel: Array = K.rij(["#FFF0A8", "#FFD873", "#EFB350", "#C58A48"])
	# de kringen om hem heen op het water
	for r: float in [27.0, 32.0]:
		for i in 120:
			var a := TAU * i / 120.0
			if fposmod(a * 2.0 + r, 1.6) < 0.5: continue
			vel.kleur(int(35 + cos(a) * r), int(16 + sin(a) * r * 0.27), Color("#F2FFF8"))
	for s: float in [-1.0, 1.0]:
		var vooruit := (s > 0.0) == (doet == "A")
		var x := 31.0 + s * 5.0
		var tx := x + (6.0 if vooruit else -7.0)
		vel.st([[x, 20], [x + (2.0 if vooruit else -2.5), 28], [tx, 33]], 2.0, oranje, 4)
		vel.vh([[tx - 1, 32], [tx + 6, 35 if vooruit else 39], [tx + 2, 39], [tx - 2, 41], [tx - 4, 37]] if vooruit else [[tx + 1, 32], [tx + 1, 40], [tx - 3, 40], [tx - 7, 37], [tx - 4, 34]], oranje, 3)
	vel.ov(35, 16, 20, 9.5, room, 3, {"bol": true})
	vel.ov(49, 15, 8, 7.4, bruin, 3, {"op": true, "kant": false})
	vel.vh([[18, 13], [9, 9], [17, 19]], room, 4)
	if doet == "kop":
		vel.st([[52, 16], [54, 26]], 7.0, groen, 4)
		vel.ov(54, 33, 7.0, 7.6, groen, 3, {"bol": true})
		vel.st([[50, 24], [58, 23]], 2.0, room, 1)
		vel.ov(54, 30.5, 5.6, 2.8, geel, 2, {})
		for q: Vector2i in [Vector2i(49, 35), Vector2i(56, 35)]:
			for y in 3: for x in 3: vel.kleur(q.x + x, q.y + y, Color("#4A3F47"))
			vel.kleur(q.x + 2, q.y, Color.WHITE)
	vel.omlijn(7)
	return vel.plaat(Vector2i(35, 16), func(_x: int, _y: int) -> float: return 0.0)

# ------------------------------------------------------------------ de steiger

## Twee palen van de steiger met een ladder ertussen: de weg naar boven. Alles is van onderen af gerekend, zodat een hogere (voor boven het beeld) er precies op past.
static func ladder_(p := {}) -> Art.Plaat:
	var hoog: int = p.get("hoog", 210)
	var vel := Vel.new(70, hoog + 10)
	var hout: Array = K.rij(["#E7CDA2", "#CBAA80", "#A98968", "#8A735F", "#6C625D", "#54565F"])
	var alg: Array = K.rij(["#D2E69A", "#A8CC84", "#7FAE77", "#5D8F72", "#48746D"])
	for q: Array in [[9.0, 0, 9.0], [57.0, -6, 9.0]]:
		vel.blok(q[0] - q[2] / 2.0, -4, q[0] + q[2] / 2.0, hoog + q[1], hout, func(x: int, y: int) -> int:
			var u: float = (x + 0.5 - q[0]) / q[2]
			return (2 if u > 0.22 else 3 if u > -0.15 else 5) + (1 if Ruis.punt(x, (hoog - y) / 9, 4) < 0.22 else 0), {"kant": false})
		vel.vul(Rect2i(int(q[0]) - 6, 0, 12, hoog), alg, func(x: int, y: int) -> Variant: return null if not vel.vol(x, y) or Ruis.vlek(x * 1.6, (hoog - y) * 1.0, 7.0, 6) < 0.38 + 0.36 * clampf((hoog - y) / 200.0, 0.0, 1.0) else 3 + int((x + 0.5 - q[0]) < 0.0) * 2)
	for x: float in [24.0, 42.0]: vel.st([[x, -4], [x, hoog - 12]], 2.6, hout, 2)
	for i in int((hoog - 16) / 13.0) + 1: vel.blok(22.0, hoog - 21 - i * 13, 45.0, hoog - 17.4 - i * 13, hout, 1 + i % 2, {})
	vel.omlijn(7)
	return vel.plaat(Vector2i(33, hoog), func(_x: int, _y: int) -> float: return 0.0)

## Een bultje zand dat tegen iets aan ligt: dezelfde bodem, een tint lichter, met een rand licht bovenop.
static func zandje(p := {}) -> Art.Plaat:
	var rx: float = p.get("rx", 40.0)
	var ry: float = p.get("ry", 12.0)
	var wx: int = p.get("wx", 0)
	var wy: int = p.get("wy", 0)
	var b := int(rx * 2.0) + 4
	var h := int(ry * 2.4) + 4
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for x in b:
		var u := (x + 0.5 - b / 2.0) / rx
		if absf(u) >= 1.0: continue
		var top := h * 0.52 - ry * pow(1.0 - u * u, 0.8) * (0.8 + 0.4 * Ruis.vlek(x + wx, 3.0, 13.0, 4))
		var onder := h * 0.52 + ry * 0.9 * sqrt(1.0 - u * u)
		for y in range(int(top), int(onder)):
			var k := Diep.bodem(x - b / 2 + wx, int(y - h * 0.52) + wy)
			var t := (y - top) / maxf(1.0, onder - top)
			if y < top + 1.5: k = k.lerp(Color("#FFF9DC"), 0.55)
			elif t < 0.45: k = k.lerp(Color("#FFF6D2"), 0.26)
			elif t > 0.86 and (x + y) % 2 == 0: continue
			img.set_pixel(x, y, k)
	return K.plaat(img, b / 2, int(h * 0.52))

## Een haakje aan een lijn, met een worm die zwaait.
static func haak_(p := {}) -> Art.Plaat:
	var hoog: int = p.get("hoog", 90)
	var vel := Vel.new(40, hoog + 20)
	var k: int = p.get("beeld", 0)
	var worm: Array = K.rij(["#FFD5CC", "#F7ACA6", "#DE8389", "#B0667A"])
	for y in hoog: vel.kleur(20, y, Color("#E9F7F2") if y % 9 < 7 else Color("#B5DADB"))
	vel.slinger([[20, hoog - 2], [20, hoog + 6], [16, hoog + 10], [12, hoog + 6]], 1.6, K.rij(["#F4F6FA", "#B9C0D0", "#7C8299"]), 2)
	var z: float = [0.0, 2.0, 0.0, -2.0][k]
	vel.slinger([[13, hoog + 12], [17, hoog + 7], [20, hoog + 11], [25, hoog + 8], [27 + z, hoog - 1]], 3.6, worm, 2)
	vel.ov(27 + z, hoog - 2, 3.0, 3.0, worm, 1, {"bol": true})
	for x: int in [0, 2]: vel.kleur(int(26 + z) + x, hoog - 3, Color("#4A3F47"))
	vel.omlijn(7)
	return vel.plaat(Vector2i(20, hoog), func(_x: int, _y: int) -> float: return 0.0)
