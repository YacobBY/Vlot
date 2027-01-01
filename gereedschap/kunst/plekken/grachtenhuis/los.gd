# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat los is in het grachtenhuis: wie er wonen, de lampen (en het donker), de piano aan de hijsbalk, de bel, de kat, het trapje, de druppels, de rook en de lantaarn.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const M := preload("maten.gd")
const Kamers := preload("kamers.gd")
const Buiten := preload("buiten.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const MOL: Array = [Color("#D9CCD6"), Color("#B8A9BB"), Color("#9787A0"), Color("#7B6B88"), Color("#645573"), Color("#51445F"), Color("#41374E"), Color("#342C40"), Color("#292334"), Color("#201B29")]
const OOG := Color("#332A3C")

static func _binnen(x: int, y: int) -> float: return Kamers.licht(x, y) * 0.6

static func _oog(v: Vel, x: int, y: int, h := 2) -> void:
	for i in h: for j in 2: v.kleur(x + j, y + i, OOG)
	v.kleur(x + 1, y, Color("#FDFAF2"))

# ------------------------------------------------------------------ de bewoners

## De mol graaft in zijn eigen huiskamer. beeld 0: hij tilt zijn schep op, 1: hij duikt en het zand vliegt.
static func mol(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var d := 6 * k
	var v := Vel.new()
	if k == 0:
		v.st([[74, 284], [64, 262]], 2.2, R.HOUT, 2)
		v.vh([[58, 262], [60, 253], [67, 251], [70, 259]], R.IJZER, 2)
		v.ov(64, 252, 5.0, 3.0, Kamers.AARDE, 2, {"bol": true})
	else:
		v.st([[76, 276], [66, 288]], 2.2, R.HOUT, 2)
	v.ov(84, 280 + d, 11, 11, MOL, 4)
	v.ov(86, 267 + d, 10, 9, MOL, 3, {"bol": true})
	v.ov(94, 270 + d, 5.4, 4.0, R.ROZE, 2)
	v.ov(98.6, 269 + d, 2.0, 1.8, R.ROOD, 3)
	_oog(v, 89, 264 + d)
	v.vh([[76, 263 + d], [77, 257 + d], [82, 253 + d], [88, 252 + d], [94, 255 + d], [97, 260 + d], [95, 262 + d], [86, 260 + d]], R.GOUD, 2)
	v.st([[76, 263 + d], [86, 260.5 + d], [97, 261 + d]], 1.8, R.GOUD, 4)
	v.ov(93, 256 + d, 2.6, 2.6, R.PAPIER, 0)
	for q: Array in [[75, 276], [92, 279]]: v.ov(q[0], q[1] + d, 3.6, 2.8, R.ROZE, 3)
	# de berg zand voor het gat
	v.vh([[52, 291], [58, 284], [67, 281], [75, 283], [83, 285], [94, 283], [102, 279], [110, 283], [118, 291]], Kamers.AARDE, func(x: int, y: int) -> int: return 2 + int(Ruis.vlek(x, y * 1.6, 5.0, 3) > 0.55) + int(y > 287), {"kant": true})
	for q: Array in [[63, 286], [106, 285], [90, 288], [72, 288]]: v.ov(q[0], q[1], 1.6, 1.1, R.MUUR, 3, {"lijn": false})
	if k == 1: for q: Array in [[56, 272], [60, 266], [66, 262], [72, 264], [62, 274], [69, 270], [54, 265], [76, 268]]: v.ov(q[0], q[1], 1.5, 1.3, Kamers.AARDE, 2, {"lijn": false})
	v.omlijn(6)
	for y in range(291, 300): for x in range(40, 130): v.wis(x, y)
	return v.plaat(Vector2i(84, 290), _binnen)

## De beer slaapt, wat er ook gebeurt. beeld 1: zijn buik gaat omhoog, en er komt een bel uit zijn neus.
static func beer(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	for x: int in [60, 71]: v.ov(x, 219, 3.0, 3.0, R.NOOT, 3)
	v.ov(66, 225, 8.4, 7.2, R.NOOT, 3, {"bol": true})
	v.ov(71, 228, 4.8, 3.6, R.KAFT, 2)
	v.ov(74, 226, 1.7, 1.4, R.PRUIM, 7, {"kant": false})
	for q: Array in [[63, 224], [64, 225], [65, 225], [66, 224], [70, 223], [71, 224], [72, 223]]: v.kleur(q[0], q[1], OOG)
	v.ov(117, 229, 3.2, 5.0, R.NOOT, 3)
	v.ov(118, 230, 1.6, 2.4, R.ROZE, 3, {"kant": false, "lijn": false})
	var hoog := 10.0 + 4.5 * k
	var lap := [R.ROOD, R.GOUD, R.PETROL, R.PAPIER, R.GROEN, R.LILA]
	for y in range(210, 241):
		for x in range(73, 117):
			var boven := 232.0 - hoog * pow(sin(PI * clampf((x - 71.0) / 48.0, 0.0, 1.0)), 0.62)
			if y < boven: continue
			var c := Vector2i((x - 73) / 7, int((y - boven) / 6.0))
			var t := 2 + int(posmod(x - 73, 7) == 0 or int(y - boven) % 6 == 0) * 2 - int(y < boven + 2)
			v.zet(x, y, lap[posmod(c.x * 2 + c.y * 3, 6)], t + int(y > 236))
	v.blok(72, 231, 78, 240, R.PAPIER, 1, {"rond": 2.0})
	v.omlijn(6)
	if k == 1:
		v.ov(81, 222, 3.8, 3.8, R.BLAUW, 1, {"lijn": false})
		v.ov(82, 220.6, 1.1, 1.1, R.PAPIER, 0, {"kant": false, "lijn": false})
	return v.plaat(Vector2i(84, 242), _binnen)

## Een klein olifantje in bad. beeld 1: douchen doet ze zelf.
static func olifant(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	var g: Array = R.LILA
	v.ov(74, 167, 7.0, 8.6, g, 3)
	v.ov(75, 168, 4.2, 5.8, R.ROZE, 2, {"kant": false, "lijn": false})
	v.ov(101, 167, 6.4, 8.2, g, 3)
	v.ov(101, 168, 3.8, 5.4, R.ROZE, 2, {"kant": false, "lijn": false})
	v.ov(88, 167, 11.0, 9.8, g, 2, {"bol": true})
	if k == 0:
		_oog(v, 83, 164, 3)
		_oog(v, 92, 164, 3)
		v.slinger([[88, 169], [89, 174], [94, 176]], 5.0, g, 3)
	else:
		for q: Array in [[82, 165], [83, 164], [84, 164], [85, 165], [91, 165], [92, 164], [93, 164], [94, 165]]: v.kleur(q[0], q[1], OOG)
		v.slinger([[89, 169], [97, 172], [105, 169], [107, 162], [103, 158]], 4.6, g, 3)
		for i in 13:
			var t := i / 12.0
			v.kleur(int(101 - t * 26.0), int(158.5 - sin(t * PI) * 1.5 + t * t * 9.0), Color("#BFE0F4") if i % 2 else Color("#EAF6FB"))
			if i % 3 == 0: v.kleur(int(99 - t * 22.0), int(161 + t * t * 9.0), Color("#8EC1E6"))
	for x: int in [80, 96]: v.ov(x, 171.6, 2.0, 1.2, R.ROZE, 3, {"kant": false, "lijn": false})
	# het bad, met schuim en een eendje
	v.vh([[62, 178], [114, 178], [110, 190], [104, 192], [72, 192], [66, 190]], R.PAPIER, 1)
	for x: int in [70, 102]: v.blok(x, 191, x + 5, 196, R.GOUD, 3, {"rond": 1.0})
	for i in 10: v.ov(65 + i * 5, 176.6 - (i * 7 % 3), 3.6, 3.0, R.PAPIER, 0 if i % 2 else 1, {"bol": true, "lijn": i % 3 == 0})
	v.blok(60, 177, 116, 180.6, R.PAPIER, 0, {"rond": 1.6})
	v.ov(109, 173, 3.4, 2.4, R.GOUD, 2)
	v.ov(111, 169.6, 2.2, 2.1, R.GOUD, 2)
	v.blok(113, 169, 115, 171, R.KOPER, 3, {"lijn": false})
	v.kleur(111, 169, OOG)
	if k == 1: for q: Array in [[63, 182], [64, 184], [112, 183], [113, 186], [62, 188]]: v.kleur(q[0], q[1], Color("#8EC1E6"))
	v.omlijn(6)
	return v.plaat(Vector2i(88, 195), _binnen)

## De uil leest. beeld 1: hij slaat om, en knijpt een oog dicht.
static func uil(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	v.ov(93, 138, 9.4, 10.0, R.KAFT, 4, {"bol": true})
	for i in 6: v.zet(89 + i % 3 * 4, 136 + i / 3 * 4, R.KAFT, 7)
	for kant: int in [-1, 1]: v.vh([[93 + kant * 3, 121], [93 + kant * 9, 115], [93 + kant * 9, 123]], R.KAFT, 5)
	v.ov(93, 126, 10.0, 7.6, R.KAFT, 3)
	for kant: int in [-1, 1]:
		v.ov(93 + kant * 4.4, 126, 4.6, 4.8, R.PAPIER, 2, {"lijn": false})
		if k == 1 and kant == 1:
			for x in 5: v.kleur(95 + x, 126 + int(x in [1, 2, 3]), OOG)
			continue
		v.ov(93 + kant * 4.4, 126, 3.0, 3.0, R.GOUD, 2, {"kant": false, "lijn": false})
		v.ov(93 + kant * 4.0, 126.5 + 0.4 * (1 - k), 1.7, 1.7, R.PRUIM, 8, {"kant": false, "lijn": false})
		v.kleur(int(93 + kant * 4.4), 125, Color("#FDFAF2"))
	v.vh([[92, 127], [95, 127], [93.5, 131]], R.KOPER, 3, {"lijn": false})
	# het boek
	v.vh([[82, 137], [93, 140], [93, 147], [82, 144]], R.PAPIER, 1)
	v.vh([[104, 137], [93, 140], [93, 147], [104, 144]], R.PAPIER, 2)
	for q: Array in [[84, 139, 90], [84, 141, 89], [96, 141, 102], [96, 143, 101]]: for x in range(q[0], q[2]): v.zet(x, q[1] + (x - 82) / 5 * (1 if x < 93 else 0) - ((x - 93) / 5 if x > 93 else 0), R.PAPIER, 5)
	if k == 1: v.vh([[93, 140], [93, 146], [99, 137], [99, 131]], R.PAPIER, 0)
	# de leuningen
	for x: int in [77, 102]: v.blok(x, 135, x + 7, 148, R.POT, 3, {"rond": 3.0})
	v.omlijn(6)
	return v.plaat(Vector2i(93, 148), _binnen)

## De hamster loopt in het hijsrad: zo gaat de piano omhoog. beeld 0 en 1: het rad draait.
static func hamster(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	var m := M.RAD
	for i in 6:
		var a := TAU * i / 6.0 + k * TAU / 12.0
		v.st([[m.x, m.y], [m.x + cos(a) * 17.0, m.y + sin(a) * 17.0]], 1.8, R.HOUT, 4, {"lijn": false})
	v._vorm(Rect2(m.x - 20, m.y - 20, 40, 40), func(q: Vector2) -> bool:
		var d := q.distance_to(m)
		return d < 19.6 and d > 16.0, R.HOUT, func(x: int, y: int) -> int:
			var a := fposmod((Vector2(x + 0.5, y + 0.5) - m).angle() + k * TAU / 24.0, TAU / 12.0)
			return 5 if a < 0.1 else 2, {})
	v.blok(m.x - 4, m.y - 4, m.x + 4, m.y + 4, R.KAFT, func(x: int, _y: int) -> int: return 2 if x % 2 else 4, {"rond": 2.0})
	# hij rent
	var y := m.y + 9.5 - k
	for q: Array in ([[-7, 5], [6, 5], [-3, 4]] if k == 0 else [[-3, 5], [2, 5], [4, 4]]): v.ov(m.x + q[0], y + q[1], 2.2, 1.5, R.ROZE, 2)
	v.ov(m.x - 1, y, 9.0, 6.2, R.KOPER, 2, {"bol": true})
	v.ov(m.x, y + 2.6, 6.4, 3.0, R.PAPIER, 1, {"kant": false, "lijn": false})
	v.ov(m.x + 5.6, y - 6.4, 1.9, 1.9, R.KOPER, 3)
	v.ov(m.x + 7.6, y - 2.0, 5.4, 4.8, R.KOPER, 2)
	v.ov(m.x + 10.4, y - 0.2, 3.0, 2.4, R.PAPIER, 1, {"lijn": false})
	v.zet(int(m.x) + 13, int(y) - 1, R.ROOD, 3)
	_oog(v, int(m.x) + 8, int(y) - 4)
	v.omlijn(6)
	return v.plaat(Vector2i(m), _binnen)

# ------------------------------------------------------------------ licht en donker

static func _gebied(k: int, y: int) -> Array:
	if k < 4: return [M.X0, M.X1]
	var q: Array = M.dak(y)
	return [maxi(M.X0, ceili(q[0])), mini(M.X1, floori(q[1]))]

static func _stip(img: Image, o: Vector2i, x: int, y: int, k: Color, t := 1.0) -> void:
	var q := Vector2i(x, y) - o
	if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height(): return
	var c := img.get_pixelv(q)
	img.set_pixelv(q, Color(k, t) if c.a == 0.0 or t >= 1.0 else Color(c.lerp(k, t), maxf(c.a, t)))

static func _lamp(img: Image, o: Vector2i, k: int, aan: bool) -> void:
	var q: Vector2i = M.LAMPEN[k]
	var boven: int = M.PLAFOND[k] if k < 4 else q.y - 14
	for y in range(boven, q.y - 4): _stip(img, o, q.x, y, Color("#4A4459"))
	if aan:
		for y in range(q.y - 6, q.y + 15): for x in range(q.x - 15, q.x + 16):
			var d := Vector2(x - q.x, (y - q.y - 1) * 1.1).length()
			if d < 7.0 or d < 14.0 and (x + y) % 2 == 0: _stip(img, o, x, y, Palet.LICHT, 0.42 if d < 7.0 else 0.26)
	for j in 4: for i in range(-j - 1, j + 2): _stip(img, o, q.x + i, q.y - 5 + j, (Color("#3F7F78") if i < 1 else Color("#63A79A")) if aan else (Color("#26405A") if i < 1 else Color("#34566B")))
	for i in range(-1, 2): for j in 3:
		if j < 2 or i == 0: _stip(img, o, q.x + i, q.y - 1 + j, (Palet.LICHT if i >= 0 else Palet.LICHT_D) if aan else Color("#6C6A8E"))

## Het licht in kamer k (0 tot 4). aan: het peertje brandt. Uit: het wordt donker, en dan zie je wat er in het licht niet te zien was.
static func licht(p := {}) -> Art.Plaat:
	var k: int = p["kamer"]
	var o := Vector2i(M.X0, M.PLAFOND[k])
	var img := Image.create_empty(M.X1 - M.X0, int(M.VLOER[k]) - int(M.PLAFOND[k]), false, Image.FORMAT_RGBA8)
	if p.get("aan", false):
		_lamp(img, o, k, true)
		return Art.Plaat.new(img.get_region(img.get_used_rect()), img.get_used_rect().position.x + o.x - M.LAMPEN[k].x, img.get_used_rect().position.y + o.y - M.LAMPEN[k].y)
	for y in range(o.y, M.VLOER[k]):
		var g := _gebied(k, y)
		for x in range(g[0], g[1]): _stip(img, o, x, y, Color("#171C45"), 0.70)
	_lamp(img, o, k, false)
	var gloed := Color("#F4F0A8")
	match k:
		0:                                                               # het lampje op de helm van de mol
			for x in range(95, 146):
				var half := (x - 93) * 0.30 + 1.0
				for y in range(int(257 - half), int(257 + half) + 1): if (x + y) % 2 == 0: _stip(img, o, x, y, Palet.LICHT, 0.34)
			for y in range(-1, 2): for x in range(-1, 2): _stip(img, o, 93 + x, 256 + y, Palet.LICHT)
		1:                                                               # een lampje in het stopcontact
			for y in range(-6, 7): for x in range(-6, 7): if Vector2(x, y).length() < 6.0 and (x + y) % 2 == 0: _stip(img, o, 144 + x, 236 + y, Color("#F6B98E"), 0.5)
			for y in 3: for x in 3: _stip(img, o, 143 + x, 235 + y, Color("#FFDDB8"))
		2:                                                               # het eendje geeft licht
			for q: Array in [[108, 173], [109, 173], [110, 173], [107, 172], [108, 172], [109, 172], [110, 171], [111, 171], [110, 170], [111, 170], [112, 170], [111, 169]]: _stip(img, o, q[0], q[1], Color("#C9F2A6"))
		3:                                                               # sterren op de muur, een maantje, en twee ogen onder de kast
			for i in 15:
				var x := 76 + Ruis.heel(i, 1, 12) % 70
				var y := 111 + Ruis.heel(i, 2, 12) % 24
				_stip(img, o, x, y, gloed)
				if i % 3 == 0: for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: _stip(img, o, x + d.x, y + d.y, gloed, 0.55)
			for y in range(-6, 7): for x in range(-6, 7):
				if Vector2(x, y).length() < 5.6 and Vector2(x + 3, y + 1).length() > 5.0: _stip(img, o, 136 + x, 122 + y, gloed)
			for q: Array in [[87, 125], [96, 125]]: for y in 4: for x in 4: if not (x in [0, 3] and y in [0, 3]): _stip(img, o, q[0] + x, q[1] + y, Color("#FFD873") if not (x in [1, 2] and y in [1, 2]) else OOG)
			for x: int in [124, 130]: for y in 2: for i in 2: _stip(img, o, x + i, 145 + y, Color("#BFF0C8"))
		4:                                                               # wie er nog meer op zolder woont
			for q: Array in [[63, 96], [67, 96], [138, 85], [142, 85], [134, 76], [137, 76]]: for y in 2: for i in 2: _stip(img, o, q[0] + i, q[1] + y, Color("#F4F0A8"))
	return Art.Plaat.new(img, o.x - M.LAMPEN[k].x, o.y - M.LAMPEN[k].y)

# ------------------------------------------------------------------ buiten

const HOOGTE := [286, 214, 134]

## De piano aan de hijsbalk. beeld 0 vlak boven de straat, 1 halverwege, 2 bijna boven. scheef: hij schommelt.
static func piano(p := {}) -> Art.Plaat:
	var y: int = HOOGTE[int(p.get("beeld", 0))]
	var s: float = p.get("scheef", 0.0)
	var v := Vel.new()
	var cx := float(M.KATROL.x)
	var t := func(dx: float, dy: float) -> Array:                       # alles draait om de haak
		var q := Vector2(dx, dy + 46.0).rotated(deg_to_rad(s)) - Vector2(0, 46.0)
		return [cx + q.x, y + q.y]
	var vak := func(x0: float, y0: float, x1: float, y1: float, rij: Array, toon: Variant, o := {}) -> void: v.vh([t.call(x0, y0), t.call(x1, y0), t.call(x1, y1), t.call(x0, y1)], rij, toon, o)
	v.st([[cx, M.KATROL.y], [cx, y - 46]], 1.5, R.KAFT, func(_x: int, yy: int) -> int: return 2 if yy % 3 else 4, {"kant": false})
	for kant: int in [-1, 1]: v.st([t.call(0, -46), t.call(kant * 20, -33)], 1.4, R.KAFT, 2, {"kant": false})
	vak.call(-20, -33, 20, 0, R.NOOT, 4)
	vak.call(-22, -35, 22, -32, R.NOOT, 2)
	vak.call(-17, -29, -6, -19, R.NOOT, 3, {"kant": false})
	vak.call(6, -29, 17, -19, R.NOOT, 3, {"kant": false})
	vak.call(-5, -31, 5, -20, R.PAPIER, 1)                                 # een leeg blad op de standaard
	vak.call(-22, -17, 22, -14, R.NOOT, 2)
	vak.call(-20, -16, 20, -12, R.PAPIER, 0)
	for i in 13: if not (i % 7 in [2, 6]): vak.call(-18.6 + i * 2.9, -16, -17.2 + i * 2.9, -14, R.PRUIM, 8, {"kant": false, "lijn": false})
	vak.call(-22, -12, 22, -10, R.NOOT, 3)
	for x: int in [-20, 17]: vak.call(x, -10, x + 3, 0, R.NOOT, 3)
	vak.call(-14, -8, 14, -2, R.NOOT, 5, {"kant": false})
	for x: int in [-4, 2]: vak.call(x, -2, x + 2, 0, R.GOUD, 2)
	for kant: int in [-1, 1]:                                              # kandelaars
		v.st([t.call(kant * 12, -21), t.call(kant * 12, -25)], 1.4, R.GOUD, 2)
		v.st([t.call(kant * 12, -25), t.call(kant * 12, -28)], 1.6, R.PAPIER, 0)
	for x: int in [-13, 13]: vak.call(x - 1, -35, x + 1, 0, R.KAFT, func(_x: int, yy: int) -> int: return 2 if yy % 3 else 4, {"kant": false})      # de touwen eromheen
	v.omlijn(6)
	return v.plaat(Vector2i(M.KATROL.x, y), func(x: int, yy: int) -> float: return Buiten.licht(x, mini(yy, 290)) + 0.2)

## De bel naast de ingang. beeld 1: hij slaat uit.
static func bel(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	v.slinger([[183, 262], [188, 257], [194, 259], [195, 264]], 2.0, R.IJZER, 3)
	v.slinger([[183, 268], [187, 266], [189, 260]], 1.4, R.IJZER, 3)
	var d := 3.0 * k
	v.vh([[192.4, 264], [197.6, 264], [199.6 + d, 272], [202 + d, 275], [189 + d, 275], [190.6 + d, 272]], R.GOUD, 2)
	v.ov(195.6 + d * 1.5, 276, 1.7, 1.7, R.GOUD, 4)
	v.st([[195.6 + d * 1.5, 277], [194 + d, 287]], 0.9, R.KAFT, 2, {"kant": false})
	if k == 1: for q: Array in [[207, 268], [209, 272], [186, 270], [185, 274]]: v.zet(q[0], q[1], R.GOUD, 1)
	v.omlijn(6)
	return v.plaat(Vector2i(190, 290), Buiten.licht)

## De kat op de vensterbank houdt de piano in de gaten. beeld 1: zijn staart gaat de andere kant op. 2: hij knippert. 3: hij rekt zijn nek.
static func kat(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	var n := 2.5 if k == 3 else 0.0
	v.slinger([[16, 185], [11, 191], [13, 199], [9 if k != 1 else 18, 205]], 3.0, R.ZWART, 3)
	v.ov(20, 179, 7.6, 8.6, R.ZWART, 3, {"bol": true})
	v.ov(24, 178 - n * 0.5, 3.4, 5.0, R.PAPIER, 1, {"kant": false, "lijn": false})
	v.st([[24, 181], [25, 186]], 3.0, R.PAPIER, 1)
	for q: Array in [[20, 163], [27, 162]]: v.vh([[q[0] - 2.4, q[1] + 3 - n], [q[0] + 0.4, q[1] - 3 - n], [q[0] + 2.8, q[1] + 3 - n]], R.ZWART, 3)
	v.ov(24, 168 - n, 7.0, 5.8, R.ZWART, 3, {"bol": true})
	v.ov(27, 170.6 - n, 3.0, 2.3, R.PAPIER, 1, {"kant": false, "lijn": false})
	v.zet(29, int(169 - n), R.ROZE, 3)
	for x: int in [22, 27]:
		if k == 2: for i in 2: v.kleur(x + i, int(167 - n), Color("#8E8594"))
		else:
			for y in 2: for i in 2: v.kleur(x + i, int(165 - n) + y, Color("#F7D674"))
			v.kleur(x + 1, int(165 - n) + int(k == 0), OOG)
	v.omlijn(6)
	return v.plaat(Vector2i(20, 188), func(_x: int, _y: int) -> float: return 0.2)

static func trapje(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	for n in 3:
		var y := 291 + n * 7
		v.blok(132 - n * 3, y + 2, 160 + n * 3, y + 7, R.MUUR, 4, {"kant": false})
		v.blok(131 - n * 3, y - 1, 161 + n * 3, y + 3, R.MUUR, func(x: int, yy: int) -> int: return 1 + int(Ruis.vlek(x, yy * 3.0, 8.0, n) > 0.6))
	v.omlijn(6)
	return v.plaat(Vector2i(146, 311), Buiten.licht)

static func lantaarn(p := {}) -> Art.Plaat:
	var aan: bool = p.get("aan", false)
	var v := Vel.new()
	var m := M.LANTAARN
	v.blok(m.x - 5, m.y - 4, m.x + 5, m.y + 1, R.PETROL, 6)
	v.blok(m.x - 3.4, m.y - 16, m.x + 3.4, m.y - 4, R.PETROL, 6)
	v.blok(m.x - 1.7, m.y - 74, m.x + 1.7, m.y - 14, R.PETROL, 6)
	for y: int in [-17, -48]: v.blok(m.x - 3, m.y + y, m.x + 3, m.y + y + 3, R.PETROL, 4)
	v.st([[m.x - 8, m.y - 66], [m.x + 8, m.y - 66]], 1.6, R.PETROL, 5)
	v.vh([[m.x - 4, m.y - 74], [m.x + 4, m.y - 74], [m.x + 7.4, m.y - 90], [m.x - 7.4, m.y - 90]], R.PETROL, 6)
	v.omlijn(7)
	for y in range(m.y - 88, m.y - 75):
		var half := 2.2 + (m.y - 75 - y) * 0.22
		for x in range(int(m.x - half), int(m.x + half) + 1):
			v.kleur(x, y, (Palet.LICHT if absi(x - m.x) < 2 else Palet.LICHT_D) if aan else (Color("#F3E6CF") if x > m.x else Color("#D9CDC8")))
		v.zet(m.x - int(half) - 1, y, R.PETROL, 6)
	v.vh([[m.x - 9, m.y - 90], [m.x + 9, m.y - 90], [m.x + 4, m.y - 97], [m.x - 4, m.y - 97]], R.PETROL, 5)
	v.ov(m.x, m.y - 99, 2.0, 2.0, R.GOUD, 3)
	return v.plaat(m, func(_x: int, _y: int) -> float: return 0.4)

static func druppel(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	var w := Color("#CDE9F7")
	match k:
		0: v.kleur(80, 203, w)
		1: for q: Array in [[80, 203], [80, 204]]: v.kleur(q[0], q[1], w)
		2: for q: Array in [[80, 205], [80, 206], [81, 206]]: v.kleur(q[0], q[1], w)
		3: for q: Array in [[77, 205], [78, 206], [83, 205], [82, 206], [80, 204]]: v.kleur(q[0], q[1], w)
	return v.plaat(Vector2i(80, 208), _binnen)

static func rook(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(40, 46, false, Image.FORMAT_RGBA8)
	for i in 5:
		var t := (i + k / 4.0) / 5.0
		var r := 1.4 + sin(t * PI) * 3.4
		var m := Vector2(28 - t * t * 18.0 + sin(i * 2.2) * 1.4, 43 - t * 38.0)
		for y in 46: for x in 40:
			var d := Vector2(x - m.x, y - m.y).length()
			if d < r: img.set_pixel(x, y, Color(Color("#FBEFE6") if (x - m.x) * 0.7 - (y - m.y) > -0.4 else Color("#D8CCDB"), 0.9 if t < 0.55 else 0.6))
	var g := img.get_used_rect()
	return Art.Plaat.new(img.get_region(g), g.position.x - 28, g.position.y - 44)
