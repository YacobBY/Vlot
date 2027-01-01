# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De platte rots waar je op loopt, met scheuren en natte plekken, en de kant ervan: boven droog, onder nat en groen van het wier.
const Ruis := preload("res://kern/ruis.gd")
const K := preload("res://plekken/onderwater/kwast.gd")
const SOORTEN := ["plaat", "klif", "plas"]
const O := Vector2i(135, 104)
const DIEP := 24

static var ROTS: Array = K.rij(["#FBF0DE", "#EBDACB", "#D3C2BE", "#B5A7AF", "#958B9E", "#78728A", "#5F5B77", "#4B4863"])
static var WIER: Array = K.rij(["#C9D38E", "#9CB079", "#73906E", "#546F65", "#425962"])
const STEMPELS := {
	"wiertje": ["m.M.", ".Mm.", "M.M."],
	"schelpje": [".tW", "tWs"],
	"steentje_a": [".ts.", "tssS", ".SS."],
	"grasje": ["h..g.", ".gh.G", ".GGG."],
}

static func kleur(_p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var x := px.x + O.x
	var y := px.y + O.y
	if soort == "klif": return _klif(px.x, px.y)
	if soort == "plas":
		var s := Ruis.vlek(x + y * 0.5, y * 3.0, 12.0, 6)
		return Color("#B9C3D0") if s > 0.62 else (Color("#98A6BC") if s > 0.3 else Color("#8292AD"))
	var wx := x + (Ruis.vlek(x, y * 2.0, 15.0, zaad + 8) - 0.5) * 14.0
	var wy := y + (Ruis.vlek(x, y * 2.0, 15.0, zaad + 9) - 0.5) * 7.0
	var kx := floori(wx / 44.0)
	var ky := floori(wy / 21.0)
	var a := 1e9
	var b := 1e9
	var wie := 0
	var q := Vector2.ZERO
	for i in range(-1, 2):
		for j in range(-1, 2):
			var h := Ruis.heel(kx + i, ky + j, zaad + 3)
			var d := Vector2(wx - (kx + i) * 44 - 4 - h % 36, (wy - (ky + j) * 21 - 2 - (h >> 6) % 17) * 2.0)
			var l := d.length()
			if l < a:
				b = a
				a = l
				wie = h >> 12
				q = d
			elif l < b: b = l
	var rand := b - a
	var t := 2.3 + (wie % 5) * 0.32 + (Ruis.wolk(x, y * 2.0, 24.0, 5) - 0.5) * 1.9 + 0.9 * clampf((150.0 - x) / 130.0, 0.0, 1.0)
	if rand < 1.7: t += 2.3
	elif rand < 4.2: t += -0.9 if q.x - q.y > 0.0 else 0.6
	var h2 := Ruis.heel(x, y, 7) % 90
	if h2 == 0: t += 1.2
	elif h2 == 1: t -= 0.9
	return K.toon(ROTS, clampf(t, 0.0, 9.0), x, y)

## De steile kant: px.x langs de rand, px.y = hoe hoog boven de vloer (onder nul dus). De engine telt van de vloer naar beneden.
static func _klif(x: int, hoog: int) -> Color:
	var diep := -hoog
	var blok := floori((x + Ruis.vlek(x, diep, 9.0, 4) * 9.0) / 13.0)
	var t := 2.6 + Ruis.punt(blok, floori((diep + blok * 5) / 11.0), 6) * 1.8 + diep * 0.07
	if posmod(x + int(Ruis.vlek(x, diep, 9.0, 4) * 9.0), 13) == 0: t += 1.6
	if diep < 2: t -= 1.6
	var groen := Ruis.vlek(x, diep * 2.0, 6.0, 12) + (diep - 15.0) * 0.07
	if groen > 0.72: return K.toon(WIER, clampf(4.0 + diep * 0.10, 0.0, 9.0), x, diep)
	return K.toon(ROTS, clampf(t, 0.0, 9.0), x, diep)
