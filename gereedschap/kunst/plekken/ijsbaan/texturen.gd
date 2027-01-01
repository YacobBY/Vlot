# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Sneeuw en ijs in laag winterlicht. px is hier de pixel ten opzichte van de oorsprong van de plek, dus het ijs weet hoe ver weg het is: achteraan spiegelt het de lucht, vooraan is het groen en diep.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["sneeuw", "pad", "ijs", "stuif"]
const SNEEUW := [Color("#FFFCF6"), Color("#FDF5EF"), Color("#F3EEF3"), Color("#E3E4F0"), Color("#CFD6EA"), Color("#B9C4E0")]
const IJS := [Color("#F1F8F4"), Color("#D5EBEA"), Color("#BBDDE0"), Color("#A3CFD7"), Color("#8DBFCC"), Color("#79AEC0"), Color("#689DB3")]
const GLOED := Color("#F9C596")

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	if soort == "ijs": return ijs(px, zaad)
	var w := Ruis.wolk(p.x, p.y, 22.0, zaad)
	if soort == "pad":
		var t := Ruis.wolk(p.x, p.y, 5.0, zaad + 2)
		return SNEEUW[4] if t > 0.62 else (SNEEUW[3] if t > 0.40 else SNEEUW[2])
	if soort == "stuif":
		return SNEEUW[1] if Ruis.wolk(p.x, p.y, 6.0, zaad + 4) > 0.5 else SNEEUW[2]
	if Ruis.heel(px.x, px.y, zaad + 3) % 210 == 0: return SNEEUW[3] if w > 0.5 else SNEEUW[0]
	return SNEEUW[0] if w > 0.50 else (SNEEUW[1] if w > 0.30 else SNEEUW[2])

static func ijs(px: Vector2i, zaad: int) -> Color:
	var diep := clampf((px.y - 10.0) / 230.0, 0.0, 1.0)              # 0 = aan de einder, 1 = vlak voor je voeten
	# brede, rustige banen: de lucht in het ijs
	var v := Ruis.vlek(px.x + px.y * 0.9, px.y * 2.6, 64.0, zaad + 1) * 0.62 + Ruis.vlek(px.x * 0.6, px.y * 3.4, 26.0, zaad + 2) * 0.38
	var t := 1.2 + diep * 2.9 + (v - 0.5) * 3.2
	var i := clampi(int(t), 0, IJS.size() - 1)
	var rest := t - int(t)
	if rest > 0.84 and (px.x + px.y) % 2 == 0: i = mini(i + 1, IJS.size() - 1)
	var c: Color = IJS[i]
	# een schuine glans, zoals op een ruit
	var g := posmod(px.x * 2 + px.y * 5 + int(Ruis.vlek(px.x, px.y, 70.0, zaad + 5) * 60.0), 331)
	if g < 26 and i > 1 and v > 0.35: c = IJS[i - 1]
	# luchtbelletjes die vastgevroren zijn
	var q := Vector2i(floori(px.x / 7.0), floori(px.y / 5.0))
	if Ruis.punt(q.x, q.y, zaad + 8) < 0.07 and Ruis.vlek(px.x, px.y * 2.0, 40.0, zaad + 9) > 0.55:
		if px.x - q.x * 7 == Ruis.heel(q.x, q.y, 3) % 6 and px.y - q.y * 5 == Ruis.heel(q.x, q.y, 4) % 4: return IJS[0]
	# warm licht van de zon op het verre ijs
	var warm := clampf(0.74 - diep * 2.5, 0.0, 0.7)
	if warm > 0.0: c = c.lerp(GLOED, floorf(warm * 6.0 + ((px.x + px.y) % 2) * 0.5) / 6.0)
	return c
