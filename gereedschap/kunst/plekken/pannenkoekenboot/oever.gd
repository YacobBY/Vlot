# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De oever aan de overkant: een strook van 1080 pixels die rondloopt, in vier stukken van 270 (`oevers#0` tot `oevers#3`). Elk stuk past precies aan het volgende, en het vierde weer aan het eerste:
## het spel kan ze dus eindeloos voorbij laten schuiven. 0 een wei met koeien, 1 een dorpje met een steiger, 2 een bos met een kampvuur, 3 de molen op de dijk.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const LANG := 1080
const Y0 := 118                    ## de strook begint op deze rij van het beeld
const HOOG := 112

static func _golf(x: float, n: Array) -> float:                            # past aan zichzelf na LANG
	var t := 0.0
	for q: Array in n: t += sin(TAU * x * float(q[0]) / LANG + float(q[1])) * float(q[2])
	return t

static func _boom(v: Vel, x: float, y: float, r: float, rij: Array, toon: int, zaad: int) -> void:
	v.st([[x, y], [x, y + r * 1.5]], maxf(1.6, r * 0.24), R.NOOT, 4, {"lijn": false})
	for q: Array in [[0.0, 0.0, 1.0], [-0.72, 0.30, 0.66], [0.74, 0.26, 0.70], [0.1, -0.58, 0.68]]:
		var m := Vector2(x + float(q[0]) * r, y + float(q[1]) * r)
		var s := r * float(q[2])
		for py in range(int(m.y - s), int(m.y + s) + 1):
			for px in range(int(m.x - s * 1.08), int(m.x + s * 1.08) + 1):
				var d := Vector2((px - m.x) / 1.08, py - m.y).length() / s
				if d > 0.90 + 0.20 * Ruis.punt(px / 2, py / 2, zaad): continue
				var l := (px - m.x) * 0.55 - (py - m.y)
				v.zet(px, py, rij, toon + (-1 if l > s * 0.55 else (0 if l > -s * 0.25 else 1)) + int(Ruis.punt(px / 2, py / 2, zaad + 1) > 0.82))

static func _huis(v: Vel, x: int, y: int, b: int, h: int, muur: Array, dak: Array, avond: bool, zaad: int) -> void:
	v.blok(x, y - h, x + b, y, muur, 2)
	var n := b / 2 + 1
	v.vh([[x - 2, y - h], [x + b / 2.0, y - h - n], [x + b + 2, y - h]], dak, 3)
	v.blok(x + b - 6, y - h - n + 1, x + b - 3, y - h - 2, R.BAKSTEEN, 4)
	for i in 2:
		var rx := x + 2 + i * (b / 2)
		for yy in 5: for xx in 4: v.kleur(rx + xx, y - h + 4 + yy, (Palet.LICHT if yy < 3 else Palet.LICHT_D) if avond and Ruis.punt(rx, zaad, 3) < 0.8 else Color("#CFE2E2"))
	v.blok(x + b / 2 - 2, y - 7, x + b / 2 + 2, y, R.PETROL, 4, {"lijn": false})

const KOE := ["..........bb.", "..wwbbwwwbbbb", ".bwwbbbwwbbwp", "b.wwwbbwwwwpp", "b.wwwwwwbw...", "..wbwwwwbw...", "..b.b..b.b...", "..b.b..b.b..."]

static func _alles(avond: bool) -> Vel:
	var v := Vel.new(LANG, HOOG)
	var wal := M.WAL - Y0
	# verre heuvels, en de dijk
	for x in LANG:
		var heuvel := wal - 22.0 + _golf(x, [[3, 0.4, 7.0], [7, 2.1, 3.0]])
		for y in range(int(heuvel), wal): v.zet(x, y, R.PETROL, 1 if y < heuvel + 3 else 2)
		var bosje := wal - 15.0 + _golf(x, [[11, 1.0, 2.4], [29, 0.3, 1.6], [53, 2.0, 1.0]])
		for y in range(int(bosje), wal): v.zet(x, y, R.GROEN, 3 if y < bosje + 2 else 4)
		var dijk := wal - 10.0 + _golf(x, [[2, 1.3, 2.4], [5, 0.2, 1.4]])
		for y in range(int(dijk), wal + 1): v.zet(x, y, R.GRAS, 1 if y < dijk + 2 else (3 if Ruis.vlek(x, y * 3.0, 9.0, 4) > 0.58 else 2))
	# --- 0: de wei
	for q: Array in [[30, 20, 17], [66, 30, 12], [226, 24, 15]]: _boom(v, q[0], wal - q[1], q[2], R.GROEN, 3, int(q[0]))
	for x in range(88, 212, 15): v.blok(x, wal - 15, x + 2, wal - 6, R.PAPIER, 2, {"lijn": false})
	for y: int in [13, 9]: v.blok(88, wal - y, 212, wal - y + 1.4, R.PAPIER, 2, {"lijn": false, "kant": false})
	for q: Array in [[102, 15, 0], [140, 12, 1], [178, 16, 0]]:
		var wit := Color("#FFF7E8")
		v.stempel(q[0], wal - int(q[1]), KOE, {"b": Color("#5D5163") if q[2] == 0 else Color("#B5714F"), "w": wit, "p": Color("#F2B3A6")})
	# --- 1: het dorpje
	for q: Array in [[286, 24, 13], [520, 26, 16], [438, 30, 11]]: _boom(v, q[0], wal - q[1], q[2], R.GROEN, 3, int(q[0]))
	v.blok(352, wal - 52, 364, wal - 8, R.ZANDSTEEN, 2)                      # de kerk
	v.vh([[350, wal - 52], [358, wal - 74], [366, wal - 52]], R.PETROL, 3)
	v.blok(356, wal - 46, 360, wal - 40, R.PRUIM, 5, {"lijn": false})
	_huis(v, 306, wal - 7, 20, 16, R.PAPIER, R.BAKSTEEN, avond, 1)
	_huis(v, 330, wal - 6, 18, 13, R.ROZE, R.BLAUW, avond, 2)
	_huis(v, 370, wal - 7, 24, 18, R.ZANDSTEEN, R.BAKSTEEN, avond, 3)
	_huis(v, 400, wal - 6, 18, 14, R.PAPIER, R.PETROL, avond, 4)
	_huis(v, 456, wal - 6, 22, 15, R.ROZE, R.BAKSTEEN, avond, 5)
	_huis(v, 484, wal - 6, 18, 13, R.ZANDSTEEN, R.BLAUW, avond, 6)
	v.blok(418, wal - 2, 454, wal, R.HOUT, 2)                                # een steigertje met een roeiboot
	for x: int in [420, 436, 451]: v.blok(x, wal - 1, x + 2, wal + 5, R.HOUT, 5, {"lijn": false})
	v.vh([[458, wal - 1], [480, wal - 1], [476, wal + 5], [461, wal + 5]], R.ROOD, 3)
	# --- 2: het bos, met een kampvuur
	for i in 17:
		var x := 548 + i * 16 + Ruis.heel(i, 1, 6) % 8
		if i in [8, 9]: continue
		_boom(v, x, wal - 26 - Ruis.heel(i, 2, 6) % 16, 13 + Ruis.heel(i, 3, 6) % 6, [R.GROEN, R.GROEN, R.GRAS, R.KOPER][Ruis.heel(i, 4, 6) % 4], 4 if i % 2 else 3, i)
	v.vh([[668, wal - 5], [679, wal - 22], [690, wal - 5]], R.GOUD, 3)        # een tentje
	v.vh([[676, wal - 5], [679, wal - 14], [682, wal - 5]], R.PRUIM, 6, {"lijn": false})
	for q: Array in [[700, -8, 0], [701, -9, 1], [702, -11, 0], [703, -9, 1], [704, -8, 0], [702, -8, 2], [701, -7, 2], [703, -7, 2]]: v.kleur(q[0], wal + int(q[1]), [Palet.VUUR, Palet.LICHT_D, Palet.LICHT][q[2]])
	v.blok(698, wal - 6, 707, wal - 4, R.NOOT, 5, {"lijn": false})
	# --- 3: de molen
	for q: Array in [[836, 22, 14], [1030, 26, 15], [1058, 20, 11], [872, 24, 10]]: _boom(v, q[0], wal - q[1], q[2], R.GROEN, 3, int(q[0]))
	v.vh([[922, wal - 7], [928, wal - 46], [944, wal - 46], [950, wal - 7]], R.KAFT, 3)
	v.vh([[926, wal - 45], [929, wal - 56], [943, wal - 56], [946, wal - 45]], R.NOOT, 3)
	v.blok(917, wal - 22, 955, wal - 20, R.PAPIER, 2)
	for q: Array in [[934, 36], [934, 16]]: for yy in 5: for xx in 4: v.kleur(int(q[0]) + xx, wal - int(q[1]) + yy, Palet.LICHT_D if avond else Color("#F3E4B8"))
	for i in 4:
		var a := 0.5 + i * PI / 2.0
		var r := Vector2(cos(a), sin(a))
		var d := Vector2(-r.y, r.x)
		var c := Vector2(936, wal - 50)
		v.st([[c.x, c.y], [c.x + r.x * 27, c.y + r.y * 27]], 1.3, R.NOOT, 4, {"lijn": false})
		var p0 := c + r * 7.0
		var p1 := c + r * 26.0
		v.vh([[p0.x, p0.y], [p1.x, p1.y], [p1.x + d.x * 5, p1.y + d.y * 5], [p0.x + d.x * 5, p0.y + d.y * 5]], R.PAPIER, 2, {"lijn": false})
	for q: Array in [[968, 8], [984, 7], [1000, 9]]:                          # schapen
		v.ov(q[0], wal - int(q[1]) - 3, 5.0, 3.6, R.PAPIER, 1, {"lijn": false, "bol": true})
		v.blok(int(q[0]) + 4, wal - int(q[1]) - 5, int(q[0]) + 7, wal - int(q[1]) - 2, R.PRUIM, 6, {"lijn": false})
	# riet langs de waterkant
	for x in range(0, LANG, 2):
		if _golf(x, [[9, 0.0, 1.0], [23, 1.1, 0.8]]) < 0.15: continue
		var h := 4 + Ruis.heel(x, 1, 3) % 6
		for y in range(wal - h, wal + 1): v.zet(x, y, R.GRAS, 4 if y > wal - h + 1 else (5 if x % 4 else 3))
		if x % 6 == 0: for y in 3: v.zet(x, wal - h - 2 + y, R.NOOT, 4)
	# en alles nog eens, op zijn kop in het water
	for y in range(wal + 1, HOOG):
		for x in LANG:
			var diep := y - wal
			var bron := wal - int(diep * 1.9)
			if bron < 0: continue
			var px := posmod(x + [0, 1, 1, 0, -1, -1][(y / 2) % 6], LANG)
			var i := bron * LANG + px
			if not v.vol(px, bron): continue
			if y % 5 == 0 and Ruis.punt(x / 6, y, 7) < 0.55 or Ruis.punt(x / 5, y, 9) < diep * 0.022: continue
			var k := Color.hex(v._vast[i]) if v._vast[i] != Vel.LEEG else (v._rijen[v._rij[i]][clampi(v._toon[i] + 1, 0, 9)] as Color)
			v.kleur(x, y, k.lerp(Color("#5E9FA4") if not avond else Color("#4D6FA8"), 0.42 + diep * 0.012))
	return v

static var _klaar := {}

## Ronde tinten af, op de lampen na: dan zijn er genoeg aan een paar honderd kleuren.
static func rond(img: Image, stap := 10) -> Image:
	var gloei := {}
	for k: Color in Palet.GLOEI: gloei[k.to_abgr32()] = true
	var al := {}
	var d := img.get_data().to_int32_array()
	for i in d.size():
		var c := d[i]
		if not al.has(c):
			var u := c
			if (c >> 24 & 255) == 255 and not gloei.has(c & 0xFFFFFFFF):
				u = c & 0xFF000000
				for s: int in [0, 8, 16]: u |= mini(255, int(round((c >> s & 255) / float(stap))) * stap) << s
			al[c] = u
		d[i] = al[c]
	return Image.create_from_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, d.to_byte_array())

static func stuk(k: int, avond: bool) -> Art.Plaat:
	if not _klaar.has(avond): _klaar[avond] = rond(_alles(avond).klaar(func(_x: int, _y: int) -> float: return -0.35))
	var img: Image = (_klaar[avond] as Image).get_region(Rect2i(k * 270, 0, 270, HOOG))
	return Art.Plaat.new(img, 0, Y0)
