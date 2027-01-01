# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat van wolk is: het veld waar je op loopt, de torens in de verte, en de kussens langs de rand. Wit in de zon, roze aan de randen en lila in de schaduw; het licht komt van rechts.
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const K := preload("res://plekken/onderwater/kwast.gd")
const Vel := preload("res://plekken/onderwater/vel.gd")
const EINDER := 134

static var WIT: Array = K.rij(["#FFFFFF", "#FFFDF6", "#FFF6EC", "#FBEBEA", "#F0E0EC", "#DFD5EC", "#CBC8E8", "#B5BADF", "#9DA8D2", "#8792C2"])
static var VER: Array = K.rij(["#FFF8E6", "#FFEBD8", "#FADBD6", "#EBCBDB", "#D5BEDD", "#BDB4DC", "#A9ABD6", "#97A2CE"])

# ------------------------------------------------------------------ het veld

static var _rijen: Array = []                     ## [rij op het scherm, hoe hoog de bollen zijn, hoe breed]
static func rijen() -> Array:
	if _rijen.is_empty():
		var y := float(EINDER)
		var stap := 3.0
		while y < 400.0:
			_rijen.append([y, stap * 1.25, 9.0 + stap * 2.7])
			y += stap
			stap = minf(23.0, stap * 1.13)
	return _rijen

## De rijen bollen liggen over elkaar als dakpannen: de voorste rij waar een plek in valt is wat je ziet. In het midden is het veld bijna vlak, daar loop je.
static func veld(x: int, y: int) -> Color:
	var r := rijen()
	for i in range(r.size() - 1, -1, -1):
		var q: Array = r[i]
		if y < q[0] - q[1] * 1.15: continue
		var breed: float = q[2]
		var beste := 1e9
		var u := 0.0
		for d in [-1, 0, 1]:
			var schuif: float = Ruis.punt(i, 3, 5) * breed
			var kol: int = floori((x + schuif) / breed) + d
			var h: int = Ruis.heel(kol, i, 9)
			var mx: float = (kol + 0.5) * breed - schuif + ((h & 255) / 255.0 - 0.5) * breed * 0.5
			var rx: float = breed * (0.62 + 0.28 * (h >> 8 & 255) / 255.0)
			var w: float = (x + 0.5 - mx) / rx
			if absf(w) >= 1.0: continue
			var top: float = q[0] - q[1] * (0.55 + 0.6 * (h >> 16 & 255) / 255.0) * sqrt(1.0 - w * w)
			if top < beste:
				beste = top
				u = w
		if y < beste: continue
		var diep: float = (y - beste) / maxf(3.0, q[1] * 1.7)
		var midden := 1.0 - clampf(Vector2((x - 132.0) / 128.0, (y - 292.0) / 78.0).length(), 0.0, 1.0)
		var sterk := lerpf(1.25, 0.66, smoothstep(0.0, 0.7, midden))
		var t := 0.9 + (3.1 * minf(1.3, diep) - 2.0 * u * (sterk - 0.66)) * sterk + (Ruis.wolk(x, y * 2.0, 34.0, 4) - 0.5) * 2.4 * sterk + 1.5 * clampf((120.0 - x) / 200.0, 0.0, 1.0)
		var ver := clampf((196.0 - y) / 64.0, 0.0, 1.0)
		var c := K.toon(WIT, clampf(t, 0.0, 8.0), x, y)
		if ver > 0.0: c = c.lerp(K.toon(VER, clampf(t + 0.6, 0.0, 9.0), x, y), floorf(ver * 5.0 + (0.5 if (x + y) % 2 else 0.0)) / 5.0)
		return c
	return VER[1]

# ------------------------------------------------------------------ bollen

## Een berg bollen: [[x, y, straal], ...] van achter naar voren. `o`: rij, toon, voet (daaronder wordt hij donkerder), ruw.
static func bollen(v: Vel, l: Array, o := {}) -> void:
	var rij: Array = o.get("rij", WIT)
	var toon: float = o.get("toon", 3.2)
	var voet: float = o.get("voet", 1e9)
	var hoogte: float = o.get("hoogte", 40.0)
	for q: Array in l:
		for y in range(int(q[1] - q[2]) - 1, int(q[1] + q[2]) + 2):
			if y > voet: break
			for x in range(int(q[0] - q[2]) - 1, int(q[0] + q[2]) + 2):
				var d := Vector2(x + 0.5 - q[0], y + 0.5 - q[1]) / float(q[2])
				if d.length() > 1.0 + (Ruis.punt(x / 2, y / 2, 3) - 0.5) * 0.06: continue
				var l2 := d.x * 0.52 - d.y * 0.74
				var t := toon - 3.1 * l2 + (Ruis.vlek(x, y, 7.0, 5) - 0.5) * 0.9
				if voet < 1e8: t += 1.6 * clampf(1.0 - (voet - y) / hoogte, 0.0, 1.0)
				var k := clampi(floori(t + (0.5 if (x + y) % 2 else 0.0)), 0, 9)
				v.zet(x, y, rij, k)

## Een stapelwolk als een kasteel, ver weg: een rij torens op een platte voet.
static func toren(p := {}) -> Art.Plaat:
	var breed: float = p.get("breed", 90.0)
	var hoog: float = p.get("hoog", 60.0)
	var z: int = p.get("zaad", 1)
	var v := Vel.new(int(breed * 1.4), int(hoog * 1.3))
	var m := breed * 0.7
	var voet := hoog * 1.2
	var l: Array = []
	for laag in 4:
		var n := 6 - laag
		for i in n:
			var u := (i + 0.5) / n * 2.0 - 1.0
			var b: float = breed * 0.5 * [1.0, 0.72, 0.5, 0.26][laag]
			var r: float = hoog * [0.20, 0.22, 0.21, 0.17][laag] * (0.8 + 0.5 * Ruis.punt(i, laag, z))
			l.append([m + u * b + p.get("scheef", 0.0) * laag * 4.0, voet - hoog * [0.10, 0.34, 0.58, 0.82][laag] * (0.86 + 0.2 * Ruis.punt(i, laag + 9, z)) * (1.0 - 0.25 * u * u), r])
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
	bollen(v, l, {"rij": VER if p.get("ver", true) else WIT, "toon": p.get("toon", 3.4), "voet": voet, "hoogte": hoog * 0.6})
	return v.plaat(Vector2i(int(m), int(voet)), func(_x: int, _y: int) -> float: return 0.0)

## Een kussen van wolk aan de rand van het veld. `breed`, `hoog`, `zaad`.
static func kussen(p := {}) -> Art.Plaat:
	var breed: float = p.get("breed", 80.0)
	var hoog: float = p.get("hoog", 30.0)
	var z: int = p.get("zaad", 1)
	var v := Vel.new(int(breed * 1.5), int(hoog * 2.0))
	var m := Vector2(breed * 0.75, hoog * 1.6)
	var l: Array = []
	for laag in 3:
		var n: int = [5, 4, 5][laag]
		for i in n:
			var u := (i + 0.5) / n * 2.0 - 1.0
			var r: float = hoog * [0.46, 0.50, 0.36][laag] * (0.75 + 0.5 * Ruis.punt(i, laag, z))
			l.append([m.x + u * breed * 0.5 * [0.72, 0.9, 1.0][laag], m.y - hoog * [0.72, 0.42, 0.14][laag] * (1.0 - 0.35 * u * u), r])
	bollen(v, l, {"toon": p.get("toon", 2.7), "voet": m.y + hoog * 0.10, "hoogte": hoog * 0.7})
	v.omlijn(6)
	return v.plaat(Vector2i(m), func(_x: int, _y: int) -> float: return 0.0)
