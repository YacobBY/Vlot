# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://onderdelen/hup/spul2.gd"
## Verhaal 3 van Hup, Lekukeku: de vier brokken van het lied van Haan, de kom waar ze in gaan, de paal die krom staat onder een koe, en de o die aan het eind voorbij rolt.

const RECHT := Basis(Vector3(0.7071, 0, -0.7071), Vector3.UP, Vector3(0.7071, 0, 0.7071))

## Een brok is een heel stuk van een woord. Ze passen in elkaar: rechts een bult, links een holte. Elk brok lijkt op wie het vond, en heeft een mond.
## wie: koe (ku, laag), eend (ke), schaap (le), geit (ku met een hap eruit). haan: 0 zoals hij gevonden is, 1 half geoefend, 2 rood als de kam van Haan. zingt: mond open. (0, 0) = het midden onder.
static func brok(wie: String, haan: int, zingt: bool) -> Art.Plaat:
	var v := _vat()
	v.T = Transform3D(RECHT, Vector3(0, 5.0, 0))
	var k: String = {"koe": "room_w", "eend": "b_eend", "schaap": "b_schaap", "geit": "b_geit"}[wie]
	if haan == 2: k = "b_haan"
	elif haan == 1: k = "roze"
	var kl := func(q: Vector3, _n: Vector3) -> Variant:
		if haan > 0: return 0
		if wie == "koe": return ["bruin", 3] if Vector2((q.x + 3.4) / 2.7, (q.y - 2.2) / 2.2).length() < 1.0 or Vector2((q.x - 4.4) / 2.4, (q.y + 2.6) / 2.0).length() < 1.0 else 0
		if wie == "geit": return ["steen", 4] if Vector2((q.x - 3.0) / 3.2, (q.y - 3.2) / 1.9).length() < 1.0 else 0
		return 0
	if wie == "schaap" and haan == 0:
		for i in 12:
			var a := TAU * i / 12.0
			v.bol(Vector3(cos(a) * 5.0, sin(a) * 3.5, 0.3), Vector3(2.2, 2.1, 2.7), k, "brok", {"toon": i % 2})
		for i in 5: v.bol(Vector3(-4.0 + i * 2.0, 1.4 if i % 2 else -0.9, 1.6), Vector3(1.9, 1.8, 2.0), k, "brok", {"toon": 0})
		v.bol(Vector3.ZERO, Vector3(5.6, 4.0, 3.0), k, "brok")
		v.bol(Vector3(6.7, 0, 0), Vector3(2.0, 1.8, 2.0), k, "brok", {"vloei": 0.4})
	else:
		v.doos(Vector3.ZERO, Vector3(6.3, 4.7, 3.4), k, "brok", {"rond": 2.1, "kl": kl})
		v.bol(Vector3(6.9, 0, 0), Vector3(2.1, 1.9, 2.1), k, "brok", {"vloei": 0.6, "kl": kl})
	v.bol(Vector3(-6.9, 0, 0), Vector3(2.3, 2.1, 5.0), "", "brok", {"weg": true, "toon": 2})
	if wie == "eend" and haan == 0:                              # een kuifje
		v.draad([Vector3(0.6, 4.2, 0), Vector3(0.2, 6.2, 0), Vector3(1.4, 7.6, 0), Vector3(2.8, 7.0, 0)], 0.62, "b_eend", "kuif")
	if haan == 2: for q: Array in [[-2.6, 5.1, 1.4], [0.2, 5.8, 1.7], [3.0, 5.1, 1.4]]: v.bol(Vector3(q[0], q[1], 0), Vector3(1.5, q[2], 1.5), "hoedrood", "kam", {"vloei": 0.6})
	if wie == "geit":                                            # de hap gaat er niet uit
		for q: Array in [[3.9, 5.0, 2.3], [6.3, 3.4, 2.2], [1.3, 5.9, 1.9]]: v.bol(Vector3(q[0], q[1], 0), Vector3(q[2], q[2], 6.0), "", "brok", {"weg": true, "toon": 1})
	var M := {"m": Color("#7A3340"), "l": Color("#B4525E"), "t": Color("#F2909F"), "w": Color("#FFFAF2"), "-": Color.WHITE}
	var mond: Array
	match wie:                                                   # uu: een tuitje. e: breed, met tanden
		"koe", "geit": mond = [".llll.", "llmmll", "llmmll", ".llll."] if not zingt else ["..llll..", ".llllll.", "llmmmmll", "llmmmmll", "llmmmmll", ".llllll.", "..llll.."]
		_: mond = ["ll.....ll", ".lllllll."] if not zingt else ["lwwwwwwwwwl", "lwwwwwwwwwl", "lmmmmmmmmml", ".lmmtttmml.", "..lttttll..", "...lllll..."]
	var K := {}
	for c: String in M: if c != "-": K[c] = M[c]
	v.stempel(Vector3(-0.2, -0.7, 3.5), mond, K, {"diep": 3.0})
	return op_grond(v.klaar(), -2, 1, 19, 4)

## De kom die met het kind meegaat, onder in beeld: leeg en diep. deel: "" helemaal, "voor" alleen de voorwand (leg de brokken ertussen). (0, 0) = het midden onder.
static func kom_groot(deel: String, maat := 2.15) -> Art.Plaat:
	var v := _vat(maat)
	var band := func(q: Vector3, nn: Vector3) -> Variant:
		var r := Vector2(q.x, q.z).length()
		if nn.y > -0.25 and r < 7.9 + q.y * 0.20 - 0.9 and q.y > 0.9 and q.y < 7.6: return 2 if q.y < 4.0 else 1
		if q.y > 7.5: return ["geel", 3]
		if absf(q.y - 4.9 - sin(atan2(q.z, q.x) * 9.0) * 0.5) < 0.42: return ["geel", 3]
		return 0
	v.draai(Vector3.ZERO, lijn_([[0, 0], [4.4, 0], [4.6, 0.6], [7.4, 2.4], [9.0, 5.2], [9.5, 8.0]]) + [[8.7, 8.1], [8.0, 5.6], [6.4, 3.0], [4.0, 1.7], [0, 1.5]], "blauw_d", "kom", {"rond": 0.14, "kl": band})
	var p := v.klaar()
	if maat < 2.0: return p
	if deel == "": return op_grond(p, -6, 3, 42, 13)
	var img := (p.img as Image).duplicate() as Image
	var c := Vector2(-p.dx, -2.0 * 8.05 * 2.15 - p.dy)
	for y in img.get_height(): for x in img.get_width():
		var d := Vector2((x + 0.5 - c.x) / (8.9 * 2.83 * 2.15), (y + 0.5 - c.y) / (8.9 * 1.414 * 2.15))
		if y + 0.5 < c.y or d.length() < 1.0: img.set_pixel(x, y, Color(0, 0, 0, 0))
	return Art.Plaat.new(img, p.dx, p.dy)

## `m · o · k`: een mok. Daar past er een in.
static func mok(maat := 1.7) -> Art.Plaat:
	var v := _vat(maat)
	v.draai(Vector3.ZERO, [[0, 0], [4.2, 0], [4.5, 0.5], [4.5, 8.0], [4.0, 8.2], [3.8, 1.2], [0, 1.2]], "rood", "mok", {"rond": 0.16, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if Vector2(q.x, q.z).length() < 4.1 and n.y > -0.3 and q.y < 7.9: return 2
		return ["room_w", 3] if absf(q.y - 5.6) < 0.5 or absf(q.y - 2.4) < 0.5 else 0})
	var o: Array = []
	for i in 7: o.append(RECHTS * (4.3 + sin(PI * i / 6.0) * 3.0) + Vector3(0, 6.6 - i * 0.75, 0))
	v.draad(o, 0.72, "rood", "oor")
	if maat < 1.7: return v.klaar()
	return op_grond(v.klaar(), -5, 2, 22, 8)

# ------------------------------------------------------------------ de paal

const TOP := [[0, -60], [3, -58], [7, -54], [12, -49]]      ## waar de top van de paal dan is, vanaf zijn voet: daar staat Koe (koe@paal)

## De paal van het erf, maar hij buigt: n 0 recht, 1 een beetje, 2 meer, 3 zo krom als hij kan. In plaats van `paal` op het erf, op dezelfde plek.
static func paal_krom(n: int) -> Art.Plaat:
	var p := uit_kast("plekken/erf/dingen", "paal#0")
	var b := p.img.get_width()
	var h := p.img.get_height()
	var top: int = [0, 3, 7, 12][n]
	var zak: int = [0, 2, 6, 11][n]
	var img := _leeg(b + 16, h)
	for y in h - zak:
		var bron := int(float(y) * h / (h - zak)) if y > 14 else y           # de kop blijft heel, de steel wordt korter
		var t := 1.0 - float(y) / (h - zak)
		var dx := roundi(top * pow(t, 1.9))
		for x in b:
			var k := p.img.get_pixel(x, mini(bron, h - 1))
			if k.a > 0.0: img.set_pixel(x + dx, y + zak, k)
	return Art.Plaat.new(img, p.dx, p.dy)

# ------------------------------------------------------------------ kleine dingen op het erf

static func knijper(n: int) -> Art.Plaat:
	var v := _vat(1.15)
	var open := 0.07 if n == 0 else 0.30
	v.T = T7.plat(Vector3(0, 0.9, 0), -38.0, 0.25)
	for k: float in [-1.0, 1.0]:
		var b := Basis(Vector3.BACK, open * k)
		v.doos(b * Vector3(0, 0.75 * k, 0), Vector3(5.6, 0.72, 0.9), "hout", "been%d" % k, {"rond": 0.35, "as": b})
	v.stempel(Vector3(0.6, 0, 1.0), [".sss.", "sSlSs", "sSlSs", "sSlSs", ".sss."], {"s": ["ijzer", 4], "S": ["staal", 2], "l": ["ijzer", 2]}, {"diep": 3.0})
	return op_grond(v.klaar(), -1, 2, 13, 3)

## De sok uit de wol van Schaap, op de grond. Geit ruilt er haar brok voor: dezelfde sok als altijd, oker met blauw.
static func sok(n: int) -> Art.Plaat:
	var v := _vat()
	v.T = T7.plat(Vector3(0, 1.0, 0), -45.0, 0.2) * Transform3D(Basis(Vector3.BACK, 0.16 * n), Vector3.ZERO)
	var kl := func(q: Vector3, _n: Vector3) -> Variant: return ["sok_b", 3] if posmod(floori(q.x * 0.5 + 0.4), 2) == 0 else 0
	v.staf(Vector3(-7.0, 1.0, 0), Vector3(1.4, 0.6, 0), 2.1, 2.1, "sok_o", "sok", {"kl": kl})
	v.staf(Vector3(1.4, 0.6, 0), Vector3(3.6, -3.4, 0), 2.1, 1.9, "sok_o", "sok", {"vloei": 1.4})
	v.bol(Vector3(4.2, -4.6, 0), Vector3(2.0, 2.0, 1.9), "sok_b", "teen", {"vloei": 0.8})
	v.bol(Vector3(2.6, 1.0, 0), Vector3(1.6, 1.6, 1.7), "sok_b", "hiel")
	return op_grond(v.klaar(), -1, 3, 18, 6)

## De veer die Haan verliest: hij dwarrelt, en landt op de muts van Krul.
static func veer(n: int) -> Art.Plaat:
	var img := _leeg(18, 16)
	var K := {"g": Color("#F2BE4E"), "G": Color("#D0964A"), "r": Color("#E8644F"), "t": Color("#4FB09A"), "w": Color("#FFF6CC"), "s": Color("#8A5A3A")}
	_rij(img, 1, 1, [["..........rr..", ".......ggrrrr.", ".....ggwgrrr..", "...ggwwggg....", "..gwwggg......", ".sgggg........", "s............."], ["..rr..........", ".rrrrgg.......", "..rrrgwgg.....", "....gggwwgg...", "......gggwwg..", "........ggggs.", ".............s"]][n], K)
	return Art.Plaat.new(img, -8, -6)

## Een ster die in de drinkbak drijft. n: 0 aan, 1 twinkelt, 2 uit (een kringetje), 3 een wolkje: tsss. De drinkbak staat op (51, 326); het water loopt van (26, 302) tot (76, 314).
static func ster(n: int) -> Art.Plaat:
	var img := _leeg(20, 22)
	var K := {"w": Color("#FFF6D8"), "y": Color("#FFE49A"), "c": Color("#C2E9EE"), "d": Color("#E4E0F2")}
	match n:
		0: _rij(img, 6, 14, ["...w...", "..www..", "wwwwwww", "..www..", "...w..."], K)
		1: _rij(img, 5, 13, ["....y....", "....w....", "...www...", "yywwwwwyy", "...www...", "....w....", "....y...."], K)
		2: _rij(img, 4, 14, ["..cccccc..", "cc......cc", "..cccccc.."], K)
		3: _rij(img, 3, 1, ["....dd......", "...dwwd.....", "..dwwwwdd...", "..dwwwwwwd..", "...dddwwwd..", "......ddd...", "...dd.......", "..dwwd......", "...dd.......", "............", ".....d......", "............", "...cccccc...", ".cc......cc.", "...cccccc..."], K)
	return Art.Plaat.new(img, -10, -16)

## Het gat in het hek, in de vorm van een hap: een lap gras over het hek van het erf heen. n: 0 een hap, 1 Geit nam er nog een. (0, 0) = de linkerbovenhoek van het beeld; leg het boven `vast_0`.
static func hek_hap(n: int, nacht: bool) -> Art.Plaat:
	var bg := beeld("plekken/erf/%s.png" % ("avond" if nacht else "achter"))
	var hek := uit_kast("plekken/erf/dingen", "hek~0").img
	var van := Vector2i(190, 165)                              # waar die plaat in beeld staat
	var is_hek := func(x: int, y: int) -> bool:
		var q := Vector2i(x, y) - van
		return q.x >= 0 and q.y >= 0 and q.x < hek.get_width() and q.y < hek.get_height() and hek.get_pixelv(q).a > 0.5
	var happen: Array = [[221, 184, 7.5], [229, 188, 8.0], [236, 194, 7.0], [226, 197, 7.0], [233, 202, 6.5]]
	if n == 1: happen += [[242, 198, 7.5], [248, 204, 7.0], [241, 207, 7.0]]
	var in_hap := func(x: int, y: int) -> bool:
		for h: Array in happen: if Vector2(x + 0.5 - h[0], y + 0.5 - h[1]).length() < float(h[2]): return true
		return false
	var img := _leeg(80, 70)
	for y in 70: for x in 80:
		var q := van + Vector2i(x, y)
		if q.x > 269 or not is_hek.call(q.x, q.y) or not in_hap.call(q.x, q.y): continue
		var rand := false
		for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if is_hek.call(q.x + o.x, q.y + o.y) and not in_hap.call(q.x + o.x, q.y + o.y): rand = true
		if rand:
			img.set_pixel(x, y, Color("#F1D6AA") if not nacht else Color("#A392A6"))      # vers hout, waar de tanden stonden
			continue
		for o: Vector2i in [Vector2i(-16, 26), Vector2i(-30, 20), Vector2i(-8, 40)]:
			if is_hek.call(q.x + o.x, q.y + o.y): continue
			img.set_pixel(x, y, bg.get_pixelv(q + o))
			break
	return Art.Plaat.new(img, van.x, van.y)

# ------------------------------------------------------------------ de zon knippert

## Hoort precies op de plek van `zon` op het erf. wat: "" recht, "scheef", "om" (ondersteboven); tong: hij steekt zijn tong uit (die gaat dan omhoog).
static func zon(wat: String, tong := false) -> Art.Plaat:
	var nr: int = {"": 0, "scheef": 1, "om": 2}[wat]
	var p := uit_kast("plekken/erf/dingen", "zon#%d" % nr)
	var img := (p.img as Image).duplicate() as Image
	var ogen: Array = [[[67, 69, 71, 76], [84, 69, 88, 76]], [[71, 65, 76, 72], [85, 75, 90, 82]], [[67, 79, 71, 86], [84, 79, 88, 86]]][nr]
	var bruin := Color("#4F3D37")
	if not tong:
		for o: Array in ogen:
			for y in range(o[1] - 1, int(o[3]) + 2): for x in range(o[0] - 1, int(o[2]) + 2):
				var k := img.get_pixel(x, y)
				if k.get_luminance() < 0.62 or (k.r > 0.97 and k.g > 0.97 and k.b > 0.93): img.set_pixel(x, y, Color("#FFE38C"))
			var m := Vector2i((int(o[0]) + int(o[2])) / 2, (int(o[1]) + int(o[3])) / 2)
			var om := -1 if nr == 2 else 1
			for q: Array in [[-3, 0], [-2, 1], [-1, 2], [0, 2], [1, 2], [2, 1], [3, 0]]:
				var s: int = 0 if nr != 1 else int(float(q[0]) * 0.5)
				for d in 2: img.set_pixel(m.x + int(q[0]), m.y + (int(q[1]) + d) * om + s, bruin)
	else:                                                          # ondersteboven valt je tong omhoog
		for y in range(0, 13): for x in range(-5, 6):
			var r := Vector2(x / 4.6, (y - 7.0) / 6.4).length()
			if r > 1.16: continue
			var q := Vector2i(78 + x, 69 - y)
			img.set_pixelv(q, Color("#B4525E") if r > 0.94 else (Color("#D97A8A") if x == 0 and y < 9 else Color("#F2909F")))
	return Art.Plaat.new(img, p.dx, p.dy)

## Het randje licht achter de heuvel, als de zon er nog niet is. n: 0 alleen een streepje, 1 als Haan het probeert, 2 een vinger hoger. (0, 0) = de einder; hoort onder `einder`, zoals de zon zelf.
static func randje(n: int) -> Art.Plaat:
	var r: float = [26.0, 34.0, 46.0][n]
	var b := int(r * 2.9)
	var img := _leeg(b * 2, int(r) + 12)
	for y in img.get_height(): for x in img.get_width():
		var d := Vector2((x + 0.5 - b) / 1.45, img.get_height() - 8.0 - (y + 0.5)).length() / r
		if d >= 1.0: continue
		var t := (1.0 - d) * 4.0 + (0.25 if (x + y) % 2 == 0 else -0.25)
		var i := clampi(int(t), 0, 3)
		img.set_pixel(x, y, [Color(1.0, 0.86, 0.66, 0.22), Color(1.0, 0.87, 0.62, 0.42), Color(1.0, 0.90, 0.64, 0.66), Color(1.0, 0.95, 0.76, 0.92)][i])
	return Art.Plaat.new(img, -b, -img.get_height() + 8)

## De schaduw van een dier, plat op de grond, zoals de ochtendzon hem legt: lang, naar links. Uit de plaat van het dier zelf gerekend, dus hij doet wat het dier in die houding doet.
## (0, 0) = het voetpunt van het dier. Zo kan de schaduw van Haan nog eens kraaien, en komt die van Krul te laat.
static func schaduw(dier: String, houding: String, lang := 0.62) -> Art.Plaat:
	var p := uit_kast("beeld/dieren/" + dier, "%s/%s/0" % [dier, houding])
	var b := p.img.get_width()
	var h := p.img.get_height()
	var onder := p.dy + h
	var img := _leeg(b + int(h * lang * 1.3) + 4, int(h * 0.52) + 4)
	var x0 := int(h * lang * 1.3) + 2
	var y0 := int(h * 0.52) + 1
	for y in img.get_height(): for x in img.get_width():
		var op := float(y0 - y) / 0.5                                # zo hoog zat dit stukje van het dier
		var bx := roundi(x - x0 + op * lang * 1.25)                 # en zover valt zijn schaduw naar links
		var by := h - 1 - roundi(op)
		if bx < 0 or by < 0 or bx >= b or by >= h or p.img.get_pixel(bx, by).a < 0.5: continue
		img.set_pixel(x, y, Color(0.30, 0.25, 0.46, 0.34))
	return Art.Plaat.new(img, p.dx - x0, onder - y0)

# ------------------------------------------------------------------ het eind

## Iets ronds met een gat erin, dat voorbij komt rollen: de eerste letter van het hele spel, de o uit het dorp van Los. n 0 tot 3: hij rolt. (0, 0) = waar hij de grond raakt.
static func o_rolt(n: int) -> Art.Plaat:
	var v := _vat()
	var om := -TAU * n / 8.0
	v.T = Transform3D(Basis(RECHT.x, RECHT.y * 1.414, RECHT.z) * Basis(Vector3.BACK, om), Vector3(0, 8.6, 0))      # hoger dan breed, dan is hij op het scherm precies rond
	var o := v.ring(Vector3.ZERO, 4.3, 1.75, "blauw_d", "o", {"as": Basis(Vector3.RIGHT, PI / 2.0), "kl": func(q: Vector3, _n: Vector3) -> Variant:
		var a := atan2(q.z, q.x)
		return -1 if absf(wrapf(a - 0.6, -PI, PI)) < 0.34 or absf(wrapf(a - 3.4, -PI, PI)) < 0.22 else 0})
	o.straal *= 1.5                                                # door het uitrekken past hij anders niet in zijn vak
	return op_grond(v.klaar(), -3, 1, 13, 4)

## De muts van Mier waait weg: hij tuimelt, vier standen.
static func muts_waait(n: int) -> Art.Plaat:
	var i := uit_huis("muts#0").img.duplicate() as Image
	i.convert(Image.FORMAT_RGBA8)
	for y in i.get_height(): for x in i.get_width(): if i.get_pixel(x, y).a < 0.9: i.set_pixel(x, y, Color(0, 0, 0, 0))
	i = i.get_region(i.get_used_rect())
	for _k in n: i.rotate_90(CLOCKWISE)
	return Art.Plaat.new(i, -i.get_width() / 2, -i.get_height() / 2)

const KNIJPERBULT := ["aaa...........", "aWWaa...aaaaa.", ".aWWWaaaWWWWWa", "..aaWWssWWWWa.", "....abssbaaa..", "..aaWWssWWWWa.", ".aWWWaaaWWWWWb", "aWWbb...bbbbb.", "bbb..........."]

## Geit slikt in haar slaap, en je ziet iets naar beneden zakken. Het heeft de vorm van een knijper. Leg hem op `geit/slaaptA` (ze kijkt naar rechts): n 0 bij haar hals, 1 halverwege, 2 in haar buik. (0, 0) = haar voetpunt.
static func slik(n: int) -> Art.Plaat:
	var img := _leeg(14, 9)
	_rij(img, 0, 0, KNIJPERBULT, {"a": Color("#A7A0BC"), "b": Color("#8F88A8"), "W": Color("#FBF9F5"), "s": Color("#CBC5D8")})
	var q: Array = [[-5, -9], [-11, -8], [-17, -8]][n]
	return Art.Plaat.new(img, q[0], q[1])
