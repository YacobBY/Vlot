# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Dingen van het water (Bron, verhaal 1, hoofdstukje 3 tot en met 5): de touwen van de pont, het ronde raampje van Meeuw van dichtbij, bellen, het touw langs de kant, de stam op de kade, een groene vlag.
const B := preload("res://onderdelen/bron/basis.gd")
const T7 := preload("res://onderdelen/tas7.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")

# ------------------------------------------------------------------ touwen, in pixels

const TOUW := [Color("#EBD7AC"), Color("#D3B683"), Color("#A98559"), Color("#7C5F49")]      ## licht, midden, schaduw, rand

## Een touw door punten, twee pixels dik met een draaiing erin en een rand eromheen.
static func _touw(img: Image, l: Array, dik := 1) -> void:
	var px := {}
	var n := 0
	for i in l.size() - 1:
		var a: Vector2 = l[i]
		var b: Vector2 = l[i + 1]
		var m := maxi(ceili(a.distance_to(b)), 1)
		for k in m + 1:
			var q := a.lerp(b, float(k) / m)
			n += 1
			for d in dik + 1:
				var w := Vector2i(roundi(q.x), roundi(q.y) + d)
				px[w] = TOUW[1] if n % 4 == 0 else (TOUW[0] if d == 0 else TOUW[2])
	for w: Vector2i in px:
		for o: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var z := w + o
			if not px.has(z) and z.x >= 0 and z.y >= 0 and z.x < img.get_width() and z.y < img.get_height(): img.set_pixelv(z, TOUW[3])
	for w: Vector2i in px: if w.x >= 0 and w.y >= 0 and w.x < img.get_width() and w.y < img.get_height(): img.set_pixelv(w, px[w])

## Doorhangend van a naar b, `zak` pixels diep.
static func _hang(a: Vector2, b: Vector2, zak: float) -> Array:
	var l := []
	for i in 21:
		var t := i / 20.0
		l.append(a.lerp(b, t) + Vector2(0, 4.0 * zak * t * (1.0 - t)))
	return l

## Slagen om een bolder (het midden van de band, halve breedte), met een knoop ervoor.
static func _slagen(img: Image, m: Vector2, rx: float, n: int, knoop: bool) -> void:
	for i in n:
		var l := []
		for k in 13:
			var a := PI * k / 12.0
			l.append(m + Vector2(-cos(a) * rx, sin(a) * 3.4 + i * 3.0))
		_touw(img, l)
	if knoop:
		_touw(img, [m + Vector2(-2, 2), m + Vector2(2, 6), m + Vector2(3, 3), m + Vector2(-1, 5), m + Vector2(-4, 9)], 1)
		_touw(img, [m + Vector2(2, 6), m + Vector2(4, 11)], 1)

static func _leeg(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
static func _knip(img: Image) -> Art.Plaat:
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)

## De touwen van de pont op pontkade: 1 = zoals altijd, 2, en 3 = uit voorzorg. (0, 0) = pixel (0, 0) van de plek.
static func touwen(n: int) -> Art.Plaat:
	var img := _leeg(270, 360)
	_touw(img, _hang(Vector2(246, 199), Vector2(256, 205), 2.0))
	_slagen(img, Vector2(259, 203), 8.0, 2, true)
	if n > 1:
		_touw(img, _hang(Vector2(201, 203), Vector2(206, 224), 3.0))
		_touw(img, _hang(Vector2(222, 205), Vector2(216, 224), 2.0))
		_slagen(img, Vector2(211, 224), 8.5, 2, true)
	if n > 2:
		_touw(img, _hang(Vector2(163, 197), Vector2(64, 236), 15.0))
		_slagen(img, Vector2(60, 238), 8.0, 2, true)
		_touw(img, _hang(Vector2(190, 208), Vector2(205, 228), 5.0))
	return _knip(img)

## Het eind van het touw langs de kant van de gracht: 0 het komt net boven, 1 het tikt tegen de kade, 2 strak (er wordt aan getrokken). (0, 0) = de rand van de kade.
static func touweind(n: int) -> Art.Plaat:
	var img := _leeg(70, 50)
	var o := Vector2(40, 22)
	match n:
		0: _touw(img, [o + Vector2(-16, -7), o + Vector2(-12, -10), o + Vector2(-8, -8), o + Vector2(-6, -4)])
		1:
			_touw(img, [o + Vector2(-24, -12), o + Vector2(-16, -14), o + Vector2(-8, -9), o + Vector2(-2, -3), o + Vector2(3, 2), o + Vector2(10, 4), o + Vector2(16, 9), o + Vector2(11, 13), o + Vector2(5, 10)])
			_touw(img, [o + Vector2(4, 9), o + Vector2(0, 14)])
		2:
			_touw(img, [o + Vector2(-34, -18), o + Vector2(2, 1), o + Vector2(14, 7)])
			_touw(img, [o + Vector2(14, 7), o + Vector2(20, 12), o + Vector2(14, 16), o + Vector2(8, 12)])
	return Art.Plaat.new(img.get_region(img.get_used_rect()), img.get_used_rect().position.x - int(o.x), img.get_used_rect().position.y - int(o.y))

## Het touw van de kade naar de stam in de gracht, in pixels van de plek: los op het water, of strak (er wordt aan getrokken; n = 1 trilt).
static func touw_gracht(strak: bool, n: int) -> Art.Plaat:
	var img := _leeg(270, 360)
	if strak:
		_touw(img, [Vector2(146, 205), Vector2(150, 222 + n), Vector2(155, 240)])
		_touw(img, [Vector2(155, 240), Vector2(163, 247), Vector2(158, 252), Vector2(151, 247)])
	else:
		_touw(img, [Vector2(146, 205), Vector2(139, 210), Vector2(140, 216), Vector2(148, 219), Vector2(151, 224), Vector2(146, 229), Vector2(147, 234), Vector2(154, 240), Vector2(162, 243), Vector2(168, 249), Vector2(160, 252), Vector2(155, 248)])
	return _knip(img)

## Bellen: hij is al een tijdje onder.
static func bellen(n: int) -> Art.Plaat:
	var img := _leeg(40, 30)
	for q: Array in [[[20, 18, 3], [14, 14, 2], [26, 13, 1]], [[19, 15, 4], [13, 19, 2], [27, 17, 3]], [[21, 13, 3], [15, 16, 4], [26, 20, 2], [20, 21, 1]], [[18, 19, 2], [24, 15, 4], [13, 13, 1]]][n]:
		var r: int = q[2]
		for y in range(-r, r + 1): for x in range(-r, r + 1):
			var d := Vector2(x, y).length()
			if d > r + 0.3: continue
			var k := Color("#F6FDFB") if d > r - 0.9 else Color("#BFE2E2")
			if r > 1 and x == 1 and y == -1: k = Color.WHITE
			if r > 2 and y > 0 and d > r - 0.9: k = Color("#9CCBD0")
			img.set_pixel(q[0] + x, q[1] + y, k)
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - 20, r.position.y - 17)

# ------------------------------------------------------------------ het ronde raampje van de woonboot, van dichtbij

const KOPER := ["#FFE9B0", "#F4C777", "#DDA055", "#B97C48", "#8E5C43", "#643F3A"]
const LICHT := ["#FFF3C4", "#FFE3A0", "#F9CB7E", "#E8AD66", "#C98B58"]
const NACHT := ["#4A4A78", "#3C3B66", "#302F55", "#262546"]
const PLANK := ["#5B6C9A", "#4C5B88", "#3F4B76", "#333C63", "#282F50"]
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
static func _uit(rij: Array, toon: float, x: int, y: int) -> Color:
	var d: float = (BAYER[posmod(y, 4) * 4 + posmod(x, 4)] + 0.5) / 16.0
	return Color(rij[clampi(floori(toon + d), 0, rij.size() - 1)])

## stand: donker  licht  loopt0..3 (Meeuw ijsbeert, Enzo hangt)  meeuw meeuw_praat meeuw_dicht meeuw_sip (hij steekt zijn kop naar buiten)  kaars_uit. (0, 0) = het midden van het raampje.
static func raampje(stand: String) -> Art.Plaat:
	const R := 66
	var img := _leeg(R * 2 + 1, R * 2 + 1)
	var aan := stand != "donker" and stand != "kaars_uit"
	var kop := stand.begins_with("meeuw")
	for j in R * 2 + 1: for i in R * 2 + 1:
		var q := Vector2(i - R, j - R)
		var d := q.length()
		if d > 64.0: continue
		if d > 56.0:                                                       # het blauwe hout van de boot, als een rand om het raam
			var t := 1.6 + (0.9 if posmod(j, 13) == 0 else 0.0) - (0.7 if posmod(j, 13) == 1 else 0.0) + (q.y - q.x) / 90.0
			img.set_pixel(i, j, _uit(PLANK, t if d < 63.0 else 4.0, i, j))
			continue
		if d > 44.0:                                                       # de koperen ring
			var r := (d - 44.0) / 12.0
			var licht := (q.normalized().dot(Vector2(0.6, -0.8))) * (1.0 if r > 0.5 else -1.0)
			var toon := 2.0 - licht * 1.5 + (1.4 if r > 0.90 or r < 0.10 else 0.0)
			if r > 0.42 and r < 0.56: toon = 0.9 - q.normalized().dot(Vector2(0.6, -0.8)) * 0.9
			for k in 8:
				var b := Vector2.from_angle(TAU * (k + 0.5) / 8.0) * 50.0
				if q.distance_to(b) < 2.9: toon = 1.4 + (q - b).dot(Vector2(-0.6, 0.8)) * 0.7
				elif q.distance_to(b) < 3.8: toon = 4.0
			img.set_pixel(i, j, _uit(KOPER, toon, i, j))
			continue
		if aan:
			var t := 0.4 + q.distance_to(Vector2(20, 16)) / 24.0
			if absf(q.y - 30.0) < 1.5: t += 1.4                            # de plank achter het raam
			elif q.y > 31.0: t += 0.8
			img.set_pixel(i, j, _uit(LICHT, t, i, j))
		else:
			var glans := fposmod(q.x + q.y * 0.8 + 300.0, 70.0)
			img.set_pixel(i, j, _uit(NACHT, 1.2 + d / 40.0 - (1.2 if glans < 9.0 or (glans > 13.0 and glans < 16.0) else 0.0), i, j))
	_kaars(img, R, aan, kop)
	if stand.begins_with("loopt"):
		var n := int(stand.right(1))
		var x: int = [-14, 0, 12, 0][n]
		_schim(img, R, "beeld/dieren/vleermuis", "vleermuis/%s/3" % ("praatA" if n % 2 == 0 else "rust"), Vector2i(-19, 24), 1.18, 1.1)
		_schim(img, R, "beeld/dieren/meeuw@foto", "meeuw@foto/%s/%d" % [["loopA", "loopM", "loopB", "loopM"][n], 0 if n < 2 else 3], Vector2i(x, 31), 1.0, 0.0)
	elif kop:
		var p: Art.Plaat = B.uit_kast("beeld/portretten/meeuw@foto", "meeuw@foto/%s" % {"meeuw": "neutraal/0", "meeuw_praat": "neutraal/2", "meeuw_dicht": "neutraal/dicht", "meeuw_sip": "sip/0"}[stand])
		for y in p.img.get_height(): for x in p.img.get_width():
			var k := p.img.get_pixel(x, y)
			if k.a == 0.0: continue
			var q := Vector2i(x + p.dx, y + p.dy + 58)
			if Vector2(q).length() > 57.0: continue                          # hij leunt over de ring naar buiten
			if q.x + R >= 0 and q.y + R >= 0 and q.x <= R and q.y <= R: img.set_pixel(q.x + R, q.y + R, k)
	return _om(img, R)

static func _om(img: Image, r: int) -> Art.Plaat:
	var u := img.get_used_rect()
	return Art.Plaat.new(img.get_region(u), u.position.x - r, u.position.y - r)

static func _kaars(img: Image, R: int, aan: bool, kop: bool) -> void:
	if kop: return
	for y in range(8, 30): for x in range(17, 24): img.set_pixel(R + x, R + y, Color(["#FFF6DC", "#F6E6C2", "#E6CFA6", "#C9AE8C"][clampi((23 - x) / 2, 0, 3)]) if aan else Color(["#7B7BA4", "#6A6A95", "#585885", "#4A4A75"][clampi((23 - x) / 2, 0, 3)]))
	for x in range(13, 28): for y in range(28, 31): img.set_pixel(R + x, R + y, Color("#C98B52") if aan else Color("#504A70"))
	for y in range(5, 8): img.set_pixel(R + 20, R + y, Color("#5A4448"))
	if aan:
		for y in range(-9, 6): for x in range(-5, 6):
			var d := Vector2(x / (3.4 if y > -3 else 2.2 * (y + 10) / 7.0 + 0.3), (y + 0.5) / 7.0).length()
			if d < 1.0: img.set_pixel(R + 20 + x, R + y, Color("#FFFDF0") if d < 0.45 else (Color("#FFE27A") if d < 0.75 else Color("#FFB85C")))
	else:
		for i in 14: img.set_pixel(R + 20 + roundi(sin(i * 0.7) * 2.0), R + 3 - i, Color("#9A9BC2").lerp(Color("#4A4A78"), i / 15.0))

## Een dier als schim op het licht: 
static func _schim(img: Image, R: int, vel: String, naam: String, voet: Vector2i, maal: float, ver: float) -> void:
	var p: Art.Plaat = B.uit_kast(vel, naam)
	var b := roundi(p.img.get_width() * maal)
	var h := roundi(p.img.get_height() * maal)
	for y in h: for x in b:
		if p.img.get_pixel(mini(int(x / maal), p.img.get_width() - 1), mini(int(y / maal), p.img.get_height() - 1)).a == 0.0: continue
		var q := Vector2i(roundi(p.dx * maal) + x, roundi(p.dy * maal) + y) + voet
		if Vector2(q).length() > 44.0: continue
		img.set_pixel(q.x + R, q.y + R, _uit(["#8A5A4C", "#754A47", "#613D44"], 1.4 + Vector2(q).distance_to(Vector2(20, 0)) / 60.0, q.x + R, q.y + R) if ver == 0.0 else _uit(["#C08A62", "#AC7757", "#98664F"], 0.6 + Vector2(q).distance_to(Vector2(20, 0)) / 60.0, q.x + R, q.y + R))

# ------------------------------------------------------------------ de stam op de kade

## De zwarte stam met de scheve tak en de twee knoesten, nat, op de kade. krab: 0 niemand, 1 oogjes in de knoest, 2 het krabbetje kijkt eruit.
static func stam(krab: int) -> Art.Plaat:
	var v := T7.Vat.new()
	v.maat = 0.82
	v.T = Transform3D(Basis(Vector3.UP, 0.10), Vector3.ZERO)
	var bast := func(q: Vector3, n: Vector3) -> Variant:
		var a := atan2(q.y - 3.9, q.z) * 2.6 + Ruis.vlek(q.x * 0.5 + 50.0, 3.0, 1.3, 6) * 1.4
		if fposmod(a, 1.0) < 0.32 and Ruis.punt(floori(q.x * 0.55 + floorf(a) * 1.7), floori(a), 6) > 0.22: return 2
		if n.y > 0.8 and Ruis.punt(floori(q.x * 0.8), floori(q.z * 0.8), 9) < 0.10: return ["mos", 3]
		return -2 if n.y > 0.84 else 0
	v.eigen(Vector3(0, 3.9, 0), func(q: Vector3) -> float:
		var r := 3.7 + 0.35 * sin(q.x * 0.5) + clampf(-q.x - 8.0, 0.0, 8.0) * 0.10
		return maxf(Vector2(q.y, q.z).length() - r, absf(q.x) - 15.0) * 0.8, 17.0, "stam", "stam", {"kl": bast})
	for s: float in [-1.0, 1.0]: v.bus(Vector3(s * 15.0, 3.9, 0), 0.25, 3.5, 3.5, "hout", "kop%d" % int(s), {"as": Basis(Vector3.BACK, PI / 2), "rond": 0.1, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if fposmod(Vector2(q.x, q.z).length(), 1.25) < 0.45 else -1})
	# de tak, met twee knoesten
	v.staf(Vector3(4.0, 6.6, 0), Vector3(5.4, 12.0, -0.6), 1.5, 1.15, "stam", "tak", {"kl": bast})
	v.staf(Vector3(5.4, 12.0, -0.6), Vector3(2.6, 17.0, -0.4), 1.15, 0.9, "stam", "tak")
	v.staf(Vector3(2.6, 17.0, -0.4), Vector3(6.2, 22.4, -1.0), 0.9, 0.55, "stam", "tak")
	v.staf(Vector3(5.5, 12.2, -0.6), Vector3(10.4, 15.6, -1.4), 0.7, 0.45, "stam", "tak")
	for q: Vector3 in [Vector3(5.4, 12.0, -0.4), Vector3(2.6, 17.0, -0.2)]: v.bol(q, Vector3(1.9, 2.0, 1.8), "stam_l", "tak", {"vloei": 0.5})
	for q: Array in [[6.8, 23.2, 0.5], [7.6, 21.4, -0.4], [11.2, 16.6, 0.4]]: v.bol(Vector3(q[0], q[1], -1.0), Vector3(1.8, 1.0, 0.6), "mos", "blad%d" % int(q[0] * 10), {"hoek": Vector3(0, 0, q[2])})
	# het gat in de stam waar het krabbetje woont
	v.stempel(Vector3(-5.0, 4.2, 3.9), ["..lllll..", ".lkkkkkl.", "lkddddddl", "lkddddddl", "lkddddddl", ".lkddddl.", "..lllll.."], {"l": ["stam_l", 1], "k": Color("#1F1A24"), "d": Color("#322A36")}, {"diep": 2.4})
	if krab == 1: v.stempel(Vector3(-5.0, 4.2, 4.2), [".........", "..ww.ww..", "..wx.wx.."], {"w": Color("#FFFFFF"), "x": Color("#3A2A30")}, {"diep": 3.4})
	elif krab == 2: v.stempel(Vector3(-5.0, 5.0, 4.4), ["..ww..ww..", "..wx..wx..", "...r..r...", "rr.rRRr.rr", "RrorrrrorR", ".rorrrror.", "...oooo..."], {"w": Color("#FFFFFF"), "x": Color("#3A2A30"), "r": Color("#E8825C"), "R": Color("#F6AE88"), "o": Color("#B9543C")}, {"diep": 4.0, "vrij": true})
	var p: Art.Plaat = v.klaar()
	return B.stapel([[B.vlek(-3.0, 2.0, 30.0, 7.5), 0, 0], [B.vlek(-1.0, 4.0, 25.0, 9.0, Color(0.33, 0.42, 0.52, 0.22)), 0, 0], [p, 0, 0]])

# ------------------------------------------------------------------ de groene vlag op de snackbar

static func vlag(n: int) -> Art.Plaat:
	var img := _leeg(40, 42)
	for y in range(4, 40): for x in 2: img.set_pixel(4 + x, y, Color("#8F6B4F") if x == 0 else Color("#C79C70"))
	for q: Array in [[4, 3], [5, 3], [4, 2], [5, 2]]: img.set_pixel(q[0], q[1], Color("#EDB952"))
	for x in 26:
		var w := sin(x * 0.34 - n * PI / 2.0) * (0.6 + x * 0.075)
		for y in 17:
			var yy := 6 + y + roundi(w)
			var licht := cos(x * 0.34 - n * PI / 2.0)
			var k := Color("#7FBF8A") if licht > -0.2 else Color("#63A57B")
			if licht > 0.72: k = Color("#9DD5A0")
			var oog := Vector2(x - 9.5, y - 7.0).length() < 2.7 or Vector2(x - 17.5, y - 7.0).length() < 2.7
			if oog: k = Color("#FFFDF6")
			if (absi(x - 10) < 2 or absi(x - 18) < 2) and absi(y - 7) < 2: k = Color("#3F3843") if (x in [10, 18] or x in [9, 17]) else k
			if y in [12, 13] and x > 8 and x < 20: k = Color("#3F6E58") if y == 12 else (Color("#FFFDF6") if x % 3 == 0 else k)
			if y == 0 or y == 16 or x == 25: k = Color("#477B60")
			img.set_pixel(6 + x, yy, k)
	return Art.Plaat.new(img.get_region(img.get_used_rect()), img.get_used_rect().position.x - 5, img.get_used_rect().position.y - 40)

static func dingen() -> Dictionary:
	var d := {}
	for n in 3:
		d["touwen#%d" % (n + 1)] = touwen.bind(n + 1)
		d["touweind#%d" % n] = touweind.bind(n)
		d["stam_kade#%d" % n] = stam.bind(n)
	d["touw_gracht#los"] = touw_gracht.bind(false, 0)
	for n in 2: d["touw_gracht#strak%d" % n] = touw_gracht.bind(true, n)
	for n in 4:
		d["bellen#%d" % n] = bellen.bind(n)
		d["vlag_groen#%d" % n] = vlag.bind(n)
	return d

## Het raampje heeft een eigen vel: het is groot, en staat alleen in hoofdstukje 4.
static func raampjes() -> Dictionary:
	var d := {}
	for s: String in ["donker", "licht", "kaars_uit", "loopt0", "loopt1", "loopt2", "loopt3", "meeuw", "meeuw_praat", "meeuw_dicht", "meeuw_sip"]: d["raampje/" + s] = raampje.bind(s)
	return d
