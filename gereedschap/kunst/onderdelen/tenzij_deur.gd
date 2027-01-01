# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De sluisdeur van dichtbij (Tenzij, verhaal 2, hoofdstukje 4 en 5), in beeld/tenzij_deur.png + .json. `bak.sh tenzij_deur`. In de plek sluiskade staat de deur achter het water; hier sta je er met je rug tegenaan.
##   achter            het hele beeld, 270 x 360, (0, 0) = linksboven. Onderaan de stenen van de kade
##   boven             de deur gaat boven het beeld verder (270 x 120): voor hoge telefoons, op (0, -120)
##   scheur            over `achter`, op anker.scheur. straal#klein0 #klein1 = het dunne straaltje, straal#0 #1 #2 = zo spuit het als ze loslaten (om en om, 140 ms)
##   plank             van Raaf: dan zie je de scheur niet meer          lap#1 tot en met #6     zo timmert Bever hem dicht; bij #6 is de deur klaar
##   oudbord           het oudste bordje, leeg (de letters in anker.oudbord_tekst). oudbord#weg = alleen nog de twee putjes, als Bever het losgebeten heeft
## Alles heeft (0, 0) in zijn midden; `anker.<ding>` zegt waar dat midden komt, in pixels van `achter`. anker.staan = zes plekken vlak voor de deur, voor wie duwt: reiger@duwt, otter@duwt, wezel@duwt, schildpad@duwt, raaf@duwt, bever@duwt (in dieren/).
const S := preload("res://onderdelen/tenzij_spul.gd")
const D := preload("res://onderdelen/tas7.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")

# de kleuren van de deur en de kade in plekken/sluiskade, van licht naar donker
const DEUR := [Color("#6E6A8C"), Color("#595266"), Color("#484256"), Color("#3B3649"), Color("#312C3E"), Color("#282434"), Color("#211D2B"), Color("#1A1723")]
const IJZER := [Color("#A7A2C0"), Color("#8883A5"), Color("#6E6A8C"), Color("#5A5776"), Color("#494764"), Color("#3D3C55"), Color("#1A1723")]
const NAT := [Color("#5B94A3"), Color("#48686E"), Color("#3C5264"), Color("#333F55")]
const STOEP := [Color("#FFF6E2"), Color("#FAEAD4"), Color("#F0DBC6"), Color("#E2C9BA"), Color("#CFB4B0"), Color("#B69DA7"), Color("#9A869D")]
const VERS := [Color("#E8C392"), Color("#D2A775"), Color("#B98B62"), Color("#9C7156")]
const GROEN := [Color("#88AF77"), Color("#6D9775")]

const B := 270
const H := 360
const VOET := 262                                          ## hier raakt de deur de grond
const BALKEN := [18, 126, 226]
const DIK := 24
const MIDDEN := 232                                        ## waar de twee deuren elkaar raken
const ANKER := {"scheur": [74, 134], "straal": [74, 210], "plank": [72, 140], "lap": [68, 136], "oudbord": [158, 84], "oudbord_tekst": [-44, -22, 88, 34], "staan": [[20, 288], [60, 294], [102, 288], [148, 285], [198, 290], [242, 286]]}

static func platen() -> Dictionary:
	var uit := {"achter": _achter.bind(0, H), "boven": _achter.bind(-120, 120), "scheur": _scheur, "plank": _plank, "oudbord": _oudbord.bind(true), "oudbord#weg": _oudbord.bind(false)}
	for i in 2: uit["straal#klein%d" % i] = _straal.bind(i, true)
	for i in 3: uit["straal#%d" % i] = _straal.bind(i, false)
	for i in 6: uit["lap#%d" % (i + 1)] = _lap.bind(i + 1)
	return uit

static func bak(uit: String) -> void:
	var d := platen()
	var namen: Array = d.keys()
	var klaar := []
	klaar.resize(namen.size())
	var een := func(i: int) -> void: klaar[i] = (d[namen[i]] as Callable).call()
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(een, namen.size(), 6))
	var p := {}
	for i in namen.size(): p[namen[i]] = klaar[i]
	var at := Teken.atlas(p)
	Teken.bewaar(at[0], uit + "/tenzij_deur.png")
	load("res://kern/bak.gd")._schrijf(uit + "/tenzij_deur.json", {"platen": at[1], "anker": ANKER})

static func t(rij: Array, i: float) -> Color: return rij[clampi(roundi(i), 0, rij.size() - 1)]

static func _achter(y0: int, hoog: int) -> Art.Plaat:
	var v := S.Vel.new(B, hoog)
	v.vul(func(x: int, yy: int, _w: Variant) -> Variant:
		var y := yy + y0
		return _deur(x, y) if y < VOET else _stoep(x, y))
	return Art.Plaat.new(_heel(v), 0, 0)

static func _heel(v: S.Vel) -> Image:
	var img := Image.create_empty(v.b, v.h, false, Image.FORMAT_RGBA8)
	for y in v.h: for x in v.b: img.set_pixel(x, y, v.geef(x, y))
	return img

static func _balk(y: int) -> int:                          # hoe ver onder de bovenkant van een balk, of -1. Boven het beeld gaat het ritme door
	for b: int in BALKEN + [-90]: if y >= b and y < b + DIK: return y - b
	return -1

static func _deur(x: int, y: int) -> Color:
	# de voet van de deur staat in een natte stenen goot
	if y >= VOET - 9:
		if y == VOET - 9: return DEUR[7]
		var steen := (x + 11) / 24
		if (x + 11) % 24 == 0 or y == VOET - 1: return NAT[3]
		return NAT[1] if y < VOET - 6 or Ruis.punt(steen, 1, 3) > 0.6 else NAT[2]
	var nat := 232.0 + (Ruis.wolk(x, 3.0, 26.0, 8) - 0.5) * 34.0
	# in het midden sluiten de twee deuren: twee stijlen, en ijzeren platen eroverheen
	var mx := x - MIDDEN
	if absi(mx) < 15:
		for p: int in [64, 176, -50]:
			if y >= p and y < p + 22 and absi(mx) < 14:
				var d := mini(mini(mx + 13, 13 - mx), mini(y - p, p + 21 - y))
				for k: int in [-8, 8]: if Vector2(mx - k, y - p - 10.5).length() < 2.6: return IJZER[1] if y - p < 11 else IJZER[2]
				return IJZER[6] if d == 0 else (IJZER[2] if y - p == 1 or mx == 12 else (IJZER[5] if y - p == 20 or mx == -12 else IJZER[3 if Ruis.vlek(x, y * 2.0, 5.0, 2) > 0.4 else 4]))
		if absi(mx) < 2: return DEUR[7]
		if mx in [-15, 14, -14]: return DEUR[7]
		var toon := 2.0 + (1.0 if mx < -9 or (mx > 1 and mx < 5) else 0.0) + (1.0 if Ruis.vlek(x * 1.4, y * 0.05 + 9.0, 1.6, 6) > 0.62 else 0.0)
		if y > nat: return t(NAT, 2.0 + (1.0 if Ruis.vlek(x, y, 4.0, 3) > 0.5 else 0.0))
		return t(DEUR, toon)
	# de balken, met bouten
	var b := _balk(y)
	if b >= 0:
		var bx := posmod(x - 27, 54) - 27
		var q := Vector2(bx + 0.5, b - 10.5)
		if q.length() < 7.0:
			if q.length() > 6.0: return IJZER[6]
			var l := (q - Vector2(1.6, -2.2)).length()
			return IJZER[1] if l < 1.8 else (IJZER[2] if l < 3.8 else (IJZER[3] if l < 6.0 else IJZER[4]))
		if (q - Vector2(-1.0, 1.6)).length() < 7.4: return DEUR[6]
		var nerf := Ruis.vlek(x * 0.07 + 20.0, b * 0.8 + y, 1.7, 5)
		var toon := 1.0 if b == 0 else (2.0 if b < 4 else (3.0 if b < 15 else (4.0 if b < 19 else (5.0 if b < 22 else 7.0))))
		if b > 1 and b < 20: toon += 1.0 if nerf > 0.66 else (-1.0 if nerf < 0.20 and b < 15 else 0.0)
		return t(DEUR, toon)
	# de schoor: een schuine ijzeren band, achter de balken langs
	var lijn := (y - 42.0) * 0.96 + 14.0
	var s := x - lijn
	if y > 40 and y < 228 and s > -9.0 and s < 11.0 and x < MIDDEN - 15:
		if s < -8.0 or s > 10.0: return IJZER[6]
		if posmod(y - 62, 34) < 3 and absf(s - 1.0) < 1.6: return IJZER[1]
		return IJZER[3] if s > 7.5 else (IJZER[5] if s < -5.5 else (IJZER[4] if Ruis.vlek(s * 0.6 + 9.0, y * 0.12, 1.5, 4) < 0.70 else IJZER[3]))
	# de planken
	var px := posmod(x + 8, 27)
	var k := floori((x + 8) / 27.0)
	if px == 0: return DEUR[7]
	if px == 1: return DEUR[6]
	var toon := 3.0 + (1.0 if Ruis.punt(k, 7, 2) > 0.55 else 0.0) - (1.0 if px > 24 else 0.0)
	var nerf := Ruis.vlek(x * 0.9 + 30.0, y * 0.045 + k * 5.0, 1.5, 11)
	toon += -1.0 if nerf > 0.72 else (1.0 if nerf < 0.24 else 0.0)
	var onder := 99                                        # de schaduw onder een balk, en wat roest onder elke bout
	for q: int in BALKEN + [-90]: if y >= q + DIK: onder = mini(onder, y - q - DIK)
	if onder < 7: toon += 1.5 - onder * 0.14
	if posmod(x - 27, 54) in [0, 1, 53] and onder < 12 + int(Ruis.punt(floori((x + 20) / 54.0), onder / 99, 4) * 26.0): return Color("#4B3148") if posmod(x - 27, 54) != 53 and Ruis.punt(x, y, 3) < 0.8 else Color("#38283D")
	if y > nat: return t(NAT, 1.6 + (1.0 if nerf < 0.45 else 0.0) + (1.0 if px < 3 else 0.0) + (0.6 if Ruis.vlek(x, y, 5.0, 9) > 0.55 else 0.0))
	return t(DEUR, toon)

static func _stoep(x: int, y: int) -> Color:               # grote tegels, naar achteren smaller, zoals op de kade
	var rijen := [VOET, 279, 305, 341, 400]
	var r := 0
	for i in 4: if y >= rijen[i]: r = i
	var vak: float = (x - 135.0) * 60.0 / (y - 190.0) + [37.0, 9.0, 52.0, 24.0][r]      # waar op de tegelrij, alsof je van voren kijkt
	var k := floori(vak / 62.0)
	var in_ := fposmod(vak, 62.0) * (y - 190.0) / 60.0
	if y == rijen[r] and r > 0: return GROEN[1] if Ruis.vlek(x, r * 9.0, 9.0, 6) > 0.72 else STOEP[5]
	if in_ < 1.2: return GROEN[0] if Ruis.vlek(x, y, 9.0, 4) > 0.62 else STOEP[5]
	var toon := [1.0, 1.0, 2.0, 1.0, 3.0][int(Ruis.punt(k, r, 21) * 4.99)] as float
	if (y == rijen[r] + 1 and r > 0) or in_ < 2.3: toon -= 1.0
	var d := y - VOET
	if d < 20 and toon < 5.0:                              # waar de deur het licht wegneemt
		var donker := (20.0 - d) / 8.5
		toon += floorf(donker) + (1.0 if fposmod(donker, 1.0) > [0.25, 0.75, 0.9, 0.5][(x % 2) + (y % 2) * 2] else 0.0)
	elif absf(Ruis.vlek(x * 0.9, y * 1.5, 8.0, 31) - 0.5) < 0.012: toon += 1.0      # haarscheurtjes
	elif Ruis.punt(x, y, 8) < 0.010: toon += 1.0
	return t(STOEP, minf(toon, 5.0))

const BREUK := [[16, 2], [24, 26], [12, 48], [27, 74], [18, 92], [31, 112], [14, 138], [22, 160], [12, 182]]

static func _scheur() -> Art.Plaat:
	var v := S.Vel.new(44, 186)
	for q: Array in [[[24, 26], [36, 20]], [[12, 48], [3, 55]], [[31, 112], [41, 120]], [[14, 138], [4, 134]], [[27, 74], [37, 70]]]: v.lijn(q, DEUR[7], 1.0, 0.8)
	var breed := func(y: float) -> float: return 1.0 + 3.6 * sin(clampf(y / 186.0, 0.0, 1.0) * PI) + Ruis.vlek(3.0, y, 4.0, 5) * 1.6
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		for i in BREUK.size() - 1:
			var a := Vector2(BREUK[i][0], BREUK[i][1])
			var c := Vector2(BREUK[i + 1][0], BREUK[i + 1][1])
			if y < a.y or y >= c.y: continue
			var m := lerpf(a.x, c.x, (y - a.y) / (c.y - a.y)) + (Ruis.vlek(9.0, y, 2.4, 3) - 0.5) * 2.4
			var d := x + 0.5 - m
			var w: float = breed.call(y)
			if absf(d) < w: return Color("#0D0B13")
			if d > 0.0 and d < w + 2.4: return t(VERS, 1.0 + (d - w) * 0.9 + (1.0 if Ruis.punt(x, y, 2) < 0.3 else 0.0))      # vers hout, waar het gebarsten is
			if d < 0.0 and -d < w + 1.2: return DEUR[7]
		return null)
	return Art.Plaat.new(v.plaat(0, 0, false).img, -23, -94)

static func _straal(i: int, klein: bool) -> Art.Plaat:
	var b := 84
	var h := 152
	var v := S.Vel.new(b, h)
	var W: Array = S.WATER
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		if klein:                                          # het loopt langs het hout omlaag
			var m := 42.0 + sin(y * 0.07 + 1.0) * 2.0
			if y < 128 and absf(x - m) < 1.6: return W[0] if (y + i * 5) % 11 < 4 and x > m - 0.6 else W[2]
			var plas := Vector2((x - 43.0) / (11.0 + i), (y - 131.0) / 3.4).length()
			return null if plas > 1.0 else (W[0] if plas > 0.62 and plas < 0.86 else W[1])
		var u := (y - 6.0) / 124.0                         # hij spuit naar voren: smal bij de scheur, breed bij de grond
		if u > 0.0 and u < 1.0:
			var m := 42.0 + u * u * 9.0 + sin(y * 0.16 + i * 2.1) * 1.2 * u
			var w := 2.4 + u * u * 13.0 + Ruis.vlek(4.0, y + i * 40.0, 4.0, 6) * 2.0
			var d := x + 0.5 - m
			if absf(d) < w:
				if absf(d) > w - 1.2: return W[3] if d < 0.0 else W[0]
				var sl := Ruis.vlek((d / w) * 5.0 + 20.0, y * 0.10 - i * 1.7 + 30.0, 1.0, 9)
				return W[0] if sl > 0.66 else (W[3] if sl < 0.24 else (W[1] if sl > 0.44 else W[2]))
			if u > 0.25 and absf(d) < w + 7.0 and Ruis.punt(x / 2, (y - i * 9) / 2, 7) < 0.035: return W[1]      # losse druppels
		var spat := Vector2((x - 51.0) / 31.0, (y - 133.0) / 9.0).length() + (Ruis.vlek(x + i * 30.0, y, 4.0, 3) - 0.5) * 0.9
		if y > 118 and spat < 1.0: return Color("#FFFFFC") if spat < 0.42 or Ruis.punt(x / 2, y / 2 + i * 9, 4) < 0.20 else (W[0] if spat < 0.74 else W[1])
		return null)
	return Art.Plaat.new(v.plaat(0, 0, false).img, -43, -72)

static func _hout(v: S.Vel, m: Vector2, half_: Vector2, hoek: float, zaad: int, staand := false) -> void:
	v.vul(func(x: int, y: int, w: Variant) -> Variant:
		var q := (Vector2(x + 0.5, y + 0.5) - m).rotated(-hoek)
		if absf(q.x) > half_.x - (Ruis.vlek(zaad * 9.0, y, 3.0, 4) * 2.0 if not staand else 0.0) or absf(q.y) > half_.y - (Ruis.vlek(x, zaad * 9.0, 3.0, 4) * 2.0 if staand else 0.0):
			return DEUR[7] if w != null and absf(q.x) < half_.x + 0.5 and absf(q.y) < half_.y + 1.6 else null
		var l := q.y if staand else q.x
		var d := q.x if staand else q.y
		var nerf := Ruis.vlek(l * 0.08 + zaad * 30.0, d * 1.1 + 40.0, 2.0, 7)
		var rx := half_.x - absf(q.x)
		var ry := half_.y - absf(q.y)
		var toon := 1.0 + (1.0 if nerf > 0.62 else 0.0) - (0.6 if nerf < 0.20 else 0.0)
		if ry < 1.6: toon = 0.0 if q.y < 0.0 else 3.0
		elif rx < 1.6: toon = 0.0 if q.x > 0.0 else 3.0
		var knoest := Vector2((l - [14.0, -19.0, 8.0, -14.0, 20.0, -9.0][zaad % 6]) / 7.0, (d + 2.0) / 3.6).length()
		if knoest < 1.0: toon = 3.0 if fposmod(knoest * 2.6, 1.0) < 0.5 else 2.0
		elif knoest < 1.35: toon += 1.0
		return t(S.HOUT, toon))

static func _spijker(v: S.Vel, x: float, y: float) -> void:
	v.rond(x - 0.6, y + 1.0, 2.7, S.HOUT[4])
	v.rond(x, y, 2.3, S.STEEN[3])
	v.rond(x + 0.5, y - 0.6, 1.1, S.STEEN[0])

static func _lap(n: int) -> Art.Plaat:
	var v := S.Vel.new(92, 198)
	for i in n:
		var r: int = [3, 1, 4, 0, 5, 2][i]
		var m := Vector2(46.0 + [1.0, -1.0, 1.5, -1.0, 1.0, -1.0][r], 20.0 + r * 31.5)
		var half_ := Vector2([34.0, 36.0, 33.5, 35.5, 34.0, 36.0][r], 13.6)
		var hoek := [-0.035, 0.03, -0.02, 0.04, -0.03, 0.02][r] as float
		_hout(v, m, half_, hoek, r)
		for k: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			var q := m + Vector2(k.x * (half_.x - 7.0), k.y * 6.5).rotated(hoek)
			_spijker(v, q.x, q.y)
	return v.midden()

static func _plank() -> Art.Plaat:
	var v := S.Vel.new(64, 206)
	_hout(v, Vector2(32, 102), Vector2(26, 98), 0.035, 2, true)
	return v.midden()

static func _oudbord(er: bool) -> Art.Plaat:
	var b := 116
	var h := 82
	var v := S.Vel.new(b, h)
	var oud := [Color("#C9C3CD"), Color("#B3ABB8"), Color("#9890A2"), Color("#7C748A"), Color("#5D566C")]
	if er: v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		var q := Vector2(x + 0.5 - 58.0, y + 0.5 - 29.0).rotated(0.03)
		if absf(q.x) > 53.0 - Ruis.vlek(4.0, y, 3.0, 2) * 3.4 or absf(q.y) > 25.0 - Ruis.vlek(x, 4.0, 7.0, 4) * 2.6 or (q.x > 40.0 and q.y > 12.0 and q.x - q.y * 0.4 > 42.0): return null
		var nerf := Ruis.vlek(q.x * 0.07 + 20.0, q.y * 0.9 + 30.0, 2.0, 7)
		var toon := 1.0 + (1.0 if nerf > 0.72 else 0.0) - (0.6 if nerf < 0.16 else 0.0)
		if q.y < -22.5: toon = 0.0
		elif q.y > 22.0 or q.x < -50.5: toon += 1.0
		if absf(q.y - 1.0) < 0.6 and absf(q.x) > 47.0: toon = 4.0      # gebarsten aan de zijkant
		return t(oud, toon)
	, Rect2i(0, 0, b, 60))
	if er: for q: Array in [[18, 57, 9], [30, 58, 6], [96, 55, 7]]:      # een beetje mos aan de onderrand
		v.vul(func(x: int, y: int, w: Variant) -> Variant: return t(S.MOS, 1.0 + (y - q[1] + 5) * 0.3 + Ruis.punt(x, y, 3)) if w != null and Vector2((x - q[0]) / float(q[2]), (y - q[1]) / 5.0).length() + Ruis.vlek(x, y, 2.5, 6) * 0.5 < 1.0 else null)
	for k: float in [-1.0, 1.0]:                           # de twee putjes, net eronder
		v.vul(func(x: int, y: int, _w: Variant) -> Variant:
			var q := Vector2(x + 0.5 - 58.0 - k * 6.6, y + 0.5 - 69.0)
			if absf(q.x) > 5.0 - maxf(0.0, -q.y - 4.0) * 0.5 or q.y < -7.0 or q.y > 7.5 - absf(q.x) * 0.25: return null
			return VERS[3] if q.y < -4.0 or q.x > 3.4 else (VERS[0] if q.y > 5.2 or q.x < -3.8 else VERS[1 if int(absf(q.x)) % 2 == 0 else 2]))
	return v.plaat(-58, -29)
