# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De tas van Tenzij: veertig dingen die je naar je figuur sleept, in beeld/tas7.png + .json. `bak.sh tas7`.
## Er zijn nog twee vellen, met hetzelfde gereedschap en dezelfde namen: tas7b.gd (wat de straatborden nog vragen) en tas7c.gd (de kleine dingen uit de verhalen). Wat op straat staat zit in straat7.gd, en wat je leest of van dichtbij ziet in tenzij_spul.gd en tenzij_deur.gd; per hoofdstukje staat alles in productie/gaten-tenzij.md.
##   <naam>          zoals het op de grond staat of ligt. (0, 0) = het midden van waar het de grond raakt
##   <naam>#boven    zoals het eruitziet als iemand het boven zijn hoofd houdt. (0, 0) = de bovenkant van dat hoofd: teken het daar, over het dier heen
##   <naam>#tas      hetzelfde als <naam>, klein: hoogstens 32 x 32, voor een vakje van de tas. (0, 0) = middenonder
##   <naam>#boven2   bij wat leeft of drupt (`BEWEEGT`): om en om met #boven, een halve tel per beeldje. De hond kijkt om zich heen, de vis druipt, de bel luidt, de vlam flakkert, de kaas smelt
## In tas7.json staat bij `anker` waar een poot het vasthoudt: {"koekenpan": {"hand": [x, y]}}, in kunstpixels vanaf (0, 0) van het gewone beeldje.
##
## Hoe het werkt: een ding is een rij gladde vormen in een `Vat`, in de maat van de plekken (x naar rechtsonder, y omhoog, z naar linksonder; pixel = (x - z) * 2, x + z - 2y).
## Per beeldpunt wordt gekeken welke vorm je daar ziet, met het licht en de omlijning van de dieren (kern/dier_rond.gd), maar elke tint komt uit een rij van acht (`STOF`):
## zo passen tachtig platen samen in 256 kleuren. Vormen met dezelfde groep `g` horen bij elkaar (`vloei` = hoe zacht ze overlopen); tussen twee groepen komt een lijntje.
## Vlug kijken: TAS7=koekenpan,vis BAK_UIT=<map> ./bak.sh tas7 bakt alleen die twee.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")

# ------------------------------------------------------------------------------------------ stof

enum {MAT, GLANS, METAAL, LICHT}

## naam: [kleur, soort]. De rij eromheen rekent `Stof` uit: in het licht geler, in de schaduw blauwer.
const STOF := {
	"wit": ["#EFE8E2", MAT], "papier": ["#F4E3C2", MAT], "room": ["#FBF0DC", GLANS],
	"staal": ["#C2CBD9", METAAL], "ijzer": ["#5C6180", METAAL], "goud": ["#EDB84C", METAAL], "koper": ["#DB8455", METAAL],
	"hout": ["#CC9C68", MAT], "hout_d": ["#8F664A", MAT],
	"rood": ["#D65C58", GLANS], "stof_r": ["#CF5B59", MAT], "oranje": ["#EC9650", GLANS], "geel": ["#F8CD5A", GLANS], "roze": ["#EFA2B2", MAT],
	"groen": ["#83BB74", MAT], "groen_d": ["#4F9070", MAT], "mint": ["#74BFAC", GLANS],
	"blauw": ["#78ADDD", MAT], "blauw_d": ["#4C73B0", MAT], "paars": ["#8E7BBF", MAT], "nacht": ["#565079", GLANS],
	"bruin": ["#B9794F", MAT], "steen": ["#A7A1B1", MAT], "water": ["#7CC3E0", GLANS], "glas": ["#BCDDE4", GLANS], "deeg": ["#EDBF80", MAT], "korst": ["#E59A45", GLANS],
	"licht": ["#FFDF8C", LICHT], "oog": ["#4A3F47", GLANS],
}

class Stof extends RefCounted:
	var rij := PackedInt32Array()          ## acht tinten, van glans (0) naar diepe schaduw (7); 3 = de kleur zelf
	var rand := PackedInt32Array()         ## de omlijning: aan de lichte kant, en aan de donkere
	var soort := 0
	func _init(k: Color, s: int) -> void:
		soort = s
		var wit := Color("#FFFBF0")
		var schaduw := Vector3(0.905, 0.872, 0.925)
		var kl: Array[Color] = []
		for f: float in [0.66, 0.38, 0.17, 0.0]: kl.append(k.lerp(wit, f))
		for i in range(1, 5): kl.append(Color(k.r * pow(schaduw.x, i * 1.12), k.g * pow(schaduw.y, i * 1.12), k.b * pow(schaduw.z, i * 1.12)))
		if s == LICHT: kl = [Color("#FFF8D8"), Color("#FFF1C0"), Color("#FFEBAA"), Color("#FFE49A"), Color("#FFD27A"), Color("#FFBF66"), Color("#FFAE54"), Color("#E88F4C")]
		for c in kl: rij.append(Art.rgb(c))
		rand = PackedInt32Array([Art.rgb(kl[2] * 0.58), Art.rgb(kl[5] * 0.56)])

	static var alle := {}
	static func haal(naam: String) -> Stof:
		if not alle.has(naam): alle[naam] = Stof.new(Color(STOF[naam][0]), STOF[naam][1])
		return alle[naam]

# ------------------------------------------------------------------------------------------ vormen

enum {BOL, STAF, BUS, DOOS, RING, DRAAI, PLAAT, DRAAD, EIGEN}

class Vorm extends RefCounted:
	var s := 0
	var inv := Transform3D.IDENTITY
	var a := Vector3.ZERO
	var ab := Vector3.ZERO
	var l2 := 1.0
	var ra := 1.0
	var rb := 1.0
	var r := Vector3.ONE
	var rond := 0.0
	var half := 1.0
	var p := PackedVector2Array()
	var q3 := PackedVector3Array()
	var f := Callable()
	var g := 0
	var vloei := 0.0
	var weg := false
	var st: Stof
	var toon := 0
	var kl := Callable()               ## (plek in het stelsel van de vorm, n) -> null, een verschil in toon (int), of [stof, toon] met 3 = gewoon
	var m := Vector3.ZERO
	var straal := 1.0
	var vlak := Rect2()
	var top := 0.0                     ## hoogste en laagste punt
	var voet := 0.0
	var zacht := 1.0                   ## onder de 1: minder verschil tussen licht en schaduw, voor iets groots en ronds

	## Hoe ver een punt van deze vorm is (ongeveer); binnen is het min. Is hij ver weg, dan is de bol eromheen genoeg: dat scheelt de helft van de tijd.
	func af(q: Vector3) -> float:
		if s >= DRAAI and not weg:
			var ver := q.distance_to(m) - straal
			if ver > 2.0: return ver
		match s:
			BOL:
				var l := inv * q
				var n := l / r
				var k := n.length()
				return k * (k - 1.0) / maxf((n / r).length(), 1e-5)
			STAF:
				var t := clampf((q - a).dot(ab) / l2, 0.0, 1.0)
				return q.distance_to(a + ab * t) - lerpf(ra, rb, t)
			BUS:
				var l := inv * q
				var o := Vector2(Vector2(l.x, l.z).length() - lerpf(ra, rb, clampf(l.y / (2.0 * half) + 0.5, 0.0, 1.0)) + rond, absf(l.y) - half + rond)
				return minf(maxf(o.x, o.y), 0.0) + Vector2(maxf(o.x, 0.0), maxf(o.y, 0.0)).length() - rond
			DOOS:
				var o := (inv * q).abs() - r + Vector3(rond, rond, rond)
				return minf(maxf(o.x, maxf(o.y, o.z)), 0.0) + o.max(Vector3.ZERO).length() - rond
			RING:
				var l := inv * q
				return Vector2(Vector2(l.x, l.z).length() - ra, l.y).length() - rb
			DRAAI:
				var l := inv * q
				return _veelhoek(Vector2(Vector2(l.x, l.z).length(), l.y)) - rond
			PLAAT:
				var l := inv * q
				var o := Vector2(_veelhoek(Vector2(l.x, l.y)), absf(l.z) - half)
				return minf(maxf(o.x, o.y), 0.0) + Vector2(maxf(o.x, 0.0), maxf(o.y, 0.0)).length() - rond
			DRAAD:
				var d := 1e9
				for i in q3.size() - 1:
					var e := q3[i + 1] - q3[i]
					d = minf(d, (q - q3[i] - e * clampf((q - q3[i]).dot(e) / maxf(e.length_squared(), 1e-5), 0.0, 1.0)).length_squared())
				return sqrt(d) - ra
		return f.call(inv * q)

	func _veelhoek(q: Vector2) -> float:
		var n := p.size()
		var d := (q - p[0]).length_squared()
		var t := 1.0
		var j := n - 1
		for i in n:
			var e := p[j] - p[i]
			var w := q - p[i]
			d = minf(d, (w - e * clampf(w.dot(e) / maxf(e.length_squared(), 1e-6), 0.0, 1.0)).length_squared())
			var c1 := q.y >= p[i].y
			var c2 := q.y < p[j].y
			var c3 := e.x * w.y > e.y * w.x
			if (c1 and c2 and c3) or not (c1 or c2 or c3): t = -t
			j = i
		return t * sqrt(d)

## Een punt (x, y, z) met daarop een klein plaatje: een oog, een spijker, een druppel.
class Stempel extends RefCounted:
	var q := Vector3.ZERO
	var rijen: Array = []
	var kl := {}
	var vrij := false                      ## ook naast het ding, en over alles heen
	var rand := true                       ## met een omlijning
	var schuif := Vector2i.ZERO
	var diep := 1.0                        ## zo ver mag er iets voor zitten
	var klein: Array = []                  ## wat er in het kleine plaatje voor in de plaats komt (een oog houdt zijn glimpje)

const LICHT_VAN := Vector3(0.52, 0.72, -0.58)
const GLIM := Vector3(0.647, 0.762, 0.018)      ## hier glimt iets: midden tussen het licht en de kijker

class Vat extends RefCounted:
	var vormen: Array[Vorm] = []
	var vlekken: Array = []                ## [inv, maat, groep, stof, toon]
	var stempels: Array[Stempel] = []
	var groepen := {}
	var T := Transform3D.IDENTITY          ## alles hierna staat ten opzichte van dit stelsel
	var maat := 1.0
	var maal := 1.0                        ## onder de 1 voor het kleine plaatje in de tas: alles wordt opnieuw getekend, niet gekrompen
	var dun := false                       ## een ding van dunne lijnen: losse pixels blijven staan
	var tel := 0                           ## 1 = de tweede tel boven je hoofd (#boven2), voor wat beweegt
	var hand := Vector3(0, 8, 0)           ## hier houdt een poot het vast
	var _wie := -1

	func _erbij(w: Vorm, k: Variant, g: String, o: Dictionary) -> Vorm:
		if not groepen.has(g): groepen[g] = groepen.size()
		w.g = groepen[g]
		w.st = Stof.haal(k) if k is String and k != "" else null
		w.toon = o.get("toon", 0)
		w.vloei = o.get("vloei", 0.0)
		w.weg = o.get("weg", false)
		w.zacht = o.get("zacht", 1.0)
		w.kl = o.get("kl", Callable())
		w.straal += w.vloei * 0.3
		if o.has("rek"): w.straal *= maxf(o["rek"].x, maxf(o["rek"].y, o["rek"].z))
		vormen.append(w)
		return w

	func _t(m: Vector3, o: Dictionary) -> Transform3D:
		var b: Basis = o["as"] if o.has("as") else Basis.from_euler(o.get("hoek", Vector3.ZERO))
		if o.has("rek"): b = b * Basis.from_scale(o["rek"])      # uitgerekt langs zijn eigen assen; nooit onder de 1, anders klopt de afstand niet meer
		return T * Transform3D(b, m)

	func bol(m: Vector3, r: Vector3, k: String, g: String, o := {}) -> Vorm:
		var w := Vorm.new()
		w.s = BOL
		var t := _t(m, o)
		w.inv = t.affine_inverse()
		w.r = r
		w.m = t.origin
		w.straal = maxf(r.x, maxf(r.y, r.z))
		return _erbij(w, k, g, o)

	func staf(a: Vector3, b: Vector3, ra: float, rb: float, k: String, g: String, o := {}) -> Vorm:
		var w := Vorm.new()
		w.s = STAF
		w.a = T * a
		w.ab = T * b - w.a
		w.l2 = maxf(w.ab.length_squared(), 1e-5)
		w.ra = ra
		w.rb = rb
		w.inv = T.affine_inverse()
		w.m = w.a + w.ab * 0.5
		w.straal = w.ab.length() * 0.5 + maxf(ra, rb)
		return _erbij(w, k, g, o)

	## Een schijf, bus of kegel rechtop: half = halve hoogte, ro en rb = straal onder en boven.
	func bus(m: Vector3, half: float, ro: float, rb: float, k: String, g: String, o := {}) -> Vorm:
		var w := Vorm.new()
		w.s = BUS
		var t := _t(m, o)
		w.inv = t.affine_inverse()
		w.half = half
		w.ra = ro
		w.rb = rb
		w.rond = o.get("rond", 0.25)
		w.m = t.origin
		w.straal = Vector2(half, maxf(ro, rb)).length()
		return _erbij(w, k, g, o)

	func doos(m: Vector3, r: Vector3, k: String, g: String, o := {}) -> Vorm:
		var w := Vorm.new()
		w.s = DOOS
		var t := _t(m, o)
		w.inv = t.affine_inverse()
		w.r = r
		w.rond = o.get("rond", 0.3)
		w.m = t.origin
		w.straal = r.length()
		return _erbij(w, k, g, o)

	## Een ring om de y-as: straal tot het hart, en de dikte.
	func ring(m: Vector3, straal: float, dik: float, k: String, g: String, o := {}) -> Vorm:
		var w := Vorm.new()
		w.s = RING
		var t := _t(m, o)
		w.inv = t.affine_inverse()
		w.ra = straal
		w.rb = dik
		w.m = t.origin
		w.straal = straal + dik
		return _erbij(w, k, g, o)

	## Wat je op een draaibank maakt: een omtrek [straal, hoogte], rond de y-as gedraaid.
	func draai(m: Vector3, omtrek: Array, k: String, g: String, o := {}) -> Vorm:
		var w := Vorm.new()
		w.s = DRAAI
		var t := _t(m, o)
		w.inv = t.affine_inverse()
		w.rond = o.get("rond", 0.12)
		var lo := 1e9
		var hi := -1e9
		var r := 0.0
		for q: Array in omtrek:
			w.p.append(Vector2(q[0], q[1]))
			lo = minf(lo, q[1])
			hi = maxf(hi, q[1])
			r = maxf(r, q[0])
		w.m = t * Vector3(0, (lo + hi) * 0.5, 0)
		w.straal = Vector2((hi - lo) * 0.5, r).length() + w.rond
		return _erbij(w, k, g, o)

	## Een platte vorm uit een omtrek in x en y, met een halve dikte langs z.
	func plaat(m: Vector3, omtrek: Array, half: float, k: String, g: String, o := {}) -> Vorm:
		var w := Vorm.new()
		w.s = PLAAT
		var t := _t(m, o)
		w.inv = t.affine_inverse()
		w.half = half
		w.rond = o.get("rond", 0.12)
		var d := Rect2(omtrek[0][0], omtrek[0][1], 0, 0)
		for q: Array in omtrek:
			w.p.append(Vector2(q[0], q[1]))
			d = d.expand(Vector2(q[0], q[1]))
		w.m = t * Vector3(d.get_center().x, d.get_center().y, 0)
		w.straal = Vector2(d.size.length() * 0.5, half).length() + w.rond
		return _erbij(w, k, g, o)

	## Een draad of buis door punten; met `vloeiend` door de punten heen gebogen.
	func draad(punten: Array, r: float, k: String, g: String, o := {}) -> Vorm:
		var w := Vorm.new()
		w.s = DRAAD
		w.ra = r
		w.inv = T.affine_inverse()
		var n := punten.size()
		if o.get("vloeiend", true) and n > 2:
			for i in n - 1:
				var p0: Vector3 = punten[maxi(i - 1, 0)]
				var p1: Vector3 = punten[i]
				var p2: Vector3 = punten[i + 1]
				var p3: Vector3 = punten[mini(i + 2, n - 1)]
				for j in 5: w.q3.append(T * p1.cubic_interpolate(p2, p0, p3, j / 5.0))
			w.q3.append(T * (punten[n - 1] as Vector3))
		else: for q: Vector3 in punten: w.q3.append(T * q)
		var d := AABB(w.q3[0], Vector3.ZERO)
		for q in w.q3: d = d.expand(q)
		w.m = d.get_center()
		w.straal = d.size.length() * 0.5 + r
		return _erbij(w, k, g, o)

	## Een eigen afstand: f(plek) in het stelsel van de vorm; `straal` is de bol eromheen.
	func eigen(m: Vector3, f: Callable, straal: float, k: String, g: String, o := {}) -> Vorm:
		var w := Vorm.new()
		w.s = EIGEN
		var t := _t(m, o)
		w.inv = t.affine_inverse()
		w.f = f
		w.m = t.origin
		w.straal = straal
		return _erbij(w, k, g, o)

	## Kleurt van een groep wat in dit ei valt.
	func vlek(m: Vector3, r: Vector3, k: String, g: String, toon := 0, hoek := Vector3.ZERO) -> void:
		vlekken.append([(T * Transform3D(Basis.from_euler(hoek), m)).affine_inverse(), r, groepen.get(g, -1), Stof.haal(k) if k != "" else null, toon])

	## Een klein plaatje uit letters op een punt. kl: letter -> Color, of [stof, toon].
	func stempel(q: Vector3, rijen: Array, kl: Dictionary, o := {}) -> void:
		var s := Stempel.new()
		s.q = T * q
		s.rijen = rijen
		for l: String in kl: s.kl[l] = Art.rgb(kl[l]) if kl[l] is Color else Stof.haal(kl[l][0]).rij[kl[l][1]]
		s.vrij = o.get("vrij", false)
		s.rand = o.get("rand", true)
		s.schuif = o.get("schuif", Vector2i.ZERO)
		s.diep = o.get("diep", 1.0)
		s.klein = o.get("klein", [])
		stempels.append(s)

	## Draait alles wat er staat om de kijkrichting: op het scherm een draai van `graden` tegen de klok in.
	func kantel(graden: float) -> void:
		var g := Transform3D(Basis(Vector3(1, 1, 1).normalized(), deg_to_rad(graden)), Vector3.ZERO)
		var terug := g.affine_inverse()
		for w in vormen:
			w.inv = w.inv * terug
			w.a = g * w.a
			w.ab = g * w.ab
			w.m = g * w.m
			for i in w.q3.size(): w.q3[i] = g * w.q3[i]
		for v: Array in vlekken: v[0] = (v[0] as Transform3D) * terug
		for s in stempels: s.q = g * s.q

	func naar(q: Vector3) -> Vector2: return Vector2((q.x - q.z) * 2.0, q.x + q.z - 2.0 * q.y) * maat * maal

	func veld(vs: Array[Vorm], q: Vector3) -> float:
		var beste := 1e9
		var som := 1e9
		var groep := -1
		var dicht := 1e9
		var w_ := -1
		for i in vs.size():
			var w := vs[i]
			var d := w.af(q)
			if w.g != groep:
				if som < beste:
					beste = som
					_wie = w_
				groep = w.g
				som = 1e9
				dicht = 1e9
				w_ = -1
			if w.weg:
				if -d > som:
					som = -d
					if w.st != null: w_ = i
				continue
			if d < dicht:
				dicht = d
				w_ = i
			if w.vloei > 0.0 and som < 1e8:
				var o := maxf(w.vloei - absf(som - d), 0.0)
				som = minf(som, d) - o * o / (4.0 * w.vloei)
			else: som = minf(som, d)
		if som < beste:
			beste = som
			_wie = w_
		return beste

	static func trap(st: Stof, n: Vector3, plooi: float, zacht := 1.0) -> int:
		var l := (n.dot(LICHT_VAN) - maxf(plooi - 0.35, 0.0) * 0.8) * zacht + (1.0 - zacht) * 0.25
		match st.soort:
			LICHT: return 2 if l > 0.3 else (3 if l > -0.3 else 4)
			METAAL:
				if n.dot(GLIM) > 0.975: return 0
				if l > 0.86: return 1
				if l > 0.60: return 2
				if l > 0.42: return 3
				if l > 0.27: return 1 if absf(n.y) < 0.34 else 3        # alleen op wat rechtop staat: een bol wordt er hoekig van
				if l > 0.10: return 3
				if l > -0.14: return 4
				if l > -0.42: return 5
				if l > -0.62: return 6
				return 5
			GLANS: if n.dot(GLIM) > 0.978: return 0
		if l > 0.84: return 1
		if l > 0.56: return 2
		if l > 0.12: return 3
		if l > -0.28: return 4
		if l > -0.70: return 5
		return 6

	func klaar() -> Art.Plaat:
		var maat_ := maat * maal
		var minst := 0.29 / maat_                              # een draad blijft minstens een pixel breed
		for w in vormen:
			if w.s == DRAAD: w.ra = maxf(w.ra, minst)
			elif w.s == RING: w.rb = maxf(w.rb, minst)
			elif w.s == STAF:
				w.ra = maxf(w.ra, minst)
				w.rb = maxf(w.rb, minst)
		if maal < 1.0: for s in stempels: _klein(s)
		var doos := Rect2()
		var eerste := true
		var hoog := -1e9
		var laag := 1e9
		for w in vormen:
			var c := naar(w.m)
			w.vlak = Rect2(c.x - (w.straal * 2.84) * maat_ - 1.0, c.y - (w.straal * 2.46) * maat_ - 1.0, w.straal * 5.68 * maat_ + 2.0, w.straal * 4.92 * maat_ + 2.0)
			w.top = w.m.y + w.straal
			w.voet = w.m.y - w.straal
			if w.s == STAF or w.s == DRAAD:                  # lang en dun: een kader om de punten is veel kleiner dan een bol
				var punten := w.q3 if w.s == DRAAD else PackedVector3Array([w.a, w.a + w.ab])
				var dik := (w.ra if w.s == DRAAD else maxf(w.ra, w.rb)) + w.vloei * 0.3
				var k := Rect2(naar(punten[0]), Vector2.ZERO)
				w.top = -1e9
				w.voet = 1e9
				for q in punten:
					k = k.expand(naar(q))
					w.top = maxf(w.top, q.y + dik)
					w.voet = minf(w.voet, q.y - dik)
				w.vlak = k.grow_individual(dik * 2.84 * maat_ + 1.0, dik * 2.46 * maat_ + 1.0, dik * 2.84 * maat_ + 1.0, dik * 2.46 * maat_ + 1.0)
			if w.weg: continue
			doos = w.vlak if eerste else doos.merge(w.vlak)
			eerste = false
		for s in stempels:
			var c := naar(s.q) + Vector2(s.schuif)
			doos = doos.merge(Rect2(c - Vector2(10, 10), Vector2(20, 20)))
		var x0 := floori(doos.position.x) - 2
		var y0 := floori(doos.position.y) - 2
		var b := ceili(doos.end.x) - x0 + 2
		var h := ceili(doos.end.y) - y0 + 2
		var wie := []
		wie.resize(b * h)
		var gr := PackedInt32Array()
		gr.resize(b * h)
		gr.fill(-1)
		var toon := PackedInt32Array()
		toon.resize(b * h)
		var diep := PackedFloat32Array()
		diep.resize(b * h)
		diep.fill(-999.0)
		const TEGEL := 5
		for ty in range(0, h, TEGEL):
			for tx in range(0, b, TEGEL):
				var hier: Array[Vorm] = []
				var van := -1e9
				var tot := 1e9
				var tegel := Rect2(x0 + tx, y0 + ty, TEGEL, TEGEL)
				var vol := false
				for w in vormen:
					if not tegel.intersects(w.vlak): continue
					hier.append(w)
					if w.weg: continue
					vol = true
					van = maxf(van, w.top)
					tot = minf(tot, w.voet)
				if not vol: continue
				hier.sort_custom(func(p: Vorm, q: Vorm) -> bool: return p.g < q.g if p.g != q.g else (not p.weg and q.weg))
				for y in range(ty, mini(ty + TEGEL, h)):
					for x in range(tx, mini(tx + TEGEL, b)):
						var u := (x + x0 + 0.5) / (2.0 * maat_)
						var i := (y + y0 + 0.5) / maat_
						var o := Vector3((i + u) * 0.5, 0.0, (i - u) * 0.5)
						var t := van
						var raak := false
						for _s in 140:
							var d := veld(hier, o + Vector3(t, t, t))
							if d < 0.03:
								raak = true
								break
							t -= maxf(d * 0.52, 0.02)
							if t < tot: break
						if not raak or _wie < 0: continue
						var q := o + Vector3(t, t, t)
						var w := hier[_wie]
						var j := y * b + x
						var d0 := veld(hier, q)
						const E := 0.14
						var n := Vector3(veld(hier, q + Vector3(E, 0, 0)) - d0, veld(hier, q + Vector3(0, E, 0)) - d0, veld(hier, q + Vector3(0, 0, E)) - d0).normalized()
						var plooi := 1.0 - clampf(veld(hier, q + n * 1.5) / 1.5, 0.0, 1.0)
						var st := w.st
						var tt := w.toon
						if w.kl.is_valid():
							var r: Variant = w.kl.call(w.inv * q, n)
							if r is int: tt += r
							elif r is Array:
								st = Stof.haal(r[0])
								tt = int(r[1]) - 3
						for v: Array in vlekken:
							if v[2] == w.g and ((v[0] * q) / (v[1] as Vector3)).length_squared() <= 1.0:
								if v[3] != null: st = v[3]
								tt = v[4]
						if st == null: continue
						var tr := trap(st, n, plooi, w.zacht)
						wie[j] = st
						gr[j] = w.g
						toon[j] = clampi(tr + tt, 0, 7)
						diep[j] = (q.x + q.y + q.z) / 3.0
		_netjes(wie, gr, toon, diep, b, h, dun)
		# lijntjes waar het ene deel voor het andere langs gaat
		var lijn := {}
		for y in range(1, h - 1):
			for x in range(1, b - 1):
				var i := y * b + x
				if gr[i] < 0: continue
				for o: int in [1, -1, b, -b]:
					if gr[i + o] >= 0 and gr[i + o] != gr[i] and diep[i + o] - diep[i] > 0.28: lijn[i] = true
		var px := PackedInt32Array()
		px.resize(b * h)
		px.fill(-1)
		var rand := PackedInt32Array()
		rand.resize(b * h)
		rand.fill(-1)
		for i in b * h:
			if gr[i] < 0: continue
			var st: Stof = wie[i]
			px[i] = st.rij[mini(toon[i] + 3, 7) if lijn.has(i) and st.soort != LICHT else toon[i]]
			rand[i] = st.rand[0 if toon[i] <= 3 else 1]
		for s in stempels:
			var c := naar(s.q)
			var m := Vector2i(floori(c.x), floori(c.y)) + s.schuif - Vector2i(x0, y0)
			var dq := (s.q.x + s.q.y + s.q.z) / 3.0
			for j in s.rijen.size():
				var rij: String = s.rijen[j]
				for i in rij.length():
					if rij[i] == "." or rij[i] == " ": continue
					var x := m.x + i - rij.length() / 2
					var y := m.y + j - s.rijen.size() / 2
					if x < 1 or y < 1 or x >= b - 1 or y >= h - 1: continue
					var k := y * b + x
					if not s.vrij and (gr[k] < 0 or diep[k] > dq + s.diep): continue
					if rij[i] == "-":                 # een gaatje
						px[k] = -1
						rand[k] = -1
						continue
					px[k] = s.kl[rij[i]]
					if s.vrij: rand[k] = Art._donker(px[k], 0.58) if s.rand else -1
		var data := PackedByteArray()
		data.resize(b * h * 4)
		for y in h:
			for x in b:
				var i := y * b + x
				var c := px[i]
				if c < 0:
					if y + 1 < h and rand[i + b] >= 0: c = rand[i + b]
					elif y > 0 and rand[i - b] >= 0: c = rand[i - b]
					elif x + 1 < b and rand[i + 1] >= 0: c = rand[i + 1]
					elif x > 0 and rand[i - 1] >= 0: c = rand[i - 1]
					else: continue
				data[i * 4] = c >> 16 & 255
				data[i * 4 + 1] = c >> 8 & 255
				data[i * 4 + 2] = c & 255
				data[i * 4 + 3] = 255
		vormen.clear()                                     # een kleurregel kan het vat zelf vasthouden; zo komt alles weer vrij
		var img := Image.create_from_data(b, h, false, Image.FORMAT_RGBA8, data)
		var uit := img.get_used_rect()
		if uit.size.x == 0: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
		return Art.Plaat.new(img.get_region(uit), x0 + uit.position.x, y0 + uit.position.y)

	## Een stempel voor het kleine plaatje: minder pixels, en even ver weg naar verhouding.
	func _klein(s: Stempel) -> void:
		s.schuif = Vector2i((Vector2(s.schuif) * maal).round())
		if not s.klein.is_empty():
			s.rijen = s.klein
			return
		var h := maxi(1, roundi(s.rijen.size() * maal))
		var b := 0
		for r: String in s.rijen: b = maxi(b, r.length())
		var bn := maxi(1, roundi(b * maal))
		var uit: Array = []
		for y in h:
			var r := ""
			for x in bn: r += (s.rijen[int((y + 0.5) * s.rijen.size() / h)] as String).rpad(b, ".")[int((x + 0.5) * b / bn)]
			uit.append(r)
		s.rijen = uit

	## Uitstekende pixels gaan weg, gaatjes van een pixel gaan dicht. Bij iets van dunne draden alleen een bultje op een rand: een draad is zelf maar een pixel breed.
	static func _netjes(wie: Array, gr: PackedInt32Array, toon: PackedInt32Array, diep: PackedFloat32Array, b: int, h: int, dun_: bool) -> void:
		for y in range(1, h - 1):
			for x in range(1, b - 1):
				var j := y * b + x
				var buur := -1
				var tel := 0
				for o: int in [1, -1, b, -b]:
					if gr[j + o] >= 0:
						tel += 1
						buur = j + o
				if dun_ and (gr[j] < 0 or tel != 1 or int(gr[j - b - 1] >= 0) + int(gr[j - b + 1] >= 0) + int(gr[j + b - 1] >= 0) + int(gr[j + b + 1] >= 0) < 2): continue
				if gr[j] >= 0 and tel <= 1:
					gr[j] = -1
					diep[j] = -999.0
				elif gr[j] < 0 and tel == 4:
					gr[j] = gr[buur]
					wie[j] = wie[buur]
					toon[j] = toon[buur]
					diep[j] = diep[buur]

# ------------------------------------------------------------------------------------------ hulp

const RECHTS := Vector3(0.7071, 0, -0.7071)      ## op het scherm precies naar rechts: 2,83 pixel per maat
const VOOR := Vector3(0.7071, 0, 0.7071)         ## naar je toe: 1,41 pixel omlaag per maat

## Een stelsel met x langs `x` en z zo veel mogelijk langs `z`.
static func stel(m: Vector3, x: Vector3, z: Vector3) -> Transform3D:
	x = x.normalized()
	z = (z - x * z.dot(x)).normalized()
	return Transform3D(Basis(x, z.cross(x), z), m)

## Plat op de grond, met x in de richting `hoek` (graden): -45 = naar rechts, 0 = rechtsonder, -90 = rechtsboven. y wijst van je af, z omhoog; `op` tilt de achterkant naar je toe.
static func plat(m: Vector3, hoek: float, op := 0.0) -> Transform3D:
	var a := deg_to_rad(hoek)
	return stel(m, Vector3(cos(a), 0, sin(a)), Vector3(op, 1.0, op))

static func cirkel(r: float, n := 20, rx := 1.0, ry := 1.0) -> Array:
	var uit: Array = []
	for i in n: uit.append([cos(TAU * i / n) * r * rx, sin(TAU * i / n) * r * ry])
	return uit

## Een vloeiende omtrek door punten (dicht), vier stukjes per kant.
static func rondom(punten: Array, per := 4) -> Array:
	var uit: Array = []
	var n := punten.size()
	for i in n:
		var p: Array = []
		for j in [-1, 0, 1, 2]: p.append(Vector2(punten[posmod(i + j, n)][0], punten[posmod(i + j, n)][1]))
		for j in per:
			var q: Vector2 = p[1].cubic_interpolate(p[2], p[0], p[3], float(j) / per)
			uit.append([q.x, q.y])
	return uit

## Een vloeiende lijn door punten, van de eerste tot de laatste: voor een omtrek op de draaibank, anders zie je hoeken.
static func lijn(punten: Array, per := 4) -> Array:
	var uit: Array = []
	var n := punten.size()
	for i in n - 1:
		var p: Array = []
		for j in [-1, 0, 1, 2]: p.append(Vector2(punten[clampi(i + j, 0, n - 1)][0], punten[clampi(i + j, 0, n - 1)][1]))
		for j in per:
			var q: Vector2 = p[1].cubic_interpolate(p[2], p[0], p[3], float(j) / per)
			uit.append([maxf(q.x, 0.0), q.y])
	uit.append(punten[n - 1])
	return uit

## Vallende druppels: [x, y] in pixels vanaf een punt.
static func druppels(v: Vat, q: Vector3, plekken: Array, k := "water") -> void:
	for i in plekken.size():
		v.stempel(q, [".l", "ld", "dd"] if i % 3 != 2 else ["l", "d"], {"l": [k, 1], "d": [k, 3]}, {"vrij": true, "schuif": Vector2i(plekken[i][0], plekken[i][1])})

# ------------------------------------------------------------------------------------------ bakken

static func dingen() -> Dictionary:
	return {
		"koekenpan": _koekenpan, "paraplu": _paraplu, "paraplu_dicht": _paraplu_dicht, "emmer": _emmer, "emmer_vol": _emmer_vol, "vis": _vis, "hond": _hond, "hond_diploma": _hond_diploma,
		"krijt": _krijt, "lantaarn": _lantaarn, "lantaarn_aan": _lantaarn_aan, "hoed": _hoed, "hoge_hoed": _hoge_hoed, "kussen": _kussen, "ladder": _ladder, "trompet": _trompet,
		"raket": _raket, "krukje": _krukje, "tomaat": _tomaat, "sleutel": _sleutel, "handschoen": _handschoen, "brief": _brief, "pen": _pen, "stempel": _stempel,
		"fiets": _fiets, "plant": _plant, "kaas": _kaas, "boek": _boek, "bel": _bel, "touw": _touw, "spiegel": _spiegel, "deurknop": _deurknop,
		"deur": _deur, "tapijt": _tapijt, "lepel": _lepel, "taart": _taart, "ballon": _ballon, "steen": _steen, "vogelkooi": _vogelkooi, "badeend": _badeend,
	}

const BEWEEGT := ["hond", "hond_diploma", "vis", "emmer_vol", "bel", "lantaarn_aan", "ballon", "tomaat", "kaas", "taart", "pen", "vogelkooi", "badeend", "plant"]
## Lange dingen liggen in het vakje van de tas schuin: dan zijn ze groter te zien. Graden tegen de klok in.
const SCHUIN := {"koekenpan": 38, "paraplu_dicht": 40, "vis": 24, "trompet": 42, "sleutel": 48, "pen": 54, "lepel": 46}

static func bak(uit: String) -> void: vel(uit, "tas7", dingen(), BEWEEGT, SCHUIN)

## Bakt een vel met dingen: gewoon, boven je hoofd, de tweede tel van wat in `beweegt` staat, en klein voor de tas (`schuin`: graden). Ook voor tas7b.gd.
static func vel(uit: String, vel_: String, d: Dictionary, beweegt: Array, schuin: Dictionary) -> void:
	var namen: Array = d.keys()
	var kies := OS.get_environment("TAS7")
	if kies != "": namen = Array(kies.split(",")).filter(func(n: String) -> bool: return d.has(n))
	for n: String in STOF: Stof.haal(n)                        # eerst alle stoffen: daarna lezen de draden ze alleen nog
	var werk := []                                         # [naam, soort]: 0 = gewoon, 1 = boven je hoofd, 2 = de tweede tel daarvan
	for n: String in namen: for k in (3 if n in beweegt else 2): werk.append([n, k])
	var uitkomst := []
	uitkomst.resize(werk.size())
	var een := func(i: int) -> void:
		var v := Vat.new()
		v.tel = int(werk[i][1] == 2)
		(d[werk[i][0]] as Callable).call(v, werk[i][1] > 0)
		uitkomst[i] = [v.klaar(), v.naar(v.hand)]
		if werk[i][1] == 0:
			var k := Vat.new()
			var g: Vector2i = (uitkomst[i][0] as Art.Plaat).img.get_size()
			k.maal = minf(1.0, 30.6 / maxi(g.x, g.y))
			(d[werk[i][0]] as Callable).call(k, false)
			if schuin.has(werk[i][0]):
				k.maal = minf(1.0, 31.0 / (maxi(g.x, g.y) * cos(deg_to_rad(mini(schuin[werk[i][0]], 42))) + mini(g.x, g.y) * 0.40))
				k.kantel(schuin[werk[i][0]])
			var pl := k.klaar()
			if schuin.has(werk[i][0]):                       # nu weten we hoe groot hij schuin is: nog een keer, en dan precies passend
				var q := Vat.new()
				q.maal = k.maal * 31.4 / maxi(pl.img.get_width(), pl.img.get_height())
				(d[werk[i][0]] as Callable).call(q, false)
				q.kantel(schuin[werk[i][0]])
				pl = q.klaar()
			pl.dx = -pl.img.get_width() / 2
			pl.dy = -pl.img.get_height()
			uitkomst[i].append(pl)
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(een, uitkomst.size(), 6))
	var platen := {}
	var anker := {}
	for i in werk.size():
		platen[werk[i][0] + ["", "#boven", "#boven2"][werk[i][1]]] = uitkomst[i][0]
		if werk[i][1] == 0:
			anker[werk[i][0]] = {"hand": [roundi(uitkomst[i][1].x), roundi(uitkomst[i][1].y)]}
			platen[werk[i][0] + "#tas"] = uitkomst[i][2]
	Stof.alle.clear()                                      # anders struikelt Godot bij het afsluiten
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/%s.png" % vel_)
	load("res://kern/bak.gd")._schrijf(uit + "/%s.json" % vel_, {"anker": anker, "platen": at[1]})

# ------------------------------------------------------------------------------------------ de dingen

static func _koekenpan(v: Vat, b: bool) -> void:
	v.hand = Vector3(9.6, 3.4, -3.3)
	if b: v.T = stel(Vector3(-0.6, 3.1, 0.6), Vector3(0.95, -0.14, -0.31), Vector3(-0.31, -0.06, -0.95))      # ondersteboven: een hoed met een steel
	var steel := Vector3(0.95, 0, -0.31)
	if b: steel = Vector3(1, 0, 0)
	var ring := func(q: Vector3, _n: Vector3) -> Variant:
		var r := Vector2(q.x, q.z).length()
		if b: return -1 if absf(r - 3.9) < 0.3 else (1 if absf(r - 4.5) < 0.3 else 0)
		return (-1 if absf(r - 4.3) < 0.28 else 1) if r < 4.9 and q.y < 1.2 else 0
	v.draai(Vector3.ZERO, [[0, 0], [5.0, 0], [6.1, 2.5], [5.6, 2.6], [4.7, 0.7], [0, 0.7]], "ijzer", "pan", {"kl": ring, "rond": 0.16})
	v.staf(steel * 5.8 + Vector3(0, 2.0, 0), steel * 8.0 + Vector3(0, 2.7, 0), 0.62, 0.5, "staal", "hals")
	v.staf(steel * 7.9 + Vector3(0, 2.7, 0), steel * 13.2 + Vector3(0, 3.6, 0), 0.78, 1.0, "hout_d", "steel")
	v.stempel(steel * 13.1 + Vector3(0, 4.3, 0), ["dd"], {"d": ["hout_d", 7]})

static func _emmervorm(v: Vat, vol: bool) -> void:
	var streep := func(q: Vector3, _n: Vector3) -> Variant:
		if Vector2(q.x, q.z).length() < 3.6 + q.y * 0.18 - 0.1 and q.y < 8.6: return 2 if q.y < 4.0 else 1      # van binnen
		return -1 if absf(q.y - 6.6) < 0.35 else (1 if absf(q.y - 5.9) < 0.3 or absf(q.y - 1.2) < 0.3 else 0)
	v.draai(Vector3.ZERO, [[0, 0], [3.7, 0], [5.25, 8.4], [5.5, 8.5], [5.5, 9.0], [4.9, 9.0], [3.4, 0.6], [0, 0.6]], "staal", "emmer", {"kl": streep, "rond": 0.1})
	if vol: v.bus(Vector3(0, 7.9, 0), 0.25, 4.7, 4.7, "water", "water", {"rond": 0.05, "kl": func(q: Vector3, _n: Vector3) -> Variant: return -1 if absf(Vector2(q.x + 1.0, q.z - 0.6).length() - 2.6) < 0.3 and q.x < q.z else 0})
	for k: float in [-1.0, 1.0]: v.bol(RECHTS * 5.3 * k + Vector3(0, 7.7, 0), Vector3(0.9, 0.9, 0.9), "staal", "oor")

static func _hengsel(v: Vat, hoog: float, hoofd: Vector3) -> void:
	var p: Array = []
	for i in 9:
		var a := PI * i / 8.0
		p.append(RECHTS * cos(a) * 5.3 + Vector3(0, 7.7, 0) + hoofd * sin(a) * hoog)
	v.draad(p, 0.28, "ijzer", "hengsel")
	v.draad([p[3], p[4] + hoofd * 0.05, p[5]], 0.74, "hout", "greep")

static func _emmer(v: Vat, b: bool) -> void:
	v.maat = 1.12
	v.hand = Vector3(0, 13.6, 0)
	if b: v.T = Transform3D(Basis(RECHTS, PI + 0.10) , Vector3(0, 7.2, 0))
	_emmervorm(v, false)
	_hengsel(v, 6.0, Vector3(0, 1, 0) if not b else Vector3(-0.35, 0.75, -0.55))

static func _emmer_vol(v: Vat, b: bool) -> void:
	v.maat = 1.12
	v.hand = Vector3(0, 13.6, 0)
	if b: v.T = Transform3D(Basis(VOOR, -0.34), Vector3(-0.8, 1.6, 0.8))
	_emmervorm(v, true)
	_hengsel(v, 6.0, Vector3(0, 1, 0) if not b else Vector3(-0.5, 0.7, -0.5))
	if b:
		v.T = Transform3D.IDENTITY
		v.draad([Vector3(3.2, 7.4, -3.6), Vector3(4.6, 7.4, -4.4), Vector3(5.6, 5.6, -5.2), Vector3(5.9, 2.6, -5.4), Vector3(5.7, 0.4, -5.3)], 0.8, "water", "straal")
		druppels(v, Vector3(5.8, 0, -5.4), [[-3, 5], [4, 3], [1, 10], [8, -4], [-1, 15]] if v.tel == 0 else [[-4, 11], [5, 9], [1, 4], [9, 3], [0, 17]])

static func _schermdak(v: Vat, r: float, hg: float, k: String) -> void:
	var f := func(q: Vector3) -> float:
		var rho := Vector2(q.x, q.z).length()
		var c := absf(cos(4.0 * atan2(q.z, q.x)))
		var rr := r * (0.955 + 0.045 * c)
		var s := Vector2(rho / rr, q.y / hg)
		var l := s.length()
		var d := l * (l - 1.0) / maxf(Vector2(s.x / rr, s.y / hg).length(), 1e-4)
		return maxf(absf(d) - 0.16, (1.0 - sqrt(c)) * 1.25 - q.y) * 0.75
	var kl := func(q: Vector3, _n: Vector3) -> Variant:
		var rho := Vector2(q.x, q.z).length()
		var a := atan2(q.z, q.x) / TAU * 8.0
		var bij := absf(a - roundf(a)) / 8.0 * TAU * rho
		var binnen := Vector2(rho / (r * 0.975), q.y / hg).length() < 1.0
		if binnen: return ["staal", 3] if bij < 0.22 else 2
		if bij < 0.26 and rho > 0.8: return 1
		return -1 if posmod(floori(a), 2) == 0 else 0
	v.eigen(Vector3.ZERO, f, Vector2(r, hg).length(), k, "dak", {"kl": kl})

static func _paraplu(v: Vat, b: bool) -> void:
	v.hand = Vector3(6.4, 1.4, -3.6)
	if b: v.T = Transform3D(Basis(VOOR, -0.06), Vector3(0, 0.4, 0))
	else: v.T = stel(Vector3(5.9, 0.9, -3.0), Vector3(0.9, 0.1, 0.3), Vector3(0.3, -0.9, 0.7)) * Transform3D(Basis.IDENTITY, Vector3.ZERO)
	if not b:
		var as_y := Vector3(-0.50, 0.66, 0.42).normalized()
		var as_x := (RECHTS - as_y * RECHTS.dot(as_y)).normalized()
		v.T = Transform3D(Basis(as_x, as_y, as_x.cross(as_y)), Vector3(5.0, -1.2, -3.4))
	var t := v.T
	v.T = t * Transform3D(Basis.IDENTITY, Vector3(0, 9.6, 0))
	_schermdak(v, 8.4, 5.2, "rood")
	v.T = t
	v.staf(Vector3(0, 0.6, 0), Vector3(0, 16.2, 0), 0.34, 0.34, "nacht", "stok")
	v.staf(Vector3(0, 15.0, 0), Vector3(0, 16.6, 0), 0.5, 0.3, "nacht", "punt")
	v.draad([Vector3(0, 2.2, 0), Vector3(0, -0.4, 0), Vector3(0.5, -1.8, -0.5), Vector3(1.5, -2.0, -1.5), Vector3(2.0, -0.8, -2.0)], 0.56, "hout", "haak")

static func _paraplu_dicht(v: Vat, b: bool) -> void:
	v.maat = 0.86
	v.hand = Vector3(7.0, 1.2, -8.0)
	v.T = stel(Vector3(0, 1.3, 0), Vector3(0.62, 0.0, -0.78), Vector3(0, 1, 0)) if not b else stel(Vector3(0, 1.4, 0), Vector3(0.7, -0.10, -0.7), Vector3(0, 1, 0))
	var naar_y := Basis(Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1))      # de draaibank ligt langs x
	var plooi := func(q: Vector3, _n: Vector3) -> Variant:
		var a := atan2(q.z, q.x) * 5.0 / TAU + q.y * 0.05
		if absf(q.y - 1.0) < 0.55: return ["nacht", 3]
		return 1 if absf(a - roundf(a)) < 0.16 else (-1 if absf(a - roundf(a)) > 0.4 else 0)
	v.draai(Vector3.ZERO, [[0, -9.2], [0.35, -9.2], [0.9, -7.4], [1.95, 0.4], [1.6, 1.2], [2.3, 2.1], [2.1, 4.1], [1.1, 5.3], [0, 5.3]], "rood", "doek", {"as": naar_y, "kl": plooi, "rond": 0.2})
	v.staf(Vector3(-11.0, 0, 0), Vector3(-9, 0, 0), 0.28, 0.34, "nacht", "punt")
	v.staf(Vector3(5.0, 0, 0), Vector3(7.6, 0, 0), 0.34, 0.34, "nacht", "stok")
	v.draad([Vector3(6.6, 0, 0), Vector3(9.2, 0, 0), Vector3(10.8, 0.4, 0.3), Vector3(11.3, 1.9, 0.6), Vector3(10.3, 3.0, 0.9), Vector3(9.2, 2.6, 0.9)] if not b else [Vector3(6.6, 0, 0), Vector3(9.2, 0, 0), Vector3(10.8, -0.5, 0), Vector3(11.3, -1.9, 0), Vector3(10.3, -3.0, 0), Vector3(9.2, -2.6, 0)], 0.56, "hout", "haak")

static func _krukje(v: Vat, b: bool) -> void:
	v.maat = 1.12
	v.hand = Vector3(0, 9, 4)
	if b: v.T = Transform3D(Basis(RECHTS, PI) * Basis(Vector3.UP, 0.5), Vector3(0, 9.6, 0))
	var nerf := func(q: Vector3, n: Vector3) -> Variant:
		if absf(n.y) < 0.6: return 0
		return 1 if absf(fposmod(Vector2(q.x + 0.6, q.z * 1.5).length() + Ruis.vlek(q.x, q.z, 2.0, 3) * 0.8, 1.5) - 0.75) < 0.2 else 0
	v.draai(Vector3(0, 8.0, 0), [[0, 0], [5.2, 0], [5.7, 0.5], [5.7, 1.2], [5.3, 1.7], [0, 1.6]], "hout", "zit", {"kl": nerf, "rond": 0.16})
	for i in 3:
		var a := TAU * (i / 3.0) + 0.52
		var r := Vector3(cos(a), 0, sin(a))
		v.staf(r * 3.0 + Vector3(0, 8.0, 0), r * 5.1, 0.85, 0.68, "hout_d", "poot%d" % i)
		v.stempel(r * 3.0 + Vector3(0, 9.9, 0), ["ll"], {"l": ["hout_d", 4]})
	var p: Array = []
	for i in 4:
		var a := TAU * (i / 3.0) + 0.52
		p.append(Vector3(cos(a), 0, sin(a)) * 4.1 + Vector3(0, 3.6, 0))
	v.draad(p, 0.4, "hout", "sport", {"vloeiend": false})

static func _bel(v: Vat, b: bool) -> void:
	v.hand = Vector3(0, 13.5, 0)
	if b: v.T = Transform3D(Basis(VOOR, -0.42), Vector3(-1.2, 1.4, 1.2)) if v.tel == 0 else Transform3D(Basis(VOOR, 0.30), Vector3(1.0, 1.0, -1.0))
	var band := func(q: Vector3, _n: Vector3) -> Variant: return 1 if absf(q.y - 1.9) < 0.22 or absf(q.y - 7.0) < 0.2 else 0
	v.draai(Vector3.ZERO, lijn([[0, 8.7], [1.5, 8.5], [2.7, 7.6], [3.2, 6.0], [3.5, 3.8], [4.2, 1.9], [5.7, 0.4]]) + [[5.6, 0], [4.9, 0], [3.6, 1.4], [2.8, 4.0], [2.4, 7.0], [0, 7.8]], "goud", "bel", {"kl": band, "rond": 0.14})
	v.staf(Vector3(0, 8.4, 0), Vector3(0, 9.6, 0), 1.1, 0.8, "goud", "dop")
	v.draai(Vector3(0, 9.4, 0), [[0, 0], [0.9, 0], [0.8, 0.8], [1.25, 2.4], [1.35, 4.2], [1.0, 5.6], [1.5, 6.4], [1.3, 7.4], [0, 7.8]], "hout_d", "steel", {"rond": 0.16})
	if b:
		v.staf(Vector3(0, 6, 0), Vector3(-0.7, 0.4, 0.7), 0.3, 0.3, "ijzer", "klepel")
		v.bol(Vector3(-0.9, -0.3, 0.9), Vector3(1.1, 1.1, 1.1), "ijzer", "klepel")
		v.T = Transform3D.IDENTITY                          # twee boogjes geluid, aan de kant waar hij heen zwaait
		v.stempel(Vector3.ZERO, ["l...", ".l..", "..l.", "..l.", "..l.", ".l..", "l..."] if v.tel == 0 else ["...l", "..l.", ".l..", ".l..", ".l..", "..l.", "...l"], {"l": ["geel", 2]}, {"vrij": true, "rand": false, "schuif": Vector2i(25 if v.tel == 0 else -25, -6)})
		v.stempel(Vector3.ZERO, ["l..", ".l.", ".l.", ".l.", "l.."] if v.tel == 0 else ["..l", ".l.", ".l.", ".l.", "..l"], {"l": ["geel", 2]}, {"vrij": true, "rand": false, "schuif": Vector2i(21 if v.tel == 0 else -21, -6)})

static func _badeend(v: Vat, b: bool) -> void:
	v.maat = 1.16
	v.hand = Vector3(0, 7, 2)
	if b: v.T = Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis(Vector3.RIGHT, 0.05) * Basis(Vector3.BACK, 0.12 * v.tel), Vector3(0, -0.4, 0))
	var dr := Basis(Vector3.UP, -0.30)
	v.bol(Vector3(-0.6, 3.5, 0), Vector3(6.0, 3.9, 4.6), "geel", "lijf", {"vloei": 2.0})
	v.bol(Vector3(-5.6, 6.0, 0), Vector3(1.9, 1.5, 1.6), "geel", "lijf", {"vloei": 3.0, "hoek": Vector3(0, 0, -0.5)})
	v.bol(Vector3(2.6, 10.0, 0), Vector3(3.5, 4.0, 3.5), "geel", "kop", {"vloei": 1.5})
	v.bol(Vector3(2.0, 6.2, 0), Vector3(2.6, 2.6, 2.6), "geel", "kop", {"vloei": 2.0})
	v.bol(Vector3(-1.6, 4.2, 4.1), Vector3(3.2, 2.0, 1.1), "geel", "vleugel", {"hoek": Vector3(0.2, 0.15, -0.25)})
	v.bol(dr * Vector3(3.6, 0, 0) + Vector3(2.6, 9.6, 0), Vector3(1.9, 0.75, 1.7), "oranje", "snavel", {"hoek": Vector3(0, -0.30, 0.16)})
	v.bol(dr * Vector3(3.3, 0, 0) + Vector3(2.6, 8.7, 0), Vector3(1.5, 0.55, 1.4), "oranje", "snavel", {"hoek": Vector3(0, -0.30, -0.14)})
	var oog := ["zz", "wz", "zz"]
	v.stempel(dr * Vector3(2.5, 0, 2.5) + Vector3(2.6, 11.0, 0), ["zzz", "zwz", "zzz"], {"z": ["oog", 4], "w": Color.WHITE}, {"diep": 1.6, "klein": ["wz", "zz"]})
	v.stempel(dr * Vector3(3.15, 0, -1.35) + Vector3(2.6, 11.3, 0), oog, {"z": ["oog", 4], "w": Color.WHITE}, {"diep": 1.6, "klein": ["w", "z"]})

static func _boek(v: Vat, b: bool) -> void:
	v.hand = Vector3(0, 3, 5)
	if not b:
		v.T = plat(Vector3.ZERO, -28.0)
		v.doos(Vector3(0, 0, 1.9), Vector3(6.0, 4.3, 1.45), "papier", "blad", {"rond": 0.1, "kl": func(q: Vector3, n: Vector3) -> Variant: return 0 if absf(n.y) > 0.9 else (1 if fposmod(q.z, 0.8) < 0.35 else 0)})
		var goud := func(q: Vector3, n: Vector3) -> Variant:
			if q.z < 0.2 or n.y < 0.8: return 0
			var d := minf(6.5 - absf(q.x + 0.1), 4.7 - absf(q.y))
			if absf(d - 1.0) < 0.27 and q.x > -4.5: return ["geel", 3]
			var r := Vector2((q.x - 0.9) * 0.9, q.y).length()
			return ["geel", 3] if r < 1.35 and r > 0.62 else (1 if absf(q.x + 4.9) < 0.22 else 0)
		for z: float in [0.35, 3.55]: v.doos(Vector3(-0.1, 0, z), Vector3(6.5, 4.7, 0.36), "blauw_d", "kaft%d" % int(z), {"rond": 0.14, "kl": goud})
		v.draad([Vector3(3.0, -4.0, 1.6), Vector3(3.2, -5.4, 1.3), Vector3(3.6, -6.4, 0.5)], 0.42, "stof_r", "lint")
		v.staf(Vector3(-6.3, -4.5, 1.95), Vector3(-6.3, 4.5, 1.95), 1.7, 1.7, "blauw_d", "rug")
	else:                                          # open, met de rug omhoog: een dakje
		v.hand = Vector3.ZERO
		for k: float in [-1.0, 1.0]:
			v.T = stel(Vector3(0, 6.4, 0), RECHTS * k + Vector3(0, -0.52, 0), Vector3(0, 1, 0))
			v.doos(Vector3(4.3, 0, -0.9), Vector3(4.2, 5.2, 0.75), "papier", "blad%d" % int(k), {"rond": 0.3, "kl": func(q: Vector3, n: Vector3) -> Variant: return 1 if fposmod(q.z, 0.7) < 0.3 else 0})
			v.doos(Vector3(4.6, 0, 0.1), Vector3(4.9, 5.7, 0.34), "blauw_d", "kaft", {"rond": 0.14, "vloei": 0.6, "kl": func(q: Vector3, n: Vector3) -> Variant:
				if absf(n.y) < 0.3: return 0
				if absf(minf(4.9 - absf(q.x), 5.7 - absf(q.y)) - 0.95) < 0.27 and q.x > -3.4: return ["geel", 3]
				var r := Vector2(q.x - 0.7, q.y * 0.8).length()
				return ["geel", 3] if r < 1.35 and r > 0.62 else 0})

static func _ogen(v: Vat, kop: Transform3D, x: float, y: float, z: float) -> void:
	var t := v.T
	v.T = kop
	for k: float in [1.0, -1.0]: v.stempel(Vector3(x, y, z * k), [".zz.", "zwzz", "zzzz", ".zz."], {"z": ["oog", 4], "w": Color.WHITE}, {"diep": 1.4, "klein": ["wz", "zz"]})
	v.T = t

static func _visvorm(v: Vat, m: Vector3, r: Vector3, hoek: float, kop: bool) -> void:
	var kl := func(q: Vector3, _n: Vector3) -> Variant:
		if q.y < -r.y * 0.30: return ["room", 2 if q.y < -r.y * 0.62 else 3]
		if kop and absf(q.x - 1.0 + q.y * q.y * 0.06) < 0.26: return 2                            # de kieuw
		if kop and q.x > 1.0: return 0
		var rij := floori(q.y / 1.25)
		var x := fposmod(q.x + (0.8 if rij % 2 else 0.0), 1.6) - 0.8
		var y := fposmod(q.y, 1.25)
		return 1 if absf(Vector2(x, y - 1.25).length() - 1.05) < 0.24 else 0
	v.bol(m, r, "blauw", "vis", {"vloei": 1.6, "hoek": Vector3(0, 0, hoek), "kl": kl})

static func _staartvin(v: Vat, m: Vector3, hoek: float) -> void:
	var t := v.T
	v.T = t * Transform3D(Basis(Vector3.BACK, hoek), m)
	v.plaat(Vector3.ZERO, rondom([[0.9, 1.0], [-2.2, 3.6], [-4.0, 4.0], [-3.0, 0.0], [-4.0, -4.0], [-2.2, -3.6], [0.9, -1.0]], 3), 0.28, "oranje", "staart", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if fposmod(atan2(q.y, q.x - 3.0) * 7.0, 1.0) < 0.3 and q.x < -0.6 else 0})
	v.T = t

static func _vis(v: Vat, b: bool) -> void:
	v.hand = Vector3(-4, 2.2, 4)
	var oog := ["zzz.", "zwwz", "zwzz", ".zz."]
	var okl := {"z": ["oog", 4], "w": Color.WHITE}
	if not b:
		v.T = stel(Vector3(0.8, 2.3, -0.8), Vector3(0.66, 0.05, -0.75), Vector3(0.55, 0.72, 0.55))
		_visvorm(v, Vector3(1.0, 0, 0), Vector3(6.9, 3.5, 2.0), 0.0, false)
		_visvorm(v, Vector3(3.4, -0.1, 0), Vector3(4.2, 3.1, 1.9), 0.0, true)
		_staartvin(v, Vector3(-6.2, 0, 0), 0.0)
		v.plaat(Vector3.ZERO, rondom([[-3.4, 2.4], [-2.4, 4.9], [0.4, 5.2], [3.2, 3.6], [3.4, 2.6]], 3), 0.26, "oranje", "rugvin")
		v.bol(Vector3(1.8, -1.5, 1.9), Vector3(1.9, 1.0, 0.35), "oranje", "vin", {"hoek": Vector3(0.2, 0, 0.5)})
		v.stempel(Vector3(5.5, 0.9, 1.3), oog, okl, {"diep": 1.5, "klein": ["zw", "zz"]})
		v.stempel(Vector3(7.3, -0.9, 0.6), ["dd"], {"d": ["blauw_d", 6]})
	else:                                          # hij hangt over je hoofd, en druipt
		v.T = stel(Vector3(0, 2.0, 0), Vector3(0.7071, -0.02, -0.7071), Vector3(0.62, 0.42, 0.62))
		_visvorm(v, Vector3(0.2, 0.7, 0), Vector3(4.4, 3.2, 2.0), 0.0, false)
		_visvorm(v, Vector3(-4.2, -0.3, 0), Vector3(3.6, 2.3, 1.5), 0.42, false)
		_visvorm(v, Vector3(4.4, -0.4, 0), Vector3(4.0, 2.9, 1.9), -0.40, true)
		_staartvin(v, Vector3(-7.3, -2.2, 0), 0.72 if v.tel == 0 else 0.42)
		v.plaat(Vector3.ZERO, rondom([[-2.8, 3.0], [-1.8, 5.2], [1.0, 5.3], [3.2, 3.4], [2.8, 2.6]], 3), 0.26, "oranje", "rugvin")
		v.bol(Vector3(2.0, -1.6, 1.9), Vector3(1.0, 1.9, 0.35), "oranje", "vin", {"hoek": Vector3(0.2, 0, -0.3)})
		v.stempel(Vector3(6.0, -0.2, 1.4), oog, okl, {"diep": 1.5, "klein": ["zw", "zz"]})
		v.T = Transform3D.IDENTITY
		druppels(v, Vector3(0, 0, 0), [[-25, 9], [21, 8], [-22, 16], [24, 15], [-3, 9]] if v.tel == 0 else [[-24, 15], [22, 14], [-27, 8], [18, 9], [-3, 15]])

## Een hondje. Zittend kijkt het naar rechtsonder, met zijn kop naar jou; boven je hoofd ligt het op zijn buik en bungelen zijn poten.
static func _hondvorm(v: Vat, b: bool, diploma: bool) -> void:
	v.maat = 1.12
	v.hand = Vector3(0, 6, 4)
	var kop: Transform3D
	if not b:
		v.bol(Vector3(-2.4, 3.1, 0), Vector3(3.5, 3.2, 3.4), "bruin", "lijf", {"vloei": 2.0})
		v.bol(Vector3(-0.2, 5.6, 0), Vector3(2.8, 4.4, 2.7), "bruin", "lijf", {"vloei": 2.2, "hoek": Vector3(0, 0, -0.30)})
		v.vlek(Vector3(2.5, 5.2, 0.2), Vector3(1.5, 3.4, 1.9), "room", "lijf")
		v.bol(Vector3(-1.9, 2.5, 2.7), Vector3(2.5, 2.4, 1.3), "bruin", "dij")
		v.bol(Vector3(0.6, 0.75, 3.3), Vector3(1.9, 0.8, 1.05), "room", "voet")
		for k: float in [-1.0, 1.0]:
			v.staf(Vector3(1.9, 5.0, 1.45 * k), Vector3(2.7, 1.0, 1.6 * k), 1.0, 0.85, "bruin", "poot%d" % int(k))
			v.bol(Vector3(3.1, 0.7, 1.65 * k), Vector3(1.35, 0.78, 1.05), "room", "poot%d" % int(k), {"vloei": 0.3})
		v.draad([Vector3(-5.2, 1.8, -0.2), Vector3(-7.0, 2.6, -0.6), Vector3(-7.9, 4.4, -0.9), Vector3(-7.4, 6.0, -1.0)], 0.78, "bruin", "staart")
		v.bol(Vector3(-7.3, 6.2, -1.0), Vector3(0.9, 1.0, 0.9), "room", "staart")
		v.ring(Vector3(0.9, 8.7, 0.2), 2.35, 0.48, "blauw_d" if diploma else "rood", "band", {"hoek": Vector3(0, 0, -0.35)})
		kop = Transform3D(Basis(Vector3.UP, -0.42) * Basis(Vector3.RIGHT, 0.06), Vector3(1.7, 12.0, 0.4))
	else:
		var lig := stel(Vector3(0, 1.7, 0), Vector3(0.72, 0, -0.69), VOOR)
		v.T = Transform3D(Basis(lig.basis.x, Vector3.UP, lig.basis.x.cross(Vector3.UP)), lig.origin)
		v.bol(Vector3(-0.8, 2.3, 0), Vector3(4.4, 2.5, 2.9), "bruin", "lijf", {"vloei": 2.0})
		v.bol(Vector3(-5.0, 0.9, 0), Vector3(2.9, 3.0, 2.9), "bruin", "lijf", {"vloei": 2.0})
		v.bol(Vector3(3.6, 1.3, 0), Vector3(2.8, 2.8, 2.8), "bruin", "lijf", {"vloei": 2.0})
		for q: Array in [[5.2, 0.4, 1.0, 5.7, -4.4, 1.5, 1], [3.9, 0.0, 2.3, 4.2, -5.2, 3.0, 0], [-6.6, 0.0, 1.0, -7.2, -4.6, 1.4, 3], [-5.2, -0.4, 2.3, -5.4, -5.4, 2.9, 2]]:      # vier poten, die slap naar beneden bungelen
			var wat := 0.35 * (1.0 if (v.tel == 0) == (q[6] % 2 == 0) else -1.0)
			v.staf(Vector3(q[0], q[1], q[2]), Vector3(q[3] + wat, q[4], q[5]), 1.15, 0.85, "bruin", "poot%d" % q[6], {"toon": 1 if q[6] % 2 else 0})
			v.bol(Vector3(q[3] + wat * 1.3, q[4] - 0.9, q[5] + 0.15), Vector3(0.95, 1.2, 1.0), "room", "poot%d" % q[6], {"toon": 1 if q[6] % 2 else 0})
		var zwaai := 0.0 if v.tel == 0 else 1.5
		v.draad([Vector3(-7.0, 1.8, 0), Vector3(-8.4, 2.9, 0), Vector3(-8.7 - zwaai * 0.5, 4.6, 0.2), Vector3(-7.8 - zwaai, 6.0, 0.3)], 0.76, "bruin", "staart")
		v.bol(Vector3(-7.7 - zwaai, 6.1, 0.3), Vector3(0.9, 1.0, 0.9), "room", "staart")
		v.ring(Vector3(5.0, 3.0, 0.5), 2.2, 0.48, "blauw_d" if diploma else "rood", "band", {"hoek": Vector3(0.1, 0, -0.75)})
		kop = v.T * (Transform3D(Basis(Vector3.UP, -0.95) * Basis(Vector3.RIGHT, 0.16), Vector3(6.4, 5.0, 1.0)) if v.tel == 0 else Transform3D(Basis(Vector3.UP, -1.95) * Basis(Vector3.RIGHT, -0.12), Vector3(5.9, 5.3, 1.6)))
	if diploma:                                    # zijn zwemdiploma: een golf en een zegel, geen letters
		var t := v.T
		if not b: v.T = stel(Vector3(4.5, 5.1, 1.0), Vector3(0.30, 0, -0.95), Vector3(1, 0.12, 0.35))
		else: v.T = t * stel(Vector3(5.6, -1.3, 5.2), Vector3(1, 0.10 if v.tel == 0 else -0.14, 0.0), Vector3(0, 0.15, 1))
		v.draad([Vector3(-1.9, 1.9, -0.1), Vector3(-0.6, 3.6, -0.8 if not b else -2.6), Vector3(0.6, 3.6, -0.8 if not b else -2.6), Vector3(1.9, 1.9, -0.1)], 0.30, "blauw_d", "lint", {"vloeiend": false})
		v.doos(Vector3.ZERO, Vector3(2.9, 2.1, 0.16) if not b else Vector3(2.3, 2.2, 0.16), "papier", "papier", {"rond": 0.06, "toon": -1})
		v.stempel(Vector3(0, 0, 0.3), ["bbbbbbbb", "b......b", "b.ww.w.b", "bw..w.wb", "b.....rb", "bbbbbbbb"], {"b": ["deeg", 4], "w": ["blauw_d", 3], "r": ["rood", 3]}, {"diep": 1.2})
		v.T = t
	var t2 := v.T
	v.T = kop
	v.bol(Vector3.ZERO, Vector3(3.6, 3.5, 3.5), "bruin", "kop", {"vloei": 0.9})
	v.bol(Vector3(3.0, -1.2, 0), Vector3(2.1, 1.7, 1.9), "room", "kop", {"vloei": 0.9})
	v.vlek(Vector3(3.0, 1.0, 0), Vector3(2.0, 2.6, 0.75), "room", "kop")
	for k: float in [-1.0, 1.0]: v.bol(Vector3(-0.9, -0.1, 3.5 * k), Vector3(1.7, 3.1, 0.75), "hout_d", "oor%d" % int(k), {"hoek": Vector3(-0.16 * k, 0, 0.12)})
	v.T = t2
	_ogen(v, kop, 2.9, 0.9, 1.75)
	v.T = kop
	v.stempel(Vector3(5.0, -0.4, 0), ["zzzz", ".zz."], {"z": ["oog", 4]}, {"diep": 1.2})
	v.stempel(Vector3(4.6, -2.0, 0), ["z..z", ".zz."], {"z": ["hout_d", 5]}, {"diep": 1.2})
	v.T = t2

static func _hond(v: Vat, b: bool) -> void: _hondvorm(v, b, false)
static func _hond_diploma(v: Vat, b: bool) -> void: _hondvorm(v, b, true)

const LANGS := Basis(Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1))      ## de draaibank langs x

static func _krijt(v: Vat, b: bool) -> void:          # drie dikke krijtjes op een hoopje, met de platte kant naar jou
	v.maat = 1.2
	v.hand = Vector3(2.6, 3.4, 3.6)
	var op := Transform3D(Basis(Vector3.UP, 0.55), Vector3(0, -0.3, 0)) if b else Transform3D.IDENTITY
	var i := 0
	for q: Array in [["blauw", Vector3(-0.8, 1.75, -3.0), 6.0], ["roze", Vector3(0.6, 1.75, 1.8), 30.0], ["room", Vector3(0.4, 4.7, -0.9), -14.0]]:
		v.T = op * stel(q[1], Vector3(cos(deg_to_rad(q[2])), 0.0 if i < 2 else 0.04, sin(deg_to_rad(q[2]))), Vector3.UP)
		v.draai(Vector3.ZERO, [[0, -5.6], [1.1, -5.6], [1.35, -5.3], [1.9, 4.9], [1.6, 5.3], [0, 5.3]], q[0], "krijt%d" % i, {"as": LANGS, "rond": 0.08, "kl": func(p: Vector3, n: Vector3) -> Variant:
			if p.y > 5.2: return -1
			return 1 if Ruis.punt(floori(p.x * 1.7), floori(p.y * 1.7) + floori(p.z * 1.7) * 31, 4) < 0.10 else 0})
		i += 1
	v.T = Transform3D.IDENTITY
	if b: for q: Array in [["room", 15, 9], ["roze", 18, 15], ["blauw", -14, 8]]: v.stempel(Vector3.ZERO, ["w...w", "..w..", ".....", "w..w."], {"w": [q[0], 3]}, {"vrij": true, "rand": false, "schuif": Vector2i(q[1], q[2])})

static func _lantaarnvorm(v: Vat, b: bool, aan: bool) -> void:
	v.maat = 1.15
	v.hand = Vector3(0, 15.6, 0)
	if b: v.T = Transform3D(Basis(VOOR, -0.16), Vector3(-0.3, 0.2, 0.3))
	v.draai(Vector3.ZERO, [[0, 0], [3.9, 0], [4.0, 0.7], [3.4, 1.5], [0, 1.5]], "ijzer", "voet")
	v.bus(Vector3(0, 4.6, 0), 3.2, 2.9, 2.9, "licht" if aan else "glas", "glas", {"rond": 0.1, "toon": 0 if aan else -1, "kl": func(q: Vector3, n: Vector3) -> Variant:
		var l := n.dot(RECHTS)
		if aan: return -1 if absf(l) < 0.42 and absf(q.y) < 1.9 else (1 if absf(l) > 0.8 or absf(q.y) > 2.7 else 0)
		return -1 if l > 0.30 and l < 0.52 else 0})
	for i in 4:
		var r := Vector3(cos(TAU * i / 4.0), 0, sin(TAU * i / 4.0)) * 3.1
		v.staf(r + Vector3(0, 1.2, 0), r + Vector3(0, 7.9, 0), 0.34, 0.34, "ijzer", "spijl")
	v.draai(Vector3(0, 7.7, 0), [[0, 0], [3.9, 0], [4.2, 0.5], [3.7, 1.0], [1.5, 2.9], [1.2, 3.7], [0, 3.9]], "ijzer", "dak", {"rond": 0.16})
	v.bol(Vector3(0, 11.9, 0), Vector3(0.95, 0.8, 0.95), "goud", "knop")
	v.ring(Vector3(0, 14.0, 0) if not b else Vector3(0.9, 13.5, -0.9), 1.85, 0.36, "goud", "ring", {"as": Basis(RECHTS, VOOR, RECHTS.cross(VOOR)) if not b else Basis(RECHTS.rotated(VOOR, -0.5), VOOR, RECHTS.rotated(VOOR, -0.5).cross(VOOR))})
	# de kaars erin
	v.stempel(VOOR * 2.95 + Vector3(0, 2.9, 0), ["wws", "wws", "wws", "wws", "wws"], {"w": ["wit", 2], "s": ["wit", 4]}, {"diep": 1.5})
	if aan:
		v.stempel(VOOR * 2.95 + Vector3(0, 5.4, 0), ["..o..", "..o..", ".owo.", ".owo.", "owwwo", "owwwo", ".owo."] if v.tel == 0 else ["...o.", "...o.", "..ow.", ".oww.", ".owwo", "owwwo", ".owo."], {"w": ["licht", 0], "o": ["licht", 6]}, {"diep": 1.5})
		for q: Array in [[-20, -8, ["ll.", "..."]], [18, -8, [".ll"]], [-18, -17, ["l.", ".l"]], [17, -17, [".l", "l."]], [-18, 1, [".l", "l."]], [17, 1, ["l.", ".l"]]]: v.stempel(Vector3(0, 2, 0), q[2], {"l": ["licht", 4]}, {"vrij": true, "rand": false, "schuif": Vector2i(q[0] + (2 if q[0] > 0 else -2) * v.tel, q[1])})
	else: v.stempel(VOOR * 2.95 + Vector3(0, 4.9, 0), ["z", "z"], {"z": ["oog", 4]}, {"diep": 1.5})

static func _lantaarn(v: Vat, b: bool) -> void: _lantaarnvorm(v, b, false)
static func _lantaarn_aan(v: Vat, b: bool) -> void: _lantaarnvorm(v, b, true)

static func _hoed(v: Vat, b: bool) -> void:
	v.hand = Vector3(3.6, 2, 3.6)
	v.maat = 1.06
	if b: v.T = Transform3D(Basis(VOOR, 0.20), Vector3(0.3, -1.2, -0.3))
	v.draai(Vector3.ZERO, [[0, 0.2], [5.4, 0.1], [7.0, 0.9], [7.5, 1.6], [7.2, 1.9], [5.2, 0.9], [0, 0.9]], "mint", "rand", {"rond": 0.14})
	v.draai(Vector3(0, 0.4, 0), [[0, 6.2], [2.2, 6.5], [3.2, 5.9], [3.6, 4.0], [4.1, 0.4], [0, 0.4]], "mint", "bol", {"rond": 0.3})
	v.bol(Vector3(0.2, 7.6, 0), Vector3(3.4, 1.7, 1.0), "", "bol", {"weg": true})
	v.bus(Vector3(0, 1.9, 0), 0.9, 4.62, 4.42, "nacht", "band", {"rond": 0.1})
	v.T = v.T * stel(Vector3(3.6, 2.6, 2.6), Vector3(0.30, 1.0, -0.72), Vector3(0.7, 0.1, 0.7))
	v.plaat(Vector3.ZERO, rondom([[-2.0, -0.3], [0.4, -0.9], [3.2, -0.5], [5.0, 0.5], [3.0, 0.7], [0.2, 0.6]], 3), 0.14, "oranje", "veer", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return 2 if absf(q.y - q.x * 0.03) < 0.16 else (["room", 3] if q.x > 3.3 else 0)})

static func _hoge_hoed(v: Vat, b: bool) -> void:
	v.hand = Vector3(3.2, 2, 3.2)
	if b: v.T = Transform3D(Basis(VOOR, -0.24), Vector3(-0.4, -0.8, 0.4))
	v.draai(Vector3.ZERO, [[0, 0.2], [4.8, 0.1], [6.4, 0.8], [7.0, 1.6], [6.7, 1.9], [4.8, 0.9], [0, 0.9]], "nacht", "rand", {"rond": 0.14})
	v.draai(Vector3(0, 0.5, 0), [[0, 10.4], [4.3, 10.6], [4.6, 10.2], [4.0, 6.0], [3.9, 3.0], [4.2, 0.2], [0, 0.2]], "nacht", "pijp", {"rond": 0.14, "kl": func(q: Vector3, n: Vector3) -> Variant: return 1 if n.y > 0.8 and Vector2(q.x, q.z).length() < 3.7 else (-1 if n.y > 0.8 else 0)})
	v.bus(Vector3(0, 2.3, 0), 1.2, 4.45, 4.3, "stof_r", "band", {"rond": 0.1})

static func _kussen(v: Vat, b: bool) -> void:
	v.hand = Vector3(4, 2, 4)
	v.maat = 0.90
	var zak := 0.062 if b else 0.0
	var S := 5.9
	var f := func(q: Vector3) -> float:
		var s := (q.x - q.z) * 0.7071
		var y := q.y + zak * s * s
		var k := pow(pow(absf(q.x / S), 4.0) + pow(absf(q.z / S), 4.0), 0.25)
		if k >= 1.0: return Vector2((k - 1.0) * S, y).length() * 0.55 - 0.12
		return (absf(y) - 2.5 * sqrt(1.0 - k * k * k) + 0.9 * exp(-(q.x * q.x + q.z * q.z) * 0.6)) * 0.5 - 0.10
	var kl := func(q: Vector3, _n: Vector3) -> Variant:
		var k := maxf(absf(q.x), absf(q.z)) / S
		if absf(k - 0.66) < 0.045: return ["geel", 3]
		return 0
	v.eigen(Vector3(0, 2.4, 0), f, 10.0, "paars", "kussen", {"kl": kl})
	v.stempel(Vector3(0, 4.3, 0), [".gg.", "gggg", ".gd."], {"g": ["geel", 3], "d": ["geel", 5]}, {"diep": 2.0})
	for q: Vector3 in [Vector3(1, 0, 1), Vector3(1, 0, -1), Vector3(-1, 0, 1), Vector3(-1, 0, -1)]:
		var s := (q.x - q.z) * 0.7071 * 5.5
		var m := Vector3(q.x * 5.35, 2.4 - zak * s * s, q.z * 5.35)
		var uit := (q * 0.7071 + Vector3(0, -0.8 if b and s != 0.0 else -0.45, 0)).normalized()
		v.bol(m + uit * 0.4, Vector3(0.66, 0.66, 0.66), "goud", "kwast%d%d" % [int(q.x), int(q.z)])
		v.staf(m + uit * 0.9, m + uit * 2.1, 0.45, 0.85, "geel", "kwast%d%d" % [int(q.x), int(q.z)])

static func _ladder(v: Vat, b: bool) -> void:
	if not b:
		v.maat = 1.08
		v.hand = Vector3(1.6, 10, 2.6)
		for k: float in [-1.0, 1.0]: v.staf(Vector3(-4.4, 0, 3.0 * k), Vector3(-0.5, 17.4, 2.0 * k), 0.50, 0.44, "hout_d", "achter")
		v.staf(Vector3(-3.4, 4.6, -2.7), Vector3(-3.4, 4.6, 2.7), 0.36, 0.36, "hout_d", "achter")
		for k: float in [-1.0, 1.0]: v.staf(Vector3(4.4, 0, 3.3 * k), Vector3(0.5, 17.6, 2.1 * k), 0.62, 0.55, "hout", "voor")
		for i in 5:
			var s := (i + 0.75) / 5.6
			v.doos(Vector3(lerpf(4.4, 0.5, s) + 0.1, 17.6 * s, 0), Vector3(0.95, 0.32, lerpf(3.1, 1.9, s)), "hout", "voor", {"rond": 0.1, "toon": -1})
		v.doos(Vector3(0.1, 17.9, 0), Vector3(1.7, 0.42, 2.9), "stof_r", "plat", {"rond": 0.14})
	else:
		v.T = stel(Vector3(0, 1.0, 0), Vector3(0.74, 0.06, -0.67), Vector3(0, 1, 0))
		for k: float in [-1.0, 1.0]: v.staf(Vector3(-9.0, 2.5 * k, 0), Vector3(9.0, 2.2 * k, 0), 0.62, 0.58, "hout", "voor")
		for i in 6: v.staf(Vector3(-7.4 + i * 3.0, -2.4, 0), Vector3(-7.4 + i * 3.0, 2.4, 0), 0.48, 0.48, "hout", "voor", {"toon": -1})

static func _trompet(v: Vat, b: bool) -> void:
	v.maat = 0.90
	v.hand = Vector3(0.4, 2.0, 0)
	v.T = stel(Vector3(-0.6, 3.0, 0.6), Vector3(0.93, 0.02, -0.37), Vector3(0.37, 0.1, 0.93)) if not b else stel(Vector3(-0.4, 3.4, 0.4), Vector3(0.62, 0.40, -0.67), Vector3(0.67, 0.15, 0.62))
	v.staf(Vector3(-9.6, 1.1, 0), Vector3(3.4, 1.1, 0), 0.42, 0.46, "goud", "buis")
	v.draad([Vector3(-3.4, 1.1, 0.5), Vector3(-5.2, 0.9, 0.5), Vector3(-5.9, -0.4, 0.5), Vector3(-5.2, -1.8, 0.5), Vector3(-3.4, -2.1, 0.5), Vector3(3.4, -2.1, 0.5), Vector3(4.9, -1.7, 0.5), Vector3(5.4, -0.5, 0.5), Vector3(4.6, 0.7, 0.4)], 0.46, "goud", "lus")
	for i in 3:
		var x := -1.9 + i * 1.75
		v.staf(Vector3(x, -2.9, 0.3), Vector3(x, 2.0, 0.3), 0.74, 0.74, "goud", "klep%d" % i)
		v.staf(Vector3(x, 2.4, 0.3), Vector3(x, 3.6, 0.3), 0.34, 0.34, "staal", "knop%d" % i)
		v.bus(Vector3(x, 3.9, 0.3), 0.24, 0.66, 0.66, "room", "knop%d" % i, {"rond": 0.1})
	var naar_buiten := v.T.basis.x
	v.draai(Vector3(3.2, 1.1, 0), [[0, 0]] + lijn([[0.5, 0], [0.65, 1.6], [1.1, 3.2], [2.1, 4.6], [4.0, 5.5]]) + [[4.1, 5.9]] + lijn([[3.5, 5.9], [1.7, 4.9], [0.7, 3.6]]) + [[0, 3.2]], "goud", "beker", {"as": LANGS, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if n.dot(naar_buiten) < 0.12 or q.y < 3.0: return 0
		return ["hout_d", 5] if Vector2(q.x, q.z).length() < 1.6 else 2})
	v.draai(Vector3(-11.0, 1.1, 0), [[0, 0], [1.1, 0], [1.15, 0.5], [0.45, 1.6], [0, 1.6]], "staal", "mond", {"as": LANGS})

static func _raket(v: Vat, b: bool) -> void:
	v.hand = Vector3(2.4, 8, 2.4)
	if b: v.T = Transform3D(Basis(VOOR, -0.42), Vector3(-1.4, 2.4, 1.4))
	var kl := func(q: Vector3, _n: Vector3) -> Variant:
		if q.y > 13.2: return ["rood", 3]
		if absf(q.y - 12.9) < 0.3: return 2
		return ["rood", 3] if q.y > 3.0 and q.y < 4.2 else 0
	v.draai(Vector3.ZERO, [[0, 1.6]] + lijn([[2.6, 1.6], [3.4, 4.0], [3.7, 7.0], [3.5, 10.4], [2.6, 14.0], [1.4, 16.8], [0.3, 18.5]]) + [[0, 18.5]], "wit", "romp", {"rond": 0.2, "kl": kl})
	# de rode neus en band volgen het licht ook
	v.vlek(Vector3(0, 17.0, 0), Vector3(6, 3.6, 6), "rood", "romp")
	v.vlek(Vector3(0, 3.2, 0), Vector3(6, 0.75, 6), "rood", "romp")
	v.bus(Vector3(0, 1.0, 0), 0.75, 2.2, 1.7, "ijzer", "pijp")
	var naar_mij := Basis(RECHTS, VOOR, RECHTS.cross(VOOR))
	v.bus(VOOR * 3.3 + Vector3(0, 9.0, 0), 0.5, 1.7, 1.7, "goud", "raam", {"as": naar_mij})
	v.bus(VOOR * 3.6 + Vector3(0, 9.0, 0), 0.4, 1.05, 1.05, "water", "ruit", {"as": naar_mij})
	for i in 3:
		var a: float = [-PI / 4, 3 * PI / 4, PI / 4][i]
		v.plaat(Vector3.ZERO, [[2.2, 7.4], [4.2, 5.6], [5.9, 2.0], [6.0, -0.4], [4.4, 0.6], [2.2, 2.4]], 0.34, "rood", "vin%d" % i, {"as": Basis(Vector3.UP, -a), "toon": 1 if i == 2 else 0})
	if b:
		v.draai(Vector3(0, 0.4, 0), [[0, 0.3], [1.3, 0.3], [1.5, -0.8], [0.9, -2.6], [0, -4.0]], "licht", "vlam", {"toon": 2})
		v.draai(Vector3(0, 0.4, 0.5), [[0, 0.3], [0.7, 0.3], [0.7, -0.8], [0, -2.2]], "licht", "vlam", {})

static func _tomaat(v: Vat, b: bool) -> void:
	v.maat = 1.1
	v.hand = Vector3(3.6, 3, 3.6)
	if b: v.T = Transform3D(Basis(VOOR, 0.20), Vector3(0, -0.5, 0))
	var f := func(q: Vector3) -> float:
		var a := atan2(q.z, q.x)
		var rho := Vector2(q.x, q.z).length()
		var r := 5.8 * (1.0 + 0.035 * cos(5.0 * a + 0.6))
		var h := (4.7 if not b else 4.3) + (0.25 if b else 0.0) - 1.3 * exp(-rho * rho * 0.35) * (1.0 if q.y > 0.0 else 0.4)
		var s := Vector2(rho / r, q.y / h)
		var l := s.length()
		return l * (l - 1.0) / maxf(Vector2(s.x / r, s.y / h).length(), 1e-4) * 0.8
	v.eigen(Vector3(0, 4.6, 0), f, 7.0, "rood", "tomaat", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if fposmod((atan2(q.z, q.x) * 5.0 + 0.6) / TAU + 0.5, 1.0) < 0.07 and q.y > 1.0 else 0})
	for i in 6:
		var a := TAU * i / 6.0 + 0.3
		var r := Vector3(cos(a), 0, sin(a))
		v.staf(Vector3(0, 8.7, 0) + r * 0.3, Vector3(0, 9.3 if i % 2 else 9.9, 0) + r * 3.3, 0.72, 0.20, "groen", "kroon")
	v.draad([Vector3(0, 8.6, 0), Vector3(0.1, 10.2, -0.1), Vector3(0.9, 11.4, -0.5)], 0.52, "groen_d", "steel")
	if b:
		v.T = Transform3D.IDENTITY
		v.draad([Vector3(3.4, 2.4, 2.2), Vector3(3.9, 0.4, 2.7), Vector3(3.9, -2.0, 2.7)], 0.55, "rood", "sap", {"toon": -1})
		v.bol(Vector3(3.9, -2.4 - 0.7 * v.tel, 2.7), Vector3(0.8, 0.9 + 0.5 * v.tel, 0.8), "rood", "sap", {"toon": -1})
		druppels(v, Vector3(3.9, -2.4, 2.7), [[1, 9], [-9, 2]] if v.tel == 0 else [[1, 15], [-9, 7]], "rood")

static func _sleutel(v: Vat, b: bool) -> void:
	v.hand = Vector3(-4.4, 1.2, 3.6)
	v.T = plat(Vector3(0.3, 1.4, -0.4), -33.0, 0.22) if not b else stel(Vector3(0.1, 4.2, -0.1), Vector3(0.05, 1, -0.05), Vector3(0.7, 0.1, 0.7))
	var naar_z := Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))
	var o := -6.0 if not b else 0.0
	var ky := 1.0 if not b else 0.76               # recht van voren is alles opzij breder
	for q: Vector3 in [Vector3(-1.9, 0, 0), Vector3(0.9, 2.1, 0), Vector3(0.9, -2.1, 0)]: v.ring(Vector3(o + q.x, q.y * ky, 0), 1.55, 0.72, "goud", "oog", {"as": naar_z, "vloei": 0.5})
	v.bol(Vector3(o + 0.2, 0, 0), Vector3(1.1, 1.1, 0.8), "goud", "oog", {"vloei": 0.5})
	v.staf(Vector3(o + 2.0, 0, 0), Vector3(o + 14.2, 0, 0), 0.78, 0.72, "goud", "steel")
	v.ring(Vector3(o + 4.0, 0, 0), 0.7, 0.55, "goud", "kraag", {"as": LANGS})
	for q: Array in [[11.0, 1.5], [13.2, 2.0]]: v.doos(Vector3(o + q[0], -(0.5 + q[1]) * ky, 0), Vector3(0.62, q[1] * ky, 0.5), "goud", "baard", {"rond": 0.14})

static func _handschoen(v: Vat, b: bool) -> void:
	v.maat = 1.42
	v.hand = Vector3(1.6, 1.4, 2.6)
	v.T = plat(Vector3(-0.3, 1.3, 0.3), -62.0, 0.42) if not b else stel(Vector3(0.0, 4.4, 0.0), Vector3(0.72, 0.06, -0.69), Vector3(0.7, 0.10, 0.7))
	var k := 1.0 if not b else 0.78
	v.doos(Vector3(0, 0, 0), Vector3(2.9 * k, 2.7, 1.0), "blauw", "hand", {"rond": 0.9, "vloei": 0.6})
	for i in 4:
		var x: float = [-2.15, -0.72, 0.72, 2.1][i] * k
		v.staf(Vector3(x, 1.8, 0), Vector3(x * 1.22, [4.9, 6.1, 5.9, 4.7][i], 0.1), 0.86 * sqrt(k), 0.78 * sqrt(k), "blauw", "vinger%d" % (i % 2), {"vloei": 0.2})
	v.staf(Vector3(1.9 * k, -0.9, 0.2), Vector3(4.6 * k, 1.5, 0.5), 0.98 * sqrt(k), 0.80 * sqrt(k), "blauw", "duim")
	v.doos(Vector3(0, -3.3, 0), Vector3(2.9 * k, 1.0, 1.15), "room", "boord", {"rond": 0.45, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if fposmod(q.x, 1.1) < 0.45 else 0})
	for i in 3: v.stempel(Vector3((-1.3 + i * 1.2) * k, -0.2, 1.05), ["d", "d"], {"d": ["blauw", 5]})

static func _brief(v: Vat, b: bool) -> void:
	v.hand = Vector3(2.0, 0.6, 5.0)
	if not b:
		v.maat = 1.08
		v.T = plat(Vector3(0, 0.6, 0), -24.0, 0.20)
		var kl := func(q: Vector3, n: Vector3) -> Variant:
			if n.dot(v.T.basis.z) < 0.7: return 1
			var klep := 0.1 + absf(q.x) * 0.70
			if q.y > klep - 0.1 and absf(q.y - klep) < 0.30: return 3
			if q.y > klep: return -1
			return 2 if absf(q.y + absf(q.x) * 0.66 - 0.1) < 0.22 and q.y < 0.0 else 0
		v.doos(Vector3.ZERO, Vector3(6.5, 4.6, 0.32), "papier", "brief", {"rond": 0.08, "toon": -1, "kl": kl})
		v.draai(Vector3(0, 0.1, 0.25), [[0, 0], [1.5, 0], [1.6, 0.3], [1.3, 0.6], [0.9, 0.5], [0, 0.5]], "rood", "zegel", {"as": Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0)), "rond": 0.1})
	else:                                          # gevouwen als een dakje, met de postzegel boven
		for k: float in [-1.0, 1.0]:
			v.T = stel(Vector3(0, 4.9, 0), RECHTS * k + Vector3(0, -0.46, 0), Vector3(0, 1, 0))
			var kl2 := func(q: Vector3, _n: Vector3) -> Variant:
				if k < 0.0 and q.x > -1.2 and q.x < 2.6 and absf(fposmod(q.y * k + 0.4, 1.9) - 0.9) < 0.28 and absf(q.y) < 3.2: return 3
				return 0
			v.doos(Vector3(3.9, 0, 0), Vector3(4.0, 4.6, 0.20), "papier", "brief", {"rond": 0.08, "toon": -1, "vloei": 0.3, "kl": kl2})
			if k > 0.0:
				v.doos(Vector3(5.6, 2.3, 0.28), Vector3(1.25, 1.35, 0.10), "mint", "zegel", {"rond": 0.05})
				v.stempel(Vector3(5.6, 2.3, 0.5), ["w.w", ".w.", "w.w"], {"w": ["room", 2]})

static func _pen(v: Vat, b: bool) -> void:
	v.maat = 1.12 if not b else 1.0
	v.hand = Vector3(1, 1.6, -0.6)
	v.T = stel(Vector3(-0.2, 1.5, 0.2), Vector3(0.90, 0, -0.30), Vector3(0, 1, 0)) if not b else stel(Vector3(0, 1.5, 0), Vector3(0.70, -0.06, -0.71), Vector3(0, 1, 0))
	v.draai(Vector3.ZERO, [[0, -8.6], [1.0, -8.4], [1.45, -7.4], [1.6, -3.0], [1.6, 1.6], [1.35, 2.4], [0, 2.4]], "groen_d", "huls", {"as": LANGS, "rond": 0.1, "kl": func(q: Vector3, _n: Vector3) -> Variant: return -1 if q.y > -7.0 and q.y < 1.0 and absf(atan2(q.z, -q.x) - 0.9) < 0.22 else 0})
	for x: float in [-3.1, 1.9]: v.bus(Vector3(x, 0, 0), 0.34, 1.72, 1.72, "goud", "ring%d" % int(x), {"as": LANGS, "rond": 0.1})
	v.draad([Vector3(-7.4, 1.5, 0.3), Vector3(-6.0, 1.95, 0.4), Vector3(-3.6, 1.75, 0.4)], 0.30, "goud", "clip")
	v.draai(Vector3.ZERO, [[0, 2.2], [1.25, 2.2], [0.95, 4.8], [0, 4.8]], "nacht", "greep", {"as": LANGS, "rond": 0.1})
	v.plaat(Vector3.ZERO, rondom([[4.4, 0.95], [6.2, 1.15], [7.6, 0.6], [9.4, 0.0], [7.6, -0.6], [6.2, -1.15], [4.4, -0.95]], 3), 0.18, "goud", "punt", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return 3 if absf(q.y) < 0.16 and q.x > 6.2 else 0})
	if b:
		v.T = Transform3D.IDENTITY
		v.stempel(Vector3(0, 0, 0), [".d.", ".d.", "ldd", "ldd", ".d."], {"l": ["blauw_d", 2], "d": ["blauw_d", 4]}, {"vrij": true, "schuif": Vector2i(28, 8 + 7 * v.tel)})

static func _stempel(v: Vat, b: bool) -> void:
	v.maat = 1.34
	v.hand = Vector3(0, 8, 0)
	if b: v.T = Transform3D(Basis(RECHTS, PI - 0.16) * Basis(Vector3.UP, 0.0), Vector3(0, 9.4, 0))
	v.doos(Vector3(0, 1.9, 0), Vector3(3.9, 0.95, 2.8), "hout", "blok", {"rond": 0.2, "kl": func(q: Vector3, n: Vector3) -> Variant: return 1 if absf(n.y) < 0.5 and absf(q.y) < 0.16 else 0})
	v.doos(Vector3(0, 0.55, 0), Vector3(3.7, 0.55, 2.6), "rood", "rubber", {"rond": 0.1, "toon": 1, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if absf(n.y) < 0.8: return 0
		var d := Vector2(q.x / 2.9, q.z / 1.9).length()
		return -2 if absf(d - 0.88) < 0.10 or (absf(q.x + q.z * 0.2) < 0.34 and absf(q.z) < 0.95) or (absf(q.z) < 0.30 and absf(q.x) < 1.3) else 0})
	v.draai(Vector3(0, 2.7, 0), [[0, 0], [1.7, 0], [1.1, 0.9], [0.9, 2.0], [1.7, 3.6], [2.15, 4.9], [1.9, 6.2], [1.0, 7.0], [0, 7.2]], "hout_d", "greep", {"rond": 0.2})

static func _fiets(v: Vat, b: bool) -> void:
	v.dun = true
	v.maat = 1.12
	v.hand = Vector3(-0.4, 8.6, 0)
	v.T = Transform3D(Basis(Vector3.UP, 0.16), Vector3(0, 0, 0))
	if b: v.T = Transform3D(Basis(Vector3.UP, 0.16) * Basis(Vector3.RIGHT, PI), Vector3(0.6, 12.6, 0))
	var opzij := Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))
	for x: float in [-6.4, 6.4]:
		var g := "wiel%d" % int(x)
		v.ring(Vector3(x, 4.5, 0), 4.1, 0.46, "nacht", g, {"as": opzij})
		for i in 3:
			var a := PI * i / 3.0 + 0.52
			v.staf(Vector3(x + cos(a) * 3.7, 4.5 + sin(a) * 3.7, 0), Vector3(x - cos(a) * 3.7, 4.5 - sin(a) * 3.7, 0), 0.17, 0.17, "staal", g)
		v.bol(Vector3(x, 4.5, 0), Vector3(0.8, 0.8, 0.7), "goud", g)
	for q: Array in [[-6.4, 4.5, -1.2, 4.1], [-6.4, 4.5, -2.5, 9.2], [-1.2, 4.1, -2.9, 10.8], [-2.4, 9.0, 4.3, 9.8], [-1.2, 4.1, 4.6, 8.8], [4.0, 10.8, 6.4, 4.5]]: v.staf(Vector3(q[0], q[1], 0), Vector3(q[2], q[3], 0), 0.56, 0.56, "stof_r", "frame")
	v.draad([Vector3(1.8, 12.0, -3.2), Vector3(3.6, 12.4, -2.4), Vector3(4.0, 12.3, 0), Vector3(3.6, 12.4, 2.4), Vector3(1.8, 12.0, 3.2)], 0.42, "staal", "stuur")
	v.staf(Vector3(4.0, 10.8, 0), Vector3(3.9, 12.3, 0), 0.42, 0.42, "staal", "stuur")
	for k: float in [-1.0, 1.0]: v.staf(Vector3(2.5, 12.15, 3.05 * k), Vector3(1.0, 11.8, 3.4 * k), 0.62, 0.58, "hout_d", "greep%d" % int(k))
	v.bol(Vector3(-3.3, 11.4, 0), Vector3(2.4, 0.85, 1.35), "hout_d", "zadel", {"vloei": 0.5})
	v.bol(Vector3(5.5, 10.2, 0.3), Vector3(1.0, 1.0, 1.0), "licht", "lamp")
	v.ring(Vector3(-1.2, 4.1, 0.6), 1.25, 0.42, "goud", "blad", {"as": opzij})
	v.staf(Vector3(-1.2, 4.1, 0.9), Vector3(0.3, 2.3, 1.1), 0.32, 0.32, "staal", "trapper")
	v.doos(Vector3(0.4, 2.1, 1.8), Vector3(1.0, 0.34, 0.7), "hout_d", "trapper", {"rond": 0.1})

static func _plant(v: Vat, b: bool) -> void:
	v.hand = Vector3(3, 3.4, 3)
	v.maat = 1.04
	v.draai(Vector3.ZERO, [[0, 0], [2.9, 0], [3.7, 5.2], [4.4, 5.2], [4.5, 6.9], [3.9, 6.9], [3.7, 6.2], [0, 6.2]], "koper", "pot", {"rond": 0.12, "toon": 0, "kl": func(q: Vector3, n: Vector3) -> Variant: return ["hout_d", 6] if n.y > 0.7 and Vector2(q.x, q.z).length() < 3.8 and q.y < 6.5 else (-1 if absf(q.y - 2.6) < 0.3 else 0)})
	for i in 9:
		var a := TAU * i / 9.0 * 2.0 + 0.5 + (0.35 if i > 4 else 0.0)
		var hoog := i > 4
		var r := Vector3(cos(a), 0, sin(a))
		var op := (1.15 if hoog else 0.42) if not b else (0.55 if hoog else -0.25) + 0.16 * v.tel * (1.0 if i % 2 else -1.0)
		var lang := 6.6 if hoog else 6.2
		var k1 := Vector3(0, 6.2, 0) + r * 0.5
		var k2 := k1 + (r * 0.55 + Vector3(0, 0.9 if not b else 0.55, 0)).normalized() * (4.4 if hoog else 2.4)
		var punt := k2 + (r * 1.0 + Vector3(0, op, 0)).normalized() * lang * 0.75
		v.draad([k1, k2, punt], 0.26, "groen_d", "steel%d" % (i % 3))
		var x := (punt - k2).normalized()
		var z := x.cross(Vector3.UP).cross(x).normalized()
		var t := stel(k2.lerp(punt, 0.55), x, z)
		v.bol(t.origin, Vector3(lang * 0.50, 1.75, 0.34), "groen" if i % 2 else "groen_d", "blad%d" % i, {"as": t.basis, "toon": -1 if hoog and i % 2 else 0, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if absf(q.y) < 0.17 else (1 if fposmod(q.x - absf(q.y) * 0.9, 1.5) < 0.24 else 0)})

static func _kaas(v: Vat, b: bool) -> void:
	v.maat = 1.12
	v.hand = Vector3(-3.6, 2, 4.4)
	if b: v.T = Transform3D(Basis(VOOR, 0.13), Vector3(0, -0.2, 0))
	var hap := Basis(Vector3(0.7071, 0, 0.7071).rotated(Vector3.UP, 0.50), RECHTS.rotated(Vector3.UP, 0.50), Vector3.UP)
	hap = Basis(hap.x, Vector3.UP.cross(hap.x), Vector3.UP)
	v.draai(Vector3.ZERO, [[0, 0], [5.4, 0], [6.4, 1.1], [6.5, 3.9], [5.6, 5.2], [0, 5.3]], "korst", "kaas", {"rond": 0.2, "kl": func(q: Vector3, n: Vector3) -> Variant: return 1 if n.y > 0.9 and absf(Vector2(q.x, q.z).length() - 4.6) < 0.24 else 0})
	v.plaat(Vector3(0, 2.6, 0), [[-0.4, 0.0], [9.0, -4.6], [9.0, 4.6]], 4.0, "geel", "kaas", {"as": hap, "weg": true, "rond": 0.0, "toon": -2, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		for g: Array in [[2.2, 0.9, 0.62], [4.4, -0.9, 0.75], [3.6, 1.6, 0.42], [5.4, 1.1, 0.5], [1.5, -1.3, 0.42]]:
			if Vector2(q.x - g[0] - (0.4 if q.y > 0.0 else 0.0), q.z - g[1] * (1.0 if q.y > 0.0 else -1.0)).length() < g[2]: return 2
		return 0})
	if b:                                          # het is er warm: hij smelt een beetje
		v.T = Transform3D.IDENTITY
		for q: Array in [[6.0, 1.6, -0.6, -2.4, 0.75], [1.2, 1.6, 6.1, -1.5, 0.7], [-3.0, 1.9, 5.4, -3.0, 0.8]]:
			v.staf(Vector3(q[0], q[1], q[2]), Vector3(q[0] * 1.03, q[3] - 0.9 * v.tel, q[2] * 1.03), q[4] * 0.8, q[4], "korst", "smelt", {"vloei": 0.6})

static func _touw(v: Vat, b: bool) -> void:
	v.maat = 1.06
	v.hand = Vector3(3.2, 2.4, 3.2)
	if b: v.T = Transform3D(Basis(VOOR, 0.14), Vector3(0, -1.4, 0))
	var draai_ := func(q: Vector3, _n: Vector3) -> Variant:
		var a := atan2(q.z, q.x)
		var f := atan2(q.y, Vector2(q.x, q.z).length() - 4.9)
		return 1 if fposmod(a * 22.0 / TAU + f * 1.3 / TAU, 1.0) < 0.34 else -1
	for i in 3: v.ring(Vector3([0.1, -0.2, 0.15][i], 1.1 + i * 1.75, [-0.1, 0.2, 0.0][i]), 4.9 - i * 0.22, 1.10, "deeg", "lus%d" % i, {"kl": draai_, "hoek": Vector3([0.0, 0.05, -0.05][i], i * 0.7, 0.03)})
	var langs := func(q: Vector3, _n: Vector3) -> Variant: return 1 if fposmod((q.x - q.z + q.y * 1.4) * 0.55, 1.0) < 0.36 else -1
	var p := [Vector3(1.6, 5.2, 4.2), Vector3(4.6, 3.6, 4.0), Vector3(6.6, 1.0, 2.4), Vector3(8.4, 0.9, -0.6), Vector3(9.8, 0.9, -1.6)] if not b else [Vector3(3.6, 4.8, -3.0), Vector3(6.0, 3.6, -4.2), Vector3(6.9, 0.4, -4.9), Vector3(6.8, -3.8, -4.8), Vector3(7.2, -6.0, -5.1)]
	v.draad(p, 1.0, "deeg", "eind", {"kl": langs})
	var e: Vector3 = p[4]
	var d: Vector3 = (p[4] - p[3]).normalized()
	v.bol(e, Vector3(1.25, 1.25, 1.25), "stof_r", "knoop")
	for k: float in [-0.5, 0.1, 0.6]: v.staf(e + d * 0.8, e + d * 2.9 + (RECHTS if b else VOOR) * k * 1.5, 0.45, 0.25, "deeg", "rafel")

static func _spiegel(v: Vat, b: bool) -> void:
	v.maat = 1.0
	v.hand = Vector3(0.3, 3.2, 0.9)
	v.T = stel(Vector3(-1.9, 11.4, -2.9), Vector3(0.74, -0.06, -0.66), Vector3(0.62, 0.42, 0.58)) if not b else stel(Vector3(-0.9, 1.0, 0.9), Vector3(0.24, 0.06, 0.97).cross(Vector3(0, 1, 0)) * -1.0, Vector3(0.05, 1, 0.1))
	var kx := 1.0
	if b: v.T = Transform3D(Basis(Vector3(-0.18, 0.0, 0.98).normalized(), Vector3(-0.98, 0.0, -0.18).normalized(), Vector3.UP), Vector3(-1.2, 1.0, 1.2)) * Transform3D(Basis(Vector3(0, 0, 1), -0.55), Vector3.ZERO)
	v.plaat(Vector3.ZERO, cirkel(1.0, 24, 4.6 * kx, 5.5), 0.55, "goud", "lijst", {"rond": 0.3})
	v.plaat(Vector3(0, 0, 0.35), cirkel(1.0, 24, 3.5 * kx, 4.4), 0.45, "water", "glas", {"rond": 0.08, "toon": -1, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		var s := q.x + q.y * 0.8
		if b: return -1 if Vector2((q.x + 0.4) / 2.0, (q.y - 0.6) / 1.1).length() < 1.0 or Vector2((q.x - 0.9) / 1.3, (q.y + 0.2) / 0.9).length() < 1.0 else 1      # er drijft een wolk in
		return -2 if absf(s - 0.9) < 0.55 or absf(s - 2.3) < 0.28 else 0})
	v.bol(Vector3(0, 6.0, 0), Vector3(1.0, 0.9, 0.7), "goud", "top")
	for k: float in [-1.0, 1.0]: v.bol(Vector3(1.5 * k, 5.5, 0), Vector3(0.9, 0.7, 0.6), "goud", "top")
	v.draai(Vector3(0, -5.4, 0), [[0, 0.2], [1.3, 0.2], [0.8, -1.0], [0.95, -3.0], [1.2, -4.8], [0.8, -5.6], [1.1, -6.3], [0.7, -7.0], [0, -7.1]], "goud", "steel", {"rond": 0.14})

static func _deurknop(v: Vat, b: bool) -> void:       # met de plaat van de deur er nog aan, en een sleutelgat
	v.maat = 1.24
	v.hand = Vector3(1.4, 5.4, -0.6)
	# x = opzij, y = langs de plaat omhoog, z = de kant van de knop
	v.T = stel(Vector3(-0.6, 1.5, -0.2), Vector3(0.74, -0.04, -0.62), Vector3(0.42, 0.78, 0.36)) if not b else stel(Vector3(0.2, 0.4, -0.2), Vector3(0.52, 0, 0.85), Vector3(0.04, 1, 0.0))
	var omtrek := rondom([[0, 6.4], [1.9, 5.4], [2.9, 4.0], [2.6, 1.2], [2.9, -3.0], [2.2, -5.0], [0, -6.4], [-2.2, -5.0], [-2.9, -3.0], [-2.6, 1.2], [-2.9, 4.0], [-1.9, 5.4]], 3)
	v.plaat(Vector3.ZERO, omtrek, 0.42, "koper", "plaat", {"rond": 0.18, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		if q.z < 0.2: return 0
		if Vector2(q.x, q.y + 2.6).length() < 0.62 or (absf(q.x) < 0.30 + (-2.6 - q.y) * 0.10 and q.y < -2.6 and q.y > -4.3): return ["hout_d", 7]
		return 0})
	for y: float in [5.3, -5.4]: v.stempel(Vector3(0, y, 0.6), ["dl"], {"d": ["hout_d", 6], "l": ["koper", 1]}, {"diep": 0.8})
	var om := Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))
	v.draai(Vector3(0, 2.3, 0.4), lijn([[0, 0], [1.9, 0], [1.25, 0.8], [1.25, 1.6], [1.6, 2.2]]) + [[0, 2.4]], "goud", "knop", {"as": om, "rond": 0.1, "vloei": 0.6})
	v.bol(Vector3(0, 2.3, 4.9), Vector3(2.9, 2.9, 2.6), "goud", "knop", {"vloei": 0.6, "zacht": 0.9})

static func _deur(v: Vat, b: bool) -> void:
	v.hand = Vector3(0.6, 9, -3)
	# x = breed, y = hoog, z = naar voren
	v.T = stel(Vector3(0, 0, 0), Vector3(0.12, 0, -1), Vector3(1, 0, 0.12)) if not b else stel(Vector3(0.2, 0.9, -0.2), Vector3(0.52, 0, 0.85), Vector3(0, 1, 0.05)) * Transform3D(Basis.IDENTITY, Vector3(0, -9.6, 0))
	var paneel := func(q: Vector3, n: Vector3) -> Variant:
		if absf(n.dot(v.T.basis.z)) < 0.8: return 0
		for p: Array in [[-2.5, -5.4, 1.75, 3.2], [2.5, -5.4, 1.75, 3.2], [-2.5, 0.9, 1.75, 2.2], [2.5, 0.9, 1.75, 2.2]]:
			var d := Vector2(absf(q.x - p[0]) - p[2], absf(q.y - p[1]) - p[3])
			var m := maxf(d.x, d.y)
			if m < 0.0: return (2 if (q.y - p[1] > p[3] - 0.5 or q.x - p[0] < -p[2] + 0.45) else (-1 if (q.y - p[1] < -p[3] + 0.5 or q.x - p[0] > p[2] - 0.45) else 0))
		return 0
	v.doos(Vector3(0, 9.6, 0), Vector3(5.2, 9.6, 0.62), "groen_d", "deur", {"rond": 0.1, "kl": paneel})
	v.doos(Vector3(0, 15.6, 0.4), Vector3(3.7, 2.1, 0.40), "water", "ruit", {"rond": 0.06, "toon": -1, "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["groen_d", 2] if absf(q.x) < 0.34 or absf(q.x) > 3.4 or absf(q.y) > 1.8 else (-1 if absf(q.x + q.y * 0.8 - 2.0) < 0.5 or absf(q.x + q.y * 0.8 + 1.6) < 0.5 else 0)})
	v.staf(Vector3(-4.1, 8.0, 0.6), Vector3(-4.1, 8.0, 1.3), 0.4, 0.4, "goud", "knop")
	v.bol(Vector3(-4.1, 8.0, 1.6), Vector3(0.95, 0.95, 0.75), "goud", "knop")
	for y: float in [3.0, 16.0]: v.doos(Vector3(5.1, y, 0.2), Vector3(0.35, 0.9, 0.62), "ijzer", "scharnier%d" % int(y), {"rond": 0.08})

static func _tapijtkleur(s: float, z: float, half: float, breed: float) -> Variant:
	var d := minf(half - absf(s), breed - absf(z))
	if d < 0.5: return ["blauw_d", 3]
	if d < 1.0: return ["geel", 3]
	if d < 1.4: return 1
	var r := absf(fposmod(s, 4.4) - 2.2) * 1.0 + absf(z) * 0.8
	if r < 0.7: return ["geel", 3]
	if r < 1.5: return ["blauw_d", 3]
	return -1 if r < 2.0 else 0

static func _tapijt(v: Vat, b: bool) -> void:
	v.maat = 1.02
	v.hand = Vector3(-2, 3.6, 2)
	if not b:
		v.T = stel(Vector3(-2.2, 0.3, -1.2), Vector3(0.93, 0, -0.36), Vector3(0.36, 0, 0.93))      # x langs de rol, z naar voren
		v.doos(Vector3(0, 0, 4.9), Vector3(6.4, 0.26, 5.2), "stof_r", "vlak", {"rond": 0.06, "kl": func(q: Vector3, n: Vector3) -> Variant: return _tapijtkleur(q.z, q.x, 6.0, 6.4) if n.y > 0.7 else 1})
		v.bus(Vector3(0, 2.1, -0.4), 6.5, 2.3, 2.3, "stof_r", "rol", {"as": LANGS, "rond": 0.12, "kl": func(q: Vector3, n: Vector3) -> Variant:
			if absf(q.y) > 6.3:
				var s := Vector2(q.x, q.z).length() / 0.78 + atan2(q.z, q.x) / TAU
				return 3 if fposmod(s, 1.0) < 0.34 else ["papier", 4]
			var d := 6.5 - absf(q.y)
			return ["blauw_d", 3] if d < 0.5 else (["geel", 3] if d < 1.0 else 0)})
		for i in 9: v.staf(Vector3(-6.0 + i * 1.5, 0.1, 10.0), Vector3(-6.0 + i * 1.5 + (0.3 if i % 2 else -0.2), 0.0, 11.5), 0.34, 0.26, "room", "franje")
	else:                                          # het hangt over je hoofd, met de franje aan twee kanten
		v.T = Transform3D(Basis(RECHTS, Vector3.UP, RECHTS.cross(Vector3.UP)), Vector3(0, 0.6, 0))
		var boven: Array = []
		var onder: Array = []
		for i in 15:
			var s := -7.4 + i * 14.8 / 14.0
			var y := 1.2 - 0.014 * absf(s) * s * s * 0.9 - 0.02 * s * s
			boven.append([s * 0.92, y])
			onder.push_front([s * 0.90, y - 0.55])
		v.plaat(Vector3.ZERO, boven + onder, 4.9, "stof_r", "kleed", {"rond": 0.05, "kl": func(q: Vector3, n: Vector3) -> Variant: return _tapijtkleur(signf(q.x) * (absf(q.x) + absf(q.x) * absf(q.x) * 0.035), q.z, 8.6, 4.9) if absf(n.z) < 0.7 else 1})
		for k: float in [-1.0, 1.0]: for i in 6:
			var m := Vector3(6.75 * k, -5.4, -4.2 + i * 1.7)
			v.staf(m, m + Vector3(0.25 * k, -1.7, 0), 0.34, 0.26, "room", "franje")

static func _lepel(v: Vat, b: bool) -> void:
	v.maat = 0.92
	v.hand = Vector3(-4.6, 1.0, 4.2)
	v.T = plat(Vector3(0.6, 1.2, -0.6), -30.0, 0.30) if not b else stel(Vector3(0.1, 0.4, -0.1), Vector3(0.10, 1, -0.10), Vector3(0.68, 0.24, 0.68))
	var o := 0.0 if not b else 10.6
	var k := 1.0 if not b else 0.80
	v.bol(Vector3(o + 6.0, 0, 0), Vector3(4.0, 3.0 * k, 1.5), "staal", "bak", {"vloei": 0.8})
	v.bol(Vector3(o + 6.1, 0, 1.5), Vector3(3.4, 2.45 * k, 1.6), "staal", "bak", {"weg": true, "toon": 1})
	v.staf(Vector3(o + 2.6, 0, 0.2), Vector3(o - 7.4, 0, 0.5), 0.62, 0.55, "staal", "bak", {"vloei": 0.9})
	v.bol(Vector3(o - 8.6, 0, 0.5), Vector3(2.3, 1.15 * k, 0.55), "staal", "bak", {"vloei": 0.8})
	v.stempel(Vector3(o - 8.6, 0, 0.9), ["d.d", ".d."], {"d": ["staal", 5]})

static func _taart(v: Vat, b: bool) -> void:
	v.hand = Vector3(4.6, 0.8, 4.6)
	v.maat = 1.02
	if b: v.T = Transform3D(Basis(VOOR, -0.16 if v.tel == 0 else -0.09), Vector3(0, 0.3, 0))
	v.draai(Vector3.ZERO, [[0, 0], [4.0, 0], [7.4, 0.8], [7.5, 1.1], [4.4, 0.7], [0, 0.7]], "wit", "bord", {"rond": 0.14})
	v.draai(Vector3(0, 0.8, 0), [[0, 0], [5.4, 0], [5.4, 5.0], [0, 5.0]], "deeg", "taart", {"rond": 0.2, "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["room", 3] if absf(q.y - 2.1) < 0.42 else 0})
	var f := func(q: Vector3) -> float:            # het glazuur loopt er in tongen overheen
		var a := atan2(q.z, q.x)
		var rho := Vector2(q.x, q.z).length()
		var laag := 3.3 - 1.0 * sin(a * 7.0) - 0.5 * sin(a * 3.0 + 1.0) - (0.8 if b else 0.0)
		var d := Vector2(maxf(rho - 5.25, 0.0), maxf(maxf(q.y - 5.3, laag - q.y), 0.0)).length() - 0.55
		return d * 0.8
	v.eigen(Vector3(0, 0.8, 0), f, 8.0, "roze", "glazuur", {"toon": -1})
	for i in 7:
		var a := TAU * i / 7.0 + 0.2
		var m := Vector3(cos(a) * 3.9, 6.9, sin(a) * 3.9)
		v.bol(m + Vector3(0, 0.1, 0), Vector3(1.25, 0.6, 1.25), "room", "toef%d" % i)
		v.bol(m + Vector3(0, 1.1, 0), Vector3(0.95, 1.05, 0.95), "rood", "bes%d" % i)
		v.stempel(m + Vector3(0, 2.1, 0), ["gg"], {"g": ["groen", 3]})
	v.bol(Vector3(0, 7.2, 0), Vector3(1.6, 0.9, 1.6), "room", "toef")
	v.bol(Vector3(0, 8.6, 0), Vector3(1.2, 1.3, 1.2), "rood", "bes")
	v.stempel(Vector3(0, 9.9, 0), ["g.g", ".g."], {"g": ["groen", 3]}, {"vrij": true})
	if b:
		v.T = Transform3D.IDENTITY
		v.stempel(Vector3.ZERO, ["g.gg.", ".ggg.", "lrrrr", "rrwrr", ".rrr.", "..r.."], {"l": ["rood", 2], "r": ["rood", 3], "g": ["groen", 3], "w": ["geel", 2]}, {"vrij": true, "schuif": Vector2i(23, 11) if v.tel == 0 else Vector2i(25, 19)})

static func _ballon(v: Vat, b: bool) -> void:
	v.hand = Vector3(0.2, 3, -0.2)
	if b: v.T = Transform3D(Basis(VOOR, -0.10 if v.tel == 0 else 0.10), Vector3.ZERO)
	var h := 13.6 if not b else 14.4
	v.bol(Vector3(0, h + 3.2, 0), Vector3(5.3, 6.0, 5.3), "oranje", "ballon", {"vloei": 2.0, "zacht": 0.72})
	v.bol(Vector3(0, h - 0.6, 0), Vector3(2.4, 3.4, 2.4), "oranje", "ballon", {"vloei": 3.4, "zacht": 0.72})
	v.draai(Vector3(0, h - 5.2, 0), [[0, 0], [1.1, 0], [0.9, 0.5], [0.4, 1.3], [0, 1.3]], "oranje", "knoopje", {"toon": 1, "rond": 0.1})
	if b: v.draad([Vector3(0, h - 5.0, 0), Vector3(0.3, h - 8.0, -0.3), Vector3(-0.2, h - 11.0, 0.2), Vector3(0, -0.2, 0)], 0.26, "papier", "touw")
	else: v.draad([Vector3(0, h - 5.0, 0), Vector3(0.5, h - 7.0, -0.5), Vector3(-0.5, h - 9.4, 0.5), Vector3(0.2, 1.6, -0.2), Vector3(-0.9, 0.3, 0.9), Vector3(0.6, 0.3, 2.0), Vector3(2.2, 0.3, 0.8), Vector3(3.4, 0.3, -0.6)], 0.26, "papier", "touw")
	v.stempel(Vector3(2.6, h + 6.0, -0.9), ["..www", ".www.", "ww...", "w...."], {"w": ["oranje", 0]}, {"diep": 2.5})

static func _steen(v: Vat, b: bool) -> void:
	v.hand = Vector3(3, 3, 4)
	v.maat = 1.04
	if b: v.T = Transform3D(Basis(Vector3.UP, 1.9) * Basis(Vector3.RIGHT, 0.14), Vector3(0, -0.3, 0))
	var kl := func(q: Vector3, n: Vector3) -> Variant:
		if Ruis.punt(floori(q.x * 1.6), floori(q.y * 1.6) * 17 + floori(q.z * 1.6) * 131, 5) < 0.10: return 1
		if n.y > 0.45 and Ruis.vlek(q.x + 9.0, q.z + 4.0, 3.0, 7) > 0.62: return ["groen", 4]
		return 0
	v.doos(Vector3(-0.8, 3.2, 0), Vector3(5.6, 3.3, 4.5), "steen", "steen", {"rond": 2.0, "vloei": 2.2, "hoek": Vector3(0.10, 0.35, -0.12), "kl": kl})
	v.doos(Vector3(3.2, 2.3, 1.6), Vector3(3.2, 2.4, 3.2), "steen", "steen", {"rond": 1.4, "vloei": 1.6, "hoek": Vector3(0.1, -0.3, 0.2), "kl": kl})
	v.doos(Vector3(-3.6, 2.2, 2.0), Vector3(3.0, 2.3, 2.8), "steen", "steen", {"rond": 1.3, "vloei": 1.6, "hoek": Vector3(-0.1, 0.6, 0), "kl": kl})
	v.draad([Vector3(1.0, 6.7, -0.8), Vector3(1.8, 6.4, 1.0), Vector3(1.4, 5.4, 3.2), Vector3(2.2, 4.2, 4.4)], 0.30, "", "steen", {"weg": true, "vloeiend": false})
	if b:
		v.T = Transform3D.IDENTITY
		v.stempel(Vector3.ZERO, [".s......", "ss....s.", "........", "...s...."], {"s": ["steen", 4]}, {"vrij": true, "schuif": Vector2i(18, 9)})
		v.stempel(Vector3.ZERO, ["s...", "..ss", "..s.", "...."], {"s": ["steen", 4]}, {"vrij": true, "schuif": Vector2i(-20, 10)})

static func _vogelkooi(v: Vat, b: bool) -> void:
	v.dun = true
	v.maat = 1.12
	v.hand = Vector3(0, 17.4, 0)
	if b: v.T = Transform3D(Basis(VOOR, -0.20 if v.tel == 0 else 0.12), Vector3(-0.3, 0.3, 0.3))
	v.draai(Vector3.ZERO, [[0, 0], [5.0, 0], [5.2, 0.5], [5.0, 1.5], [4.6, 1.5], [4.5, 0.9], [0, 0.9]], "goud", "bodem", {"rond": 0.1, "kl": func(q: Vector3, n: Vector3) -> Variant: return ["hout", 4] if n.y > 0.7 and Vector2(q.x, q.z).length() < 4.5 else 0})
	for i in 12:
		if i in [1, 2]: continue                     # hier is het deurtje
		var a := TAU * i / 12.0
		var r := Vector3(cos(a), 0, sin(a))
		var achter := r.x + r.z < -0.1
		v.draad([r * 4.8 + Vector3(0, 1.2, 0), r * 4.8 + Vector3(0, 7.6, 0), r * 4.3 + Vector3(0, 10.2, 0), r * 2.6 + Vector3(0, 12.6, 0), r * 0.4 + Vector3(0, 13.6, 0)], 0.23, "goud", "achter" if achter else "voor", {"toon": 2 if achter else 0})
	v.ring(Vector3(0, 7.8, 0), 4.8, 0.30, "goud", "voor")
	v.draai(Vector3(0, 13.2, 0), [[0, 0], [1.3, 0], [1.2, 0.7], [0, 1.2]], "goud", "dop")
	v.ring(Vector3(0, 16.0, 0), 1.5, 0.34, "goud", "ring", {"as": Basis(RECHTS, VOOR, RECHTS.cross(VOOR))})
	# het stokje, aan twee draadjes
	var s := (0.5 if v.tel == 0 else -0.6) if b else 0.0
	v.staf(Vector3(-2.0 + s, 5.6 - s, 2.0 - s), Vector3(2.0 + s, 5.6 + s, -2.0 - s), 0.42, 0.42, "hout_d", "stok")
	for k: float in [-1.0, 1.0]: v.staf(Vector3(1.9 * k + s, 5.6 + s * k, -1.9 * k - s), Vector3(0.5 * k, 12.6, -0.5 * k), 0.15, 0.15, "goud", "stok", {"toon": 2})
	# het deurtje staat open
	var t := v.T
	v.T = t * Transform3D(Basis(Vector3.UP, 0.35), Vector3(4.8, 0, 0.2))
	v.draad([Vector3(0, 1.8, 0), Vector3(0, 7.2, 0), Vector3(3.2, 7.2, 1.2), Vector3(3.2, 1.8, 1.2), Vector3(0, 1.8, 0)], 0.26, "goud", "deurtje", {"vloeiend": false})
	v.staf(Vector3(1.6, 1.8, 0.6), Vector3(1.6, 7.2, 0.6), 0.2, 0.2, "goud", "deurtje")
	v.T = t
