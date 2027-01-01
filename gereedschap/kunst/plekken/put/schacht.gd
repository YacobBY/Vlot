# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De put van dichtbij, pixel voor pixel gerekend: je kijkt er schuin in. De lagen stenen worden naar beneden toe kleiner en donkerder, en heel diep ligt het water met een cirkel lucht erin.
## Alles in pixels vanaf het midden van de rand. `k` = hoe groot een ring op een diepte nog is: 1 op de rand, KW bij het water.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

const BUITEN := Vector2(95, 50)               ## de rand van buiten: halve breedte en hoogte
const BINNEN := Vector2(74, 38.5)             ## en van binnen
const WEG := 29.0                             ## zoveel lager ligt het punt waar alles in de diepte naartoe loopt
const KW := 0.43
const HOOG := 45.0                            ## de buitenmuur, aan de voorkant
const LAGEN := 7
const KRANS := 20                             ## dekstenen

const STEEN := [Color("#FFFBF4"), Color("#F0E9E3"), Color("#DED4D5"), Color("#C7BCC6"), Color("#AA9FB2"), Color("#8B819B"), Color("#6E6684"), Color("#56506D")]
const DIEP := [Color("#EFE7E1"), Color("#D5CCD1"), Color("#B8AFBE"), Color("#9790AA"), Color("#777593"), Color("#5B5F82"), Color("#454E72"), Color("#353F63"), Color("#293254"), Color("#202847")]
const MOS := [Color("#CFE08C"), Color("#ABC877"), Color("#88AD69"), Color("#6A9162"), Color("#52765A"), Color("#40605A")]
const LUCHT := [Color("#FBFEFF"), Color("#D3ECF9"), Color("#AED8F2"), Color("#8EC4EA")]
const WATER := [Color("#9CC4E6"), Color("#6B9ACB"), Color("#4A78AE"), Color("#365C8E"), Color("#2A4872"), Color("#21385C")]

static func midden(k: float) -> float: return WEG * (1.0 - k)

## Op welke ring ligt dit punt? Groter dan 1 is buiten de opening.
static func ring(q: Vector2) -> float:
	var a := q.x * q.x / (BINNEN.x * BINNEN.x)
	var b := (q.y - WEG) / BINNEN.y
	var c := WEG / BINNEN.y
	var u := 1.0 - c * c
	return (b * c + sqrt(maxf(0.0, b * b * c * c + u * (a + b * b)))) / u

static func _buiten(q: Vector2, y := 0.0) -> float: return Vector2(q.x / BUITEN.x, (q.y - y) / BUITEN.y).length()

## Welke steen zie je hier? 0 = niets, -1 = water. En hoe diep (0 op de rand, 1 bij het water; buiten: 0 boven, 1 onder).
static func _steen(q: Vector2) -> Vector2:
	var k := ring(q)
	if k < KW: return Vector2(-1, 1)
	if k < 1.0:
		var d := (1.0 / k - 1.0) / (1.0 / KW - 1.0)
		var laag := int(d * LAGEN)
		var h := atan2((q.y - midden(k)) / (BINNEN.y * k), q.x / (BINNEN.x * k))
		var s := (h + PI) / TAU * 17.0 + 0.5 * (laag & 1) + Ruis.punt(laag, 3, 5) * 0.4
		return Vector2(10000 + laag * 100 + floori(s), d)
	if _buiten(q) < 1.0:
		var h := atan2(q.y / BUITEN.y, q.x / BUITEN.x)
		return Vector2(90000 + floori((h + PI) / TAU * KRANS + 0.3), 0)
	if q.y > 0.0 and absf(q.x) < BUITEN.x:
		var rand := BUITEN.y * sqrt(1.0 - pow(q.x / BUITEN.x, 2.0))
		var y := q.y - rand
		if y > HOOG: return Vector2.ZERO
		var laag := int(y / 11.3)
		var s := (asin(q.x / BUITEN.x) / PI + 0.5) * 12.0 + 0.5 * (laag & 1) + Ruis.punt(laag, 4, 9) * 0.3
		var steen := floori(s)
		var half := Ruis.heel(steen, laag, 41) % 5 == 0
		return Vector2(50000 + laag * 100 + steen * 2 + (1 if half and s - steen > 0.5 else 0), y / HOOG)
	return Vector2.ZERO

## Mos groeit in kussentjes: boven zoveel groeit het hier. Van onder naar boven gekeken is de rand van een kussentje licht.
static func _mos(x: int, y: int) -> float: return Ruis.vlek(x, y * 1.4, 21.0, 61) * 0.7 + Ruis.vlek(x, y, 5.0, 62) * 0.3
static func _mostint(x: int, y: int, grens: float, t: float) -> Color:
	t += (Ruis.punt(x / 2, y, 8) - 0.5) * 1.3
	if _mos(x, y - 1) <= grens: t -= 1.3
	elif _mos(x, y + 1) <= grens or _mos(x - 1, y) <= grens: t += 1.0
	return MOS[clampi(int(t), 0, 5)]

const B := 204
const H := 168
const OX := 102
const OY := 58

static func put(_p := {}) -> Art.Plaat:
	var nr := PackedInt32Array()
	nr.resize(B * H)
	var dp := PackedFloat32Array()
	dp.resize(B * H)
	for y in H:
		for x in B:
			var w := Vector2(x + 0.5 - OX + (Ruis.vlek(x, y, 8.0, 21) - 0.5) * 2.6, y + 0.5 - OY + (Ruis.vlek(x, y, 8.0, 22) - 0.5) * 2.0)
			var echt := Vector2(x + 0.5 - OX, y + 0.5 - OY)
			# de randen zelf blijven strak: alleen de voegen golven
			var strak := _steen(echt)
			if strak.x == 0: continue
			var r := strak
			if strak.x > 0:
				r = _steen(w)
				if int(r.x) / 10000 != int(strak.x) / 10000: r = strak
			nr[y * B + x] = int(r.x)
			dp[y * B + x] = r.y
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	for y in range(1, H - 1):
		for x in range(1, B - 1):
			var i := y * B + x
			var n := nr[i]
			if n == 0: continue
			var q := Vector2(x + 0.5 - OX, y + 0.5 - OY)
			if n == -1:
				img.set_pixel(x, y, water_kleur(q, 0))
				continue
			var z := Ruis.heel(n, 7, 3)
			var voeg := nr[i - 1] != n or nr[i - B] != n
			var hoog := nr[i - B * 2] != n or nr[i + 1] != n
			var laag_ := nr[i + B] != n or nr[i - 2] != n
			var m := _mos(x, y)
			var grens := 0.0
			var c: Color
			var t := 0.0
			if n >= 90000:                                                   # de dekstenen: bijna wit in de zon
				t = 0.75 + (z >> 3) % 3 * 0.45 - q.x * 0.005
				if voeg: t += 2.0
				elif hoog: t -= 0.8
				elif laag_: t += 0.6
				# de binnenkant van de rand is rond: daar valt het licht weg
				if ring(q) < 1.05: t += 1.2
				c = STEEN[clampi(int(t), 0, 7)]
				grens = 0.69
				if m > grens: c = _mostint(x, y, grens, minf(t, 1.6) + 0.9)
			elif n >= 50000:                                                 # de buitenmuur
				t = 2.4 + (z >> 3) % 4 * 0.42 - q.x * 0.011 + dp[i] * 0.5
				if dp[i] * HOOG < 4.0: t += 1.5                               # onder de dekstenen hangt schaduw
				if voeg: t += 1.9
				elif hoog: t -= 0.9
				elif laag_: t += 0.7
				c = STEEN[clampi(int(t), 0, 7)]
				grens = 0.75 - pow(dp[i], 2.0) * 0.17
				if m > grens: c = _mostint(x, y, grens, minf(t, 3.4) * 0.5 + 1.2)
			else:                                                            # de binnenkant: naar beneden steeds donkerder; links valt de zon nog even naar binnen
				var d: float = dp[i]
				var kant := q.x / BINNEN.x / ring(q)
				t = 1.5 + 6.6 * pow(d, 0.80) + kant * 1.0 + (z >> 3) % 4 * 0.34 + (0.25 if (x + y) % 2 else 0.0)
				if kant < 0.1 and d < 0.42: t -= 0.9 * (1.0 - d / 0.42)
				if voeg: t += 1.5
				elif hoog: t -= 0.7
				elif laag_: t += 0.5
				if d < 0.07 and q.y < 0.0: t += 1.0                            # de schaduw van de rand
				c = DIEP[clampi(int(t), 0, 9)]
				grens = 0.67 + d * 0.16
				if m > grens and d < 0.7: c = _mostint(x, y, grens, 1.6 + t * 0.50)
			img.set_pixel(x, y, c)
	# de omlijning
	for y in H:
		for x in B:
			if nr[y * B + x] != 0 and not (x in [0, B - 1] or y in [0, H - 1]): continue
			for v: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var g := Vector2i(x, y) + v
				if g.x < 1 or g.y < 1 or g.x > B - 2 or g.y > H - 2 or nr[g.y * B + g.x] == 0: continue
				var k := img.get_pixelv(g)
				if k.a == 0.0: continue
				img.set_pixel(x, y, Color(k.r * 0.58, k.g * 0.58, k.b * 0.58))
				break
	return Art.Plaat.new(img, -OX, -OY)

# ------------------------------------------------------------------ het water, heel diep

## Het water met een cirkel lucht erin. k = 0 stil; 1, 2, 3 = er loopt een rimpel doorheen, zoals een stem.
static func water_kleur(q: Vector2, k: int) -> Color:
	var n := Vector2(q.x / (BINNEN.x * KW), (q.y - midden(KW)) / (BINNEN.y * KW))
	var r := n.length()
	if r > 0.94: return WATER[1] if Ruis.punt(int((n.angle() + PI) * 5.0), 3, 4) > 0.35 else WATER[3]
	var golf := 0.0
	if k > 0: golf = sin(r * 15.0 - k * TAU / 3.0)
	var m := n + n.normalized() * golf * 0.075 - Vector2(-0.05, -0.06)
	if k > 0 and golf > 0.72 and r > 0.12: return LUCHT[0] if m.length() < 0.66 else WATER[0]
	if m.length() < 0.66:
		# een wolkje in de lucht
		var w := minf(Vector2((m.x + 0.06) / 0.20, (m.y + 0.02) / 0.26).length(), minf(Vector2((m.x - 0.17) / 0.17, (m.y - 0.07) / 0.16).length(), Vector2((m.x + 0.27) / 0.15, (m.y - 0.08) / 0.15).length()))
		if w < 1.0 and m.y < 0.17: return LUCHT[0]
		return LUCHT[1 if m.length() < 0.34 or m.x - m.y > 0.42 else (2 if m.length() < 0.58 else 3)]
	if m.length() < 0.74: return WATER[1]
	return WATER[clampi(3 + int(r * 1.9 + (0.4 if golf < -0.4 else 0.0) - 0.2), 2, 5)]

static func water(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var b := int(BINNEN.x * KW) + 1
	var h := int(BINNEN.y * KW) + 1
	var img := Image.create_empty(b * 2, h * 2, false, Image.FORMAT_RGBA8)
	var my := int(midden(KW))
	for y in h * 2:
		for x in b * 2:
			var q := Vector2(x - b + 0.5, y - h + 0.5 + my)
			if ring(q) < KW: img.set_pixel(x, y, water_kleur(q, k))
	return Art.Plaat.new(img, -b, -h + my)
