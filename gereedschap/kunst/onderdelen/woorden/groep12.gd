# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 12, plekjes en dingen uit de leeswoorden van Los: dak kas map weg bui kuil luik zuil buis tuin beek hol mot rook moer dop post drop zout sneeuw plas dorp wagen lied kleur.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary: return {"dak": dak, "kas": kas, "map": map, "weg": weg, "bui": bui, "kuil": kuil, "luik": luik, "zuil": zuil, "buis": buis, "tuin": tuin, "beek": beek, "hol": hol,
	"mot": mot, "rook": rook, "moer": moer, "dop": dop, "post": post, "drop": drop, "zout": zout, "sneeuw": sneeuw, "plas": plas, "dorp": dorp, "wagen": wagen, "lied": lied, "kleur": kleur}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

## Een stukje grond: aarde met gras erop. `verf(l)` kleurt de bovenkant.
static func _grond(k: Klei, verf := Callable(), b := 18.0, d := 18.0) -> void:
	k.doos(V(0, 3.4, 0), V(b, 3.4, d), P.GRAS, 2, 0.9).verf = func(l: Vector3) -> Variant:
		if l.y < 1.4: return [P.AARDE, 2 if Ruis.punt(floori((l.x + l.z) / 3.0), floori(l.y / 2.0), 2) > 0.3 else 3]
		if verf.is_valid():
			var u: Variant = verf.call(l)
			if u != null: return u
		var r := Ruis.punt(floori(l.x / 1.8), floori(l.z / 1.8), 7)
		return -1 if r < 0.16 else (1 if r > 0.86 else 0)

static func dak() -> Object:
	var k := Klei.new()
	k.draai(-36)
	k.doos(V(0, 4, 0), V(15, 4, 16), P.PLEISTER, 1, 0.4)
	k.plank([[-15, 8], [0, 23], [15, 8]], 16, P.PLEISTER, 1, 0.3)
	for s: float in [-1.0, 1.0]:
		k.groep = 1 if s < 0 else 2
		k.doos(V(s * 9.2, 16.4, 0), V(13.4, 1.6, 20), P.DAKPAN, 2, 0.7, V(0, 0, -s * 45.0)).verf = func(l: Vector3) -> int:
			var r := floori((l.x + 20.0) / 4.0)
			return 1 if fposmod(l.x + 20.0, 4.0) < 1.1 or fposmod(l.z + (2.5 if r % 2 else 0.0), 5.0) < 0.8 else 0
	k.groep = 3
	k.staf(V(0, 26.4, -20), V(0, 26.4, 20), 1.8, 1.8, P.DAKPAN, 3)
	k.groep = 4
	k.doos(V(9, 26, -8), V(3.4, 8.0, 3.4), P.BAKSTEEN, 2, 0.4).verf = func(l: Vector3) -> int: return 1 if fposmod(l.y + 20.0, 3.4) < 0.8 else 0
	k.doos(V(9, 34, -8), V(4.4, 1.3, 4.4), P.BAKSTEEN, 1, 0.5)
	# een vogeltje op de nok
	k.groep = 5
	k.bol(V(0, 31.4, 10), V(3.4, 3.2, 4.4), P.BLAUW, 3)
	k.bol(V(0, 35, 13), V(2.8, 2.7, 2.8), P.BLAUW, 2, 0.6)
	k.staf(V(0, 34.8, 15.4), V(0, 34.4, 17.4), 1.0, 0.3, R.ORANJE, 2)
	return k.plaat()

static func kas() -> Object:
	var k := Klei.new()
	k.draai(-34)
	# een kas van glas: je ziet planten staan
	var ruit := func(l: Vector3) -> Variant:
		if l.y < 3.0: return [P.BAKSTEEN, 1 if fposmod(l.x + l.z, 5.0) > 0.9 else 3]
		var u := l.x if absf(l.z) > 13.0 else l.z
		if fposmod(u + 40.0, 6.6) < 1.0 or absf(l.y - 15.4) < 0.7: return [R.WIT, 1]
		var g := Ruis.vlek(u * 1.0, l.y * 1.3, 5.0, 4)
		if l.y < 6.0 + g * 10.0: return [R.GROEN, 2 if g > 0.5 else 3]
		if Ruis.punt(floori(u / 3.0), floori(l.y / 3.0), 9) < 0.14 and l.y < 15.0: return [R.ROOD, 1]
		return [P.WATER, 1 if fposmod(u + l.y, 9.0) > 2.4 else 0]
	k.plank([[-13, 0], [-13, 18], [0, 29], [13, 18], [13, 0]], 16, P.WATER, 1, 0.3).verf = ruit
	for s: float in [-1.0, 1.0]:
		k.groep = 1 if s < 0 else 2
		k.doos(V(s * 7.2, 24, 0), V(9.6, 0.9, 17), P.WATER, 0, 0.4, V(0, 0, -s * 40.0)).verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if fposmod(l.z + 40.0, 6.6) < 1.1 or absf(l.x) > 8.6 else null
	k.groep = 3
	k.plank([[-3.6, 0], [-3.6, 15], [3.6, 15], [3.6, 0]], 0.9, R.WIT, 1, 0.3, V(0, 0, 16.4)).verf = func(l: Vector3) -> Variant: return [P.WATER, 2] if absf(l.x) < 2.6 and l.y > 1.4 and l.y < 13.8 and absf(l.y - 7.6) > 0.6 else null
	return k.plaat()

static func map() -> Object:
	var k := Klei.new()
	k.stel(V(0, 20, 0), V(-18, -26, 3))
	var b := R.ROOD
	# een map met papieren, en een elastiek
	k.plank([[-14, -17], [-14, 20], [-4, 20], [-2, 23], [9, 23], [11, 20], [16, 20], [16, -17]], 1.0, b, 3, 0.5, V(0, 0, -3.4))
	k.groep = 1
	for i in 2: k.plank([[-12.6, -16], [-12.6, 18.6 + i * 1.4], [13.6, 18.6 + i * 1.4], [13.6, -16]], 0.7, R.WIT, 1 + i, 0.2, V(i * 0.8, 0, -1.6 - i * 1.0), V(0, 0, -2.0 * i))
	k.groep = 2
	k.plank([[-15, -18], [-15, 15], [16, 15], [16, -18]], 1.2, b, 2, 0.6, V(0, 0, 1.0), V(6, 0, 0))
	k.groep = 3
	k.plank([[-8, 0], [-8, 8], [9, 8], [9, 0]], 0.5, R.WIT, 1, 0.3, V(0, 1, 2.6), V(6, 0, 0)).verf = func(l: Vector3) -> Variant: return [P.BLAUW, 2] if absf(absf(l.y - 4.0) - 1.6) < 0.5 and absf(l.x - 0.5) < 6.0 else null
	k.groep = 4
	k.staf(V(12, -18, 2.4), V(12, 15, 2.8), 0.8, 0.8, R.INKT, 3)
	return k.plaat()

static func weg() -> Object:
	var k := Klei.new()
	k.draai(-45)
	_grond(k, func(l: Vector3) -> Variant:
		if absf(l.x) < 9.4:
			if absf(l.x) > 8.4: return [R.WIT, 2]
			if absf(l.x) < 1.0 and fposmod(l.z + 3.0, 9.0) < 5.4: return [R.WIT, 1]
			return [P.STEEN, 4 if Ruis.punt(floori(l.x), floori(l.z), 3) > 0.12 else 3]
		return null)
	# een verkeersbordje zonder iets erop, en twee struikjes
	k.groep = 1
	k.staf(V(-13.4, 6, 9), V(-13.4, 25, 9), 1.0, 1.0, R.METAAL, 3)
	k.groep = 2
	k.T = k.T * Transform3D(Basis(Vector3.UP, PI / 4.0), V(-13.4, 27, 9))
	k.bus(V(0, 0, 0.8), 0.9, 6.0, 6.0, R.ROOD, 2, 0.4, V(90, 0, 0)).verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if Vector2(l.x, l.z).length() < 4.2 else null
	k.draai(-45)
	k.groep = 3
	k.bol(V(13.4, 9, -10), V(5.0, 4.6, 5.0), P.LOOF, 2).verf = R.blaadjes(3, 2.0)
	k.bol(V(13.6, 8, 2), V(3.6, 3.2, 3.6), P.LOOF, 2).verf = R.blaadjes(8, 2.0)
	return k.plaat()

static func bui() -> Object:
	var k := Klei.new()
	k.zweeft = 24.0
	for q: Array in [[-13, 8, 1, 8.0], [-4, 13, 0, 10.4], [7, 11, 1, 9.4], [16, 7.4, 1, 6.6], [0, 7, 5, 8.0], [9, 6.4, 5, 6.4], [-8, 6.4, 5, 6.8]]:
		k.bol(V(q[0], q[1], q[2]), V(q[3], q[3] * 0.92, q[3]), P.STEEN, 2, 1.4)
	k.doos(V(0, -18, 0), V(50, 20, 40), P.STEEN, 4, 0.1).weg = true
	# druppels onderweg, en spetters op de vloer
	var d := {"b": P.WATER[4], "c": P.WATER[2]}
	for q: Array in [[-14, -5], [-6, -12], [2, -6], [10, -13], [17, -6], [-11, -17], [-1, -19], [14, -20], [6, -21]]: k.pix(V(q[0], q[1], 4), [".b", ".b", "bb", "bc"], d, true)
	for q: Array in [[-12, 10], [0, 14], [11, 11]]: k.pix(V(q[0], -24, q[1]), ["b.b.b", ".bbb."], d, true)
	return k.plaat()

static func kuil() -> Object:
	var k := Klei.new()
	k.draai(-45)
	_grond(k)
	# een gat in het gras, en het zand ernaast met een schep erin
	k.bus(V(-2, 7.4, 3), 2.6, 9.4, 11.0, P.AARDE, 2, 0.4)
	k.bus(V(-2, 6.4, 3), 5.0, 7.0, 9.4, P.AARDE, 5, 0.6).weg = true
	k.groep = 1
	for q: Array in [[11, 9, -9, 7.4], [6, 8, -12, 5.4], [14, 8, -4, 5.0]]: k.bol(V(q[0], q[1], q[2]), V(q[3], q[3] * 0.72, q[3]), P.AARDE, 1, 2.0).verf = func(l: Vector3) -> int: return 1 if Ruis.punt(floori(l.x / 1.5), floori(l.y / 1.5) * 31 + floori(l.z / 1.5), 6) < 0.24 else 0
	k.groep = 2
	k.slang([V(10, 13, -8), V(12, 31, -11)], 1.3, P.HOUT, 2)
	k.staf(V(8.6, 32.4, -11), V(15.4, 32.4, -11), 1.7, 1.7, R.ROOD, 2)
	return k.plaat()

static func luik() -> Object:
	var k := Klei.new()
	k.draai(-40)
	var h := P.HOUT
	# een houten luik in de vloer, open, met een trapje naar beneden
	k.doos(V(0, 1.8, 2), V(18, 1.8, 17), P.HOUT, 3, 0.5).verf = R.planken(2, 6.4, 0)
	k.doos(V(0, 2.4, 3), V(12.4, 4, 12), P.GROT, 5, 0.2).weg = true
	k.doos(V(0, 0.3, 3), V(12.6, 0.3, 12.2), P.GROT, 5, 0.1)
	k.groep = 1
	for i in 2: k.doos(V(-2.4, 1.9 - i * 0.7, 10 - i * 7.0), V(9.4, 0.7, 2.0), h, 2 + i, 0.3)
	k.groep = 2
	k.T = k.T * Transform3D(Klei.graden(V(-64, 0, 0)), V(0, 3.6, -12))
	k.doos(V(0, 0, 13), V(13.4, 1.5, 13), h, 2, 0.6).verf = R.planken(0, 5.4, 2)
	k.groep = 3
	for z: float in [5.0, 21.0]: k.doos(V(0, -1.9, z), V(12.0, 0.9, 2.0), h, 3, 0.4)
	k.groep = 4
	k.ring(V(0, -3.0, 13.0), 3.2, 1.0, R.METAAL, 2, V(0, 0, 0))
	return k.plaat()

static func zuil() -> Object:
	var k := Klei.new()
	k.maat = 0.91
	var w := R.WIT
	k.doos(V(0, 2.4, 0), V(13, 2.4, 13), w, 2, 0.6, V(0, 45, 0))
	k.bus(V(0, 6.6, 0), 2.0, 11.4, 10.4, w, 1, 1.2)
	k.groep = 1
	k.bus(V(0, 27, 0), 19.0, 9.0, 7.6, w, 1, 0.4).verf = func(l: Vector3) -> int: return 2 if fposmod(atan2(l.z, l.x) / TAU * 14.0, 1.0) < 0.30 else 0
	k.groep = 2
	k.bus(V(0, 47, 0), 2.0, 8.6, 11.4, w, 1, 1.2)
	for s: float in [-1.0, 1.0]: k.bus(V(s * 10.4, 47, 6), 2.6, 3.4, 3.4, w, 2, 0.8, V(90, 0, 0))
	k.groep = 3
	k.doos(V(0, 51.4, 0), V(12.4, 2.0, 12.4), w, 1, 0.6, V(0, 45, 0))
	# een rankje
	k.groep = 4
	for q: Array in [[-6, 12, 7.0], [-2, 18, 8.8], [3, 23, 8.0], [6, 30, 5.4]]: k.bol(V(q[0], q[1], q[2]), V(2.4, 1.9, 1.5), R.GROEN, 2)
	k.slang([V(-7, 8, 6), V(-2, 18, 8.4), V(4, 25, 7.4), V(6.4, 33, 4.4)], 0.6, R.GROEN, 4)
	return k.plaat()

static func buis() -> Object:
	var k := Klei.new()
	k.draai(-24)
	var m := R.METAAL
	# een bocht van een waterleiding, met een moer aan elk eind en een druppel eruit
	k.slang(Klei.bocht([V(13, 42, 0), V(13, 24, 0), V(8, 14, 0), V(-4, 11, 0), V(-22, 11, 0)], 4), 6.0, m, 2, 0.6)
	for w in k.vormen: w.glans = 1.0
	var zes := func(r: float) -> Array:
		var om: Array = []
		for i in 6: om.append([cos(TAU * i / 6.0) * r, sin(TAU * i / 6.0) * r])
		return om
	k.groep = 1
	k.plank(zes.call(10.4), 3.4, R.GOUD, 3, 1.0, V(13, 37, 0), V(-90, 10, 0))
	k.groep = 2
	k.plank(zes.call(10.4), 3.4, R.GOUD, 3, 1.0, V(-16, 11, 0), V(0, 90, 0))
	k.groep = 1
	k.bus(V(13, 42, 0), 9.0, 4.6, 4.6, R.INKT, 4, 0.3).weg = true
	k.groep = 2
	k.bus(V(-24, 11, 0), 9.0, 4.6, 4.6, R.INKT, 4, 0.3, V(0, 0, 90)).weg = true
	# recht afgezaagd, en hol
	k.groep = 0
	k.doos(V(13, 64, 0), V(20, 20, 20), m, 1, 0.1).weg = true
	k.bus(V(13, 42, 0), 7.0, 4.4, 4.4, R.INKT, 4, 0.3).weg = true
	k.doos(V(-45, 11, 0), V(20, 20, 20), m, 3, 0.1).weg = true
	k.bus(V(-24, 11, 0), 6.0, 4.4, 4.4, R.INKT, 4, 0.3, V(0, 0, 90)).weg = true
	k.groep = 4
	k.bol(V(-25, 2.6, 3), V(2.8, 2.9, 2.8), P.WATER, 3, 1.0).glans = 2.0
	k.staf(V(-25, 4, 3), V(-25, 8.4, 3), 1.9, 0.3, P.WATER, 3, 1.0)
	return k.plaat()

static func tuin() -> Object:
	var k := Klei.new()
	k.draai(-45)
	_grond(k, func(l: Vector3) -> Variant:
		if absf(l.x - 2.0 - sin(l.z * 0.2) * 3.0) < 3.0: return [P.ZAND, 2]
		if l.x < -6.0 and l.z > -13.0 and l.z < 15.0: return [P.AARDE, 3 if fposmod(l.z, 4.6) < 1.4 else 2]
		return null)
	# een hekje achteraan, bloemen in het perk en een boompje
	k.groep = 1
	for i in 6: k.plank([[-1.9, 0], [-1.9, 10], [0, 12.4], [1.9, 10], [1.9, 0]], 0.7, R.WIT, 1, 0.3, V(-15 + i * 6.0, 6, -16.6))
	for y: float in [10.0, 14.6]: k.doos(V(0, y, -17.4), V(17, 0.9, 0.6), R.WIT, 2, 0.3)
	k.groep = 2
	var kl := [R.ROOD, R.GOUD, P.LILA, P.ROZE]
	for i in 6:
		var q := V(-13.6 + 6.0 * (i % 2), 6.8, -9.0 + i * 4.4)
		k.groep = 2 + i
		k.staf(q, q + V(0, 5.4, 0), 0.9, 0.9, R.GROEN, 3)
		k.bol(q + V(0, 7.4, 0), V(3.0, 2.8, 3.0), kl[i % 4], 2)
	k.groep = 9
	k.staf(V(12, 6, 3), V(12, 15, 3), 1.9, 1.6, P.HOUT, 4)
	k.groep = 10
	k.bol(V(12, 21, 3), V(7.0, 7.4, 7.0), P.LOOF, 2).verf = R.blaadjes(4, 2.0)
	return k.plaat()

static func beek() -> Object:
	var k := Klei.new()
	k.draai(-45)
	_grond(k, func(l: Vector3) -> Variant:
		var b := absf(l.x + sin(l.z * 0.19) * 4.0)
		if b < 7.4: return [P.WATER, 1 if fposmod(l.z + sin(l.x) * 2.0, 6.0) < 1.1 and absf(l.x + sin(l.z * 0.19) * 4.0 - 1.0) < 4.0 else 3]
		if b < 8.8: return [P.ZAND, 2]
		return null, 20.0, 20.0)
	# een papieren bootje dat voorbij vaart, keien, en riet achteraan
	k.groep = 1
	for q: Array in [[-5, 7.4, 14, 3.0], [10, 8, 6, 2.8]]: k.bol(V(q[0], q[1], q[2]), V(q[3], q[3] * 0.7, q[3] * 0.9), P.STEEN, 2)
	k.groep = 2
	for q: Array in [[-15, -4], [-17, -1], [-13.4, 0]]: k.staf(V(q[0], 6, q[1]), V(q[0] + 0.6, 15.4, q[1]), 1.0, 0.5, R.GROEN, 2)
	k.groep = 3
	for q: Array in [[14, 12], [17, 8], [-15, 12]]: k.bol(V(q[0], 8.6, q[1]), V(2.3, 2.0, 2.3), P.ROZE, 1)
	k.T = Transform3D.IDENTITY
	k.groep = 4
	k.plank([[-8.4, 5.4], [-5.0, 0], [5.0, 0], [8.4, 5.4], [3.0, 3.6], [0, 11.4], [-3.0, 3.6]], 2.0, R.WIT, 1, 0.6, V(0, 6.8, 0), V(0, -14, 0)).verf = func(l: Vector3) -> int: return 1 if absf(l.y - 3.4 - absf(l.x) * 0.14) < 0.5 else 0
	return k.plaat()

static func hol() -> Object:
	var k := Klei.new()
	# een heuveltje met een donker gat, en iemand die naar buiten kijkt
	k.bol(V(0, 1, -3), V(27, 25, 16), P.GRAS, 2).verf = R.blaadjes(5, 2.4)
	k.doos(V(0, -20, 0), V(50, 20, 50), P.GRAS, 4, 0.1).weg = true
	k.groep = 1
	k.bus(V(3, 9, 12), 3.4, 13.4, 13.4, P.AARDE, 2, 1.6, V(78, 0, 0))
	k.bus(V(3, 8.4, 15.4), 4.0, 10.4, 10.4, P.GROT, 5, 0.6, V(78, 0, 0)).weg = true
	k.doos(V(0, -20, 0), V(50, 20, 50), P.AARDE, 4, 0.1).weg = true
	k.bus(V(3, 8.4, 11.6), 1.0, 10.8, 10.8, P.GROT, 5, 0.3, V(78, 0, 0))
	k.doos(V(0, -20, 0), V(50, 20, 50), P.AARDE, 4, 0.1).weg = true
	var m := V(3, 9, 15)
	for s: float in [-1.0, 1.0]: k.op(m, s * 4.0 + 0.5, 0.6, [".www.", "wwXXw", "wXXoX", "wXXXX", ".www."] if s < 0 else [".www.", "wXXww", "XXoXw", "XXXXw", ".www."], {"X": Klei.OOG, "o": Color.WHITE, "w": R.GOUD[0]})
	k.op(m, 0.5, -4.6, ["rr"], {"r": P.ROZE[2]})
	# bloemetjes
	k.groep = 3
	for q: Array in [[-18, 11, 7, 0], [-10, 24, -2, 1], [21, 9, 6, 1], [8, 25.4, -3, 0]]:
		k.bol(V(q[0], q[1] + 2.0, q[2]), V(2.3, 2.1, 2.3), [P.ROZE, R.GOUD][q[3]], 2)
	return k.plaat()

static func mot() -> Object:
	var k := Klei.new()
	k.maat = 0.95
	k.zweeft = 12.0
	k.stel(V(0, 17, 0), V(-32, -8, -10))
	var b := P.PLEISTER
	# vier vleugels met een oogvlek, een pluizig lijf en veertjes op de kop
	var vleugel := func(l: Vector3) -> Variant:
		var d := Vector2(absf(l.x) - 15.0, l.y - 7.0).length()
		if d < 2.0: return [R.INKT, 2]
		if d < 4.0: return [R.ORANJE, 1]
		return 1 if fposmod(Vector2(l.x, l.y).length(), 7.0) < 1.6 else 0
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.plank(Klei.rondom([[s * 2, -2], [s * 9, -14], [s * 17, -14], [s * 18, -6], [s * 10, 0], [s * 2, 2]], 3), 0.9, b, 3, 0.5, V(0, 0, -1)).verf = vleugel
		k.groep = 2
		k.plank(Klei.rondom([[s * 2, -1], [s * 14, -3], [s * 24, 3], [s * 24, 12], [s * 13, 13], [s * 2, 6]], 3), 0.9, b, 2, 0.5).verf = vleugel
	k.groep = 3
	k.slang([V(0, -12, 2), V(0, 2, 3)], [2.4, 4.4], R.BRUIN, 1, 1.0)
	k.groep = 4
	var m := V(0, 9, 4)
	k.bol(m, V(6.4, 6.0, 5.6), b, 1)
	for s: float in [-1.0, 1.0]: k.slang([V(s * 2.0, 13, 4), V(s * 6.0, 20, 4)], [0.9, 1.9], R.BRUIN, 2)
	k.kijk(m, -2.4, 0.8, 4)
	k.kijk(m, 3.4, 0.8, 4)
	k.lach(m, 0.5, -3.4, R.BRUIN[5])
	return k.plaat()

static func rook() -> Object:
	var k := Klei.new()
	k.maat = 0.95
	k.draai(-34)
	# een schoorsteen met een dikke sliert rook
	k.doos(V(0, 9, 0), V(8.4, 9, 8.4), P.BAKSTEEN, 2, 0.4).verf = func(l: Vector3) -> int:
		var r := floori((l.y + 20.0) / 3.6)
		return 2 if fposmod(l.y + 20.0, 3.6) < 0.8 or fposmod(l.x + l.z + 40.0 + (2.8 if r % 2 else 0.0), 5.6) < 0.8 else 0
	k.doos(V(0, 19.4, 0), V(10, 1.7, 10), P.STEEN, 2, 0.6)
	k.T = Transform3D.IDENTITY
	k.groep = 1
	for q: Array in [[0, 24, 0, 4.6], [3, 30, 0, 5.8], [8, 36, 0, 7.0], [5, 43, 0, 8.0], [-4, 48, 0, 8.6], [-14, 50, 0, 7.4], [-21, 54, 0, 5.4], [-10, 56, 0, 6.0]]: k.bol(V(q[0], q[1], q[2]), Vector3.ONE * q[3], P.STEEN, 1, 2.0).los = true
	return k.plaat()

static func moer() -> Object:
	var k := Klei.new()
	k.maat = 0.90
	var m := R.METAAL
	# een zeskante moer, en een bout ernaast
	k.stel(V(-6, 9, 4), V(20, 0, -6))
	var zes: Array = []
	for i in 6: zes.append([cos(TAU * i / 6.0) * 17.0, sin(TAU * i / 6.0) * 17.0])
	k.plank(zes, 6.0, m, 2, 1.4, Vector3.ZERO, V(-90, 12, 0))
	k.vormen[-1].glans = 1.0
	k.bus(V(0, 0, 0), 9.0, 8.4, 8.4, m, 4, 0.3).weg = true
	k.vormen[-1].verf = func(l: Vector3) -> int: return 1 if fposmod(l.y, 3.0) < 1.2 else 0
	k.groep = 1
	k.stel(V(18, 6, -8), V(0, 0, -62))
	k.bus(V(0, 6, 0), 11.0, 4.6, 4.6, m, 3, 0.8).verf = func(l: Vector3) -> int: return 1 if fposmod(l.y + l.x * 0.2, 2.8) < 1.1 else 0
	k.groep = 2
	var kop: Array = []
	for i in 6: kop.append([cos(TAU * i / 6.0) * 8.6, sin(TAU * i / 6.0) * 8.6])
	k.plank(kop, 2.9, m, 2, 1.0, V(0, 19, 0), V(-90, 10, 0))
	return k.plaat()

static func dop() -> Object:
	var k := Klei.new()
	k.stel(V(0, 12, 0), V(34, -10, -8))
	var r := R.ROOD
	# een kroonkurk met een geribbelde rand en een ster
	k.bus(V(0, 1, 0), 4.0, 18.4, 15.6, r, 2, 1.8).glans = 1.0
	for i in 20:
		var h := TAU * i / 20.0
		k.bol(V(cos(h) * 18.4, -2.6, sin(h) * 18.4), V(2.3, 2.6, 2.3), r, 2, 0.5)
	k.groep = 1
	var ster: Array = []
	for i in 10:
		var d := 9.4 if i % 2 == 0 else 4.2
		ster.append([sin(TAU * i / 10.0) * d, cos(TAU * i / 10.0) * d])
	k.plank(ster, 0.6, R.GOUD, 1, 0.3, V(0, 5.2, 0), V(-90, 0, 0))
	return k.plaat()

static func post() -> Object:
	var k := Klei.new()
	var n := 0
	# drie brieven, de bovenste met een zegel
	for q: Array in [[V(-6, 14, -6), V(-14, 14, 14), P.BLAUW, 1], [V(5, 13, -2), V(-16, -8, -9), P.ROZE, 1], [V(0, 14, 5), V(-22, -6, 4), R.WIT, 1]]:
		k.stel(q[0], q[1])
		k.groep = n
		k.plank([[-19, -12], [-19, 12], [19, 12], [19, -12]], 0.9, q[2], q[3], 0.3).verf = func(l: Vector3) -> Variant:
			if absf(l.y - (1.0 + absf(l.x) * 0.58)) < 0.7 and l.y < 12.0: return 2
			if absf(l.x) > 2.0 and absf(l.y - (1.0 - (absf(l.x) - 2.0) * 0.72)) < 0.5: return 1
			return null
		n += 1
	k.groep = n
	k.bus(V(0, 1.0, 1.0), 0.8, 4.6, 4.6, R.ROOD, 2, 0.6, V(90, 0, 0)).verf = func(l: Vector3) -> int: return -1 if Vector2(l.x, l.z).length() < 2.2 else 0
	return k.plaat()

static func drop() -> Object:
	var k := Klei.new()
	var z := R.INKT
	# een dropveter in een rol, en losse dropjes
	k.stel(V(-3, 11, -2), V(46, -6, 0))
	var l: Array = []
	for i in 40:
		var h := i * 0.52
		l.append(V(cos(h) * (1.6 + i * 0.35), 0, sin(h) * (1.6 + i * 0.35)))
	k.slang(l, 2.1, z, 2, 0.0)
	k.T = Transform3D.IDENTITY
	k.groep = 1
	k.bus(V(17, 3, 12), 2.6, 6.4, 6.0, z, 3, 1.4).glans = 1.0
	k.groep = 2
	k.doos(V(6, 3.4, 20), V(5.0, 3.2, 3.8), z, 3, 1.4, V(0, 24, 0)).glans = 1.0
	k.groep = 3
	k.bol(V(-14, 3.6, 17), V(5.0, 3.6, 4.4), R.ROOD, 2).glans = 2.0
	return k.plaat()

static func zout() -> Object:
	var k := Klei.new()
	k.stel(V(0, 1, 0), V(0, -8, 0))
	# een strooibusje, met wat korrels ernaast
	k.bus(V(0, 14, 0), 14.0, 11.4, 8.6, P.WATER, 0, 1.6).verf = func(l: Vector3) -> Variant: return [R.WIT, 1 if Ruis.punt(floori(l.x / 1.5), floori(l.y / 1.5) + floori(l.z / 2.0) * 7, 3) > 0.14 else 3] if l.y < 4.4 and l.y > -12.6 else null
	k.vormen[-1].glans = 2.0
	k.groep = 1
	k.bus(V(0, 30.4, 0), 3.4, 9.2, 8.6, R.METAAL, 3, 0.9)
	k.bol(V(0, 33.6, 0), V(8.6, 6.0, 8.6), R.METAAL, 2, 0.6).glans = 1.0
	k.groep = 2
	for q: Array in [[0, 0], [-3.6, 0.6], [3.6, 0.6], [0, -3.4], [0, 3.6]]: k.pix(V(q[0], 39.4 - absf(q[0]) * 0.3 - absf(q[1]) * 0.3, q[1] + 2.0), ["X"], {"X": R.INKT[3]})
	k.T = Transform3D.IDENTITY
	k.groep = 3
	k.bol(V(18, 0.6, 9), V(6.0, 2.4, 4.4), R.WIT, 1)
	for q: Array in [[11, 14], [25, 11], [21, 15], [14, 4]]: k.bol(V(q[0], 0.6, q[1]), V(1.2, 1.0, 1.2), R.WIT, 1)
	return k.plaat()

static func sneeuw() -> Object:
	var k := Klei.new()
	var s := P.SNEEUW
	# een hoop sneeuw met twee sneeuwballen, en vlokken in de lucht
	for q: Array in [[0, 3, 0, 22, 13, 15], [-13, 2, 4, 12, 9, 11], [13, 2, 4, 12, 8, 11], [3, 9, -3, 12, 11, 11]]: k.bol(V(q[0], q[1], q[2]), V(q[3], q[4], q[5]), s, 1, 4.0)
	k.doos(V(0, -20, 0), V(60, 20, 60), s, 4, 0.1).weg = true
	k.groep = 1
	k.bol(V(-15, 6, 15), V(6.0, 5.8, 6.0), s, 1)
	k.groep = 2
	k.bol(V(-4, 5, 18), V(5.0, 4.8, 5.0), s, 1)
	var w := {"w": Color("#FFFFFF"), "b": P.SNEEUW[4]}
	for q: Array in [[-16, 33], [0, 42], [14, 35], [-7, 50], [20, 47], [8, 54], [-21, 46]]: k.pix(V(q[0], q[1], 0), [".b.b.", "bwwwb", ".www.", "bwwwb", ".b.b."], w, true)
	return k.plaat()

static func plas() -> Object:
	var k := Klei.new()
	var w := P.WATER
	# een plas met kringen, en een druppel die erin spat
	k.plank(Klei.rondom([[-25, 2], [-17, 9], [-4, 7], [6, 11], [20, 8], [26, -1], [17, -9], [4, -8], [-8, -12], [-20, -8]], 4), 0.9, w, 3, 0.8, V(0, 0.9, 2), V(-90, 0, 0)).verf = func(l: Vector3) -> int:
		var d := Vector2(l.x - 3.0, l.y).length()
		if absf(d - 6.0) < 0.9 or absf(d - 11.4) < 0.7: return -2
		return -1 if l.x + l.y > 12.0 or (l.y > 3.0 and l.x < -8.0) else 0
	k.groep = 1
	for i in 7:
		var h := TAU * i / 7.0
		k.slang([V(3 + cos(h) * 3.4, 1, 2 + sin(h) * 3.4), V(3 + cos(h) * 6.4, 8 + 2.0 * (i % 2), 2 + sin(h) * 6.4)], [1.5, 1.0], w, 2)
		k.bol(V(3 + cos(h) * 8.4, 12.4 + 3.0 * (i % 2), 2 + sin(h) * 8.4), V(1.5, 1.6, 1.5), w, 2)
	k.groep = 2
	k.bol(V(3, 22, 2), V(3.2, 3.2, 3.2), w, 3, 1.0).glans = 2.0
	k.staf(V(3, 23.6, 2), V(3, 29, 2), 2.1, 0.3, w, 3, 1.0)
	return k.plaat()

static func _huisje(k: Klei, x: float, z: float, s: float, muur: Array, dak_: Array) -> void:
	var g := k.groep
	k.groep = g + 1
	k.plank([[x - 7 * s, 6], [x - 7 * s, 15], [x, 15 + 7 * s], [x + 7 * s, 15], [x + 7 * s, 6]], 7.0 * s, muur, 1, 0.3, V(0, 0, z)).verf = func(l: Vector3) -> Variant:
		if l.z > 6.0 * s and absf(l.x - x) < 1.9 and l.y < 11.4: return [P.HOUT, 4]
		if absf(l.y - 11.4) < 1.8 and absf(l.z) < 1.9 and l.x > x + 5.0 * s: return [P.WATER, 1]
		return null
	for t: float in [-1.0, 1.0]:
		k.groep = g + 2 + int(t > 0)
		k.doos(V(x + t * 4.4 * s, 19.0 - (1.0 - s) * 3.0, z), V(6.4 * s, 1.0, 8.6 * s), dak_, 2, 0.4, V(0, 0, -t * 45.0)).verf = func(l: Vector3) -> int: return 1 if fposmod(l.x + 20.0, 3.0) < 0.9 else 0

static func dorp() -> Object:
	var k := Klei.new()
	k.draai(-45)
	_grond(k, func(l: Vector3) -> Variant: return [P.ZAND, 2] if absf(l.x - l.z * 0.3) < 2.9 or absf(l.z - 3.0) < 2.4 else null, 20.0, 20.0)
	# een kerkje met een spitse toren, en drie huisjes
	k.groep = 1
	k.doos(V(-10, 17, -11), V(4.4, 11, 4.4), P.PLEISTER, 1, 0.3).verf = func(l: Vector3) -> Variant: return [P.GROT, 4] if absf(l.y - 6.0) < 2.2 and (absf(l.x) < 1.4 or absf(l.z) < 1.4) else null
	k.groep = 2
	k.bus(V(-10, 34, -11), 6.4, 6.0, 0.4, P.BLAUW, 3, 0.4)
	k.bol(V(-10, 41, -11), V(1.2, 1.2, 1.2), R.GOUD, 2)
	k.groep = 10
	_huisje(k, 9, -11, 0.86, P.PLEISTER, P.DAKPAN)
	k.groep = 20
	_huisje(k, -11, 12, 0.86, P.MINT, P.DAKPAN)
	k.groep = 30
	_huisje(k, 10, 12, 0.86, P.ROZE, P.LILA)
	k.groep = 40
	for q: Array in [[17, 1], [-17, 2]]:
		k.staf(V(q[0], 6, q[1]), V(q[0], 9, q[1]), 1.0, 1.0, P.HOUT, 4)
		k.bol(V(q[0], 12.4, q[1]), V(3.4, 3.8, 3.4), P.LOOF, 2)
	return k.plaat()

static func wagen() -> Object:
	var k := Klei.new()
	k.maat = 0.95
	k.draai(-28)
	var r := R.ROOD
	# een bonte woonwagen met een rond dak
	for x: float in [-13.0, 13.0]:
		k.groep = 1
		k.ring(V(x, 7.6, -10.4), 6.0, 1.5, P.HOUT, 4, V(90, 0, 0))
	k.groep = 2
	k.doos(V(0, 20, 0), V(20, 10, 10), r, 2, 0.8).verf = func(l: Vector3) -> Variant:
		if absf(l.z) > 9.0:
			for x: float in [-9.0, 9.0]:
				if absf(l.x - x) < 5.0 and absf(l.y - 1.0) < 4.6: return [P.WATER, 1] if absf(l.x - x) < 3.6 and absf(l.y - 1.0) < 3.2 and absf(l.x - x) > 0.5 else [R.GOUD, 1]
		elif l.x > 19.0 and absf(l.z) < 4.4 and l.y < 6.0: return [R.GOUD, 1] if absf(l.z) > 3.2 or l.y > 4.8 else [P.MINT, 3]
		return 1 if fposmod(l.y + 20.0, 4.0) < 0.8 else 0
	k.groep = 3
	k.bol(V(0, 29, 0), V(23, 8.4, 12.4), P.MINT, 2)
	k.doos(V(0, 18.6, 0), V(40, 10.4, 40), P.MINT, 3, 0.1).weg = true
	k.groep = 4
	k.bus(V(-10, 39, -3), 4.0, 2.0, 2.0, R.INKT, 3, 0.4)
	k.bus(V(-10, 43, -3), 0.9, 3.2, 2.0, R.INKT, 2, 0.4)
	for x: float in [-13.0, 13.0]:
		k.groep = 5 if x < 0 else 6
		k.ring(V(x, 7.6, 11.4), 6.0, 1.6, P.HOUT, 3, V(90, 0, 0))
		for i in 3: k.staf(V(x + cos(PI * i / 3.0) * 6, 7.6 + sin(PI * i / 3.0) * 6, 11.4), V(x - cos(PI * i / 3.0) * 6, 7.6 - sin(PI * i / 3.0) * 6, 11.4), 0.8, 0.8, P.HOUT, 2)
		k.bus(V(x, 7.6, 12.2), 1.2, 1.9, 1.9, R.GOUD, 2, 0.5, V(90, 0, 0))
	k.groep = 7
	k.doos(V(0, 9.4, 0), V(20.6, 1.2, 9.4), P.HOUT, 4, 0.5)
	return k.plaat()

static func lied() -> Object:
	var k := Klei.new()
	k.maat = 0.97
	k.zweeft = 7.0
	# noten die omhoog dansen
	var n := 0
	for q: Array in [[-13, 8, 0, P.BLAUW, 0], [8, 16, 0, R.ROOD, 1], [-9, 34, -2, R.GOUD, 2]]:
		k.groep = n
		n += 1
		k.stel(V(q[0], q[1], q[2]), V(-16, -8, -8 + 10 * (n % 2)))
		k.bol(V(0, 0, 0), V(5.0, 3.9, 3.0), q[3], 3, 0.0, V(0, 0, 22))
		k.staf(V(4.0, 1, 0), V(4.6, 19, 0), 1.1, 1.1, q[3], 3)
		if q[4] == 1:
			k.bol(V(15, 2, 0), V(5.0, 3.9, 3.0), q[3], 3, 0.0, V(0, 0, 22))
			k.staf(V(19.0, 3, 0), V(19.6, 22, 0), 1.1, 1.1, q[3], 3)
			k.slang([V(4.4, 19, 0), V(19.8, 22, 0)], 2.1, q[3], 3)
		else: k.slang(Klei.bocht([V(4.6, 19, 0), V(8.4, 15, 0), V(10.4, 9.4, 0)], 3), [1.9, 1.8, 1.7, 1.6, 1.4, 1.0, 0.6], q[3], 3, 0.3)
	return k.plaat()

static func kleur() -> Object:
	var k := Klei.new()
	k.stel(V(0, 14, 0), V(44, -8, 0))
	# een palet met klodders verf en een kwastje
	k.plank(Klei.rondom([[-22, 3], [-16, 15], [0, 18.6], [16, 14], [23, 2], [17, -9], [8, -8.4], [4, -13], [-4, -17.4], [-16, -12]], 4), 1.5, P.HOUT, 1, 1.0, Vector3.ZERO, V(-90, 0, 0))
	k.bus(V(3, 0, 1), 6, 3.0, 3.0, P.HOUT, 4, 0.3).weg = true
	var n := 1
	for q: Array in [[-14, -6, R.ROOD], [-5, -12, R.GOUD], [6, -12, R.GROEN], [15, -5, P.BLAUW], [-14, 5, P.LILA], [-7, 11, P.ROZE]]:
		k.groep = n
		n += 1
		k.bol(V(q[0], 1.8, q[1]), V(4.2, 2.2, 3.8), q[2], 2).glans = 2.0
	k.groep = n
	k.slang([V(8, 2.6, 6), V(20, 9, 14)], [1.3, 1.1], R.ORANJE, 3)
	k.slang([V(1.4, 2.2, 1.6), V(5.6, 2.4, 4.4)], [0.4, 1.7], P.BLAUW, 3)
	k.staf(V(5.6, 2.4, 4.4), V(8.4, 2.8, 6.2), 1.6, 1.5, R.METAAL, 2)
	return k.plaat()
