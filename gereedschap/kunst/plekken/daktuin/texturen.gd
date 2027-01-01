# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar je op staat in de daktuin: warm grind op het platte dak, een loopplank van latten, en zacht groen vetkruid waar de tuin het dak al heeft overgenomen.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["grind", "vlonder", "kruid", "schaduw"]
const GRIND := [Color("#FBEFD9"), Color("#F1E1CB"), Color("#E6D3C0"), Color("#D8C2B4"), Color("#C4ACA6")]
const LAT := [Color("#F0D6AE"), Color("#E2C199"), Color("#CFA981"), Color("#B38D6C"), Color("#8F6F5B")]
const KRUID := [Color("#DCEAA4"), Color("#BFD98C"), Color("#9FC57C"), Color("#82AE73"), Color("#F2C9A0")]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"vlonder":                                                       # latten langs z, met een kier ertussen
			var lat := posmod(p.x, 4)
			if lat == 0: return LAT[4]
			if posmod(p.y, 17) == 0 and lat == 2: return LAT[3]
			var t := Ruis.punt(floori(p.x / 4.0), floori(p.y / 17.0), zaad)
			return LAT[1 if t < 0.5 else 2] if Ruis.vlek(p.x * 3.0, p.y * 0.5, 6.0, zaad) < 0.62 else LAT[0]
		"kruid":
			var t := Ruis.punt(p.x, p.y, zaad)
			if t > 0.975: return KRUID[4]
			var w2 := Ruis.vlek(p.x, p.y, 6.0, zaad)
			return KRUID[0] if t > 0.90 else (KRUID[1] if w2 > 0.56 else (KRUID[3] if w2 < 0.30 else KRUID[2]))
		"schaduw": return Color("#B7A19C")
	var w := Ruis.wolk(p.x, p.y, 20.0, zaad)
	var r := Ruis.punt(px.x >> 1, px.y, zaad + 2)
	var i := 0 if w > 0.56 else (1 if w > 0.38 else 2)
	if r < 0.07: i += 2
	elif r > 0.95: i -= 1
	return GRIND[clampi(i, 0, 4)]
