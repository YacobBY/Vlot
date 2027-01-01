# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het magazijn zelf: een wand van planken tot aan het plafond, vol dingen die niemand kwam ophalen, een rond raampje hoog in de hoek, en de houten vloer. Het is er schemerig;
## door het raampje valt een straal laag zonlicht, precies op de open plek in het midden.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const M := preload("maten.gd")
const S := preload("spullen.gd")
const Ruis := preload("res://kern/ruis.gd")

# ------------------------------------------------------------------ licht

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func _om(x: float, y: float, m: Vector2, r: Vector2) -> float: return _val(Vector2((x - m.x) / r.x, (y - m.y) / r.y).length())

const DOEL := Vector2(130, 214)            ## hier valt de straal

## Hoe diep in de straal, 0 tot 1.
static func straal(x: float, y: float) -> float:
	var w := Vector2(M.RAAM)
	var d := (DOEL - w).normalized()
	var q := Vector2(x, y) - w
	var langs := q.dot(d)
	if langs < 0.0: return 0.0
	var half := 14.0 + langs * 0.085
	return clampf((half - absf(q.dot(d.orthogonal()))) * 0.30, 0.0, 1.0) * clampf((w.distance_to(DOEL) + 26.0 - langs) / 26.0, 0.0, 1.0)

static func stil(x: int, y: int) -> float:
	var l := 3.0
	l += 1.1 * clampf((30.0 - y) / 150.0, 0.0, 1.0)
	l += 0.7 * clampf((56.0 - x) / 70.0, 0.0, 1.0)
	l += 0.9 * clampf((y - 322.0) / 50.0, 0.0, 1.0)
	l -= 1.7 * _om(x, y, Vector2(130, 206), Vector2(92, 66))
	l -= 0.7 * _om(x, y, Vector2(232, 30), Vector2(60, 60))
	l -= 0.6 * _om(x, y, Vector2(140, 318), Vector2(150, 40))
	return l

## De zon valt op de achterkant van de plank: een schuine ovaal, met de schaduw van het kruis uit het raampje erin. 0 tot 1.
static func zonvlek(x: float, y: float) -> float:
	var q := (Vector2(x, y) - DOEL) / Vector2(33.0, 27.0)
	q.x += q.y * 0.22
	if q.length() > 1.0: return 0.0
	if absf(q.x + q.y * 0.1) < 0.055 or absf(q.y - q.x * 0.12) < 0.065: return 0.25
	return 1.0

static func licht(x: int, y: int) -> float:
	var l := stil(x, y)
	var plek := x >= M.PLEK[0] and x < M.PLEK[2] and y >= M.PLEK[1] and y < M.PLEKBLAD
	l -= 1.25 * straal(x + 0.5, y + 0.5)
	if plek: l -= 1.3 * zonvlek(x + 0.5, y + 0.5)
	elif y >= M.PLEKBLAD and y < M.PLEK[3] + 1: l -= 1.1 * _om(x, y, Vector2(118, 243), Vector2(52, 30))
	return maxf(-1.0, l)

# ------------------------------------------------------------------ tekenen

## Alles wat vast is, met `M.BOVEN` rijen erbij aan de bovenkant.
static func teken() -> Vel:
	var v := Vel.new(270, 360 + M.BOVEN)
	_achterkant(v, M.BOVEN)
	_raam(v, M.BOVEN)
	_vloer(v, M.BOVEN)
	_loper(v, M.BOVEN)
	_vol(v, M.BOVEN)
	_planken(v, M.BOVEN)
	_open_plek(v, M.BOVEN)
	_schaduwen(v, M.BOVEN)
	return v

static func _kolom(x: int) -> int: return 0 if x < 69 else 1 if x < 197 else 2

## De achterkant van de planken: brede planken in diep pruimbruin, donker onder elke plank. Rechts, bij het raampje en het luikje, is het gewoon de muur.
static func _achterkant(v: Vel, o: int) -> void:
	for y in range(-o, M.VLOER):
		for x in 270:
			var k := _kolom(x)
			var q: Array = M.KOLOMMEN[k]
			if k == 2 and (y < 62 or y > 116 and y < 209):                            # de muur
				var t := 4
				var vlek := Ruis.vlek(x * 1.0, y * 1.0, 13.0, 8)
				if vlek > 0.80: t += 1
				elif Ruis.punt(floori((x + y * 3) / 5.0), y, 3) < 0.04: t += 1
				if y >= 117 and y < 121 or y < 62 and x < 203: t += 1
				if x > 260: t += 1
				v.zet(x, y + o, R.KAFT, t)
				continue
			var t := 5
			if posmod(x + k * 5, 15) == 0: t = 7
			elif Ruis.punt(x, floori((y + 200) / 7.0), 4) < 0.09: t += 1
			for onder: int in q[2]:                                                   # donkerder vlak onder een plank
				var d := y - onder - M.DIK
				if d >= 0 and d < 5: t += 2
				elif d >= 5 and d < 12: t += 1
			if q[1] - x < 6: t += 1
			v.zet(x, y + o, R.PRUIM, t)

## Een rond raampje met een kruis, en een lucht vol laag goud licht.
static func _raam(v: Vel, o: int) -> void:
	var m := Vector2(M.RAAM)
	for y in range(int(m.y) - 23, int(m.y) + 24):
		for x in range(int(m.x) - 23, int(m.x) + 24):
			var q := Vector2(x + 0.5, y + 0.5) - m
			var r := q.length()
			if r > M.RAAM_R + 5.0: continue
			if r > M.RAAM_R:
				var t := 2 if q.dot(Vector2(0.6, -0.8)) > 4.0 else 4 if q.dot(Vector2(0.6, -0.8)) > -8.0 else 5
				if r > M.RAAM_R + 4.0: t += 3
				elif r < M.RAAM_R + 1.0: t += 2
				if absf(fposmod(q.angle() / TAU * 12.0, 1.0) - 0.5) > 0.44 and r > M.RAAM_R + 1.0: t += 2
				v.zet(x, y + o, R.MARMER, t)
			elif absf(q.x) < 1.2 or absf(q.y) < 1.2: v.zet(x, y + o, R.NOOT, 4 if q.x > -0.5 else 5)
			else: v.kleur(x, y + o, Color("#FFF6D6") if q.distance_to(Vector2(6, -5)) < 5.4 else [Color("#FBDDA8"), Color("#FDE6B6"), Color("#FFEFC6")][clampi(int((q.y + 17.0) / 11.0), 0, 2)])

## De vloer: brede oude planken, hoe dichterbij hoe breder.
static func _vloer(v: Vel, o: int) -> void:
	var naad := [302, 309, 318, 329, 342, 358, 376]
	for i in naad.size() - 1:
		for y in range(naad[i], mini(naad[i + 1], 360)):
			for x in 270:
				var lang := 74 + i * 13
				var p := x + int(Ruis.punt(i, 3, 19) * 150.0)
				var nr := p / lang
				var in_ := p % lang
				var t := 3 + int(Ruis.punt(nr, i, 5) < 0.45)
				if y == naad[i]: t += 2
				elif y == naad[i] + 1: t -= 1
				elif in_ == 0: t += 2
				elif Ruis.punt(floori((x + nr * 13) / (9.0 + i)), y, 21) < 0.12: t += 1
				if in_ in [3, lang - 4] and y == (naad[i] + naad[i + 1]) / 2: t += 2
				v.zet(x, y + o, R.HOUT, t)

## Een lange loper, op de plek waar iedereen altijd staat te wachten is hij kaal.
static func _loper(v: Vel, o: int) -> void:
	var boven := 313
	var onder := 350
	for y in range(boven, onder):
		var t := (y - boven) / float(onder - boven)
		var l := lerpf(62.0, 44.0, t)
		var r := lerpf(208.0, 226.0, t)
		for x in range(int(l) - 5, int(r) + 6):
			var opzij := minf(x + 0.5 - l, r - x - 0.5)
			if opzij < 0.0:
				if opzij > -4.0 and y % 3 != 0 and y < onder - 1: v.zet(x, y + o, R.KAFT, 4)      # franje
				continue
			var rand := minf(opzij, minf(y - boven, onder - 1 - y) * 1.5)
			var rij: Array = R.ROOD
			var toon := 5
			if rand < 2.0: toon = 6
			elif rand < 6.0:
				rij = R.PETROL
				toon = 4 if posmod(int(x - 135 if opzij > rand else y * 2), 8) < 5 else 3
			elif rand < 7.5: rij = R.GOUD; toon = 4
			else:
				var u := Vector2((fposmod(x + 0.5 - 135.0 + 14.0, 28.0) - 14.0) / 11.0, (y + 0.5 - 331.5) / 8.0)      # een rij ruiten
				var d := absf(u.x) + absf(u.y)
				if d < 0.34: rij = R.GOUD; toon = 4
				elif d < 0.72: rij = R.PETROL; toon = 4
				elif d < 0.95: toon = 4
			var kaal := Vector2((x - 128.0) / 54.0, (y - 332.0) / 15.0).length() + 0.7 * (Ruis.vlek(x * 1.0, y * 2.0, 9.0, 3) - 0.5)
			if kaal < 0.62 and (x + y) % 2 == 0: rij = R.KAFT; toon = 4                     # hier zie je de draden
			if (x + y * 2) % 5 == 0 and rij != R.KAFT: toon += 1                           # geweven
			v.zet(x, y + o, rij, toon)
		v.tint(int(l) - 6, y + o, 1)
	for x in range(44, 226): v.tint(x, onder + o, 1)

## De planken en de staanders, over de spullen heen.
static func _planken(v: Vel, o: int) -> void:
	for k in 3:
		var q: Array = M.KOLOMMEN[k]
		for y0: int in q[2]:
			for x in range(q[0], q[1]):
				for d in M.DIK:
					var t: int = [2, 4, 4, 5, 7][d]
					if d in [1, 2, 3] and Ruis.punt(floori((x + y0 * 7) / 9.0), y0 + d, 6) < 0.2: t += 1
					v.zet(x, y0 + d + o, R.HOUT, t)
	for q: Array in M.STIJLEN:
		for y in range(-o, M.VLOER):
			for x in range(q[0], q[1]):
				var u: int = x - q[0]
				var t: int = [6, 4, 4, 3, 3, 2][u]
				if u in [1, 2, 3, 4] and Ruis.punt(x, floori((y + 200) / 8.0), 7) < 0.15: t += 1
				if posmod(y + 200, 48) == 20 and u in [2, 3]: t = 7                           # spijkers
				v.zet(x, y + o, R.HOUT, t)
			if q[0] > 0 and y < M.VLOER: v.tint(q[0] - 1, y + o, 1)
	for x in 270: for d in 3: v.zet(x, M.VLOER - 3 + d + o, R.HOUT, [3, 5, 7][d])

## De plek in het midden. Van deze plank zie je de bovenkant, en op de achterkant zit een oud, licht stuk hout waar een regel op kan.
static func _open_plek(v: Vel, o: int) -> void:
	var q: Array = M.PLEK
	for y in range(M.PLEKBLAD, q[3] + 7):
		for x in range(q[0], q[2]):
			var t := 2
			if y < q[3]:
				t = 2 + int(Ruis.punt(floori((x + y * 9) / 15.0), y, 12) < 0.25) + int(y < M.PLEKBLAD + 2)
			else: t = [1, 3, 3, 4, 4, 5, 7][y - q[3]] + int(y > q[3] and Ruis.punt(floori((x + y * 5) / 11.0), y, 6) < 0.2)
			v.zet(x, y + o, R.HOUT, t)

static func _schaduwen(v: Vel, o: int) -> void:
	for x in 270:
		for y in range(M.VLOER, M.VLOER + 9): v.tint(x, y + o, 2 if y < M.VLOER + 4 else 1)

# ------------------------------------------------------------------ wat er allemaal ligt

static func _vol(v: Vel, o: int) -> void:
	# --- links, van boven naar beneden: achter de ladder alleen wat je half mag zien
	_doos(v, 20, -30 + o, 26, 20, R.PETROL); _doos(v, 48, -30 + o, 24, 30, R.ROOD)
	S.hoed(v, 46, 26 + o, "stro", R.PETROL); _doos(v, 18, 26 + o, 20, 22, R.LILA)
	S.hoed(v, 47, 74 + o, "hoog", R.IJZER, 4); S.kaartje(v, 57, 52 + o, 2, 5)
	for i in 3: S.paraplu(v, 10 + i * 6, 74 + o, -3 + i * 3, 46 - i * 4, [R.ROOD, R.PETROL, R.GOUD][i], 4, "knop")
	_boeken(v, 6, 124 + o, 14, 5)
	S.beer(v, 45, 186 + o); S.kaartje(v, 54, 170 + o, 3, 4)
	_boeken(v, 6, 186 + o, 20, 9)
	_boeken(v, 6, 248 + o, 18, 3)
	for r in 2: for k in 2: _la(v, 5 + k * 31, 256 + r * 23 + o, 29, 21)
	# --- midden, hoog
	_hoedendoos(v, 92, 36 + o, 30, 17, R.ROOD); _hoedendoos(v, 90, 19 + o, 24, 13, R.BLAUW)
	S.hoed(v, 128, 36 + o, "bolhoed", R.KAFT, 3); S.wereldbol(v, 168, 36 + o)
	_doos(v, 100, -20 + o, 40, 30, R.KAFT); _doos(v, 150, -20 + o, 34, 22, R.GROEN)
	S.kooi(v, 160, 94 + o); S.kaartje(v, 170, 78 + o, 3, 4)
	S.hoed(v, 183, 94 + o, "pet", R.ROOD, 4)
	# --- midden, onder de tuba: losse handschoenen aan een lijntje, een bal en een schaats
	v.slinger([[74, 101 + o], [96, 105 + o], [120, 101 + o]], 1.2, R.KAFT, 3, {"lijn": false})
	for q: Array in [[81, 104, R.ROOD, true], [96, 106, R.LILA, false], [111, 104, R.GOUD, true]]:
		_hangt(v, q[0], q[1] + o, q[2], q[3])
	S.bal(v, 84, 150 + o, 8.0, R.ROOD, R.PAPIER); _schaats(v, 106, 150 + o)
	S.koffer(v, 170, 150 + o, 40, 20, R.NOOT, 4); S.kaartje(v, 187, 134 + o, 1, 2)
	S.koffer(v, 166, 125 + o, 28, 13, R.PETROL, 4)
	# --- de open plek: paraplu's aan allebei de kanten
	S.paraplu(v, 76, 242 + o, 1, 70, R.PETROL, 4); S.paraplu(v, 85, 243 + o, -4, 62, R.KAFT, 4, "knop", R.NOOT)
	S.kaartje(v, 78, 196 + o, 1, 4)
	S.paraplu(v, 190, 242 + o, -2, 72, R.LILA, 4); S.paraplu(v, 183, 243 + o, 4, 62, R.GROEN, 4, "knop", R.NOOT)
	# --- midden onder: kratten met sokken, met niets bijzonders, en met laarzen
	for q: Array in [[82, 1.0, R.ROOD, R.PAPIER], [91, -1.0, R.BLAUW, R.GOUD], [99, 1.0, R.GROEN, R.ROOD], [107, -1.0, R.LILA, R.PAPIER]]: S.sok(v, q[0], 280 + o, q[1], q[2], q[3])
	S.krat(v, 76, 276 + o, 114, 300 + o)
	S.krat(v, 118, 272 + o, 152, 300 + o, R.NOOT, 5)
	S.laars(v, 163, 284 + o, R.PETROL, 4); S.laars(v, 180, 286 + o, R.ROOD, 4, -1.0)
	S.krat(v, 156, 280 + o, 191, 300 + o)
	# --- rechts
	_doos(v, 246, 62 + o, 26, 12, R.ROOD)
	S.laars(v, 212, 112 + o, R.GOUD, 5); S.kaartje(v, 210, 92 + o, 0, 6)
	_lantaarn(v, 240, 112 + o); _vaas(v, 256, 112 + o, R.BLAUW)
	S.koffer(v, 233, 300 + o, 58, 34, R.ROOD, 5); S.kaartje(v, 246, 270 + o, 3, 5)

static func _doos(v: Vel, x: float, y: float, b: float, h: float, rij: Array) -> void:
	v.blok(x - b * 0.5, y - h, x + b * 0.5, y, rij, 5)
	v.blok(x - b * 0.5 - 1, y - h - 1, x + b * 0.5 + 1, y - h + 4, rij, 4)
	v.blok(x - 4, y - h * 0.55, x + 4, y - h * 0.55 + 5, R.PAPIER, 2, {"lijn": false})

static func _hoedendoos(v: Vel, x: float, y: float, b: float, h: float, rij: Array) -> void:
	v.blok(x - b * 0.5, y - h, x + b * 0.5, y, rij, func(px: int, _y: int) -> int: return 5 if posmod(px, 6) < 3 else 3, {"rond": 1.0})
	v.blok(x - b * 0.5 - 1, y - h - 1, x + b * 0.5 + 1, y - h + 4, rij, 4, {"rond": 1.0})

static func _boeken(v: Vel, x: int, y: int, breed: int, zaad: int) -> void:
	var px := x
	var i := 0
	while px < x + breed:
		var d := 3 + Ruis.heel(i, zaad, 1) % 3
		v.blok(px, y - 18 - Ruis.heel(i, zaad, 2) % 9, px + d, y, [R.ROOD, R.PETROL, R.KAFT, R.LILA][Ruis.heel(i, zaad, 3) % 4], 5)
		px += d
		i += 1

static func _la(v: Vel, x: int, y: int, b: int, h: int) -> void:
	v.blok(x, y, x + b, y + h, R.NOOT, 4)
	v.blok(x + 3, y + 3, x + b - 3, y + h - 3, R.NOOT, 4)
	v.blok(x + b / 2 - 5, y + 5, x + b / 2 + 5, y + 10, R.PAPIER, 3, {"kant": false})
	v.ov(x + b / 2, y + 14, 1.8, 1.6, R.KOPER, 2)

## Een handschoen aan een knijper.
static func _hangt(v: Vel, x: float, y: float, rij: Array, want: bool) -> void:
	S.handschoen(v, x, y + 3, 180.0, rij, 4, want, R.PAPIER)
	v.blok(x - 1, y - 3, x + 1, y + 4, R.HOUT, 2)

static func _schaats(v: Vel, x: float, y: float) -> void:
	v.slinger([[x - 11, y - 3], [x - 9, y - 1], [x + 9, y - 1], [x + 13, y - 4]], 1.8, R.IJZER, 1)
	for xx: float in [-6.0, 5.0]: v.blok(x + xx - 1, y - 5, x + xx + 1, y - 1, R.IJZER, 3, {"lijn": false})
	v.vh([[x - 9, y - 19], [x - 1, y - 19], [x, y - 11], [x + 9, y - 9], [x + 10, y - 5], [x - 9, y - 5]], R.PAPIER, 3)
	for i in 3: v.st([[x - 3, y - 17 + i * 3], [x + 0.6, y - 16 + i * 3]], 1.0, R.ROOD, 4, {"lijn": false, "kant": false})

static func _lantaarn(v: Vel, x: float, y: float) -> void:
	v.slinger([[x - 6, y - 22], [x, y - 31], [x + 6, y - 22]], 1.4, R.IJZER, 4)
	v.vh([[x - 6, y - 20], [x - 3, y - 25], [x + 3, y - 25], [x + 6, y - 20]], R.IJZER, 4)
	v.blok(x - 5, y - 20, x + 5, y - 3, R.BLAUW, 4)
	v.blok(x - 1, y - 20, x + 1, y - 3, R.IJZER, 5, {"lijn": false})
	v.blok(x - 7, y - 4, x + 7, y, R.IJZER, 4, {"rond": 1.0})

static func _vaas(v: Vel, x: float, y: float, rij: Array) -> void:
	v.vh([[x - 3, y - 20], [x + 3, y - 20], [x + 2.4, y - 15], [x + 6.4, y - 9], [x + 4, y], [x - 4, y], [x - 6.4, y - 9], [x - 2.4, y - 15]], rij, func(px: int, py: int) -> int: return 4 + int(px < x - 2) - int(posmod(py, 6) == 0))
