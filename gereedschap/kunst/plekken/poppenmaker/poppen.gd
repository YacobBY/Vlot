# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De drie houten dieren aan touwtjes: een olifant, een giraf en een krokodil. Nog niet af: de verf is pas half droog, en een gezicht hebben ze nog niet. Waar dat komt staan potloodlijntjes.
##   gezicht: false of true    dans: -1, 0 of 1 (hun poten zwaaien)
const Vel := preload("res://plekken/klokkenmaker/vel.gd")
const R := preload("res://plekken/klokkenmaker/rijen.gd")
const M := preload("maten.gd")
const Kamer := preload("kamer.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

## Blank hout met een nerf.
static func _hout(t: int) -> Callable:
	return func(x: int, y: int) -> int: return t + int(Ruis.punt(floori((x + y * 9) / 9.0), y, 17) < 0.12)

static func _draad(v: Vel, a: Array, b: Array) -> void: v.st([a, b], 1.15, R.PAPIER, 2, {"kant": false, "lijn": false})

## Het houten kruis waar de touwtjes aan vastzitten, aan een haak aan de lat.
static func _kruis(v: Vel, x: float, y: float, half: float) -> void:
	v.st([[x, M.LAT + 5], [x, y]], 1.4, R.IJZER, 3, {"kant": false})
	v.blok(x - half, y, x + half, y + 3.6, R.HOUT, 4, {"rond": 1.0})
	v.blok(x - 2, y - 2, x + 2, y + 6, R.HOUT, 3, {"rond": 1.0})

## Een poot die aan een pin hangt; `a` in graden.
static func _poot(v: Vel, x: float, y: float, lang: float, dik: float, a: float, rij: Array = R.HOUT, toon := 3) -> void:
	var d := Vector2(sin(deg_to_rad(a)), cos(deg_to_rad(a)))
	v.st([[x, y], [x + d.x * lang, y + d.y * lang]], dik, rij, toon)
	v.ov(x + d.x * lang, y + d.y * lang, dik * 0.62, dik * 0.5, rij, toon + 1, {"lijn": false})
	v.zet(int(x), int(y), R.NOOT, 5)

static func _oog(v: Vel, x: float, y: float, r: float) -> void:
	v.ov(x, y, r, r * 1.1, R.PAPIER, 0, {"kant": false})
	v.ov(x + 0.4, y + 0.3, r * 0.58, r * 0.72, R.NOOT, 9, {"kant": false, "lijn": false})
	v.kleur(int(x + 0.4), int(y - r * 0.4), Color("#FFFDF2"))

static func _stip(v: Vel, x: float, y: float, r: float) -> void:            # een potloodrondje: hier komt een oog
	for i in 12:
		if i % 3 == 2: continue
		v.zet(int(x + cos(i * TAU / 12.0) * r), int(y + sin(i * TAU / 12.0) * r), R.KAFT, 5)

static func olifant(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var x := float(M.POP1.x)
	var d := float(p.get("dans", 0))
	_kruis(v, x, 32, 17)
	_draad(v, [x - 15, 35], [x - 17, 70]); _draad(v, [x + 15, 35], [x + 17, 70]); _draad(v, [x, 36], [x, 66])
	_draad(v, [x - 10, 35], [x - 9 - d * 3, 118]); _draad(v, [x + 10, 35], [x + 9 - d * 3, 118])
	for q: Array in [[-12.0, 104.0, -6.0], [12.0, 104.0, 6.0]]: _poot(v, x + q[0], q[1], 16, 7.5, q[2] + d * 14)
	v.ov(x, 99, 17, 13, R.HOUT, 3, {"bol": true})
	for q: Array in [[-5.5, 106.0, -3.0], [6.0, 106.0, 3.0]]: _poot(v, x + q[0], q[1], 15, 8.0, q[2] - d * 14, R.HOUT, 2)
	for k: float in [-1.0, 1.0]:
		v.ov(x + k * 14.5, 78, 8.6, 11, R.BLAUW if k < 0 else R.HOUT, 3, {"bol": true})
		v.ov(x + k * 15, 79, 4.8, 7, R.ROZE if k < 0 else R.HOUT, 2 if k < 0 else 4, {"kant": false, "lijn": false})
	v.ov(x, 80, 12.5, 12, R.HOUT, 2, {"bol": true})
	# de verf is tot hier gekomen
	for y in range(60, 132): for px in range(int(x) - 30, int(x) - 1):
		if v.vol(px, y) and v._rijen[v._rij[y * 270 + px]] == R.HOUT and y > 62 and px < x - 3 + sin(y * 0.7) * 1.6 - maxf(0.0, y - 92) * 0.5: v.zet(px, y, R.BLAUW, v._toon[y * 270 + px])
	v.slinger([[x, 84], [x, 95], [x + 2, 102], [x + 8 + d, 104], [x + 11 + d, 100]], 5.6, R.HOUT, 3)
	for i in 4: v.st([[x - 2.4, 89 + i * 3.4], [x + 2.4, 89 + i * 3.4]], 0.9, R.HOUT, 5, {"kant": false, "lijn": false})
	if p.get("gezicht", false):
		_oog(v, x - 6, 77.5, 3.1); _oog(v, x + 6, 77.5, 3.1)
		for k: float in [-1.0, 1.0]:
			v.ov(x + k * 9, 84, 2.2, 1.5, R.ROZE, 2, {"kant": false, "lijn": false})
			v.st([[x + k * 4, 72.5], [x + k * 8, 72]], 1.0, R.NOOT, 6, {"kant": false, "lijn": false})
		v.slinger([[x + 4, 88], [x + 7, 89], [x + 9, 87]], 1.1, R.NOOT, 6, {"kant": false, "lijn": false})
	else:
		_stip(v, x - 6, 77, 2.8); _stip(v, x + 6, 77, 2.8)
		for i in range(-9, 10): if posmod(i, 4) < 2: v.zet(int(x) + i, 77, R.KAFT, 5)
		for i in range(70, 84): if posmod(i, 4) < 2: v.zet(int(x), i, R.KAFT, 5)
	v.omlijn()
	return v.plaat(M.POP1, Kamer.licht)

static func giraf(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var x := float(M.POP2.x)
	var d := float(p.get("dans", 0))
	_kruis(v, x + 1, 30, 14)
	_draad(v, [x + 1, 34], [x + 2, 44]); _draad(v, [x - 11, 33], [x - 9, 98]); _draad(v, [x + 13, 33], [x + 10 + d * 4, 120])
	for q: Array in [[-7.0, -7.0], [8.0, 7.0]]: _poot(v, x + q[0], 108, 24, 4.6, q[1] + d * 12)
	v.slinger([[x - 10, 102], [x - 16, 106 + d], [x - 17, 113 + d]], 1.8, R.HOUT, 4)
	v.ov(x - 17, 115 + d, 2.2, 3.0, R.NOOT, 4)
	v.st([[x + 3, 100], [x + 2, 62]], 8.6, R.HOUT, _hout(2))
	v.ov(x, 104, 13, 10, R.HOUT, 2, {"bol": true})
	for q: Array in [[-3.0, -3.0], [5.0, 4.0]]: _poot(v, x + q[0], 110, 23, 5.0, q[1] - d * 12, R.HOUT, 2)
	# de helft van de vlekken is geverfd, van de andere helft staat alleen het lijntje er
	for q: Array in [[-7, 100, 3.4, 2.8, true], [-1, 107, 3.6, 2.8, true], [5, 101, 2.8, 2.4, true], [4, 92, 2.6, 3.0, true], [1, 84, 2.4, 2.6, true], [5, 77, 2.2, 2.4, false], [1, 69, 2.2, 2.2, false], [8, 108, 2.6, 2.2, false]]:
		if q[4]: v.ov(x + q[0], q[1], q[2], q[3], R.KOPER, 4, {"kant": false, "lijn": false, "op": true})
		else: _stip(v, x + q[0], q[1], q[2])
	for k: float in [-1.0, 1.0]:
		v.st([[x + 2 + k * 3, 50], [x + 2 + k * 3.6, 42]], 2.0, R.HOUT, 3)
		v.ov(x + 2 + k * 3.6, 41, 2.3, 2.0, R.NOOT, 4)
		v.ovs(x + 2 + k * 11, 52, 4.6, 2.4, k * 16, R.HOUT, 3)
	v.ov(x + 2, 56, 8.6, 9.0, R.HOUT, 2, {"bol": true})
	v.ov(x + 2, 63, 7.0, 5.2, R.HOUT, 1, {"bol": true})
	if p.get("gezicht", false):
		_oog(v, x - 2, 54.5, 2.7); _oog(v, x + 6, 54.5, 2.7)
		v.zet(int(x), 61, R.NOOT, 6); v.zet(int(x) + 4, 61, R.NOOT, 6)
		v.slinger([[x - 2, 64.6], [x + 2, 66], [x + 6, 64.6]], 1.1, R.NOOT, 6, {"kant": false, "lijn": false})
		for k: float in [-1.0, 1.0]: v.ov(x + 2 + k * 6, 60, 1.6, 1.2, R.ROZE, 2, {"kant": false, "lijn": false})
	else:
		_stip(v, x - 2, 54, 2.5); _stip(v, x + 6, 54, 2.5)
		for i in range(48, 62): if posmod(i, 4) < 2: v.zet(int(x) + 2, i, R.KAFT, 5)
	v.omlijn()
	return v.plaat(M.POP2, Kamer.licht)

static func krokodil(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var x := float(M.POP3.x)
	var d := float(p.get("dans", 0))
	_kruis(v, x - 4, 32, 21)
	_draad(v, [x - 22, 35], [x - 20, 84]); _draad(v, [x + 15, 35], [x + 14, 76]); _draad(v, [x - 4, 37], [x - 4, 82])
	# de staart, in drie losse stukken met een pin ertussen
	for q: Array in [[-20, 90, 7.5, 6.5, 0], [-28, 87 - d, 5.5, 4.6, 1], [-34, 83 - d * 2, 3.8, 3.2, 2]]: v.ov(x + q[0], q[1], q[2], q[3], R.GROEN, 3, {"bol": true})
	for k: Array in [[-13.0, 8.0], [6.0, -6.0]]: _poot(v, x + k[0], 97, 9, 6.0, k[1] + d * 16)
	v.ov(x - 4, 92, 18, 9.5, R.HOUT, 2, {"bol": true})
	for y in range(78, 92): for px in range(int(x) - 24, int(x) + 13):      # alleen de rug is al groen
		if v.vol(px, y) and v._rijen[v._rij[y * 270 + px]] == R.HOUT and y < 90 + sin(px * 0.8) * 1.4 and px < x + 6 + sin(y * 1.1) * 2.0: v.zet(px, y, R.GROEN, v._toon[y * 270 + px] + 1)
	for i in 6: v.vh([[x - 20 + i * 5.4, 84.6 - 2.6 * sin((i + 0.6) * 0.55)], [x - 17.4 + i * 5.4, 79 - 2.6 * sin((i + 0.6) * 0.55)], [x - 14.8 + i * 5.4, 84.6 - 2.6 * sin((i + 0.6) * 0.55)]], R.GROEN, 2)
	for k: Array in [[-8.0, 2.0], [11.0, -2.0]]: _poot(v, x + k[0], 99, 9, 6.6, k[1] - d * 16, R.HOUT, 3)
	# de kop: onderkaak, bovenkaak, een bult voor de ogen
	v.vh([[x + 8, 92], [x + 29, 94 + absf(d) * 2], [x + 29, 97.5 + absf(d) * 2], [x + 9, 98]], R.HOUT, 3)
	v.vh([[x + 6, 82], [x + 15, 79], [x + 29, 84], [x + 31, 88], [x + 29, 91], [x + 8, 92]], R.HOUT, 2)
	v.ov(x + 13, 79, 6.0, 5.4, R.HOUT, 2, {"bol": true})
	v.ov(x + 28.4, 83.6, 2.4, 1.8, R.HOUT, 1, {"bol": true, "lijn": false})
	for i in 6: v.vh([[x + 12 + i * 3, 91], [x + 15 + i * 3, 91], [x + 13.5 + i * 3, 94.4]], R.PAPIER, 0, {"kant": false, "lijn": false})
	v.zet(int(x) + 9, 92, R.NOOT, 6)
	if p.get("gezicht", false):
		_oog(v, x + 13.4, 78.6, 3.3)
		v.zet(int(x) + 28, 84, R.NOOT, 7)
		v.ov(x + 12, 86.6, 2.4, 1.5, R.ROZE, 2, {"kant": false, "lijn": false})
		v.slinger([[x + 10, 91], [x + 8, 89.6], [x + 7.4, 87.6]], 1.0, R.NOOT, 6, {"kant": false, "lijn": false})
	else:
		_stip(v, x + 13, 78.4, 2.8)
		for i in range(int(x) + 8, int(x) + 30): if posmod(i, 4) < 2: v.zet(i, 87, R.KAFT, 5)
	v.omlijn()
	return v.plaat(M.POP3, Kamer.licht)
