# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat los is bij de luchtballon: de vlam, de vier zandzakken (in een ervan zit een verstekeling), het nest op de ring, de verrekijker, de touwladder, de kaart, de vogel en de grote wolk.
const Doek := preload("res://plekken/nachttrein/doek.gd")
const R := preload("res://plekken/nachttrein/rijen.gd")
const M := preload("maten.gd")
const Mand := preload("mand.gd")
const Buiten := preload("buiten.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")

static func _op(a: float) -> Callable: return func(_x: int, _y: int) -> float: return a

## De vlam. stand 0, 1, 2: hij brandt; "groot": een flinke stoot; "uit": alleen het waakvlammetje.
static func vlam(stand) -> Art.Plaat:
	var d := Doek.new(95, -40, 80, 92)
	var hoog: float = {"groot": 64.0, "uit": 5.0}.get(stand, 30.0 + [0.0, 5.0, 2.0][int(stand) if stand is int else 0])
	var fase: float = float(stand) * 2.1 if stand is int else 0.7
	var voet := M.BRANDER.y - 16.0
	var klein: bool = stand is String and stand == "uit"
	var flink: bool = stand is String and stand == "groot"
	# elke brander heeft drie tongen; de middelste is het hoogst
	for laag in 3:
		for x0: float in [M.BRANDER.x - 8.0, M.BRANDER.x + 8.0]:
			for i in 3:
				var h_: float = (hoog * [0.66, 1.0, 0.74][i] + 4.0 * sin(fase * 1.7 + i * 2.1 + x0)) * [1.0, 0.72, 0.40][laag]
				var half: float = (2.6 if klein else (6.6 if flink else 4.8)) * [1.0, 0.72, 0.42][laag]
				var xx: float = x0 + (i - 1) * (1.5 if klein else 3.6)
				for y in range(int(voet - h_), int(voet) + 1):
					var t := (voet - y) / maxf(1.0, h_)
					var zwaai := sin(t * 3.4 + fase + i * 1.9 + x0) * 2.2 * t * t + (i - 1) * 1.6 * t
					var br := half * sqrt(maxf(0.0, 1.0 - pow(t, 1.5))) * (0.72 + 0.5 * sin(minf(1.0, t * 2.4) * PI * 0.5))
					for x in range(int(xx + zwaai - br), ceili(xx + zwaai + br)):
						if absf(x + 0.5 - xx - zwaai) <= br: d.kleur(x, y, [Palet.VUUR, Palet.LICHT_D, Palet.LICHT][laag] if laag < 2 or t > 0.3 else Color("#FFFBE2"))
	var gl := Image.create_empty(d.b, d.h, false, Image.FORMAT_RGBA8)
	if not (stand is String and stand == "uit"):
		var r := 26.0 if stand is int else 38.0
		for y in d.h: for x in d.b:
			var af := Vector2(x + d.x0 + 0.5 - M.BRANDER.x, (y + d.y0 - M.BRANDER.y + 17.0 + hoog * 0.45) * 0.9).length() / r
			if af < 1.0: gl.set_pixel(x, y, Color(1.0, 0.90, 0.62, 0.30 if af < 0.6 else 0.16))
	return d.plaat(_op(0.0), false, gl)

## Een zandzak aan zijn touw. nr 1 tot en met 4; uit zak 3 hangt een staartje: k 1 = er kijkt iemand, 2 = die knippert, 3 = het staartje zwaait.
static func zandzak(nr: int, k := 0) -> Art.Plaat:
	var m: Vector2i = M.ZAKKEN[nr - 1]
	var d := Doek.new(m.x - 22, m.y - 14, 44, 66)
	var x := float(m.x)
	var y := float(M.rand(m.x))
	var iemand := nr == 3
	d.slinger([[x - 2, y + 9], [x - 3, y + 2], [x, y - 1.5], [x + 3, y + 2], [x + 2, y + 15]], 2.2, R.PAPIER, func(xx: int, yy: int) -> float: return 2.4 + (1.4 if posmod(xx + yy, 3) == 0 else 0.0), {})
	var mid := y + 30.0
	if iemand and k in [1, 2]:                                                  # de oren steken door de hals naar buiten
		for s: float in [-1.0, 1.0]:
			d.ov(x + s * 4.5, y + 12, 3.0, 6.0, R.VACHT, 2.4, {"hoek": s * 16.0})
			d.ov(x + s * 4.5, y + 12.6, 1.4, 4.0, R.ROZE, 2.2, {"hoek": s * 16.0, "kant": 0.0, "lijn": 0.0})
	d.vorm(Rect2(x - 12, y + 13, 24, 32), func(q: Vector2) -> bool:
		if q.y < y + 20: return absf(q.x - x) < 3.2 + absf(q.y - y - 18.5) * 1.1 and q.y > y + 13
		return Vector2((q.x - x) / (11.4 + 1.3 * sin(q.y * 0.35 + nr)), (q.y - mid) / 13.4).length() < 1.0, R.PAPIER, func(xx: int, yy: int) -> float:
			return 2.3 - (xx - x) * 0.085 + (yy - mid) * 0.045 + (0.6 if Ruis.punt(xx / 2, yy / 2, nr) < 0.2 else 0.0) + (0.9 if absf(yy - y - 21.0 - absf(xx - x) * 0.3) < 0.8 else 0.0), {})
	d.blok(x - 4, y + 17, x + 4, y + 20, R.LEER, 3.4, {"rond": 1.0})
	if iemand:
		if k in [0, 3]: d.slinger([[x + 1, mid + 11], [x + 2, mid + 17], [x + (7 if k == 0 else -3), mid + 20], [x + (9 if k == 0 else -6), mid + 16]], 1.9, R.ROZE, 2.0, {})      # een staartje
		else:
			d.ov(x, mid + 1, 7.4, 5.4, R.HOUT, 7.6, {"kant": 0.0})
			for s: float in [-3.4, 3.4]:
				if k == 1:
					d.ov(x + s, mid + 0.6, 2.4, 2.6, R.PAPIER, -1.0, {"kant": 0.0, "lijn": 0.0})
					d.ov(x + s + 0.4, mid + 1.0, 1.1, 1.5, R.HOUT, 9.0, {"kant": 0.0, "lijn": 0.0})
				else: d.vak(int(x + s) - 2, int(mid), int(x + s) + 2, int(mid) + 1, R.PAPIER, 1.0)
	else:
		var lap: Array = [R.WIJN, R.PETROL, R.OKER, R.BLAUW][nr - 1]
		var px: float = x + [-3.0, 3.0, 0.0, -2.0][nr - 1]
		d.blok(px - 4, mid - 1, px + 4, mid + 7, lap, 2.4, {"rond": 1.0, "lijn": 1.0})
		for i in 4: d.zet(int(px) - 5 + i * 3, int(mid) + 8, R.LEER, 4.0)
	return d.plaat(func(xx: int, yy: int) -> float: return 0.5 + 0.4 * clampf((xx - 150.0) / 120.0, 0.0, 1.0) + 0.0 * yy)

## Het nest op de ring. k 0: twee eieren; 1: een ei met een barst; 2: er kijkt iemand uit.
static func nest(k: int) -> Art.Plaat:
	var m := Vector2(M.NEST)
	var d := Doek.new(int(m.x) - 24, int(m.y) - 28, 48, 34)
	for i in 2:
		var ex := m.x - 5.0 + i * 10.0
		if i == 1 and k == 2:
			d.ov(ex, m.y - 13, 4.8, 4.6, R.OKER, 0.8, {"bol": true})
			for s: float in [-1.8, 1.8]: d.ov(ex + s, m.y - 13.6, 0.9, 1.3, R.HOUT, 9.0, {"kant": 0.0, "lijn": 0.0})
			d.vh([[ex - 1.5, m.y - 12], [ex + 1.5, m.y - 12], [ex, m.y - 9.6]], R.WIJN, 2.0, {"lijn": 0.0, "kant": 0.0})
			d.vorm(Rect2(ex - 5, m.y - 22, 10, 6), func(q: Vector2) -> bool: return q.y < m.y - 16.6 + sin(q.x * 2.2) * 0.9 and Vector2((q.x - ex) / 4.8, (q.y - m.y + 16) / 5.6).length() < 1.0, R.PAPIER, 1.2, {})
			d.ov(ex, m.y - 7, 5.0, 4.0, R.PAPIER, 1.6, {})
		else:
			d.ov(ex, m.y - 9, 4.8, 6.0, R.PAPIER if i == 0 else R.PAPIER, 1.0, {"bol": true})
			for q: Array in [[-2, -11], [1, -13], [2, -9]]: d.zet(int(ex) + q[0], int(m.y) + q[1], R.LEER, 2.6)
			if i == 1 and k == 1: d.st([[ex - 4, m.y - 10], [ex - 1.5, m.y - 12], [ex + 0.5, m.y - 9.6], [ex + 4, m.y - 11.4]], 1.1, R.HOUT, 5.0, {"kant": 0.0, "lijn": 0.0})
	d.vorm(Rect2(m.x - 15, m.y - 9, 30, 11), func(q: Vector2) -> bool: return q.y > m.y - 7.0 - absf(q.x - m.x) * 0.10 and Vector2((q.x - m.x) / 14.5, (q.y - m.y + 6.5) / 8.0).length() < 1.0, R.LEER, func(x: int, y: int) -> float: return 2.0 + (1.8 if Ruis.punt(x / 3 + y, y, 7) < 0.38 else 0.0) + (y - m.y + 6) * 0.14, {})
	for i in 9:
		var a := Vector2(m.x - 14 + i * 3.4, m.y - 6.0 + Ruis.heel(i, 1, 3) % 5)
		d.st([[a.x, a.y], [a.x + 5.0 * (1 if i % 2 else -1), a.y - 2.0 - Ruis.heel(i, 2, 3) % 3]], 1.1, R.LEER, 1.6 + (i % 3) * 1.1, {"kant": 0.0, "lijn": 0.0})
	return d.plaat(_op(0.4))

## De verrekijker op de rand. k 0: naar de zee; 1: naar de bergen.
static func verrekijker(k: int) -> Art.Plaat:
	var m := Vector2(M.KIJKER.x, M.rand(M.KIJKER.x))
	var d := Doek.new(int(m.x) - 48, int(m.y) - 50, 96, 64)
	d.blok(m.x - 5, m.y - 2, m.x + 5, m.y + 9, R.GOUD, 2.6, {"rond": 2.0})
	d.ov(m.x, m.y + 5, 2.0, 2.0, R.GOUD, 1.2, {})
	d.blok(m.x - 1.6, m.y - 12, m.x + 1.6, m.y, R.GOUD, 2.4, {})
	var hoek := deg_to_rad(-17.0) if k == 0 else deg_to_rad(194.0)
	var as_ := Vector2.RIGHT.rotated(hoek)
	var mid := Vector2(m.x, m.y - 15)
	for q: Array in [[-25, -10, 2.8, R.HOUT, 4.0], [-11, 6, 3.9, R.LEER, 3.0], [5, 27, 5.2, R.HOUT, 3.6]]:          # drie buizen die in elkaar schuiven
		var a := mid + as_ * float(q[0])
		var b := mid + as_ * float(q[1])
		var dw := as_.orthogonal() * float(q[2])
		if dw.y > 0.0: dw = -dw
		d.vh([[a.x + dw.x, a.y + dw.y], [b.x + dw.x, b.y + dw.y], [b.x - dw.x, b.y - dw.y], [a.x - dw.x, a.y - dw.y]], q[3], func(x: int, y: int) -> float:
			var af := (Vector2(x + 0.5, y + 0.5) - mid).dot(dw.normalized()) / float(q[2])
			return float(q[4]) - af * 1.6, {})
	for q: Array in [[-25, 3.6], [-10, 4.8], [6, 6.0], [27, 6.8]]:
		var p := mid + as_ * float(q[0])
		var dw := as_.orthogonal() * float(q[1])
		d.st([[p.x + dw.x, p.y + dw.y], [p.x - dw.x, p.y - dw.y]], 3.0, R.GOUD, 1.8, {})
	return d.plaat(_op(0.3))

## De touwladder. stand "op": opgerold, met een riem om de rand; "uit": hij hangt buiten boord, en je ziet alleen de haken en de eerste tree.
static func touwladder(stand: String, k := 0) -> Art.Plaat:
	var m := Vector2(M.LADDER.x, M.rand(M.LADDER.x))
	var d := Doek.new(int(m.x) - 28, int(m.y) - 34, 56, 70)
	if stand == "op":
		for i in 4:                                                       # vier treden op een stapel, met het touw in lussen ertussen
			var y := m.y - 3.0 - i * 5.2
			var schuin := (i % 2) * 2.0 - 1.0
			for s: float in [-1.0, 1.0]: d.slinger([[m.x + s * 12, y], [m.x + s * 18, y - 1], [m.x + s * 18, y - 5], [m.x + s * 12, y - 5]], 2.0, R.PAPIER, func(xx: int, yy: int) -> float: return 2.6 + (1.3 if posmod(xx + yy, 3) == 0 else 0.0), {})
			d.blok(m.x - 15 + schuin, y - 4.4, m.x + 15 + schuin, y, R.LICHTHOUT, 1.8 + (i % 2) * 0.5, {"rond": 2.0})
		d.blok(m.x - 3, m.y - 25, m.x + 3, m.y + 8, R.LEER, 3.2, {"rond": 1.0})
		d.blok(m.x - 4, m.y - 1, m.x + 4, m.y + 4, R.GOUD, 2.0, {"rond": 1.0})
	else:
		var z := 1.5 if k == 1 else 0.0
		d.blok(m.x - 11 + z, m.y - 6, m.x + 11 + z, m.y - 2, R.LICHTHOUT, 2.0, {"rond": 2.0})
		for s: float in [-1.0, 1.0]:
			var x := m.x + s * 9.0
			d.slinger([[x + z, m.y - 1], [x, m.y - 9], [x + s * 1.5, m.y - 11], [x + s * 3.0, m.y - 4], [x + s * 3.0, m.y + 16]], 2.4, R.PAPIER, func(xx: int, yy: int) -> float: return 2.3 + (1.4 if posmod(xx + yy, 3) == 0 else 0.0), {})
			d.ov(x + s * 3.0, m.y + 17, 3.6, 3.0, R.PAPIER, 2.6, {})
			d.st([[x + s * 3.0, m.y + 19], [x + s * 4.5, m.y + 25]], 1.8, R.PAPIER, 2.8, {"lijn": 0.0})
	return d.plaat(_op(0.5))

## De kaart op de vloer: dezelfde rivier als beneden, met een stip bij elke plaats. k 1: de wind tilt een hoek op.
static func kaart(k: int) -> Art.Plaat:
	var d := Doek.new(14, 286, 92, 46)
	var w := 5.0 if k == 1 else 0.0
	d.vh([[36, 298], [92, 300 - w], [99, 322 - w * 0.4], [26, 322]], R.PAPIER, func(x: int, y: int) -> float: return 1.3 + (0.5 if Ruis.punt(x / 5, y / 3, 4) < 0.25 else 0.0), {})
	for x: float in [45.0, 64.0, 82.0]: d.st([[x, 299], [x + (x - 62) * 0.14, 321]], 1.0, R.PAPIER, 2.8, {"kant": 0.0, "lijn": 0.0, "op": true})
	d.vh([[30, 313], [40, 306], [48, 312], [44, 321], [27, 321]], R.GROEN, 1.0, {"kant": 0.0, "lijn": 0.0})
	d.vh([[72, 302], [91, 302 - w], [94, 311 - w * 0.5], [80, 309]], R.BLAUW, 1.4, {"kant": 0.0, "lijn": 0.0})
	d.slinger([[33, 318], [44, 315], [54, 318], [62, 314], [57, 308], [64, 304], [74, 307], [80, 305]], 2.0, R.BLAUW, 2.6, {"kant": 0.0, "lijn": 0.0})
	for q: Array in [[36, 316], [46, 313], [57, 315], [60, 309], [66, 303], [77, 304]]: d.blok(q[0] - 1.0, q[1] - 1.5, q[0] + 2.0, q[1] + 1.5, R.WIJN, 2.4, {"rond": 1.0, "kant": 0.0, "lijn": 0.0})
	d.ov(88, 317 - w * 0.4, 4.0, 2.4, R.GOUD, 2.6, {"kant": 0.0, "lijn": 0.0})                      # een windroos
	d.ov(26, 322, 4, 2.2, R.PAPIER, 2.2, {})
	if k == 1: d.vh([[92, 295], [84, 296], [90, 302]], R.PAPIER, 3.2, {})
	return d.plaat(Mand.stil)

## Een gans, die een eind meevliegt. k 0: vleugels omhoog, 1: omlaag.
static func vogel(k: int) -> Art.Plaat:
	var m := Vector2(108, 110)
	var d := Doek.new(76, 78, 66, 62)
	var w := -1.0 if k == 0 else 1.0
	d.vh([[m.x - 1, m.y - 1], [m.x + 7, m.y - 2], [m.x + 2, m.y + w * 14], [m.x - 6, m.y + w * 21], [m.x - 9, m.y + w * 19]], R.GRIJS, 2.6, {})
	d.vh([[m.x - 9, m.y - 1], [m.x - 18, m.y - 3], [m.x - 17, m.y + 2], [m.x - 8, m.y + 3]], R.GRIJS, 2.2, {})
	d.ov(m.x, m.y, 11, 5.2, R.PAPIER, 1.0, {"bol": true})
	d.slinger([[m.x + 8, m.y - 1], [m.x + 14, m.y - 2.5], [m.x + 20, m.y - 5]], 4.0, R.PAPIER, 1.2, {"lijn": 0.0})
	d.ov(m.x + 21.5, m.y - 5.5, 3.5, 3.0, R.PAPIER, 1.0, {"lijn": 0.0})
	d.vh([[m.x + 24, m.y - 6.5], [m.x + 29.5, m.y - 4.4], [m.x + 24, m.y - 3]], R.OKER, 2.4, {})
	d.kleur(int(m.x) + 22, int(m.y) - 6, Color("#4A3F47"))
	d.vh([[m.x - 6, m.y + 0.5], [m.x + 5, m.y + 0.5], [m.x - 1, m.y + w * 12], [m.x - 11, m.y + w * 22], [m.x - 14, m.y + w * 20], [m.x - 10, m.y + w * 10]], R.PAPIER, func(_x: int, y: int) -> float: return 1.2 + absf(y - m.y) * 0.09, {})
	for i in 3: d.st([[m.x - 12 + i * 3, m.y + w * (20 - i * 3.4)], [m.x - 8 + i * 3, m.y + w * (10 - i * 1.6)]], 1.0, R.GRIJS, 3.2, {"kant": 0.0, "lijn": 0.0})
	return d.plaat(_op(0.3))

## De grote wolk, die voor het beeld langs schuift. Hij hangt aan de linkerkant en steekt een stuk in beeld.
static func wolk(avond: bool) -> Art.Plaat:
	var img := Image.create_empty(230, 108, false, Image.FORMAT_RGBA8)
	var b := Buiten.stapel(41, 16, 214, 104, 76, 20.0)
	Buiten.wolk(img, b, 102, Buiten.WOLK_A if avond else Buiten.WOLK_D)
	var vak_ := img.get_used_rect()
	return Art.Plaat.new(img.get_region(vak_), -196 + vak_.position.x, 100 + vak_.position.y)
