# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De binnenkant van het huisje van Krul: een krul van parelmoer die naar binnen toe kleiner en donkerder wordt. De hele achtergrond is een som: elke pixel vraagt waar hij
## in de krul ligt. `s` telt de rondjes (een geheel getal = de rand tussen twee gangen), `u` is hoe ver je tussen de binnenrand (0) en de buitenrand (1) van een gang zit.
## De voorste gang, onder in beeld, is de vloer.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["parel"]
const STEMPELS := {}

const O := Vector2i(135, 96)                  ## de pixel van voxel (0, 0, 0)
const MIDDEN := Vector2(163, 121)
const GROEI := 2.42                           ## zoveel keer zo groot na een rondje
const RAND := 104.0                           ## zo ver onder het midden ligt de rand van de vloer

const ORANJE := [Color("#FFE9CF"), Color("#FFD9AE"), Color("#FAC38D"), Color("#F0AA74"), Color("#DB9065"), Color("#BC765C"), Color("#935A54")]
const ROOM := [Color("#FFFCF2"), Color("#FFF5E3"), Color("#FBE9D0"), Color("#F0D7BC"), Color("#DEBFA9"), Color("#C2A097"), Color("#9A7B7F")]
const ROZE := [Color("#FFF0EC"), Color("#FFDFDC"), Color("#FAC8C9"), Color("#EEADB4"), Color("#D790A0"), Color("#B5748B"), Color("#8B5872")]
const DIEP := Color("#3A2740")
## De banen van binnenrand naar buitenrand: [tot waar, welke kleur].
const BAAN := [[0.13, ROZE], [0.20, ROOM], [0.43, ORANJE], [0.52, ROOM], [0.74, ROZE], [0.82, ROOM], [0.95, ORANJE], [1.03, ROOM], [1.22, ROZE], [1.5, ROOM]]

const _B := [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
## Rond af op een trap, om en om met de volgende: zo blijft het pixelwerk.
static func trap(t: float, x: int, y: int) -> int: return floori(t + 0.5 + (_B[posmod(y, 4)][posmod(x, 4)] / 16.0 - 0.47) * 0.20)

## [u, afstand tot het midden, hoek, en de hoek langs de gang: die loopt door, van voor tot in het midden].
static func plek(x: float, y: float) -> Vector4:
	var d := Vector2(x + 0.5 - MIDDEN.x, (y + 0.5 - MIDDEN.y))
	var r := maxf(0.6, d.length())
	var h := atan2(d.y, d.x)
	r *= 1.0 + 0.012 * sin(h * 3.0 + 1.0)
	var s := log(r / RAND) / log(GROEI) - (h - PI / 2.0) / TAU
	var n := floorf(s)
	if n >= 1.0 and h > 0.0 and h < 2.9: n = 0.0                     # de vloer houdt voor in beeld niet op
	return Vector4(s - n, r, h, h + TAU * n)

## Omgekeerd: de pixel in de gang bij hoek `th` (langs de gang) en `u`.
static func punt(th: float, u: float) -> Vector2:
	var r := RAND * pow(GROEI, (th - PI / 2.0) / TAU + u)
	return MIDDEN + Vector2(cos(th), sin(th)) * r

static func kleur(_p: Vector2i, px: Vector2i, _zaad: int, _soort: String) -> Color: return parel(px.x + O.x, px.y + O.y)

static func parel(x: int, y: int) -> Color:
	var q := plek(x, y)
	var u := q.x
	var r := q.y
	var h := q.z
	var th := q.w
	var vloer := smoothstep(0.17, 0.30, u) * smoothstep(234.0, 262.0, y + absf(x - 135.0) * 0.10) if h > 0.0 and r > RAND * 0.95 else 0.0
	# welke baan
	var uu := u + (Ruis.vlek(th * 9.0 + 400.0, u * 3.0, 1.0, 4) - 0.5) * 0.02
	var rij: Array = ROOM
	for b in BAAN:
		if uu < b[0]:
			rij = b[1]
			break
	# hoe licht: onder de rand van de gang erbinnen is het donker, dan bolt de wand naar het licht toe
	var t := 2.2
	t += 2.8 * (1.0 - smoothstep(0.0, 0.17, u))
	t -= 1.0 * exp(-pow((u - 0.62) / 0.17, 2.0))
	t += 0.9 * smoothstep(0.80, 0.94, u) * float(vloer == 0.0)
	t -= 0.55 * sin(h) + 0.25 * cos(h)
	# groeilijnen, dwars over de gang
	var lijn := fposmod((th + 0.55 * u + 0.25 * u * u) * 30.0 / TAU, 1.0)
	if lijn < 0.09: t += 0.6
	elif lijn < 0.20: t -= 0.3
	# glans van parelmoer: lange vegen met de gang mee
	var glans := Ruis.wolk(th * 15.0 + 900.0, u * 34.0, 8.0, 11)
	t -= 0.9 * smoothstep(0.52, 0.74, glans)
	if vloer > 0.0:
		var v := 1.30 - 0.5 * smoothstep(0.5, 0.75, Ruis.wolk(x * 0.45, y * 1.9, 24.0, 7)) + 1.4 * pow(absf(x - 138.0) / 150.0, 2.4) + 0.6 * smoothstep(326.0, 360.0, y)
		if lijn < 0.05: v += 0.5
		t = lerpf(t, v, vloer)
	var nr := clampi(trap(t, x, y), 0, 6)
	var c: Color = rij[nr]
	if vloer > 0.0: c = c.lerp(ROOM[nr], 0.5 if vloer > 0.55 else 0.25)
	# een zweem mint en lila in de glans
	if nr < 3 and glans > 0.60: c = c.lerp(Color("#D6F2E6") if Ruis.vlek(th * 7.0 + 500.0, u * 5.0, 3.0, 3) > 0.5 else Color("#E4DAF6"), 0.34 if glans > 0.67 else 0.17)
	# de rand van een gang: een dikke, glanzende lip
	var lip := u > 0.945 and vloer == 0.0
	if lip: c = ROOM[0] if u > 0.974 else (ROOM[1] if u > 0.960 else ROOM[4])
	elif u < 0.022: c = c.darkened(0.25)
	# naar het midden toe steeds donkerder; de lip blijft het langst te zien
	var donker := 1.0 - smoothstep(5.0, 66.0, r)
	var k := clampi(trap(donker * 8.0, x, y), 0, 8) / 8.0
	if k > 0.0: c = c.lerp(DIEP, k * (0.97 if not lip else 0.62))
	return c
