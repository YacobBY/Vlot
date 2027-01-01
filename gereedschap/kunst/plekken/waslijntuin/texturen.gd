# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het dorp in de sneeuw, van ver: daken met een pak sneeuw erop, hier en daar een lichtje. Voor verte("eigen/dorp", voet, 30).
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["dorp"]
const STEMPELS := {}
const MUUR := [Color("#EBD3BC"), Color("#D9A48F"), Color("#F0E2C4"), Color("#C9D6DC"), Color("#E3BDA6")]

static func kleur(p: Vector2i, _px: Vector2i, zaad: int, _soort: String) -> Color:
	for rij in 2:                                   # de voorste huizen eerst
		for i in range(floori(p.x / 19.0) - 2, floori(p.x / 19.0) + 3):
			var r := Ruis.heel(i, rij, zaad)
			var cx := i * 19 + 9 + r % 6 + rij * 9
			var half := 7 + r / 7 % 3
			var muur := 6 + r / 11 % 4 + rij * 5
			var dak := 8 + r / 17 % 4
			var x := absi(p.x - cx)
			if p.y < muur and x <= half:
				var c: Color = MUUR[r / 5 % 5]
				if (p.x - cx) in [-3, -2, 2, 3] and p.y in [muur - 4, muur - 3]: return Palet.LICHT if r / 3 % 3 else Palet.BLAUW[3]
				if p.x - cx < -half + 2: c = c.darkened(0.06)
				return c if p.y < muur - 1 else c.darkened(0.16)
			var hoog := p.y - muur
			if hoog >= 0 and hoog <= dak and x <= half + 1 - int(hoog * float(half) / dak):
				if r / 23 % 4 == 0 and hoog in [3, 4] and p.x < cx: return Palet.DAKPAN[2]
				return Palet.SNEEUW[0] if p.x >= cx - 1 or hoog > dak - 2 else Palet.SNEEUW[2]
			if r % 3 == 0 and p.x - cx in [half - 4, half - 3, half - 2] and hoog > 0 and hoog < dak + 2: return Palet.SNEEUW[0] if hoog == dak + 1 else Palet.BAKSTEEN[3]
	return Color(0, 0, 0, 0)
