# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kleine dingen die in de moestuin liggen en die aan het spoor van Krul blijven plakken. Elk ongeveer zo groot als Krul zijn huisje, met een eigen vorm en een eigen kleur,
## zodat een kind van vijf in een oogopslag ziet wat het is. Voetpunt = midden onder. Onder elk ding zit zijn eigen zachte schaduw.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Kwast := preload("res://plekken/stapbeek/kwast.gd")
const OOG := Color("#4A3F47")
const WIT := Palet.WITHOUT

const ROOD := [Color("#FFD2C4"), Color("#F9A896"), Color("#EC7F70"), Color("#D15F5B"), Color("#A84C54"), Color("#7F4050")]
const ORANJE := [Color("#FFE8C2"), Color("#FFCF92"), Color("#F8B069"), Color("#E58F54"), Color("#BF6F4D"), Color("#945650")]
const GEEL := [Color("#FFFBDD"), Color("#FFF0AC"), Color("#FDDD78"), Color("#EFBE56"), Color("#CD964A"), Color("#A07446")]
const GROEN := [Color("#F2F9C8"), Color("#D7EEA0"), Color("#B5DB84"), Color("#90C177"), Color("#6CA26D"), Color("#4E8163")]
const BLAUW := [Color("#E4F2FC"), Color("#BBDCF4"), Color("#92C2E8"), Color("#6CA2D5"), Color("#5380B5"), Color("#45658F")]
const PAARS := [Color("#F4EAFC"), Color("#DDCDF2"), Color("#C0AAE2"), Color("#9F88CB"), Color("#7F6CAB"), Color("#64578A")]
const RIET := [Color("#FBE6BC"), Color("#EDC993"), Color("#D9AC74"), Color("#BE8D5B"), Color("#97704D"), Color("#735444")]
const KOOL := [Color("#F4FBEA"), Color("#D6EFCF"), Color("#AFDCB2"), Color("#86C39B"), Color("#629F86"), Color("#4A7F75")]
const IJZER := [Color("#FBFBFF"), Color("#E3E5EF"), Color("#C2C6D8"), Color("#9DA2BA"), Color("#787D99"), Color("#5A5E78")]

static func tabel() -> Dictionary:
	return {"kool": kool, "gieter": gieter, "muts": muts, "mat": mat, "muis": muis, "maan": maan, "mand": mand, "sok": sok, "sla": sla, "soep": soep, "raam": raam,
		"roos": roos, "ring": ring, "zak": zak, "zeef": zeef, "zon": zon, "vis": vis, "veer": veer, "vlag": vlag}

## Een zachte schaduw onder iets dat op de grond ligt.
static func schaduw(rx: float, ry: float, dx := -2.0) -> Art.Plaat:
	var img := Image.create_empty(int(rx * 2) + 4, int(ry * 2) + 4, false, Image.FORMAT_RGBA8)
	var m := Vector2(img.get_width(), img.get_height()) / 2.0
	for y in img.get_height():
		for x in img.get_width():
			if ((Vector2(x + 0.5, y + 0.5) - m) / Vector2(rx, ry)).length() < 1.0: img.set_pixel(x, y, Color(0.36, 0.29, 0.44, 0.26))
	return Art.Plaat.new(img, int(dx) - img.get_width() / 2, -img.get_height() / 2)

static func _op(t: RefCounted, rx: float, ry := 3.6, dx := -2.0) -> Art.Plaat: return Kwast.stapel([[schaduw(rx, ry, dx), 0, 0], [t.plaat(), 0, 0]])

## Een kool: blauwgroen en rond, met witte nerven die van onderaan uitwaaieren. 1 en 2: er komt een rups uit kijken. 3 en 4: en later is het een vlinder.
static func kool(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	if k > 2: return Kwast.stapel([[kool({}), 0, 0], [load("res://kern/gasten_beestjes.gd").plaat("vlinder@geel", ["vliegA", "vliegC"][k - 3], 0), 3, -32 - (k - 3) * 2]])
	var t := Kwast.nieuw(-24, -38, 24, 6)
	if k > 0:
		var y := -26.0 if k == 1 else -30.0
		t.koker([[2, -18], [3, y + 2]], 5.0, GEEL, {"bij": 1.0})
		t.bol(3, y, 4.2, 4.0, GEEL, {"bij": 0.8})
		t.stippen([[1, y - 1], [1, y], [5, y - 1], [5, y]], OOG)
		t.stippen([[2, y + 2], [3, y + 2], [4, y + 2]], ROOD[4])
		t.koker([[1, y - 3], [-1, y - 7]], 1.2, [OOG], {"lijn": 0.0})
		t.koker([[5, y - 3], [7, y - 7]], 1.2, [OOG], {"lijn": 0.0})
	# twee grote bladeren achteraan, de bol, en dan twee bladeren die hem als handen vasthouden
	for kant in [-1, 1]:
		t.schets(Rect2(-22, -28, 44, 32), func(q: Vector2) -> bool:
			var n := (q - Vector2(kant * 9.0, -14.0)) / Vector2(9.5, 10.5)
			return n.length() < 1.0 + 0.07 * sin(n.angle() * 8.0 + kant),
			func(q: Vector2) -> float: return 1.0 if ((q - Vector2(kant * 9.0, -14.0)) / Vector2(9.5, 10.5)).length() > 0.84 else 3.3, KOOL, {"lijn": 0.30})
	t.bol(0, -14.5, 11.5, 11.0, KOOL, {"bij": 0.9, "sterk": 0.8})
	for q in [[-4, -23], [1, -25], [6, -22]]: t.koker(Kwast.bocht([[0, -8], [q[0] * 0.7, q[1] * 0.7], [q[0], q[1]]]), 1.1, [KOOL[0]], {"lijn": 0.0})
	for kant in [1, -1]:
		var vorm := Kwast.bocht([[2 * kant, 1], [9 * kant, 1], [15.5 * kant, -4], [17 * kant, -11], [14 * kant, -17], [10 * kant, -18], [7 * kant, -13], [3.4 * kant, -9], [-1.5 * kant, -5], [2 * kant, 1]])
		t.vlak(vorm, KOOL, func(q: Vector2) -> float: return 2.0 + (0.9 if q.y > -3.0 else 0.0) + (0.0 if kant > 0 else 0.5), {"lijn": 0.34})
		t.koker(vorm.slice(int(vorm.size() * 0.36), int(vorm.size() * 0.66)), 1.3, [KOOL[0]], {"lijn": 0.0})
		t.koker(Kwast.bocht([[2.5 * kant, -0.5], [8 * kant, -6], [13 * kant, -14]]), 1.6, [KOOL[0]], {"lijn": 0.0})
		t.koker([[6 * kant, -3.5], [13 * kant, -4.5]], 1.0, [KOOL[0]], {"lijn": 0.0})
		t.koker([[9 * kant, -7.5], [15 * kant, -9.5]], 1.0, [KOOL[0]], {"lijn": 0.0})
	return _op(t, 17)

## Een gieter met een lange tuit. 1 en 2: er vallen druppels uit.
static func gieter(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Kwast.nieuw(-28, -32, 24, 8)
	t.ring(6, -14, 13.5, 13.0, 3.6, BLAUW, {"toon": 3, "van": 230, "tot": 430})                   # het handvat
	t.koker([[-6, -5], [-18, -19]], 4.4, BLAUW, {"punt": 3.2, "bij": 0.6})
	t.vlak([[-24, -20], [-17, -26], [-14, -22], [-20, -16]], GEEL, 2)
	t.vlak(Kwast.bocht([[-9, -17], [-10, -2], [-8, 1], [8, 1], [11, -2], [9, -17]], 2.0) + [[9, -17]], BLAUW, func(q: Vector2) -> float: return 2.2 - q.x * 0.13 + (0.8 if q.y > -2.0 else 0.0))
	t.schijf(0, -17, 9.6, 3.0, BLAUW, 4)
	t.schijf(0.5, -17.4, 7.6, 1.8, BLAUW, 5, {"lijn": 0.0})
	t.koker([[-9, -10], [10, -10]], 2.2, GEEL, {"lijn": 0.15, "bij": 0.6})
	var pl := _op(t, 15)
	if k == 0: return pl
	var d := Kwast.nieuw(-34, -24, 0, 8)
	for q in ([[-23, -13], [-26, -7], [-21, -5]] if k == 1 else [[-24, -9], [-27, -2], [-21, 0], [-23, -14]]): d.bol(q[0], q[1], 1.9, 2.6, BLAUW)
	return Kwast.stapel([[pl, 0, 0], [d.plaat(), 0, 0]])

## Een gebreide muts met strepen en een bolletje.
static func muts(_p := {}) -> Art.Plaat:
	var t := Kwast.nieuw(-18, -32, 18, 6)
	t.vlak(Kwast.bocht([[-12, -4], [-12, -12], [-7, -20], [0, -22.5], [7, -20], [12, -12], [12, -4]]) + [[-12, -4]], PAARS, func(q: Vector2) -> float:
		var s := int(floorf((q.y + 24.0 + pow(q.x / 12.0, 2.0) * -2.0) / 4.4))
		return (1.1 if s % 2 else 2.6) - q.x * 0.05 + (0.7 if absf(fposmod(q.x + 50.0, 4.0) - 2.0) < 0.5 else 0.0))
	t.vlak([[-13.5, -6], [13.5, -6], [13.5, 1], [-13.5, 1]], GEEL, func(q: Vector2) -> float: return 2.0 - q.x * 0.04 + (1.0 if fposmod(q.x + 50.5, 3.0) < 1.0 else 0.0))
	t.bol(0, -25, 5.4, 5.0, GEEL, {"bij": 0.2})
	t.stippen([[-2, -26], [1, -24], [-1, -23], [2, -27]], GEEL[3])
	return _op(t, 14)

## Een matje van gekleurde banen, met franje.
static func mat(_p := {}) -> Art.Plaat:
	var t := Kwast.nieuw(-24, -16, 24, 10)
	for i in 8:
		var f := i / 7.0
		t.koker([[lerpf(-21, -13, f), lerpf(-1, -12, f)], [lerpf(-24, -16, f), lerpf(0, -11, f)]], 1.5, [WIT[1]], {"lijn": 0.1})
		t.koker([[lerpf(13, 21, f), lerpf(6, -5, f)], [lerpf(16, 24, f), lerpf(7, -4, f)]], 1.5, [WIT[1]], {"lijn": 0.1})
	t.vlak([[-21, 0.9], [14, 7.9], [14, 6], [-21, -1]], RIET, 3)
	t.vlak([[-21, -1], [-13, -13], [22, -6], [14, 6.5]], RIET, func(q: Vector2) -> float: return 2.0)
	t.verf(Rect2i(0, 0, 48, 26), func(x: int, y: int, c: Color):
		if not c in RIET or c == RIET[4]: return c
		var u := (x - 24) - (y - 16) * -0.66                                                            # banen dwars over de mat
		var b := int(floorf((u + 40.0) / 5.0))
		var rij: Array = [ROOD, GEEL, KOOL, GEEL][posmod(b, 4)]
		return rij[3 if (x + y * 2) % 5 == 0 else 2])
	return _op(t, 22, 6, -2)

## Een muis. 1: ze vindt het prachtig.
static func muis(p := {}) -> Art.Plaat:
	var blij := int(p.get("beeld", 0)) == 1
	var grijs := [Color("#FBF6F6"), Color("#E6DEE4"), Color("#CCC2CE"), Color("#AEA3B5"), Color("#8C8198"), Color("#6C6380")]
	var t := Kwast.nieuw(-24, -34, 22, 6)
	t.koker(Kwast.bocht([[-8, -3], [-16, -2], [-20, -7], [-17, -13], [-20, -17]] if not blij else [[-8, -3], [-15, -4], [-18, -11], [-14, -17], [-17, -23]]), 2.4, Palet.ROZE, {"punt": 1.4, "bij": 0.6})
	t.bol(-1, -8, 9.5, 8.4, grijs, {"bij": 0.4})
	t.bol(2, -5, 5.6, 5.0, grijs, {"bij": -1.6, "lijn": 0.0})
	for q in [[-7, -24, 6.0], [10, -25, 6.0]]:
		t.bol(q[0], q[1], q[2], q[2], grijs, {"bij": 0.6})
		t.schijf(q[0] + 0.4, q[1] + 0.6, 3.6, 3.7, Palet.ROZE, 1, {"lijn": 0.0})
	t.bol(2, -16, 9.4, 8.0, grijs)
	for x in [-2, 6]:
		if blij: t.zet(x - 1, -18, [".kk.", "k..k"], {"k": OOG})
		else: t.zet(x - 1, -19, ["wkk", "kkk", "kkk"], {"k": OOG, "w": Color.WHITE})
	t.zet(-4, -14, ["pp"], {"p": Palet.ROZE[1]})
	t.zet(9, -14, ["pp"], {"p": Palet.ROZE[1]})
	t.stippen([[3, -14], [4, -14], [3, -13], [4, -13]], Palet.ROZE[3])
	if blij:
		t.zet(2, -12, ["kkkk", ".rr."], {"k": OOG, "r": ROOD[2]})
		t.koker([[-7, -10], [-13, -17]], 3.4, grijs, {"bij": 0.4})
		t.koker([[8, -9], [14, -16]], 3.4, grijs, {"bij": 0.2})
	else:
		t.koker([[-3, -7], [1, -6]], 3.0, grijs, {"bij": 0.4})
		t.koker([[7, -7], [3, -6]], 3.0, grijs, {"bij": 0.2})
	t.bol(-5, 0, 4.0, 2.2, Palet.ROZE, {"bij": 0.4})
	t.bol(5, 0, 4.0, 2.2, Palet.ROZE, {"bij": 0.4})
	return _op(t, 12)

## Een maan van papier, geknipt en een keer gevouwen.
static func maan(_p := {}) -> Art.Plaat:
	var t := Kwast.nieuw(-20, -40, 22, 6)
	t.schets(Rect2(-18, -32, 36, 34), func(q: Vector2) -> bool: return (q - Vector2(-1, -14.5)).length() < 15.0 and (q - Vector2(6.4, -17.6)).length() > 12.0,
		func(q: Vector2) -> float:
			var uit := (q - Vector2(-1, -14.5)).length()
			var vouw := q.x + 9.0 + (q.y + 15.0) * 0.9                                                 # de vouw: de ene kant vangt meer licht
			if absf(vouw) < 0.8: return 2.9
			return (1.0 if vouw > 0.0 else 2.0) + (0.9 if uit > 13.4 and q.y > -14.0 else 0.0), GEEL)
	return _op(t, 12, 3.0)

## Een mandje van riet.
static func mand(_p := {}) -> Art.Plaat:
	var t := Kwast.nieuw(-20, -34, 20, 6)
	t.ring(0, -14, 13.0, 17.0, 3.0, RIET, {"toon": 3, "van": 180, "tot": 360})
	t.schijf(0, -14, 15.0, 4.6, RIET, 5)
	t.vlak(Kwast.bocht([[-15, -14], [-13, -4], [-10, 1], [0, 2.6], [10, 1], [13, -4], [15, -14]]) + [[8, -10.5], [0, -9.6], [-8, -10.5]], RIET, func(q: Vector2) -> float:
		var y := q.y + pow(q.x / 15.0, 2.0) * 3.0
		var rij := int(floorf((y + 20.0) / 3.0))
		var vak := int(floorf((q.x + 40.0 + (2.0 if rij % 2 else 0.0)) / 4.0))
		return (1.4 if (vak + rij) % 2 else 2.5) - q.x * 0.04 + (0.8 if y > -0.5 else 0.0))
	t.ring(0, -14, 15.6, 5.2, 2.0, RIET, {"toon": 1})
	return _op(t, 15)

## Een sok met strepen.
static func sok(_p := {}) -> Art.Plaat:
	var t := Kwast.nieuw(-20, -32, 20, 6)
	var vorm := Kwast.bocht([[-8, -27], [-7, -12], [-9, -4], [-7, 0], [0, 1.4], [11, 1], [15, -3], [13, -8], [6, -10], [4, -15], [5, -27]])
	t.vlak(vorm + [[-8, -27]], BLAUW, func(q: Vector2) -> float:
		var s := q.y if q.y < -11.0 else -11.0 - (q.x + 4.0) * 0.9
		return (0.0 if int(floorf((s + 60.0) / 4.0)) % 2 else 2.3) + (0.7 if q.x < -5.0 else 0.0))
	t.schets(Rect2(-12, -12, 14, 16), func(q: Vector2) -> bool: return (q - Vector2(-6, -3)).length() < 5.0, func(q: Vector2) -> float: return 2.0 + (1.0 if q.x < -6.0 else 0.0), GEEL, {"op": true})
	t.schets(Rect2(7, -12, 14, 16), func(q: Vector2) -> bool: return q.x > 9.0 - (q.y + 4.0) * 0.2 and q.y > -10.0, func(q: Vector2) -> float: return 1.9 + (1.0 if q.y > -1.0 else 0.0), GEEL, {"op": true})
	t.bk(-9, -30, 6, -25, GEEL, {"rond": 1.5})
	t.stippen([[-6, -28], [-3, -28], [0, -28], [3, -28], [-6, -27], [-3, -27], [0, -27], [3, -27]], GEEL[3])
	return _op(t, 13)

## Een krop sla: lichtgroen, met krullende randen.
static func sla(_p := {}) -> Art.Plaat:
	var t := Kwast.nieuw(-22, -28, 22, 8)
	var krul := func(cx: float, cy: float, rx: float, ry: float, toon: float, zaad: int) -> void:
		t.schets(Rect2(cx - rx - 3, cy - ry - 3, rx * 2 + 6, ry * 2 + 6), func(q: Vector2) -> bool:
			var n := (q - Vector2(cx, cy)) / Vector2(rx, ry)
			return n.length() < 1.0 + 0.10 * sin(n.angle() * 9.0 + zaad),
			func(q: Vector2) -> float:
				var n := (q - Vector2(cx, cy)) / Vector2(rx, ry)
				return toon + (-1.0 if n.length() > 0.80 and n.y < 0.5 else 0.0) + (0.9 if n.y > 0.55 else 0.0), GROEN, {"lijn": 0.26})
	krul.call(-9, -10, 9.0, 8.0, 2.8, 1)
	krul.call(9, -11, 9.0, 8.0, 2.4, 3)
	krul.call(0, -14, 10.5, 9.5, 2.0, 5)
	krul.call(-8, -4, 8.5, 6.0, 2.6, 2)
	krul.call(8, -4, 8.5, 6.0, 2.2, 7)
	krul.call(0, -6, 8.0, 7.5, 1.4, 4)
	for q in [[0, -2, 0, -12], [-9, -2, -11, -8], [9, -2, 11, -8]]: t.koker([[q[0], q[1]], [q[2], q[3]]], 1.3, [GROEN[0]], {"lijn": 0.0})
	return _op(t, 17)

## Een kommetje soep dat dampt: 0 tot en met 3.
static func soep(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Kwast.nieuw(-22, -24, 24, 6)
	t.koker([[7, -14], [18, -22]], 2.2, IJZER, {"bij": 1.0})                                            # de lepel
	t.vlak(Kwast.bocht([[-14, -13], [-12, -5], [-6, 0], [0, 1], [6, 0], [12, -5], [14, -13]]) + [[0, -8]], ROOD, func(q: Vector2) -> float:
		if absf(q.y + 5.5 + pow(q.x / 14.0, 2.0) * 2.6) < 1.3: return 0.0
		return 2.0 - q.x * 0.08 + (0.9 if q.y > -3.0 else 0.0))
	t.schijf(0, -13, 14.4, 4.8, ROOD, 1)
	t.schijf(0, -12.6, 11.8, 3.4, ORANJE, func(q: Vector2) -> float: return 3.0 if q.y < -14.0 else 2.0, {"lijn": 0.34})
	t.stippen([[-5, -13], [-4, -13], [3, -12], [4, -12]], GROEN[3])
	t.stippen([[-1, -14], [0, -14], [6, -14], [-7, -12]], ORANJE[0])
	var d := Kwast.nieuw(-16, -40, 16, -12)
	for i in 2:
		var x := -5.0 + i * 9.0
		var l: Array = []
		for j in 8:
			var f := j / 7.0
			l.append([x + sin(f * 5.0 + (k + i * 2) * PI / 2.0) * 2.0, -17.0 - f * (15.0 + i * 3.0)])
		d.koker(l, 2.8, [Color("#FFFDF6")], {"punt": 1.1, "lijn": 0.0})
	return Kwast.stapel([[_op(t, 13), 0, 0], [d.plaat(false), 0, 0]])

## Een oud raam dat tegen de muur staat: witte latten, vier ruitjes, een ervan met een barstje.
static func raam(_p := {}) -> Art.Plaat:
	var t := Kwast.nieuw(-26, -52, 26, 8)
	var sch := func(x: float, y: float) -> Array: return [x + (y + 48.0) * 0.05 - 1.0, y - x * 0.10]                # het staat een beetje scheef
	t.vlak([sch.call(-17, 2), sch.call(-17, -46), sch.call(17, -46), sch.call(17, 2)], WIT, func(q: Vector2) -> float: return 1.0 + (1.0 if Ruis.punt(int(q.x) / 2, int(q.y) / 7, 4) < 0.16 else 0.0))
	for i in 2:
		for j in 2:
			var x0 := -13.5 + i * 14.5
			var y0 := -42.5 + j * 21.5
			t.vlak([sch.call(x0, y0 + 18), sch.call(x0, y0), sch.call(x0 + 12.5, y0), sch.call(x0 + 12.5, y0 + 18)], BLAUW, func(q: Vector2) -> float:
				var s := fposmod(q.x + q.y * 0.7 + 60.0, 15.0)
				return 0.0 if s < 3.0 or (s > 5.0 and s < 6.2) else 1.3, {"lijn": 0.34})
	t.koker([[4, -14], [8, -9], [7, -5], [12, -2]], 1.0, [WIT[0]], {"lijn": 0.0})
	t.koker([[8, -9], [13, -11]], 1.0, [WIT[0]], {"lijn": 0.0})
	t.bol(0.5, -21, 1.9, 1.9, GEEL, {"bij": 1.5})
	return _op(t, 19, 3.4)

## Een roos met een steel en twee blaadjes.
static func roos(_p := {}) -> Art.Plaat:
	var t := Kwast.nieuw(-18, -36, 18, 6)
	t.koker(Kwast.bocht([[3, 1], [1, -8], [0, -18]]), 2.6, GROEN, {"bij": 1.6})
	t.bol(-6, -7, 6.0, 3.0, GROEN, {"hoek": 24, "bij": 0.8})
	t.bol(8, -10, 6.0, 3.0, GROEN, {"hoek": -28, "bij": 0.4})
	for q in [[-6.5, -22, 6.4, 6.6], [6.5, -22, 6.4, 6.6], [0, -18.5, 8.0, 5.4], [0, -28, 7.0, 5.4]]: t.bol(q[0], q[1], q[2], q[3], Palet.ROZE, {"bij": 1.0})
	t.bol(0, -23, 7.6, 7.0, Palet.ROZE, {"bij": 0.3})
	t.ring(0, -23, 5.0, 4.6, 1.3, [Palet.ROZE[4]], {"van": 20, "tot": 270, "lijn": false, "glad": true})
	t.ring(0.4, -23, 2.5, 2.3, 1.2, [Palet.ROZE[4]], {"van": 200, "tot": 450, "lijn": false, "glad": true})
	return _op(t, 8, 2.6)

## Een gouden ring met een blauwe steen.
static func ring(_p := {}) -> Art.Plaat:
	var t := Kwast.nieuw(-16, -32, 16, 6)
	t.ring(0, -9, 11.0, 10.2, 4.0, GEEL, {"toon": 2})
	t.verf(Rect2i(0, 0, 32, 38), func(x: int, y: int, c: Color):
		var q := Vector2(x - 15.5, y - 23.0)
		if not c in GEEL: return c
		return GEEL[clampi(int(round(2.2 - q.x * 0.10 + q.y * 0.12 + (1.0 if q.length() < 8.4 else 0.0))), 0, 4)])
	t.vlak([[-7, -24], [-3, -29], [4, -29], [8, -24], [0.5, -16]], BLAUW, func(q: Vector2) -> float:
		if q.y < -24.6: return 0.0 if q.x > 0.0 else 1.0
		return 2.0 if q.x > 3.0 else (1.0 if q.x > -2.0 else 3.0))
	t.stippen([[-4, -18], [-3, -17], [4, -17], [5, -18]], GEEL[1])
	t.stippen([[11, -30], [11, -29], [11, -31], [10, -30], [12, -30]], Color.WHITE)
	return _op(t, 10, 3.0)

## Een zak van jute, dichtgebonden.
static func zak(_p := {}) -> Art.Plaat:
	var t := Kwast.nieuw(-20, -36, 20, 6)
	t.vlak(Kwast.bocht([[-6, -24], [-9, -31], [-3, -29], [0, -33], [4, -29], [9, -31], [6, -24]]) + [[-6, -24]], RIET, func(q: Vector2) -> float: return 1.4 + (1.2 if int(q.x + 20.0) % 4 == 0 else 0.0) + (1.0 if q.y > -25.0 else 0.0))
	t.vlak(Kwast.bocht([[-5, -23], [-12, -14], [-14, -5], [-11, 1], [0, 2.4], [11, 1], [14, -5], [12, -14], [5, -23]]) + [[-5, -23]], RIET, func(q: Vector2) -> float:
		var d := Vector2((q.x - 3.0) / 15.0, (q.y + 10.0) / 14.0).length()
		return 1.0 + d * 1.5 + (0.7 if (int(q.x + 40.0) % 3 == 0) != (int(q.y + 40.0) % 3 == 0) else 0.0) * 0.8)
	t.koker([[-6, -23], [6, -23]], 3.2, ROOD, {"bij": 0.8})
	t.koker(Kwast.bocht([[5, -23], [9, -21], [10, -17]]), 1.8, ROOD, {"bij": 1.2})
	t.vlak([[-7, -12], [1, -13], [2, -5], [-6, -4]], BLAUW, 2, {"lijn": 0.24})                                # een lapje erop
	t.stippen([[-6, -13], [-3, -14], [0, -14], [2, -10], [3, -7], [-1, -5], [-5, -4], [-8, -7], [-8, -10]], WIT[0])
	return _op(t, 15)

## Een zeef met een steel.
static func zeef(_p := {}) -> Art.Plaat:
	var t := Kwast.nieuw(-20, -26, 30, 6)
	t.koker([[11, -11], [26, -20]], 3.8, ROOD, {"bij": 0.4})
	t.koker([[24, -19], [26, -20]], 3.8, ROOD, {"bij": 2.0, "lijn": 0.0})
	t.vlak(Kwast.bocht([[-14, -11], [-11, -3], [-5, 1], [0, 1.6], [5, 1], [11, -3], [14, -11]]) + [[0, -7]], IJZER, func(q: Vector2) -> float:
		var gat := int(q.x + 40.0) % 3 == 0 and int(q.y + 40.0) % 3 == 0
		return 4.0 if gat else 1.8 - q.x * 0.07 + (0.8 if q.y > -2.0 else 0.0))
	t.schijf(0, -11, 14.6, 5.2, IJZER, 1)
	t.schijf(0, -10.6, 12.2, 3.8, IJZER, func(q: Vector2) -> float: return 4.0 if (int(q.x + 40.0) + int(q.y + 40.0)) % 2 == 0 else 2.0, {"lijn": 0.30})
	return _op(t, 13)

## Een zon van karton op een stokje.
static func zon(_p := {}) -> Art.Plaat:
	var t := Kwast.nieuw(-20, -38, 20, 6)
	t.koker([[0, 2], [0, -10]], 3.2, RIET, {"bij": 1.0})
	for i in 10:
		var h := TAU * (i + 0.5) / 10.0
		var c := Vector2(0, -19)
		var a := c + Vector2(cos(h), sin(h)) * 16.5
		var l := c + Vector2(cos(h - 0.26), sin(h - 0.26)) * 9.5
		var r := c + Vector2(cos(h + 0.26), sin(h + 0.26)) * 9.5
		t.vlak([[l.x, l.y], [a.x, a.y], [r.x, r.y]], ORANJE, 2 if a.x > 0 else 3)
	t.schijf(0, -19, 10.8, 10.6, GEEL, func(q: Vector2) -> float:                                        # karton: plat, met een randje
		var d := (q - Vector2(0, -19)).length()
		return 1.0 if d < 8.6 else 2.0)
	t.zet(-5, -21, ["kk", "kk"], {"k": OOG})
	t.zet(3, -21, ["kk", "kk"], {"k": OOG})
	t.zet(-3, -16, ["k....k", ".kkkk."], {"k": RIET[5]})
	t.zet(-8, -17, ["pp"], {"p": ROOD[1]})
	t.zet(6, -17, ["pp"], {"p": ROOD[1]})
	return _op(t, 9, 2.8)

## Een visje van hout, met geverfde vinnen.
static func vis(_p := {}) -> Art.Plaat:
	var t := Kwast.nieuw(-24, -26, 24, 6)
	t.vlak([[-9, -8], [-19, -17], [-17, -8], [-19, 1]], KOOL, func(q: Vector2) -> float: return 2.0 + (1.0 if q.y > -8.0 else 0.0))
	t.vlak([[-2, -14], [3, -22], [7, -14]], KOOL, 2)
	t.vlak(Kwast.bocht([[-12, -8], [-5, -14.5], [4, -16], [12, -12], [16, -7.5], [11, -2], [3, 1], [-5, -1], [-12, -8]]), RIET, func(q: Vector2) -> float:
		if q.x > 1.0 and q.x < 4.5: return 9.0
		var nerf := Ruis.vlek(q.x * 0.5, q.y * 3.0, 5.0, 3)
		return 1.3 + (1.0 if nerf > 0.62 else 0.0) + (1.0 if q.y > -3.5 else 0.0))
	t.verf(Rect2i(0, 0, 48, 32), func(_x: int, _y: int, c: Color): return KOOL[3] if c == RIET[5] else c)
	t.zet(8, -11, ["kkk", "kwk", "kkk"], {"k": OOG, "w": Color.WHITE})
	t.koker(Kwast.bocht([[11, -5], [13, -4.6], [15, -5.6]]), 1.0, [RIET[5]], {"lijn": 0.0})
	return _op(t, 15)

## Een veer: wit met een blauwe punt, met kiertjes in de baarden. Ze ligt schuin.
static func veer(_p := {}) -> Art.Plaat:
	var t := Kwast.nieuw(-20, -40, 22, 6)
	var l := Kwast.bocht([[-13, 2], [-8, -6], [-1, -17], [6, -26], [13, -33]], 0.5)
	var bij_ := func(q: Vector2) -> Vector3:                                                            # [langs de schacht 0..1, afstand, kant]
		var beste := Vector3(0, 99, 1)
		for i in l.size():
			var d := q.distance_to(Vector2(l[i][0], l[i][1]))
			if d < beste.y: beste = Vector3(float(i) / l.size(), d, signf((q.x - l[i][0]) + (q.y - l[i][1]) * 0.8))
		return beste
	t.schets(Rect2(-20, -38, 42, 44), func(q: Vector2) -> bool:
		var z: Vector3 = bij_.call(q)
		if z.x < 0.18: return false
		var w := 7.4 * pow(sin(clampf((z.x - 0.16) / 0.84, 0.0, 1.0) * PI), 0.62)
		for kier in [[0.44, 1.0], [0.66, -1.0], [0.30, -1.0]]:
			if z.z == kier[1] and absf(z.x - kier[0] - z.y * 0.006) < 0.018 and z.y > 2.6: return false
		return z.y < w,
		func(q: Vector2) -> float:
			var z: Vector3 = bij_.call(q)
			var streep := fposmod(z.x * 42.0 + z.y * 0.8, 3.4) < 0.9
			var top := 2.0 if z.x > 0.72 else (1.0 if z.x > 0.60 else 0.0)
			return top + (1.0 if streep and z.y > 1.0 else 0.0) + (1.0 if z.z < 0.0 and z.y > 3.4 else 0.0), BLAUW)
	t.koker(l, 1.3, [WIT[2]], {"lijn": 0.0})
	t.koker(l.slice(0, int(l.size() * 0.24)), 2.0, [RIET[1]], {"lijn": 0.2})
	return _op(t, 13, 2.8, -1)

## Een vlaggetje aan een stok; het wappert: 0 tot en met 3.
static func vlag(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Kwast.nieuw(-16, -44, 26, 6)
	t.koker([[-8, 2], [-8, -36]], 2.8, RIET, {"bij": 0.8})
	t.bol(-8, -38, 2.8, 2.8, GEEL, {"bij": 0.6})
	var golf := func(x: float) -> float: return sin(x * 0.32 - k * PI / 2.0) * 1.7 * clampf((x + 7.0) / 14.0, 0.0, 1.0)
	t.schets(Rect2(-8, -38, 30, 26), func(q: Vector2) -> bool:
		var y: float = q.y - golf.call(q.x)
		return q.x > -7.0 and q.x < 18.0 and y > -34.0 and y < -18.0,
		func(q: Vector2) -> float:
			var y: float = q.y - golf.call(q.x)
			var plooi := cos(q.x * 0.32 - k * PI / 2.0)
			for c in [Vector2(-1, -29), Vector2(5, -23), Vector2(11, -29)]:
				if Vector2(q.x, y).distance_to(c) < 2.5: return 9.0
			return 1.9 + (0.9 if plooi > 0.5 else 0.0), ROOD)
	t.verf(Rect2i(0, 0, 42, 50), func(_x: int, _y: int, c: Color): return WIT[0] if c == ROOD[5] else c)
	return _op(t, 8, 2.6, -9)
