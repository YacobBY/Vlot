# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Gladde losse dingen: vormen in een `Vat`, met het licht en de omlijning van de dieren. Overgenomen van onderdelen/tas7.gd (de tas van Tenzij), zodat Los niet verandert als de tas verandert.
## Maat van de plekken: x naar rechtsonder, y omhoog, z naar linksonder; pixel = (x - z) * 2, x + z - 2y. Vormen met dezelfde groep `g` horen bij elkaar; tussen twee groepen komt een lijntje.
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
	# van Los: de pan en de pen van het dashuis, de lepel en het bordje van Koe, soep, sneeuw, en het vest
	"panrood": ["#D9665C", GLANS], "email": ["#FBF7EF", GLANS], "greep": ["#5E586E", GLANS], "penblauw": ["#4F78C4", GLANS], "pengoud": ["#F2C04E", METAAL], "inkt": ["#3E63B4", GLANS],
	"soep": ["#F2A850", MAT], "wortel": ["#EE7F3B", MAT], "prei": ["#9CCB7C", MAT], "lepelhout": ["#D8A262", MAT], "plank": ["#F1D6AA", MAT], "touw": ["#8D6752", MAT],
	"kaart": ["#FFF6E4", MAT], "zegel": ["#E0685E", MAT], "sneeuw": ["#F4F7FD", MAT], "vest": ["#CF5048", MAT], "vest_d": ["#A93C40", MAT], "knoop": ["#F3D9A0", GLANS], "stro": ["#E9C46E", MAT], "vacht": ["#8FA6CC", MAT],
	"glasblauw": ["#CFE8F3", GLANS], "punt": ["#8C7464", MAT], "mest": ["#8A6248", MAT], "doek": ["#8FBDE6", MAT], "room2": ["#FFF4DF", MAT], "huid": ["#F5B3AC", MAT], "adder": ["#74AD8C", MAT],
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
	var zacht := 1.0                   ## onder de 1: minder verschil tussen licht en schaduw, voor iets groots en ronds

	## Hoe ver een punt van deze vorm is (ongeveer); binnen is het min.
	func af(q: Vector3) -> float:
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
		vormen.append(w)
		return w

	func _t(m: Vector3, o: Dictionary) -> Transform3D:
		return T * Transform3D(o["as"] if o.has("as") else Basis.from_euler(o.get("hoek", Vector3.ZERO)), m)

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
					van = maxf(van, w.m.y + w.straal)
					tot = minf(tot, w.m.y - w.straal)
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
		if not dun: _netjes(wie, gr, toon, diep, b, h)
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

	## Uitstekende pixels gaan weg, gaatjes van een pixel gaan dicht.
	static func _netjes(wie: Array, gr: PackedInt32Array, toon: PackedInt32Array, diep: PackedFloat32Array, b: int, h: int) -> void:
		for y in range(1, h - 1):
			for x in range(1, b - 1):
				var j := y * b + x
				var buur := -1
				var tel := 0
				for o: int in [1, -1, b, -b]:
					if gr[j + o] >= 0:
						tel += 1
						buur = j + o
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

