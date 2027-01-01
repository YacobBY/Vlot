# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De lucht en de zee met storm op komst: links een donkere bui boven zee, rechts nog een strook licht aan de einder. De golven komen in lange rijen naar je toe.
const Ruis := preload("res://kern/ruis.gd")
const K := preload("res://plekken/onderwater/kwast.gd")
const Vel := preload("res://plekken/onderwater/vel.gd")
const Wolk := preload("res://plekken/wolkenveld/wolk.gd")
const EINDER := 128

const LUCHT := [Color("#7C88AE"), Color("#8A95B6"), Color("#9CA5BF"), Color("#B3B6C6"), Color("#CDC6C9"), Color("#E6D3C6"), Color("#F8DFB8"), Color("#FFE8A9"), Color("#FFEFB6")]
const LUCHT_N := [Color("#1B2147"), Color("#202750"), Color("#272F5A"), Color("#303864"), Color("#3C426E"), Color("#4E4C78"), Color("#6A5A80"), Color("#8C6C86"), Color("#A97F8A")]
const HOGER := [Color("#5B668E"), Color("#656F97"), Color("#707BA2"), Color("#7C88AE")]
const HOGER_N := [Color("#11162F"), Color("#141A38"), Color("#171D40"), Color("#1B2147")]

static var STORM: Array = K.rij(["#FFE9CE", "#EBCFC2", "#C9BBC4", "#A3A2B8", "#838AA8", "#6B7496", "#576185", "#475074", "#3B4467"])
static var STORM_N: Array = K.rij(["#C58E8E", "#8F7390", "#66608A", "#4A4F7C", "#383F6B", "#2C335D", "#232A51", "#1C2246", "#171C3C"])
static var LICHT: Array = K.rij(["#FFF6D8", "#FFE6BE", "#F7D3B8", "#E2BFBC", "#C4AEBE"])
static var LICHT_N: Array = K.rij(["#E8A99A", "#B98694", "#8A7090", "#6A5E88"])

static var ZEE: Array = K.rij(["#F6F3DC", "#D5E2D6", "#A9C7C6", "#84ABB4", "#658F9F", "#4F778C", "#40637B", "#35526B", "#2C445D"])

const UP := 120
static var _dek := {}

## Het dak van wolken: dikke donkere bollen die links bijna tot op zee hangen en rechts een strook licht vrijlaten. Een beeld van 120 rijen boven het beeld tot aan de einder.
static func dek(nacht: bool) -> Image:
	if _dek.has(nacht): return _dek[nacht]
	var v := Vel.new(270, UP + EINDER + 4)
	# lage lichte wolkjes aan de einder
	var laag: Array = []
	for i in 22:
		var x := 118.0 + Ruis.punt(i, 1, 41) * 160.0
		laag.append([x, UP + EINDER - 1.0 - 9.0 * Ruis.punt(i, 2, 41) * (0.5 + 0.5 * sin(x * 0.07)), 4.0 + 4.5 * Ruis.punt(i, 3, 41)])
	laag.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
	Wolk.bollen(v, laag, {"rij": LICHT if not nacht else LICHT_N, "toon": 3.6, "voet": UP + EINDER + 1.0, "hoogte": 9.0})
	# het dak, van boven naar beneden
	var l: Array = []
	for i in 190:
		var x := Ruis.punt(i, 1, 7) * 310.0 - 20.0
		var rand := 100.0 - 50.0 * smoothstep(40.0, 190.0, x) - 6.0 * sin(x * 0.045)
		var t := pow(Ruis.punt(i, 2, 7), 0.62)
		l.append([x, UP + lerpf(-132.0, rand - 12.0, t), lerpf(28.0, 13.0, t) * (0.8 + 0.5 * Ruis.punt(i, 3, 7)), t])
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
	for q: Array in l: Wolk.bollen(v, [q], {"rij": STORM if not nacht else STORM_N, "toon": 5.2 + 0.9 * float(q[3]) - 1.3 * clampf(float(q[0]) / 270.0, 0.0, 1.0)})
	_dek[nacht] = v.klaar(func(_x: int, _y: int) -> float: return 0.0)
	return _dek[nacht]

static func wolken(plek, omlaag := 0) -> void:
	var img := dek(plek.avond)
	for y in plek.h:
		var yy: int = y + UP - omlaag
		if yy < 0 or yy >= img.get_height(): continue
		for x in plek.b:
			var c := img.get_pixel(x, yy)
			if c.a > 0.0: plek.punt(x, y, c)

static func bui(plek) -> void:
	var k := Color("#5F6B8E") if not plek.avond else Color("#1D2349")
	for y in range(80, EINDER + 1):
		for x in range(0, 110):
			var s := x + (y - 92) * 0.45
			var rand := minf(s + 8.0, 96.0 - s) / 26.0
			if rand <= 0.0: continue
			var v := Ruis.vlek(s, 4.0, 7.0, 12) * 0.6 + Ruis.vlek(s, 4.0, 2.6, 13) * 0.4
			if v > 0.40: plek.punt(x, y, k, snappedf(clampf(rand, 0.0, 1.0) * clampf((y - 78.0) / 24.0, 0.0, 1.0) * (0.56 if v > 0.56 else 0.34), 0.07))

# ------------------------------------------------------------------ de zee

## Waar in een golf je zit: 0 = op de top, en dan naar achteren toe tot 1. `fase` (0..1) laat de golven naar je toe komen; na een rondje is alles gelijk.
static func golf(x: float, y: float, fase := 0.0) -> Array:
	var diep := maxf(0.5, y - EINDER)
	var r := pow(diep, 0.60) * 1.34 + (Ruis.vlek(x / (1.0 + diep * 0.014), diep * 0.5, 30.0, 4) - 0.5) * 2.1 * minf(1.0, diep / 30.0) + sin(x * 0.02 + diep * 0.01) * 0.4 - fase
	return [fposmod(r, 1.0), floori(r)]

static func toon(x: int, y: int) -> float:
	var diep := maxf(0.0, y - EINDER)
	var t := 2.0 + 4.6 * pow(clampf(diep / 200.0, 0.0, 1.0), 0.5)
	var g := golf(x, y)
	var h := minf(1.0, diep / 22.0)
	t += (1.5 * (1.0 - float(g[0])) - 0.8) * h                # achter de top is het donker, en het loopt op naar de volgende
	t += (Ruis.vlek(x * 1.0, diep * 4.0, 14.0, 3) - 0.5) * 1.3
	t -= 2.6 * clampf(1.0 - absf(x - 214.0 - diep * 0.1) / (30.0 + diep * 0.5), 0.0, 1.0) * clampf(1.0 - diep / 90.0, 0.0, 1.0)      # de strook licht
	return t

static func zee(x: int, y: int) -> Color: return K.toon(ZEE, clampf(toon(x, y), 0.0, 9.0), x, y)

## Hoe wit het schuim op de top van een golf hier is: 0, 1 (schuim) of 2 (de lichte rand eronder).
static func kop(x: int, y: int, fase: float) -> int:
	var diep := y - EINDER
	if diep < 6: return 0
	var g := golf(x, y, fase)
	var nr: int = g[1] + roundi(fase * 0.0)
	var dik := 0.07 + 0.10 * minf(1.0, diep / 120.0)
	var s := Ruis.vlek(x / (1.0 + diep * 0.012) + nr * 53.0, 7.0, 21.0, 6)
	if s < 0.50: return 0
	var breed := dik * minf(1.0, (s - 0.50) * 5.0)
	if float(g[0]) > 1.0 - breed: return 1
	if float(g[0]) < breed * 0.9 and Ruis.punt(x / 2, y, 5 + nr) < 0.5: return 1
	if float(g[0]) > 1.0 - breed * 2.4: return 2
	return 0
