# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de stapbeek: vijf gekleurde stapstenen, het blad en de eend waar Krul soms op belandt, riet, golfjes, en heel ver het huis van Das.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Vorm := preload("res://kern/vorm.gd")
const Kwast := preload("res://plekken/stapbeek/kwast.gd")
const Tex := preload("res://plekken/stapbeek/texturen.gd")
const Beestjes := preload("res://kern/gasten_beestjes.gd")
const W := Tex.W
const OOG := Color("#4A3F47")

static func tabel() -> Dictionary:
	return {"steen_": steen_, "plons": plons, "blad_": blad_, "eendrug": eendrug, "riet_": riet_, "vis": vis, "libel": libel, "boompje": boompje, "dashuisje": dashuisje, "damp": damp, "pol": pol, "leeg": leeg,
		"vlinder": func(p := {}) -> Art.Plaat: return Beestjes.plaat("vlinder", ["vliegA", "vliegB", "vliegC", "vliegB"][int(p.get("beeld", 0)) % 4], int(p.get("kant", 0)))}

static func leeg(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

# ------------------------------------------------------------------ de kring in het water om iets dat drijft

## Een lichte kring met een donkere plek erin. rx, ry = hoe groot; `open` = waar de kring even weg is.
static func kring(rx: float, ry: float, y := 4.0, open := 0) -> Art.Plaat:
	var img := Image.create_empty(int(rx * 2) + 6, int(ry * 2) + 6, false, Image.FORMAT_RGBA8)
	var m := Vector2(img.get_width(), img.get_height()) / 2.0
	for py in img.get_height():
		for px in img.get_width():
			var q := Vector2(px + 0.5, py + 0.5) - m
			var d := (q / Vector2(rx, ry)).length()
			if d <= 1.0 and (q / Vector2(rx - 1.6, ry - 1.1)).length() > 1.0:
				if Ruis.punt(int((q.angle() + PI) * 3.4) + open, 3, 7) > 0.22: img.set_pixel(px, py, W[0])
			elif d < 0.90 and d > 0.4: img.set_pixel(px, py, Color(W[6], 0.50))
	return Art.Plaat.new(img, -img.get_width() / 2, int(y) - img.get_height() / 2)

# ------------------------------------------------------------------ de stapstenen

const KLEUR := [
	[Color("#FFDCD0"), Color("#FBB9A7"), Color("#F29A87"), Color("#DF7F70"), Color("#BE6460"), Color("#984F59")],
	[Color("#FFEBC6"), Color("#FFD497"), Color("#F9B974"), Color("#E69A5E"), Color("#C47A55"), Color("#9C5F53")],
	[Color("#FFFADC"), Color("#FFF0AE"), Color("#FDDF82"), Color("#EEC361"), Color("#CD9D52"), Color("#A37B4E")],
	[Color("#F1FAD2"), Color("#D6EFAA"), Color("#B6DC8F"), Color("#92C382"), Color("#6DA273"), Color("#528368")],
	[Color("#F5ECFD"), Color("#E1D2F6"), Color("#C9B4E9"), Color("#AB95D4"), Color("#8976B5"), Color("#6C5F95")]]

## Rond en plat, elk een eigen kleur. Voetpunt = midden op de bovenkant. 0 stil, 1 er stapt iemand op: hij zakt een beetje en de kring wordt wijder.
static func steen_(p := {}) -> Art.Plaat:
	var nr: int = p.get("nr", 0)
	var op := int(p.get("beeld", 0)) == 1
	var rij: Array = KLEUR[nr]
	const RX := 18.0
	const RY := 8.6
	const HOOG := 7
	var straal := func(h: float) -> float: return 1.0 + 0.035 * sin(h * 3.0 + nr * 1.7) + 0.025 * sin(h * 5.0 + nr * 2.3)
	var boven := func(q: Vector2, r := 1.0) -> bool:
		var n := Vector2(q.x / RX, q.y / RY)
		return n.length() <= straal.call(n.angle()) * r
	var t := Kwast.nieuw(-24, -14, 24, 22)
	# de zijkant: dezelfde vorm, zakkend
	t.schets(Rect2(-22, -10, 44, 30), func(q: Vector2) -> bool:
		for i in HOOG + 1:
			if boven.call(q - Vector2(0, i), 1.0 - 0.035 * absf(i - 2.0)): return true
		return false,
		func(q: Vector2) -> float: return 3.35 - q.x * 0.035 + (0.7 if q.y > RY * sqrt(maxf(0.0, 1.0 - pow(q.x / 19.0, 2.0))) + 3.6 else 0.0), rij)
	# de bovenkant: plat, met een ronde rand die rechtsboven het licht vangt
	t.schets(Rect2(-22, -10, 44, 22), func(q: Vector2) -> bool: return boven.call(q, 0.985),
		func(q: Vector2) -> float:
			var n := Vector2(q.x / RX, q.y / RY)
			var l := n.x * 0.62 - n.y * 0.78
			if not boven.call(q, 0.82): return 0.0 if l > 0.28 else (1.0 if l > -0.30 else (2.0 if l > -0.74 else 2.9))
			var s := Ruis.punt(floori(q.x / 2.0) + nr * 40, floori(q.y), 9)
			return 1.0 + (1.0 if s < 0.04 else (-1.0 if s > 0.97 else 0.0)), rij, {"lijn": 0.0})
	var zak := 2 if op else 0
	return Kwast.stapel([[kring(24.0 + zak * 1.5, 12.0 + zak * 0.8, 5.0, nr * 5), 0, 0], [_onder_water(t.plaat(), HOOG + 2 - zak), 0, zak]])

## Snijdt de onderkant af bij de waterlijn: een laagje water loopt over de voet.
static func _onder_water(pl: Art.Plaat, diep: int) -> Art.Plaat:
	var img := pl.img
	for x in img.get_width():
		var laag := -1
		for y in range(img.get_height() - 1, -1, -1):
			if img.get_pixel(x, y).a > 0.0:
				laag = y
				break
		if laag < 0 or laag + pl.dy < diep - 8: continue
		img.set_pixel(x, laag, W[1] if (x / 3) % 4 else W[5])
	return pl

## Een steen komt boven: 0 een bobbel in het water, 1 een plons, 2 druppels en een wijde kring. Zonder steen: die zet het spel er dan neer.
static func plons(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	if k == 0:
		var t := Kwast.nieuw(-24, -14, 24, 16)
		t.schets(Rect2(-18, -6, 36, 16), func(q: Vector2) -> bool: return (q / Vector2(16, 6.5)).length() < 1.0, func(q: Vector2) -> float: return 1.6 + q.y * 0.28 - q.x * 0.05, W)
		return Kwast.stapel([[kring(21, 10, 3, 3), 0, 0], [t.plaat(false), 0, 0]])
	var s := Kwast.nieuw(-40, -44, 40, 20)
	for i in 11:
		var h := PI * (0.08 + 0.84 * i / 10.0)
		var ver := (15.0 if k == 1 else 21.0) + 7.0 * Ruis.punt(i, k, 3)
		var q := Vector2(-cos(h) * ver * 1.1, -sin(h) * ver * 1.35 + 2.0)
		if k == 1: s.st([[q.x * 0.5, q.y * 0.4], [q.x * 0.86, q.y * 0.86]], 2.4, [W[1]], {"lijn": false})
		s.ov(q.x, q.y, 1.9 if k == 1 else 1.5, 2.3 if k == 1 else 1.7, [W[0] if i % 3 else W[2]], {"lijn": false})
	return Kwast.stapel([[kring(25.0 + k * 3, 12.0 + k * 1.5, 5, k * 4), 0, 0], [s.plaat(false), 0, 0]])

# ------------------------------------------------------------------ het blad

const BL := [Color("#F0F8BE"), Color("#D5EC9A"), Color("#B4DA83"), Color("#93C577"), Color("#72AB6F"), Color("#568D67"), Color("#437360")]

## Een groot blad als een bootje, met een steeltje en een lieveheersbeestje. 0 tot 2: het wiebelt. Voetpunt = waar je staat.
static func blad_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var hel: float = [0.0, 1.5, -1.5][k]
	var t := Kwast.nieuw(-42, -24, 42, 24)
	var op := func(l: Array, dy := 0.0) -> Array: return l.map(func(q): return [q[0], q[1] + dy + q[0] / 30.0 * hel])
	var vorm := Kwast.bocht([[-25, 3], [-20, -5], [-9, -10.5], [6, -11.5], [20, -8], [31, -2], [21, 6.5], [7, 11], [-8, 10.5], [-19, 7.5], [-25, 3]])
	t.koker(op.call(Kwast.bocht([[-24, 3], [-31, 1], [-35, -5], [-34, -10]])), 3.2, BL, {"bij": 1.0})
	t.vlak(op.call(vorm, 3.0), BL, 5)                                                          # de dikte, onderaan
	t.vlak(op.call(vorm), BL, func(q: Vector2) -> float:
		var y := q.y - q.x / 30.0 * hel
		var nerf := y - (2.4 - q.x * 0.13)                                                       # de middennerf loopt van de steel naar de punt
		if absf(nerf) < 0.9 and q.x < 27.0: return 0.0
		var s := fposmod(q.x + absf(nerf) * 0.9 * signf(1.0) + 3.0, 10.0)
		if s < 1.1 and absf(nerf) > 1.0 and q.x > -19.0 and q.x < 22.0: return 1.0
		var uit := Vector2(q.x / 30.0, y / 12.0).length()
		return 2.2 + (0.9 if nerf > 0.0 else 0.0) - (1.0 if uit > 0.86 and nerf < 0.0 else 0.0) + (0.8 if uit > 0.84 and nerf > 0.0 else 0.0))
	var b := Vector2(17, -4 + 17 / 30.0 * hel)
	t.zet(int(b.x), int(round(b.y)), [".rrk.", "rkrwk", "rrkrk"], {"r": Palet.ROOD[2], "k": OOG, "w": Palet.WITHOUT[0]})
	t.stippen([[-8, -5], [-7, -5], [-12, 5]], Color("#F8FFF2"))
	return Kwast.stapel([[kring(34, 15, 5, k * 3), 0, 0], [t.plaat(), 0, 1 if k == 1 else 0]])

# ------------------------------------------------------------------ de rug van Eend

const GEEL := [Color("#FFF8D8"), Color("#FFF0B4"), Color("#FFE998"), Color("#F8D97C"), Color("#F0C562"), Color("#D5A350"), Color("#AF8048")]
const SNAV := [Color("#FFCF94"), Color("#FBB067"), Color("#F49A48"), Color("#DB7E3E"), Color("#B0623C")]
const DOEK := [Color("#8CC2EE"), Color("#6FAEE6"), Color("#5E9FDD"), Color("#4B8ACB"), Color("#3F7CBB"), Color("#33659C")]

## Eend, van boven: een brede, zachte rug om op te staan. 0 ze kijkt om wie daar is, 1 ze kwaakt ervan. Voetpunt = midden op haar rug.
static func eendrug(p := {}) -> Art.Plaat:
	var kwaakt := int(p.get("beeld", 0)) == 1
	var t := Kwast.nieuw(-46, -40, 54, 28)
	# de staart: drie veertjes omhoog, en een krul
	t.koker(Kwast.bocht([[-28, -1], [-35, -6], [-35, -12], [-30, -13]]), 3.6, GEEL, {"punt": 2.0, "bij": 1.0})
	for q in [[-33, -4, 26], [-35, 1, 8], [-33, 6, -12]]: t.bol(q[0], q[1], 7.5, 3.1, GEEL, {"hoek": q[2], "bij": 0.8})
	# het lijf: een groot, rond kussen
	t.schets(Rect2(-32, -16, 62, 38), func(q: Vector2) -> bool:
		var smal := 1.0 - 0.42 * pow(clampf(-q.x / 30.0, 0.0, 1.0), 2.0)                      # naar haar staart toe wordt ze smaller
		var n := Vector2(q.x / (31.0 if q.x < 0.0 else 25.0), (q.y - 2.5) / ((14.6 if q.y < 2.5 else 15.6) * smal))
		return pow(absf(n.x), 2.2) + pow(absf(n.y), 2.2) <= 1.0,
		func(q: Vector2) -> float:
			var n := Vector2(q.x / 28.0, (q.y - 2.5) / 15.0)
			return 1.55 - n.x * 0.5 + n.y * 1.5 + (1.4 if n.length() > 0.86 and n.y > 0.1 else 0.0) + (-0.7 if n.length() > 0.84 and n.y < -0.2 else 0.0), GEEL)
	# de vleugels: twee grote druppels langs haar zij, met veren aan het eind
	for kant in [-1, 1]:
		var hoog := 1.0 if kant > 0 else 0.72
		var naar := func(l: Array) -> Array: return l.map(func(q): return [q[0], 2.5 + kant * q[1] * hoog])
		var vorm: Array = naar.call(Kwast.bocht([[13, 8], [7, 13], [-5, 15.2], [-17, 12.8], [-32, 6.0], [-21, 6.6], [-9, 6.4], [3, 5.2], [13, 8]]))
		t.vlak(vorm, GEEL, func(q: Vector2) -> float:
			var y: float = (q.y - 2.5) * kant / hoog
			var veer: float = fposmod(q.x * 0.9 + (y - 10.0) * 0.8, 6.4)
			if q.x < -5.0 and veer < 1.0 and y > 8.4: return 4.0
			return (1.9 if kant > 0 else 1.2) + (1.0 if y > 13.0 and kant > 0 else 0.0) + (0.6 if q.x < -12.0 else 0.0), {"lijn": 0.20})
	# waar je staat: het zachte midden van haar rug
	t.schijf(-3, 2.0, 14.5, 4.0, GEEL, 1, {"lijn": 0.0})
	t.schijf(-1, 1.4, 10.5, 2.4, GEEL, 0, {"lijn": 0.0})
	# de das om haar hals, met stippen
	t.koker(Kwast.bocht([[16, -9], [20, -3], [21, 4], [19, 10]]), 8.0, DOEK, {"bij": 0.4})
	t.vlak([[14, 7], [24, 9], [18, 17]], DOEK, 3)
	t.stippen([[18, -6], [21, -1], [19, 4], [22, 8], [18, 11]], Color("#F6FBFF"))
	# de kop: ze kijkt naar ons om
	t.koker(Kwast.bocht([[26, -18], [25, -24], [28, -28], [32, -26]]), 3.4, GEEL, {"punt": 2.4, "bij": 0.8})
	t.bol(27, -8, 12.5, 11.5, GEEL, {"bij": 0.1})
	for q in [[20, -9], [32, -9]]:
		if kwaakt: t.zet(q[0], q[1], [".kk.", "k..k"], {"k": OOG})
		else: t.zet(q[0], q[1] - 2, [".kk.", "kwkk", "kkkk", "kkkk", ".kk."], {"k": OOG, "w": Color.WHITE})
	t.zet(18, -3, ["pp"], {"p": Color("#F8B08A")})
	t.zet(36, -3, ["pp"], {"p": Color("#F8B08A")})
	if kwaakt:
		t.schijf(28, 2.5, 5.6, 4.0, [Color("#A34A48")], 0)
		t.bol(28, 5.0, 6.0, 2.6, SNAV, {"bij": 0.8})
		t.bol(28, -1.5, 7.4, 3.2, SNAV)
	else:
		t.bol(28, 1.0, 7.4, 4.2, SNAV)
		t.koker([[22, 2], [28, 3], [34, 1.6]], 1.0, SNAV, {"bij": 2.0, "lijn": 0.0})
	t.stippen([[26, -2], [30, -2]], SNAV[4])
	return Kwast.stapel([[kring(37, 18.5, 7, 2 if kwaakt else 0), 0, 0], [t.plaat(), 0, 1 if kwaakt else 0]])

# ------------------------------------------------------------------ riet

## Riet met dikke sigaren, dat wuift. Voetpunt in het water. p: zaad, kolven, breed, hoog (1.0).
static func riet_(p := {}) -> Art.Plaat:
	var t := Kwast.nieuw(-34, -70, 34, 8)
	var zaad: int = p.get("zaad", 1)
	var br: float = p.get("breed", 15.0)
	var m: float = p.get("hoog", 1.0)
	var waai: float = [0.0, 1.8, 3.0, 1.6][int(p.get("beeld", 0)) % 4]
	var n := int(br * 0.95)
	for i in n:
		var r := Ruis.heel(i, 1, zaad)
		var x := -br + 2.0 * br * fposmod(i * 0.618, 1.0)
		var u := x / br
		var lang := (19.0 + r % 17 - absf(u) * 6.0) * m
		var naar := u * 9.0 + (r / 13 % 7 - 3) * 1.5 + waai * 1.3
		var voet := 1.0 + (1.0 - u * u) * 4.0 * Ruis.punt(i, 5, zaad)
		t.koker(Kwast.bocht([[x * 0.8, voet], [x * 0.8 + naar * 0.18, voet - lang * 0.6], [x * 0.8 + naar, voet - lang]], 3.0), 4.2, Palet.LOOF, {"punt": 0.7, "bij": -0.5 + r / 7 % 3 * 0.75, "lijn": 0.20})
	for i in int(p.get("kolven", 3)):
		var x: float = [-8.0, 3.0, 11.0, -3.0][i] * br / 15.0
		var lang: float = [39.0, 48.0, 33.0, 28.0][i] * m
		var w := waai * 1.3
		t.koker(Kwast.bocht([[x, 3], [x + w * 0.2, 3 - lang * 0.5], [x + w, 3 - lang]], 4.0), 1.6, Palet.LOOF, {"bij": 1.6, "lijn": 0.0})
		t.koker([[x + w * 0.62, 3 - lang * 0.74], [x + w * 0.94, 3 - lang * 0.96]], 5.2, [Color("#D9AE82"), Color("#B98560"), Color("#97674E"), Color("#764F45"), Color("#5C4040")])
	return t.plaat()

# ------------------------------------------------------------------ dieren van het water

## Het visje dat uit de beek springt. Uit Leesspel (gereedschap/kunst/plekken/vijver/modellen.gd), GPL-3.0-or-later, zelfde eigenaar. 0 kringen, 1 tot en met 5 de boog, 6 plons.
static func vis(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var lijf := {"a": Palet.HERFST[2], "b": Palet.HERFST[1], "c": Palet.HERFST[3], "d": Palet.WITHOUT[0], "e": OOG, "n": Palet.HERFST[4]}
	match k:
		0: return Teken.vel(["...cccccc...", "cc........cc", "...cccccc..."], {"c": W[1]})
		1: return Teken.vel(["....nn....", "...nbbn...", "...nbebn..", "...nabbn..", "...naddn..", "....nadn..", "..w.nan.w.", ".w..w.w..w", "wccccccccw"], lijf.merged({"c": W[0], "w": Palet.WITHOUT[0]}, true), -5, -8)
		2: return Teken.vel(["......nnnn..", "....nnbbbbn.", "...nabbbebbn", "n..nabdddbn.", "nnnaaddnnn..", ".nccann.....", "..nnn.......", "............", "............", "............", "............", "............", "............", "....w..w...."], lijf, -5, -19)
		3: return Teken.vel(["nn....nnnnn...", "ncn.nnabbbbnn.", ".nccaabbbbebbn", ".nccaadddddbn.", "ncn.nnddddnn..", "nn....nnnn...."], lijf, -4, -26)
		4: return Teken.vel(["..nnn.......", ".nccann.....", "nnnaabbnnn..", "n..nabbbbbn.", "...nadbbbebn", "....nnddbbn.", "......nnnn.."], lijf, 0, -20)
		5: return Teken.vel(["....nn....", "..nncn....", "...ncan...", "....nabn..", "....nabbn.", "....ndbbn.", "..w..nden.", ".w..w.nn.w", "wccccccccw"], lijf.merged({"c": W[0], "w": Palet.WITHOUT[0]}, true), 5, -8)
	return Teken.vel(["..w....w..", "w...ww...w", "..wc..cw..", "cc......cc", "..cccccc.."], {"c": W[1], "w": Palet.WITHOUT[0]}, 5, -4)

## Een libel die boven het riet hangt: 0 en 1 zijn zijn vleugels.
static func libel(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0)) % 2
	var t := Kwast.nieuw(-16, -12, 16, 12)
	var gl := [Color("#F4FFFF"), Color("#D5F1F4"), Color("#AEDDE8")]
	for q in ([[-3, -5, -40], [4, -5, 40]] if k == 0 else [[-5, -2, -12], [5, -2, 12]]):
		t.schijf(q[0], q[1], 6.0, 2.1, gl, func(z: Vector2) -> float: return 0.0 if z.y < q[1] else 1.0, {"hoek": q[2], "lijn": 0.1})
	t.koker([[-11, 3], [1, 1]], 2.6, Palet.MINT, {"bij": 1.5, "punt": 3.0})
	t.bol(3, 1, 3.0, 2.6, Palet.MINT, {"bij": 1.0})
	t.bol(7, 0, 2.8, 2.6, Palet.MINT, {"bij": 1.8})
	t.stippen([[8, -1], [8, 0]], OOG)
	for x in [-9, -6, -3]: t.stippen([[x, 2]], Palet.MINT[5])
	return t.plaat()

# ------------------------------------------------------------------ ver weg: Das. Het huisje en de rook zijn die van het weggetje (plekken/beekweg/modellen.gd, zelfde project).

static func dashuisje(_p := {}) -> Array:
	var v: Array = []
	var m: Array = Palet.PLEISTER
	for x in range(-5, 5):
		for z in range(-4, 4):
			for y in 6:
				if x < 4 and z < 3: continue
				v.append({"x": x, "y": y, "z": z, "k": Palet.STEEN[2] if y == 0 else m[1]})
	for j in 5:
		for z in range(-4 + j, 4 - j): v.append({"x": 4, "y": 6 + j, "z": z, "k": m[1]})
	for j in 6:
		for x in range(-6, 6):
			for kant in 2:
				var z := -5 + j if kant == 0 else 4 - j
				v.append({"x": x, "y": 5 + j, "z": z, "k": Palet.DAKPAN[2 if j % 2 == 0 else 1]})
				v.append({"x": x, "y": 5 + j, "z": z + (-1 if kant else 1), "k": Palet.DAKPAN[2]})
	Vorm.bx(v, -3, 8, 0, 2, 7, 2, Palet.BAKSTEEN[2])
	Vorm.bx(v, -3, 14, 0, 2, 1, 2, Palet.WITHOUT[1])
	Vorm.bx(v, 5, 0, -2, 1, 4, 3, Palet.MINT[4])
	Vorm.bx(v, 5, 4, -1, 1, 1, 1, Palet.MINT[4])
	Vorm.bx(v, 5, 7, -1, 1, 2, 2, Palet.LICHT)
	for x in [-4, 0]: Vorm.bx(v, x, 2, 4, 2, 2, 1, Palet.LICHT)
	return v

static func damp(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(50, 56, false, Image.FORMAT_RGBA8)
	for i in range(4, -1, -1):
		var t := (i + k / 4.0) / 5.0
		var m := Vector2(40.0 - 22.0 * pow(t, 1.5) + 2.0 * sin(t * 8.0), 53.0 - 42.0 * t)
		var r := 1.8 + 5.4 * pow(t, 0.8)
		for y in 56:
			for x in 50:
				var q := Vector2(x + 0.5, y + 0.5) - m
				var bol := minf(q.length() - r, minf((q - Vector2(-r * 0.8, r * 0.3)).length() - r * 0.72, (q - Vector2(r * 0.75, r * 0.35)).length() - r * 0.6))
				if bol > 0.0: continue
				if t > 0.88 and (x + y) % 2 == 0: continue
				img.set_pixel(x, y, Color("#DDE6F2") if q.y > r * 0.35 else (Color("#EEF2F8") if q.x < -r * 0.9 else Palet.WITHOUT[0]))
	return Art.Plaat.new(img, -40, -53)

## Een ronde boom met een gladde stam. p: maat, zaad, rij (de tinten van het blad).
static func boompje(p := {}) -> Array:
	var m: float = p.get("maat", 1.0)
	var zaad: int = p.get("zaad", 1)
	var rij: Array = p.get("rij", Palet.LOOF)
	var v: Array = []
	for y in int(24 * m):
		var r := (2.9 + 2.6 * pow(maxf(0.0, 1.0 - y / (7.0 * m)), 2.0)) * m
		for x in range(-ceili(r), ceili(r) + 1):
			for z in range(-ceili(r), ceili(r) + 1):
				if Vector2(x, z).length() > r + 0.2 + 0.35 * sin(atan2(z, x) * 5.0 + zaad): continue
				var g := Ruis.vlek(atan2(z, x) * 5.0 + 20.0, y * 0.16, 1.6, zaad)
				v.append({"x": x, "y": y, "z": z, "k": Palet.HOUT[4] if g > 0.62 else Palet.HOUT[5 if g > 0.30 else 6]})
	for q in [[0, 33, 0, 13.5, 11], [9, 28, -9, 9.5, 8], [-9, 29, 9, 10, 8], [7, 25, 6, 9, 7], [1, 42, -1, 9.5, 8]]:
		Vorm.loof(v, q[0] * m, q[1] * m, q[2] * m, q[3] * m, q[4] * m, q[3] * m, rij, {"zaad": zaad * 9 + int(q[1]), "ruw": 0.42})
	return v

# ------------------------------------------------------------------ helemaal vooraan

## Hoog gras met bloemen. Uit Leesspel (plekken/beek/modellen.gd), GPL-3.0-or-later, zelfde eigenaar; de bloemen zijn hier groter.
static func pol(p := {}) -> Art.Plaat:
	var br: float = p.get("breed", 30.0)
	var h: float = p.get("hoog", 24.0)
	var z: int = p.get("zaad", 1)
	var t := Kwast.nieuw(-54, -56, 54, 8)
	for i in int(br * 1.3):
		var r := Ruis.heel(i, 1, z)
		var x := -br + 2.0 * br * fposmod(i * 0.618, 1.0)
		var lang := h * (0.55 + 0.45 * Ruis.punt(i, 2, z)) * (1.0 - 0.45 * absf(x) / br)
		var naar := (r % 13 - 6) * 0.9
		t.koker(Kwast.bocht([[x, 6], [x + naar * 0.25, 6 - lang * 0.55], [x + naar, 6 - lang]], 4.0), 2.6, Palet.GRAS, {"punt": 0.9, "bij": 1.0 + r / 13 % 3 * 0.8, "lijn": 0.10})
	for i in int(p.get("bloemen", 4)):
		var x := -br * 0.72 + 1.5 * br * (i + 0.5) / int(p.get("bloemen", 4)) + (Ruis.punt(i, 8, z) - 0.5) * 5.0
		var y := 4.0 - h * (0.74 + 0.34 * Ruis.punt(i, 9, z)) * (1.0 - 0.3 * absf(x) / br)
		t.koker([[x - 1, 4], [x, y]], 1.5, Palet.GRAS, {"bij": 3.0, "lijn": 0.0})
		var rij: Array = p.get("bloem", Palet.ROZE)
		for q in 5:
			var a := TAU * (q / 5.0) - PI / 2.0
			t.schijf(x + cos(a) * 3.0, y + sin(a) * 2.7, 2.3, 2.1, rij, 1 if q in [0, 1, 4] else 2, {"lijn": 0.16})
		t.schijf(x, y, 1.9, 1.7, [Palet.GEEL[2] if rij != Palet.GEEL else Palet.GEEL[4]], 0, {"lijn": 0.14})
	return t.plaat(false)
