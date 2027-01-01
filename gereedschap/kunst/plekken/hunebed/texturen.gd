# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De hei in bloei, en het losse zand van de paden. Dichtbij zie je elk polletje; ver weg wordt het een paarse deken in de nevel.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["hei", "zand", "kort"]
const O := Vector2i(135, 104)
const EINDER := 126

const PAARS := [Color("#F0D3EC"), Color("#DDB2DE"), Color("#C592CE"), Color("#A878BA"), Color("#8B65A3"), Color("#6F558B"), Color("#584A74")]
const ROZE := [Color("#FADAE4"), Color("#EFB9D0"), Color("#DD99BD"), Color("#C17FAB"), Color("#9F6B98"), Color("#7C5A85"), Color("#5E4C70")]
const GROEN := [Color("#E0E3A4"), Color("#C3CD8C"), Color("#A2B37C"), Color("#829870"), Color("#687F68"), Color("#546861"), Color("#465558")]
const ZAND := [Color("#FFF5DC"), Color("#FBE8C6"), Color("#F2D8B2"), Color("#E4C4A0"), Color("#CDAA92"), Color("#B0918A"), Color("#937C84")]
const STEMPELS := {
	"heipol": ["..v.p..", ".vpvVv.", "VvVvVPV", ".HVHVH.", "..HHH.."],
	"heipolletje": [".v.p.", "vVpVv", ".HVH."],
	"grasje": ["h..g.", ".gh.G", ".GGG."],
	"dor": ["z..e", ".ze.", ".eE."],
	"steentje_a": [".ts.", "tssS", ".SS."],
	"steentje_b": [".s", "sS"],
}

static func kleur(_p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var x := px.x + O.x
	var y := px.y + O.y
	if soort == "zand": return _zand(x, y)
	return _hei(x, y, zaad, soort == "kort")

static func _zand(x: int, y: int) -> Color:
	var t := 1.4 + (Ruis.wolk(x, y * 2.0, 22.0, 4) - 0.5) * 2.2 + 0.9 * clampf((250.0 - x) / 260.0, 0.0, 1.0)
	var f := fposmod(y * 1.0 + Ruis.vlek(x, y * 1.5, 26.0, 6) * 15.0, 7.0)
	if f < 1.0 and Ruis.vlek(x, y * 2.0, 15.0, 8) > 0.45: t += 0.8
	var h := Ruis.heel(x, y, 9) % 140
	if h == 0: t += 2.0
	elif h < 3: t -= 1.0
	return ZAND[clampi(int(t + (0.5 if (x + y) % 2 and fposmod(t, 1.0) > 0.5 else 0.0)), 0, 6)]

## Polletjes op een verspringend raster: elk is een bolletje, licht van boven en donker aan de voet, en dat van voren valt over dat erachter.
static func _hei(x: int, y: int, zaad: int, kort: bool) -> Color:
	var ver := clampf((y - EINDER) / 120.0, 0.0, 1.0)
	var mb := lerpf(3.4, 9.0, ver)
	var mh := lerpf(1.6, 5.0, ver)
	var c: Color = GROEN[5]
	for j: int in [1, 0, -1]:
		var rij := floori(y / mh) + j
		var schuif := Ruis.punt(rij, 3, zaad) * mb
		var kol := floori((x + schuif) / mb)
		var h := Ruis.heel(kol, rij, zaad + 5)
		var mx := (kol + 0.5) * mb - schuif + ((h & 255) / 255.0 - 0.5) * mb * 0.3
		var my := (rij + 0.25) * mh + ((h >> 8 & 255) / 255.0 - 0.5) * mh * 0.5
		var d := Vector2((x + 0.5 - mx) / (mb * 0.62), (y + 0.5 - my) / (mh * 1.25))
		if d.length() > 1.0: continue
		var w := Ruis.wolk(mx, my * 2.2, 46.0, 7)
		var rijk: Array = GROEN if w < (0.30 if not kort else 0.58) else (ROZE if w > 0.60 else PAARS)
		if h % 100 < (11 if not kort else 40): rijk = GROEN
		var t := 2.5 + d.y * 2.0 - d.x * 0.8 + ((h >> 16 & 255) / 255.0 - 0.5) * 1.7 + (Ruis.wolk(x, y * 2.0, 60.0, 12) - 0.5) * 2.0
		c = rijk[clampi(int(t), 0, 6)]
		break
	var weg := clampf((186.0 - y) / 62.0, 0.0, 1.0)
	if weg > 0.0: c = c.lerp(Color("#E9C4D4"), floorf(weg * 6.0 + (0.5 if (x + y) % 2 else 0.0)) / 6.0 * 0.62)
	return c
