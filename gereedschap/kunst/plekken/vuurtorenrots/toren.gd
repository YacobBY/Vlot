# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De rots met de vuurtoren erop, geschilderd in pixels van het beeld. De stenen komen van het hunebed (plekken/hunebed/stenen.gd). De toren is rond: banden, ramen en de omloop buigen mee.
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const K := preload("res://plekken/onderwater/kwast.gd")
const Vel := preload("res://plekken/onderwater/vel.gd")
const Stenen := preload("res://plekken/hunebed/stenen.gd")
const T := preload("res://plekken/vuurtorenrots/texturen.gd")

const HART := 190.0                    ## het midden van de toren
const VOET := 178.0                    ## waar het midden van zijn voet staat
const KOP := 52.0                      ## de bovenkant van de schacht, daar zit de omloop
const DEUR := Vector2(182, 189)        ## midden onder van de deur
const LAMP := Vector2(190, 32)

static var WIT: Array = K.rij(["#FFFDF2", "#FFF3E0", "#F1E1D8", "#D8C9D0", "#B7ACC2", "#958CAD", "#776F94"])
static var ROOD: Array = K.rij(["#F9A78F", "#EE8472", "#DB665F", "#BC5058", "#974455", "#743B52"])
static var IJZER: Array = K.rij(["#A9AEC4", "#858BA8", "#666C8C", "#4D5274", "#3A3E5C"])
static var HOUT: Array = K.rij(["#F0D0A2", "#D2A97E", "#AC8364", "#846457", "#61494F"])
static var DEURBLAUW: Array = K.rij(["#9FD6D2", "#6DB4B8", "#4B9099", "#3A6F80", "#2F5468"])
static var ROTS: Array = K.rij(["#FFF0D8", "#EEDACA", "#D2C0BD", "#B0A2AC", "#8F869B", "#726C87", "#5A5673", "#474460"])
static var GRAS: Array = K.rij(["#E3E5A0", "#BFCB86", "#98AC76", "#75906F", "#5A7568", "#485F63"])

static func half(y: float) -> float: return lerpf(17.0, 27.0, pow(clampf((y - KOP) / (VOET - KOP), 0.0, 1.0), 1.25))

## De rotsen van achter naar voren: [x, y, rx, ry, hoek, zaad, mos].
const ACHTER := [[126, 190, 30, 20, -8.0, 3, 0.5], [238, 186, 44, 30, 6.0, 5, 0.6], [150, 200, 40, 26, 4.0, 7, 0.55], [196, 204, 56, 32, 0.0, 9, 0.5]]
const VOOR := [[104, 222, 27, 18, -6.0, 11, 0.4], [246, 224, 38, 28, 8.0, 13, 0.5], [214, 232, 27, 20, 4.0, 17, 0.3], [126, 236, 19, 13, 0.0, 19, 0.3], [84, 240, 16, 10, 0.0, 23, 0.1], [262, 250, 22, 15, 0.0, 29, 0.35], [232, 250, 15, 10, 0.0, 31, 0.1]]

## Alles wat vast staat: rots, toren, trap. `nacht`: er brandt licht achter de ramen en in de lamp.
static func rots(p := {}) -> Art.Plaat:
	var nacht: bool = p.get("nacht", false)
	var v := Vel.new(270, 300)
	for q: Array in ACHTER: Stenen.kei(v, q[0], q[1], q[2], q[3], q[4], {"e": 2.7, "zaad": q[5] + 60, "mos": q[6], "cel": 15.0, "rij": ROTS, "mosrij": GRAS})
	_schacht(v, nacht)
	for q: Array in VOOR.slice(0, 3): Stenen.kei(v, q[0], q[1], q[2], q[3], q[4], {"e": 2.7, "zaad": q[5] + 60, "mos": q[6], "cel": 13.0, "rij": ROTS, "mosrij": GRAS, "plat": q[1] + q[3] * 0.9})
	_trap(v)
	for q: Array in VOOR.slice(3): Stenen.kei(v, q[0], q[1], q[2], q[3], q[4], {"e": 2.6, "zaad": q[5] + 60, "mos": q[6], "cel": 10.0, "rij": ROTS, "mosrij": GRAS, "plat": q[1] + q[3] * 0.85})
	v.omlijn(7)
	for q: Array in [[140, 186, 16, 9], [226, 168, 18, 10], [250, 172, 16, 9], [108, 208, 16, 8], [256, 206, 20, 10], [232, 222, 14, 7]]: _helm(v, q[0], q[1], q[2], q[3])
	return v.plaat(Vector2i(0, 0), func(_x: int, _y: int) -> float: return 0.0)

static func _helm(v: Vel, x: float, y: float, breed: float, hoog: float) -> void:
	for i in int(breed * 1.2):
		var u := Ruis.punt(i, 1, int(x)) * 2.0 - 1.0
		var h := hoog * (0.5 + 0.6 * Ruis.punt(i, 2, int(x))) * (1.0 - 0.4 * absf(u))
		v.slinger([[x + u * breed * 0.5, y], [x + u * breed * 0.5 + h * 0.15, y - h * 0.6], [x + u * breed * 0.5 + h * 0.7, y - h]], 1.2, GRAS, 2 + i % 4, {"lijn": false, "kant": false})

## De treden zijn in de steen gehakt: van de voet van de rots met een bocht naar de deur.
const TREDEN := 11
static func trede(i: float) -> Array:                # [midden x, bovenkant y, halve breedte]
	var t := i / (TREDEN - 1.0)
	return [lerpf(156.0, DEUR.x, smoothstep(0.0, 1.0, t)) - 5.0 * sin(t * PI), lerpf(256.0, DEUR.y + 1.0, t), lerpf(21.0, 12.0, t)]

static func _trap(v: Vel) -> void:
	for i in range(TREDEN - 1, -1, -1):
		var q := trede(i)
		var y := int(q[1])
		for yy in range(y, y + 8):
			for x in range(int(q[0] - q[2]), int(q[0] + q[2]) + 1):
				var u: float = (x - q[0]) / q[2]
				var bol := 1.8 * (1.0 - u * u)
				if yy > y + 7.0 + bol - 1.8: continue
				var op := yy < y + 3.4 + bol - 1.0
				var t := (1.6 if op else 5.0) - u * 0.9 + (Ruis.vlek(x + i * 31.0, yy * 1.5, 6.0, 7) - 0.5) * 1.8
				if yy == y: t = 0.6 - u * 0.4
				if absf(u) > 0.93: t += 1.4
				v.zet(x, yy, ROTS, clampi(roundi(t), 0, 9))
	# een touw langs de trap, door ijzeren ogen
	for kant: float in [-1.0]:
		var punten: Array = []
		for i in range(0, TREDEN, 2):
			var q := trede(i)
			var x: float = q[0] + kant * (q[2] + 2.0)
			v.st([[x, q[1] + 3.0], [x, q[1] - 12.0]], 2.0, IJZER, 3)
			punten.append([x, q[1] - 11.0])
			if i < TREDEN - 1:
				var q2 := trede(minf(TREDEN - 1.0, i + 1.0))
				punten.append([q2[0] + kant * (q2[2] + 2.0), q2[1] - 7.0])
		v.slinger(punten.slice(0, -1), 1.7, HOUT, 2, {"lijn": false})

static func _schacht(v: Vel, nacht: bool) -> void:
	var licht := func(u: float) -> float: return 0.6 + 5.6 * pow(clampf((0.62 - u) / 1.62, 0.0, 1.0), 1.15) + 1.4 * clampf((u - 0.80) / 0.20, 0.0, 1.0)
	# de schacht: vijf banden
	for y in range(int(KOP) - 4, int(VOET) + 16):
		var h := half(y)
		for x in range(int(HART - h) - 1, int(HART + h) + 2):
			var u := (x + 0.5 - HART) / h
			if absf(u) > 1.0: continue
			var bol := sqrt(1.0 - u * u)
			if y > VOET + h * 0.5 * bol: continue
			var ligt := y - h * 0.46 * bol                      # op welke hoogte van de toren je kijkt
			var band := floori((ligt - KOP + 10.0) / 27.0)
			var rij: Array = ROOD if band % 2 == 0 else WIT
			var t: float = licht.call(u) + (1.0 if band % 2 == 0 else 0.0)
			# stenen: een paar voegen, en hier en daar is de verf eraf
			var laag := floori(ligt / 6.0)
			var a := asin(clampf(u, -1.0, 1.0)) * h + (5.0 if laag % 2 else 0.0)
			if (fposmod(ligt, 6.0) < 1.0 or fposmod(a, 11.0) < 0.9) and Ruis.punt(floori(a / 11.0), laag, 4) < 0.34: t += 0.9
			if Ruis.vlek(x * 1.0, ligt * 1.3, 8.0, 21) > 0.80: 
				rij = ROTS
				t += 1.0
			if y < KOP + 9: t += 2.4 * (1.0 - (y - KOP) / 9.0)          # schaduw onder de omloop
			if fposmod(ligt - KOP + 10.0, 27.0) < 1.0: t += 0.8
			v.zet(x, y, rij, clampi(floori(t + (0.5 if (x + y) % 2 else 0.0)), 0, 9))
	# ramen
	for q: Array in [[198, 92, 5.0, 11.0], [183, 132, 5.4, 12.0]]:
		v.blok(q[0] - q[2] - 1.5, q[1] - 2.5, q[0] + q[2] + 1.5, q[1] + q[3] + 1.5, WIT, 1, {"rond": 4.0})
		if nacht: for y in range(int(q[1]), int(q[1] + q[3])): for x in range(int(q[0] - q[2]) + 1, int(q[0] + q[2])): v.kleur(x, y, Palet.LICHT if y < q[1] + 6 else Palet.LICHT_D)
		else: v.blok(q[0] - q[2] + 0.5, q[1], q[0] + q[2] - 0.5, q[1] + q[3], IJZER, func(x: int, y: int) -> int: return 6 if posmod(x - y, 9) > 2 else 3, {"rond": 3.0, "kant": false})
		v.blok(q[0] - 0.6, q[1], q[0] + 0.6, q[1] + q[3], WIT, 2, {"lijn": false, "kant": false})
		v.blok(q[0] - q[2] - 2.5, q[1] + q[3], q[0] + q[2] + 2.5, q[1] + q[3] + 3.0, WIT, 2)
	# de deurlijst van steen
	v.blok(DEUR.x - 12, DEUR.y - 27, DEUR.x + 12, DEUR.y + 2, ROTS, func(x: int, y: int) -> int: return 1 + (2 if (y - int(DEUR.y)) % 7 == 0 else 0) + (1 if x < DEUR.x else 0), {"rond": 11.0})
	v.blok(DEUR.x - 8, DEUR.y - 23, DEUR.x + 8, DEUR.y + 1, IJZER, 9, {"rond": 7.5, "kant": false})
	# de omloop: een ring met een hek
	var r := 25.0
	v.ov(HART, KOP + 3, r, r * 0.46, IJZER, 5, {"kant": false})
	v.ov(HART, KOP, r, r * 0.46, WIT, 3, {})
	for i in 24:                                                  # het hek aan de achterkant
		var h := TAU * i / 24.0
		if sin(h) >= 0.0: continue
		var q := Vector2(HART + cos(h) * (r - 1.5), KOP + sin(h) * (r - 1.5) * 0.46)
		v.st([[q.x, q.y], [q.x, q.y - 10]], 1.2, IJZER, 5, {"lijn": false, "kant": false})
	# het lamphuis
	for y in range(18, int(KOP) + 4):
		for x in range(int(HART) - 15, int(HART) + 16):
			var u := (x + 0.5 - HART) / 13.0
			if absf(u) > 1.0: continue
			var bol := sqrt(1.0 - u * u)
			if y > KOP + 5.0 * bol - 1.0 or y < 20.0 + 5.0 * bol - 5.0: continue
			var ligt := y - 5.0 * bol
			if ligt > KOP - 8.0: v.zet(x, y, ROOD, clampi(roundi(licht.call(u)) + 1, 0, 9))
			else:
				var stijl := fposmod(asin(clampf(u, -1.0, 1.0)) / PI * 6.0 + 0.5, 1.0) < 0.14 or fposmod(ligt - 20.0, 12.0) < 1.0
				if stijl: v.zet(x, y, IJZER, 4 if u > 0.0 else 6)
				elif nacht: v.kleur(x, y, Palet.LICHT if absf(u) < 0.62 else Palet.LICHT_D)
				else: v.zet(x, y, K_GLAS, clampi(roundi(3.0 - u * 1.6 + (1.6 if posmod(x + y, 11) < 3 else 0.0)), 0, 9))
	if not nacht:                                                  # de lamp zelf, uit: een grote lens
		v.ov(LAMP.x, LAMP.y + 3, 5.5, 9.0, K.rij(["#FFFBE6", "#F8E6B8", "#DDC99E", "#B5A796"]), 4, {"bol": true})
		for i in 4: v.st([[LAMP.x - 5, LAMP.y - 2 + i * 3.6], [LAMP.x + 5, LAMP.y - 2 + i * 3.6]], 0.9, IJZER, 2, {"lijn": false, "kant": false})
	# de kap: een rood dak met een bol erop
	for y in range(4, 24):
		var h := 16.0 * pow(clampf((y - 3.0) / 17.0, 0.0, 1.0), 0.72)
		for x in range(int(HART - h) - 1, int(HART + h) + 2):
			var u := (x + 0.5 - HART) / maxf(1.0, h)
			if absf(u) > 1.0: continue
			if y > 18.0 + 5.4 * sqrt(1.0 - u * u): continue
			var naad := fposmod(asin(clampf(u, -1.0, 1.0)) / PI * 5.0, 1.0) < 0.10
			v.zet(x, y, ROOD, clampi(roundi(licht.call(u) + 0.6 + (1.0 if naad else 0.0)), 0, 9))
	v.ov(HART, 4.0, 3.0, 3.0, K.rij(["#FFF3C2", "#F6CF78", "#D39B50", "#A1713F"]), 2, {"bol": true})
	v.st([[HART, 2], [HART, -4]], 1.4, IJZER, 3)
	# het hek aan de voorkant
	for i in 24:
		var h := TAU * i / 24.0
		if sin(h) < 0.0: continue
		var q := Vector2(HART + cos(h) * (r - 1.0), KOP + sin(h) * (r - 1.0) * 0.46)
		v.st([[q.x, q.y + 1], [q.x, q.y - 9]], 1.4, WIT, 2 if q.x > HART else 5, {})
	for j: float in [-9.5, -4.5]:
		var boog: Array = []
		for i in 25:
			var h := PI * i / 24.0
			boog.append([HART + cos(h) * (r - 1.0), KOP + sin(h) * (r - 1.0) * 0.46 + j])
		v.st(boog, 1.6 if j < -5.0 else 1.2, WIT, func(x: int, _y: int) -> int: return 1 if x > HART else 4, {})

static var K_GLAS: Array = K.rij(["#F7FBF4", "#D5E5E6", "#A9C3CF", "#8099B0", "#62789A", "#4C5F82"])
