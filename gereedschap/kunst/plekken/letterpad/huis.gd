# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Scheve huizen, recht van voren gezien (het Letterpad en de Stadspoort). Een huis is een strook met een linker- en een rechterrand die per hoogte verschuiven: zo leunt het, en puilt een
## verdieping uit. Alles op de gevel staat in de maat van het huis zelf: u = pixels vanaf links, w = pixels boven de voet. Ramen, balken en stenen leunen dus vanzelf mee.
##   var h := Huis.new({"voet": 262, "l": [[0, -30], [380, 0]], "r": [[0, 74], [380, 98]], "top": 300, "rij": R.ZANDSTEEN, "stof": "pleister", "ramen": [...]})
##   h.teken(v, o)             op doek v, met o rijen erboven          h.px(u, w)   de pixel van een plek op de gevel
## Instellingen:
##   stof      pleister (met hier en daar kale stenen), steen, latten (liggend) of planken (staand)
##   kap       punt, trap, klok, dak (een schuin pannendak), oren (twee pluimen, voor een uil) of ""; kaph = hoe hoog; kaprij = de kleur van de rand of de pannen
##   vloeren   hoogtes waar een balk loopt, met schaduw eronder       balken      [[u0, w0, u1, w1, dik], ...] vakwerk
##   ramen     [{u, w, b, h, vorm: recht boog rond, rij, luik: rij, bak: rij, aan, brandt: alleen in de avond aan, ruit: kolommen}, ...]
##   zij       {breed, kant: 1 of -1, toon}: de zijmuur langs de steeg, die naar het vluchtpunt vp loopt
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")

var voet := 262
var top := 200.0
var breed := 60.0
var c := {}
var _l := PackedFloat32Array()
var _r := PackedFloat32Array()
var _balk: Array = []
var _raamvak: Array = []

func _init(wat: Dictionary) -> void:
	c = {"stof": "pleister", "toon": 2, "zaad": 1, "kap": "", "kaph": 30.0, "kaprij": R.NOOT, "vloeren": [], "balken": [], "ramen": [], "balkrij": R.NOOT, "avond": false, "onder": 0.0, "onderrij": null}
	c.merge(wat, true)
	voet = c.voet
	top = c.top
	var n := int(top + c.kaph) + 4
	for w in n:
		_l.append(_op(c.l, w))
		_r.append(_op(c.r, w))
	breed = _r[0] - _l[0]
	for q: Array in c.balken:                                                        # waar een balk of een raam op de gevel zit: dan hoeft er per pixel bijna niets te worden nagekeken
		var d: float = q[4] * 0.5 + 0.1
		_balk.append(Rect2(minf(q[0], q[2]) - d, minf(q[1], q[3]) - d, absf(q[2] - q[0]) + 2.0 * d, absf(q[3] - q[1]) + 2.0 * d))
	for q: Dictionary in c.ramen: _raamvak.append(Rect2(q.u - 12.0, q.w - 5.0, q.b + 24.0, q.h + 10.0))

static func _op(rand: Array, w: float) -> float:
	for i in rand.size() - 1:
		var a: Array = rand[i]
		var z: Array = rand[i + 1]
		if z[0] > a[0] and (w < z[0] or i == rand.size() - 2): return lerpf(a[1], z[1], (w - a[0]) / float(z[0] - a[0]))
	return rand[-1][1]

func links(w: int) -> float: return _l[clampi(w, 0, _l.size() - 1)]
func rechts(w: int) -> float: return _r[clampi(w, 0, _r.size() - 1)]
func u_van(x: float, w: int) -> float: return (x - links(w)) / maxf(1.0, rechts(w) - links(w)) * breed
func px(u: float, w: float) -> Vector2: return Vector2(lerpf(links(int(w)), rechts(int(w)), u / breed), voet - w)

## Hoort (u, w) bij de gevel? Boven `top` beslist de vorm van de kap.
func in_gevel(u: float, w: float) -> bool:
	if u < 0.0 or u >= breed or w < 0.0: return false
	if w < top: return true
	var j: float = w - top
	var half := breed * 0.5
	var d := absf(u - half)
	var k: float = c.kaph
	if j >= k: return false
	match c.kap:
		"punt": return d < half * (1.0 - j / k)
		"dak": return d < half + 2.0 - j * 0.42
		"trap": return d < half - floorf(j / (k / 5.0) + 1.0) * half / 6.0
		"klok": return d < (half * (1.0 - 0.52 * smoothstep(0.0, 0.34, j / k)) if j < k * 0.62 else half * 0.52 * sqrt(maxf(0.0, 1.0 - pow((j - k * 0.62) / (k * 0.38), 2.0))))
		"oren":                                                               # twee pluimpjes, zoals een uil ze heeft
			var oor := (half - 1.0 - d) / (half * 0.62)
			return j < k * 0.34 * (1.0 - 0.3 * (1.0 - d / half)) or d < half - j * 0.16 and oor >= 0.0 and j < k * (1.0 - oor * 0.9)
	return false

func teken(v: Vel, o := 0) -> void:
	if c.has("zij"): _zijmuur(v, o)
	var h: int = top + (c.kaph if c.kap != "" else 0.0)
	for w in h:
		var y := voet - 1 - w
		if y + o < 0: break
		if y + o >= v.h: continue
		for x in range(maxi(0, floori(links(w)) - 3), mini(v.b, ceili(rechts(w)) + 3)):
			var u := u_van(x + 0.5, w)
			if not in_gevel(u, w): continue
			var q: Variant = kleur(u, w)
			if q is Color: v.kleur(x, y + o, q)
			else: v.zet(x, y + o, q[0], q[1])
	for r: Dictionary in c.ramen: if r.has("bak"): _bloembak(v, o, r)

## [rij, toon] of een vaste kleur, op plek (u, w) van de gevel.
func kleur(u: float, w: float) -> Variant:
	var toon: int = c.toon
	if c.kap == "dak" and w >= top: return _pannen(u, w)
	# de rand van de kap
	if w >= top - 2.0 and c.kap != "" and (not in_gevel(u - 2.6, w) or not in_gevel(u + 2.6, w) or not in_gevel(u, w + 2.6)):
		return [c.kaprij, 2 + int(u < breed * 0.5) + int(not in_gevel(u, w - 1.0))]
	var hier := Vector2(u, w)
	for i in _raamvak.size():
		if not _raamvak[i].has_point(hier): continue
		var r: Dictionary = c.ramen[i]
		var q = _raam(r, u - r.u, w - r.w)
		if q != null: return q
	for i in _balk.size():
		if not _balk[i].has_point(hier): continue
		var b: Array = c.balken[i]
		var a := Vector2(b[0], b[1])
		var z := Vector2(b[2], b[3])
		var dik: float = b[4] * 0.5
		var p := Vector2(u, w)
		var n := Geometry2D.get_closest_point_to_segment(p, a, z)
		if p.distance_squared_to(n) <= dik * dik:
			var zij := (p - n).dot((z - a).orthogonal().normalized())
			var licht := (p - n).dot(Vector2(0.7, 0.7)) > dik * 0.34
			return [c.balkrij, 3 + int(not licht) + int(absf(zij) < 0.5 and Ruis.punt(int(u + w), 3, c.zaad) < 0.3)]
	for f: float in c.vloeren:
		var j := w - f
		if j >= 0.0 and j < 4.0: return [c.balkrij, [5, 4, 3, 2][int(j)] + int(Ruis.punt(floori(u / 11.0), int(f + j), 4) < 0.25)]
		if j < 0.0 and j > -5.0: toon += 2 if j > -3.0 else 1
	var rij: Array = c.rij
	var soort: String = c.stof
	if w < c.onder and c.onderrij != null:
		rij = c.onderrij
		soort = "steen"
		if c.onder - w < 2.0: return [rij, 1]
	match soort:
		"pleister":
			var kaal := Ruis.vlek(u + 300.0, w * 1.3, 17.0, c.zaad + 2)
			if kaal > 0.80: return _stenen(u, w, R.BAKSTEEN, toon + 1)
			if kaal > 0.775: return [rij, toon + 2]
			if Ruis.punt(floori((u + w * 5.0) / 8.0), floori(w), c.zaad) < 0.045: toon += 1
			if Ruis.wolk(u, w, 26.0, c.zaad + 9) > 0.66: toon += 1
		"steen": return _stenen(u, w, rij, toon)
		"latten":
			var j := posmod(floori(w), 6)
			toon += [2, 0, 0, 0, 0, -1][j]
			if Ruis.punt(floori((u + floorf(w / 6.0) * 17.0) / 13.0), floori(w), c.zaad) < 0.10: toon += 1
			if posmod(floori(u + Ruis.heel(floori(w / 6.0), 2, c.zaad) % 40), 40) == 0: toon += 2
		"planken":
			var j := posmod(floori(u), 7)
			toon += [2, -1, 0, 0, 0, 0, 0][j]
			if Ruis.punt(floori(u), floori(w / 11.0), c.zaad) < 0.14: toon += 1
	if u < 1.0: toon += 1
	elif u > breed - 1.2: toon -= 1
	if w < 3.0: toon += 1
	return [rij, toon]

func _stenen(u: float, w: float, rij: Array, toon: int) -> Array:
	var laag := floori(w / 4.0)
	var x := u + (4.0 if laag & 1 else 0.0)
	var k := Ruis.heel(floori(x / 8.0), laag, c.zaad)
	if posmod(floori(w), 4) == 0 or posmod(floori(x), 8) == 0: return [rij, toon + 1]
	return [rij, toon + (1 if k % 7 == 0 else -1 if k % 6 == 1 else 0)]

func _pannen(u: float, w: float) -> Array:
	var j := w - top
	var laag := floori(j / 4.0)
	var x := u + (3.0 if laag & 1 else 0.0)
	var t := 3 + int(Ruis.heel(floori(x / 6.0), laag, c.zaad) % 5 == 0)
	if j > c.kaph - 3.0: return [c.kaprij, 1]
	if j < 2.0: return [c.kaprij, 6]
	match posmod(floori(j), 4):
		0: t += 2
		3: t -= 1
	if posmod(floori(x), 6) == 0: t += 1
	return [c.kaprij, t]

## Een raam met zijn lijst, zijn luiken en de dorpel. du, dw: vanaf de hoek linksonder van het glas. null = hier niets.
func _raam(r: Dictionary, du: float, dw: float) -> Variant:
	var b: float = r.b
	var h: float = r.h
	if du < -12.0 or du > b + 12.0 or dw < -5.0 or dw > h + 5.0: return null
	var vorm: String = r.get("vorm", "recht")
	var rij: Array = r.get("rij", R.PAPIER)
	var af := _af(vorm, du, dw, b, h)                                            # afstand tot de rand van het glas: onder nul is binnen
	if af <= 0.0:
		var n: int = r.get("ruit", 2)
		var ku := du / b * n
		var vak := b / n
		var spijl := absf(ku - roundf(ku)) * vak < 0.62 and af < -1.0
		var rijen := maxi(1, roundi(h / maxf(6.0, vak * 1.15)))
		var kw := dw / h * rijen
		spijl = spijl or absf(kw - roundf(kw)) * h / rijen < 0.62 and af < -1.0
		if spijl: return [rij, 2]
		if r.get("aan", false) or c.avond and r.get("brandt", false): return Palet.LICHT if dw > h * 0.30 + 2.0 * sin(du * 0.7) else Palet.LICHT_D
		var t := 5 - int(du + dw * 0.8 > b * 0.95) - int(absf(du + dw * 0.55 - b * 0.62) < 1.5) * 2 + int(af > -1.6)
		return [r.get("glas", R.BLAUW), t]
	if af < 2.0: return [rij, 1 + int(dw < h * 0.5 and du < b * 0.5) + int(af > 1.2) * 2 - int(dw > h)]
	if af < 3.0 and dw < h and vorm != "rond": return null if dw >= 0.0 else [rij, 5]
	if dw < 0.0 and dw > -4.0 and du > -4.0 and du < b + 4.0 and vorm != "rond": return [rij, [1, 1, 3, 6][clampi(int(-dw), 0, 3)]]      # de dorpel
	if r.has("luik") and dw >= 0.0 and dw < h and vorm != "rond":
		var lb := clampf(b * 0.44, 5.0, 9.0)
		var x := -2.0 - du if du < 0.0 else du - b - 2.0
		if x > 0.0 and x < lb:
			var rand := x < 1.0 or x > lb - 1.0 or dw < 1.0 or dw > h - 1.0 or absf(dw - h * 0.5) < 1.0
			return [r.luik, 2 + int(x > lb - 1.0) if rand else 4 - int(posmod(floori(dw), 3) == 0) * 1]
		if x >= lb and x < lb + 1.2: return [c.rij, c.toon + 2]
	return null

static func _af(vorm: String, du: float, dw: float, b: float, h: float) -> float:
	match vorm:
		"rond": return Vector2((du - b * 0.5), (dw - h * 0.5) * b / h).length() - b * 0.5
		"boog":
			var s := b * 0.5
			if dw > h - s: return Vector2(du - s, dw - h + s).length() - s
	return maxf(maxf(-du, du - b), maxf(-dw, dw - h))

## Een bak met bloemen onder een raam.
func _bloembak(v: Vel, o: int, r: Dictionary) -> void:
	var a := px(r.u - 2.0, r.w - 3.0)
	var z := px(r.u + r.b + 2.0, r.w - 3.0)
	for x in range(int(a.x), int(z.x) + 1):
		var y := int(lerpf(a.y, z.y, (x - a.x) / maxf(1.0, z.x - a.x))) + o
		for j in 5: v.zet(x, y + j, r.bak, [2, 4, 4, 4, 6][j] + int(x == int(a.x)))
		var hoog := 3 + int(3.0 * Ruis.vlek(x, 3.0, 4.0, c.zaad + 5))
		for j in hoog: v.zet(x, y - 1 - j, R.GROEN, 3 + int(Ruis.heel(x, j, c.zaad) % 3) - int(j == hoog - 1))
		if Ruis.heel(x >> 1, 7, c.zaad) % 3 == 0: for j in 2: v.zet(x, y - hoog + j - 1, r.get("bloem", R.ROZE), 2 + j)
		if Ruis.heel(x, 9, c.zaad) % 5 == 0: v.zet(x, y + 5, R.GROEN, 5); v.zet(x, y + 6, R.GROEN, 5)

## De muur die de steeg in loopt: dezelfde gevel, smaller wordend naar het vluchtpunt.
func _zijmuur(v: Vel, o: int) -> void:
	var z: Dictionary = c.zij
	var vp: Vector2 = z.vp
	var bz: float = z.breed
	var kant: int = z.kant
	var hoog: float = top + (c.kaph * 0.12 if c.kap == "dak" else 0.0)
	for y in range(maxi(-o, voet - int(hoog) - 6), voet):
		var x0 := int(rechts(voet - y)) - 3 if kant > 0 else int(links(voet - y)) - int(bz) - 6
		for x in range(maxi(0, x0), mini(v.b, x0 + int(bz) + 10)):
			var i := 0.0
			var w := float(voet - y)
			for _k in 3:                                                           # de rand leunt, dus een paar keer goed zoeken
				var rand := rechts(int(w)) if kant > 0 else links(int(w))
				i = (x + 0.5 - rand) * kant
				var s: float = 1.0 - clampf(i, 0.0, bz) / bz * z.krimp
				w = voet - (vp.y + (y + 0.5 - vp.y) / s)
			if i < 0.0 or i >= bz or w < 0.0 or w >= hoog: continue
			var q := kleur_zij(i * 2.2 + 40.0, w)
			v.zet(x, y + o, q[0], q[1] + z.get("toon", 0) + int(i < 1.0))

func kleur_zij(u: float, w: float) -> Array:
	var toon: int = c.toon
	for f: float in c.vloeren:
		var j := w - f
		if j >= 0.0 and j < 4.0: return [c.balkrij, 4]
		if j < 0.0 and j > -4.0: toon += 1
	if w < c.onder and c.onderrij != null: return _stenen(u, w, c.onderrij, toon)
	match c.stof:
		"steen": return _stenen(u, w, c.rij, toon)
		"latten": return [c.rij, toon + int(posmod(floori(w), 6) == 0) * 2]
		"planken": return [c.rij, toon + int(posmod(floori(u), 7) == 0) * 2]
	return [c.rij, toon + int(Ruis.punt(floori((u + w * 5.0) / 8.0), floori(w), c.zaad) < 0.05)]
