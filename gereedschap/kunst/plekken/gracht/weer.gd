# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De lucht van Monding: laag licht van rechts en altijd weer op komst. Alle plekken van de havenstad gebruiken deze lucht.
const Ruis := preload("res://kern/ruis.gd")

const DAG := [Color("#7FAFD6"), Color("#93BEDC"), Color("#ABCDE0"), Color("#C5DADF"), Color("#DDE3D8"), Color("#F0E5CB"), Color("#FADFB6"), Color("#FCD3A2")]
const DAG_HOGER := [Color("#5A8EC0"), Color("#6699C8"), Color("#73A5D0"), Color("#7FAFD6")]
const AVOND := [Color("#252C5E"), Color("#30366C"), Color("#40437C"), Color("#575189"), Color("#776294"), Color("#A2789B"), Color("#D0959A"), Color("#F2B692")]
const AVOND_HOGER := [Color("#171D45"), Color("#1B214C"), Color("#202655"), Color("#252C5E")]
const NACHT := [Color("#1C2348"), Color("#222A53"), Color("#2A335F"), Color("#343E6B"), Color("#414B77"), Color("#515A83")]
const NACHT_HOGER := [Color("#11162F"), Color("#141A38"), Color("#181E40"), Color("#1C2348")]

## Vier wolkenkleuren per soort, van dichtbij en hoog (0) tot ver weg en laag (2): schaduw, midden, licht, rand in de zon.
const TINT := {
	"dag": [["#9DB0C8", "#B9C8D8", "#DCE1E2", "#FFF6E4"], ["#B4C3D3", "#CCD6DD", "#E9E8E0", "#FFF3DC"], ["#CFD5D8", "#E0DFD8", "#F3E9D6", "#FFF0D2"]],
	"avond": [["#4B4880", "#605890", "#83709E", "#C08CA0"], ["#6C5F94", "#86709C", "#AD84A0", "#E2A39A"], ["#9A7A9E", "#B88A9C", "#D99C9A", "#F6BD9A"]],
	"nacht": [["#242B50", "#2C345B", "#363F68", "#454E78"], ["#2A3259", "#333C64", "#3E4770", "#4D567F"], ["#343D65", "#3D466F", "#48517A", "#575F88"]],
}

## Een dikke stapelwolk met een platte onderkant, op (x, y) = het midden van de onderkant. `nr`: 0 dichtbij, 2 ver. De zon staat op `zon` (pixels opzij).
static func wolk(plek, x: int, y: int, breed: int, z: int, nr := 0, soort := "", zon := 330) -> void:
	if soort == "": soort = "avond" if plek.avond else "dag"
	var k: Array = TINT[soort][nr].map(func(q: String) -> Color: return Color(q))
	var bol: Array = []
	var n := 4 + breed / 12
	for i in n:
		var t := (i + 0.5) / n
		var r := breed * (0.06 + 0.12 * sin(t * PI)) + breed * 0.07 * Ruis.punt(i, 1, z)
		bol.append(Vector3(x - breed / 2.0 + breed * t, y - r * 0.45 - breed * 0.09 * sin(t * PI) * (0.6 + 0.8 * Ruis.punt(i, 2, z)), r))
	var kant := 0.5 if x < zon else -0.5
	for py in range(y - breed, y + 1):
		for px in range(x - breed * 3 / 4, x + breed * 3 / 4):
			var beste := -9.0
			var licht := 0.0
			for q: Vector3 in bol:
				var d := Vector2(px - q.x, py - q.y)
				var a := 1.0 - d.length() / q.z
				if a > 0.0 and a * q.z > beste:
					beste = a * q.z
					licht = (d.x * kant - d.y) / q.z
			if beste < 0.0: continue
			var voet := (y - py) / (breed * 0.22)
			var t2 := licht * 0.75 + voet * 0.5 - 0.1 + ((px + py) % 2) * 0.05
			plek.punt(px, py, k[3 if t2 > 0.92 else (2 if t2 > 0.55 else (1 if t2 > 0.12 else 0))])

## Dunne veegjes hoog in de lucht.
static func veeg(plek, x: int, y: int, breed: int, z: int, kleur: Color, sterk := 0.5) -> void:
	for py in range(y - 3, y + 4):
		for px in range(x - breed / 2, x + breed / 2):
			var u := absf(px - x) / (breed / 2.0)
			var m := y + (Ruis.vlek(px, 3.0, 19.0, z) - 0.5) * 5.0
			var half := (1.0 - u) * (1.0 + 1.6 * Ruis.vlek(px, 9.0, 11.0, z + 2))
			if absf(py - m) < half: plek.punt(px, py, kleur, sterk if absf(py - m) < half * 0.5 else sterk * 0.5)
