# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van het huis van Das: de wand met de zware balk en de donkere planken erboven, het gevlochten kleed, en wat je door raam en deur ziet.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["wand", "kleed", "uitzicht", "haardsteen"]

const RECHTS := 420              ## de rechter muur begint in plekbouw.gd zoveel voxels verderop
const BALK := 65                 ## onderkant van de balk rondom, in voxels
const LAMBRI := 16
const KLEED := Vector2(86, 50)   ## het midden van het gevlochten kleed
const KLEED_R := 22.0
const ONDER := 230               ## de voet van het uitzicht, in pixelrijen

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"kleed": return _kleed(p)
		"uitzicht": return _uitzicht(p.x, ONDER - 1 - p.y)
		"haardsteen": return _haardsteen(p, zaad)
	return _wand(p, px, zaad)

# ------------------------------------------------------------------ de wand

static func _wand(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var rechts := p.x >= RECHTS
	var a := p.x - RECHTS if rechts else p.x
	var y := p.y
	if y >= BALK + 7: return _zoldering(a, y, zaad)
	if y >= BALK:
		var h := y - BALK
		if h == 6: return Palet.HOUT[2]
		if h == 0: return Palet.HOUT[6]
		var n := Ruis.punt(h * 7 + int(rechts) * 90, a >> 3, zaad + 4)
		if posmod(a, 29) == 0 and h < 6: return Palet.HOUT[5]
		return Palet.HOUT[5].lerp(Palet.HOUT[4], 0.45) if n < 0.16 else (Palet.HOUT[4] if n < 0.86 else Palet.HOUT[3].lerp(Palet.HOUT[4], 0.4))
	if y < LAMBRI:                                       # geschilderde planken tot heuphoogte
		if y == LAMBRI - 1: return LAK[0]
		if y == LAMBRI - 2: return LAK[2]
		var plank := posmod(a + 2, 6)
		if plank == 0: return LAK[3]
		var t := Ruis.punt(floori((a + 2) / 6.0), 3, zaad)
		return LAK[1].lerp(LAK[2], 0.2 + t * 0.35)
	# gladgestreken leem, met hier en daar een lichtere of donkerdere plek
	var c: Color = Palet.PLEISTER[0].lerp(Palet.PLEISTER[1], 0.55)
	var w := Ruis.wolk(a + (300 if rechts else 0), y * 1.2, 15.0, zaad + 2)
	if w > 0.64: c = Palet.PLEISTER[0].lerp(Palet.PLEISTER[1], 0.15)
	elif w < 0.34: c = Palet.PLEISTER[1].lerp(Palet.PLEISTER[2], 0.40)
	if y == LAMBRI: c = c.lerp(Palet.PLEISTER[3], 0.55)
	if y >= BALK - 3: c = c.lerp(Palet.PLEISTER[4], 0.42 if y >= BALK - 1 else 0.22)        # de schaduw van de balk
	return c

const LAK := [Color("#C6DDC3"), Color("#A3C6A9"), Color("#8FB59B"), Color("#719A85")]

## Boven de balk begint het dak: liggende planken met schuine spanten ervoor. Naar boven toe steeds donkerder.
static func _zoldering(a: int, y: int, zaad: int) -> Color:
	var h := y - BALK - 7
	var d := clampf(floorf(h / 9.0) * 0.10, 0.0, 0.55)
	const DIEP := Color("#4A3834")
	var spant := posmod(a * 2 + h + 9, 56)
	if h >= 1 and spant < 9:
		var k: Color = Palet.HOUT[3].lerp(Palet.HOUT[4], 0.55) if spant > 6 else (Palet.HOUT[4] if spant > 1 else Palet.HOUT[5])
		return k.lerp(DIEP, d)
	var rij := floori(h / 7.0)
	var c: Color = Palet.HOUT[5].lerp(Palet.HOUT[6], 0.12 + 0.38 * Ruis.punt(rij, floori((a + rij * 17) / 40.0), zaad))
	if posmod(h, 7) == 0: c = DIEP
	elif Ruis.punt(a >> 3, h, zaad + 5) < 0.10: c = c.lerp(Palet.HOUT[6], 0.6)
	if h < 3 or (spant >= 9 and spant < 14): c = c.lerp(DIEP, 0.45)        # de schaduw van een spant
	return c.lerp(DIEP, d)

# ------------------------------------------------------------------ op de vloer

## Een rond kleed van gevlochten repen stof: rustig groen, met een rand.
static func _kleed(p: Vector2i) -> Color:
	var q := Vector2(p) - KLEED
	var r := q.length()
	var ring := int(r / 2.0)
	var c: Color = KL[0] if ring % 2 else KL[1]
	if r > KLEED_R - 2.2: c = Palet.PLEISTER[0]
	elif r > KLEED_R - 4.6: c = KL[3]
	elif r > KLEED_R - 6.4: c = Palet.PLEISTER[1]
	elif ring == 4: c = KL[2]
	var vlecht := posmod(int(q.angle() * maxf(2.0, r) * 0.5 + ring * 0.5 + 200.0), 2)
	return c.lerp(Palet.HOUT[4], 0.10) if vlecht else c

const KL := [Color("#BCD6C2"), Color("#AECBB6"), Color("#D5E4D2"), Color("#D98D77")]

## De stenen plaat voor het vuur, met een beetje as.
static func _haardsteen(p: Vector2i, zaad: int) -> Color:
	var ry := floori(p.y / 11.0)
	var ax := p.x + (5 if ry & 1 else 0)
	var t := Ruis.punt(floori(ax / 11.0), ry, zaad)
	var c: Color = Palet.ROTS[1].lerp(Palet.ROTS[2], 0.2 + 0.6 * t)
	if posmod(ax, 11) == 0 or posmod(p.y, 11) == 0: return Palet.ROTS[3]
	if Ruis.punt(p.x, p.y, zaad + 8) < 0.05: return Palet.ROTS[3].lerp(c, 0.4)
	return c

# ------------------------------------------------------------------ buiten

const LEEG := Color(0, 0, 0, 0)

## x en y zijn pixels van het beeld. Door het raam zie je de heuvel, door de open deur het pad naar de tuin.
static func _uitzicht(x: int, y: int) -> Color:
	return _heuvel(x - 4, y - 11) if x < 210 else _tuin(x - 10, y - 13)

static func _heuvel(x: int, y: int) -> Color:
	const M := Vector2(158, 139)
	const R := Vector2(48, 50)
	# een boom op de top
	var b := Vector2((x - 162) / 6.4, (y - 82) / 5.8)
	if b.length() < 1.0: return Palet.LOOF[2] if b.x - b.y > 0.35 else (Palet.LOOF[3] if b.x - b.y > -0.55 else Palet.LOOF[4])
	if x in [161, 162] and y > 86 and y < 93: return Palet.HOUT[4]
	# het pad dat erheen slingert
	var q := (Vector2(x, y) - M) / R
	if q.length() < 1.0:
		var t := (y - 90.0) / 40.0
		var pad := 160.0 + sin(t * 7.5) * (3.0 + 13.0 * t)
		if absf(x - pad) < 0.9 + t * 1.8 and t > 0.0: return Palet.ZAND[1]
		if absf(x - pad) < 1.9 + t * 1.8 and t > 0.0: return Palet.ZAND[3]
		if y > 128: return LOOF_D if (x + y) % 5 else Palet.LOOF[4]
		for s: Array in [[143, 103], [147, 106], [178, 108], [150, 112]]:        # schaapjes
			if absi(x - s[0]) <= 1 and y in [s[1], s[1] + 1]: return Palet.WITHOUT[0]
			if x == s[0] + 2 and y == s[1]: return Palet.STEEN[5]
		var l := q.x * 0.7 - q.y
		if l > 0.92: return Palet.GRAS[1]
		if Ruis.wolk(x, y * 2, 9.0, 3) > 0.62: return Palet.GRAS[2]
		return Palet.GRAS[2].lerp(Palet.GRAS[3], 0.7) if l > 0.35 else Palet.GRAS[3]
	return LEEG

const LOOF_D := Color("#5E9468")

## De tuin achter de deur: een heg, gras, en stapstenen.
static func _tuin(x: int, y: int) -> Color:
	var heg := 156 + int(2.0 * sin(x * 0.7)) + int(Ruis.punt(x / 3, 1, 5) * 3.0)
	if y < heg - 15: return LEEG
	if y < heg: return [Palet.LOOF[2], Palet.LOOF[3], Palet.LOOF[4]][clampi(int((y - heg + 15) / 5.0 + Ruis.punt(x / 2, y / 2, 3) * 0.9), 0, 2)]
	if y < heg + 2: return Palet.GRAS[5]
	for s: Array in [[238, 214, 8.0], [230, 203, 7.0], [238, 193, 6.0], [231, 184, 5.2], [237, 176, 4.4], [232, 169, 3.6]]:
		var d := Vector2((x - s[0]) / s[2], (y - s[1]) / (s[2] * 0.52)).length()
		if d < 1.0: return Palet.STEEN[0] if y < s[1] else Palet.STEEN[1]
		if d < 1.28 and y > s[1]: return Palet.GRAS[5]
	var bloem := Ruis.punt(x, y, 9)
	if bloem < 0.018: return Palet.WITHOUT[0]
	if bloem > 0.988: return Palet.GEEL[2]
	return Palet.GRAS[2] if Ruis.wolk(x, y * 2, 8.0, 5) > 0.52 else Palet.GRAS[3]
