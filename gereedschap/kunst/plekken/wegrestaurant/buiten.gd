# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er door het raam te zien is, laat in de middag: een lange rechte weg met populieren, die naar de einder loopt. En de vrachtwagen die ervoor staat.
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")
const Doek := preload("res://plekken/nachttrein/doek.gd")
const R := preload("res://plekken/nachttrein/rijen.gd")
const Art := preload("res://kern/art.gd")
const LUCHT := [Color("#86BFE6"), Color("#9DCCE9"), Color("#B9DAE9"), Color("#D6E4E0"), Color("#EFE8CF"), Color("#FDE2B2"), Color("#FFD293")]
const WEG := Vector2(172, 95)              ## waar de weg verdwijnt

static func in_ruit(x: int, y: int) -> bool:
	if not Doek.in_blok(Vector2(x + 0.5, y + 0.5), M.RAAM.position.x, M.RAAM.position.y, M.RAAM.end.x, M.RAAM.end.y, 6.0): return false
	for s: int in M.STIJLEN: if x >= s - 1 and x < s + 2: return false
	return true

static func kleur(x: int, y: int) -> Color:
	var px := x + 0.5
	var d := y - M.EINDER
	if d < 0:
		# populieren langs de weg, steeds kleiner
		for i in 7:
			var s: float = [1.0, 0.64, 0.44, 0.31, 0.22, 0.16, 0.12][i]
			for kant: float in [-1.0, 1.0]:
				var bx := WEG.x + kant * 62.0 * s + 2.0
				var hoog := 62.0 * s
				var t := (M.EINDER + 20.0 * s - y) / hoog
				if t > 0.14 and t < 1.0 and absf(px - bx) < 6.6 * s * sqrt(sin(PI * pow(clampf((t - 0.14) / 0.86, 0.0, 1.0), 0.7))) + 0.3:
					return [Color("#8FAE62"), Color("#6E9459"), Color("#557C56")][clampi(int(1.5 - (px - bx) / (6.6 * s) * 1.3 + (Ruis.punt(x, y, i) - 0.5)), 0, 2)].lerp(Color("#C9CDB0"), (1.0 - s) * 0.5)
				if t > 0.0 and t <= 0.14 and absf(px - bx) < 1.0 * s + 0.2: return Color("#7A5B4C")
		var heuvel := 5.0 + 3.0 * sin(x * 0.05) + 1.6 * sin(x * 0.13 + 2.0)
		if -d < heuvel: return Color("#B7B9C9") if -d > heuvel - 1.2 else Color("#A5ABC2")
		# lange wolken
		for q: Array in [[74, 64, 26, 3.0], [96, 61, 14, 2.6], [150, 72, 24, 2.4], [186, 58, 16, 2.6], [60, 80, 18, 2.0]]:
			var v := Vector2((px - q[0]) / q[2], (y - q[1]) / q[3])
			if v.length() < 1.0: return Color("#FFF6E6") if v.y < 0.2 else Color("#F4D3C4")
		return LUCHT[clampi(Doek.trap((y - 46.0) / (M.EINDER - 46.0) * 6.9, x, y), 0, 6)]
	# de weg
	var s := (d + 1.5) / 30.0
	var u := (px - WEG.x + d * 0.25) / s
	if absf(u) < 24.0:
		if absf(u) > 21.5: return Color("#F4EAD8")
		if absf(u) < 1.3 and fposmod(18.0 / (d + 1.5) * 4.0, 1.0) < 0.55: return Color("#FFF6E0")
		return Color("#A39BAA") if Ruis.punt(x / 2, y, 4) < 0.7 else Color("#978FA1")
	# korenvelden, met voren naar de verte
	if absf(u) < 29.0: return Color("#9DB46A")
	var k := floori(u / 30.0 + 40.0)
	var c: Color = [Color("#EFCB77"), Color("#E3B865"), Color("#C7C277"), Color("#F2D58C")][Ruis.heel(k, 1, 7) % 4]
	if posmod(floori(u / 3.0), 2) == 0: c = c.darkened(0.07)
	if Ruis.punt(x / 2, y, 9) < 0.12: c = c.lightened(0.18)
	return c

## De vrachtwagen, met iets groots onder een zeil, en een staart die eronderuit steekt. k 1: de staart zwiept; 2 en 3: er kijkt iemand onder het zeil uit, en die knippert.
static func vrachtwagen(k: int) -> Art.Plaat:
	var d := Doek.new(M.RAAM.position.x, M.RAAM.position.y, M.RAAM.size.x, M.RAAM.size.y)
	var l := func(_x: int, _y: int) -> float: return 0.5
	# de schaduw op de grond
	for x in range(56, 162): for y in range(126, 134): if Vector2((x - 108) / 54.0, (y - 130) / 3.6).length() < 1.0: d.kleur(x, y, Color("#A98E68"))
	# de staart
	var t: Array = [[70, 108], [62, 106], [57, 99], [58, 91], [63, 89]] if k != 1 else [[70, 108], [61, 108], [54, 104], [52, 96], [56, 91]]
	d.slinger(t, 5.0, R.KIKKER, 2.6, {})
	for q: Array in [[63, 106], [58, 100], [58, 94]]: if k != 1: d.ov(q[0], q[1], 1.3, 1.3, R.KIKKER, 4.2, {"kant": 0.0, "lijn": 0.0})
	# de laadbak
	d.blok(64, 112, 126, 119, R.HOUT, 3.0, {})
	for x in range(66, 126, 6): d.vak(x, 113, x + 1, 118, R.HOUT, 4.6)
	# het zeil, met een grote bult erin, en touwen erover
	d.vh([[65, 113], [66, 100], [71, 88], [79, 79], [90, 74], [101, 76], [108, 83], [115, 88], [121, 96], [124, 113]], R.OKER, func(x: int, y: int) -> float:
		return 2.1 + 0.9 * sin(x * 0.42 + y * 0.10) * clampf((y - 82.0) / 20.0, 0.1, 1.0) + (y - 90) * 0.030 - (x - 95) * 0.014, {})
	for q: Array in [[[72, 113], [78, 92], [84, 77]], [[88, 113], [93, 90], [95, 75]], [[106, 113], [106, 96], [104, 78]], [[66, 104], [94, 97], [123, 105]]]: d.slinger(q, 1.3, R.PAPIER, 1.6, {"kant": 0.0, "lijn": 1.2})
	if k > 1:
		d.vh([[103, 112], [105, 101], [112, 97], [119, 101], [121, 112]], R.HOUT, 8.0, {"kant": 0.0})
		d.st([[103, 112], [105, 101], [112, 97], [119, 101], [121, 112]], 1.6, R.OKER, 1.2, {})
		for x: int in [108, 115]:
			if k == 2:
				d.ov(x + 0.5, 105, 2.5, 2.7, R.GOUD, -1.0, {"kant": 0.0, "lijn": 0.0})
				d.ov(x + 0.9, 105.2, 1.0, 1.6, R.HOUT, 9.0, {"kant": 0.0, "lijn": 0.0})
			else: d.vak(x - 1, 105, x + 3, 106, R.GOUD, 1.0)
	# de cabine, met ronde neus
	d.blok(126, 84, 148, 118, R.WIJN, 2.6, {"rond": 5.0})
	d.blok(144, 98, 161, 118, R.WIJN, 2.4, {"rond": 5.0})
	d.blok(130, 88, 146, 99, R.BLAUW, func(x: int, y: int) -> float: return 1.0 if (x + y) % 9 > 2 else -0.5, {"rond": 2.0, "kant": 0.0})
	d.vak(128, 104, 159, 106, R.PAPIER, 1.2)
	d.blok(133, 107, 142, 117, R.WIJN, 3.4, {"kant": 0.0, "lijn": 1.0})
	d.ov(158, 105, 2.6, 2.8, R.GOUD, 0.6, {})
	d.blok(155, 115, 164, 119, R.CHROOM, 2.0, {"rond": 1.0})
	d.blok(123, 74, 126, 112, R.CHROOM, 2.4, {"rond": 1.0})
	for w: Array in [[76, 7.0], [93, 7.0], [147, 7.6]]:
		d.ov(w[0], 122, w[1], w[1], R.HOUT, 7.2, {})
		d.ov(w[0], 122, w[1] * 0.56, w[1] * 0.56, R.CHROOM, 2.2, {"kant": 0.6})
		d.ov(w[0], 122, 1.6, 1.6, R.WIJN, 3.0, {"kant": 0.0, "lijn": 0.0})
	var q: Art.Plaat = d.plaat(l)
	for y in q.img.get_height(): for x in q.img.get_width(): if not in_ruit(x + q.dx, y + q.dy): q.img.set_pixel(x, y, Color(0, 0, 0, 0))
	return q
