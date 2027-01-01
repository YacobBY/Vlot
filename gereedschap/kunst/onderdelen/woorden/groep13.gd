# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 13, leeswoorden van Los: een twee drie vier vijf zes (dobbelstenen) gier dief tong koffer ballon gieter schelp vlot spiegel tijd wind markt kunst vuist riet nap paal rek bot
## pin vin aas top.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary: return {"een": _steen.bind(1), "twee": _steen.bind(2), "drie": _steen.bind(3), "vier": _steen.bind(4), "vijf": _steen.bind(5), "zes": _steen.bind(6),
	"gier": gier, "dief": dief, "tong": tong, "koffer": koffer, "ballon": ballon, "gieter": gieter, "schelp": schelp, "vlot": vlot, "spiegel": spiegel, "tijd": tijd, "wind": wind, "markt": markt,
	"kunst": kunst, "vuist": vuist, "riet": riet, "nap": nap, "paal": paal, "rek": rek, "bot": bot, "pin": pin, "vin": vin, "aas": aas, "top": top}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

## Een dobbelsteen die aan elke kant hetzelfde aantal stippen heeft, elk getal in zijn eigen kleur.
static func _steen(n: int) -> Object:
	var k := Klei.new()
	k.draai(-45)
	var rij: Array = [R.ROOD, P.BLAUW, R.GOUD, R.GROEN, R.ORANJE, P.LILA][n - 1]
	var a := 7.6
	var plek: Array = {1: [[0, 0]], 2: [[-a, -a], [a, a]], 3: [[-a, -a], [0, 0], [a, a]], 4: [[-a, -a], [a, a], [-a, a], [a, -a]], 5: [[-a, -a], [a, a], [-a, a], [a, -a], [0, 0]],
		6: [[-a, -a], [a, a], [-a, a], [a, -a], [-a, 0], [a, 0]]}[n]
	var straal := 4.6 if n == 1 else 3.1
	k.doos(V(0, 14.6, 0), V(14.6, 14.6, 14.6), rij, 2, 4.0).verf = func(l: Vector3) -> Variant:
		var q := l.abs()
		var u := Vector2(l.x, l.z) if q.y > q.x and q.y > q.z else (Vector2(l.x, l.y) if q.z > q.x else Vector2(l.z, l.y))
		for s: Array in plek: if (u - Vector2(s[0], s[1])).length() < straal: return [R.WIT, 0]
		return null
	return k.plaat()

static func gier() -> Object:
	var k := Klei.new()
	var b := R.BRUIN
	k.draai(-24)
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.staf(V(2, 9, s * 4.0), V(3, 1.4, s * 4.6), 2.6, 1.5, P.STEEN, 3)
		for h: float in [-0.5, 0.0, 0.5]: k.staf(V(3, 1, s * 4.6), V(3 + cos(h) * 6.0, 0.8, s * 4.6 + sin(h) * 6.0), 1.1, 0.8, P.STEEN, 3)
	k.groep = 2
	k.plank([[-24, -5], [-25, 0], [-24, 5], [-8, 6], [-8, -6]], 2.0, b, 5, 0.8, V(0, 9, 0), V(-90, 0, 22))
	# een gebogen rug, met vleugels als een mantel
	k.groep = 3
	k.bol(V(-3, 19, 0), V(13, 14, 11), b, 3, 0.0, V(0, 0, -20))
	for s: float in [-1.0, 1.0]:
		k.groep = 4 if s > 0 else 3
		k.bol(V(-5, 20, s * 9.4), V(8.4, 15, 4.0), b, 4, 0.0, V(0, 0, -24)).verf = func(l: Vector3) -> int: return 1 if l.y < 2.0 and fposmod(l.x + l.y * 0.2, 3.4) < 1.0 else 0
	# een kraag van dons, een kale nek en kop
	k.groep = 5
	for i in 8: k.bol(V(5 + cos(TAU * i / 8.0) * 2.4, 31 + sin(TAU * i / 8.0) * 1.4, sin(TAU * i / 8.0) * 6.0), V(3.8, 3.4, 3.8), R.WIT, 2, 0.8)
	k.groep = 6
	k.slang(Klei.bocht([V(5, 32, 0), V(12, 36, 0), V(13, 43, 0)], 3), [4.2, 3.9, 3.6, 3.5, 3.4, 3.6, 4.0], P.ROZE, 2, 0.6)
	var m := V(14, 45, 1)
	k.bol(m, V(6.8, 6.0, 6.0), P.ROZE, 2, 1.0)
	k.groep = 7
	k.slang(Klei.bocht([V(19, 44.4, 2), V(25, 44, 3), V(28, 39.4, 3.4)], 3), [3.0, 2.9, 2.6, 2.3, 1.9, 1.3, 0.6], R.GOUD, 3, 0.4)
	k.kijk(m, 0.4, 1.4, 4)
	k.kijk(m, 6.0, 1.4, 4)
	return k.plaat()

static func dief() -> Object:
	var k := Klei.new()
	k.maat = 0.87
	var g := P.STEEN
	# een wasbeer met een zak op zijn rug; hij sluipt
	k.groep = 1
	k.slang(Klei.bocht([V(13, 7, -4), V(22, 8, -5), V(27, 16, -5), V(24, 23, -5)], 3), [4.0, 4.6, 5.0, 5.0, 4.8, 4.4, 4.0, 3.4, 2.4, 1.2], g, 3, 0.4)
	for i in k.vormen.size(): k.vormen[i].toon = 3 if i % 3 != 2 else 5
	k.groep = 2
	k.bol(V(-15, 27, -7), V(13, 13.4, 11), P.HOUT, 2).verf = func(l: Vector3) -> int: return 1 if Ruis.punt(floori(l.x / 2.4), floori(l.y / 2.4), 3) < 0.2 else 0
	k.staf(V(-9, 36, -2), V(-3, 31, 6), 3.6, 2.0, P.HOUT, 2, 2.0)
	for s: float in [-1.0, 1.0]:
		k.groep = 3
		k.staf(V(s * 5, 9, 0), V(s * 7, 3.4, 3), 4.6, 3.8, g, 4)
		k.bol(V(s * 7.4, 2.4, 6), V(4.4, 2.6, 5.4), R.INKT, 3)
	k.groep = 4
	k.bol(V(0, 15, 0), V(10.6, 12, 9), R.WIT, 1).verf = func(l: Vector3) -> Variant: return [R.INKT, 2] if fposmod(l.y + 20.0, 5.0) < 2.3 else null
	k.groep = 5
	k.slang([V(-9, 20, 3), V(-9.4, 27, 9), V(-3.4, 31, 9)], [3.4, 3.2, 3.0], R.WIT, 1, 0.6)
	k.bol(V(-3, 31.4, 9.6), V(3.0, 2.8, 2.8), R.INKT, 3)
	k.groep = 6
	k.slang([V(9, 19, 3), V(14, 14, 8), V(10, 21, 13)], [3.4, 3.2, 2.9], R.WIT, 1, 0.6)
	# de kop: een masker van zichzelf
	var m := V(2, 34, 4)
	for s: float in [-1.0, 1.0]:
		k.groep = 7
		k.bol(m + V(s * 9.0, 9.0, -1), V(4.2, 4.8, 2.4), g, 4)
		k.vlek(m + V(s * 9.0, 9.0, 1.6), V(2.5, 3.0, 2.0), R.WIT, 1)
	k.groep = 8
	k.bol(m, V(13, 10.6, 10), g, 2)
	k.vlek(m + V(0, 1.4, 8), V(14, 3.9, 8), R.INKT, 3)
	k.bol(m + V(0, -4.4, 7.4), V(6.0, 4.2, 4.6), R.WIT, 1, 1.0)
	for s: float in [-1.0, 1.0]: k.op(m, s * 5.0 + 0.5, 1.0, ["wwww", "wXXw", "wXXw", "wwww"], {"X": Klei.OOG, "w": R.WIT[0]})
	k.op(m, 0.5, -3.4, ["XXXX", ".XX."], {"X": R.INKT[4]})
	k.op(m, 0.5, -6.8, ["X..X", ".XX."], {"X": R.INKT[2]})
	# hij doet: sst
	k.groep = 9
	k.bol(V(9.0, 23, 14), V(2.9, 2.8, 2.8), R.INKT, 3)
	return k.plaat()

static func tong() -> Object:
	var k := Klei.new()
	var h := R.HUID
	# een gezichtje dat zijn tong uitsteekt
	k.groep = 1
	k.bol(V(0, 24, -4), V(19, 21, 14), h, 1)
	k.bol(V(0, 15.4, 8), V(9.0, 5.0, 6.4), R.INKT, 4).weg = true
	for s: float in [-1.0, 1.0]:
		k.groep = 2
		k.bol(V(s * 18.0, 25, -5), V(3.6, 5.4, 3.0), h, 2)
		k.op(V(s * 7.0, 33, 7), 0.5, 0.0, ["..XX..", ".X..X.", "X....X"], {"X": Klei.OOG})
		k.blos(V(s * 11.0, 26, 8), 0.5, 0.0, P.ROZE[1])
	k.groep = 3
	k.bol(V(0, 26.6, 10), V(3.2, 2.8, 3.0), h, 2)
	k.groep = 4
	k.slang(Klei.bocht([V(-7.4, 19.2, 7.0), V(0, 20.0, 8.6), V(7.4, 19.2, 7.0)], 3), 1.3, R.WIT, 1, 0.4)
	# de tong, lang en roze
	k.groep = 5
	k.slang([V(0, 14, 4), V(0, 11.6, 11), V(0, 3.6, 12.6)], [5.0, 6.2, 5.8], P.ROZE, 2, 1.0)
	k.vlek(V(0, 7.6, 18), V(0.7, 7.0, 6), P.ROZE, 4)
	for q: Array in [[-3, 5], [0, 7], [3.4, 5]]: k.lijn(V(q[0] * 0.5, 44, -4), V(q[0] * 1.6, 44 + q[1], -4), R.BRUIN[4])
	return k.plaat()

static func koffer() -> Object:
	var k := Klei.new()
	k.draai(-30)
	var b := R.BRUIN
	k.doos(V(0, 15, 0), V(20, 13.4, 7.4), b, 2, 3.0).verf = func(l: Vector3) -> Variant:
		if absf(l.y - 3.0) < 0.6: return 2
		if (absf(l.x) > 15.4 and absf(l.y) > 8.4): return [R.BRUIN, 4]
		return null
	k.groep = 1
	for x: float in [-10.0, 10.0]:
		k.doos(V(x, 15, 0), V(1.7, 13.9, 8.0), P.HOUT, 4, 1.0)
		k.doos(V(x, 18, 8.0), V(2.5, 2.3, 0.9), R.GOUD, 2, 0.6)
	k.groep = 2
	k.slang(Klei.bocht([V(-5.4, 28, 0), V(-5, 33, 0), V(5, 33, 0), V(5.4, 28, 0)], 3), 1.7, P.HOUT, 4)
	# twee plakplaatjes: een zon en een ster
	k.groep = 3
	k.bus(V(0, 9.4, 7.6), 0.5, 4.4, 4.4, P.BLAUW, 2, 0.2, V(90, 0, 0)).verf = func(l: Vector3) -> Variant: return [R.GOUD, 1] if Vector2(l.x, l.z).length() < 2.3 else null
	k.groep = 4
	k.doos(V(-15.4, 8, 7.6), V(2.6, 2.6, 0.4), R.ROOD, 1, 0.2, V(0, 0, 14))
	return k.plaat()

static func ballon() -> Object:
	var k := Klei.new()
	k.maat = 0.90
	k.zweeft = 3.0
	# een rode ballon aan een touwtje
	k.bol(V(0, 45, 0), V(14.4, 15.4, 14.4), R.ROOD, 2).glans = 2.0
	k.slang([V(0, 36, 0), V(0, 29.6, 0)], [9.4, 1.6], R.ROOD, 2, 4.0)
	k.groep = 1
	k.bus(V(0, 27.6, 0), 1.3, 2.9, 1.0, R.ROOD, 3, 0.4)
	var l := Klei.bocht([V(0, 26, 0), V(3, 18, 0), V(-3, 10, 0), V(1, 2, 0)], 5)
	for i in l.size() - 1: k.lijn(l[i], l[i + 1], R.INKT[2])
	k.op(V(0, 45, 0), 6.4, 1.0, ["w", "w"], {"w": R.ROOD[0]})
	return k.plaat()

static func gieter() -> Object:
	var k := Klei.new()
	k.maat = 0.91
	k.draai(-18)
	var g := P.MINT
	# lijf, tuit met een broes, een hengsel, en druppels
	k.groep = 1
	k.slang(Klei.bocht([V(-12, 8, 0), V(-22, 14, 0), V(-20, 26, 0), V(-9, 27, 0)], 3), 1.9, g, 4, 0.3)
	k.groep = 2
	k.slang([V(9, 9, 0), V(20, 18, 0), V(27, 27, 0)], [3.8, 2.9, 2.3], g, 2, 0.8)
	k.groep = 3
	k.bus(V(28.4, 28.6, 0), 2.6, 2.6, 6.2, g, 1, 0.7, V(0, 0, -44))
	k.groep = 4
	k.bus(V(0, 12, 0), 12.0, 13.0, 11.6, g, 2, 1.2).glans = 1.0
	k.bus(V(0, 24, 0), 1.3, 12.4, 12.4, g, 1, 0.8)
	k.bus(V(0, 24, 0), 5.0, 9.6, 10.0, P.WATER, 4, 0.3).weg = true
	k.vormen[-3].verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if absf(l.y + 2.0) < 1.0 else null
	k.groep = 5
	k.slang(Klei.bocht([V(0, 24, -11), V(0, 35, -6), V(0, 35, 6), V(0, 24, 11)], 3), 1.7, g, 3, 0.3)
	var d := {"b": P.WATER[4], "c": P.WATER[2]}
	for q: Array in [[32, 21], [36, 24], [35, 14], [39, 16], [33, 7], [38, 6]]: k.pix(V(q[0], q[1], 2), ["b", "b", "c"], d, true)
	return k.plaat()

static func schelp() -> Object:
	var k := Klei.new()
	k.stel(V(0, 13, 0), V(-42, -8, 6))
	var r := P.ROZE
	# een waaier met ribbels
	var om: Array = []
	for i in 19:
		var h := PI * (i / 18.0) * 1.16 - 0.25
		var d := 21.0 + (1.4 if i % 2 == 0 else 0.0)
		om.append([cos(h) * d, sin(h) * d - 7.0])
	om.append([-5.4, -15])
	om.append([5.4, -15])
	var v := k.plank(om, 4.2, r, 2, 3.6)
	v.verf = func(l: Vector3) -> Variant:
		var h := atan2(l.x, l.y + 15.0)
		var d := Vector2(l.x, l.y + 15.0).length()
		var t := -1 if absf(fposmod(d, 9.0) - 4.0) < 1.0 else 0
		return t + (1 if fposmod(h * 6.4 + 0.5, 1.0) < 0.3 else 0)
	k.groep = 1
	k.doos(V(0, -15, 0), V(8.4, 3.0, 3.6), r, 3, 1.8)
	return k.plaat()

static func vlot() -> Object:
	var k := Klei.new()
	k.maat = 0.97
	k.bol(V(-1, -2.0, 2), V(29, 2.8, 19), P.WATER, 3).verf = func(l: Vector3) -> int: return -2 if absf(Vector2(l.x / 29.0, l.z / 19.0).length() - 0.86) < 0.05 else 0
	k.draai(-26)
	var h := P.HOUT
	for i in 5:
		k.groep = 1 + i % 2
		var z := -11.0 + i * 5.5
		k.staf(V(-20 + (i % 2) * 2.0, 4, z), V(19 + (i % 3), 4, z), 2.9, 2.9, h, 3)
		k.bol(V(20 + (i % 3), 4, z), V(1.6, 2.6, 2.6), h, 1)
	k.groep = 3
	for x: float in [-13.0, 12.0]: k.staf(V(x, 7.4, -13), V(x, 7.4, 13), 1.3, 1.3, P.ZAND, 2)
	# een mast met een lapje als zeil
	k.groep = 4
	k.staf(V(-2, 6, 0), V(-2, 46, 0), 1.5, 1.2, h, 4)
	k.staf(V(-13, 41, 0), V(10, 41, 0), 1.0, 1.0, h, 4)
	k.groep = 5
	k.plank([[-12, 41], [9, 41], [10, 16], [3, 18], [-4, 15], [-13, 17]], 0.8, R.WIT, 1, 0.3, V(0, 0, 1.6)).verf = func(l: Vector3) -> Variant:
		if absf(l.x - 4.0) < 3.4 and absf(l.y - 24.0) < 3.4: return [P.BLAUW, 2] if maxf(absf(l.x - 4.0), absf(l.y - 24.0)) < 2.6 else 1
		return 1 if sin(l.x * 0.5) < -0.6 else 0
	return k.plaat()

static func spiegel() -> Object:
	var k := Klei.new()
	var g := R.GOUD
	# een ovale spiegel op een voet
	k.bus(V(0, 1.6, 0), 1.6, 11, 9.6, g, 3, 0.9)
	k.staf(V(0, 3, 0), V(0, 14, 0), 2.2, 2.0, g, 2)
	k.stel(V(0, 34, 0), V(-12, -14, 0))
	k.groep = 1
	k.bol(V(0, 0, -1), V(17.4, 21.4, 2.6), g, 2).glans = 1.0
	k.groep = 2
	k.bol(V(0, 0, 1.6), V(13.4, 17.4, 1.3), P.WATER, 1).verf = func(l: Vector3) -> int:
		var s := fposmod(l.x + l.y * 0.8 + 4.0, 20.0)
		return -1 if s < 5.0 or (s > 7.4 and s < 9.4) else 0
	k.groep = 3
	k.bol(V(0, 21, 1.6), V(3.4, 3.0, 2.2), P.BLAUW, 2).glans = 2.0
	for s: float in [-1.0, 1.0]: k.slang(Klei.bocht([V(s * 3.0, 20.6, 1.4), V(s * 9.0, 21.4, 1.0), V(s * 12.4, 16.4, 0.8)], 3), 1.3, g, 1)
	return k.plaat()

static func tijd() -> Object:
	var k := Klei.new()
	# een zandloper
	for y: float in [2.4, 46.0]: k.bus(V(0, y, 0), 2.3, 14.0, 14.0, P.HOUT, 3, 1.0)
	for i in 3:
		var h := TAU * i / 3.0 + 0.5
		k.groep = 1 if sin(h) < 0.0 else 4
		k.staf(V(cos(h) * 11.8, 3, sin(h) * 11.8), V(cos(h) * 11.8, 45, sin(h) * 11.8), 1.3, 1.3, P.HOUT, 2)
	k.groep = 2
	k.bus(V(0, 34, 0), 10.0, 2.0, 9.4, P.WATER, 0, 1.6).verf = func(l: Vector3) -> Variant: return [P.ZAND, 3] if l.y < 1.0 else null
	k.bus(V(0, 14.4, 0), 10.0, 9.4, 2.0, P.WATER, 0, 1.6).verf = func(l: Vector3) -> Variant: return [P.ZAND, 3] if l.y < -4.0 - absf(l.x) * 0.2 or absf(l.x) < 0.8 else null
	k.vormen[-1].glans = 1.0
	k.vormen[-2].glans = 1.0
	return k.plaat()

static func wind() -> Object:
	var k := Klei.new()
	k.stel(V(0, 0, 0), V(0, -8, -6))
	# een windmolentje op een stokje, en de wind die erlangs waait
	k.groep = 1
	k.staf(V(0, 0, -1), V(0, 32, -1), 1.3, 1.2, R.WIT, 2)
	for w in k.vormen: w.verf = func(l: Vector3) -> Variant: return [R.ROOD, 2] if fposmod(l.y, 6.0) < 3.0 else null
	var kl := [R.ROOD, R.GOUD, P.BLAUW, P.MINT]
	for i in 4:
		k.groep = 2 + i
		var oud := k.T
		k.T = oud * Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-22)) * Basis(Vector3.BACK, TAU * i / 4.0 + 0.3), V(0, 36, 2))
		k.plank([[0, 0], [2, 15], [14, 16], [16, 5]], 1.1, kl[i], 2, 0.6).verf = func(l: Vector3) -> int: return 1 if l.y > l.x + 1.0 else 0
		k.T = oud
	k.groep = 7
	k.bol(V(0, 36, 4.4), V(2.8, 2.8, 1.8), R.GOUD, 1)
	k.T = Transform3D.IDENTITY
	var w_ := {"w": P.WATER[4]}
	k.pix(V(-25, 46, 0), ["....www.", "...w...w", ".......w", "wwwwwww."], w_, true)
	k.pix(V(-26, 21, 0), ["wwwwwww..", ".......w.", "....w..w.", ".....ww.."], w_, true)
	k.pix(V(24, 15, 0), [".wwwwww", "w......"], w_, true)
	return k.plaat()

static func markt() -> Object:
	var k := Klei.new()
	k.maat = 0.94
	k.draai(-28)
	var h := P.HOUT
	# een kraam met een gestreept zeil, en bakken fruit
	for q: Array in [[-19, -8], [19, -8], [-19, 9], [19, 9]]:
		k.groep = 1 if q[1] < 0 else 5
		k.staf(V(q[0], 0, q[1]), V(q[0], 40 if q[1] < 0 else 33, q[1]), 1.5, 1.4, h, 3)
	k.groep = 2
	k.doos(V(0, 8, 0), V(20, 8, 8.4), h, 3, 0.6).verf = R.planken(1, 5.0, 0)
	k.doos(V(0, 16.6, 1), V(21.4, 1.3, 10.4), h, 1, 0.8)
	for q: Array in [[-13, R.ROOD], [0, R.GOUD], [13, R.GROEN]]:
		for i in 7:
			k.groep = 3 + i % 2
			k.bol(V(q[0] - 4.0 + 4.0 * (i % 3), 19.6 + 2.2 * int(i > 5), -2.0 + 4.0 * (i / 3)), V(2.7, 2.6, 2.7), q[1], 2)
	# het zeil, met schulpjes
	k.groep = 6
	k.doos(V(0, 39, 1), V(23, 1.4, 13.4), R.ROOD, 2, 0.8, V(24, 0, 0)).verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if fposmod(l.x + 23.0, 9.2) < 4.6 else null
	k.groep = 7
	for i in 10: k.bol(V(-20.7 + i * 4.6, 32.6, 13.6), V(2.5, 3.0, 1.2), R.WIT if i % 2 == 0 else R.ROOD, 1 if i % 2 == 0 else 2)
	return k.plaat()

static func kunst() -> Object:
	var k := Klei.new()
	k.stel(V(0, 21, 0), V(-14, -18, 0))
	# een schilderij in een gouden lijst
	k.doos(V(0, 0, 0), V(22, 18, 2.2), R.GOUD, 2, 1.4).glans = 1.0
	k.doos(V(0, 0, 2.6), V(17.4, 13.4, 1.6), R.GOUD, 4, 0.3).weg = true
	k.groep = 1
	k.doos(V(0, 0, 0.4), V(17.6, 13.6, 1.2), P.BLAUW, 1, 0.2).verf = func(l: Vector3) -> Variant:
		if Vector2(l.x - 8.6, l.y - 6.4).length() < 3.4: return [R.GOUD, 1]
		if l.y < -4.0 + sin(l.x * 0.34) * 2.6:
			if absf(l.x + 7.4) < 1.0 and l.y > -8.0: return [P.HOUT, 5]
			return [R.GROEN, 2 if l.y > -8.4 else 3]
		if Vector2(l.x + 7.4, l.y - 2.0).length() < 4.6: return [R.ORANJE, 2 if l.x < -7.0 else 1]
		if l.y < 2.6 - absf(l.x - 5.0) * 0.7: return [P.LILA, 2]
		return [P.BLAUW, 0 if fposmod(l.y + sin(l.x * 0.5), 4.4) < 1.2 else 1]
	k.groep = 2
	for s: float in [-1.0, 1.0]: k.lijn(V(s * 12, 18, 0), V(0, 29, -2), P.HOUT[5])
	k.bol(V(0, 29, -2), V(1.5, 1.5, 1.5), R.METAAL, 3)
	return k.plaat()

static func vuist() -> Object:
	var k := Klei.new()
	var h := R.HUID
	k.stel(V(0, 3, 0), V(-14, -14, 0))
	k.groep = 1
	k.bus(V(0, 2.4, 0), 5.0, 9.6, 9.2, P.LILA, 3, 1.6)
	k.bus(V(0, 7.0, 0), 1.7, 9.8, 9.8, P.LILA, 1, 1.2)
	k.groep = 2
	k.doos(V(0, 22, 0), V(14, 12.4, 8.4), h, 2, 6.0)
	for i in 4:
		k.groep = 3 + i
		k.slang([V(-10.4 + i * 7.0, 30.6, 5.0), V(-10.4 + i * 7.0, 21, 8.4)], [3.9, 3.6], h, 2, 0.6)
	k.groep = 8
	k.slang([V(13, 16, 5), V(6, 14, 10.4), V(-5, 15.4, 10.6)], [4.4, 4.2, 3.8], h, 1, 1.0)
	k.vlek(V(-6, 15.6, 14), V(2.8, 2.4, 2.4), P.ROZE, 0)
	return k.plaat()

static func riet() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	var g := R.GROEN
	k.bol(V(0, 0, 0), V(18, 1.6, 11), P.WATER, 3)
	var n := 1
	for q: Array in [[-11, -3, 40, -4], [-4, -5, 50, -1], [4, -3, 46, 2], [11, -4, 38, 5]]:
		k.groep = n
		n += 1
		k.slang([V(q[0], 0, q[1]), V(q[0] + q[3], q[2], q[1])], [0.9, 0.7], g, 3)
		k.slang([V(q[0] + q[3] * 0.80, q[2] * 0.80, q[1]), V(q[0] + q[3], q[2], q[1])], 2.5, R.BRUIN, 4)
		k.staf(V(q[0] + q[3], q[2], q[1]), V(q[0] + q[3] * 1.1, q[2] + 6.0, q[1]), 0.8, 0.4, P.ZAND, 3)
	for q: Array in [[-8, 3, -18, 27], [-2, 4, -6, 34], [3, 5, 9, 30], [8, 3, 19, 25], [-13, 1, -24, 18], [13, 1, 25, 17]]:
		k.groep = n
		n += 1
		R.blad(k, V(q[0], 0, q[1]), V(q[2], q[3], q[1] + 2), 4.0, g, 2 if n % 2 else 1, V(0, 0.2, 1.0))
	return k.plaat()

static func nap() -> Object:
	var k := Klei.new()
	var h := P.HOUT
	k.bol(V(0, 16, 0), V(21, 15, 21), h, 3).verf = func(l: Vector3) -> int: return 1 if absf(sin(l.y * 1.1 + sin(l.x * 0.25) * 1.6)) < 0.24 else 0
	k.doos(V(0, 28, 0), V(40, 12, 40), h, 1, 0.1).weg = true
	k.bol(V(0, 17, 0), V(18.4, 12.6, 18.4), h, 4).weg = true
	k.doos(V(0, -6, 0), V(40, 6.8, 40), h, 4, 0.1).weg = true
	k.groep = 1
	k.bus(V(0, 12.4, 0), 1.0, 16.6, 17.4, P.WATER, 3, 0.3).verf = func(l: Vector3) -> int: return -2 if absf(Vector2(l.x - 2.0, l.z).length() - 7.4) < 0.7 else (-1 if l.x > 7.0 else 0)
	return k.plaat()

static func paal() -> Object:
	var k := Klei.new()
	var h := P.HOUT
	# een houten paal in het gras, met een touw eraan
	k.bol(V(0, 0, 0), V(17, 4.4, 12), P.GRAS, 2).verf = R.blaadjes(4, 2.4)
	k.doos(V(0, -10, 0), V(40, 10, 40), P.GRAS, 4, 0.1).weg = true
	k.groep = 1
	k.bus(V(0, 24, 0), 22.0, 6.4, 5.8, h, 3, 0.9).verf = func(l: Vector3) -> int: return 1 if Ruis.punt(floori(atan2(l.z, l.x) * 5.0), floori(l.y / 7.0), 4) < 0.24 else 0
	k.bol(V(0, 46, 0), V(5.4, 1.6, 5.4), h, 1)
	k.groep = 2
	for y: float in [30.0, 33.4, 36.6]: k.ring(V(0, y, 0), 6.6, 1.5, P.ZAND, 2, V(6, 0, 4))
	k.slang(Klei.bocht([V(5, 30, 4.4), V(9, 22, 6), V(8, 12, 9), V(14, 3.4, 9)], 3), 1.4, P.ZAND, 2, 0.3)
	k.groep = 3
	for q: Array in [[-7, 7], [9, 2], [-10, 2]]: R.blad(k, V(q[0] * 0.8, 2, q[1]), V(q[0] * 1.2, 11, q[1] + 1), 2.6, R.GROEN, 2, V(0, 0, 1))
	return k.plaat()

static func rek() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	k.draai(-28)
	var h := P.HOUT
	# een rek met drie planken vol spullen
	for q: Array in [[-17, -6], [17, -6]]: k.staf(V(q[0], 0, q[1]), V(q[0], 50, q[1]), 1.6, 1.6, h, 4)
	k.groep = 1
	for y: float in [6.0, 22.0, 38.0]: k.doos(V(0, y, 0), V(18.4, 1.3, 7.6), h, 2, 0.5)
	k.groep = 2
	for q: Array in [[-17, 6], [17, 6]]: k.staf(V(q[0], 0, q[1]), V(q[0], 50, q[1]), 1.6, 1.6, h, 3)
	var n := 3
	# boeken, een pot, een bal, een mandje
	for q: Array in [[-12, 7.0, R.ROOD], [-8.4, 8.0, P.BLAUW], [-4.8, 6.4, R.GOUD]]:
		k.groep = n
		n += 1
		k.doos(V(q[0], 39.3 + q[1], 0), V(1.6, q[1], 5.0), q[2], 2, 0.4)
	k.groep = n
	k.bus(V(8, 44, 0), 4.4, 3.6, 5.0, P.DAKPAN, 2, 0.6)
	k.bol(V(8, 52, 0), V(5.4, 4.8, 5.0), R.GROEN, 2).verf = R.blaadjes(2, 1.8)
	k.groep = n + 1
	k.bol(V(-9, 28.6, 0), V(5.4, 5.4, 5.4), P.MINT, 2).glans = 2.0
	k.groep = n + 2
	k.doos(V(7, 27.6, 0), V(7.0, 4.2, 5.4), P.ZAND, 3, 0.8).verf = func(l: Vector3) -> int: return 1 if posmod(floori((l.x + l.z + 40.0) / 2.2) + floori((l.y + 20.0) / 2.0), 2) == 0 else 0
	k.groep = n + 3
	k.bus(V(-8, 12.4, 0), 5.0, 5.0, 4.6, P.ROZE, 2, 0.8)
	k.bus(V(-8, 18.2, 0), 1.0, 5.2, 5.0, P.ROZE, 1, 0.6)
	k.groep = n + 4
	k.doos(V(7, 11.4, 0), V(6.6, 4.2, 5.0), P.LILA, 2, 0.7)
	return k.plaat()

static func bot() -> Object:
	var k := Klei.new()
	k.stel(V(0, 10, 0), V(-30, 0, 28))
	var w := R.WIT
	k.staf(V(-16, 0, 0), V(16, 0, 0), 4.0, 4.0, w, 1)
	for s: float in [-1.0, 1.0]: for y: float in [-1.0, 1.0]: k.bol(V(s * 19, y * 4.6, 0), V(6.0, 5.8, 5.4), w, 1, 1.4)
	k.vormen[0].glans = 1.0
	return k.plaat()

static func pin() -> Object:
	var k := Klei.new()
	k.stel(V(-6, 2, 3), V(-10, 0, -34))
	# een punaise: een punt van staal en een rode kop
	k.staf(V(0, 0, 0), V(0, 18, 0), 0.5, 1.5, R.METAAL, 2)
	k.groep = 1
	k.bus(V(0, 19.4, 0), 2.0, 10.0, 11.0, R.ROOD, 3, 1.4)
	k.bus(V(0, 28, 0), 8.0, 7.0, 5.0, R.ROOD, 2, 1.0).vloei = 1.6
	k.bus(V(0, 37, 0), 2.6, 8.6, 9.4, R.ROOD, 2, 1.8).glans = 2.0
	return k.plaat()

static func vin() -> Object:
	var k := Klei.new()
	# een vin die door het water snijdt
	k.bol(V(0, -1.4, 2), V(28, 3.0, 18), P.WATER, 3).verf = func(l: Vector3) -> int:
		var d := Vector2(l.x / 28.0, l.z / 18.0).length()
		return -2 if absf(d - 0.84) < 0.05 or (absf(l.z - 2.0 - absf(l.x - 12.0) * 0.34) < 1.0 and l.x < 10.0 and l.z > 0.0) else 0
	k.draai(-12)
	k.groep = 1
	k.plank(Klei.rondom([[-15, -2], [-13, 6], [-13, 17], [-16, 28], [-6, 25], [4, 16], [11, 4], [13, -2]], 4), 3.0, P.STEEN, 3, 2.0).verf = func(l: Vector3) -> int: return -1 if l.x + l.y * 0.7 > 9.0 else 0
	# schuim eromheen
	k.groep = 2
	for q: Array in [[-17, 3, 3.0], [-11, 4, 2.6], [-4, 4.4, 2.8], [4, 4, 2.6], [11, 3, 3.2], [15, 1, 2.6], [-21, 1, 2.2]]: k.bol(V(q[0], 1.4, q[1]), V(q[2], q[2] * 0.7, q[2]), R.WIT, 1, 0.8)
	return k.plaat()

static func aas() -> Object:
	var k := Klei.new()
	k.maat = 0.93
	k.zweeft = 3.0
	# een haakje aan een draad, met een vrolijke worm eraan
	var m := R.METAAL
	k.groep = 1
	k.staf(V(4, 46, 0), V(4, 62, 0), 0.5, 0.5, R.WIT, 3)
	k.groep = 2
	k.ring(V(4, 44, 0), 2.3, 1.0, m, 3, V(90, 0, 0))
	var l: Array = [V(4, 41, 0), V(4, 20, 0)]
	for i in 9:
		var h := deg_to_rad(-i * 24.0)
		l.append(V(-5 + cos(h) * 9.0, 15 + sin(h) * 9.0, 0))
	k.slang(l, 1.5, m, 2, 0.3)
	k.staf(V(-13.6, 18, 0), V(-12, 23, 0), 1.6, 0.4, m, 2)
	k.groep = 3
	var w := Klei.bocht([V(-16, 8, 3), V(-10, 15, 4), V(-5, 10, 5), V(3, 6, 5), V(11, 11, 5), V(9, 20, 5), V(13, 28, 5)], 4)
	k.slang(w, 3.5, P.ROZE, 2, 0.5)
	for i in k.vormen.size(): if k.vormen[i].g == 3 and i % 4 == 0: k.vormen[i].toon = 3
	var kop := V(13.6, 31, 6)
	k.groep = 4
	k.bol(kop, V(6.6, 6.2, 6.0), P.ROZE, 2)
	k.kijk(kop, -2.4, 1.0, 4)
	k.kijk(kop, 3.6, 1.0, 4)
	k.lach(kop, 0.5, -3.4, P.ROZE[5])
	return k.plaat()

static func top() -> Object:
	var k := Klei.new()
	k.maat = 0.97
	# een berg met sneeuw, en een vlaggetje op de top
	var rots := func(l: Vector3) -> Variant:
		var t := l.y + 3.0 * sin(atan2(l.z, l.x) * 5.0)
		if t > 7.0: return [P.SNEEUW, 1]
		return 1 if Ruis.vlek(l.x, l.y * 0.7 + l.z, 5.0, 4) > 0.64 else 0
	k.bus(V(2, 22, 0), 22.0, 24, 2.0, P.STEEN, 3, 1.4).verf = rots
	k.bus(V(-14, 12, 6), 12.0, 14, 1.4, P.STEEN, 2, 1.0).verf = func(l: Vector3) -> Variant: return [P.SNEEUW, 1] if l.y + 2.0 * sin(atan2(l.z, l.x) * 4.0) > 5.0 else null
	k.groep = 1
	k.staf(V(2, 42, 0), V(2, 58, 0), 1.0, 0.9, P.HOUT, 4)
	k.plank([[2, 58], [14, 54.6], [2, 51]], 0.7, R.ROOD, 2, 0.3)
	k.groep = 2
	for q: Array in [[18, 12], [-21, 15], [9, 18]]:
		k.staf(V(q[0], 0, q[1]), V(q[0], 3, q[1]), 1.0, 1.0, P.HOUT, 4)
		k.bus(V(q[0], 7, q[1]), 4.6, 3.9, 0.3, P.NAALD, 2, 0.5)
	return k.plaat()
