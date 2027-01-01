# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat bij het stadhuis los is. Wat op zijn plaats hoort is getekend in pixels van het beeld (`_vel`, met voetpunt); wat op de grond staat komt uit het Vat van onderdelen/tas7.gd.
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const G := preload("gevel.gd")
const B := preload("res://onderdelen/bron/basis.gd")
const T7 := preload("res://onderdelen/tas7.gd")
const Hoed := preload("res://onderdelen/bron/hoed.gd")
const GROEN := ["#8FBFA6", "#6CA08A", "#4F8573", "#3B6A5E", "#2C514B", "#203D3B"]

static func _leeg() -> Image: return Image.create_empty(270, 480, false, Image.FORMAT_RGBA8)
## Van een vel in pixels van het beeld naar een plaat met voetpunt `o`.
static func _klaar(img: Image, o: Vector2i, rand := false) -> Art.Plaat:
	if rand:
		var uit := img.duplicate() as Image
		var u := img.get_used_rect().grow(1).intersection(Rect2i(0, 0, 270, 480))
		for y in range(u.position.y, u.end.y): for x in range(u.position.x, u.end.x):
			if img.get_pixel(x, y).a > 0.0: continue
			for w: Vector2i in [Vector2i(x, y + 1), Vector2i(x, y - 1), Vector2i(x + 1, y), Vector2i(x - 1, y)]:
				if w.x < 0 or w.y < 0 or w.x >= 270 or w.y >= 480 or img.get_pixelv(w).a == 0.0: continue
				var k := img.get_pixelv(w)
				uit.set_pixel(x, y, Color(k.r * 0.52, k.g * 0.48, k.b * 0.54))
				break
		img = uit
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - o.x, r.position.y - 120 - o.y)

static func _v(m := 1.0) -> Object:
	B.stoffen()
	var v := T7.Vat.new()
	v.maat = m
	return v

# ------------------------------------------------------------------ de deur, de zaal en de hoed

const DEUR_O := Vector2i(135, 232)
## dicht, kier (er kijkt iemand door), open (een lange gang met een loper).
static func deur(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var img := _leeg()
	var D := G.DEUR
	for y in range(D.position.y, D.end.y): for x in range(D.position.x, D.end.x):
		var q := x - 135
		var yy := y - D.position.y
		var k: Color
		var spleet := {"dicht": 0, "kier": 5, "open": 17}[stand] as int
		if absi(q) < spleet or (stand == "dicht" and q == 0):
			if stand == "dicht": k = G.uit(GROEN, 5.0, x, y)
			else:                                                               # de gang
				var diep := clampf(1.0 - absf(yy - 30.0) / 42.0, 0.0, 1.0)
				k = G.uit(["#F3CF95", "#D8A574", "#A97860", "#7C5651", "#553E46", "#3A2C38"], 4.6 - diep * 3.0 + (0.6 if stand == "kier" else 0.0), x, y)
				if stand == "open":
					if yy > 34 and absf(q) < 2.0 + (yy - 34) * 0.26: k = G.uit(["#CC6660", "#AE4F55", "#8A3D4B"], 1.8 - (yy - 34) / 30.0, x, y)
					elif yy > 34: k = G.uit(["#E2D4C7", "#B7A7A9", "#7C7082"], 1.2 + float(posmod(int(q / (1.0 + (yy - 34) * 0.10)) + yy / 5, 2)), x, y)
					if absi(yy - 12) < 3 and absi(q) < 3: k = Color("#FFF1C0")
		else:
			var s := -1 if q < 0 else 1
			var l := absi(q) - spleet                                             # vanaf de sluitkant
			var b := 21 - spleet
			var t := 1.9 + (0.8 if s < 0 else 0.0) + (1.0 if stand == "open" else 0.0)
			var in_paneel := l > 3 and l < b - 2 and (absi(yy - 17) < 12 or absi(yy - 49) < 16)
			if in_paneel: t += 0.5 + (0.9 if l == 4 or yy in [6, 34] else 0.0) - (0.9 if l == b - 3 or yy in [28, 64] else 0.0)
			if l < 1 or yy > 69: t += 1.2
			k = G.uit(GROEN, t, x, y)
			if stand != "open" and Vector2(l - 3.0, yy - 37.0).length() < 2.3: k = G.uit(G.GOUD, 1.0 + (yy - 36) * 0.5, x, y)
			if stand != "open" and absf(Vector2(l - 11.0, yy - 17.0).length() - 3.6) < 0.9: k = G.uit(G.GOUD, 1.4 + (yy - 16) * 0.16, x, y)      # een klopper
		img.set_pixel(x, y + 120, k)
	if stand == "kier":                                                         # een snavel, een oog en een zwarte pluim
		for q: Array in [[-2, 196, "#F4F1EC"], [-1, 196, "#F4F1EC"], [0, 196, "#F4F1EC"], [-3, 197, "#F4F1EC"], [-2, 197, "#3A3038"], [-1, 197, "#F4F1EC"], [0, 197, "#F4F1EC"], [1, 197, "#3E3C52"], [-3, 198, "#F2B84E"], [-2, 198, "#F4F1EC"], [-1, 198, "#F4F1EC"], [0, 198, "#D9DAE2"], [-4, 199, "#F2B84E"], [-3, 199, "#F2B84E"], [-2, 199, "#F4F1EC"], [-1, 199, "#D9DAE2"], [0, 195, "#3E3C52"], [1, 195, "#3E3C52"], [-1, 195, "#3E3C52"], [2, 196, "#3E3C52"], [-5, 200, "#D89A3E"], [-4, 200, "#D89A3E"], [-1, 200, "#F4F1EC"], [0, 200, "#D9DAE2"], [-1, 201, "#F4F1EC"], [0, 201, "#D9DAE2"], [-1, 202, "#F4F1EC"], [0, 202, "#D9DAE2"]]: img.set_pixel(135 + q[0], q[1] + 120, Color(q[2]))
	return _klaar(img, DEUR_O)

## Het grote raam boven het balkon: dicht (gordijnen), licht, of vol (een zaal vol, en iemand leest voor).
static func zaal(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var img := _leeg()
	var Z := G.ZAAL
	for y in range(Z.position.y, Z.end.y): for x in range(Z.position.x, Z.end.x):
		var q := x - 135
		var yy := y - Z.position.y
		var k: Color
		if stand == "dicht":
			k = G.uit(G.GLAS, 2.2 + yy / 40.0 - (1.2 if posmod(q + yy, 27) < 5 else 0.0), x, y)
			if absi(q) > 9 - int(3.0 * sin(yy * 0.07)): k = G.uit(["#D9A7A0", "#B9706F", "#954F59", "#713C4B"], 0.7 + 1.2 * absf(sin(q * 0.9)) + yy / 90.0, x, y)
		else:
			k = G.uit(G.WARM, 0.5 + Vector2(q / 22.0, (yy - 20) / 40.0).length() * 1.3, x, y)
			if absi(q) > 16 - int(2.0 * sin(yy * 0.07)): k = G.uit(["#E58A7C", "#B9555C", "#8A3D4B"], 0.5 + 1.1 * absf(sin(q * 0.9)), x, y)
			if stand == "vol":
				var vol := false
				for h: Array in [[-13, 48, 5.0], [-5, 51, 5.5], [4, 49, 5.0], [12, 52, 5.5], [-9, 55, 6.0], [8, 56, 6.0], [0, 56, 6.0]]:
					if Vector2(q - h[0], yy - h[1]).length() < h[2] or (absf(absf(q - h[0]) - 3.4) < 1.5 and absf(yy - h[1] + 5.0) < 2.6 and int(h[0]) % 2 != 0): vol = true
				# wie voorleest: lang, met een pluim en een krant
				if (absf(q + 1.5) < 1.6 and yy > 22 and yy < 40) or Vector2(q + 2.0, yy - 20.0).length() < 3.0 or (yy in [20, 21] and q > -9 and q < -2) or (yy in [18, 19] and q > 0 and q < 6) or Vector2((q + 1.0) / 5.0, (yy - 40.0) / 7.0).length() < 1.0: vol = true
				if absi(q + 10) < 5 and yy > 24 and yy < 34: k = Color("#FFFDF2") if yy % 3 != 0 else Color("#C9A68A")
				elif vol: k = G.uit(["#9A6A52", "#7E5449", "#633F42"], yy / 30.0, x, y)
		if q == 0 and stand != "vol" or yy in [14, 15] or absi(q) > 20: k = G.uit(G.STEEN, 0.9 + (1.0 if yy == 15 else 0.0), x, y)
		img.set_pixel(x, y + 120, k)
	# de leuning van het balkon zit ervoor
	for y in range(92, 112): for x in range(Z.position.x, Z.end.x):
		if G._portiek(x, y, false) != null: img.set_pixel(x, y + 120, Color(0, 0, 0, 0))
	return _klaar(img, Vector2i(135, 112))

## De hoed van de burgemeester, achter de leuning van het balkon. diep = hoe ver hij gezakt is.
static func hoed(p := {}) -> Art.Plaat:
	B.stoffen()
	var o := Vector2i(178, 97)
	return B.snij(B.schuif(Hoed.op(p.get("kant", 0)), 0, p.get("diep", 0)), func(x: int, y: int) -> bool:
		var q := o + Vector2i(x, y)
		return q.y >= 109 or (q.y >= 92 and G._portiek(q.x, q.y, false) != null))

# ------------------------------------------------------------------ het mededelingenbord

## Het bord van Reiger, op twee poten, met nul tot vier verklaringen eroverheen.
static func bord(p := {}) -> Art.Plaat:
	var n: int = p.get("n", 0)
	var img := _leeg()
	var HOUT := ["#D9B68C", "#BE9468", "#9C7552", "#7A5A46", "#5A4240"]
	for y in range(196, 268): for x in range(4, 62):
		var k: Variant = null
		if (absi(x - 11) < 3 or absi(x - 54) < 3) and y > 240: k = G.uit(HOUT, 1.8 + (0.8 if x in [9, 52] else 0.0), x, y)
		if y >= 200 and y < 250 and x >= 6 and x < 60:
			var rand := mini(mini(x - 6, 59 - x), mini(y - 200, 249 - y))
			k = G.uit(HOUT, [2.8, 1.0, 1.4, 3.2][rand], x, y) if rand < 4 else G.uit(["#7FA08F", "#688B7B", "#547468"], 0.9 + (Ruis.vlek(x * 0.3, y * 0.3, 3.0, 4) - 0.5) * 0.9 + (0.8 if y < 207 else 0.0), x, y)
		if y >= 196 and y < 201 and absf(x - 32.5) < 31.0 - (200 - y) * 2.0: k = G.uit(G.DAK, 0.6 + (200 - y) * 0.2 + (1.6 if y == 200 else 0.0), x, y)      # een dakje
		if k != null: img.set_pixel(x, y + 120, k)
	for i in n:
		var c: Array = [[20, 224, -0.05], [43, 222, 0.07], [29, 231, 0.10], [41, 233, -0.08]][i]
		for y in range(205, 249): for x in range(8, 58):
			var q := (Vector2(x + 0.5, y + 0.5) - Vector2(c[0], c[1])).rotated(-float(c[2]))
			if absf(q.x) > 8.4 or absf(q.y) > 11.4: continue
			var k := Color("#FFFBF0") if q.x > -7.0 else Color("#E4DACB")
			if absf(q.x) > 7.5 or absf(q.y) > 10.5: k = Color("#B9A894")
			elif q.y > -8.4 and q.y < -6.4 and absf(q.x) < 5.0: k = Color("#5B5668")
			elif q.y > -4.6 and q.y < 6.4 and fposmod(q.y + 4.6, 2.2) < 0.9 and absf(q.x) < 5.6 - (1.0 if int(q.y) % 3 == 0 else 0.0): k = Color("#A69FAD")
			elif Vector2(q.x - 3.4, q.y - 8.0).length() < 1.7: k = Color("#5C8CC2")      # het stempel
			if Vector2(q.x, q.y + 10.0).length() < 1.5: k = Color("#D65C58")
			img.set_pixel(x, y + 120, k)
	return _klaar(img, Vector2i(33, 266), true)

# ------------------------------------------------------------------ vlag, lantaarns, koord

static func vlag(p := {}) -> Art.Plaat:
	var n: int = p.get("beeld", 0)
	var img := _leeg()
	for i in 40:                                                                # de stok, schuin omhoog vanaf het balkon
		var q := Vector2i(73 - i, 100 - i)
		for d in 2: img.set_pixel(q.x, q.y + 120 + d, Color("#F4E0B8") if d == 0 else Color("#B98F62"))
	for q: Array in [[32, 59], [33, 58], [32, 58], [33, 59], [31, 58], [32, 57]]: img.set_pixel(q[0], q[1] + 120, Color("#EDB952"))
	for uu in 68: for ww in 48:                                                     # het doek hangt langs de stok omlaag, en golft
		var u := uu * 0.5
		var w := ww * 0.5
		var x := 35.0 + u
		var y0 := 61.0 + u * 1.0
		var golf := sin(w * 0.28 - n * PI / 2.0 + u * 0.10) * (w * 0.09)
		var y := roundi(y0 + 2.0 + w * 1.06 + golf * 0.4)
		var xx := roundi(x - w * 0.22 + golf)
		if y > 104 + w: continue
		var licht := cos(w * 0.28 - n * PI / 2.0 + u * 0.10)
		var baan := int(w / 8.0)
		var rij: Array = [["#6F9FD6", "#4F7FBA", "#3D6598"], ["#FFFBF0", "#EFE6DA", "#CFC6CC"], ["#F6CE62", "#E3AE4C", "#B9843F"]][baan]
		img.set_pixel(xx, y + 120, Color(rij[0 if licht > 0.5 else (1 if licht > -0.5 else 2)]))
		if xx + 1 < 270: img.set_pixel(xx + 1, y + 120, Color(rij[0 if licht > 0.5 else (1 if licht > -0.5 else 2)]))
	return _klaar(img, Vector2i(66, 112), true)

## De lantaarn naast de trap. (Aan de andere kant staat het bord.)
static func lantaarn(p := {}) -> Art.Plaat:
	var aan: bool = p.get("aan", false)
	var img := _leeg()
	for m: int in [236]:
		for y in range(178, 242): for x in range(m - 10, m + 11):
			var d := x - m
			var k: Variant = null
			if y > 200 and absi(d) < (2 if y < 234 else 4): k = G.uit(G.IJZER, 1.5 - d * 0.5 + (0.9 if y in [202, 212, 233, 234] else 0.0), x, y)
			if y in [203, 213] and absi(d) < 4: k = G.uit(G.GOUD, 1.8 - d * 0.3, x, y)
			var l := Vector2(d, y - 191).length()
			if l < 8.5: k = G.uit(G.WARM, 0.1 + l * 0.13, x, y) if aan else G.uit(["#FFFDF6", "#EFE9E2", "#D3CDD3", "#B0A9B8"], 0.4 + Vector2(d - 2, y - 188).length() * 0.24, x, y)
			if (y > 198 and y < 202 and absi(d) < 6) or (y in [181, 182] and absi(d) < 4) or (y in [179, 180] and absi(d) < 2): k = G.uit(G.IJZER, 1.2 - d * 0.3, x, y)
			if k != null: img.set_pixel(x, y + 120, k)
	return _klaar(img, Vector2i(236, 246), true)

## Koperen paaltjes met een rood koord, voor de rij. los: het koord ligt opzij (er mag iemand door).
static func koord(p := {}) -> Art.Plaat:
	var img := _leeg()
	var los: bool = p.get("los", false)
	var paal := [Vector2i(176, 284), Vector2i(210, 292), Vector2i(246, 300)]
	for i in 2:
		var a: Vector2 = Vector2(paal[i]) - Vector2(0, 25)
		var b: Vector2 = Vector2(paal[i + 1]) - Vector2(0, 25)
		for t in 60:
			var f := t / 59.0
			var q := a.lerp(b, f) + Vector2(0, 4.0 * 7.0 * f * (1.0 - f))
			if los and i == 0: q = Vector2(b.x - 3.0 - 2.0 * sin(f * PI), b.y + f * 20.0)
			for d in 3: img.set_pixel(roundi(q.x), roundi(q.y) + 120 + d, Color(["#E07C72", "#BE5055", "#873E4C"][d]))
	for c: Vector2i in paal:
		for y in range(-29, 3): for d in range(-6, 7):
			var k: Variant = null
			if y > -26 and absi(d) < 2: k = G.uit(G.GOUD, 1.6 - d * 0.8, c.x + d, c.y + y)
			if Vector2(d, y + 27.5).length() < 2.8: k = G.uit(G.GOUD, 1.0 - d * 0.3 + (y + 28) * 0.3, c.x + d, c.y + y)
			if y > -3 and absf(d) < 5.5 - absf(y + 0.5) * 0.7: k = G.uit(G.GOUD, 2.0 - d * 0.2 + (1.0 if y > 0 else 0.0), c.x + d, c.y + y)
			if k != null: img.set_pixel(c.x + d, c.y + y + 120, k)
	return _klaar(img, Vector2i(210, 292), true)

# ------------------------------------------------------------------ wat de stad op de stoep legt

const Haven := preload("res://onderdelen/bron/haven.gd")
## Zes broden op de treden.
static func broden(_p := {}) -> Art.Plaat:
	B.stoffen()
	var l := []
	for q: Array in [[-52, -16, 0, 0.3], [-37, -19, 2, 1.1], [-22, -13, 0, -0.4], [-58, -5, 1, 0.0], [-42, -4, 0, 0.9], [-26, -1, 2, 0.1]]:
		var v := _v(0.80)
		Haven._brood(v, Vector3(0, 1.6, 0), q[3], q[2])
		l.append([B.op_grond(v.klaar(), -1.0, 0.0, 8.0, 3.2), q[0], q[1]])
	return B.stapel(l)

## Bloemen, in emmers en in papier: de stad denkt dat er iemand gevallen is.
static func bloemen(_p := {}) -> Art.Plaat:
	B.stoffen()
	var l := []
	for i in 5:
		var q: Array = [[22, -19, 0], [42, -21, 1], [60, -14, 2], [30, -3, 3], [52, -1, 4]][i]
		var v := _v(0.74)
		if i % 2 == 0:
			v.draai(Vector3.ZERO, [[0, 0.1], [3.2, 0.0], [4.2, 5.6], [4.5, 6.0], [3.9, 6.1], [0, 5.0]], "blik" if i != 2 else "stof_r", "emmer", {"rond": 0.2})
			_bos(v, Vector3(0, 6.0, 0), i)
		else:
			v.T = Transform3D(Basis(B.VOOR, 0.9 if i == 1 else -0.9), Vector3(0, 2.2, 0))
			v.draai(Vector3(0, -5.0, 0), [[0, 0.0], [0.9, 0.0], [4.0, 7.0], [3.2, 7.2], [0, 6.0]], "vel" if i == 1 else "roze", "papier", {"rond": 0.15})
			_bos(v, Vector3(0, 1.8, 0), i)
		l.append([B.op_grond(v.klaar(), -2.0, 0.5, 9.0, 3.6), q[0], q[1]])
	return B.stapel(l)

static func _bos(v: Object, m: Vector3, zaad: int) -> void:
	for j in 5: v.bol(m + Vector3(cos(j * 1.3) * 3.0, 1.2, sin(j * 1.3) * 3.0), Vector3(2.0, 1.8, 2.0), "groen", "blad", {"vloei": 0.5, "toon": j % 2})
	for j in 8:
		var a := j * 2.4 + zaad
		var r := 0.8 + j * 0.45
		var k: String = ["roze", "geel", "stof_r", "wit", "paars", "oranje"][posmod(j + zaad * 2, 6)]
		v.bol(m + Vector3(cos(a) * r, 4.4 - r * 0.45, sin(a) * r), Vector3(1.5, 1.2, 1.5), k, "b%d" % j)
		v.bol(m + Vector3(cos(a) * r + 0.5, 5.3 - r * 0.45, sin(a) * r + 0.5), Vector3(0.55, 0.5, 0.55), "geel" if k != "geel" else "oranje", "h%d" % j)

# ------------------------------------------------------------------ klein leven

## De brievenbus in de muur: 0 dicht, 1 de klep open, 2 er komt een verklaring uit.
static func brievenbus(p := {}) -> Art.Plaat:
	var n: int = p.get("beeld", 0)
	var img := _leeg()
	for y in range(182, 206): for x in range(210, 226):
		var rand := mini(mini(x - 210, 225 - x), mini(y - 182, 205 - y))
		var k := G.uit(["#D77A70", "#B9555C", "#96424F", "#713347"], [2.4, 0.5, 1.2][mini(rand, 2)] + (0.5 if x < 214 else 0.0), x, y)
		if y >= 187 and y < 191 and x > 212 and x < 223: k = G.uit(G.GOUD, 1.2 + (y - 187) * 0.5, x, y) if n == 0 else Color("#2F2434")
		if n > 0 and y >= 184 and y < 187 and x > 212 and x < 223: k = G.uit(G.GOUD, 0.4, x, y)
		if y >= 194 and y < 202 and absi(x - 217) < 4: k = G.uit(G.GOUD, 2.4, x, y) if y in [194, 201] or absi(x - 217) == 3 else k
		img.set_pixel(x, y + 120, k)
	if n == 2: for y in range(188, 200): for x in range(213, 224): img.set_pixel(x + (y - 188) / 5, y + 120, Color("#FFFBF0") if (y - 188) % 3 != 2 or x in [213, 223] else Color("#B5AEBA"))
	return _klaar(img, Vector2i(217, 206), true)

## Een duif op de kroonlijst: 0 zit, 1 kijkt om, 2 en 3 vliegt op.
static func duif(p := {}) -> Art.Plaat:
	var rijen: Array = [
		["......ggg...", ".....gGGXs..", ".....gGGg...", "...ggpPp....", "..gGGGGg....", ".gGGGGGGg...", "dDGGGGGg....", ".dDDgggg....", "....f.f....."],
		[".....ggg....", "....sXGGg...", ".....gGGg...", "...ggpPp....", "..gGGGGg....", ".gGGGGGGg...", "dDGGGGGg....", ".dDDgggg....", "....f.f....."],
		["dd.....dd...", "dDd...dDdgg.", ".dDd.dDdGXs.", "..dDgDdGGg..", "..gGGGGPp...", "ddGGGGGg....", ".ddgggg.....", "............", "............"],
		["............", ".......ggg..", "......gGGXs.", "...gggGGg...", "..gGGGPp....", "ddGGGGGg....", ".dDdgDdd....", "dDd...dDd...", "dd.....dd..."]][p.get("beeld", 0)]
	var img := Image.create_empty(16, 13, false, Image.FORMAT_RGBA8)
	var K := {"g": "#8E97B5", "G": "#B3BBD1", "X": "#3A3346", "s": "#E8B15C", "p": "#8FB49C", "P": "#B59AC4", "d": "#656C8C", "D": "#7E87A8", "f": "#D98E74"}
	for y in 9: for x in 12: if rijen[y][x] != ".": img.set_pixel(x + 2, y + 2, Color(K[rijen[y][x]]))
	var uit := img.duplicate() as Image
	for y in 13: for x in 16:
		if img.get_pixel(x, y).a > 0.0: continue
		for w: Vector2i in [Vector2i(x, y + 1), Vector2i(x, y - 1), Vector2i(x + 1, y), Vector2i(x - 1, y)]:
			if w.x >= 0 and w.y >= 0 and w.x < 16 and w.y < 13 and img.get_pixelv(w).a > 0.0: uit.set_pixel(x, y, Color("#4E5272"))
	return Art.Plaat.new(uit, -8, -11)
