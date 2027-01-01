# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## KLEI: kleine losse dingen uit gladde vormen, voor de plaatjes van woorden (onderdelen/woorden1.gd). Per pixel wordt gekeken welke vorm je daar ziet, net als bij de
## ronde dieren (kern/dier_rond.gd), maar de kleuren komen uit een rij van kern/palet.gd: een vorm heeft een rij en een toon, en het licht kiest een tint ernaast.
## Maten zijn kunstpixels. x naar rechts in beeld, y omhoog (0 = vloer), z naar de kijker toe. Je kijkt er schuin bovenop, zoals overal (30 graden): wat recht staat zie je
## bijna recht van voren, wat ligt is half zo hoog. Iets dat met de ruitjes van de vloer mee moet lopen draai je 45 graden om (`draai(-45)`).
##   var k := Klei.new()
##   k.bus(Vector3(0, 8, 0), 8, 10, 10, Palet.ROOD)             # een bus op de vloer: midden, halve hoogte, straal onder en boven
##   k.bus(Vector3(0, 12, 0), 8, 8, 8, Palet.ROOD).weg = true   # een gat in alles wat er in deze groep al was
##   return k.plaat()
## Vormen in dezelfde groep (`groep`) horen bij elkaar; `vloei` laat ze in elkaar overlopen. Waar een groep voor een andere langs gaat komt een lijntje.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

enum {BOL, STAF, BUS, DOOS, RING, PLAAT}

const D := Vector3(0.0, 0.5, 0.8660254)                 ## van het ding naar jouw oog
const SCHADUW := Color(65 / 255.0, 60 / 255.0, 91 / 255.0, 71 / 255.0)          ## dezelfde als onder de dieren (beeld/gemeen)
const SCHADUW_ZACHT := Color(65 / 255.0, 60 / 255.0, 91 / 255.0, 36 / 255.0)
const ZON := Vector3(0.33, 0.93, -0.14)                 ## waar de schaduw vandaan komt: even schuin als in de plekken

class Vorm extends RefCounted:
	var soort := 0
	var inv := Transform3D.IDENTITY
	var r := Vector3.ONE            ## halve maten; bij BUS (straal onder, halve hoogte, straal boven), bij RING (grote straal, dikte, -), bij PLAAT (-, -, halve dikte)
	var a := Vector3.ZERO
	var b := Vector3.ZERO
	var ra := 1.0
	var rb := 1.0
	var rond := 0.5
	var g := 0                      ## groep
	var vloei := 0.0
	var weg := false                ## haalt weg in plaats van erbij te doen
	var m := Vector3.ZERO           ## midden en straal van de omhulling
	var s := 1.0
	var rij: Array = []
	var toon := 2
	var glans := 0.0                ## 0 mat, 1 glad (een lichtvlekje), 2 blinkt (wit)
	var los := false                ## geeft geen schaduw (een vleugel)
	var vlak := false               ## geen licht en schaduw: een effen kleur (licht dat zelf schijnt)
	var verf := Callable()          ## func(l: Vector3) -> Variant: l = plek in de maten van de vorm zelf; null = zoals het is, een getal = zoveel tinten donkerder, een rij = andere kleur, [rij, toon], false = een gaatje. Met een tweede gegeven, func(l, pixel: Vector2i), loopt een patroon met het beeld mee. Gebruik `k` zelf er niet in: dan ruimt Godot hem nooit op
	var p := PackedVector2Array()   ## PLAAT: de omtrek
	var ro := PackedFloat32Array()  ## PLAAT: afstanden op een rooster van een halve pixel, uitgerekend als ze nodig zijn
	var rx := 0.0
	var ry := 0.0
	var rb_ := 0
	var rh_ := 0
	var kader := Rect2()

	func _knoop(i: int, j: int) -> float:
		var q := Vector2(rx + i * 0.5, ry + j * 0.5)
		var d := 1e9
		var teken := 1.0
		var n := p.size()
		var k := n - 1
		for h in n:
			var e := p[k] - p[h]
			var w := q - p[h]
			var c := w - e * clampf(w.dot(e) / maxf(e.length_squared(), 1e-6), 0.0, 1.0)
			d = minf(d, c.length_squared())
			var c1 := q.y >= p[h].y
			var c2 := q.y < p[k].y
			var c3 := e.x * w.y > e.y * w.x
			if (c1 and c2 and c3) or not (c1 or c2 or c3): teken = -teken
			k = h
		d = teken * sqrt(d)
		ro[j * rb_ + i] = d
		return d

	func plat(q: Vector2) -> float:
		var fx := clampf((q.x - rx) * 2.0, 0.0, rb_ - 1.001)
		var fy := clampf((q.y - ry) * 2.0, 0.0, rh_ - 1.001)
		var i := int(fx)
		var j := int(fy)
		fx -= i
		fy -= j
		var o := j * rb_ + i
		var d0 := ro[o]
		var d1 := ro[o + 1]
		var d2 := ro[o + rb_]
		var d3 := ro[o + rb_ + 1]
		if d0 > 1e8: d0 = _knoop(i, j)
		if d1 > 1e8: d1 = _knoop(i + 1, j)
		if d2 > 1e8: d2 = _knoop(i, j + 1)
		if d3 > 1e8: d3 = _knoop(i + 1, j + 1)
		var d := lerpf(lerpf(d0, d1, fx), lerpf(d2, d3, fx), fy)
		if not kader.has_point(q):                       # buiten het rooster: de afstand tot de rand erbij
			var c := q.clamp(kader.position, kader.end)
			d += c.distance_to(q)
		return d

var T := Transform3D.IDENTITY     ## alles hierna staat ten opzichte van dit stelsel
var groep := 0
var vormen: Array[Vorm] = []
var _vlek: Array = []             ## [inv, r, rij, toon, groep]
var _op: Array = []               ## losse pixels, lijntjes en ogen, na het tekenen
var lijnen := true                ## lijntjes tussen groepen
var schaduw := true
var zweeft := 0.0                 ## zoveel hangt alles boven de vloer (de schaduw ligt dan los)
var maat := 1.0                   ## alles groter of kleiner; losse pixels en ogen blijven even groot

# --------------------------------------------------------------------------------- vormen

func _erbij(v: Vorm, m: Vector3, s: float, rij: Array, toon: int, vloei := 0.0) -> Vorm:
	v.g = groep
	v.rij = rij
	v.toon = toon
	v.vloei = vloei
	v.m = m
	v.s = s + vloei * 0.3
	vormen.append(v)
	return v

static func graden(h: Vector3) -> Basis: return Basis.from_euler(h * (PI / 180.0))

## Een bol of ei. `hoek` in graden.
func bol(m: Vector3, r: Vector3, rij: Array, toon := 2, vloei := 0.0, hoek := Vector3.ZERO) -> Vorm:
	var v := Vorm.new()
	v.soort = BOL
	var t := T * Transform3D(graden(hoek), m)
	v.inv = t.affine_inverse()
	v.r = r
	return _erbij(v, t.origin, maxf(r.x, maxf(r.y, r.z)), rij, toon, vloei)

func staf(a: Vector3, b: Vector3, ra: float, rb: float, rij: Array, toon := 2, vloei := 0.0) -> Vorm:
	var v := Vorm.new()
	v.soort = STAF
	v.a = T * a
	v.b = T * b
	v.ra = ra
	v.rb = rb
	return _erbij(v, (v.a + v.b) * 0.5, v.a.distance_to(v.b) * 0.5 + maxf(ra, rb), rij, toon, vloei)

## Een rij staven door de punten; `dik` is een getal of een lijst.
func slang(punten: Array, dik, rij: Array, toon := 2, vloei := 0.0) -> void:
	for i in punten.size() - 1:
		staf(punten[i], punten[i + 1], dik[i] if dik is Array else dik, dik[i + 1] if dik is Array else dik, rij, toon, vloei)

## Een vloeiende lijn door de punten, in stukjes.
static func bocht(punten: Array, stukjes := 4) -> Array:
	var uit: Array = []
	for i in punten.size() - 1:
		var voor: Vector3 = punten[maxi(0, i - 1)]
		var na: Vector3 = punten[mini(punten.size() - 1, i + 2)]
		for j in stukjes: uit.append((punten[i] as Vector3).cubic_interpolate(punten[i + 1], voor, na, float(j) / stukjes))
	uit.append(punten[-1])
	return uit

## Een ronde schijf, bus of kegel, rechtop: midden, halve hoogte, straal onder en boven, hoe rond de rand is.
func bus(m: Vector3, half_: float, ro: float, rb: float, rij: Array, toon := 2, rond := 0.8, hoek := Vector3.ZERO) -> Vorm:
	var v := Vorm.new()
	v.soort = BUS
	var t := T * Transform3D(graden(hoek), m)
	v.inv = t.affine_inverse()
	v.r = Vector3(ro, half_, rb)
	v.rond = minf(rond, minf(half_, maxf(ro, rb)))
	return _erbij(v, t.origin, Vector2(half_, maxf(ro, rb)).length(), rij, toon)

## Een doos met ronde randen; r = halve maten.
func doos(m: Vector3, r: Vector3, rij: Array, toon := 2, rond := 0.8, hoek := Vector3.ZERO) -> Vorm:
	var v := Vorm.new()
	v.soort = DOOS
	var t := T * Transform3D(graden(hoek), m)
	v.inv = t.affine_inverse()
	v.r = r
	v.rond = minf(rond, minf(r.x, minf(r.y, r.z)))
	return _erbij(v, t.origin, r.length(), rij, toon)

## Een ring die plat ligt (as = y); `hoek` zet hem rechtop.
func ring(m: Vector3, straal: float, dik: float, rij: Array, toon := 2, hoek := Vector3.ZERO) -> Vorm:
	var v := Vorm.new()
	v.soort = RING
	var t := T * Transform3D(graden(hoek), m)
	v.inv = t.affine_inverse()
	v.r = Vector3(straal, dik, 0)
	return _erbij(v, t.origin, straal + dik, rij, toon)

## Een uitgesneden plaat: de omtrek [[x, y], ...] in het vlak van x en y, `half_` dik naar voren en naar achteren. `hoek` kantelt hem: x = -60 legt hem bijna neer.
func plank(omtrek: Array, half_: float, rij: Array, toon := 2, rond := 0.6, m := Vector3.ZERO, hoek := Vector3.ZERO) -> Vorm:
	var v := Vorm.new()
	v.soort = PLAAT
	for q in omtrek: v.p.append(q if q is Vector2 else Vector2(q[0], q[1]))
	var k := Rect2(v.p[0], Vector2.ZERO)
	for q in v.p: k = k.expand(q)
	var s := (k.size / 2.0).length() + half_
	var midden := k.get_center()
	k = k.grow(3.0)
	v.kader = k
	v.rx = k.position.x
	v.ry = k.position.y
	v.rb_ = ceili(k.size.x * 2.0) + 2
	v.rh_ = ceili(k.size.y * 2.0) + 2
	v.ro.resize(v.rb_ * v.rh_)
	v.ro.fill(1e9)
	var t := T * Transform3D(graden(hoek), m)
	v.inv = t.affine_inverse()
	v.r = Vector3(0, 0, half_)
	v.rond = minf(rond, half_)
	return _erbij(v, t * Vector3(midden.x, midden.y, 0), s, rij, toon)

## Omtrek langs een vloeiende lijn: gesloten, door alle punten.
static func rondom(punten: Array, stukjes := 4) -> Array:
	var uit: Array = []
	var n := punten.size()
	for i in n:
		var a := Vector2(punten[i][0], punten[i][1])
		var b := Vector2(punten[(i + 1) % n][0], punten[(i + 1) % n][1])
		var voor := Vector2(punten[(i + n - 1) % n][0], punten[(i + n - 1) % n][1])
		var na := Vector2(punten[(i + 2) % n][0], punten[(i + 2) % n][1])
		for j in stukjes: uit.append(a.cubic_interpolate(b, voor, na, float(j) / stukjes))
	return uit

## Kleurt wat van deze groep binnen een ei valt.
func vlek(m: Vector3, r: Vector3, rij: Array, toon := 2, hoek := Vector3.ZERO, g := -1) -> void:
	_vlek.append([(T * Transform3D(graden(hoek), m)).affine_inverse(), r, rij, toon, groep if g < 0 else g])

func draai(graden_: float, m := Vector3.ZERO) -> void: T = Transform3D(Basis(Vector3.UP, deg_to_rad(graden_)), m)

func stel(m := Vector3.ZERO, hoek := Vector3.ZERO) -> void: T = Transform3D(graden(hoek), m)

# ------------------------------------------------------------------------------ losse pixels

## Pixels uit letters, met het midden op een punt (in het stelsel van nu). `eigen` voegt letters toe. `los`: ook buiten het ding.
func pix(q: Vector3, rijen: Array, eigen := {}, los := false) -> void: _op.append({"wat": "pix", "q": T * q, "rijen": rijen, "eigen": eigen, "los": los})

## Een lijntje van een pixel breed; `achter`: alleen waar niets is.
func lijn(a: Vector3, b: Vector3, k: Color, achter := false) -> void: _op.append({"wat": "lijn", "a": T * a, "b": T * b, "k": k, "achter": achter})

const OOG := Color("#4F3D37")
const OGEN := {
	5: [".XXX.", "XXooX", "XXooX", "XXXXX", ".XXX."],
	4: [".XX.", "XXoX", "XXoX", "XXXX", ".XX."],
	3: [".X.", "XoX", "XXX", ".X."],
	2: ["Xo", "XX", "XX"],
	13: ["XXX", "XoX", "XXX"],
}
func oog(q: Vector3, maat := 4) -> void: pix(q, OGEN[maat], {"X": OOG, "o": Color.WHITE})

## Pixels op een kop, recht naar de kijker: `m` = het midden van de kop, dx en dy in pixels daarvandaan (dy omhoog). Altijd te zien, hoe de kop ook gedraaid is.
func op(m: Vector3, dx: float, dy: float, rijen: Array, eigen := {}) -> void:
	_op.append({"wat": "pix", "q": T * m + D * 60.0, "px": Vector2(dx, -dy), "rijen": rijen, "eigen": eigen, "los": false})
func kijk(m: Vector3, dx: float, dy: float, maat_ := 4) -> void: op(m, dx, dy, OGEN[maat_], {"X": OOG, "o": Color.WHITE})
func lach(m: Vector3, dx: float, dy: float, k: Color, breed := 4) -> void: op(m, dx, dy, [["X..X", ".XX."], ["X...X", ".XXX."], ["X....X", ".XXXX."]][breed - 4], {"X": k})
func blos(m: Vector3, dx: float, dy: float, k: Color) -> void: op(m, dx, dy, ["rrr", "rrr"], {"r": k})

func pixel(q: Vector3) -> Vector2: return Vector2(q.x, q.z * 0.5 - q.y * 0.8660254) * maat

# ------------------------------------------------------------------------------- het beeld

var _wie: Vorm = null

func _veld(vs: Array[Vorm], q: Vector3) -> float:
	var beste := 1e9
	var som := 1e9
	var g := -1
	var dicht := 1e9
	var wie: Vorm = null
	for w: Vorm in vs:
		var d: float
		match w.soort:
			BOL:
				var l := w.inv * q
				var r := w.r
				var a := (l / r).length()
				d = a * (a - 1.0) / maxf((l / (r * r)).length(), 1e-5)
			STAF:
				var a := w.a
				var ab := w.b - a
				var s := clampf((q - a).dot(ab) / maxf(ab.length_squared(), 1e-5), 0.0, 1.0)
				d = q.distance_to(a + ab * s) - lerpf(w.ra, w.rb, s)
			BUS:
				var l := w.inv * q
				var h := w.r.y
				var x := Vector2(l.x, l.z).length() - lerpf(w.r.x, w.r.z, clampf(l.y / (2.0 * h) + 0.5, 0.0, 1.0)) + w.rond
				var y := absf(l.y) - h + w.rond
				d = minf(maxf(x, y), 0.0) + Vector2(maxf(x, 0.0), maxf(y, 0.0)).length() - w.rond
			DOOS:
				var o := (w.inv * q).abs() - w.r + Vector3(w.rond, w.rond, w.rond)
				d = minf(maxf(o.x, maxf(o.y, o.z)), 0.0) + o.max(Vector3.ZERO).length() - w.rond
			RING:
				var l := w.inv * q
				d = Vector2(Vector2(l.x, l.z).length() - w.r.x, l.y).length() - w.r.y
			_:
				var l := w.inv * q
				var x := w.plat(Vector2(l.x, l.y)) + w.rond
				var y := absf(l.z) - w.r.z + w.rond
				d = minf(maxf(x, y), 0.0) + Vector2(maxf(x, 0.0), maxf(y, 0.0)).length() - w.rond
		if w.g != g:
			if som < beste:
				beste = som
				_wie = wie
			g = w.g
			som = 1e9
			dicht = 1e9
			wie = null
			if w.weg: continue
			som = d
			dicht = d
			wie = w
			continue
		if w.weg:
			if -d > som:
				som = -d
				wie = w
				dicht = -d
			continue
		if d < dicht:
			dicht = d
			wie = w
		var k := w.vloei
		if k > 0.0:
			var o := maxf(k - absf(som - d), 0.0)
			som = minf(som, d) - o * o / (4.0 * k)
		else: som = minf(som, d)
	if som < beste:
		beste = som
		_wie = wie
	return beste

func plaat() -> Art.Plaat:
	if zweeft != 0.0: for w in vormen:
		w.m.y += zweeft
		w.a.y += zweeft
		w.b.y += zweeft
		w.inv = w.inv * Transform3D(Basis.IDENTITY, Vector3(0, -zweeft, 0))
	if zweeft != 0.0:
		for v in _vlek: v[0] = v[0] * Transform3D(Basis.IDENTITY, Vector3(0, -zweeft, 0))
		for o: Dictionary in _op: for s in ["q", "a", "b"]: if o.has(s): o[s] = o[s] + Vector3(0, zweeft, 0)
	var vs: Array[Vorm] = vormen.duplicate()
	var nr := {}
	for i in vs.size(): nr[vs[i]] = i
	vs.sort_custom(func(a: Vorm, b: Vorm) -> bool: return a.g < b.g if a.g != b.g else nr[a] < nr[b])
	var om := Rect2()
	var hoog := 0.0
	for i in vs.size():
		var c := pixel(vs[i].m)
		if vs[i].weg: continue
		var k := Rect2(c - Vector2.ONE * vs[i].s * maat, Vector2.ONE * vs[i].s * maat * 2.0)
		om = k if om.size == Vector2.ZERO else om.merge(k)
		hoog = maxf(hoog, vs[i].m.y + vs[i].s)
	for o: Dictionary in _op:
		for s in ["q", "a", "b"]: if o.has(s): om = om.expand(pixel(o[s]) - Vector2(6, 6)).expand(pixel(o[s]) + Vector2(6, 6))
	if schaduw:                                       # naar links en naar onderen
		om = om.expand(Vector2(om.position.x - hoog * 0.36 * maat, 0)).expand(Vector2(0, om.end.y + 4))
		if zweeft > 0.0: om = om.expand(Vector2(0, om.size.x * 0.25 + 2))
		for w in vs: if not w.weg and not w.los: om = om.merge(_valt(w))
	var x0 := floori(om.position.x) - 2
	var y0 := floori(om.position.y) - 2
	var b := ceili(om.end.x) - x0 + 2
	var h := ceili(om.end.y) - y0 + 2
	var n := b * h
	var gr := PackedInt32Array()
	gr.resize(n)
	gr.fill(-1)
	var diep := PackedFloat32Array()
	diep.resize(n)
	diep.fill(-9999.0)
	var kl := PackedColorArray()
	kl.resize(n)
	var rand := PackedColorArray()          # wat de omlijning wordt als hij hier tegenaan ligt
	rand.resize(n)
	var stree := PackedColorArray()
	stree.resize(n)
	const TEGEL := 6
	var licht := Vector3(0.50, 0.80, 0.18)
	var half_ := (licht.normalized() + D).normalized()
	for ty in range(0, h, TEGEL): for tx in range(0, b, TEGEL):
		var hier: Array[Vorm] = []
		var van := -9999.0
		var tot := 9999.0
		var tegel := Rect2(x0 + tx, y0 + ty, TEGEL, TEGEL)
		var tm := tegel.get_center()
		var vol := false
		for w in vs:
			if pixel(w.m).distance_to(tm) > w.s * maat + TEGEL * 0.75: continue
			hier.append(w)
			if w.weg: continue
			vol = true
			var t := w.m.dot(D)
			van = maxf(van, t + w.s)
			tot = minf(tot, t - w.s)
		if not vol: continue
		var vlug := 0.96                                           # een ei wordt benaderd: daar lopen we met kleinere stapjes heen
		for w in hier: if w.soort == BOL or w.vloei > 0.0:
			vlug = 0.72
			break
		for y in range(ty, mini(ty + TEGEL, h)): for x in range(tx, mini(tx + TEGEL, b)):
			var px := (x + x0 + 0.5) / maat
			var py := (y + y0 + 0.5) / maat
			var o := Vector3(px, -py * 0.8660254, py * 0.5)
			var t := van
			var eind := maxf(tot, (-0.3 - o.y) / D.y)
			var raak := false
			for _s in 90:
				if t < eind: break
				var d := _veld(hier, o + D * t)
				if d < 0.06:
					raak = true
					break
				t -= maxf(d * vlug, 0.08)
			if not raak: continue
			var q := o + D * t
			var w := _wie
			var i := y * b + x
			gr[i] = w.g
			diep[i] = t
			var d0 := _veld(hier, q)
			var nn := Vector3(_veld(hier, q + Vector3(0.35, 0, 0)) - d0, _veld(hier, q + Vector3(0, 0.35, 0)) - d0, _veld(hier, q + Vector3(0, 0, 0.35)) - d0).normalized()
			var plooi := 1.0 - clampf(_veld(hier, q + nn * 2.2) / 2.2, 0.0, 1.0)
			var rij := w.rij
			var toon := w.toon
			for f in _vlek: if f[4] == w.g and ((f[0] * q) / (f[1] as Vector3)).length_squared() <= 1.0:
				rij = f[2]
				toon = f[3]
			if w.verf.is_valid():
				var plek := w.inv * q if w.soort != STAF else q
				var u: Variant = w.verf.call(plek, Vector2i(x + x0, y + y0)) if w.verf.get_argument_count() > 1 else w.verf.call(plek)
				if u is bool:                                    # een gaatje: je kijkt er dwars doorheen, en er komt geen rand om. Langs de omtrek blijft het dicht
					if nn.dot(D) > 0.34:
						gr[i] = -2
						diep[i] = -9999.0
						continue
				elif u is int: toon += u
				elif u is Array:
					if u.size() == 2 and u[0] is Array:
						rij = u[0]
						toon = u[1]
					else: rij = u
			var l := nn.dot(licht) - maxf(plooi - 0.35, 0.0) * 0.8
			var stap := -2 if l > 0.90 else (-1 if l > 0.60 else (0 if l > 0.04 else (1 if l > -0.42 else 2)))
			if w.vlak: stap = 0
			var hoogst := rij.size() - 1
			kl[i] = rij[clampi(toon + stap, 0, hoogst)]
			if w.glans > 0.0 and nn.dot(half_) > (0.975 if w.glans < 2.0 else 0.955): kl[i] = rij[0] if w.glans < 2.0 else Color("#FFFDF6")
			rand[i] = (rij[clampi(toon + (1 if stap < 0 else 2), 0, hoogst)] as Color) * Color(0.66, 0.62, 0.68)
			stree[i] = rij[mini(toon + 3, hoogst)] if toon + 1 < hoogst else rand[i]
	# losse pixels weg, gaatjes dicht
	for y in range(1, h - 1): for x in range(1, b - 1):
		var i := y * b + x
		var tel := 0
		var buur := -1
		for j: int in [1, -1, b, -b]: if gr[i + j] >= 0:
			tel += 1
			buur = i + j
		if gr[i] >= 0 and tel <= 1 and gr[i + 1] != -2 and gr[i - 1] != -2 and gr[i + b] != -2 and gr[i - b] != -2: gr[i] = -1
		elif gr[i] == -1 and tel == 4:
			gr[i] = gr[buur]
			diep[i] = diep[buur]
			kl[i] = kl[buur]
			rand[i] = rand[buur]
			stree[i] = stree[buur]
	# waar iets voor langs gaat komt een lijntje
	if lijnen:
		var lijn_ := {}
		for y in range(1, h - 1): for x in range(1, b - 1):
			var i := y * b + x
			if gr[i] < 0: continue
			for j: int in [1, -1, b, -b]:
				if gr[i + j] < 0: continue
				var v := diep[i + j] - diep[i]
				if (gr[i + j] != gr[i] and v > 1.3) or v > 5.0: lijn_[Vector2i(x, y)] = true
		_zeef(lijn_, 4)
		for q: Vector2i in lijn_: kl[q.y * b + q.x] = stree[q.y * b + q.x]
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for y in h: for x in b:
		var i := y * b + x
		if gr[i] >= 0: img.set_pixel(x, y, Color(kl[i], 1.0))
		elif gr[i] == -1:
			for j: Array in [[0, 1], [0, -1], [1, 0], [-1, 0]]:
				var nx: int = x + j[0]
				var ny: int = y + j[1]
				if nx < 0 or ny < 0 or nx >= b or ny >= h or gr[ny * b + nx] < 0: continue
				img.set_pixel(x, y, Color(rand[ny * b + nx], 1.0))
				break
	_losse(img, x0, y0, diep, b)
	if schaduw: _schaduw(img, vs, x0, y0, hoog)
	var uit := img.get_used_rect()
	if uit.size.x == 0: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	return Art.Plaat.new(img.get_region(uit), x0 + uit.position.x, y0 + uit.position.y)

## Waar op het beeld de schaduw van een vorm kan vallen.
func _valt(w: Vorm) -> Rect2:
	var zon := ZON.normalized()
	var g := w.m - zon * (w.m.y / zon.y)
	var r := w.s * 1.12 + 3.0
	return Rect2((g.x - r) * maat, (g.z * 0.5 - r * 0.56) * maat, r * 2.0 * maat, r * 1.12 * maat)

## De schaduw op de vloer, per tegel: alleen de vormen waarvan de schaduw daar kan vallen doen mee.
func _schaduw(img: Image, vs: Array[Vorm], x0: int, y0: int, hoog: float) -> void:
	var zon := ZON.normalized()
	var wie: Array[Vorm] = []
	var waar: Array[Rect2] = []
	var om := Rect2()
	for w in vs:
		if w.los: continue
		var k := _valt(w)
		k.position -= Vector2(x0, y0)
		wie.append(w)
		waar.append(k)
		if not w.weg: om = k if om.size == Vector2.ZERO else om.merge(k)
	var b := img.get_width()
	var h := img.get_height()
	const TEGEL := 8
	for ty in range(maxi(0, floori(om.position.y)), mini(h, ceili(om.end.y)), TEGEL): for tx in range(maxi(0, floori(om.position.x)), mini(b, ceili(om.end.x)), TEGEL):
		var hier: Array[Vorm] = []
		var vol := false
		var tegel := Rect2(tx, ty, TEGEL, TEGEL)
		for i in wie.size(): if waar[i].intersects(tegel):
			hier.append(wie[i])
			vol = vol or not wie[i].weg
		if not vol: continue
		for y in range(ty, mini(ty + TEGEL, h)): for x in range(tx, mini(tx + TEGEL, b)):
			if img.get_pixel(x, y).a > 0.0: continue
			var q := Vector3((x + x0 + 0.5) / maat, 0.0, (y + y0 + 0.5) / maat * 2.0)          # op de vloer
			var licht := 1.0
			var t := 0.6
			for _s in 120:                                   # een straal die vlak langs een vorm loopt neemt veel kleine stapjes
				var d := _veld(hier, q + zon * t)
				licht = minf(licht, 0.5 + 0.5 * d / (0.9 + t * 0.05))
				if licht <= 0.1: break
				t += maxf(0.5, d * 0.8)
				if t > hoog * 1.1 + 4.0: break
			if licht < 0.45: img.set_pixel(x, y, SCHADUW)
			elif licht < 0.92: img.set_pixel(x, y, SCHADUW_ZACHT)

func _losse(img: Image, x0: int, y0: int, diep: PackedFloat32Array, b: int) -> void:
	for o: Dictionary in _op:
		if o["wat"] == "pix":
			var m := pixel(o["q"]) + (o.get("px", Vector2.ZERO) as Vector2)
			var d := (o["q"] as Vector3).dot(D)
			var rijen: Array = o["rijen"]
			for j in rijen.size():
				var r: String = rijen[j]
				for i in r.length():
					if r[i] == "." or r[i] == " ": continue
					var x := floori(m.x) - x0 + i - r.length() / 2
					var y := floori(m.y) - y0 + j - rijen.size() / 2
					if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height(): continue
					if not o["los"] and (diep[y * b + x] < -9000.0 or diep[y * b + x] > d + 4.0): continue
					img.set_pixel(x, y, o["eigen"].get(r[i], Palet.LETTERS.get(r[i], Color.MAGENTA)))
		else:
			var p := pixel(o["a"])
			var q := pixel(o["b"])
			var da := (o["a"] as Vector3).dot(D)
			var db := (o["b"] as Vector3).dot(D)
			var n := maxi(1, ceili(maxf(absf(q.x - p.x), absf(q.y - p.y))))
			for i in n + 1:
				var w := p.lerp(q, float(i) / n)
				var x := floori(w.x) - x0
				var y := floori(w.y) - y0
				if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height(): continue
				if o["achter"] and img.get_pixel(x, y).a > 0.0: continue
				if diep[y * b + x] > lerpf(da, db, float(i) / n) + 1.5: continue
				img.set_pixel(x, y, o["k"])

static func _zeef(lijn_: Dictionary, min_: int) -> void:
	var gezien := {}
	for q: Vector2i in lijn_.keys():
		if gezien.has(q): continue
		var rijtje: Array[Vector2i] = [q]
		gezien[q] = true
		var i := 0
		while i < rijtje.size():
			for x in range(-1, 2): for y in range(-1, 2):
				var o := rijtje[i] + Vector2i(x, y)
				if lijn_.has(o) and not gezien.has(o):
					gezien[o] = true
					rijtje.append(o)
			i += 1
		if rijtje.size() < min_: for o in rijtje: lijn_.erase(o)
