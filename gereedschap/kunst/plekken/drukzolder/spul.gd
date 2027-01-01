# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het ronde raam met de zee, de schommelstok, het luik in de vloer, en een boekenwurm.
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const Ruimte := preload("ruimte.gd")
const Kranten := preload("kranten.gd")
const Ruis := preload("res://kern/ruis.gd")
const LUCHT := [Color("#9CCBEA"), Color("#B2D9F0"), Color("#C9E5F1"), Color("#E0EFEE"), Color("#F6F1DE")]

static func buiten(x: int, y: int) -> Color:
	var m := Ruimte.RAAM
	# een vuurtoren op een landtong, links
	var tx := x - 113
	if absf(tx + 0.5) < 2.6 + (y - 84) * 0.06 and y > 83 and y < 103: return [Color("#F9F3EA"), Color("#D9786C")][int((y - 84) / 5) % 2].darkened(0.0 if tx > -1 else 0.10)
	if absi(tx) < 3 and y > 78 and y < 84: return Color("#FFE8A4") if y > 79 else Color("#B2605A")
	var kust := 103.0 - maxf(0.0, 7.0 - absf(x - 110.0) * 0.30)
	if y >= kust and y < 106 and x < 134: return Color("#8FB08C") if y < kust + 2 else Color("#B5A08A")
	if y >= int(Ruimte.OOG.y):                                              # de zee
		var d := y - Ruimte.OOG.y
		var rij := [Color("#A9DCDD"), Color("#86C7D1"), Color("#66B0C6"), Color("#5099B8")]
		var i := clampi(int(d / 7.0), 0, 3)
		var g := Ruis.punt((x + int(d) * 3) / (3 + int(d) / 6), y, 3)
		if g < 0.10: return Color("#E9F8F4")
		if absf(x - 152.0) < 3.0 + d * 0.3 and g < 0.45: return Color("#FFF8DC")
		if g > 0.80: i = mini(3, i + 1)
		# een zeilbootje
		if y < 112 and y > 109 and absi(x - 149) < 4 - (y - 110): return Color("#9A6A5C")
		return rij[i]
	if x > 145 and x < 149 and y > 100: return Color("#FFFDF4") if x - 145 < (y - 100) else LUCHT[3]
	if x > 149 and x < 154 and y > 98 and x - 149 < (y - 97) * 0.6: return Color("#F0A08C")
	for w: Array in [[150, 76, 15, 5], [160, 73, 10, 5], [141, 78, 9, 4], [118, 68, 11, 4], [126, 66, 8, 4]]:          # wolken
		if Vector2(float(x - w[0]) / w[2], float(y - w[1]) / w[3]).length() < 1.0 and y < w[1] + 3: return Color("#FFFFFF") if y < w[1] + 1 else Color("#E4EEF4")
	var t := clampf((y - (m.y - 38.0)) / (Ruimte.OOG.y - m.y + 38.0), 0.0, 0.999) * 5.0
	var k := int(t)
	if t - k > 0.7 and (x + y) % 2 == 0: k = mini(4, k + 1)
	return LUCHT[k]

## Het ronde raam. open: dan staan de twee helften naar binnen, en `k` (0 tot 3) zegt hoe ver de vellen al gewaaid zijn.
static func raam(open: bool, k := 0) -> Vel:
	var o := 60
	var v := Vel.new(270, 360 + o)
	var m := Ruimte.RAAM + Vector2(0, o)
	var s := Ruimte.STRAAL
	v._vorm(Rect2(m.x - s - 9, m.y - s - 9, s * 2 + 18, s * 2 + 18), func(q: Vector2) -> bool: return q.distance_to(m) < s + 8.0, R.BALK, 4, {"lijn": false})
	v._vorm(Rect2(m.x - s - 7, m.y - s - 7, s * 2 + 14, s * 2 + 14), func(q: Vector2) -> bool: return q.distance_to(m) < s + 6.4, R.WIT, func(x: int, y: int) -> int:
		var d := Vector2(x + 0.5, y + 0.5) - m
		if fposmod(d.angle() + 0.2, TAU / 12.0) * d.length() < 1.1: return 4
		return 1 + int(d.length() < s + 1.6) * 3 + int(d.y > 0.0 and d.length() > s + 4.0), {"lijn": false})
	for y in range(int(m.y - s) - 1, int(m.y + s) + 2):
		for x in range(int(m.x - s) - 1, int(m.x + s) + 2):
			var d := (Vector2(x + 0.5, y + 0.5) - m).length()
			if d > s: continue
			var c := buiten(x, y - o)
			if not open:
				if posmod(x + y - o, 46) in [3, 4, 5, 8] and y - o < 100: c = c.lerp(Color.WHITE, 0.30)
			else: c = c.lerp(Color.WHITE, 0.06)
			v.kleur(x, y, c)
			if not open and (absf(x + 0.5 - m.x) < 1.6 or absf(y + 0.5 - m.y) < 1.6): v.zet(x, y, R.WIT, 1 if x + 0.5 > m.x or y + 0.5 < m.y else 3)
			elif d > s - 1.2: v.zet(x, y, R.WIT, 5)
	if open:
		for kant: int in [-1, 1]:                                            # de helften: smalle halve manen, naar ons toe gedraaid
			var rx := 17.0
			var ry := s + 5.0
			var cx := m.x + kant * (s + 2.0)
			v._vorm(Rect2(cx - rx - 1, m.y - ry - 1, rx * 2 + 2, ry * 2 + 2), func(q: Vector2) -> bool:
				if (q.x - cx) * kant < -1.0: return false
				return Vector2((q.x - cx) / rx, (q.y - m.y) / ry).length() < 1.0, R.WIT, func(x: int, y: int) -> int:
				var d := Vector2((x + 0.5 - cx) / (rx - 3.6), (y + 0.5 - m.y) / (ry - 5.0)).length()
				if d > 1.0 or (x + 0.5 - cx) * kant < 2.4 or absf(y + 0.5 - m.y) < 1.6: return 1 + int(kant > 0)
				return 2, {})
			for y in range(int(m.y - ry), int(m.y + ry) + 1):
				for x in range(int(cx - rx), int(cx + rx) + 1):
					var q := Vector2(x + 0.5, y + 0.5)
					if (q.x - cx) * kant < 2.4 or absf(q.y - m.y) < 1.6: continue
					if Vector2((q.x - cx) / (rx - 3.6), (q.y - m.y) / (ry - 5.0)).length() < 1.0: v.kleur(x, y, Color("#CFE6EC") if posmod(x * 2 + y, 15) > 3 else Color("#EEF8F8"))
		Kranten.bladen(v, k, o)
	return v

## De schommelstok: twee touwen van de nok naar beneden, een stok, een belletje. beeld 0 hangt, 1 naar links, 2 naar rechts.
static func stok(beeld: int) -> Vel:
	var o := 120
	var v := Vel.new(270, 360 + o)
	var a: float = [0.0, 0.062, -0.062][beeld]
	var spil := Vector2(135, -100 + o)
	var op := func(x: float, y: float) -> Vector2: return spil + (Vector2(x, y + o) - Vector2(135, spil.y)).rotated(a)
	for s: int in [-1, 1]:
		var p := []
		for i in 9:
			var t := i / 8.0
			var q: Vector2 = op.call(135.0 + s * lerpf(12.0, 27.0, t), lerpf(-118.0, 124.0, t))
			p.append([q.x, q.y])
		v.st(p, 2.4, R.TOUW, 2, {})
		for i in range(1, 30):                                               # de draai in het touw
			var q: Vector2 = op.call(135.0 + s * lerpf(12.0, 27.0, i / 30.0), lerpf(-118.0, 124.0, i / 30.0))
			v.zet(int(q.x), int(q.y), R.TOUW, 4)
	var l: Vector2 = op.call(135.0 - 33.0, 126.0)
	var r: Vector2 = op.call(135.0 + 33.0, 126.0)
	v.st([[l.x, l.y], [r.x, r.y]], 5.4, R.PLANK, func(x: int, _y: int) -> int: return 2 + int(x % 9 == 0) * 2)
	for q: Vector2 in [l, r]: v.ov(q.x, q.y, 3.6, 3.6, R.MESSING, 2, {"bol": true})
	for s: int in [-1, 1]:                                                  # knopen met een rood lintje
		var q: Vector2 = op.call(135.0 + s * 27.0, 126.0)
		v.blok(q.x - 2, q.y - 4, q.x + 2, q.y + 4, R.TOUW, 2, {"rond": 1.0})
		if s > 0: v.vh([[q.x, q.y + 3], [q.x + 5, q.y + 11], [q.x + 1, q.y + 9], [q.x - 3, q.y + 12]], R.ROOD, 2)
	var b: Vector2 = op.call(128.0, 129.0) + Vector2([0.0, 1.5, -1.5][beeld], 0)
	v.st([[b.x, b.y], [b.x, b.y + 4]], 1.2, R.TOUW, 4, {"kant": false})
	v.ov(b.x, b.y + 7.5, 3.6, 3.8, R.MESSING, 2, {"bol": true})
	v.blok(b.x - 4.5, b.y + 9.5, b.x + 4.5, b.y + 11.5, R.MESSING, 3)
	v.omlijn()
	return v

## Het luik naar de drukkerij. open: je ziet een ladder en warm licht.
const LUIK := [[43, 284], [103, 284], [97, 316], [27, 316]]
static func luik(open: bool) -> Vel:
	var v := Vel.new()
	var q := LUIK
	v.vh([[q[0][0] - 4, q[0][1] - 3], [q[1][0] + 4, q[1][1] - 3], [q[2][0] + 5, q[2][1] + 4], [q[3][0] - 6, q[3][1] + 4]], R.BALK, 2)
	if not open:
		v.vh(q, R.PLANK, func(x: int, y: int) -> int:
			var f := (y - Ruimte.OOG.y) / (Ruimte.VLOER - Ruimte.OOG.y)
			var u := (x - Ruimte.OOG.x) / f + 60.0
			return 4 + int(fposmod(u, 8.0) < 0.8) * 2 - int(Ruis.punt(floori(u / 8.0), 2, 5) > 0.6))
		for x0: int in [54, 84]:                                            # twee hengsels en een ring
			var f0 := (286.0 - Ruimte.OOG.y) / 96.0
			var u := (x0 - 135.0) / f0
			var f1 := (303.0 - Ruimte.OOG.y) / 96.0
			v.st([[135 + u * f0, 286], [135 + u * f1, 303]], 3.4, R.INKT, 5)
			v.ov(135 + u * f1, 303, 2.6, 2.0, R.INKT, 5)
		v._vorm(Rect2(56, 305, 14, 9), func(p: Vector2) -> bool:
			var d := Vector2((p.x - 63.0) / 6.0, (p.y - 309.5) / 3.4).length()
			return d < 1.0 and d > 0.52, R.MESSING, 2, {})
		v.omlijn()
		return v
	v.vh(q, R.MESSING, func(x: int, y: int) -> int:                            # beneden brandt licht: hoe dieper, hoe warmer
		var d := Vector2((x - 68.0) / 34.0, (y - 306.0) / 20.0).length()
		return -3 + int(d > 0.45) + int(d > 0.75) + int(d > 0.95) * 2 + int(y < 288) * 2, {"kant": false})
	v.st([[55, 285], [47, 318]], 3.0, R.PLANK, 1)                             # de ladder
	v.st([[84, 285], [83, 318]], 3.0, R.PLANK, 1)
	for i in 3: v.blok(53 - i * 2.4, 290 + i * 9, 85, 293 + i * 9, R.PLANK, 0)
	v.vh([[43, 283], [103, 283], [101, 240], [47, 240]], R.PLANK, func(x: int, _y: int) -> int: return 4 + int(x % 11 == 0) * 2)      # het luik zelf staat rechtop
	v.st([[49, 272], [99, 272]], 3.0, R.BALK, 4)
	v.st([[50, 250], [98, 250]], 3.0, R.BALK, 4)
	v.omlijn()
	return v

## Een boekenwurm met een bril, die uit een toren kranten komt. 0 alleen een gaatje, 1 hij kijkt, 2 hij is er, 3 hij knippert.
static func wurm(beeld: int) -> Vel:
	var v := Vel.new()
	var g := Vector2(49, 186)
	v.ov(g.x, g.y, 4.2, 3.6, R.KRANT, 8, {"kant": false})
	if beeld == 0: return v
	var lang: float = [0.0, 5.0, 17.0, 17.0][beeld]
	var kop := g + Vector2(lang, -lang * 0.45)
	v.slinger([[g.x - 1, g.y], [g.x + lang * 0.55, g.y + 2.5], [kop.x, kop.y]], 7.0, R.GROEN, func(x: int, _y: int) -> int: return 2 + int(x % 5 == 0) * 2)
	v.ov(kop.x + 1, kop.y - 1, 5.6, 5.4, R.GROEN, 2, {"bol": true})
	for s: float in [-0.5, 5.0]:
		var c := kop + Vector2(s, -2)
		v.ov(c.x, c.y, 3.0, 3.0, R.MESSING, 3)
		v.ov(c.x, c.y, 2.1, 2.1, R.WIT, 0, {"lijn": false, "kant": false})
		if beeld == 3: for d in 3: v.zet(int(c.x) - 1 + d, int(c.y), R.INKT, 8)
		else: for d in 2: v.zet(int(c.x), int(c.y) - 1 + d, R.INKT, 9)
	for d in 3: v.zet(int(kop.x) + 1 + d, int(kop.y) + 3 - int(d == 2), R.INKT, 7)
	v.omlijn()
	return v

## Plaatjes van buiten die hij uit de krant knipte, op de wand onder het raam: een boom, een zon, een boot, een vis.
static func uitgeknipt(v: Vel, o: int) -> void:
	for q: Array in [[90, 176, 0.10, 0], [116, 180, -0.08, 1], [150, 177, 0.06, 2], [180, 181, -0.12, 3]]:
		var m := Vector2(q[0], q[1] + o)
		for y in range(-12, 13):
			for x in range(-12, 13):
				var d: Vector2 = Vector2(x, y).rotated(-q[2])
				if absf(d.x) > 9.0 or absf(d.y) > 8.0: continue
				var t := 1
				if absf(d.x) > 8.0 or absf(d.y) > 7.0: t = 0
				var vorm := false
				match q[3]:
					0: vorm = (Vector2(d.x, d.y + 2).length() < 4.2) or (absf(d.x) < 1.1 and d.y > 0.0 and d.y < 6.0)
					1: vorm = d.length() < 3.4 or (d.length() > 4.4 and d.length() < 6.6 and fposmod(d.angle(), TAU / 8.0) < 0.32)
					2: vorm = (d.y > 2.0 and d.y < 5.0 and absf(d.x) < 6.0 - (d.y - 2.0)) or (d.x > -0.6 and d.y < 1.0 and d.y > -6.0 and d.x < (d.y + 6.0) * 0.7)
					3: vorm = Vector2(d.x / 5.0, d.y / 2.8).length() < 1.0 or (d.x < -4.0 and absf(d.y) < -d.x - 3.6 and d.x > -7.0)
				if vorm: t = 6
				v.zet(roundi(m.x + x), roundi(m.y + y), R.KRANT, t)
		v.ov(m.x, m.y - 6, 1.6, 1.6, R.ROOD, 2, {"lijn": false})

## Losse vellen en een vouwbootje op de vloer.
static func op_de_vloer(v: Vel, o: int) -> void:
	for q: Array in [[150, 232, 9, 0.4], [104, 246, 11, -0.3], [176, 300, 15, 0.25], [128, 348, 18, -0.2], [232, 318, 15, -0.5]]:
		var p := []
		for s: Array in [[-1, -0.62], [1, -0.62], [1, 0.62], [-1, 0.62]]:
			var d: Vector2 = Vector2(s[0], s[1]).rotated(q[3]) * float(q[2])
			p.append([q[0] + d.x, q[1] + o + d.y * 0.46])
		v.vh(p, R.KRANT, 1)
		for i in 3:
			for k in int(q[2] * (1.3 - i * 0.3)):
				var d: Vector2 = Vector2(-q[2] * 0.72 + k, (-0.34 + i * 0.32) * q[2]).rotated(q[3])
				v.zet(roundi(q[0] + d.x), roundi(q[1] + o + d.y * 0.46), R.KRANT, 4 if i else 5)
	# het bootje van krant
	var b := Vector2(106, 268 + o)
	v.vh([[b.x - 13, b.y - 6], [b.x + 13, b.y - 6], [b.x + 8, b.y + 2], [b.x - 8, b.y + 2]], R.KRANT, func(x: int, y: int) -> int: return 1 + int(x < b.x) + int(y % 3 == 0 and x % 7 < 5) * 2)
	v.vh([[b.x - 6, b.y - 6], [b.x + 6, b.y - 6], [b.x, b.y - 15]], R.KRANT, func(x: int, _y: int) -> int: return 0 + int(x < b.x) * 2)
	for x in range(-9, 10): v.tint(int(b.x) + x, int(b.y) + 3, 2)
