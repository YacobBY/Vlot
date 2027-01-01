# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles bij de stadspoort wat los is: de poort, het grote bord, het touw van de rij, de zon, de regenwolken, de regen, de plassen, de parasol, de vlag, de bel, de duif en de slak.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const M := preload("maten.gd")
const Plein := preload("plein.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")

static func _vlak(l: float) -> Callable: return func(_x: int, _y: int) -> float: return l

static func midden(q: Array) -> Vector2i: return Vector2i((q[0] + q[2]) / 2, (q[1] + q[3]) / 2)

const PVOET := Vector2i(220, 238)

## De poort. stand: "dicht", "kijkt" (het luikje is open, er kijkt iemand), "briefje" (er komt een briefje naar buiten, met een streepje: weer een regel), "open": je ziet de straat vol borden.
static func poort(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var v := Vel.new(270, 360)
	if stand == "open":
		_straat(v, p.get("avond", false))
		for kant: int in [-1, 1]:                                                    # de deuren staan naar binnen open
			var rand: int = M.POORT[0] if kant < 0 else M.POORT[1] - 1
			for i in 9: for y in range(150 + i, M.VLOER - i / 2):
				var x := rand - kant * i
				if M.in_poort(x + 0.5, y + 0.5): v.zet(x, y, R.NOOT, (5 if kant < 0 else 4) + int(i == 0 or i == 8) * 2 + int(posmod(y, 34) < 3) * 2)
		return v.plaat(PVOET, _vlak(0.3))
	for y in range(148, M.VLOER): for x in range(M.POORT[0], M.POORT[1]):
		if not M.in_poort(x + 0.5, y + 0.5): continue
		var t := 4 + int(Ruis.punt(x, y / 9, 5) < 0.13)
		if posmod(x - M.POORT[0], 8) == 7: t = 6
		elif posmod(x - M.POORT[0], 8) == 0: t = 3
		if x in [219, 220]: t = 8 if x == 219 else 3
		if not M.in_poort(x - 1.0, y + 0.5) or not M.in_poort(x + 0.5, y - 1.5): t += 2
		v.zet(x, y, R.NOOT, t)
	for y0: int in [174, 218]:                                                        # ijzeren banden met nagels
		for y in range(y0, y0 + 5): for x in range(M.POORT[0], M.POORT[1]): if M.in_poort(x + 0.5, y + 0.5) and not x in [219]: v.zet(x, y, R.IJZER, [3, 4, 4, 4, 6][y - y0])
		for x in range(M.POORT[0] + 4, M.POORT[1], 8): v.ov(x + 0.5, y0 + 2.5, 1.5, 1.5, R.GOUD, 2, {"lijn": false})
	for kant: int in [-1, 1]: v.ov(220 + kant * 8, 205, 3.4, 3.4, R.GOUD, 3); v.ov(220 + kant * 8, 205, 1.6, 1.6, R.NOOT, 6, {"kant": false, "lijn": false})
	# het luikje
	v.blok(231, 184, 247, 198, R.IJZER, 4)
	if stand in ["kijkt", "briefje"]:
		v.blok(233, 186, 245, 196, R.PRUIM, 8, {"kant": false, "lijn": false})
		for x: int in [236, 242]:
			v.ov(x, 191, 2.6, 2.6, R.PAPIER, 1, {"kant": false, "lijn": false})
			v.ov(x - 0.6, 191.2, 1.2, 1.5, R.NOOT, 9, {"kant": false, "lijn": false})
		v.vh([[228, 185], [231, 184], [231, 198], [228, 199]], R.NOOT, 3)
		if stand == "briefje":
			v.vh([[234, 194], [246, 193], [248, 209], [236, 211]], R.PAPIER, 1)
			for i in 4: v.st([[237.0 + i * 0.3, 198 + i * 3.0], [245.0 - i % 2 * 3, 197.4 + i * 3.0]], 1.0, R.ROOD if i == 0 else R.PAPIER, 4 if i == 0 else 5, {"kant": false, "lijn": false})
	else:
		v.blok(233, 186, 245, 196, R.NOOT, 3, {"lijn": false})
		v.zet(243, 191, R.GOUD, 1); v.zet(243, 192, R.GOUD, 3)
	return v.plaat(PVOET, _vlak(0.7))

## De Rechtstraat zoals je hem door de poort ziet: kaarsrecht, in de zon, met overal borden.
static func _straat(v: Vel, avond := false) -> void:
	for y in range(148, M.VLOER): for x in range(M.POORT[0], M.POORT[1]):
		if not M.in_poort(x + 0.5, y + 0.5): continue
		v.kleur(x, y, (Plein.NACHT if avond else Plein.HEMEL)[clampi(Vel.trap(2.6 + (y - 148.0) / 12.0, x, y), 0, 8)])
		if y >= 206:                                                                # de straat
			var s := (y - 200.0) / 38.0
			var wx := (x + 0.5 - 221.0) / s
			v.zet(x, y, R.STOEP if absf(wx) > 17.0 else R.KLINKER, 1 + int(absf(wx) > 17.0 and absf(wx) < 18.5) + int(fposmod(38.0 / s * 0.6, 1.0) < 0.2))
	# huizen, van ver naar dichtbij: [links, rechts, dak, voet, kleur]
	for q: Array in [[214, 219, 188, 207, R.LILA], [224, 229, 186, 207, R.BAKSTEEN], [206, 214, 176, 211, R.ZANDSTEEN], [229, 237, 172, 212, R.ROZE], [189, 206, 156, 224, R.WAND], [237, 251, 160, 226, R.ZANDSTEEN]]:
		for y in range(q[2] - 5, q[3]): for x in range(q[0], q[1]):
			if not M.in_poort(x + 0.5, y + 0.5): continue
			var m: float = (q[0] + q[1]) * 0.5
			if y < q[2] and absf(x + 0.5 - m) > (y - q[2] + 6.0) * 1.1: continue
			var raam: bool = posmod(y - q[2], 15) in [4, 5, 6, 7, 8, 9] and posmod(x - q[0], 6) in [2, 3] and y < q[3] - 7
			if raam and avond and Ruis.heel(x / 6, (y - int(q[2])) / 15, 5) % 3 > 0:
				v.kleur(x, y, Palet.LICHT)
				continue
			v.zet(x, y, R.BLAUW if raam else q[4], (4 if raam else 2) + int(x == q[0]) - int(x == q[1] - 1) * int(not raam))
	# borden op palen
	for q: Array in [[209, 190, 9, 7, 0, 221], [232, 186, 9, 8, 1, 222], [216, 196, 5, 4, 2, 212], [226, 195, 5, 5, 3, 212], [199, 176, 11, 9, 1, 231], [243, 178, 11, 8, 2, 233]]:
		for y in range(q[1], q[5]): v.zet(q[0], y, R.IJZER, 3)
		v.blok(q[0] - q[2] * 0.5, q[1] - q[3] * 0.5, q[0] + q[2] * 0.5, q[1] + q[3] * 0.5, [R.ROOD, R.PETROL, R.GOUD, R.BLAUW][q[4]], 3, {"lijn": false, "kant": false})
		v.blok(q[0] - q[2] * 0.5 + 1, q[1] - q[3] * 0.5 + 1, q[0] + q[2] * 0.5 - 1, q[1] + q[3] * 0.5 - 1, R.PAPIER, 0, {"lijn": false, "kant": false})
	for y in range(148, M.VLOER): for x in range(M.POORT[0], M.POORT[1]):             # de dikte van de muur
		if M.in_poort(x + 0.5, y + 0.5) and not M.in_poort(x + 0.5, y - 5.5) and y < 200: v.zet(x, y, R.PRUIM, 6)

## De lantaarn die onder de sluitsteen van de poort hangt. aan: hij brandt.
static func lantaarn(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.LAMP)
	var aan: bool = p.get("aan", false)
	for y in range(int(m.y) - 14, int(m.y) - 8): v.zet(int(m.x), y, R.IJZER, 3 + y % 2)
	v.vh([[m.x - 6, m.y - 5], [m.x + 6, m.y - 5], [m.x + 2, m.y - 10], [m.x - 2, m.y - 10]], R.IJZER, 3)
	v.vh([[m.x - 5, m.y - 5], [m.x + 5, m.y - 5], [m.x + 3.4, m.y + 6], [m.x - 3.4, m.y + 6]], R.IJZER, 4)
	for y in range(int(m.y) - 4, int(m.y) + 5): for x in range(int(m.x) - 3, int(m.x) + 3):
		if aan: v.kleur(x, y, Palet.LICHT if absf(y - m.y) < 3 else Palet.LICHT_D)
		else: v.zet(x, y, R.BLAUW, 2 + int(x < m.x - 1))
	v.blok(m.x - 1.5, m.y + 6, m.x + 1.5, m.y + 8, R.IJZER, 3)
	v.omlijn(6)
	return v.plaat(M.LAMP, _vlak(0.6))

## Het heel grote bord aan de stadsmuur: leeg en licht, in een houten lijst, met een afdakje van leien.
static func bord(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var q: Array = M.BORD
	v.blok(q[0] - 6, q[1] - 5, q[2] + 6, q[3] + 6, R.NOOT, func(x: int, y: int) -> int: return 3 + int(Ruis.punt(floori((x + y * 9) / 13.0), y, 4) < 0.25), {"rond": 1.0})
	v.blok(q[0] - 2, q[1] - 2, q[2] + 2, q[3] + 2, R.GOUD, 4, {"kant": false})
	v.blok(q[0], q[1], q[2], q[3], R.PAPIER, 1, {"kant": false})
	for x in range(q[0], q[2]): v.tint(x, q[1], 1)
	for s: Array in [[q[0] - 4, q[3] + 4], [q[2] + 3, q[3] + 4]]: v.ov(s[0] + 0.5, s[1] + 0.5, 1.6, 1.6, R.GOUD, 1)
	v.vh([[q[0] - 9, q[1] - 5], [q[2] + 9, q[1] - 5], [q[2] + 3, q[1] - 15], [q[0] - 3, q[1] - 15]], R.PETROL, func(x: int, y: int) -> int: return 3 + int(posmod(y - int(q[1]), 4) == 3) + int(posmod(x + (y / 4) * 3, 7) == 0))
	v.blok(q[0] - 3, q[1] - 17, q[2] + 3, q[1] - 14, R.PETROL, 2)
	var mx: float = (q[0] + q[2]) * 0.5                                                 # een lampje op een zwanenhals, voor in de avond
	v.slinger([[mx, q[1] - 15], [mx, q[1] - 24], [mx + 4, q[1] - 28], [mx + 9, q[1] - 24]], 1.8, R.IJZER, 4)
	v.vh([[mx + 3, q[1] - 18], [mx + 15, q[1] - 18], [mx + 12, q[1] - 24], [mx + 6, q[1] - 24]], R.PETROL, 4)
	for x in range(int(mx) + 4, int(mx) + 14): v.zet(x, q[1] - 18, R.GOUD, 1)
	v.omlijn(6)
	return v.plaat(midden(q), _vlak(0.6))

## Het touw van de wachtrij: vijf koperen paaltjes met een rood koord. beeld 1 en 2: het wiebelt. stand "los": het laatste stuk is open.
static func touw(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var diep: float = [7.0, 9.6, 5.0][int(p.get("beeld", 0))]
	var y := float(M.TOUWRIJ)
	for x: int in M.PAALTJES:
		v.ov(x, y - 1, 5.0, 2.2, R.KOPER, 4)
		v.blok(x - 1.5, y - 25, x + 1.5, y - 1, R.KOPER, func(xx: int, _y: int) -> int: return 5 if xx < x else 2, {"kant": false})
		v.ov(x, y - 27, 3.0, 3.0, R.KOPER, 2, {"bol": true})
	for i in M.PAALTJES.size() - 1:
		if p.get("stand", "") == "los" and i == M.PAALTJES.size() - 2:
			v.slinger([[M.PAALTJES[i] + 2, y - 22], [M.PAALTJES[i] + 5, y - 12], [M.PAALTJES[i] + 6, y - 3], [M.PAALTJES[i] + 13, y], [M.PAALTJES[i] + 18, y - 1]], 3.4, R.ROOD, 4)
			continue
		var punten := []
		for k in 11: punten.append([lerpf(M.PAALTJES[i] + 2, M.PAALTJES[i + 1] - 2, k / 10.0), y - 22 + diep * 4.0 * (k / 10.0) * (1.0 - k / 10.0)])
		v.st(punten, 3.6, R.ROOD, func(x: int, yy: int) -> int: return 4 + int(posmod(x + yy, 4) == 0), {})
	v.omlijn(6)
	return v.plaat(Vector2i(90, M.TOUWRIJ), _vlak(0.7))

# ------------------------------------------------------------------ het weer

## De zon, met stralen die langzaam lengen: drie beeldjes.
static func zon(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var k: int = p.get("beeld", 0)
	var m := Vector2(M.ZON)
	for i in 12:
		var d := Vector2.UP.rotated(TAU * (i + 0.5) / 12.0)
		var n := d.orthogonal() * 2.4
		var r: float = [25.0, 27.5, 30.0][(k + i) % 3] - (3.0 if i % 2 else 0.0)
		v.vh([[m.x + d.x * 18 + n.x, m.y + d.y * 18 + n.y], [m.x + d.x * 18 - n.x, m.y + d.y * 18 - n.y], [m.x + d.x * r, m.y + d.y * r]], R.GOUD, 2, {"kant": false})
	v.ov(m.x, m.y, 14.6, 14.6, R.GOUD, 3, {"kant": false})
	v.ov(m.x, m.y, 13.4, 13.4, R.GOUD, 2, {"kant": false, "lijn": false})
	v.ov(m.x + 1.6, m.y - 1.8, 10.0, 10.0, R.GOUD, 1, {"kant": false, "lijn": false})
	return v.plaat(M.ZON, _vlak(0.0))

## De maan, op de plek van de zon: zo ziet `zon` er in de avond uit.
static func maan(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.ZON)
	for y in range(-24, 25): for x in range(-24, 25):
		var d := Vector2(x + 0.5, y + 0.5).length()
		if d < 13.4: v.kleur(int(m.x) + x, int(m.y) + y, Color("#EFE0C4") if Vector2(x + 4.5, y + 3.5).length() < 3.6 or Vector2(x - 4.5, y - 3.5).length() < 2.6 or Vector2(x - 2.5, y + 6.5).length() < 1.8 else Color("#FFF3CF"))
		elif d < 18.0: v.kleur(int(m.x) + x, int(m.y) + y, Color(1.0, 0.95, 0.81, 0.22))
		elif d < 23.0 and (x + y) % 2 == 0: v.kleur(int(m.x) + x, int(m.y) + y, Color(1.0, 0.95, 0.81, 0.14))
	return v.plaat(M.ZON, _vlak(0.0))

## Regenwolken, van links tot achter de toren, en door tot boven het beeld (voor hoge telefoons).
static func regenwolk(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360 + M.BOVEN)
	for y in range(-M.BOVEN, 92): for x in 270:
		var beste := -9.0
		for q: Array in [[-6, 26, 40, 34], [34, 40, 34, 30], [74, 30, 42, 38], [118, 44, 36, 32], [152, 28, 38, 36], [196, 36, 40, 34], [240, 26, 42, 36], [276, 40, 30, 30], [96, 6, 60, 30], [20, 2, 60, 30], [180, 2, 70, 30], [262, 2, 50, 30]]:
			beste = maxf(beste, 1.0 - Vector2((x - q[0]) / float(q[2]), (y - q[1]) / float(q[3])).length())
		if y < 10: beste = maxf(beste, 0.25)
		if beste < 0.0: continue
		var t := 3.0 + 2.2 * clampf(1.0 - beste * 2.2, 0.0, 1.0) * clampf((y - 20.0) / 40.0, 0.0, 1.0) - 1.3 * clampf((34.0 - y) / 34.0, 0.0, 1.0) + (Ruis.wolk(x, y * 1.7, 24.0, 5) - 0.5) * 2.0
		v.zet(x, y + M.BOVEN, R.LILA, clampi(Vel.trap(t, x, y), 2, 6))
	var pl := v.plaat(Vector2i(135, 60 + M.BOVEN), _vlak(0.0))
	for y in pl.img.get_height(): for x in pl.img.get_width():                          # grijzer dan lila
		var c := pl.img.get_pixel(x, y)
		if c.a > 0.5: pl.img.set_pixel(x, y, c.lerp(Color(c.v * 0.82, c.v * 0.88, c.v * 0.96), 0.85))
	return pl

## De regen: schuine strepen over alles heen, en een sluier die het wat donkerder maakt. Het is een plaat, groter dan het beeld: de vier beeldjes zijn steeds dezelfde, een stuk verder gevallen
## (plek.gd, met verschoven()). Daarom herhaalt het patroon zich precies na vier keer VAL.
const VAL := Vector2i(-10, 30)
static func regen(_p := {}) -> Art.Plaat:
	var b := 270 - VAL.x * 3
	var h := 360 + M.BOVEN + VAL.y * 3
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.22, 0.26, 0.42, 0.17))
	for i in 74:
		var x := Ruis.punt(i, 1, 81) * (b - VAL.x * 24)
		var y := int(Ruis.punt(i, 2, 81) * VAL.y * 4)
		for n in range(-1, h / (VAL.y * 4) + 1):
			for j in 7 + i % 4:
				var q := Vector2i(int(x + n * VAL.x * 4 - j * 0.34), y + n * VAL.y * 4 + j)
				if q.x >= 0 and q.y >= 0 and q.x < b and q.y < h: img.set_pixelv(q, Color(0.86, 0.93, 1.0, 0.62 if i % 3 else 0.85))
	return Art.Plaat.new(img, 0, -M.BOVEN - VAL.y * 3)

const PLAS: Array = [Color("#F7F8F4"), Color("#E0E8EA"), Color("#C3D2DC"), Color("#A8BCCC"), Color("#90A6BB"), Color("#7A90A9"), Color("#687B97"), Color("#576783"), Color("#47536D"), Color("#384157")]

## De plassen: de grijze lucht spiegelt erin, met een licht randje aan de voorkant. beeld 0 tot 3: er vallen druppels in, met kringetjes.
static func plassen(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new(270, 360)
	for q: Array in M.PLASSEN:
		for y in range(int(q[1] - q[3]) - 1, int(q[1] + q[3]) + 2): for x in range(int(q[0] - q[2]) - 2, int(q[0] + q[2]) + 3):
			var u: float = (x + 0.5 - q[0]) / q[2]
			var w: float = (y + 0.5 - q[1]) / q[3]
			var d := sqrt(u * u + w * w) + (Ruis.vlek(x * 0.8, y * 2.4, 9.0, 6) - 0.5) * 0.55
			if d > 1.0: continue
			var t := 3 + int(Ruis.vlek(x + y * 2.0, y * 4.0, 13.0, 3) > 0.52) - int(Ruis.vlek(x + y * 2.0, y * 4.0, 11.0, 8) > 0.64)
			if d > 0.86: t = 5 if w < 0.0 else 1
			elif posmod(y, 4) == 1 and Ruis.punt(x / 6, y, 4) < 0.3: t = 1
			v.zet(x, y, PLAS, t)
	for i in 46:
		var x := int(6 + Ruis.punt(i, 3, 81) * 258.0)
		var y := int(284 + Ruis.punt(i, 4, 81) * 64.0)
		var stip: Array = [[[0, 0], [0, -1]], [[-2, -2], [2, -2], [-1, 0], [1, 0], [0, -3]], [[-3, 0], [3, 0], [-2, 1], [-1, 1], [0, 1], [1, 1], [2, 1], [-2, -1], [2, -1]], []][(k + i) % 4]
		for s: Array in stip: v.zet(x + s[0], y + s[1], PLAS, 0)
	return v.plaat(Vector2i(0, 0), _vlak(0.4))

## De parasol op zijn voet. beeld 1: hij zwaait een beetje.
static func parasol(p := {}) -> Art.Plaat:
	var v := Vel.new(300, 360)                                                          # breder dan het beeld: dan is hij ook heel als het spel hem verzet
	var m := Vector2(M.PARASOL)
	var k: float = [0.0, 1.0][int(p.get("beeld", 0))]
	v.ov(m.x, m.y - 2, 11.0, 4.0, R.MARMER, 3)
	v.ov(m.x, m.y - 4, 7.0, 2.6, R.MARMER, 2, {"lijn": false})
	v.st([[m.x, m.y - 4], [m.x + k, m.y - 66]], 2.6, R.HOUT, 3)
	var top := Vector2(m.x + k * 2.0, m.y - 72)
	for y in range(int(top.y), int(top.y) + 29): for x in range(int(top.x) - 38, int(top.x) + 39):
		var j := (y + 0.5 - top.y) / 24.0
		var u := (x + 0.5 - top.x) / 36.0
		var rand := sqrt(maxf(0.0, j)) * 1.02
		if absf(u) > rand or j > 1.16: continue
		var hoek := u / maxf(0.02, rand)
		var baan := asin(clampf(hoek, -0.999, 0.999)) / PI * 8.0 + 4.0
		var f := fposmod(baan, 1.0) - 0.5
		if j > 0.98 and f * f * 4.0 + pow((j - 0.98) / 0.19, 2.0) > 1.0: continue
		var wit := floori(baan) % 2 == 0
		v.zet(x, y, R.PAPIER if wit else R.ROOD, (1 if wit else 3) + int(hoek < -0.45) + int(j > 0.98) - int(hoek > 0.3 and hoek < 0.62 and not wit))
	v.ov(top.x, top.y, 2.0, 2.0, R.GOUD, 2)
	v.omlijn(6)
	var pl := v.plaat(M.PARASOL, _vlak(0.5))
	var img := Image.create_empty(112, 100, false, Image.FORMAT_RGBA8)                   # zijn schaduw hoort bij hem: gaat hij weg, dan de schaduw ook
	for y in 100: for x in 112:
		var q := Vector2((x + 0.5 - 46.0) / 42.0, (y + 0.5 - 86.0) / 9.5)
		if q.length() < 1.0 or q.length() < 1.06 and (x + y) % 2 == 0: img.set_pixel(x, y, Color(0.34, 0.26, 0.46, 0.42))
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(70 + pl.dx, 84 + pl.dy))
	return Art.Plaat.new(img, -70, -84)

# ------------------------------------------------------------------ klein leven

## De vlag op de toren: vier beeldjes. Het wapen van Regelrecht is een leeg bord.
static func vlag(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.VLAG)
	var f: float = int(p.get("beeld", 0)) / 4.0 * TAU
	v.st([[m.x, m.y], [m.x, m.y - 38]], 2.0, R.IJZER, 3)
	v.ov(m.x, m.y - 39, 2.0, 2.0, R.GOUD, 2)
	for x in range(0, 31): for y in range(-4, 26):
		var j := y + 0.5 - 2.0 * sin((x + 0.5) * 0.30 - f) * clampf(x / 14.0, 0.0, 1.0)
		if j < 0.0 or j >= 19.0 or x > 26 and absf(j - 9.5) < (x - 26) * 1.9: continue
		var t := int(cos(x * 0.30 - f) > 0.25)
		var bord_ := maxf(absf(x - 12.5) - 5.0, absf(j - 9.5) - 2.6)                       # onder nul: het lege vlak van het bordje
		if bord_ < 0.0: v.zet(int(m.x) - 1 - x, int(m.y) - 36 + y, R.PAPIER, t)
		elif bord_ < 1.7: v.zet(int(m.x) - 1 - x, int(m.y) - 36 + y, R.ROOD, 3 + t)
		else: v.zet(int(m.x) - 1 - x, int(m.y) - 36 + y, R.GOUD if j < 2.0 or j > 17.0 else R.PETROL, 3 + t)
	v.omlijn(6)
	return v.plaat(M.VLAG, _vlak(0.5))

## De bel in het torenraam. beeld 0: stil; 1 en 2: hij luidt.
static func bel(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var q: Array = M.BEL
	var m := Vector2((q[0] + q[2]) * 0.5, q[1] + 9.0)
	var a: float = [0.0, 0.42, -0.42][int(p.get("beeld", 0))]
	v.blok(q[0] + 1, m.y - 2, q[2] - 1, m.y + 1, R.HOUT, 4, {"lijn": false})
	var d := Vector2.DOWN.rotated(a)
	var n := Vector2.RIGHT.rotated(a)
	var w := func(x: float, y: float) -> Array: return [m.x + n.x * x + d.x * y, m.y + n.y * x + d.y * y]
	v.st([w.call(0, 15), w.call(-sin(a) * 3.0, 21)], 2.6, R.IJZER, 4)
	v.vh([w.call(-3, 1), w.call(3, 1), w.call(5, 6), w.call(5.6, 13), w.call(8.4, 17), w.call(-8.4, 17), w.call(-5.6, 13), w.call(-5, 6)], R.GOUD, func(x: int, _y: int) -> int: return 3 + int(x < m.x - 2) - int(x > m.x + 1 and x < m.x + 4))
	v.st([w.call(-8, 16.4), w.call(8, 16.4)], 1.8, R.GOUD, 4, {"lijn": false})
	return v.plaat(Vector2i(220, 122), _vlak(0.6))

## Een duif op de muur. Naar plekken/rechtstraat/los.gd. doet: "zit", "kijkt", "knikt", "vliegt0", "vliegt1".
static func duif(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.DUIF)
	var doet: String = p.get("doet", "zit")
	if doet.begins_with("vliegt"):
		var om := doet == "vliegt1"
		v.ov(m.x, m.y - 10, 6.0, 3.6, R.LILA, 3, {"bol": true})
		v.ov(m.x + 5.4, m.y - 13, 2.8, 2.6, R.LILA, 4, {"lijn": false})
		for kant: float in [-1.0, 1.0]: v.blad(m.x + kant, m.y - 11, m.x + kant * 11 - 2, m.y - (4 if om else 21), 2.8, 0.0, R.LILA, 3)
		v.zet(int(m.x) + 8, int(m.y) - 13, R.GOUD, 3)
	else:
		var k: Vector2 = Vector2(4.4, -12.5) + {"zit": Vector2.ZERO, "kijkt": Vector2(-8.6, 0), "knikt": Vector2(1.6, 3.0)}[doet]
		for kant: int in [-2, 1]: v.blok(m.x + kant, m.y - 2, m.x + kant + 1, m.y, R.ROOD, 3, {"kant": false})
		v.blad(m.x - 2, m.y - 6, m.x - 12, m.y - 3, 2.2, 0.0, R.LILA, 5)
		v.ov(m.x, m.y - 6, 6.4, 4.8, R.LILA, 3, {"bol": true})
		v.st([[m.x + k.x * 0.6, m.y - 8], [m.x + k.x, m.y + k.y]], 4.0, R.PETROL, 3, {"lijn": false})
		v.ov(m.x + k.x, m.y + k.y - 1, 3.2, 3.0, R.LILA, 4)
		var s := 1 if doet != "kijkt" else -1
		v.zet(int(m.x + k.x) + s * 3, int(m.y + k.y), R.GOUD, 3); v.zet(int(m.x + k.x) + s * 4, int(m.y + k.y), R.GOUD, 4)
		v.zet(int(m.x + k.x) + s, int(m.y + k.y) - 2, R.NOOT, 9)
		for x: int in [0, -2, -4]: v.zet(int(m.x) + x, int(m.y) - 5 - int(x == 0), R.LILA, 6)
	v.omlijn(6)
	return v.plaat(M.DUIF, _vlak(0.5))

## De laatste in de rij: een slak met een koffertje op zijn huis. beeld 0 en 1: hij kruipt op zijn plaats; stand "in": hij is even thuis.
static func slak(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.SLAK)
	var k: int = p.get("beeld", 0)
	var in_: bool = p.get("stand", "") == "in"
	if not in_:
		v.vh([[m.x - 15 - k, m.y], [m.x - 8, m.y - 4], [m.x + 8, m.y - 5], [m.x + 15 + k, m.y - 9], [m.x + 20 + k, m.y - 8], [m.x + 20 + k, m.y - 3], [m.x + 14, m.y]], R.KAFT, 2)
		for q: Array in [[15, -18, 0], [19, -17, 1]]:
			v.st([[m.x + q[0] + k, m.y - 8], [m.x + q[0] + 1 + k, m.y + q[1]]], 1.4, R.KAFT, 3, {"kant": false})
			v.ov(m.x + q[0] + 1.4 + k, m.y + q[1], 1.9, 1.9, R.PAPIER, 1)
			v.zet(int(m.x) + q[0] + 2 + k, int(m.y) + q[1], R.NOOT, 9)
	v.ov(m.x - 1, m.y - 10, 10.4, 9.4, R.POT, 3, {"bol": true})
	for i in 46:
		var t := i / 45.0
		var a := t * TAU * 1.9
		var r := 1.0 + t * 7.4
		v.zet(int(m.x - 1 + cos(a) * r), int(m.y - 10 + sin(a) * r * 0.9), R.POT, 6)
	v.blok(m.x - 9, m.y - 29, m.x + 6, m.y - 19, R.NOOT, 3, {"rond": 1.0})
	v.blok(m.x - 7, m.y - 29, m.x - 5, m.y - 19, R.GOUD, 4, {"kant": false, "lijn": false}); v.blok(m.x + 2, m.y - 29, m.x + 4, m.y - 19, R.GOUD, 4, {"kant": false, "lijn": false})
	v.st([[m.x - 4, m.y - 29], [m.x - 4, m.y - 32], [m.x + 1, m.y - 32], [m.x + 1, m.y - 29]], 1.4, R.NOOT, 5, {"kant": false})
	v.omlijn(6)
	return v.plaat(M.SLAK, _vlak(0.5))
