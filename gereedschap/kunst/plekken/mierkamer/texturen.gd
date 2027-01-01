# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het middelste kamertje van het huisje van Krul: rond, klein en roze. Net als het gangetje (plekken/slakkenhuis/texturen.gd) is de hele achtergrond een som: de wand krult naar het topje van het huisje,
## hoog in de wand, en de vloer is een ovaal van licht parelmoer. Links komt de gang binnen.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Gang := preload("res://plekken/slakkenhuis/texturen.gd")
const SOORTEN := ["kamer"]
const STEMPELS := {}
const O := Vector2i(135, 96)
const TOP := Vector2(146, 70)                 ## hier komt alles samen: het topje van het huisje
const GROEI := 1.86
const DEUR := Vector2(20, 196)                ## het midden van de opening van de gang
const DEUR_R := Vector2(33, 52)
const LAMP := Vector2(212, 98)
const ROZE := [Color("#FFF3EF"), Color("#FFE2E0"), Color("#FBCFD0"), Color("#F3B8BF"), Color("#E09CAC"), Color("#C07E95"), Color("#96607B")]
const BAAN := [[0.10, ROZE], [0.46, ROZE], [0.56, Gang.ROOM], [0.80, Gang.ORANJE], [0.88, Gang.ROOM], [1.5, ROZE]]

static func kleur(_p: Vector2i, px: Vector2i, _zaad: int, _soort: String) -> Color: return kamer(px.x + O.x, px.y + O.y)

## De achterrand van de vloer.
static func rand(x: float) -> float: return 228.0 + 0.0021 * (x - 138.0) * (x - 138.0)

static func kamer(x: int, y: int) -> Color:
	var px := x + 0.5
	var py := y + 0.5
	var deur := Vector2((px - DEUR.x) / DEUR_R.x, (py - DEUR.y) / DEUR_R.y).length()
	if deur < 1.14 and py < rand(px) + 6.0: return _deur(x, y, deur)
	if py > rand(px): return _vloer(x, y)
	var d := Vector2(px - TOP.x, (py - TOP.y) * 1.10)
	var r := maxf(0.8, d.length())
	var h := atan2(d.y, d.x)
	r *= 1.0 + 0.014 * sin(h * 3.0 + 0.6)
	var s := log(r / 30.0) / log(GROEI) - h / TAU
	var u := s - floorf(s)
	var rij: Array = ROZE
	var uu := u + (Ruis.vlek(h * 8.0 + 300.0, u * 3.0 + floorf(s) * 5.0, 1.0, 4) - 0.5) * 0.02
	for b: Array in BAAN:
		if uu < b[0]:
			rij = b[1]
			break
	var t := 1.9
	t += 2.2 * (1.0 - smoothstep(0.0, 0.16, u))                    # onder de rand van de winding erbinnen
	t -= 0.9 * exp(-pow((u - 0.58) / 0.20, 2.0))                   # en dan bolt hij naar het licht
	t += 0.7 * smoothstep(0.82, 0.95, u)
	t -= 1.25 * exp(-Vector2(px - LAMP.x, py - LAMP.y).length() / 62.0)
	t += 0.9 * smoothstep(150.0, 20.0, px) + 0.55 * smoothstep(196.0, 236.0, py)
	var lijn := fposmod((h + 0.50 * u) * 26.0 / TAU, 1.0)           # groeilijnen
	if lijn < 0.08: t += 0.45
	elif lijn < 0.18: t -= 0.25
	var glans := Ruis.wolk(h * 13.0 + 700.0, u * 30.0 + floorf(s) * 40.0, 8.0, 11)
	t -= 0.8 * smoothstep(0.54, 0.74, glans)
	var nr := clampi(Gang.trap(t, x, y), 0, 6)
	var c: Color = rij[nr]
	if nr < 3 and glans > 0.60: c = c.lerp(Color("#D6F2E6") if Ruis.vlek(h * 7.0 + 500.0, u * 5.0, 3.0, 3) > 0.5 else Color("#E4DAF6"), 0.34 if glans > 0.67 else 0.17)
	if u > 0.955 and r > 9.0: c = Gang.ROOM[0] if u > 0.978 else Gang.ROOM[1]
	elif u < 0.02 and r > 9.0: c = c.darkened(0.20)
	if r < 9.0: c = Gang.ROOM[0] if r < 4.0 else (ROZE[1] if r < 7.0 else ROZE[3])
	return c

static func _vloer(x: int, y: int) -> Color:
	var px := x + 0.5
	var py := y + 0.5
	var diep := py - rand(px)
	var d := Vector2((px - 138.0) / 2.0, py - 296.0)
	var r := d.length()
	var h := atan2(d.y, d.x)
	var t := 1.5 - 0.6 * smoothstep(0.5, 0.75, Ruis.wolk(x * 0.45, y * 1.9, 24.0, 7)) + 1.1 * pow(absf(px - 146.0) / 150.0, 2.2) + 0.5 * smoothstep(330.0, 360.0, py)
	t += 1.7 * (1.0 - smoothstep(0.0, 9.0, diep))                  # waar de wand op de vloer staat
	var ring := fposmod(r / 15.0 + 0.04 * sin(h * 5.0), 1.0)
	if ring < 0.07: t += 0.55
	elif ring < 0.16: t -= 0.35
	if fposmod(h * 22.0 / TAU, 1.0) < 0.05 and r > 22.0: t += 0.30
	var nr := clampi(Gang.trap(t, x, y), 0, 6)
	var c: Color = (Gang.ROOM[nr] as Color).lerp(ROZE[nr], 0.30 if fposmod(r / 30.0, 1.0) < 0.5 else 0.10)
	return c

## De opening van de gang: een dikke lip, en erachter loopt hij in een bocht het donker in. Het licht van het lampje komt de bocht om.
static func _deur(x: int, y: int, r: float) -> Color:
	if r > 1.0:
		var k := (r - 1.0) / 0.14
		var licht := (x + 0.5 - DEUR.x) / DEUR_R.x * 0.7 - (y + 0.5 - DEUR.y) / DEUR_R.y * 0.6
		var nr := clampi(Gang.trap((2.6 if k > 0.78 else 0.9) - licht * 1.2 + (1.4 if k < 0.16 else 0.0), x, y), 0, 5)
		return Gang.ROOM[nr]
	# dezelfde som als in het gangetje zelf: je ziet waar je vandaan kwam, een bocht verder
	var qx := x - DEUR.x
	var qy := y - DEUR.y
	var c := Gang.parel(roundi(Gang.MIDDEN.x - 20.0 + qx * 1.5), roundi(Gang.MIDDEN.y + 6.0 + qy * 1.22))
	var donker := 0.16 + 0.30 * smoothstep(0.80, 1.0, r)
	c = c.lerp(Gang.DIEP, clampi(Gang.trap(donker * 8.0, x, y), 0, 8) / 8.0)
	var gloed := exp(-Vector2((qx + 12.0) / 24.0, (qy - 20.0) / 26.0).length() * 1.5)            # het licht van het lampje komt de bocht om
	return c.lerp(Color("#FFDC96"), clampi(Gang.trap(gloed * 4.0, x, y), 0, 4) / 9.0)
