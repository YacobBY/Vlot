# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles in de Rechtstraat wat los is: de borden en hun palen, de slagboom, de snackbar, de friet, het hekje, het gras, de halte en de tram.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const M := preload("maten.gd")
const Straat := preload("straat.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")

static func _vlak(l: float) -> Callable: return func(_x: int, _y: int) -> float: return l

static func midden(q: Array) -> Vector2i: return Vector2i((q[0] + q[2]) / 2, (q[1] + q[3]) / 2)

# ------------------------------------------------------------------ de borden

## Een leeg bord: licht, met een rand, in zijn eigen vorm. nr 1 tot 8; rand en vorm staan in BORDEN.
const BORDEN := {1: ["recht", "ROOD"], 2: ["rond", "ROOD"], 3: ["lang", "GOUD"], 4: ["boog", "PETROL"], 5: ["hangt", "ROOD"], 6: ["schild", "BLAUW"], 7: ["pijl", "GROEN"], 8: ["acht", "ROOD"]}
const VAKKEN := {1: M.BORD1, 2: M.BORD2, 3: M.BORD3, 4: M.BORD4, 5: M.BORD5, 6: M.BORD6, 7: M.BORD7, 8: M.BORD8}

static func rijnaam(n: String) -> Array: return {"ROOD": R.ROOD, "GOUD": R.GOUD, "PETROL": R.PETROL, "BLAUW": R.BLAUW, "GROEN": R.GROEN}[n]

## De vorm van een bord, `groei` pixels ruimer dan zijn lege vlak.
static func in_bord(soort: String, q: Array, p: Vector2, groei: float) -> bool:
	var x0: float = q[0] - groei
	var y0: float = q[1] - groei
	var x1: float = q[2] + groei
	var y1: float = q[3] + groei
	var m := Vector2(x0 + x1, y0 + y1) * 0.5
	var half := Vector2(x1 - x0, y1 - y0) * 0.5
	var d := (p - m).abs()
	match soort:
		"rond": return d.length() <= half.x + 1.6
		"acht": return d.x <= half.x and d.y <= half.y and d.x + d.y <= half.x + half.y - 7.0
		"boog":
			if d.x > half.x or p.y > y1 or p.y < y0 - 5.0: return false
			return p.y >= y0 - 5.0 * (1.0 - pow(d.x / half.x, 2.0)) + 0.6
		"schild":
			if d.x > half.x or p.y < y0 or p.y > y1 + 6.0: return false
			return p.y <= y1 + 6.0 * (1.0 - d.x / half.x)
		"pijl": return p.y >= y0 and p.y <= y1 and p.x >= x0 and p.x <= x1 or p.x > x1 and p.x <= x1 + 10.0 and absf(p.y - m.y) <= (half.y + 3.0) * (1.0 - (p.x - x1) / 10.0)
	return d.x <= half.x and d.y <= half.y and (d.x < half.x - 2.0 or d.y < half.y - 2.0 or Vector2(d.x - half.x + 2.0, d.y - half.y + 2.0).length() <= 2.0)

static func bord(p := {}) -> Art.Plaat:
	var nr: int = p.get("nr", 1)
	var soort: String = BORDEN[nr][0]
	var q: Array = VAKKEN[nr]
	var rij := rijnaam(BORDEN[nr][1])
	var v := Vel.new(270, 360)
	if nr == 5: for x: int in [q[0] + 5, q[2] - 6]: for y in range(M.BORD4[3] + 2, q[1] - 2): v.zet(x, y, R.IJZER, 2 + 2 * posmod(y, 2))      # kettinkjes: een bord aan een bord
	if nr == 1: for x: int in [q[0] + 6, q[2] - 9]: v.blok(x, q[3], x + 3, M.HEK + 3, R.HOUT, 3)      # het staat op twee korte pootjes, vlak voor het hekje
	var ruim := Rect2(q[0] - 4, q[1] - 10, q[2] - q[0] + 18, q[3] - q[1] + 20)
	v._vorm(ruim, func(w: Vector2) -> bool: return in_bord(soort, q, w, 3.0), rij, 3, {})
	v._vorm(ruim, func(w: Vector2) -> bool: return in_bord(soort, q, w, 0.0), R.PAPIER, 0, {"kant": false})
	for s: Array in [[q[0] - 2, q[1] - 2], [q[2] + 1, q[1] - 2]]: if nr in [3, 4, 5]: v.zet(s[0], s[1], R.PAPIER, 2)      # schroefjes
	v.omlijn(6)
	return v.plaat(midden(q), _vlak(0.5))

## De paal op de hoek van het veld, vol borden. Zijn twee grote borden (7 en 8) zijn los; de kleine horen bij hem.
static func paal(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := M.PAAL
	v.blok(m.x - 2, 120, m.x + 2, m.y, R.IJZER, func(x: int, _y: int) -> int: return 4 if x < m.x - 1 else 1 if x == m.x else 3)
	v.ov(m.x, 119, 3.0, 3.0, R.GOUD, 3, {"bol": true})
	v.blok(m.x - 5, m.y - 4, m.x + 5, m.y, R.IJZER, 4, {"rond": 1.2})
	_klein(v, m.x + 10, 160, 15, 11, R.BLAUW)                                      # kleine borden, met streepjes
	_klein(v, m.x - 9, 193, 15, 11, R.GOUD)
	_klein(v, m.x + 9, 199, 13, 15, R.ROOD)
	_klein(v, m.x + 1, 216, 15, 9, R.PETROL)
	v.omlijn(6)
	return v.plaat(m, _vlak(0.8))

static func _klein(v: Vel, x: float, y: float, b: float, h: float, rij: Array) -> void:
	v.blok(x - b * 0.5, y - h * 0.5, x + b * 0.5, y + h * 0.5, rij, 3, {"rond": 1.0})
	v.blok(x - b * 0.5 + 2, y - h * 0.5 + 2, x + b * 0.5 - 2, y + h * 0.5 - 2, R.PAPIER, 1, {"kant": false, "lijn": false})
	for i in int((h - 5) / 2.0): for k in int(b - 7) - i % 2 * 2: v.zet(int(x - b * 0.5) + 4 + k, int(y - h * 0.5) + 3 + i * 2, R.PAPIER, 4)

## De paal van het ronde bord, naast de slagboom.
static func rondpaal(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := M.RONDPAAL
	v.blok(m.x - 1.5, 200, m.x + 1.5, m.y, R.IJZER, 3)
	v.blok(m.x - 4, m.y - 3, m.x + 4, m.y, R.IJZER, 4, {"rond": 1.0})
	v.omlijn(6)
	return v.plaat(m, _vlak(0.8))

# ------------------------------------------------------------------ de slagboom

## stand: "neer", "half" of "op". Rood met wit, met een gewicht aan het korte eind.
static func slagboom(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.SLAGBOOM)
	var hoek: float = {"neer": 0.0, "half": -38.0, "op": -76.0}[p.get("stand", "neer")]
	var as_ := m + Vector2(0, -20)
	var r := Vector2.RIGHT.rotated(deg_to_rad(hoek))
	v.blok(m.x - 4, m.y - 22, m.x + 4, m.y, R.ROOD, 4, {"rond": 1.0})
	v.blok(m.x - 4, m.y - 12, m.x + 4, m.y - 7, R.PAPIER, 1, {"lijn": false})
	v.blok(m.x - 6, m.y - 3, m.x + 6, m.y, R.IJZER, 4)
	var a := as_ - r * 9.0
	var z := as_ + r * 43.0
	v.st([[a.x, a.y], [z.x, z.y]], 4.4, R.PAPIER, func(x: int, y: int) -> Variant:
		var l := (Vector2(x + 0.5, y + 0.5) - as_).dot(r)
		return 1 + int((Vector2(x + 0.5, y + 0.5) - as_).dot(r.orthogonal()) > 1.0), {})
	for y in range(int(minf(a.y, z.y)) - 4, int(maxf(a.y, z.y)) + 5): for x in range(int(minf(a.x, z.x)) - 4, int(maxf(a.x, z.x)) + 5):
		var d := Vector2(x + 0.5, y + 0.5) - as_
		var l := d.dot(r)
		if v.vol(x, y) and absf(d.dot(r.orthogonal())) < 2.2 and l > 3.0 and l < 44.0 and fposmod(l / 8.0, 1.0) < 0.5: v.zet(x, y, R.ROOD, 3 + int(d.dot(r.orthogonal()) > 0.8))
	var g := as_ - r * 9.0
	v.blok(g.x - 4, g.y - 4, g.x + 4, g.y + 4, R.IJZER, 3, {"rond": 1.0})
	v.ov(as_.x, as_.y, 2.2, 2.2, R.GOUD, 3, {"lijn": false})
	if hoek == 0.0: v.blok(z.x - 2, z.y + 2, z.x, m.y - 1, R.IJZER, 3)               # de gaffel waar hij op rust
	v.omlijn(6)
	return v.plaat(M.SLAGBOOM, _vlak(0.8))

# ------------------------------------------------------------------ de snackbar

## Het luik van de snackbar. stand: "dicht" houten latten; "kier" er kijkt iemand; "open" de keuken, met de lamp aan.
static func snackbar(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var v := Vel.new(270, 360)
	var l: Array = M.LUIK
	var onder: int = {"dicht": l[3], "kier": l[3] - 13, "open": l[1] + 3}[stand]
	if stand == "open": _keuken(v, l)
	elif stand == "kier":
		for y in range(onder, l[3]): for x in range(l[0], l[2]): v.zet(x, y, R.PETROL, 8)
		for kant: int in [-1, 1]:
			v.ov(212 + kant * 5, onder + 7, 3.4, 3.0, R.PAPIER, 0, {"kant": false, "lijn": false})
			v.blok(212 + kant * 5 - 1, onder + 6, 212 + kant * 5 + 1, onder + 9, R.NOOT, 9, {"kant": false, "lijn": false})
	for y in range(l[1], onder): for x in range(l[0], l[2]):
		var j := posmod(onder - 1 - y, 5)
		var t := [5, 3, 2, 2, 1][j] as int
		if Ruis.punt(floori((x + y / 5 * 13) / 11.0), y, 3) < 0.14: t += 1
		if y < l[1] + 6: t += 1
		v.zet(x, y, R.HOUT, t)
	v.blok(l[0] - 6, l[3], l[2] + 6, l[3] + 5, R.MARMER, 2)                         # de toonbank
	for x in range(l[0] - 5, l[2] + 5): v.zet(x, l[3], R.MARMER, 0)
	return v.plaat(Vector2i(215, M.HOEKHUIS[1]), _vlak(1.0))

## De voorkant van de toonbank, los: wie in de snackbar staat zit er half achter.
static func toonbank(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var l: Array = M.LUIK
	if _straat == null: _straat = Straat.teken(false)
	for y in range(l[3], M.HOEKHUIS[1]): for x in range(l[0] - 2, l[2] + 2):
		var i := (y + M.BOVEN) * 270 + x
		v.zet(x, y, _straat._rijen[_straat._rij[i]], _straat._toon[i])
	for y in range(l[3], l[3] + 5): for x in range(l[0] - 2, l[2] + 2): v.zet(x, y, R.MARMER, 0 if y == l[3] else 2 if y < l[3] + 4 else 3)
	return v.plaat(Vector2i(215, M.HOEKHUIS[1]), func(x: int, y: int) -> float: return 1.0 if y < l[3] + 5 else Straat.licht(x, y))

static func _keuken(v: Vel, l: Array) -> void:
	for y in range(l[1], l[3]): for x in range(l[0], l[2]):
		var tegel := posmod(x, 8) == 0 or posmod(y, 6) == 0
		v.zet(x, y, R.PAPIER, 2 + int(tegel) if y > l[1] + 8 else 4)
	v.blok(182, 212, 206, 228, R.NOOT, 6)                                            # het bord met wat er is: streepjes
	for i in 4: for k in [13, 9, 15, 11][i]: v.zet(185 + k, 215 + i * 3, R.PAPIER, 1)
	for i in 4: v.zet(203, 215 + i * 3, R.GOUD, 2)
	v.blok(222, 222, 246, 239, R.IJZER, 2)                                           # de frituur, met twee mandjes
	for k: int in [224, 236]:
		v.blok(k, 219, k + 9, 225, R.IJZER, 4)
		for i in 7: v.zet(k + 1 + i, 219 - i % 2, R.GOUD, 1 + i % 2)
		v.st([[k + 8, 221], [k + 12, 214]], 1.4, R.IJZER, 3)
	for q: Array in [[184, R.ROOD], [190, R.GOUD], [196, R.PAPIER]]:                 # drie flessen saus
		v.blok(q[0], 231, q[0] + 4, 239, q[1], 2, {"rond": 1.0})
		v.zet(q[0] + 1, 229, q[1], 3); v.zet(q[0] + 1, 230, q[1], 2); v.zet(q[0] + 2, 230, q[1], 2)
	for y in range(l[1] + 2, 210): v.zet(215, y, R.NOOT, 6)                          # de lamp
	v.vh([[213, 209], [218, 209], [222, 214], [209, 214]], R.ROOD, 4)
	for x in range(210, 222): v.kleur(x, 214, Palet.LICHT)
	v.ov(215.5, 215.4, 2.6, 1.8, R.GOUD, 1, {"lijn": false, "kant": false})
	for y in range(l[1] + 4, l[3]): for x in range(l[0], l[2]):
		var af := Vector2((x - 215.5) / 30.0, (y - 217.0) / 24.0).length()
		if af < 1.0: v.tint(x, y, -2 if af < 0.5 else -1)

## Het zonnescherm boven het luik: petrol met room, met een golfrand.
static func scherm(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var l: Array = M.LUIK
	var y0 := 191
	var y1 := 207
	for y in range(y0, y1 + 5):
		var d := clampf((y - y0) / float(y1 - y0), 0.0, 1.0)
		var x0: float = l[0] - 3 - 6.0 * d
		var x1: float = l[2] + 3 + 6.0 * d
		for x in range(int(x0), int(x1)):
			var baan := floori((x - x0) / (x1 - x0) * 11.0)
			var f := fposmod((x - x0) / (x1 - x0) * 11.0, 1.0)
			if y >= y1 and (f - 0.5) * (f - 0.5) * 4.0 + pow((y - y1) / 4.6, 2.0) > 1.0: continue
			var t := 1 + int(d > 0.5) + int(f < 0.14) + (1 if y >= y1 else 0)
			v.zet(x, y, R.PAPIER if baan % 2 else R.PETROL, t if baan % 2 else t + 2)
	v.omlijn(6)
	return v.plaat(Vector2i(215, M.HOEKHUIS[1]), _vlak(0.5))

## Een puntzak friet. beeld 1: er springt er een uit.
static func friet(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.FRIET)
	for q: Array in [[-5, -18, -0.34], [-2, -21, -0.14], [1, -22, 0.05], [4, -20, 0.2], [6, -17, 0.42], [-3.4, -17, -0.2], [2.6, -18, 0.15]]:
		v.st([[m.x + q[0] * 0.6, m.y - 9], [m.x + q[0], m.y + q[1]]], 2.6, R.GOUD, 2)
	if int(p.get("beeld", 0)) == 1: v.st([[m.x - 1, m.y - 30], [m.x + 4, m.y - 35]], 2.6, R.GOUD, 2)
	v.vh([[m.x - 7, m.y - 14], [m.x + 7, m.y - 14], [m.x + 2, m.y], [m.x - 2, m.y]], R.PAPIER, func(x: int, y: int) -> int: return 1)
	for y in range(int(m.y) - 13, int(m.y) - 1): for x in range(int(m.x) - 7, int(m.x) + 7): if v.vol(x, y) and posmod(x + y / 2, 4) < 2: v.zet(x, y, R.ROOD, 3)
	v.omlijn(6)
	return v.plaat(M.FRIET, _vlak(0.4))

# ------------------------------------------------------------------ het veld

## Het hekje langs het veld: laag, wit, en overal precies even hoog. stand "": dicht; "open": het poortje rechts staat open.
static func hekje(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var y := M.HEK
	# de kant langs de straat, naar achteren toe steeds kleiner
	var z := 408.0
	while z < 1080.0:
		var q := M.p(M.VELD[0] + 1.0, z)
		var s := M.F / z
		v.blok(q.x - maxf(0.5, 0.9 * s), q.y - 21.0 * s, q.x + maxf(0.5, 0.9 * s), q.y, R.PAPIER, 2, {"kant": false, "lijn": false})
		z *= 1.055
	for h: float in [17.0, 6.0]:
		var a := M.p(M.VELD[0] + 1.0, 404.0)
		var b := M.p(M.VELD[0] + 1.0, 1100.0)
		v.st([[a.x, a.y - h * M.F / 404.0], [b.x, b.y - h * M.F / 1100.0]], 1.6, R.PAPIER, 1, {"kant": false, "lijn": false})
	for x in range(2, 90, 6):
		v.blok(x, y - 17, x + 2, y, R.PAPIER, 1, {"lijn": false})
		v.zet(x, y - 18, R.PAPIER, 1); v.zet(x + 1, y - 18, R.PAPIER, 2)
	for yy: int in [y - 14, y - 5]: v.blok(-2, yy, 91, yy + 2, R.PAPIER, 1, {"lijn": false})
	v.blok(88, y - 21, 92, y + 1, R.PAPIER, 1)
	v.ov(90, y - 22, 2.4, 2.2, R.GOUD, 2)
	v.omlijn(6)
	return v.plaat(Vector2i(45, y), func(x: int, yy: int) -> float: return 0.8 + 0.6 * Straat.schaduw(x, yy))

## Het gras zelf, als los vlak. stand "recht": netjes in banen; "spoor": er is iemand overheen gelopen.
static var _straat: Vel
static func gras(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	if _straat == null: _straat = Straat.teken(false)
	var heel := _straat
	for y in range(M.HUIZEN + 4, M.HEK + 1): for x in range(0, 120):
		if M.x(x + 0.5, y + 0.5) >= M.VELD[0] or M.z(y + 0.5) < M.VELD[1]: continue
		var i := (y + M.BOVEN) * 270 + x
		if heel._rij[i] >= 0 and heel._rijen[heel._rij[i]] == R.GRAS: v.zet(x, y, R.GRAS, heel._toon[i])
	if p.get("stand", "recht") == "spoor":
		for i in 9:
			var w := M.p(-60.0 - i * 17.0, 420.0 + i * 52.0 + 9.0 * (i % 2))
			var s := M.F / (420.0 + i * 52.0)
			v.ov(w.x, w.y, 4.4 * s, 2.0 * s, R.GRAS, 5, {"kant": false, "lijn": false})
			for k: float in [-3.0, 0.0, 3.0]: v.zet(int(w.x + k * s), int(w.y - 3.0 * s), R.GRAS, 5)
	return v.plaat(Vector2i(45, M.HEK), Straat.licht)

## Een boom die tot een kubus geknipt is, met een bordje eraan.
static func boom(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := M.BOOM
	v.blok(m.x - 1.5, m.y - 10, m.x + 1.5, m.y, R.NOOT, 4)
	for y in range(m.y - 35, m.y - 9): for x in range(m.x - 14, m.x + 12):
		var n := Ruis.heel(x >> 1, y >> 1, 4) % 5
		v.zet(x, y, R.GROEN, 3 + int(y > m.y - 15) + int(x < m.x - 9) + int(n == 0) - int(n == 1))
	for i in 5: for x in range(m.x - 14 + i, m.x + 12 + i): v.zet(x, m.y - 36 - i, R.GROEN, 1 + int(Ruis.heel(x >> 1, i, 3) % 4 == 0))      # de bovenkant
	for y in range(m.y - 35, m.y - 9): for i in 5: v.zet(m.x + 12 + i, y - i - 1, R.GROEN, 2 + int(Ruis.heel(i, y >> 1, 3) % 4 == 0))      # de zonkant
	_klein(v, m.x - 1, m.y - 20, 13, 9, R.ROOD)
	v.omlijn(6)
	return v.plaat(m, _vlak(0.8))

## De enige bloem van de stad, tussen twee tegels. beeld 0: hij staat; 1: hij bukt als je kijkt; 2: alleen zijn kopje piept boven het gras uit.
static func bloem(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.BLOEM)
	var k: int = p.get("beeld", 0)
	var hoog: float = [12.0, 7.0, 2.5][k]
	v.st([[m.x, m.y], [m.x + (k * 1.2), m.y - hoog]], 1.2, R.GROEN, 4, {"lijn": false})
	if k < 2: v.ovs(m.x - 2.4, m.y - 3, 2.6, 1.2, 30, R.GROEN, 3, {"lijn": false})
	for i in 5:
		var d := Vector2.UP.rotated(TAU * i / 5.0) * 2.6
		v.ov(m.x + k * 1.2 + d.x, m.y - hoog - 1 + d.y, 1.8, 1.8, R.ROZE, 2, {"lijn": false})
	v.ov(m.x + k * 1.2, m.y - hoog - 1, 1.6, 1.6, R.GOUD, 2, {"lijn": false, "kant": false})
	v.omlijn(5)
	return v.plaat(M.BLOEM, _vlak(0.4))

# ------------------------------------------------------------------ de halte, de tram, de duif

static func halte(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := M.HALTE
	v.blok(m.x - 1.5, 196, m.x + 1.5, m.y, R.IJZER, func(x: int, _y: int) -> int: return 4 if x < m.x - 0.6 else 2)
	v.blok(m.x - 5, m.y - 4, m.x + 5, m.y, R.IJZER, 4, {"rond": 1.2})
	_klein(v, m.x, 217, 19, 13, R.PETROL)                                           # de vertrektijden
	_klein(v, m.x, 232, 13, 9, R.GOUD)
	v.omlijn(6)
	return v.plaat(m, _vlak(0.8))

## Een bankje van groene latten, op ijzeren poten.
static func bankje(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := M.BANK
	for x: int in [m.x - 21, m.x + 17]: v.blok(x, m.y - 24, x + 4, m.y, R.IJZER, 4)
	for i in 3: v.blok(m.x - 25, m.y - 26 + i * 5, m.x + 25, m.y - 22 + i * 5, R.GROEN, 4)
	v.vh([[m.x - 25, m.y - 11], [m.x + 25, m.y - 11], [m.x + 27, m.y - 5], [m.x - 27, m.y - 5]], R.GROEN, func(_x: int, y: int) -> int: return 3 + int(y == m.y - 9) * 2)
	v.omlijn(6)
	return v.plaat(m, _vlak(0.8))

## De tram die al heel lang voor de slagboom staat. aan: zijn lamp knippert even feller.
static func tram(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.TRAM)
	var dy: float = -1.0 if p.get("hik", false) else 0.0
	v.blok(m.x - 9, m.y - 4, m.x + 9, m.y, R.IJZER, 5)
	v.blok(m.x - 12, m.y - 31 + dy, m.x + 12, m.y - 2 + dy, R.ROOD, 4, {"rond": 2.0})
	v.blok(m.x - 12, m.y - 29 + dy, m.x + 12, m.y - 14 + dy, R.PAPIER, 2, {"rond": 2.0, "lijn": false})
	for q: Array in [[-10, 5], [-4, 8], [5, 5]]: v.blok(m.x + q[0], m.y - 26 + dy, m.x + q[0] + q[1], m.y - 16 + dy, R.BLAUW, func(x: int, y: int) -> int: return 5 - int(posmod(x + y, 9) < 2) * 2, {"kant": false, "lijn": true})
	v.blok(m.x - 7, m.y - 34 + dy, m.x + 7, m.y - 30 + dy, R.PAPIER, 1, {"rond": 1.0})
	v.ov(m.x, m.y - 8.5 + dy, 3.0, 3.0, R.IJZER, 2)
	for y in range(-3, 3): for x in range(-3, 3): if Vector2(x + 0.5, y + 0.5).length() < 2.4: v.kleur(int(m.x) + x, int(m.y - 8 + dy) + y, Palet.LICHT if p.get("aan", false) else Palet.LICHT_D)
	v.st([[m.x - 3, m.y - 35 + dy], [m.x + 4, m.y - 41]], 1.0, R.IJZER, 4, {"kant": false})
	v.omlijn(6)
	return v.plaat(M.TRAM, _vlak(0.8))

## Een duif, op een bord waar hij vast niet mag zitten. doet: "zit", "kijkt", "knikt", "vliegt0", "vliegt1".
static func duif(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.DUIF)
	var doet: String = p.get("doet", "zit")
	if doet.begins_with("vliegt"):
		var om := doet == "vliegt1"
		v.ov(m.x, m.y - 10, 6.0, 3.6, R.LILA, 3, {"bol": true})
		v.ov(m.x - 5.4, m.y - 13, 2.8, 2.6, R.LILA, 4, {"lijn": false})
		for kant: float in [-1.0, 1.0]: v.blad(m.x + kant, m.y - 11, m.x + kant * 11 + 2, m.y - (4 if om else 21), 2.8, 0.0, R.LILA, 3)
		v.zet(int(m.x) - 9, int(m.y) - 13, R.GOUD, 3)
	else:
		var k: Vector2 = Vector2(-4.4, -12.5) + {"zit": Vector2.ZERO, "kijkt": Vector2(8.6, 0), "knikt": Vector2(-1.6, 3.0)}[doet]
		for kant: int in [-1, 2]: v.blok(m.x + kant, m.y - 2, m.x + kant + 1, m.y, R.ROOD, 3, {"kant": false})
		v.blad(m.x + 2, m.y - 6, m.x + 12, m.y - 3, 2.2, 0.0, R.LILA, 5)
		v.ov(m.x, m.y - 6, 6.4, 4.8, R.LILA, 3, {"bol": true})
		v.st([[m.x + k.x * 0.6, m.y - 8], [m.x + k.x, m.y + k.y]], 4.0, R.PETROL, 3, {"lijn": false})
		v.ov(m.x + k.x, m.y + k.y - 1, 3.2, 3.0, R.LILA, 4)
		var s := -1 if doet != "kijkt" else 1
		v.zet(int(m.x + k.x) + s * 3, int(m.y + k.y), R.GOUD, 3); v.zet(int(m.x + k.x) + s * 4, int(m.y + k.y), R.GOUD, 4)
		v.zet(int(m.x + k.x) + s, int(m.y + k.y) - 2, R.NOOT, 9)
		v.zet(int(m.x), int(m.y) - 6, R.LILA, 6); v.zet(int(m.x) + 2, int(m.y) - 5, R.LILA, 6); v.zet(int(m.x) + 4, int(m.y) - 5, R.LILA, 6)
	v.omlijn(6)
	return v.plaat(M.DUIF, _vlak(0.5))

## De lantaarn aan de hoek van het huis, op een ijzeren krul. aan: hij brandt.
static func lantaarn(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.LANTAARN)
	v.slinger([[160, m.y + 4], [156, m.y - 12], [150, m.y - 15], [m.x, m.y - 11]], 1.8, R.IJZER, 4)
	v.st([[160, m.y - 2], [154, m.y - 12]], 1.2, R.IJZER, 4, {"lijn": false})
	v.vh([[m.x - 6, m.y - 5], [m.x - 2, m.y - 10], [m.x + 2, m.y - 10], [m.x + 6, m.y - 5]], R.IJZER, 3)
	v.vh([[m.x - 5, m.y - 5], [m.x + 5, m.y - 5], [m.x + 3.4, m.y + 6], [m.x - 3.4, m.y + 6]], R.IJZER, 4)
	for y in range(int(m.y) - 4, int(m.y) + 5): for x in range(int(m.x) - 3, int(m.x) + 3):
		if p.get("aan", false): v.kleur(x, y, Palet.LICHT if absf(y - m.y) < 3 else Palet.LICHT_D)
		else: v.zet(x, y, R.BLAUW, 2 + int(x < m.x - 1))
	v.blok(m.x - 1.5, m.y + 6, m.x + 1.5, m.y + 8, R.IJZER, 3)
	v.omlijn(6)
	return v.plaat(M.LANTAARN, _vlak(0.8))
