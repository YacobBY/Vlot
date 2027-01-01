# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De boot zelf: romp, dek, reling, dekzeil, fornuis, tafel, kar en stuurhut. Hij is een los ding (`boot`), want de oever schuift achter hem langs.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")

static func licht(x: int, y: int) -> float:
	var l := 0.3
	if y > M.ZEIL[2] - 2 and y < M.DEKVOOR and x < 210:                     # in de schaduw van het zeil
		l += 1.1 * clampf((210.0 - x) * 0.08, 0.0, 1.0) * (1.0 if y < 274 else clampf((288.0 - y) / 14.0, 0.0, 1.0))
	if y >= M.DEKVOOR: l += 0.5 * clampf((y - 300.0) / 40.0, 0.0, 1.0)
	return l

## Hoe laag de schulprand van het zeil hangt op kolom x.
static func schulp(x: float) -> float: return M.ZEIL[2] - 3.4 + 3.4 * sqrt(maxf(0.0, 1.0 - pow((fposmod(x - 14.0, 16.0) - 8.0) / 8.0, 2.0)))

static func _streep(x: float) -> bool: return posmod(int(floorf((x - 14.0) / 16.0)), 2) == 0

static func teken(avond: bool) -> Vel:
	var v := Vel.new()
	_achter(v)
	_hut(v, avond)
	_reling(v)
	_dek(v)
	_romp(v, avond)
	_zeil(v)
	_fornuis(v)
	_tafel(v)
	_kar(v)
	v.omlijn(6)
	_lampionnen(v, avond)
	return v

static func plaat(avond: bool) -> Art.Plaat: return teken(avond).plaat(Vector2i(135, M.WATER), licht)

static func _achter(v: Vel) -> void:
	# de palen van het zeil, en de pijp van het fornuis
	for x: int in [20, 200]: v.blok(x, 158, x + 4, M.DEK + 2, R.PAPIER, 2)
	for x: int in [66, 132]: v.blok(x, 158, x + 3, M.DEK, R.PAPIER, 4)
	v.blok(34, 120, 40, 226, R.IJZER, 4)
	v.blok(32, 117, 42, 121, R.IJZER, 3)
	v.blok(33, 190, 41, 193, R.IJZER, 2)
	# de schoorsteen van de motor
	v.blok(228, 146, 240, 190, R.ROOD, 3)
	v.blok(228, 152, 240, 158, R.PAPIER, 1)
	v.blok(226, 143, 242, 148, R.IJZER, 4)

static func _hut(v: Vel, avond: bool) -> void:
	v.blok(206, 192, 252, 264, R.PAPIER, func(x: int, _y: int) -> int: return 3 if posmod(x, 7) == 0 else 2)
	v.blok(202, 184, 257, 193, R.PETROL, 4)
	v.blok(202, 184, 257, 187, R.PETROL, 2, {"kant": false, "lijn": false})
	v.blok(206, 240, 252, 264, R.PETROL, func(x: int, _y: int) -> int: return 5 if posmod(x, 7) == 0 else 4)
	v.blok(212, 198, 246, 222, R.PETROL, 4)                                  # het grote raam
	for y in range(200, 220): for x in range(214, 244):
		if x in [228, 229]: continue
		v.kleur(x, y, (Palet.LICHT if (x + y) % 7 > 1 else Palet.LICHT_D) if avond else (Color("#EAF5EE") if posmod(x + y, 13) < 4 else Color("#BFDCD8")))
	v.blok(214, 212, 222, 220, R.ROOD, 4, {"lijn": false})                    # een theepot in de vensterbank
	v.ov(218, 210, 2, 1.4, R.ROOD, 3, {"lijn": false})
	v.ov(243, 234, 8.6, 8.6, R.ROOD, func(x: int, y: int) -> int: return 3, {})        # een reddingsboei
	for q: Array in [[243, 226, 4, 3], [243, 242, 4, 3], [235, 234, 3, 4], [251, 234, 3, 4]]: v.blok(float(q[0]) - q[2] * 0.5, float(q[1]) - q[3] * 0.5, float(q[0]) + q[2] * 0.5, float(q[1]) + q[3] * 0.5, R.PAPIER, 1, {"lijn": false, "kant": false})
	v.ov(243, 234, 4.0, 4.0, R.PETROL, 5, {"kant": false})

static func _reling(v: Vel) -> void:
	for x in range(8, 206, 18): v.blok(x, 240, x + 2.4, M.DEK + 1, R.PAPIER, 3)
	v.blok(4, 238, 204, 241, R.HOUT, 3)
	v.blok(6, 250, 204, 251.4, R.PAPIER, 4, {"lijn": false})
	v.slinger([[252, 246], [260, 244], [268, 236]], 2.6, R.HOUT, 3)
	v.blok(258, 244, 260.4, 284, R.PAPIER, 3)

static func _dek(v: Vel) -> void:
	v.vh([[8, M.DEK], [254, M.DEK], [266, 284], [264, M.DEKVOOR], [3, M.DEKVOOR]], R.HOUT, func(x: int, y: int) -> int:
		var t := (y - M.DEK) / 33.0
		var rij := int(pow(t, 0.8) * 8.0)
		var rest := pow(t, 0.8) * 8.0 - rij
		if rest < 0.13: return 5
		if posmod(x + rij * 47, 88) == 0: return 5
		if posmod(x + rij * 47, 88) in [2, 86]: return 4
		return 2 + int(Ruis.vlek(x + rij * 60.0, rij * 9.0, 20.0, 5) > 0.5) + int(Ruis.vlek(x * 0.5, y * 5.0, 7.0, 6) > 0.72))

static func _romp(v: Vel, avond: bool) -> void:
	v.vh([[2, M.DEKVOOR - 1], [264, M.DEKVOOR - 1], [269, 283], [262, 312], [250, M.WATER + 4], [12, M.WATER + 4], [4, 318]], R.ROOD, func(x: int, y: int) -> int: return 5 if posmod(y - 295 + int(maxf(0.0, x - 220.0) * 0.12), 9) == 0 else (3 if Ruis.vlek(x, y * 4.0, 16.0, 8) < 0.62 else 4))
	v.vh([[1, M.DEKVOOR - 2], [264, M.DEKVOOR - 2], [270, 281], [270, 286], [265, 301], [1, 301]], R.PAPIER, 1)
	for y in range(327, M.WATER + 5): for x in range(8, 258): if v.vol(x, y): v.zet(x, y, R.PETROL, 6)
	for x: int in [92, 126, 160, 194]:                                       # patrijspoorten
		v.ov(x, 313, 7.0, 7.0, R.GOUD, 3)
		v.ov(x, 313, 4.8, 4.8, R.PETROL, 5, {"kant": false})
		for yy in range(-4, 5): for xx in range(-4, 5): if Vector2(xx, yy).length() < 4.4: v.kleur(x + xx, 313 + yy, (Palet.LICHT if yy < 1 else Palet.LICHT_D) if avond else (Color("#D8ECE8") if xx + yy in [0, 1] else Color("#8FBDC4")))
	for i in 3: v.zet(158 + i * 2, 312, R.PRUIM, 8)
	for x: int in [158, 163]: for yy in 2: v.kleur(x, 311 + yy, Color("#3F3546"))       # wie kijkt daar?
	# het boegbeeld: een koekenpan
	v.st([[256, 292], [267, 300]], 2.4, R.GOUD, 3)
	v.ov(266, 302, 6.5, 6.5, R.GOUD, 2, {"bol": true})
	v.ov(266, 302, 4.0, 4.0, R.GOUD, 3, {"kant": false})

static func _zeil(v: Vel) -> void:
	var y0: int = M.ZEIL[0]
	var y1: int = M.ZEIL[1]
	for y in range(y0, M.ZEIL[2] + 1):
		for x in range(12, 210):
			if y < y1:
				var t := float(y - y0) / (y1 - y0)
				var links := lerpf(28.0, 14.0, t)
				var rechts := lerpf(194.0, 206.0, t)
				if x < links or x >= rechts: continue
				var u := 14.0 + (x - links) / (rechts - links) * 192.0
				v.zet(x, y, R.ROOD if _streep(u) else R.PAPIER, (2 if _streep(u) else 1) + int(y == y0) - int(t > 0.84))
			elif x >= 14 and x < 206 and y < schulp(x + 0.5):
				v.zet(x, y, R.ROOD if _streep(x) else R.PAPIER, (4 if _streep(x) else 3) + int(y == y1))
	v.ov(M.STAPEL.x, 143, 25, 5.4, R.PRUIM, 7, {"kant": false})               # het gat waar de stapel door past
	v.ov(M.STAPEL.x, 143, 23, 4.0, R.PRUIM, 8, {"kant": false, "lijn": false})

static func _fornuis(v: Vel) -> void:
	var m := M.FORNUIS
	# een zak meel en een kom beslag op een krukje
	v.blok(6, 240, 24, 264, R.PAPIER, 2, {"rond": 5.0})
	v.blok(9, 236, 21, 242, R.PAPIER, 3, {"rond": 2.0})
	v.vh([[10, 251], [15, 246], [20, 251], [15, 256]], R.GOUD, 3, {"lijn": false})
	v.blok(m.x - 24, 226, m.x + 24, 231, R.IJZER, 3)
	v.blok(m.x - 22, 231, m.x + 22, 257, R.PETROL, 5)
	v.blok(m.x - 18, 234, m.x + 4, 253, R.PETROL, 6)
	v.blok(m.x - 15, 237, m.x + 1, 249, R.PRUIM, 7, {"kant": false})
	for y in range(238, 249): for x in range(m.x - 14, m.x + 1):               # het vuur
		var h := 5.0 + 4.0 * sin(x * 0.9) + 2.0 * Ruis.punt(x, 1, 3)
		if 249 - y < h: v.kleur(x, y, Palet.VUUR if 249 - y > h * 0.62 else (Palet.LICHT_D if 249 - y > h * 0.3 else Palet.LICHT))
	v.blok(m.x - 18, 251, m.x + 4, 253, R.GOUD, 3, {"lijn": false})
	for i in 3: v.ov(m.x + 9 + i * 5, 236, 1.8, 1.8, R.GOUD, 2)
	v.blok(m.x + 8, 242, m.x + 20, 254, R.PETROL, 4, {"lijn": true})
	v.blok(m.x + 12, 244, m.x + 16, 246, R.GOUD, 2, {"lijn": false})
	for x: int in [-15, 15]:                                                 # wieltjes
		v.ov(m.x + x, 260, 5.4, 5.4, R.GOUD, 4)
		v.ov(m.x + x, 260, 2.4, 2.4, R.ROOD, 4, {"kant": false})
	# een lat met lepels boven het fornuis
	v.blok(44, 186, 84, 188, R.HOUT, 3)
	for q: Array in [[50, 15], [59, 12], [68, 16], [77, 13]]:
		v.st([[q[0], 188], [q[0], 188 + int(q[1])]], 1.3, R.IJZER, 2)
		if q[0] == 59: v.blok(56, 198, 62, 206, R.IJZER, 3, {"rond": 1.0})
		else: v.ov(q[0], 189 + int(q[1]), 2.8, 3.2, R.IJZER, 3)

static func _tafel(v: Vel) -> void:
	var m := M.TAFEL
	v.blok(m.x - 22, 231, m.x + 22, 236, R.PAPIER, 0)
	# het kleed hangt tot op het dek; wie eronder zit staat in los.gd
	for y in range(235, 262):
		for x in range(m.x - 22, m.x + 22):
			var plooi := posmod(x - m.x + 60, 11) < 2
			if y > 259 + int(sin((x - m.x) * 0.57) * 1.6): continue
			var ruit := (int((x - m.x + 66) / 6.0) + int((y - 235) / 6.0)) % 2 == 0
			v.zet(x, y, R.ROOD if ruit else R.PAPIER, (3 if ruit else 1) + int(plooi) * 2 + int(y == 235) * 2)
	# borden, een beker met bestek, en een vaasje
	for q: Array in [[m.x - 12, 0], [m.x + 1, 1]]:
		v.ov(q[0], 230.4, 7.0, 2.0, R.BLAUW, 1)
		v.ov(q[0], 229.0, 5.0, 1.8, R.GOUD, 3)
	v.blok(m.x - 19, 216, m.x - 15, 229, R.PETROL, 2, {"lijn": false})
	for q: Array in [[-19, 211], [-17, 208], [-15, 212]]: v.ov(m.x + int(q[0]), q[1], 2.0, 2.0, R.LILA if q[0] == -17 else R.ROZE, 2)

static func _kar(v: Vel) -> void:
	var m := M.STAPEL
	v.blok(m.x - 23, m.y + 1, m.x + 23, m.y + 5, R.HOUT, 2)
	for x: int in [-20, 17]: v.blok(m.x + x, m.y + 4, m.x + x + 3, M.DEK + 1, R.HOUT, 4)
	v.blok(m.x - 20, m.y + 8, m.x + 20, m.y + 10, R.HOUT, 4, {"lijn": false})
	for x: int in [-16, 16]:
		v.ov(m.x + x, M.DEK, 4.6, 4.6, R.ROOD, 3)
		v.ov(m.x + x, M.DEK, 1.6, 1.6, R.GOUD, 2, {"kant": false})
	v.ov(m.x, m.y, 21, 2.4, R.PAPIER, 1)

static func _lampionnen(v: Vel, avond: bool) -> void:
	for i in M.LAMPIONNEN.size():
		var q: Array = M.LAMPIONNEN[i]
		v.st([[q[0], 160], [q[0], int(q[1]) - 6]], 0.9, R.IJZER, 4, {"lijn": false})
		for y in range(-6, 7): for x in range(-6, 7):
			var d := Vector2(x / 5.6, y / 6.0).length()
			if d > 1.0: continue
			if avond: v.kleur(int(q[0]) + x, int(q[1]) + y, Palet.LICHT_D if d > 0.74 or y % 3 == 0 else Palet.LICHT)
			else: v.zet(int(q[0]) + x, int(q[1]) + y, [R.GOUD, R.PETROL, R.KOPER, R.GOUD][i], 3 + int(d > 0.74) + int(y % 3 == 0) - int(x > 1 and y < 0) * 2)
		v.blok(int(q[0]) - 2, int(q[1]) - 7, int(q[0]) + 2, int(q[1]) - 5, R.IJZER, 4, {"lijn": false})
