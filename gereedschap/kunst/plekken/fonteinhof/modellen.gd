# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles uit het hofje: de fontein met zijn stenen vis, het water, het mos op de rand, de boom, de bank, en de pijpen die regenen.
## Het blad (`loof`) is gestempeld zoals de klimop van plekken/tuinhuis van Baab (zelfde licentie), met eigen blaadjes en licht.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const H := preload("res://plekken/telefooncel/hulp.gd")
const T := preload("res://plekken/fonteinhof/texturen.gd")
const G: Array = H.GROEN
const S := [Color("#FFF8EA"), Color("#F3E7D6"), Color("#DFD1C4"), Color("#C4B4AE"), Color("#A4949B"), Color("#83768A")]     ## de steen van de fontein
const MOS: Array = T.MOS
const LOOF := [Color("#E6F0A4"), Color("#CBE08A"), Color("#A9CC77"), Color("#86B36C"), Color("#679768"), Color("#4E7C64"), Color("#3D645B")]
const WATER := [Color("#FBFFFA"), Color("#D2EFEC"), Color("#A5DADC"), Color("#82C5CE"), Color("#66ABBB")]

static func tabel() -> Dictionary:
	return {"fontein": fontein, "fonteinvorm": fonteinvorm, "water": water, "mos": mos, "kaartjes": kaartjes, "natspoor": natspoor, "boom": boom, "boomvorm": boomvorm, "bank": bank, "bankvorm": bankvorm,
		"klimop": klimop, "raam": raam, "ogen": ogen, "deur": deur, "dak": dak, "mussen": mussen, "kikker": kikker, "pot": pot, "potplant": potplant, "lantaarn": lantaarn, "voorblad": voorblad, "niets": H.niets, "vis2": vis2, "muisdeur": muisdeur, "slak": slak}

# ------------------------------------------------------------------ blad

const BLAD := [["..a..", ".aab.", "aabbb", ".bbbc", "..cc."], [".aa..", "aabb.", "abbbc", ".bbc.", "..c.."], ["..a.", "aab.", "abbc", ".bcc"], [".a..", "aab.", "abbb", ".cbc"]]

## Een bos blad over deze bollen ([x, y, rx, ry] in beeldpunten): donker onderin en in de plooien, licht rechtsboven, losse blaadjes aan de rand.
static func loof(img: Image, bollen: Array, zaad: int, o := {}) -> void:
	var stap: float = o.get("stap", 4.0)
	var toon0: float = o.get("toon", 0.0)
	var rij: Array = o.get("rij", LOOF)
	var k := Rect2(bollen[0][0], bollen[0][1], 0, 0)
	for b: Array in bollen: k = k.merge(Rect2(b[0] - b[2], b[1] - b[3], 2 * b[2], 2 * b[3]))
	var veld := func(x: float, y: float) -> Array:
		var beste := -9.0
		var licht := 0.0
		for b: Array in bollen:
			var q := Vector2((x - b[0]) / b[2], (y - b[1]) / b[3])
			var v := 1.0 - q.length()
			if v > beste:
				beste = v
				licht = q.x * 0.50 - q.y * 0.86
		return [beste, licht]
	var toon := func(x: float, y: float, l: float) -> float: return 3.2 + toon0 - l * 2.3 + (Ruis.vlek(x + 300.0, y + 300.0, 9.0, zaad) - 0.5) * 2.4
	for y in range(maxi(0, floori(k.position.y)), mini(img.get_height(), ceili(k.end.y))):
		for x in range(maxi(0, floori(k.position.x)), mini(img.get_width(), ceili(k.end.x))):
			var v: Array = veld.call(x + 0.5, y + 0.5)
			if v[0] > 0.10 + 0.16 * Ruis.punt(x / 3, y / 3, zaad): img.set_pixel(x, y, rij[clampi(roundi(toon.call(x, y, v[1]) + 1.3), 3, rij.size() - 1)])
	var lijst: Array = []
	var i := 0
	for r in ceili(k.size.y / stap) + 1:
		for c in ceili(k.size.x / stap) + 1:
			i += 1
			var p := k.position + Vector2(c + (0.5 if r % 2 else 0.0) + (Ruis.punt(i, 1, zaad) - 0.5), r + (Ruis.punt(i, 2, zaad) - 0.5)) * stap
			var v: Array = veld.call(p.x, p.y)
			if v[0] < 0.03 + 0.17 * Ruis.punt(i, 3, zaad): continue
			var t: float = toon.call(p.x, p.y, v[1]) + (Ruis.punt(i, 4, zaad) - 0.5) * 1.2
			if Ruis.punt(i, 7, zaad) < 0.12: continue
			lijst.append([-t, p, i])
	lijst.sort_custom(func(a: Array, c: Array) -> bool: return a[0] < c[0] if a[0] != c[0] else a[2] < c[2])
	for q: Array in lijst:
		var vorm: Array = BLAD[Ruis.heel(q[2], 5, zaad) % BLAD.size()]
		var om := Ruis.punt(q[2], 6, zaad) > 0.5
		var t := clampi(roundi(-q[0]), 1, rij.size() - 2)
		for y in vorm.size():
			var r: String = vorm[y]
			for x in r.length():
				var c := r[r.length() - 1 - x if om else x]
				if c != ".": H.px(img, int(q[1].x) + x - 2, int(q[1].y) + y - 2, rij[t + {"a": -1, "b": 0, "c": 1}[c]])

# ------------------------------------------------------------------ de fontein

## Een ronde bak van steen, zoals bak() in plekken/praatplein/glad.gd, maar uitgerekend in plaats van afgetast: dat scheelt seconden bij het bakken.
static func _bak(rb: float, rr: float, hoog: float, nat: float, kleur: Callable) -> Art.Plaat:
	var n := ceili((rr + 1.0) * 2.9) + 2
	var t := ceili((rr + 1.0) * 1.45) + 2
	var dy := t + ceili(hoog * 2.0)
	var img := H.doek(n * 2 + 1, t + dy + 2)
	for py in range(-dy, t + 1):
		for px in range(-n, n + 1):
			var u := (px + 0.5) / 2.0
			var s := py + 0.5
			var p0 := Vector2((s + 2.0 * hoog + u) / 2.0, (s + 2.0 * hoog - u) / 2.0)          # waar de kijklijn op randhoogte is
			var som := p0.x + p0.y
			var d := p0.length()
			var deel := ""
			var diep := 0.0                                                                     # zoveel lager raakt hij iets
			if d > rb and d < rr: deel = "rand"
			elif d >= rr:
				var w := som * som - 2.0 * (d * d - rr * rr)
				diep = (som - sqrt(w)) / 2.0 if w >= 0.0 else -1.0
				if diep >= 0.0 and diep <= hoog: deel = "buiten"
				elif (p0 - Vector2(hoog, hoog)).length() < rr + 0.9:
					deel = "voet"
					diep = hoog
			else:
				diep = (som + sqrt(maxf(0.0, som * som - 2.0 * (d * d - rb * rb)))) / 2.0
				deel = "binnen"
				if diep >= hoog - nat:
					deel = "water"
					diep = hoog - nat
			if deel == "": continue
			var q := p0 - Vector2(diep, diep)
			var k: Color = kleur.call(deel, q.x, q.y, hoog - diep, (q.x - q.y * 0.55) / maxf(0.1, q.length()) * 0.5 + 0.5)
			if k.a > 0.0: img.set_pixel(px + n, py + dy, k)
	return Art.Plaat.new(_rand(img), -n, -dy)

const RB := 17.0                 ## de straal van het water
const RR := 24.0                 ## de buitenkant van de rand
const RH := 11.0                 ## hoe hoog de rand is: genoeg voor twee regels letters op de lichte band
const NAT := 8.0                 ## en hoe hoog het water staat
const VIS := Vector2i(-31, -110)  ## linksboven van de stenen vis, vanaf het voetpunt

## De omlijning die Art.bak() ook om voxels zet.
static func _rand(img: Image) -> Image:
	var bron: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if bron.get_pixel(x, y).a > 0.5: continue
			for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var q := Vector2i(x, y) + d
				if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height(): continue
				var c := bron.get_pixelv(q)
				if c.a < 0.5: continue
				img.set_pixel(x, y, Color(c.r * Art.P_OMLIJN, c.g * Art.P_OMLIJN, c.b * Art.P_OMLIJN))
				break
	return img

static func _naad(x: float, z: float, d: float) -> bool: return fposmod(Vector2(x, z).angle() / TAU * 14.0 + 0.25, 1.0) * TAU * d / 14.0 < 0.5

## De bak, de zuil met de schaal, en de vis. Het water ligt hier nog stil; wat beweegt zit in `water`.
static func fontein(p := {}) -> Art.Plaat:
	var bak := _bak(RB, RR, RH, NAT, func(deel: String, x: float, z: float, y: float, l: float) -> Color:
		var d := Vector2(x, z).length()
		match deel:
			"voet": return S[4] if l < 0.5 else S[3]
			"rand":
				if d > RR - 0.9: return S[0]
				if d < RB + 1.0: return S[3] if d < RB + 0.5 else S[2]
				if absf(wrapf(Vector2(x, z).angle() - PI / 4.0, -PI, PI)) > 1.8 and Ruis.wolk(x + 60.0, z + 60.0, 9.0, 14) > 0.50 and d > RB + 2.4: return MOS[clampi(int(Ruis.punt(roundi(x * 1.6), roundi(z * 1.6), 8) * 1.3 + Ruis.vlek(x + 30.0, z, 3.4, 9) * 2.2 - 0.3), 0, 4)]
				if _naad(x, z, d): return S[2]
				return S[1] if Ruis.wolk(x + 40.0, z + 40.0, 7.0, 3) < 0.62 else S[1].lerp(S[2], 0.5)
			"buiten":
				# twee lijsten met een brede, lichte band ertussen: daar komen de letters
				var nr := clampi(int((1.0 - l) * 3.0), 0, 2)
				if y > RH - 1.3: return S[mini(nr + 1, 3)]
				if y > RH - 1.8: return S[mini(nr + 3, 5)]
				if y < 0.8: return S[mini(nr + 2, 4)]
				if y < 1.3: return S[mini(nr + 1, 3)]
				return [S[0].lerp(S[1], 0.4), S[1], S[1].lerp(S[2], 0.6)][nr]
			"binnen": return S[4] if l < 0.55 else S[3]
		if d > RB - 1.2: return Color("#4F97A9")
		var bodem := Ruis.wolk(x + 20.0, z + 20.0, 6.0, 9)
		if d > RB - 3.4: return Color("#69AFBD")
		return Color("#8BCDD3") if bodem > 0.56 else (Color("#7CC2CB") if bodem > 0.34 else Color("#6FB5C2")))
	var zuil := _bak(0.1, 4.6, 8.5, 0.0, func(deel: String, x: float, z: float, y: float, l: float) -> Color:
		if deel == "rand": return S[2]
		return S[clampi(int((1.0 - l) * 4.0) + 1 + int(y > 7.4), 1, 5)])
	var schaal := _bak(7.6, 10.0, 3.6, 2.7, func(deel: String, x: float, z: float, y: float, l: float) -> Color:
		var d := Vector2(x, z).length()
		match deel:
			"rand": return S[0] if d > 9.2 else S[1]
			"buiten":
				if MOS and Ruis.vlek(Vector2(x, z).angle() * 7.0 + 30.0, 2.0, 2.4, 5) > 0.60 and y > 1.0: return MOS[2] if y < 2.4 else MOS[1]
				return S[clampi(int((1.0 - l) * 3.4) + (1 if y > 2.6 else 2), 1, 5)]
			"binnen": return S[4]
			"voet": return Color(0, 0, 0, 0)
		return Color("#8BCDD3") if d < 6.4 else Color("#69AFBD"))
	var w := -int(NAT * 2.0)
	return H.samen([[bak, 0, 0], [zuil, 0, w], [schaal, 0, w - 17], [Art.Plaat.new(_vis(p.get("knipoog", false)), 0, 0), VIS.x, VIS.y]])

## De vis knipoogt: alleen het bovenste stuk, over de fontein heen.
static func vis2(p := {}) -> Art.Plaat:
	if int(p.get("beeld", 0)) == 0: return Art.Plaat.new(H.doek(1, 1), 0, 0)
	return Art.Plaat.new(_vis(true), VIS.x, VIS.y)

## Een oude stenen vis, met zijn kop naar voren en zijn staart omhoog. Hij houdt zijn mond: er loopt alleen een straaltje uit.
static func _vis(knipoog: bool) -> Image:
	var t := Penseel.new(66, 82)
	var R := [Color("#FBF5EC"), Color("#E9DFD7"), Color("#D0C4C4"), Color("#AFA2AC"), Color("#8A7D90")]
	t.vh([[33, 16], [30, 2], [24, 9], [12, 8], [17, 17], [14, 26], [30, 22]], R, {"toon": 1})    # de staart
	for q: Array in [[28, 6, 29, 16], [17, 11, 27, 17], [18, 22, 27, 20]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.0, [R[3]], {"toon": 0, "glad": true, "lijn": false, "op": true})
	t.vh([[45, 32], [57, 25], [54, 35], [60, 41], [53, 45], [54, 53], [42, 54]], R, {"toon": 2})    # de rugvin
	for q: Array in [[47, 35, 54, 30], [47, 41, 55, 40], [46, 48, 52, 49]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.0, [R[3]], {"toon": 0, "glad": true, "lijn": false, "op": true})
	var c := Curve2D.new()
	c.add_point(Vector2(31, 19), Vector2.ZERO, Vector2(9, 4))
	c.add_point(Vector2(41, 38), Vector2(3, -10), Vector2(-3, 9))
	c.add_point(Vector2(29, 59), Vector2(8, -7), Vector2.ZERO)
	var lang := c.get_baked_length()
	for i in 33:                                                                                 # het lijf, steeds dikker naar de kop
		var u := i / 32.0
		var m := c.sample_baked(lang * u)
		var r := lerpf(3.6, 14.0, u)
		t.ov(m.x, m.y, r, r * 0.94, R, {"bol": true, "lijn": i == 0})
	t.verf(Rect2i(20, 16, 36, 36), func(x: int, y: int, k: Color) -> Color:                     # schubben
		if x > 51 or Vector2(x - 29, y - 59).length() < 15.5: return k
		var rij := floori(y / 5.0)
		var u := posmod(x + (4 if rij & 1 else 0), 8) - 3.5
		return k.darkened(0.16) if absf((y - rij * 5) - (3.4 - u * u * 0.24)) < 0.6 and y > 21 else k)
	t.slinger([[38, 48], [42, 57], [39, 67]], 1.5, [R[3]], {"toon": 0, "glad": true, "lijn": false, "op": true})      # het kieuwdeksel
	t.ov(44, 65, 7.4, 4.0, R, {"toon": 1, "hoek": 26})                                          # de borstvin
	t.st([[40, 63], [49, 68]], 1.0, [R[3]], {"toon": 0, "glad": true, "lijn": false, "op": true})
	t.ov(15.4, 63.6, 5.4, 2.9, R, {"toon": 1})                                                  # dichte, dikke lippen
	t.ov(16.6, 68.4, 4.8, 2.6, R, {"toon": 2})
	if knipoog:
		t.slinger([[18.5, 54], [23.5, 57], [28.5, 54]], 1.8, [Color("#5E5468")], {"toon": 0, "glad": true, "lijn": false})
	else:
		t.ov(23.5, 54, 5.4, 5.4, R, {"toon": 0})
		t.ov(22.0, 55.0, 2.9, 2.9, [Color("#5E5468")], {"toon": 0, "glad": true, "lijn": false})
		t.stip([[20, 53], [20, 54]], Color("#FFFFFF"))
	t.st([[17.5, 47.6], [27, 45.6]], 1.8, [R[3]], {"toon": 0, "glad": true, "lijn": false, "op": true})      # een ernstige wenkbrauw
	t.verf(Rect2i(0, 0, 66, 42), func(x: int, y: int, k: Color) -> Color:                       # mos op staart en rug
		return MOS[2 if Ruis.punt(x, y, 3) > 0.5 else 1] if Ruis.wolk(x + 9.0, y * 1.3, 7.0, 23) > 0.68 + (0.12 if y > 30 else 0.0) else k)
	return t.klaar()

static func fonteinvorm(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, RR, int(RH), S[1])
	Vorm.cil(v, 0, int(RH), 0, 8.0, 14, S[1])
	Vorm.cil(v, 0, int(RH) + 14, 0, 5.0, 14, S[1])
	return v

## Wat beweegt: een straal uit de mond van de vis, strengen van de schaal naar beneden, en kringen. 4 beeldjes.
static func water(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var n := Vector2i(74, 104)                                                                  # het voetpunt in dit vel
	var img := H.doek(150, 150)
	var vlak := n + Vector2i(0, -int(NAT * 2.0))                                                # het midden van het water
	var mond := n + VIS + Vector2i(13, 67)
	for kring: Array in [[Vector2(-26, 8), 0.0], [Vector2(22, 12), 1.5], [Vector2(-4, 21), 2.6]]:   # kringen waar het water valt
		var r := 2.5 + fposmod(k + kring[1], 4.0) * 2.6
		for a in 64:
			var q: Vector2 = Vector2(vlak) + kring[0] + Vector2(cos(a * TAU / 64.0) * r * 1.5, sin(a * TAU / 64.0) * r * 0.75)
			var v := Vector2(q - Vector2(vlak))
			if Vector2(v.x, v.y * 2.0).length() > RB * 2.66 or a % 9 == 0: continue
			if absf(v.x) < 13.0 and v.y < 6.0: continue
			H.px(img, int(q.x), int(q.y), Color(WATER[0], 0.85 if r < 7.0 else 0.5))
	for i in 9:                                                                                  # strengen langs de rand van de schaal
		var a := deg_to_rad(8.0 + i * 20.5)
		var boven := n + Vector2i(roundi(cos(a) * 28.0), -int(NAT * 2.0) - 22 + roundi(sin(a) * 13.0))
		var voet := vlak.y + roundi(sin(a) * 13.0) + 2
		for y in range(boven.y, voet):
			var s := posmod(y - k * 3 + i * 5, 12)
			if s < 9: H.px(img, boven.x + (1 if i % 2 and y % 7 > 3 else 0), y, Color(WATER[0] if s < 4 else WATER[1], 0.95 if s < 6 else 0.7))
			if s < 5 and i % 3 != 1: H.px(img, boven.x + 1, y, Color(WATER[1], 0.8))
		for d: int in [-2, 0, 3]: if (d + k + i) % 2 == 0: H.px(img, boven.x + d, voet - 1 - absi(d) / 2, WATER[0])
	for i in 16:                                                                                 # het straaltje uit de mond
		var u := i / 15.0
		var q := Vector2(mond) + Vector2(-5.0 * u, -1.0 * u + 13.0 * u * u)
		if posmod(i - k * 2, 8) < 6: for d in 2: H.px(img, int(q.x) + d, int(q.y), WATER[d])
	for i in 7:                                                                                  # fonkeling
		var q := Vector2(vlak) + Vector2(cos(i * 2.4 + 1.0) * 36.0, sin(i * 2.4 + 1.0) * 16.0 + 2.0)
		if (i + k) % 4 == 0: for d: int in [-2, -1, 0, 1, 2]: H.px(img, int(q.x) + d, int(q.y), Color(WATER[0], 0.9 if d == 0 else 0.55))
	return Art.Plaat.new(img, -n.x, -n.y)

## Mos op de rand. beeld 0 erop: een dikke lap die over de letterband hangt; 1 weg: alleen nog wat plukjes aan de zijkanten.
static func mos(p := {}) -> Art.Plaat:
	var weg := int(p.get("beeld", 0)) == 1
	return _bak(RB, RR, RH + 0.5, 0.0, func(deel: String, x: float, z: float, y: float, l: float) -> Color:
		if not deel in ["rand", "buiten"]: return Color(0, 0, 0, 0)
		var a := wrapf(Vector2(x, z).angle() - PI / 4.0, -PI, PI)                                # 0 is recht naar voren
		var d := Vector2(x, z).length()
		var plek := Ruis.wolk(x + 60.0, z + 60.0, 9.0, 14)
		if absf(a) > 1.8: return Color(0, 0, 0, 0)                                              # wat achter de vis ligt zit al in de fontein zelf
		if weg:
			if absf(a) < 1.15 or plek < 0.60 or (deel == "buiten" and y < 5.0 + 3.0 * Ruis.punt(roundi(a * 40.0), 2, 4)): return Color(0, 0, 0, 0)
		elif deel == "rand":
			if d < RB + 1.6 + 2.6 * Ruis.vlek(a * 30.0 + 90.0, 1.0, 3.0, 4): return Color(0, 0, 0, 0)
			if absf(a) > 1.25 and plek < 0.52: return Color(0, 0, 0, 0)
		else:
			var hangt := Ruis.vlek(a * 26.0 + 100.0, 3.0, 3.2, 6) * 7.0 + Ruis.punt(roundi(a * 52.0), 5, 7) * 2.4 + clampf(absf(a) - 0.95, 0.0, 1.0) * 14.0
			if y < hangt - 1.6: return Color(0, 0, 0, 0)
		var t := Ruis.punt(roundi(x * 1.6), roundi(z * 1.6 + y * 2.0), 8) * 1.3 + Ruis.vlek(x + 30.0, z + y, 3.4, 9) * 2.2 + (0.0 if deel == "rand" else 1.0 + (1.0 - l))
		return MOS[clampi(int(t - 0.3), 0, 4)])

## Tramkaartjes op de bodem. 2 beeldjes: het water trekt ze krom.
static func kaartjes(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := H.doek(100, 50)
	for q: Array in [[14, 24, 0], [24, 33, 1], [36, 38, 0], [47, 41, 1], [60, 38, 0], [72, 33, 1], [83, 25, 0], [30, 24, 1], [70, 23, 1]]:
		for y in 6:
			for x in 10:
				var u := x - 5
				var v := y - 3 + (u / 2 if q[2] == 0 else -u / 2)
				var kl := Color("#FBEFC6")
				if x in [0, 9] or y in [0, 5]: kl = Color("#D9C795")
				elif x == 7: kl = Color("#E28D79")
				elif y in [2, 3] and x in [2, 3, 4, 5]: kl = Color("#C9B27F")
				if x == 9 and y in [2, 3]: continue
				H.px(img, int(q[0]) + u + (1 if (v + k * 2 + q[0]) % 4 < 2 and k == 1 else 0), int(q[1]) + v, kl.lerp(Color("#7CC2CB"), 0.30))
	return Art.Plaat.new(img, -50, -25 - int(NAT * 2.0))

# ------------------------------------------------------------------ op de grond

const TENEN := [[2, 10, 3, 1], [1, 11, 5, 2], [1, 13, 4, 1], [3, 16, 3, 3], [7, 20, 3, 2], [12, 21, 3, 2]]      ## x, y, breed, hoog; de dikke teen zit rechts van wie loopt: een linkervoet

## Een rij natte voetstappen naar linksvoor: telkens een linkervoet. Ze liggen iets minder plat dan de grond, anders zie je op een telefoon niet dat het voeten zijn.
static func natspoor(_p := {}) -> Art.Plaat:
	const NAT_ := Color("#62769A", 0.64)
	var voet := H.doek(30, 24)
	var vooruit := Vector2(-cos(0.62), sin(0.62))
	var rechts := Vector2(-sin(0.62), -cos(0.62))
	for y in 24:
		for x in 30:
			var n := 0
			for i in 16:
				var q := Vector2(x - 15 + (i % 4 + 0.5) / 4.0, (y - 12 + (i / 4 + 0.5) / 4.0) * 1.25) / 1.1
				var v := q.dot(vooruit)
				var u := q.dot(rechts)
				var t := clampf((v + 6.4) / 9.0, 0.0, 1.0)
				if Vector2((v + 6.4) / 4.4, (u + 0.2) / 3.5).length() < 1.0 or Vector2((v - 2.6) / 4.4, u / 4.9).length() < 1.0: n += 1
				elif v > -6.4 and v < 2.6 and u > -(3.5 + 1.4 * t) and u < 3.3 - 3.0 * sin(t * PI) + 1.6 * t: n += 1
			if n >= 8: voet.set_pixel(x, y, NAT_)
	for q: Array in TENEN: for y in int(q[3]): for x in int(q[2]): voet.set_pixel(int(q[0]) + x, int(q[1]) + y, NAT_)
	for q: Array in [[9, 11], [10, 11], [10, 12], [20, 7], [21, 7]]: voet.set_pixel(q[0], q[1], Color("#F4FBFF", 0.9))      # het is nog nat
	var img := H.doek(156, 100)
	for i in 5:
		var m := Vector2i(122 - i * 29, i * 16)
		img.blit_rect_mask(voet, voet, Rect2i(0, 0, 30, 24), m)
		for q: Array in [[24, 17], [4, 3], [19, 22]]: if (i + q[0]) % 2 == 0: for d in 2: H.px(img, m.x + q[0] + d, m.y + q[1], Color("#62769A", 0.5))
	return Art.Plaat.new(img, -137, -12)

## De bank onder de boom, van hout met groene ijzeren zijkanten; kijkt naar +x.
static func bank(p := {}) -> Art.Plaat: return H.met_schaduw(bankvorm(p), null, [1.0, 1.3, 1.7])

static func bankvorm(_p := {}) -> Array:
	var v: Array = []
	const L := 30
	for z: int in [1, L - 3]:
		Vorm.bx(v, 0, 0, z, 2, 7, 2, G[3])
		Vorm.bx(v, 8, 0, z, 2, 7, 2, G[3])
		Vorm.bx(v, 0, 7, z, 10, 1, 2, G[2])
		Vorm.bx(v, 0, 8, z, 2, 9, 2, G[2])
		Vorm.bx(v, 7, 8, z, 2, 3, 2, G[2])
		Vorm.bx(v, 1, 11, z, 9, 1, 2, G[1])
	for x: int in [2, 5, 8]: Vorm.bx(v, x, 8, 0, 2, 1, L, H.HONING[1] if x != 5 else H.HONING[2])
	for y: int in [11, 15]: Vorm.bx(v, 2, y, 0, 1, 3, L, H.HONING[2] if y == 11 else H.HONING[1])
	return v

static func pot(p := {}) -> Array:
	var v: Array = []
	var k: Color = [H.KORAAL[2], H.PETROL[2], Palet.DAKPAN[2]][int(p.get("nr", 0)) % 3]
	Vorm.cil(v, 0, 0, 0, 3.0, 6, k, 4.0)
	Vorm.cil(v, 0, 6, 0, 4.4, 1, k.lightened(0.15))
	return v

# ------------------------------------------------------------------ de boom

static func boomvorm(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 3.6, 30, Palet.HOUT[4])
	return v

## Een oude plataan: een dikke, vlekkerige stam en een kruin die over de muur hangt.
static func boom(_p := {}) -> Art.Plaat:
	var img := H.doek(176, 196)
	var t := Penseel.new(176, 196)
	var B := [Color("#E4D3B4"), Color("#CDB595"), Color("#AC9078"), Color("#8B7265"), Color("#6C5855")]
	t.vh([[74, 188], [80, 168], [79, 130], [84, 104], [98, 104], [99, 132], [101, 168], [110, 188], [100, 185], [92, 190], [84, 185]], B, {"toon": 2})
	t.slinger([[86, 128], [70, 104], [50, 92]], 7.0, B, {"toon": 2})
	t.slinger([[96, 124], [114, 104], [132, 94]], 6.0, B, {"toon": 2})
	t.verf(Rect2i(60, 90, 70, 100), func(x: int, y: int, k: Color) -> Color:
		var w := Ruis.wolk(x * 1.5, y * 0.8, 9.0, 4)
		return B[1] if w > 0.62 else (B[3] if w < 0.34 else k))
	img.blit_rect(t.klaar(), Rect2i(0, 0, 176, 196), Vector2i.ZERO)
	var kruin := H.doek(176, 130)
	loof(kruin, [[88, 70, 56, 42]], 3, {"toon": 2.0, "stap": 4.4})
	loof(kruin, [[44, 80, 32, 26], [128, 78, 30, 25], [88, 92, 38, 24]], 5, {"toon": 0.9})
	loof(kruin, [[62, 46, 34, 28], [112, 44, 34, 28], [88, 64, 34, 24]], 7, {"toon": 0.2})
	loof(kruin, [[86, 24, 30, 20], [126, 60, 22, 17]], 9, {"toon": -0.5})
	return _verschuif(H.samen([[Art.Plaat.new(img, 0, 0), 0, 0], [Art.Plaat.new(H.omlijn(kruin), 0, 0), 0, 18]]), -92, -186)

static func _verschuif(p: Art.Plaat, dx: int, dy: int) -> Art.Plaat: return Art.Plaat.new(p.img, p.dx + dx, p.dy + dy)

## Klimop op de tuinmuur, tot over de rand: donker genoeg om de vis ervoor te zien. Voetpunt: de hoek van de muren.
static func klimop(_p := {}) -> Art.Plaat:
	var img := H.doek(130, 130)
	loof(img, [[52, 74, 20, 30], [72, 82, 20, 28], [92, 90, 16, 22], [60, 50, 18, 11], [82, 62, 17, 10], [44, 52, 12, 14], [106, 104, 11, 13], [58, 100, 16, 10], [80, 110, 13, 9], [104, 74, 12, 7]], 12, {"stap": 4.0, "toon": 1.5, "rij": [Color("#C5DA8C"), Color("#A4C57C"), Color("#85AF70"), Color("#6B996A"), Color("#568366"), Color("#467160"), Color("#3B6058")]})
	return Art.Plaat.new(H.omlijn(img), -40, -92)

static func potplant(p := {}) -> Art.Plaat:
	var nr: int = p.get("nr", 0)
	var img := H.doek(50, 50)
	loof(img, [[24, 28, 15, 13], [30, 18, 11, 10], [16, 20, 10, 9]] if nr == 0 else [[24, 32, 13, 9], [24, 24, 9, 9]], 20 + nr, {"stap": 3.6, "toon": 0.2})
	for i in 7:
		var q := Vector2i(12 + Ruis.heel(i, 1, 5 + nr) % 24, 14 + Ruis.heel(i, 2, 5 + nr) % 20)
		if img.get_pixelv(q).a > 0.5: for d: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]: H.px(img, q.x + d.x, q.y + d.y, (H.KORAAL[1] if nr == 0 else Palet.GEEL[1]) if d != Vector2i.ZERO else WATER[0])
	return H.samen([[Art.bak(pot(p)), 0, 0], [Art.Plaat.new(H.omlijn(img), -24, -52), 0, 0]])

static func voorblad(_p := {}) -> Art.Plaat:
	var img := H.doek(120, 70)
	loof(img, [[84, 50, 42, 30], [50, 62, 34, 20], [110, 30, 24, 24]], 16, {"stap": 4.4, "toon": 0.7})
	return Art.Plaat.new(H.omlijn(img), -60, -60)

# ------------------------------------------------------------------ aan de muren

## Een raam met groene luiken in de gevel (linker muur).
static func raam(p := {}) -> Art.Plaat:
	var n: bool = p.get("nacht", false)
	return H.wand("x", Rect2(0, -3, 24, 22), func(u: float, v: float):
		if v < 0.0: return S[1] if v > -1.6 and u > 4.0 and u < 20.0 else null
		if u < 6.0 or u > 18.0:
			var a := u if u < 6.0 else u - 18.0
			return G[3] if a < 0.5 or a > 5.5 or v < 0.5 or v > 17.5 else (G[1] if fposmod(v, 2.0) < 0.8 and a > 1.2 and a < 4.8 else G[2]) if v < 18.0 else null
		if v > 18.0: return S[0] if v < 19.5 else null
		if u < 7.0 or u > 17.0 or v < 1.0 or v > 17.0: return S[0]
		if absf(u - 12.0) < 0.5 or absf(v - 11.0) < 0.5: return S[0]
		if n: return Palet.LICHT
		if u < 9.0 - (v - 9.0) * 0.16 or u > 15.0 + (v - 9.0) * 0.16: return H.KORAAL[0] if int(u * 2.0) % 3 else H.KORAAL[1]
		return Color("#8FA9C4") if fposmod(u + v * 0.6, 7.0) > 1.6 else Color("#B9CFE0"), 1.0)

## Twee ogen achter het ruitje van de deur, die schrikken als je kijkt. beeld 0 niemand.
static func ogen(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	if k == 0: return Art.Plaat.new(H.doek(1, 1), 0, 0)
	return H.wand("x", Rect2(3.6, 20, 8.8, 5.5), func(u: float, v: float):
		if absf(u - 8.0) < 0.5: return null
		for x: float in [6.2, 9.8]:
			var q := Vector2(u - x, v - 22.8)
			if k == 2 and q.length() < 1.3: return Color("#8C7A80") if absf(q.y) > 0.4 else H.OOG
			if q.distance_to(Vector2(-0.3, -0.1)) < 0.75: return H.OOG
			if q.length() < 1.6: return Color("#FFFFFF")
		return Color("#8C86A0"), 0.5, false)

## Een blauw deurtje met een stoepje.
static func deur(p := {}) -> Art.Plaat:
	var nacht: bool = p.get("nacht", false)
	var B := [Color("#A8CBEA"), Color("#6C9CCB"), Color("#5080B1"), Color("#41658E")]
	return H.wand("x", Rect2(0, 0, 16, 30), func(u: float, v: float):
		if v < 1.5: return S[2]
		if u < 1.6 or u > 14.4 or v > 27.5: return S[0] if v < 29.5 else S[2]
		var d := minf(minf(u - 1.6, 14.4 - u), minf(v - 1.5, 27.5 - v))
		if d < 0.6: return B[3]
		if Vector2(u - 4.0, v - 13.0).length() < 0.8: return H.MESSING[1]
		if v > 20.0 and v < 25.5 and u > 3.6 and u < 12.4: return S[0] if absf(u - 8.0) < 0.5 else (Palet.LICHT if nacht else Color("#B9CFE0"))
		if u > 3.6 and u < 12.4 and ((v > 3.5 and v < 10.0) or (v > 15.0 and v < 18.5)): return B[2] if u < 11.6 else B[0]
		return B[1], 0.5)

## Het dak boven de gevel: rode pannen, en een goot.
static func dak(_p := {}) -> Array:
	var v: Array = []
	for i in 22:
		var x := -i
		var y := 1 + i
		for z in range(-2, 74):
			var rij := i / 3
			var k: Color = Palet.DAKPAN[2] if Ruis.heel(z / 4, rij, 3) % 3 else Palet.DAKPAN[1]
			if posmod(z, 4) == 0: k = Palet.DAKPAN[3]
			elif i % 3 == 0: k = k.lerp(Palet.DAKPAN[3], 0.35)
			if Ruis.wolk(z, i * 2.0, 9.0, 6) > 0.70: k = MOS[2]
			Vorm.bx(v, x, y, z, 1, 1, 1, k)
	for z in range(-3, 75): Vorm.bx(v, -23, 22, z, 3, 2, 1, Palet.DAKPAN[1] if posmod(z, 6) else Palet.DAKPAN[3])      # de nok
	for z in range(-2, 74): Vorm.bx(v, 1, 0, z, 2, 1, 1, Color("#B9C3D0") if z % 12 else Color("#98A3B6"))
	return v

## Een lantaarn aan de muur naast de poort.
static func lantaarn(p := {}) -> Array:
	var v: Array = []
	var n: bool = p.get("nacht", false)
	var M := [Color("#8C96AE"), Color("#76809B"), Color("#616B87")]
	Vorm.bx(v, 0, 9, 0, 1, 1, 4, M[2])
	Vorm.bx(v, 0, 5, 0, 1, 5, 1, M[2])
	Vorm.bx(v, -1, 1, 2, 3, 1, 3, M[2])
	Vorm.bx(v, -1, 2, 2, 3, 4, 3, Palet.LICHT if n else Color("#FBEFC9"))
	for q: Array in [[1, 4]]: Vorm.bx(v, q[0], 2, q[1], 1, 4, 1, M[1])
	Vorm.bx(v, -2, 6, 1, 5, 1, 5, M[1])
	Vorm.bx(v, -1, 7, 2, 3, 1, 3, M[0])
	return v

# ------------------------------------------------------------------ wat leeft

## Twee mussen op de rand. beeld 0 en 1 in rust, 2 opgevlogen, 3 hoger.
static func mussen(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(64, 84)
	var M := [Color("#E6C7A0"), Color("#C99B71"), Color("#A57858"), Color("#7F5B49")]
	var dy := [0.0, 0.0, -12.0, -24.0][k] as float
	for q: Array in [[26, 46, 1.0], [30, 70, -1.0]]:
		var x: float = q[0]
		var y: float = q[1] + dy
		var s: float = q[2]
		var pik := 2.5 if k == 1 and s > 0.0 else 0.0
		t.ov(x, y, 5.2, 4.0, M, {"toon": 1})
		t.ov(x + s * 1.0, y + 1.6, 3.4, 2.2, [Color("#F8EBDA")], {"toon": 0, "glad": true, "lijn": false})
		t.vh([[x - s * 4, y - 1], [x - s * 10, y - 3 + pik * 0.6], [x - s * 4, y + 2]], M, {"toon": 2, "glad": true})
		t.ov(x + s * 4.0, y - 4.4 + pik, 3.3, 3.1, M, {"toon": 2})
		t.ov(x + s * 4.6, y - 3.2 + pik, 1.9, 1.4, [Color("#F8EBDA")], {"toon": 0, "glad": true, "lijn": false})
		t.stip([[int(x + s * 5.0), int(y - 5.4 + pik)]], H.OOG)
		t.stip([[int(x + s * 7.4), int(y - 4.0 + pik)], [int(x + s * 8.4), int(y - 4.0 + pik)]], Palet.GEEL[4])
		if k >= 2: t.vh([[x - 2, y - 1], [x - s * 6, y - 10 + (6 if k == 3 else 0)], [x + 4, y - 1]], M, {"toon": 2, "glad": true})
		else: t.ov(x - s * 0.8, y - 0.4, 3.2, 1.9, M, {"toon": 2, "glad": true})
	return Art.Plaat.new(t.klaar(), -32, -70)

## In het water: eerst niets, dan twee ogen, dan een kikker met een kaartje op zijn kop.
static func kikker(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	if k == 0: return Art.Plaat.new(H.doek(1, 1), 0, 0)
	var t := Penseel.new(28, 28)
	var K := [Color("#CFE59A"), Color("#A9CF7F"), Color("#84B36E"), Color("#628F62")]
	var y := 20.0 if k == 1 else 14.0
	if k == 2: t.ov(14, y + 6, 9, 6.5, K, {"toon": 1})
	t.ov(14, y + 1, 8, 5.4, K, {"toon": 1})
	for x: float in [9.5, 18.5]:
		t.ov(x, y - 4, 3.2, 3.2, K, {"toon": 1})
		t.ov(x, y - 4, 1.9, 2.0, [Color("#FFFFFF")], {"toon": 0, "glad": true, "lijn": false})
		t.ov(x + 0.4, y - 4, 1.0, 1.4, [H.OOG], {"toon": 0, "glad": true, "lijn": false})
	t.slinger([[9, y + 2], [14, y + 4], [19, y + 2]], 1.0, [K[3]], {"toon": 0, "glad": true, "lijn": false})
	if k == 2: t.vh([[8, y - 7], [20, y - 10], [21, y - 5], [9, y - 2.5]], [Color("#FBEFC6"), Color("#F3E0AC"), Color("#E0C88C")], {"toon": 0})
	var img := t.klaar()
	for yy in range(24, 28): for x in 28: img.set_pixel(x, yy, Color(0, 0, 0, 0))
	for x in range(4, 24): if x % 5 != 2: img.set_pixel(x, 24, Color(WATER[0], 0.9))
	return Art.Plaat.new(img, -14, -24)

## Heel klein, onder aan de tuinmuur: een rood deurtje met een trapje. beeld 1: het gaat open en er kijkt iemand naar buiten.
static func muisdeur(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var R := H.KORAAL
	return H.wand("z", Rect2(-4, 0, 9, 10), func(u: float, v: float):
		var q := Vector2(u, v)
		var boog := absf(u) < 3.0 and (v < 4.6 or q.distance_to(Vector2(0, 4.6)) < 3.0)
		if v < 1.0: return S[1] if absf(u) < 3.8 else null
		if not boog: return S[2] if absf(u) < 3.7 and (v < 4.6 or q.distance_to(Vector2(0, 4.6)) < 3.7) else null
		if k == 1:
			for e: float in [-0.95, 0.95]: if q.distance_to(Vector2(e, 4.3)) < 0.56: return H.OOG
			if q.distance_to(Vector2(0, 3.1)) < 0.6: return R[1]
			if q.distance_to(Vector2(0, 3.6)) < 2.25: return Color("#F1EAF0")
			for e: float in [-1.8, 1.8]: if q.distance_to(Vector2(e, 6.0)) < 1.25: return Color("#F7C6C6")
			return Color("#5A4B58") if u < 2.4 else R[3]
		if q.distance_to(Vector2(1.6, 3.4)) < 0.5: return H.MESSING[1]
		return R[3] if absf(u) < 0.3 else (R[2] if u < 0.0 else R[1]), 0.5)

## Een slak die over de rand van de muur gaat, heel langzaam. 2 beeldjes: kop uit, kop een beetje in.
static func slak(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(24, 18)
	var L := [Color("#F2D7B4"), Color("#DDB88E"), Color("#BF966F")]
	var HU := [Color("#F8CFA2"), Color("#EBAF82"), Color("#D08E6C"), Color("#A86F5C")]
	var x := 1.0 if k == 1 else 0.0
	t.slinger([[19 - x, 13], [12, 15], [4 + x, 14.4]], 3.4, L, {"toon": 1})
	t.ov(4.6 + x, 11.8, 2.5, 2.9, L, {"toon": 1, "lijn": false})
	for d: float in [0.0, 2.4]: t.st([[4.0 + d + x, 10], [2.6 + d * 1.5 + x, 6.6 + x]], 1.0, [L[2]], {"toon": 0, "glad": true, "lijn": false})
	t.ov(13, 8.6, 6.2, 5.8, HU, {"bol": true})
	t.ring(13.4, 8.8, 3.6, 3.4, 1.2, [HU[3]], {"toon": 0, "glad": true, "lijn": false, "van": 20, "tot": 320})
	return Art.Plaat.new(t.klaar(), -12, -17)
