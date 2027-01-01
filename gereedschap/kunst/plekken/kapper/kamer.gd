# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kapsalon: perzikroze muren met een rand tegels, een geblokte vloer, een wand vol spiegels en een groot raam aan het water. Het licht komt van buiten, over het water.
const Vel := preload("res://plekken/klokkenmaker/vel.gd")
const R := preload("res://plekken/klokkenmaker/rijen.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")

const PERZIK: Array = [Color("#FFF1E2"), Color("#FDDFCD"), Color("#F8C9B8"), Color("#EDB0A6"), Color("#DB9799"), Color("#C18090"), Color("#A26B85"), Color("#825876"), Color("#654763"), Color("#4C384E")]      ## de muur
const GLAS: Array = [Color("#FBFEF8"), Color("#ECF7F4"), Color("#D9EDEF"), Color("#C3DFE6"), Color("#AACCD9"), Color("#90B4C8"), Color("#789BB4"), Color("#62829E"), Color("#506A86"), Color("#40566F")]
const TEGELB: Array = [Color("#CFE9E2"), Color("#A3D0CC"), Color("#7AB3B5"), Color("#5C979F"), Color("#497E8C"), Color("#3E6A7C"), Color("#36586C"), Color("#2F485B"), Color("#293A4B"), Color("#232E3C")]      ## de donkere tegels

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func _om(x: float, y: float, m: Vector2, r: Vector2) -> float: return _val(Vector2((x - m.x) / r.x, (y - m.y) / r.y).length())

## De baan licht die door het raam over de vloer valt. 0 tot 1.
static func zon(x: float, y: float) -> float:
	var s := y - M.VLOER
	if s < 34.0 or s > 124.0: return 0.0
	var links := -6.0 + s * 0.52
	var u := (x - links) / (66.0 + s * 0.50)
	if u < 0.0 or u > 1.0: return 0.0
	var w := (s - 34.0) / 90.0
	if absf(u - 0.5) < 0.022 or absf(w - 0.42) < 0.026: return 0.15
	return clampf(minf(u, 1.0 - u) * 18.0, 0.0, 1.0) * clampf((124.0 - s) / 30.0, 0.3, 1.0)

static func licht(x: int, y: int) -> float:
	var l := 1.2
	l += 1.7 * clampf((24.0 - y) / 130.0, 0.0, 1.0)
	l += 1.1 * clampf((x - 190.0) / 90.0, 0.0, 1.0)
	l += 0.9 * clampf((y - 300.0) / 60.0, 0.0, 1.0)
	l -= 0.9 * _om(x, y, Vector2(60, 120), Vector2(130, 130))
	if y >= M.VLOER:
		l += 0.3
		l -= 1.7 * zon(x + 0.5, y + 0.5)
	return maxf(-1.0, l)

static func teken() -> Vel:
	var v := Vel.new(270, 360 + M.BOVEN)
	_muur(v, M.BOVEN)
	_ruit(v, M.BOVEN)
	_spiegeltjes(v, M.BOVEN)
	_plank(v, M.BOVEN)
	_vloer(v, M.BOVEN)
	_toonbank(v, M.BOVEN)
	_droogstoel(v, M.BOVEN)
	return v

static func _muur(v: Vel, o: int) -> void:
	for y in range(-o, M.VLOER):
		for x in 270:
			var t := 2
			if y < 176:
				if posmod(x + 3, 24) < 12: t = 1                               # brede zachte banen
				if Ruis.punt(floori(x / 5.0), y, 12) < 0.015: t += 1
				v.zet(x, y + o, PERZIK, t)
			else:                                                             # tegels, met een randje erboven
				var ty := posmod(y - 182, 13)
				var tx := posmod(x + (floori((y - 182) / 13.0) % 2) * 9, 18)
				if y < 182: v.zet(x, y + o, TEGELB, [2, 3, 3, 3, 4, 6][y - 176])
				else: v.zet(x, y + o, R.PAPIER, 4 if ty == 0 or tx == 0 else 1 if ty == 1 or tx == 17 else 2)
	# een kooflijst bovenaan, en daaronder slingerende krullen van gips
	for y in range(-o, -84):
		for x in 270: v.zet(x, y + o, R.PAPIER, [2, 2, 2, 3, 3, 2, 1, 2, 3, 4, 2, 2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 2, 1, 2, 3, 4, 2, 2, 2, 3, 3, 3, 4, 4, 5][clampi(y + o, 0, 35)])
	for i in 12: v.slinger([[i * 24.0 - 8, -98 + o], [i * 24.0 - 2, -104 + o], [i * 24.0 + 4, -98 + o], [i * 24.0 + 10, -92 + o], [i * 24.0 + 16, -98 + o]], 2.2, R.PAPIER, 1)
	for x in 270: for d in 5: v.tint(x, -84 + d + o, 2 if d < 2 else 1)

# ------------------------------------------------------------------ het raam, en het water

static func _buiten(x: int, y: int) -> Color:
	var lucht := [Color("#9CCFEF"), Color("#B3DCF2"), Color("#CCE8F2"), Color("#E3F0EA"), Color("#F8F0DA"), Color("#FFE9C4")]
	if y < 108:
		# huizen aan de overkant, elk met een eigen gevel
		for q: Array in [[4, 17, 66, Color("#E9B6A0"), Color("#C98F84"), 0], [21, 15, 74, Color("#F2DDB4"), Color("#D6B890"), 1], [36, 18, 62, Color("#B9CFC4"), Color("#93AFA8"), 2], [54, 16, 70, Color("#D9A9B4"), Color("#B98697"), 0], [70, 14, 64, Color("#F2DDB4"), Color("#D6B890"), 1]]:
			var u: int = x - q[0]
			if u < 0 or u >= q[1]: continue
			var midden: float = absf(u - q[1] * 0.5 + 0.5)
			var top: float = q[2]
			match q[5]:
				0: top = q[2] + floorf(midden / 2.0) * 3.0                          # trapgevel
				1: top = q[2] + midden * midden * 0.16                             # klokgevel
				2: top = q[2] + midden * 1.1
			if y < top: continue
			if y < top + 2: return Color("#FFF8EA")
			if y > 100 and midden < 2: return Color("#6B5A6E")
			if (u % 5) in [2, 3] and posmod(y - int(q[2]), 9) in [5, 6, 7] and y > q[2] + 10 and y < 99: return Color("#7B8FB0") if (x + y) % 7 else Color("#DDEBF2")
			return q[3] if u > 1 else q[4]
		for q: Array in [[18, 48, 11, 4], [28, 45, 10, 5], [37, 48, 10, 4], [64, 56, 8, 3]]:
			if Vector2((x - q[0]) / float(q[2]), (y - q[1]) / float(q[3])).length() < 1.0 and y < q[1] + 2: return Color("#FFFEF8")
		return lucht[clampi(Vel.trap((y - 34) / 74.0 * 6.0, x, y), 0, 5)]
	if y < 112: return Color("#A8978F") if y > 109 else Color("#D6C6B4")        # de kade
	# de reiger staat in het water. Hij staat altijd wel ergens
	var rx := x - 28
	var ry := y - 104
	if ry >= 8 and ry < 24:
		if (rx == 0 or rx == 2) and ry > 17: return Color("#6B6A80")
		if Vector2((rx - 1) / 4.0, (ry - 15) / 3.0).length() < 1.0: return Color("#8E93AC") if rx < 2 else Color("#A9AEC2")
		if rx == 4 and ry > 9 and ry < 15: return Color("#DDE0EA")
		if rx in [4, 5] and ry in [8, 9]: return Color("#DDE0EA")
		if rx in [6, 7, 8] and ry == 9: return Color("#EDB952")
	# het water: weerspiegeling van de huizen, en lichtjes
	var g := sin(y * 0.9 + sin(x * 0.21) * 2.0) * 0.5 + 0.5
	var r := Ruis.punt(x / 4, y, 6)
	if r < 0.10: return Color("#F4FBF2")
	if y < 130 and g > 0.55: return Color("#C9BCB6") if (x / 9) % 2 else Color("#BFCFC9")
	return Color("#8FC7DA") if g > 0.4 else Color("#7AB6D0") if y < 150 else Color("#6AA6C6")

static func _ruit(v: Vel, o: int) -> void:
	var q: Array = M.RUIT
	v.blok(q[0] - 8, q[1] - 7 + o, q[2] + 7, q[3] + 6 + o, TEGELB, 2)
	v.blok(q[0] - 3, q[1] - 2 + o, q[2] + 2, q[3] + 2 + o, TEGELB, 4, {"lijn": false})
	for y in range(q[1], q[3]):
		for x in range(q[0], q[2]):
			var k := _buiten(x, y)
			if posmod(x + y, 62) < 5 and y < 120: k = k.lerp(Color("#FFFEF8"), 0.30)
			v.kleur(x, y + o, k)
	for y in range(q[1], q[3]): for d in 3: v.zet(39 + d, y + o, TEGELB, [5, 3, 1][d])
	for x in range(q[0], q[2]): for d in 3: v.zet(x, 62 + d + o, TEGELB, [1, 2, 5][d])
	v.blok(-4, q[3] + 4 + o, q[2] + 11, q[3] + 10 + o, R.PAPIER, 1)
	# een plantje in de vensterbank
	for i in 7: v.blad(64, q[3] - 7 + o, 64 + cos(-PI * (0.12 + i * 0.127)) * 15, q[3] - 7 + sin(-PI * (0.12 + i * 0.127)) * 14 + o, 2.4, 0.8 if i < 3 else -0.8, R.GROEN, 3)
	v.vh([[57, q[3] - 9 + o], [71, q[3] - 9 + o], [69, q[3] + 4 + o], [59, q[3] + 4 + o]], R.PERZIKPOT, 3)

# ------------------------------------------------------------------ de wand

## Een spiegel met een lijst. vorm: "rond", "ovaal", "ruit", "vierkant", "zon".
static func spiegeltje(v: Vel, x: float, y: float, r: float, vorm: String, rij: Array) -> void:
	var d := Vel.new(70, 70)
	var c := 35.5
	var glans := func(px: int, py: int) -> int: return 1 + int(posmod(px + py, 19) < 4) * -1 + int(py > c + r * 0.4)
	match vorm:
		"rond":
			d.ov(c, c, r + 2.6, r + 2.6, rij, 3)
			d.ov(c, c, r, r, GLAS, glans, {"kant": false})
		"ovaal":
			d.ov(c, c, r * 0.8 + 2.6, r * 1.2 + 2.6, rij, 3)
			d.ov(c, c, r * 0.8, r * 1.2, GLAS, glans, {"kant": false})
		"ruit":
			d.vh([[c, c - r - 4], [c + r + 4, c], [c, c + r + 4], [c - r - 4, c]], rij, 3)
			d.vh([[c, c - r], [c + r, c], [c, c + r], [c - r, c]], GLAS, glans, {"kant": false})
		"vierkant":
			d.blok(c - r - 2.6, c - r - 2.6, c + r + 2.6, c + r + 2.6, rij, 3, {"rond": 2.0})
			d.blok(c - r, c - r, c + r, c + r, GLAS, glans, {"kant": false})
		"zon":
			for i in 12: d.st([[c, c], [c + cos(i * TAU / 12.0) * (r + 7), c + sin(i * TAU / 12.0) * (r + 7)]], 2.0, rij, 3 + i % 2, {"kant": false})
			d.ov(c, c, r + 2.4, r + 2.4, rij, 3)
			d.ov(c, c, r, r, GLAS, glans, {"kant": false})
	d.omlijn()
	v.plak(d, int(x) - 35, int(y) - 35)

static func _spiegeltjes(v: Vel, o: int) -> void:
	for q: Array in [[151, 74, 5, "rond", R.ROOD], [151, 95, 4, "ruit", R.PETROL], [151, 116, 5, "ovaal", R.ROOD],
		[92, -22, 9, "zon", R.GOUD], [124, -32, 7, "rond", R.PETROL], [152, -16, 9, "ovaal", R.GOUD], [182, -36, 8, "vierkant", R.ROOD], [212, -18, 9, "rond", R.GOUD], [244, -36, 7, "ruit", R.PETROL], [251, -10, 5, "rond", R.ROOD],
		[28, -24, 10, "rond", R.GOUD], [60, -42, 8, "ovaal", R.ROOD], [14, -58, 6, "ruit", R.GOUD], [66, -12, 5, "vierkant", R.PETROL], [96, -56, 6, "vierkant", R.GOUD], [150, -56, 6, "rond", R.ROOD], [218, -62, 7, "zon", R.GOUD], [40, -66, 5, "rond", R.PETROL]]:
		spiegeltje(v, q[0], q[1] + o, q[2], q[3], q[4])

static func _plank(v: Vel, o: int) -> void:
	var y := M.PLANK + o
	v.blok(84, y, 274, y + 4, R.PAPIER, 1)
	for x: int in [92, 168, 262]: v.slinger([[x, y + 4], [x + 1, y + 9], [x - 3, y + 11]], 2.4, R.GOUD, 3)
	for x in range(84, 270): v.tint(x, y + 5, 2); v.tint(x, y + 6, 1)
	for x: int in M.PRUIKEN:                                                 # houten hoofden, zonder gezicht
		v.blok(x - 6, y - 3, x + 6, y, R.HOUT, 3, {"rond": 1.0})
		v.blok(x - 2, y - 8, x + 2, y - 2, R.HOUT, 4)
		v.ov(x, y - 14, 7.4, 8.4, R.HOUT, 2, {"bol": true})

# ------------------------------------------------------------------ vloer en meubels

static func _vloer(v: Vel, o: int) -> void:
	const B := 30.0
	for y in range(M.VLOER, 360):
		var z := 226.0 / (y + 0.5 - 134.0)
		for x in 270:
			var wx := (x + 0.5 - 135.0) * z + 15.0
			var wz := 400.0 * z
			var i := floori(wx / B)
			var j := floori(wz / B)
			var fx := wx / B - i
			var fz := wz / B - j
			var donker := posmod(i + j, 2) == 0
			var t := 2 + int(Ruis.heel(i, j, 4) % 5 == 0)
			if fx < 0.035 * z or fz < 0.05 * z: t += 2
			elif fx > 1.0 - 0.04 * z or fz > 1.0 - 0.05 * z: t -= 1
			elif Ruis.vlek(wx, wz * 0.6, 7.0, 3) > 0.84: t += 1
			v.zet(x, y + o, TEGELB if donker else R.PAPIER, t - int(donker))
	for y in range(M.VLOER, M.VLOER + 6): for x in 270: v.tint(x, y + o, 2 if y < M.VLOER + 3 else 1)
	v.veeg(113, 268 + o, 25, 6, 2)
	v.veeg(189, 268 + o, 25, 6, 2)
	v.veeg(246, 242 + o, 24, 5, 2)
	v.veeg(33, 270 + o, 30, 7, 2)

static func _toonbank(v: Vel, o: int) -> void:
	v.blok(84, M.BLAD + 4 + o, 222, M.VLOER + 6 + o, R.PAPIER, 3)
	for i in 4:
		var x := 88 + i * 33
		v.blok(x, M.BLAD + 9 + o, x + 30, M.BLAD + 22 + o, R.PAPIER, 2)
		v.blok(x + 11, M.BLAD + 14 + o, x + 19, M.BLAD + 16.5 + o, R.GOUD, 3)
		v.blok(x, M.BLAD + 26 + o, x + 30, M.VLOER + o, R.PAPIER, 2)
		v.blok(x + 3, M.BLAD + 29 + o, x + 27, M.VLOER - 3 + o, R.PAPIER, 3, {"lijn": false})
		v.ov(x + 24, M.BLAD + 44 + o, 1.5, 1.8, R.GOUD, 2)
	# het blad is van marmer
	for y in range(M.BLAD - 9, M.BLAD):
		for x in range(83 + int((M.BLAD - y) * 0.3), 223 - int((M.BLAD - y) * 0.3)):
			v.zet(x, y + o, R.PAPIER, 1 + int(absf(sin(x * 0.11 + y * 0.6 + sin(x * 0.05) * 2.0)) < 0.10) * 3)
	v.blok(81, M.BLAD + o, 225, M.BLAD + 5 + o, R.PAPIER, 1)
	for x in range(84, 222): v.tint(x, M.BLAD + 6 + o, 2); v.tint(x, M.BLAD + 7 + o, 1)
	# flesjes, een kwast, een pot met kammen in blauw water, een bus schuim met een toef
	var y := float(M.BLAD - 1 + o)
	for q: Array in [[92, 15, 3.4, R.ROOD], [100, 11, 3.0, R.GOUD], [132, 13, 3.2, R.GROEN], [139, 17, 3.4, R.LILA], [170, 12, 3.0, R.PETROL], [206, 16, 3.4, R.KOPER], [214, 11, 3.0, R.ROZE]]:
		v.blok(q[0] - q[2], y - q[1] + 4, q[0] + q[2], y, q[3], func(px: int, _py: int) -> int: return 3 + int(px < q[0] - 1) - int(px == int(q[0]) + 1) * 2, {"rond": 1.2})
		v.blok(q[0] - 1.2, y - q[1], q[0] + 1.2, y - q[1] + 4, R.PAPIER, 2)
		v.blok(q[0] - q[2], y - 6, q[0] + q[2], y - 3, R.PAPIER, 1, {"lijn": false, "kant": false})
	for q: Array in [[178, -17, R.NOOT], [181, -20, R.ROOD], [184, -16, R.GOUD]]: v.st([[181, y - 2], [q[0], y + q[1]]], 2.4, q[2], 3)
	v.blok(176, y - 11, 187, y, R.BLAUW, func(px: int, _py: int) -> int: return 3 - int(px == 184) * 2, {"rond": 1.4})
	v.blok(176, y - 12, 187, y - 9, GLAS, 1, {"lijn": false})
	v.st([[112, y - 2], [121, y - 6]], 3.0, R.HOUT, 3)
	v.ovs(124, y - 7.4, 4.6, 3.4, -24, R.PAPIER, 1)

## De stoel onder de droogkap, van voren.
static func _droogstoel(v: Vel, o: int) -> void:
	var x := float(M.DROOGKAP.x)
	var y := float(M.DROOGKAP.y + o)
	v.ov(x, y - 3, 17, 5, R.LOOD, 2)
	v.blok(x - 4, y - 22, x + 4, y - 4, R.LOOD, 2)
	v.blok(x - 19, y - 72, x + 19, y - 26, R.PETROL, 3, {"rond": 9.0})
	v.blok(x - 14, y - 67, x + 14, y - 32, R.PETROL, 2, {"rond": 6.0, "lijn": false})
	for q: Array in [[-6, -56], [6, -56], [0, -48], [-8, -42], [8, -42]]: v.ov(x + q[0], y + q[1], 1.3, 1.3, R.PETROL, 5, {"kant": false, "lijn": false})
	for k: float in [-1.0, 1.0]:
		v.blok(x + k * 22 - 3.5, y - 44, x + k * 22 + 3.5, y - 22, R.PETROL, 4, {"rond": 2.0})
		v.blok(x + k * 22 - 4.5, y - 47, x + k * 22 + 4.5, y - 42, R.LOOD, 1, {"rond": 2.0})
	v.blok(x - 21, y - 32, x + 21, y - 20, R.PETROL, 2, {"rond": 4.0})
	v.blok(x - 21, y - 23, x + 21, y - 18, R.LOOD, 2, {"rond": 1.0})
