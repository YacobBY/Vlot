# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles op de Sluiskade wat los is: de borden en hun paal, de lantaarn, het kraantje, de badkuip, de eenden, de emmers, de fles en wat er glinstert.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const M := preload("maten.gd")
const Sluis := preload("sluis.gd")
const Straatlos := preload("res://plekken/rechtstraat/los.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")

static func _vlak(l: float) -> Callable: return func(_x: int, _y: int) -> float: return l
static func midden(q: Array) -> Vector2i: return Vector2i((q[0] + q[2]) / 2, (q[1] + q[3]) / 2)

# ------------------------------------------------------------------ de borden

const VAKKEN := {1: M.BORD1, 2: M.BORD2, 3: M.BORD3, 4: M.BORD4, 5: M.BORD5, 6: M.BORD6}
const BORDEN := {2: ["recht", "ROOD"], 3: ["schild", "BLAUW"], 4: ["boog", "GOUD"], 5: ["recht", "PETROL"], 6: ["recht", "ROOD"]}

## Een leeg bord, net als in de Rechtstraat. Nummer 1 is het oudste van de stad: verweerd hout, met een spijker in elke hoek, en een hoek eraf.
static func bord(p := {}) -> Art.Plaat:
	var nr: int = p.get("nr", 1)
	var q: Array = VAKKEN[nr]
	var v := Vel.new(270, 360)
	if nr == 1:
		v._vorm(Rect2(q[0] - 5, q[1] - 5, q[2] - q[0] + 10, q[3] - q[1] + 10), func(w: Vector2) -> bool:
			var r := 2.0 * (Ruis.vlek(w.x * 1.0, w.y * 1.0, 6.0, 4) - 0.5)
			if w.x + (q[1] - w.y) > q[2] - 3.0: return false                             # de hoek die eraf is
			return w.x > q[0] - 3 + r and w.x < q[2] + 3 + r and w.y > q[1] - 3 + r and w.y < q[3] + 3 + r, R.KAFT, func(x: int, y: int) -> int: return 2 + int(Ruis.punt(floori((x + y * 7) / 15.0), y, 8) < 0.16) + int(x < q[0] or x >= q[2] or y < q[1] or y >= q[3]), {})
		for s: Array in [[q[0], q[1]], [q[0], q[3] - 1], [q[2] - 1, q[3] - 1]]: v.zet(s[0], s[1], R.IJZER, 5); v.zet(s[0], s[1] + 1, R.BAKSTEEN, 5)
		v.omlijn(7)
		return v.plaat(midden(q), _vlak(0.3))
	var soort: String = BORDEN[nr][0]
	if nr == 6:                                                                     # aan de haak van het kraantje, aan een touw
		v.st([[M.HAAK.x, q[1] - 11], [q[0] + 5, q[1] - 2]], 1.0, R.KAFT, 3, {"lijn": false, "kant": false})
		v.st([[M.HAAK.x, q[1] - 11], [q[2] - 5, q[1] - 2]], 1.0, R.KAFT, 3, {"lijn": false, "kant": false})
	var ruim := Rect2(q[0] - 4, q[1] - 10, q[2] - q[0] + 8, q[3] - q[1] + 20)
	v._vorm(ruim, func(w: Vector2) -> bool: return Straatlos.in_bord(soort, q, w, 3.0), Straatlos.rijnaam(BORDEN[nr][1]), 3, {})
	v._vorm(ruim, func(w: Vector2) -> bool: return Straatlos.in_bord(soort, q, w, 0.0), R.PAPIER, 0, {"kant": false})
	v.omlijn(6)
	return v.plaat(midden(q), _vlak(0.5))

static func paal(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := M.PAAL
	v.blok(m.x - 2.5, 138, m.x + 2.5, m.y, R.NOOT, func(x: int, y: int) -> int: return (4 if x < m.x - 1 else 3) + int(Ruis.punt(x, floori(y / 7.0), 3) < 0.2))
	v.vh([[m.x - 3, 138], [m.x + 3, 138], [m.x, 133]], R.NOOT, 2)
	Straatlos._klein(v, m.x + 3, 222, 21, 12, R.GOUD)
	Straatlos._klein(v, m.x - 4, 236, 17, 11, R.PETROL)
	Straatlos._klein(v, m.x + 2, 249, 15, 9, R.ROOD)
	v.omlijn(6)
	return v.plaat(m, _vlak(0.8))

# ------------------------------------------------------------------ licht

static func lantaarn(p := {}) -> Art.Plaat:
	var aan: bool = p.get("aan", false)
	var v := Vel.new(270, 360)
	var m := Vector2(M.LANTAARN)
	var l := Vector2(M.LAMP)
	v.blok(m.x - 1.6, l.y + 8, m.x + 1.6, m.y, R.IJZER, func(x: int, _y: int) -> int: return 4 if x < m.x - 0.6 else 2)
	v.blok(m.x - 3, l.y + 20, m.x + 3, l.y + 23, R.IJZER, 3)
	v.vh([[m.x - 5, m.y], [m.x - 3, m.y - 12], [m.x + 3, m.y - 12], [m.x + 5, m.y]], R.IJZER, 3)
	v.vh([[l.x - 8, l.y - 7], [l.x - 2, l.y - 14], [l.x + 2, l.y - 14], [l.x + 8, l.y - 7]], R.IJZER, 3)
	v.ov(l.x, l.y - 15, 1.8, 1.8, R.GOUD, 2)
	v.vh([[l.x - 7, l.y - 7], [l.x + 7, l.y - 7], [l.x + 4.4, l.y + 8], [l.x - 4.4, l.y + 8]], R.IJZER, 4)
	v.vh([[l.x - 5, l.y - 6], [l.x + 5, l.y - 6], [l.x + 3, l.y + 6], [l.x - 3, l.y + 6]], R.BLAUW, 2, {"kant": false, "lijn": false})
	if aan: for y in range(int(l.y) - 6, int(l.y) + 6): for x in range(int(l.x) - 5, int(l.x) + 5):
		if absf(x + 0.5 - l.x) < 5.0 - (y - l.y + 6) * 0.17: v.kleur(x, y, Palet.LICHT if Vector2(x + 0.5 - l.x, (y - l.y) * 0.8).length() < 3.2 else Palet.LICHT_D)
	v.blok(l.x - 0.5, l.y - 6, l.x + 0.5, l.y + 6, R.IJZER, 4, {"kant": false, "lijn": false}) if not aan else null
	v.omlijn(6)
	return v.plaat(M.LANTAARN, _vlak(0.7))

# ------------------------------------------------------------------ het kraantje en de ligplaats

## Een houten hijskraantje. slinger 0 tot 3: de slinger van de lier draait rond, en de haak blijft waar hij is; "hijst": de haak gaat een stukje omhoog (verschuif dan bord6 mee).
static func kraan(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.KRAAN)
	var h := Vector2(M.HAAK)
	var op: float = 6.0 if p.get("hijst", false) else 0.0
	v.vh([[m.x - 13, m.y], [m.x - 10, m.y - 8], [m.x + 10, m.y - 8], [m.x + 13, m.y]], R.NOOT, 4)
	v.blok(m.x - 5, h.y + 14, m.x + 5, m.y - 7, R.NOOT, func(x: int, y: int) -> int: return 3 + int(x < m.x - 2) + int(Ruis.punt(x, floori(y / 9.0), 4) < 0.2))
	v.st([[m.x, 236], [h.x + 20, h.y + 14]], 4.0, R.NOOT, 4)                            # de schoor
	v.st([[m.x + 6, h.y + 22], [h.x - 2, h.y]], 6.0, R.NOOT, 3)                         # de arm
	for y: int in [int(h.y) + 24, 234, 280]: v.blok(m.x - 6, y, m.x + 6, y + 4, R.IJZER, 3)
	v.ov(m.x, h.y + 13, 5.0, 3.0, R.IJZER, 3)
	v.ov(m.x - 1, 262, 7.0, 7.0, R.IJZER, 3, {"bol": true})                        # de lier, met een slinger
	v.ov(m.x - 1, 262, 3.0, 3.0, R.KAFT, 3)
	var s := Vector2(-10, -7).rotated(-TAU * int(p.get("slinger", 0)) / 4.0)
	v.st([[m.x - 1, 262], [m.x - 1 + s.x, 262 + s.y]], 2.0, R.IJZER, 2)
	v.ov(m.x - 1 + s.x, 262 + s.y, 2.0, 2.0, R.ROOD, 3)
	v.ov(h.x, h.y, 4.6, 4.6, R.IJZER, 3, {"bol": true})                              # het wiel, en het touw met de haak
	v.ov(h.x, h.y, 1.4, 1.4, R.GOUD, 2, {"kant": false, "lijn": false})
	for y in range(int(h.y) + 4, int(M.BORD6[1] - 14 - op)): v.zet(int(h.x), y, R.KAFT, 3)
	v.slinger([[h.x, M.BORD6[1] - 16 - op], [h.x + 1, M.BORD6[1] - 12 - op], [h.x - 1, M.BORD6[1] - 9 - op], [h.x - 4, M.BORD6[1] - 11 - op]], 2.0, R.IJZER, 2)
	v.omlijn(6)
	return v.plaat(M.KRAAN, _vlak(0.8))

## De badkuip: wit email, gouden pootjes, een kraan, en een touw naar de bolder. beeld 0 en 1: hij dobbert; "bubbel": er komt een badeendje boven de rand uit.
static func badkuip(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new(270, 360)
	var m := Vector2(M.BADKUIP) + Vector2(0, k)
	if p.get("eend", false):
		v.ov(m.x + 3, m.y - 26, 5.4, 4.4, R.GOUD, 2, {"bol": true})
		v.ov(m.x - 1, m.y - 31, 3.6, 3.4, R.GOUD, 2, {"bol": true})
		v.blok(m.x - 7, m.y - 31, m.x - 4, m.y - 29, R.KOPER, 3, {"lijn": false})
		v.zet(int(m.x) - 2, int(m.y) - 32, R.NOOT, 9)
		if p.get("emmer", false):                                                   # met een emmertje op zijn kop, zoals het bord zegt
			v.vh([[m.x - 4.6, m.y - 42], [m.x + 2.6, m.y - 42], [m.x + 4, m.y - 34], [m.x - 6, m.y - 34]], R.ROOD, 3)
			v.blok(m.x - 7, m.y - 35, m.x + 5, m.y - 33, R.ROOD, 2)
	for q: Array in [[-14, 4.2], [-7, 3.4], [-19, 3.0], [12, 3.6]]: v.ov(m.x + q[0], m.y - 23, q[1], q[1], R.PAPIER, 0, {"bol": true})      # schuim
	v.vh([[m.x - 23, m.y - 20], [m.x + 24, m.y - 20], [m.x + 21, m.y - 7], [m.x + 14, m.y + 1], [m.x - 14, m.y + 1], [m.x - 21, m.y - 7]], R.PAPIER, func(x: int, y: int) -> int: return 1 + int(x < m.x - 13) + int(y > m.y - 6) * 2 + int(y > m.y - 2))
	v.blok(m.x - 26, m.y - 23, m.x + 27, m.y - 19, R.PAPIER, 1, {"rond": 2.0})
	for i in 3: v.ov(m.x - 8 + i * 9, m.y - 11, 2.6, 2.4, [R.ROOD, R.PETROL, R.GOUD][i], 3, {"lijn": false})      # er zijn bloemen op geschilderd
	v.slinger([[m.x + 20, m.y - 22], [m.x + 20, m.y - 31], [m.x + 15, m.y - 32], [m.x + 14, m.y - 28]], 2.4, R.GOUD, 3)
	v.blok(m.x + 17, m.y - 29, m.x + 23, m.y - 27, R.GOUD, 2)
	v.slinger([[m.x + 24, m.y - 18], [m.x + 27, m.y - 8], [M.BOLDERS[1] + 4, M.VOOR - 4]], 1.6, R.KAFT, 3)
	v.omlijn(6)
	# het water staat tot halverwege de pootjes, met een rimpel eromheen
	for y in range(int(M.BADKUIP.y) + 1, 290): for x in range(int(m.x) - 30, int(m.x) + 26): if v.vol(x, y): v.wis(x, y)
	for x in range(int(m.x) - 21 - k, int(m.x) + 22 + k): v.zet(x, M.BADKUIP.y + 1, R.KANAAL, 1 if posmod(x + k * 2, 5) < 3 else 3)
	for x in range(int(m.x) - 26 + k * 2, int(m.x) + 26 - k * 2): if posmod(x + k * 3, 7) < 4: v.zet(x, M.BADKUIP.y + 3, R.KANAAL, 3)
	if p.get("voor", false): for y in range(0, M.BADKUIP.y - 20 + k): for x in range(int(m.x) - 32, int(m.x) + 34): v.wis(x, y)      # alleen de voorkant: wie in bad zit, zit daarachter
	return v.plaat(M.BADKUIP, _vlak(0.5))

## Een moedereend met drie kleintjes, netjes op een rij. beeld 0 en 1: ze dobberen om de beurt; "duikt": alle vier met hun kop onder water.
static func eenden(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new(270, 360)
	var m := Vector2(M.EENDEN)
	for i in 4:
		var groot := i == 0
		var x := m.x - 15 + (0 if groot else 9 + i * 9)
		var y := m.y + (k + i) % 2
		var rij: Array = R.NOOT if groot else R.GOUD
		if p.get("duikt", false):
			v.vh([[x - 4, y], [x + 4, y], [x + 1, y - (8 if groot else 5)]], rij, 3)
			v.zet(int(x) + 2, int(y) - 1, R.KOPER, 2)
		elif groot:
			v.ov(x + 1, y - 4, 8.0, 4.4, rij, 2, {"bol": true})
			v.vh([[x + 6, y - 6], [x + 12, y - 9], [x + 9, y - 3]], rij, 3)
			v.st([[x - 5, y - 6], [x - 6, y - 11]], 3.6, R.GROEN, 4)
			v.ov(x - 7, y - 13, 3.6, 3.2, R.GROEN, 3, {"bol": true})
			v.blok(x - 13, y - 13, x - 9, y - 11, R.GOUD, 3, {"rond": 0.6})
			v.zet(int(x) - 8, int(y) - 14, R.NOOT, 9)
			v.blok(x - 6, y - 9, x - 4, y - 8, R.PAPIER, 1, {"lijn": false, "kant": false})
		else:
			v.ov(x, y - 2.4, 3.6, 2.6, rij, 2, {"bol": true})
			v.ov(x - 2.6, y - 5.4, 2.4, 2.2, rij, 1)
			v.zet(int(x) - 5, int(y) - 5, R.KOPER, 2); v.zet(int(x) - 3, int(y) - 6, R.NOOT, 8)
	v.omlijn(6)
	for y in range(int(m.y) + 1, int(m.y) + 6): for x in range(60, 200): v.wis(x, y)
	for i in 4:
		var x := int(m.x) - 15 + (0 if i == 0 else 9 + i * 9)
		for xx in range(x - (8 if i == 0 else 4), x + (10 if i == 0 else 5)): if posmod(xx + k, 4) < 3: v.zet(xx, int(m.y) + 1, R.KANAAL, 2)
	return v.plaat(M.EENDEN, _vlak(0.5))

## De fles met het briefje, die van heel ver stroomopwaarts komt. beeld 0 en 1: hij dobbert.
static func fles(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new(270, 360)
	var m := Vector2(M.FLES)
	var a := deg_to_rad(62.0 + k * 9.0)
	var op := func(l: float, d: float) -> Array: return [m.x - 6 + sin(a) * l + cos(a) * d, m.y - cos(a) * l + sin(a) * d]
	v.st([op.call(1.0, 0.0), op.call(9.0, 0.0)], 7.0, R.GROEN, 3)
	v.st([op.call(11.0, 0.0), op.call(16.0, 0.0)], 3.2, R.GROEN, 2)
	v.st([op.call(17.0, 0.0), op.call(18.5, 0.0)], 2.6, R.KAFT, 3)
	v.st([op.call(2.5, 0.4), op.call(8.5, 0.4)], 3.0, R.PAPIER, 0, {"lijn": false, "kant": false})
	v.omlijn(6)
	for y in range(int(m.y) + 2, int(m.y) + 10): for x in range(120, 180): v.wis(x, y)
	for x in range(int(m.x) - 12 + k, int(m.x) + 14 - k): if posmod(x + k * 2, 5) < 3: v.zet(x, int(m.y) + 2, R.KANAAL, 1)
	return v.plaat(M.FLES, _vlak(0.5))

# ------------------------------------------------------------------ op de kade

## Een zinken emmer met een hengsel; (x, y) = midden onder. om: hij ligt op zijn kant, met de opening naar links. vol: er staat water in.
static func _emmer(v: Vel, x: float, y: float, rij: Array, om := false, vol := false) -> void:
	if om:
		v.vh([[x - 9, y - 17], [x + 9, y - 14], [x + 9, y - 2], [x - 9, y]], rij, func(_x: int, yy: int) -> int: return 1 + int(yy > y - 8) + int(yy > y - 4) * 2)
		for xx: float in [-2.0, 5.0]: v.st([[x + xx, y - 15.5], [x + xx, y - 1.5]], 1.0, rij, 4, {"kant": false, "lijn": false})
		v.ov(x - 9, y - 8.5, 4.4, 8.8, rij, 1)
		v.ov(x - 9, y - 8.5, 3.0, 7.0, rij, 6, {"kant": false, "lijn": false})
		return
	v.slinger([[x - 10, y - 17], [x - 8, y - 25], [x, y - 28], [x + 8, y - 25], [x + 10, y - 17]], 1.6, R.IJZER, 4)
	v.blok(x - 3, y - 29, x + 3, y - 26, R.HOUT, 3, {"rond": 1.0})
	v.vh([[x - 11, y - 17], [x + 11, y - 17], [x + 8, y - 1], [x + 6, y], [x - 6, y], [x - 8, y - 1]], rij, func(xx: int, yy: int) -> int:
		var u := (xx + 0.5 - x) / 11.0
		return (3 if u < -0.55 else 2 if u < -0.1 else 0 if u > 0.18 and u < 0.42 else 1) + int(posmod(yy - int(y), 7) == 1) * 2)
	v.ov(x, y - 17, 11.0, 3.4, rij, 0)
	v.ov(x, y - 16.8, 9.4, 2.3, R.KANAAL if vol else rij, 3 if vol else 5, {"kant": false, "lijn": false})

## Drie emmers: op de kade draag je er een, zegt een bord. Twee staan er, en een ligt. beeld 1 en 2: de bovenste wiebelt.
static func emmers(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.EMMERS)
	var dx: float = [0.0, -2.0, 2.0][int(p.get("beeld", 0))]
	_emmer(v, m.x + 17, m.y - 6, R.ROOD)
	_emmer(v, m.x - 8 + dx, m.y - 2, R.IJZER, false, true)
	_emmer(v, m.x + 13 - dx * 0.5, m.y + 8, R.IJZER, true)
	v.omlijn(6)
	return v.plaat(M.EMMERS, _vlak(0.5))

# ------------------------------------------------------------------ wat glinstert en rookt

## Kleine lichtjes op het lage en het hoge water, vier beeldjes. Voetpunt: links boven in het beeld.
static func glinster(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, M.VOOR, false, Image.FORMAT_RGBA8)
	for y in range(M.VP.y + 1, M.VOOR - 1):
		if y > M.DEUR[1] - 6 and y < M.WATERLIJN + 3: continue
		for x in range(98, 262):
			var s := floori((x + Ruis.heel(y, 7, 3) % 17) / (3.0 + maxf(0.0, y - 200.0) / 16.0))
			if Ruis.punt(s, y * 4 + (k + s % 3) % 4, 31) < 0.022: img.set_pixel(x, y, Color("#E9F4EA"))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)

## Rook uit de schoorsteen van het huisje, zes beeldjes. Voetpunt: de schoorsteen.
static func rook(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(40, 50, false, Image.FORMAT_RGBA8)
	for i in 4:
		var t := fposmod((k / 6.0 + i) / 4.0, 1.0)
		var m := Vector2(14.0 + 9.0 * t + 2.0 * sin(t * 9.0), 46.0 - 40.0 * t)
		var r := 2.0 + 4.0 * t
		for y in 50: for x in 40: if Vector2(x + 0.5, y + 0.5).distance_to(m) < r: img.set_pixel(x, y, Color(Color("#F4EFEA"), [0.75, 0.6, 0.45, 0.25][clampi(int(t * 4.0), 0, 3)]))
	return Art.Plaat.new(img, -14, -46)
