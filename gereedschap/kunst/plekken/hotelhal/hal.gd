# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De hal zelf, recht van voren: de groene wand met schelpjes, de lambrisering, het hoge raam boven de trap met de haven erachter, de grote trap met zijn rode loper, de omlijsting van de lift, en de vloer van marmer.
## Alles is getekend in rijen en tonen (vel.gd); hoeveel licht er valt zegt licht(). De zon schijnt schuin door het raam, en op de trapstijlen staan twee bollen met licht.
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Weer := preload("res://plekken/gracht/weer.gd")

const UP := 120                       ## zoveel rijen zit er boven rij 0
const VLOER := 204                    ## hier raakt de wand de vloer
const HART := 126                    ## het midden van de trap; rechts is zo plaats voor de balie
const SMAL := 39.0                    ## de halve breedte van de trap, boven ...
const WIJD := 53.0                    ## ... en beneden
const OOG := 104.0                    ## de hoogte waar alle lijnen van de vloer naartoe lopen
const TREDEN := [8, 8, 9, 9, 9, 10, 10, 10, 11, 11, 12]      ## hoe hoog elke tree in beeld is, van boven naar beneden
const BORDES := 128                   ## de bovenste tree
const RAAM := Rect2i(101, 18, 50, 92)
const LIFT := Rect2i(12, 116, 44, 88)
const LAMPEN := [Vector2i(67, 176), Vector2i(185, 176)]      ## de bollen op de trapstijlen

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func _om(x: float, y: float, m: Vector2, r: Vector2) -> float: return _val(Vector2((x - m.x) / r.x, (y - m.y) / r.y).length())

## Hoeveel trappen onder vol licht.
static func licht(x: int, y: int) -> float:
	var l := 0.9
	l += 1.5 * clampf((60.0 - y) / 190.0, 0.0, 1.0)
	l += 0.55 * absf(x - HART) / 135.0
	l -= 0.9 * _om(x, y, Vector2(HART, 70), Vector2(76, 96))
	for q: Vector2i in LAMPEN: l -= 1.25 * _om(x, y, Vector2(q), Vector2(58, 54))
	l -= 0.7 * _om(x, y, Vector2(232, 150), Vector2(58, 52))
	l -= 0.5 * _om(x, y, Vector2(HART, 276), Vector2(140, 66))
	if y > 300: l += 1.1 * clampf((y - 300.0) / 66.0, 0.0, 1.0)
	return l - 1.5 * baan(x + 0.5, y + 0.5)

## De zon door het raam: een baan die schuin naar links vooraan op de trap en de vloer valt, met de schaduw van de roeden erin. 0 tot 1.
static func baan(x: float, y: float) -> float:
	if y < 150.0 or y > 336.0: return 0.0
	var s := y - 150.0
	var m := HART + 4.0 - s * 0.42
	var half := 19.0 + s * 0.11
	var u := (x - m) / half
	if absf(u) > 1.0: return 0.0
	if absf(absf(u) - 0.34) < 1.6 / half or absf(fposmod(s, 52.0) - 26.0) < 1.5: return 0.0
	return clampf((1.0 - absf(u)) * half * 0.5, 0.0, 1.0) * clampf((336.0 - y) / 70.0, 0.0, 1.0) * clampf((y - 150.0) / 14.0, 0.0, 1.0)

static func half(i: float) -> float: return lerpf(SMAL, WIJD, i / 10.0)

static func tree_rij(i: int) -> int:
	var y := BORDES
	for k in i: y += TREDEN[k]
	return y

## De hele hal op een doek van 270 x 480: rij 0 van het beeld ligt op rij UP.
static func teken() -> Vel:
	var v := Vel.new(0, -UP, 270, 360 + UP)
	_wand(v)
	_raam(v)
	_vloer(v)
	_lift(v)
	_trap(v)
	return v

# ------------------------------------------------------------------ de wand

static func _wand(v: Vel) -> void:
	for y in range(-UP, VLOER):
		for x in 270:
			if y < -74:                                                  # het plafond: vakken met een bloem erin
				var vx := posmod(x - 9, 42)
				var vy := posmod(y + 120, 23)
				var t := 4.6
				if vx < 3 or vy < 2: t = 3.4
				elif vx < 5 or vy < 4: t = 6.0
				elif Vector2((vx - 23.0) / 6.0, (vy - 13.0) / 3.6).length() < 1.0: t = 3.8
				v.zet(x, y, R.MARMER, t)
			elif y < -58: v.zet(x, y, R.MARMER, [2.0, 1.4, 2.6, 3.6, 4.8, 2.4, 1.8, 3.2, 2.0, 2.8, 4.6, 5.4, 1.8, 2.6, 4.2, 6.0][y + 74] + (0.9 if y in [-66, -65] and posmod(x, 6) < 3 else 0.0))
			elif y >= 146: _lambris(v, x, y)
			elif y >= 141: v.zet(x, y, R.GOUD if y == 143 else R.HOUT, [2.4, 1.6, 3.2, 3.6, 5.6][y - 141])
			else:
				var t := 3.3
				var rij := floori(y / 15.0)
				var u := posmod(x + 9 * posmod(rij, 2), 18) - 8.5
				var w := posmod(y, 15) - 12.5
				var d := Vector2(u, w * 1.05).length()
				if w < 0.5 and d < 7.4:                                         # een schelpje
					var a := atan2(-w, u) / PI
					t -= 0.55 if int(a * 7.0) % 2 == 0 else 0.15
					if d > 6.4: t -= 0.5
				elif w > 0.5 and absf(u) < 2.0: t -= 0.5
				if y < -50: t += 0.8
				v.zet(x, y, R.WAND, t)
	# twee hoge pilasters naast de trap
	for x0: int in [67, 175]:
		for y in range(-58, VLOER):
			for x in range(x0, x0 + 11):
				var u := x - x0
				var t: float = [4.4, 3.0, 2.2, 3.4, 2.4, 2.6, 2.4, 3.4, 2.2, 1.6, 3.0][u]
				if y < -44: t = [1.6, 2.4, 3.4][posmod(y, 3)] + 0.4
				elif y > 190: t = 2.2 if y < 192 else 3.2
				v.zet(x, y, R.MARMER, t)
		for y in range(-52, -43): for x in range(x0 - 2, x0 + 13): v.zet(x, y, R.GOUD, 2.0 + 0.5 * posmod(y, 3) + (0.8 if x < x0 + 2 else 0.0))

## De lambrisering: panelen van mahonie, met een plint.
static func _lambris(v: Vel, x: int, y: int) -> void:
	var u := posmod(x - 4, 31)
	var w := y - 146
	var t := 3.5
	if y > VLOER - 9: t = [2.2, 3.0, 3.6, 3.8, 3.8, 4.0, 4.4, 5.0, 6.2][y - VLOER + 9]
	elif u > 4 and u < 27 and w > 5 and w < 45:
		var rand: int = mini(mini(u - 5, 26 - u), mini(w - 6, 44 - w))
		t = 5.2 if rand == 0 and (u == 5 or w == 6) else (2.0 if rand == 0 else (3.0 if rand == 1 else (4.6 if rand == 2 else 3.8)))
	if Ruis.punt(x / 2, y / 5, 21) < 0.14: t += 0.35
	v.zet(x, y, R.HOUT, t)

# ------------------------------------------------------------------ het raam

static func _in_raam(x: float, y: float, groei := 0.0) -> bool:
	var r := RAAM.size.x / 2.0 + groei
	var m := Vector2(RAAM.position.x + RAAM.size.x / 2.0, RAAM.position.y + RAAM.size.x / 2.0)
	if y > RAAM.end.y + groei or absf(x - m.x) > r: return false
	return y > m.y or Vector2(x - m.x, y - m.y).length() <= r

static func _raam(v: Vel) -> void:
	var m := Vector2(RAAM.position.x + RAAM.size.x / 2.0, RAAM.position.y + RAAM.size.x / 2.0)
	for y in range(RAAM.position.y - 8, BORDES):
		for x in range(HART - 44, HART + 44):
			var px := x + 0.5
			var py := y + 0.5
			if _in_raam(px, py):
				var af := Vector2(px - m.x, py - m.y)
				var roede := absf(absf(px - m.x) - 9.5) < 1.0 and py > m.y or absf(py - m.y) < 1.2 or py > m.y and absf(fposmod(py - m.y, 21.0)) < 1.0
				if py < m.y:                                                # de waaier boven, van gekleurd glas
					var a := atan2(-af.y, af.x)
					var d := af.length()
					var vak_ := int(a / PI * 7.0)
					if absf(d - 11.0) < 0.8 or d > 11.0 and absf(a / PI * 7.0 - roundf(a / PI * 7.0)) * d * PI / 7.0 < 0.8: roede = true
					elif not roede:
						var k: Color = [Color("#F6D08A"), Color("#9CCBC0"), Color("#E9A38E"), Color("#F9E6B4"), Color("#E9A38E"), Color("#9CCBC0"), Color("#F6D08A")][clampi(vak_, 0, 6)] if d > 11.0 else Color("#FCEFC8")
						v.kleur(x, y, k.lerp(Color("#FFF8E4"), 0.30 if int(px + py) % 5 < 2 else 0.0))
						continue
				if roede: v.zet(x, y, R.MARMER, 1.6 if absf(px - m.x) > 1.0 else 2.2)
				else: v.kleur(x, y, buiten(x, y))
			elif _in_raam(px, py, 6.0):                                       # de lijst
				var binnen := _in_raam(px, py, 1.5)
				var buiten_ := not _in_raam(px, py, 4.5)
				v.zet(x, y, R.MARMER, 4.6 if binnen else (2.0 if not buiten_ else (1.4 if px > m.x else 3.2)))
			elif y > RAAM.end.y + 4: v.zet(x, y, R.HOUT, 3.2 if y < RAAM.end.y + 7 else 4.4)
	for x in range(HART - 31, HART + 31): for y in range(RAAM.end.y + 1, RAAM.end.y + 5): v.zet(x, y, R.MARMER, 1.0 if y == RAAM.end.y + 1 else 2.4)      # de vensterbank
	for y in range(13, 23): for x in range(HART - 5, HART + 5): if absf(x + 0.5 - HART) < 3.4 + (23 - y) * 0.18: v.zet(x, y, R.GOUD, 2.6 - (x - HART) * 0.18)      # de sluitsteen

## De haven: lucht, masten, daken en een streep zee.
static func buiten(x: int, y: int) -> Color:
	if y > 88:
		var zee: Array = [Color("#DCE6D8"), Color("#A9C8C8"), Color("#8AB4BB"), Color("#739FAB")]
		if y == 89: return zee[0]
		return zee[1 + int(Ruis.punt(x / 4, y, 5) * 1.6) + (1 if y > 99 else 0)] if Ruis.punt(x / 3, y, 9) < 0.86 else zee[0]
	for q: Array in [[107, 58, 4], [115, 66, 3], [138, 54, 5], [146, 68, 3]]:                 # masten
		if x == q[0] and y > q[1]: return Color("#7E6C68")
		if absi(x - q[0]) <= q[2] and y in [q[1] + 7, q[1] + 14]: return Color("#8F7D76")
	var nr := floori((x - 104) / 9.0)
	var hoog := 6 + Ruis.heel(nr, 3, 4) % 6
	var u := posmod(x - 104, 9)
	var dak := hoog + mini(u, 8 - u)
	if 89 - y <= dak: 
		if 89 - y > hoog: return [Color("#BE7C6C"), Color("#8793A8"), Color("#A96B60")][Ruis.heel(nr, 5, 4) % 3]
		if u in [3, 5] and (89 - y) % 4 == 3: return Color("#7B8AA4")
		return [Color("#F1E1C4"), Color("#E3C2A6"), Color("#DAD8D0")][Ruis.heel(nr, 6, 4) % 3]
	var wolk := minf(Vector2((x - 114.0) / 12.0, (y - 62.0) / 4.5).length(), Vector2((x - 122.0) / 9.0, (y - 58.0) / 5.0).length())
	if wolk < 1.0 and y < 64: return Color("#FFF6E4") if y < 60 else Color("#E3E5E0")
	return Weer.DAG[clampi(2 + (y - 40) / 9, 2, 7)]

# ------------------------------------------------------------------ de vloer

static func _vloer(v: Vel) -> void:
	for y in range(VLOER, 360):
		var diep := 256.0 / (y + 0.5 - OOG)
		for x in 270:
			var u := (x + 0.5 - HART) * diep / 256.0
			var a := floori(u / 0.19 + 0.5)
			var c := floori(diep / 0.19)
			var fu := fposmod(u / 0.19 + 0.5, 1.0)
			var fc := fposmod(diep / 0.19, 1.0)
			var licht_ := posmod(a + c, 2) == 0
			var rij: Array = R.MARMER if licht_ else R.TEGEL
			var t := 2.5 if licht_ else 3.3
			if minf(fu, 1.0 - fu) * 0.19 / diep * 256.0 < 0.55: t += 0.9
			elif fc < 0.05: t += 0.8
			var ader := absf(Ruis.wolk(x * diep * 0.9 + a * 31.0, y * 1.6 + c * 17.0, 15.0, 6) - 0.5)
			if ader < 0.02: t += 0.7 if licht_ else -0.6
			v.zet(x, y, rij, t)
	# de loper: van de trap naar voren, steeds breder
	for y in range(tree_rij(11) - 2, 360):
		var s := (y + 0.5 - OOG) / (235.0 - OOG)
		var h := 29.0 * s
		for x in range(maxi(0, int(HART - h) - 1), mini(270, int(HART + h) + 2)):
			var u := (x + 0.5 - HART) / s / 29.0 * 35.0
			if absf(u) <= 35.0: _loper(v, x, y, u, 256.0 / (y + 0.5 - OOG) * 150.0)

## De rode loper: twee gouden biezen, en een rand van golfjes. u = van het midden (min 35 tot 35), w = hoe ver de hal in.
static func _loper(v: Vel, x: int, y: int, u: float, w: float, erbij := 0.0) -> void:
	var af := 35.0 - absf(u)
	if af < 1.4: v.zet(x, y, R.LOPER, 5.0 + erbij)
	elif af < 3.0: v.zet(x, y, R.GOUD, 3.0 + erbij)
	elif af > 9.0 and af < 10.2: v.zet(x, y, R.GOUD, 3.4 + erbij)
	elif af < 9.0 and absf(af - 6.0 + sin(w * 0.55) * 1.7) < 0.9: v.zet(x, y, R.GOUD, 3.9 + erbij)
	else: v.zet(x, y, R.LOPER, 3.1 + erbij + (0.35 if posmod(x + y * 2, 5) == 0 else 0.0) + (0.5 if af < 9.0 else 0.0))

# ------------------------------------------------------------------ de trap

static func _trap(v: Vel) -> void:
	# het bordes, en achter de trap een donkere kant
	for y in range(BORDES - 10, BORDES):
		for x in range(HART - int(SMAL), HART + int(SMAL)): v.zet(x, y, R.LOPER if absi(x - HART) < 24 else R.MARMER, 4.4 if absi(x - HART) < 24 else 3.8)
	for kant: int in [-1, 1]:                                             # de zijkant van de trap: hout
		v.veelhoek([[HART + kant * SMAL, BORDES], [HART + kant * WIJD, 235], [HART + kant * (WIJD + 7), 235], [HART + kant * (WIJD + 7), 226], [HART + kant * (SMAL + 5), BORDES - 4]], R.HOUT, 4.4 if kant < 0 else 3.4)
	var y := BORDES
	for i in TREDEN.size():
		var n: int = TREDEN[i]
		var plat := int(n * 0.42)
		var w := half(i)
		var smal := lerpf(21.5, 29.0, i / 10.0)
		for r in n:
			for x in range(floori(HART - w), ceili(HART + w)):
				if absf(x + 0.5 - HART) > w: continue
				var t := 1.7 if r < plat else 3.9
				if r == plat: t = 1.0                                       # de neus van de tree
				elif r == plat + 1: t = 5.2                                 # en zijn schaduw
				elif r == n - 1: t = 4.6
				var u := (x + 0.5 - HART) / smal * 35.0
				if absf(u) < 35.0:
					_loper(v, x, y + r, u, (r + i * 9) * 2.2, t - 2.6)
					if r == n - 1: v.zet(x, y + r, R.GOUD, 2.2 - (x - HART) * 0.008)             # de roede
				else: v.zet(x, y + r, R.MARMER, t)
			if r == n - 1: for k: int in [-1, 1]: for a in 2: v.zet(HART + k * (int(smal) + 1 + a) - (1 if k < 0 else 0), y + r, R.GOUD, 1.6)
		y += n
	for x in range(HART - 55, HART + 55): for a in 5: if absi(x - HART) > 29: v.tint(x, y + a, 1.6 - a * 0.3)
	_leuning(v)

## De leuning aan twee kanten: witte spijlen, een dikke regel van mahonie, en onderaan een trapstijl met een bol.
static func _leuning(v: Vel) -> void:
	for kant: int in [-1, 1]:
		var boven := Vector2(HART + kant * (SMAL + 3), 88)
		var onder := Vector2(HART + kant * (WIJD + 4), 192)
		var op := func(y: float) -> float: return lerpf(boven.x, onder.x, clampf((y - boven.y) / (onder.y - boven.y), 0.0, 1.0))
		for i in TREDEN.size():
			for deel in 2:
				var vy: int = tree_rij(i) + deel * int(TREDEN[i]) / 2
				var x := roundi(HART + kant * (half(i + deel * 0.5) + 1.0))
				var top := -1                                               # waar de regel boven deze spijl zit
				for y in range(80, 200): if absf(op.call(float(y)) - x) < 0.5 or kant * (op.call(float(y)) - x) > 0.0:
					top = y
					break
				if top < 0: continue
				for y in range(top, vy + 2):
					var s := float(y - top) / maxf(1.0, vy - top)
					var dik := 1 if s < 0.25 or s > 0.85 or s > 0.45 and s < 0.55 else 2
					for a in dik: v.zet(x + a * -kant, y, R.MARMER, 1.2 if a == 0 else 2.8)
		v.lijn([[boven.x, boven.y], [onder.x, onder.y]], 5.0, R.HOUT, 3.2, 0.7)
		v.lijn([[boven.x + 1, boven.y - 1], [onder.x + 1, onder.y - 1]], 1.0, R.HOUT, 1.2, 0.0)
		# boven: een stijl met een houten bol
		for y in range(82, BORDES + 4): for a in 6: v.zet(int(boven.x) - 3 + a, y, R.HOUT, [4.6, 3.6, 2.8, 2.4, 2.8, 3.8][a] + (1.0 if y in [90, 91, 120] else 0.0))
		v.bol(boven.x, 79, 4.5, 4.5, R.HOUT, 3.0, 1.7)
		# beneden: de dikke trapstijl, met een bol vol licht
		var mx := HART + kant * 59
		for y in range(188, 241):
			var w := 6 if y > 198 and y < 232 else 8
			for a in range(-w, w):
				var u := (a + 0.5) / w
				var t := 3.4 - u * 1.0
				if y in [188, 189, 198, 232, 233]: t -= 0.9
				elif y in [190, 199, 234]: t += 1.6
				if absi(a) < 3 and y > 203 and y < 228: t = 4.6 if a == -3 or y == 204 else 2.6 + (0.8 if a < 0 else 0.0)
				v.zet(mx + a, y, R.HOUT, t)
		for y in range(183, 188): for a in range(-4, 4): v.zet(mx + a, y, R.GOUD, 3.2 - a * 0.25)
		for y in range(-9, 9):
			for x in range(-9, 9):
				var d := Vector2(x + 0.5, y + 0.5).length()
				if d < 8.3: v.kleur(mx + x, 175 + y, Color("#FFF7DC") if d < 4.6 + (x - y) * 0.16 else (Color("#FFEBB4") if d < 7.0 else Color("#F6CF8A")))

# ------------------------------------------------------------------ de lift

## De omlijsting van de lift: marmer met goud, en erboven de wijzerplaat (de pijl en de deur zijn losse dingen).
static func _lift(v: Vel) -> void:
	var q := LIFT
	for y in range(q.position.y - 26, VLOER):
		for x in range(q.position.x - 8, q.end.x + 8):
			if x >= q.position.x and x < q.end.x and y >= q.position.y: v.zet(x, y, R.HOUT, 8.0)
			elif y < q.position.y - 5 and Vector2((x + 0.5 - q.get_center().x) / 32.0, (y + 0.5 - q.position.y + 5) / 21.0).length() > 0.94: continue
			else:
				var rand := mini(mini(x - q.position.x + 8, q.end.x + 7 - x), 99)
				var t := 2.0 if rand > 1 else (3.4 if x < 34 else 1.2)
				if y >= q.position.y - 2 and x >= q.position.x - 2 and x < q.end.x + 2:
					v.zet(x, y, R.GOUD, 2.6 if x > 34 else 3.8)
					continue
				if y in [q.position.y - 5, q.position.y - 4]: t = 3.6
				v.zet(x, y, R.MARMER, t + (0.7 if Ruis.wolk(x * 1.0, y * 1.4, 9.0, 8) > 0.64 else 0.0))
	var m := Vector2(q.get_center().x, q.position.y - 7)
	for y in range(int(m.y) - 15, int(m.y) + 1):
		for x in range(int(m.x) - 16, int(m.x) + 17):
			var d := Vector2(x + 0.5 - m.x, y + 0.5 - m.y).length()
			if d > 15.0: continue
			if d > 13.4: v.zet(x, y, R.GOUD, 2.6 if x > m.x else 3.6)
			else:
				var a := atan2(m.y - y, x - m.x) / PI * 6.0
				v.zet(x, y, R.PAPIER, 1.6 if absf(a - roundf(a)) > 0.16 or d < 9.5 else 6.0)
