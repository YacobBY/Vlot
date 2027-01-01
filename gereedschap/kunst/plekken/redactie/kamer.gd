# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De redactie zelf: de inktblauwe muur, de houten lambrisering, de plankenvloer, en het licht. De zon staat laag boven de haven en schijnt door het raam rechts naar binnen;
## alles wordt met rijen en tonen getekend (vel.gd), en licht() zegt hoeveel trappen onder vol licht een plek is.
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")
static var nacht := false

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func _om(x: float, y: float, m: Vector2, r: Vector2) -> float: return _val(Vector2((x - m.x) / r.x, (y - m.y) / r.y).length())

static func licht(x: int, y: int) -> float:
	var l := 2.7
	l += 1.5 * clampf((30.0 - y) / 120.0, 0.0, 1.0)                          # naar het plafond toe
	l += 0.8 * _val((x + 20.0) / 130.0)                                      # de hoek bij de pers
	if nacht: return l - 0.5 * _om(x, y, Vector2(M.LAMP) + Vector2(-20, -20), Vector2(120, 110)) - 0.5
	l -= 1.1 * _om(x, y, Vector2(236, 110), Vector2(74, 96))                 # bij het raam
	l -= 0.8 * _om(x, y, Vector2(150, 250), Vector2(150, 110))
	l += 0.9 * clampf((y - 306.0) / 60.0, 0.0, 1.0)
	if y >= M.VLOER: l -= 2.3 * zonlicht(x + 0.5, y + 0.5)
	elif y < M.BORD[3] + 2: l -= 1.0 * wandzon(x + 0.5, y + 0.5)
	return maxf(-1.0, l)

## De baan zonlicht op de vloer: door het raam, naar linksvoor, met de schaduw van de roeden erin. 0 tot 1.
static func zonlicht(x: float, y: float) -> float:
	var s := y - M.VLOER
	if nacht or s < 30.0 or s > 148.0: return 0.0
	var links := 214.0 - s * 1.34
	var breed := 48.0 + s * 0.20
	var u := (x - links) / breed
	if u < 0.0 or u > 1.0: return 0.0
	var v := (s - 30.0) / 118.0
	var roede := absf(u - 0.5) < 0.035 or absf(v - 0.33) < 0.030 or absf(v - 0.70) < 0.030
	return (0.25 if roede else 1.0) * clampf(minf(u, 1.0 - u) * 14.0, 0.0, 1.0) * clampf((148.0 - s) / 60.0, 0.0, 1.0)

## Een zachte gloed op het prikbord, aan de kant van het raam.
static func wandzon(x: float, y: float) -> float: return _om(x, y, Vector2(214, 96), Vector2(70, 90))

static func teken() -> Vel:
	var v := Vel.new(270, 360 + M.BOVEN)
	_muur(v, M.BOVEN)
	_vloer(v, M.BOVEN)
	return v

static func _muur(v: Vel, o: int) -> void:
	for y in range(-o, M.VLOER):
		for x in v.b:
			var t := 2
			var rij: Array = R.INKT
			if y < 170:
				if Ruis.wolk(x, y + 300, 26.0, 7) > 0.60: t += 1
				if Ruis.punt(x / 5, y, 12) < 0.02: t += 1
			else:                                                            # houten panelen
				rij = R.NOOT
				var u := posmod(x + 6, 34)
				t = 2
				if y < 174: t = [0, 1, 1, 3][y - 170]
				elif y > 196: t = 1 if y == 197 else 3
				elif u < 2: t = 1 if u == 0 else 4
				elif u > 5 and u < 31 and y > 177 and y < 193:
					t = 2
					if y == 178 or u == 6: t = 4
					elif y == 192 or u == 30: t = 1
				if Ruis.punt(floori((x + y * 3) / 9.0), y, 21) < 0.08: t += 1
			v.zet(x, y + o, rij, t)
	# het plafond: balken, en een buis waar een vleermuis aan kan hangen
	for y in range(-o, 9):
		for x in v.b:
			if y < 5 and y > -14:
				v.zet(x, y + o, R.NOOT, 1 if y == -13 else (5 if y > 2 else (4 if Ruis.punt(x / 11, y, 5) < 0.2 else 3)))
			elif y == 5 or y == 6: v.tint(x, y + o, 2)
	for x in v.b:
		for y in range(-70, -14):
			var k := posmod(x + 30, 76)
			if k < 12: v.zet(x, y + o, R.NOOT, 1 if k == 11 else (5 if k < 2 else 3))

static func _vloer(v: Vel, o: int) -> void:
	const PLANKEN := [204, 211, 219, 229, 241, 255, 271, 290, 311, 335, 362]      ## de naden: hoe dichterbij, hoe breder
	for i in PLANKEN.size() - 1:
		for y in range(PLANKEN[i], mini(PLANKEN[i + 1], 360)):
			for x in v.b:
				var lang := 60 + i * 11
				var p := x + int(Ruis.punt(i, 3, 29) * 97.0)
				var nr := p / lang
				var r := Ruis.punt(nr, i, 15)
				var t := 2 if r < 0.35 else (1 if r < 0.85 else 0)
				if y == PLANKEN[i]: t += 2
				elif y == PLANKEN[i] + 1: t -= 1
				elif p % lang == 0: t += 2
				elif p % lang in [3, lang - 4] and y == (PLANKEN[i] + PLANKEN[i + 1]) / 2: t += 2
				elif Ruis.punt(floori((x + nr * 13) / (10.0 + i)), y, 31) < 0.09: t += 1
				v.zet(x, y + o, R.HOUT, t + 1)
	for y in range(M.VLOER, M.VLOER + 6): for x in v.b: v.tint(x, y + o, 2 if y < M.VLOER + 3 else 1)
	# schaduwen onder de pers, het bureau en de kast
	for q: Array in [[46, 292, 62, 9], [152, 267, 76, 8], [246, 262, 40, 6], [238, 291, 20, 5]]:
		for y in range(q[1] - q[3], q[1] + q[3]):
			for x in range(maxi(0, q[0] - q[2]), mini(270, q[0] + q[2])):
				var d := Vector2(float(x - q[0]) / q[2], float(y - q[1]) / q[3]).length()
				if d < 0.8 or (d < 1.0 and (x + y) % 2): v.tint(x, y + o, 2)
	# inkt op de vloer, met pootjes van een meeuw die erdoor liep
	for q: Array in [[104, 300, 9.0, 3.4], [114, 304, 3.0, 1.4], [93, 305, 2.4, 1.2]]: v.ov(q[0], q[1] + o, q[2], q[3], R.INKT, 5, {"kant": false, "lijn": false})
	for i in 7:
		var x := 120 + i * 13
		var y := 309 + (i % 2) * 7 + i
		for d: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, -1), Vector2i(3, -2), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0), Vector2i(2, 1), Vector2i(3, 2)]: v.zet(x + d.x, y + d.y + o, R.INKT, 4 + int(i > 3) - int(i > 5))
	# een paar vellen papier
	for q: Array in [[196, 284, 0.3], [70, 318, -0.5], [20, 332, 0.2]]: _vel_op_vloer(v, q[0], q[1] + o, q[2])

static func _vel_op_vloer(v: Vel, x: int, y: int, hoek: float) -> void:
	var p := []
	for q: Array in [[-11, -4], [11, -4], [11, 4], [-11, 4]]: p.append([x + q[0] * cos(hoek) - q[1] * 2.0 * sin(hoek), y + (q[0] * sin(hoek) + q[1] * 2.0 * cos(hoek)) * 0.5])
	v.vh(p, R.PAPIER, 1)
	for i in 3:
		for k in 12 - i * 3:
			var q := Vector2(-7 + k, -2.2 + i * 2.0)
			v.zet(roundi(x + q.x * cos(hoek) - q.y * 2.0 * sin(hoek)), roundi(y + (q.x * sin(hoek) + q.y * 2.0 * cos(hoek)) * 0.5), R.PAPIER, 4)
