# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles in de letterzetterij wat het verhaal kan laten bewegen of openmaken.
const Vel := preload("res://plekken/klokkenmaker/vel.gd")
const R := preload("res://plekken/klokkenmaker/rijen.gd")
const M := preload("maten.gd")
const Kamer := preload("kamer.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

# ------------------------------------------------------------------ de handpers

## Een ijzeren handpers, van opzij. Bovenop staat een gouden reiger als tegengewicht. open: het bed met de loden regels ligt ernaast, met het raam ernaast omhoog;
## dicht: het bed ligt eronder, en de hefboom is naar je toe getrokken.
static func pers(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var dicht: bool = p.get("dicht", false)
	var y := 181.0 if dicht else 168.0                                       # de onderkant van de plaat is y + 9
	# de rails, met een eigen poot vooraan
	v.blok(141, 206, 147, 268, R.ZWART, 4)
	v.blok(137, 266, 152, 272, R.ZWART, 4, {"rond": 2.0})
	v.blok(136, 204, 262, 210, R.ZWART, 3)
	for x in range(138, 262, 3): v.zet(x, 205, R.ZWART, 1)
	# het frame: twee zuilen op klauwpoten, met een boog erboven
	for k: float in [-1.0, 1.0]:
		var x := 226.0 + k * 22.5
		v.slinger([[x, 246], [x + k * 2, 258], [x + k * 9, 267], [x + k * 14, 268]], 7.0, R.ZWART, 4)
		v.ov(x + k * 14, 268, 5, 4, R.GOUD, 3, {"bol": true})
		v.blok(x - 5, 128, x + 5, 254, R.ZWART, func(px: int, _y: int) -> int: return 4 if px < x - 1 else 2 if px < x + 2 else 3)
		for yy: float in [150.0, 196.0, 236.0]: v.blok(x - 6.5, yy, x + 6.5, yy + 4, R.GOUD, 3, {"rond": 1.0})
	v.blok(206, 240, 246, 247, R.ZWART, 4)
	v.vh([[196, 136], [197, 124], [206, 115], [226, 110], [246, 115], [255, 124], [256, 136]], R.ZWART, 3)
	v.slinger([[202, 130], [210, 121], [226, 117], [242, 121], [250, 130]], 1.8, R.GOUD, 2, {"lijn": false})
	for k: float in [-1.0, 1.0]: v.slinger([[226 + k * 4, 128], [226 + k * 10, 124], [226 + k * 14, 128], [226 + k * 10, 131]], 1.6, R.GOUD, 3, {"lijn": false})
	# de plaat aan zijn schroef
	v.blok(221, 134, 231, y, R.LOOD, func(px: int, py: int) -> int: return 2 + int(posmod(py, 4) < 1) * 2 + int(px < 224))
	v.blok(217, 138, 235, 146, R.GOUD, 3, {"rond": 2.0})
	v.vh([[214, y], [238, y], [250, y + 4], [250, y + 9], [202, y + 9], [202, y + 4]], R.ZWART, 3)
	v.blok(203, y + 7, 249, y + 9, R.GOUD, 4, {"lijn": false})
	# de hefboom
	if dicht: v.st([[222, 152], [196, 168], [166, 188]], 3.4, R.LOOD, 2); v.st([[166, 188], [154, 196]], 5.0, R.HOUT, 2)
	else: v.st([[222, 152], [194, 150], [170, 132]], 3.4, R.LOOD, 2); v.st([[170, 132], [160, 123]], 5.0, R.HOUT, 2)
	v.ov(222, 152, 4, 4, R.GOUD, 2, {"bol": true})
	# het bed, met de loden regels erop
	var bx := 203.0 if dicht else 141.0
	v.blok(bx, 196, bx + 46, 204, R.ZWART, 3)
	v.blok(bx + 1, 190 + int(dicht), bx + 45, 196, R.EIK, 4)
	for i in 13:
		var b := bx + 4 + i * 3
		if i % 5 != 4: v.blok(b, 188 + int(dicht) * 2, b + 2.6, 195, R.LOOD, 1 + i % 2, {"lijn": false})
	if dicht: v.blok(bx - 1, 188, bx + 47, 191, R.PAPIER, 2)
	else:
		# het raam dat erop klapt staat omhoog; er zit een schoon stuk perkament in
		v.vh([[138, 196], [124, 146], [151, 137], [165, 188]], R.ZWART, 4)
		v.vh([[141, 190], [129, 149], [148, 142.6], [160, 184]], R.PAPIER, func(px: int, py: int) -> int: return 1 + int((px + py) % 37 < 3), {"kant": false})
		for q: Array in [[140, 194], [162, 187]]: v.ov(q[0], q[1], 2, 2, R.GOUD, 2)
	# het wiel waarmee je het bed heen en weer draait
	v.ov(178, 216, 8, 8, R.ZWART, 3)
	v.ov(178, 216, 5, 5, R.ZWART, 6, {"kant": false, "lijn": false})
	var h := 1.9 if dicht else -0.5
	v.st([[178, 216], [178 + cos(h) * 15, 216 + sin(h) * 15]], 2.6, R.LOOD, 2)
	v.ov(178 + cos(h) * 16, 216 + sin(h) * 16, 2.8, 2.8, R.ROOD, 3, {"bol": true})
	# de reiger
	_reiger(v, 226, 110.0 + (2 if dicht else 0) * 0.0)
	v.omlijn(8)
	return v.plaat(M.PERS, Kamer.licht)

static func _reiger(v: Vel, x: float, y: float) -> void:
	v.blok(x - 8, y - 3, x + 8, y + 1, R.GOUD, 4, {"rond": 1.0})
	v.st([[x - 1, y - 3], [x - 1, y - 14]], 1.3, R.GOUD, 3)
	v.st([[x + 2, y - 3], [x + 4, y - 8], [x + 1, y - 13]], 1.3, R.GOUD, 4)
	v.vh([[x - 13, y - 13], [x - 6, y - 21], [x + 4, y - 23], [x + 7, y - 18], [x + 2, y - 13], [x - 5, y - 11]], R.GOUD, 3)
	v.st([[x - 11, y - 14], [x - 2, y - 17]], 1.0, R.GOUD, 5, {"kant": false, "lijn": false})
	v.slinger([[x + 4, y - 19], [x + 8, y - 25], [x + 4, y - 31], [x + 7, y - 36]], 2.6, R.GOUD, 2)
	v.ov(x + 8, y - 36, 3.0, 2.6, R.GOUD, 2)
	v.vh([[x + 10, y - 37.5], [x + 21, y - 34.6], [x + 10, y - 34.4]], R.GOUD, 2)
	v.st([[x + 7, y - 38], [x + 1, y - 38.6]], 1.0, R.GOUD, 4, {"kant": false})
	v.zet(int(x) + 9, int(y) - 37, R.NOOT, 8)

# ------------------------------------------------------------------ papier

static func _knijper(v: Vel, x: float, y: float) -> void: v.blok(x - 1.4, y - 3, x + 1.4, y + 4, R.HOUT, 3)

## Het grote vel, schoon en leeg. Het hangt aan drie knijpers.
static func vel(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var q: Array = M.VEL
	for y in range(q[1], q[3]):
		for x in range(q[0], q[2]):
			var hoek: int = (x - q[2] + 9) + (y - q[3] + 9)                   # het hoekje rechtsonder krult om
			if hoek > 9: continue
			var t := 0
			if hoek > 1: t = 3
			elif x < q[0] + 2 or y > q[3] - 3: t = 2
			elif x > q[2] - 3 or y < q[1] + 2: t = 0
			v.zet(x, y, R.PAPIER, t)
	for x in [q[0] + 12, (q[0] + q[2]) / 2, q[2] - 12]: _knijper(v, x, q[1])
	v.omlijn(5)
	return v.plaat(Vector2i((q[0] + q[2]) / 2, q[3]), func(x: int, y: int) -> float: return minf(1.0, Kamer.licht(x, y)))

const KLEIN := [[4, 15, 30, 42], [40, 13, 30, 44], [201, 13, 30, 42], [238, 15, 30, 44]]      ## [x, y, breed, hoog]

## De natte vellen naast het grote vel, met de lijn waar ze aan hangen. beeld 0 tot 3: ze waaien. Het licht komt er dwars doorheen: je ziet de roeden van het raam erachter.
static func vellen(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var f: float = int(p.get("beeld", 0)) * TAU / 4.0
	for x in 270: v.zet(x, M.LIJN + int(5.0 * sin(x * PI / 270.0)), R.KAFT, 5)
	for i in KLEIN.size():
		var q: Array = KLEIN[i]
		var prent := _prent(i)
		for dy in q[3]:
			var t: float = dy / float(q[3])
			var af := sin(f + i * 1.7 + t * 2.4) * t * 3.4
			var smal := (0.5 + 0.5 * sin(f + i * 1.7 + t * 2.0)) * t * 1.6
			for dx in q[2]:
				if dx < smal * 0.5 or dx > q[2] - smal: continue
				var x: int = roundi(q[0] + dx + af)
				var y: int = q[1] + dy
				var toon := 1 + int(sin(f + i * 1.7 + t * 4.4 + dx * 0.10) > 0.55)
				if posmod(x, 27) < 2 or y in [20, 21, 57, 58]: toon += 1               # de roede erachter
				if dx < 1 or dy > q[3] - 2: toon += 1
				var k: int = prent._rij[dy * 30 + dx]
				if k != Vel.LEEG: v.zet(x, y, prent._rijen[k], prent._toon[dy * 30 + dx])
				else: v.zet(x, y, R.PAPIER, toon)
		for k: float in [5.0, q[2] - 5.0]: _knijper(v, q[0] + k, q[1])
	v.omlijn(5)
	return v.plaat(Vector2i(135, 60), func(x: int, y: int) -> float: return minf(1.2, Kamer.licht(x, y)))

## Wat erop gedrukt staat: een vis, een boot met een zon, de pootjes van iemand die er niet mocht lopen, en een slak. Nooit letters, alleen streepjes.
static func _prent(i: int) -> Vel:
	var v := Vel.new(30, 46)
	var o := {"kant": false, "lijn": false}
	match i:
		0:
			v.ov(14, 16, 8.5, 5.4, R.BLAUW, 4, o)
			v.vh([[20, 16], [27, 10.5], [27, 21.5]], R.BLAUW, 4, o)
			v.ov(10, 14.6, 1.4, 1.4, R.PAPIER, 0, o)
			for k in 3: v.st([[13.5 + k * 2.6, 13], [14.6 + k * 2.6, 16], [13.5 + k * 2.6, 19]], 0.9, R.PAPIER, 1, o)
		1:
			v.ov(20.5, 10.5, 4, 4, R.ROOD, 3, o)
			v.vh([[5, 22], [25, 22], [21, 27], [9, 27]], R.ROOD, 4, o)
			v.vh([[14, 20.5], [14, 7], [6, 20.5]], R.ROOD, 3, o)
			v.slinger([[3, 30], [9, 28.6], [15, 30], [21, 28.6], [27, 30]], 1.1, R.ROOD, 4, o)
		2:
			for k in 7:
				var c := Vector2(6 + k * 3.1, 36 - k * 4.6) + Vector2(3.4 if k % 2 else 0.0, 0)
				v.ov(c.x, c.y, 1.7, 1.5, R.INKTZWART, 3, o)
				for t: Array in [[-2, -2], [0, -3], [2, -2]]: v.zet(int(c.x + t[0]), int(c.y + t[1]), R.INKTZWART, 3)
			return v
		3:
			v.ov(13.5, 15, 7.6, 7.4, R.GROEN, 4, o)
			var s := []
			for k in 12: s.append([13.5 + cos(k * 0.8) * (6.0 - k * 0.45), 15 + sin(k * 0.8) * (6.0 - k * 0.45)])
			v.st(s, 1.1, R.PAPIER, 1, o)
			v.slinger([[4, 24], [14, 23.6], [22, 23], [26, 16]], 3.4, R.GROEN, 4, o)
			v.st([[25, 16], [24, 11]], 1.0, R.GROEN, 4, o); v.st([[27, 16], [29, 12]], 1.0, R.GROEN, 4, o)
	for k in 3: v.st([[6, 33 + k * 3.4], [24 - k * 4, 33 + k * 3.4]], 1.0, R.LOOD, 3, o)
	return v

# ------------------------------------------------------------------ de inkttafel

## Een laag tafeltje met een stenen plaat, een rol en twee blikken. beeld 0: de rol ligt links; 1: hij is naar rechts gerold, en de plaat glimt.
static func inkt(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.INKT)
	var rol := int(p.get("beeld", 0)) == 1
	for x: float in [-22.0, 20.0]: v.blok(m.x + x - 2.5, m.y - 30, m.x + x + 2.5, m.y, R.NOOT, 4)
	v.blok(m.x - 24, m.y - 14, m.x + 24, m.y - 10, R.NOOT, 5)
	v.blok(m.x - 17, m.y - 24, m.x - 5, m.y - 14, R.LOOD, 3, {"rond": 1.0}); v.blok(m.x - 17, m.y - 21, m.x - 5, m.y - 17, R.GROEN, 3, {"lijn": false})
	v.vh([[m.x - 25, m.y - 42], [m.x + 25, m.y - 42], [m.x + 29, m.y - 33], [m.x - 29, m.y - 33]], R.NOOT, 2)
	v.blok(m.x - 29, m.y - 33, m.x + 29, m.y - 28, R.NOOT, 3)
	v.vh([[m.x - 19, m.y - 41], [m.x + 12, m.y - 41], [m.x + 14, m.y - 35], [m.x - 21, m.y - 35]], R.MUUR, 2)
	v.vh([[m.x - 16, m.y - 40], [m.x + (9 if rol else -3), m.y - 40], [m.x + (11 if rol else -3), m.y - 36], [m.x - 18, m.y - 36]], R.INKTZWART, func(x: int, y: int) -> int: return 3 if (x + y * 3) % 13 > 3 else 1 if rol else 2, {"kant": false, "lijn": false})
	var x := m.x + (0 if rol else -9)
	v.slinger([[x + 13, m.y - 44], [x + 16, m.y - 43], [x + 16, m.y - 36], [x + 9, m.y - 35], [x + 3, m.y - 34]], 1.8, R.LOOD, 1)
	v.blok(x - 14, m.y - 49, x + 13, m.y - 39, R.INKTZWART, func(px: int, y: int) -> int: return (0 if y == int(m.y) - 47 else 1 if y == int(m.y) - 46 else 3) + int(px < x - 9), {"rond": 2.0})
	v.ov(x + 12.5, m.y - 44, 2.2, 5.0, R.INKTZWART, 1)
	v.ov(x + 12.5, m.y - 44, 0.9, 1.6, R.LOOD, 0, {"kant": false, "lijn": false})
	v.st([[x + 3, m.y - 34], [x + 1, m.y - 19]], 4.8, R.ROOD, 2)
	v.st([[x + 3, m.y - 34], [x + 2.6, m.y - 31]], 4.8, R.GOUD, 3, {"lijn": false})
	for q: Array in [[21.0, R.ROOD, 12.0]]:                                  # een blik rode inkt, met een mes erin
		v.st([[m.x + q[0] + 1, m.y - 44], [m.x + q[0] + 5, m.y - 57]], 2.2, R.LOOD, 1)
		v.blok(m.x + q[0] - 6, m.y - 35 - q[2], m.x + q[0] + 6, m.y - 35, R.LOOD, 2, {"rond": 1.0})
		v.ov(m.x + q[0], m.y - 35 - q[2], 6, 2, R.LOOD, 1)
		v.ov(m.x + q[0], m.y - 34.7 - q[2], 4.8, 1.3, q[1], 3, {"kant": false, "lijn": false})
		v.blok(m.x + q[0] - 4, m.y - 34 - q[2], m.x + q[0] - 1.6, m.y - 29 - q[2], q[1], 3, {"lijn": false, "rond": 1.0})
	v.omlijn()
	return v.plaat(M.INKT, Kamer.licht)

# ------------------------------------------------------------------ in de kast

## Het vijfde laatje. open: tussen het lood ligt een blokje van goud.
static func vakje(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var x := M.LADE.x - 9
	var y := M.LADEN + 3
	if not p.get("open", false):
		Kamer.lade(v, x, y, 4)
		v.omlijn()
		return v.plaat(M.LADE, Kamer.licht)
	v.blok(x - 1, y - 1, x + 20, y + 13, R.NOOT, 8, {"kant": false})
	for q: Array in [[1, 4], [4, 2], [13, 3], [16, 5]]: v.blok(x + q[0], y + q[1], x + q[0] + 2.6, y + 13, R.LOOD, 2, {"kant": true})
	v.blok(x + 7, y - 2, x + 12, y + 13, R.GOUD, func(px: int, py: int) -> int: return 1 + int(px < x + 9) + int(py < y) * -1)
	v.blok(x - 3, y + 9, x + 22, y + 26, Kamer.EIKEN, 2)
	v.blok(x + 4, y + 13, x + 15, y + 18, R.PAPIER, 1)
	v.ov(x + 9.5, y + 22, 2.0, 1.8, R.GOUD, 2)
	for q: Array in [[-3, -6], [9, -9], [21, -6]]:                            # het blinkt
		v.zet(x + q[0], y + q[1], R.GOUD, -1)
		for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]: v.zet(x + q[0] + d.x, y + q[1] + d.y, R.GOUD, 1)
	v.omlijn()
	return v.plaat(M.LADE, Kamer.licht)

## De muis slaapt in het grootste vakje, op een bedje van snippers, met inkt aan zijn pootjes. beeld 0 en 1: hij ademt; "wakker": hij kijkt op.
static func muis(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var x0: float = M.HOEK.x + M.NEST[0] * M.CEL
	var y1: float = M.HOEK.y + (M.NEST[1] + M.NEST[3]) * M.CEL - 1
	var a: float = int(p.get("beeld", 0)) * 1.0
	var wakker: bool = p.get("wakker", false)
	v._vorm(Rect2(x0, y1 - 7, 29, 7), func(q: Vector2) -> bool: return q.x > x0 and q.x < x0 + 29 and q.y < y1 and q.y > y1 - 4.5 - 2.5 * absf(sin(q.x * 0.9)), R.PAPIER, func(px: int, py: int) -> int: return 2 + int((px * 3 + py * 5) % 7 < 3) * 2, {"kant": false})      # een bedje van snippers
	v.ov(x0 + 15.5, y1 - 7.5 - a * 0.5, 10.0, 7.2 + a * 0.6, R.LOOD, 2, {"bol": true})
	v._vorm(Rect2(x0 + 13, y1 - 16, 15, 16), func(q: Vector2) -> bool:      # een dekentje
		return ((q - Vector2(x0 + 15.5, y1 - 7.5 - a * 0.5)) / Vector2(10.6, 7.8 + a * 0.6)).length() < 1.0 and q.x > x0 + 14.5 + (q.y - y1) * 0.25, R.ROOD, func(px: int, py: int) -> int: return 2 if posmod(px + py / 3, 5) < 2 else 3, {})
	v.slinger([[x0 + 24, y1 - 3], [x0 + 27, y1 + 1], [x0 + 24, y1 + 5], [x0 + 26, y1 + 9]], 1.6, R.ROZE, 2)
	var k := Vector2(x0 + 8.5, y1 - (10.5 if wakker else 6.0))
	for q: float in [3.6, -2.0]:
		v.ov(k.x + q, k.y - 4.8, 3.2, 3.3, R.LOOD, 2)
		v.ov(k.x + q, k.y - 4.6, 1.8, 1.9, R.ROZE, 2, {"kant": false, "lijn": false})
	v.ov(k.x, k.y, 6.0, 4.8, R.LOOD, 1, {"bol": true})
	v.ov(k.x - 5.4, k.y + 1.4, 1.5, 1.3, R.ROZE, 3, {"kant": false, "lijn": false})
	if wakker:
		for q: float in [-3.0, 1.6]:
			v.ov(k.x + q, k.y - 0.6, 1.5, 1.8, R.NOOT, 9, {"kant": false, "lijn": false})
			v.zet(int(k.x + q), int(k.y - 1.6), R.PAPIER, 0)
	else: for q: float in [-3.0, 1.6]: v.st([[k.x + q - 1.2, k.y], [k.x + q, k.y + 0.9], [k.x + q + 1.2, k.y]], 1.0, R.NOOT, 7, {"kant": false, "lijn": false})
	v.ov(k.x - 1, y1 - 1.6, 2.0, 1.3, R.INKTZWART, 3, {"lijn": false})
	v.omlijn(7)
	return v.plaat(Vector2i(int(x0) + 15, int(y1)), Kamer.licht)

## Stofjes in de banen licht. beeld 0 tot 7.
static func stof(p := {}) -> Art.Plaat:
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	var k: int = p.get("beeld", 0)
	for i in 30:
		var t := fposmod(Ruis.punt(i, 2, 9) + k / 8.0 * (0.10 if i % 2 else 0.16), 1.0)
		var x := 90.0 + Ruis.punt(i, 1, 9) * 170.0 - t * 40.0 + sin((k + i * 3) * TAU / 8.0) * 1.8
		if Ruis.punt(i, k / 2, 4) < 0.35: continue
		img.set_pixel(clampi(int(x), 0, 269), int(96.0 + t * 220.0), Color("#FFFBE2", 0.8 if i % 3 else 0.5))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - 135, r.position.y - 300)
