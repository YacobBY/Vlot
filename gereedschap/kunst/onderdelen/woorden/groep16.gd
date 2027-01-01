# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 16, woorden van twee tot vijf stukken (voor de stapstenen van Hup): helikopter vliegtuig paddenstoel zonnebloem sneeuwpop tandenborstel kussen regenboog piano camera horloge
## rugzak pizza komkommer aardappel paprika kasteel boerderij vuurtoren motor lieveheersbeestje dinosaurus verrekijker microfoon.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary: return {"helikopter": helikopter, "vliegtuig": vliegtuig, "paddenstoel": paddenstoel, "zonnebloem": zonnebloem, "sneeuwpop": sneeuwpop,
	"tandenborstel": tandenborstel, "kussen": kussen, "regenboog": regenboog, "piano": piano, "camera": camera, "horloge": horloge, "rugzak": rugzak, "pizza": pizza, "komkommer": komkommer,
	"aardappel": aardappel, "paprika": paprika, "kasteel": kasteel, "boerderij": boerderij, "vuurtoren": vuurtoren, "motor": motor, "lieveheersbeestje": lieveheersbeestje,
	"dinosaurus": dinosaurus, "verrekijker": verrekijker, "microfoon": microfoon}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

static func helikopter() -> Object:
	var k := Klei.new()
	k.maat = 0.82
	k.zweeft = 9.0
	k.draai(-26)
	var g := R.GOUD
	# lijf met een grote ruit, een staart, en de wieken
	k.groep = 1
	k.slang([V(-8, 18, 0), V(-24, 21, 0), V(-30, 24, 0)], [5.0, 2.6, 2.0], g, 3, 2.0)
	k.plank([[-34, 30], [-28, 30], [-26, 21], [-31, 21]], 0.9, R.ROOD, 2, 0.5)
	k.groep = 2
	k.bol(V(4, 16, 0), V(16, 12.4, 11), g, 2).verf = func(l: Vector3) -> Variant:
		if l.x > 1.6 and l.y > -3.0: return [P.WATER, 1 if fposmod(l.y + l.z + l.x, 8.0) > 2.4 else 0]
		if l.x > 0.0 and l.y > -4.6: return [g, 4]
		return [R.ROOD, 2] if absf(l.y + 5.0) < 1.2 else null
	k.groep = 3
	for z: float in [-7.0, 7.4]:
		k.groep = 1 if z < 0 else 3
		k.slang([V(-9, 2, z), V(15, 2, z), V(19, 4, z)], 1.2, R.METAAL, 4)
		for x: float in [-3.0, 9.0]: k.staf(V(x, 2, z), V(x, 7, z * 0.7), 0.9, 0.9, R.METAAL, 4)
	k.groep = 4
	k.staf(V(2, 27, 0), V(2, 33, 0), 1.6, 1.3, R.METAAL, 4)
	k.groep = 5
	for h: float in [0.15, 1.72]:
		var w := V(cos(h), 0, sin(h))
		k.T = Transform3D(Basis(Vector3.UP, deg_to_rad(-26)), Vector3.ZERO) * Transform3D(Basis(Vector3.UP, h), V(2, 34, 0))
		k.doos(V(0, 0, 0), V(28, 0.7, 1.9), R.METAAL, 2, 0.4)
	k.draai(-26)
	k.bol(V(2, 35, 0), V(2.6, 1.8, 2.6), R.ROOD, 2)
	k.groep = 6
	for h: float in [0.6, 2.2]: k.staf(V(-31 + cos(h) * 5.0, 25 + sin(h) * 5.0, 1.8), V(-31 - cos(h) * 5.0, 25 - sin(h) * 5.0, 1.8), 0.9, 0.9, R.METAAL, 2)
	return k.plaat()

static func vliegtuig() -> Object:
	var k := Klei.new()
	k.maat = 0.89
	k.zweeft = 14.0
	k.stel(V(0, 14, 0), V(-8, -30, 12))
	var w := R.WIT
	# vleugels, romp met raampjes, en een rode staart
	k.groep = 1
	k.plank([[3, 0], [-9, 29], [-14, 29], [-9, 0]], 1.1, w, 3, 0.6, V(4, 0, -4), V(-90, 0, 0))
	k.groep = 3
	k.slang([V(-27, 2, 0), V(-14, 0, 0), V(14, 0, 0), V(25, -1.4, 0)], [3.0, 7.0, 7.4, 4.0], w, 1, 1.0)
	k.vormen[-1].glans = 1.0
	k.groep = 4
	k.plank([[-20, 4], [-30, 17], [-24, 17], [-11, 5]], 1.3, R.ROOD, 2, 0.6)
	for z: float in [-1.0, 1.0]: k.plank([[-20, z * 2], [-28, z * 12], [-24, z * 12], [-15, z * 2]], 0.9, R.ROOD, 2, 0.5, V(0, 2, 0), V(-90, 0, 0))
	k.groep = 5
	k.plank([[4, 0], [-9, -29], [-14, -29], [-9, 0]], 1.3, w, 2, 0.6, V(4, -2.4, 5), V(-90, 0, 0)).verf = func(l: Vector3) -> Variant: return [R.ROOD, 2] if l.y < -24.0 else null
	k.groep = 6
	k.bus(V(0, -6, 15), 5.0, 2.9, 3.3, P.BLAUW, 3, 1.0, V(0, 0, -90))
	for i in 6: k.pix(V(-13 + i * 5.4, 1.8, 7.0), ["XX", "XX"], {"X": P.BLAUW[3]})
	k.pix(V(22.6, 1.6, 4.0), ["XXX", "XXX"], {"X": P.BLAUW[4]})
	return k.plaat()

static func paddenstoel() -> Object:
	var k := Klei.new()
	# een rode paddenstoel met witte stippen, en een kleintje
	k.bus(V(-3, 11, 0), 11.0, 7.4, 5.6, R.WIT, 1, 2.0)
	k.ring(V(-3, 17, 0), 6.4, 1.6, R.WIT, 2)
	k.groep = 1
	k.bol(V(-3, 22, 0), V(21, 18, 19), R.ROOD, 2).verf = func(l: Vector3) -> Variant:
		var n := (l / Vector3(21, 18, 19)).normalized()
		for q: Vector3 in [Vector3(0.1, 0.9, 0.5), Vector3(-0.6, 0.6, 0.6), Vector3(0.7, 0.5, 0.6), Vector3(0.1, 0.35, 1.0), Vector3(-0.95, 0.35, 0.1), Vector3(0.6, 0.9, -0.2), Vector3(-0.35, 0.95, -0.2), Vector3(0.98, 0.25, 0.0), Vector3(-0.55, 0.15, 0.9), Vector3(0.65, 0.10, 0.85)]:
			if n.dot(q.normalized()) > 0.978: return [R.WIT, 1]
		return null
	k.vormen[-1].glans = 1.0
	k.doos(V(-3, 9.4, 0), V(40, 10, 40), R.WIT, 3, 0.1).weg = true
	k.groep = 2
	k.bus(V(18, 4, 12), 4.0, 3.0, 2.4, R.WIT, 1, 1.0)
	k.groep = 3
	k.bol(V(18, 8, 12), V(7.4, 6.4, 7.0), R.ROOD, 2)
	k.doos(V(18, 2.4, 12), V(10, 5, 10), R.WIT, 3, 0.1).weg = true
	for q: Array in [[16, 13, 15], [20.6, 12, 15], [18, 10.4, 18.4]]: k.pix(V(q[0], q[1], q[2]), ["ww", "ww"], {"w": R.WIT[1]})
	k.groep = 4
	for q: Array in [[-13, 8], [9, 9], [-8, 12]]: R.blad(k, V(q[0] * 0.9, 0, q[1]), V(q[0] * 1.2, 9, q[1] + 1), 2.6, R.GROEN, 2, V(0, 0, 1))
	return k.plaat()

static func zonnebloem() -> Object:
	var k := Klei.new()
	k.maat = 0.94
	k.slang(Klei.bocht([V(-2, 0, 0), V(1, 14, 0), V(0, 34, -2)], 3), 1.9, R.GROEN, 4)
	k.groep = 1
	R.blad(k, V(0, 11, 1), V(17, 19, 4), 10.0, R.GROEN, 2, V(-0.2, 0.55, 0.85))
	k.groep = 2
	R.blad(k, V(-1, 7, 1), V(-17, 14, 5), 10.0, R.GROEN, 3, V(0.2, 0.55, 0.85))
	k.stel(V(0, 43, 1), V(-22, -8, 0))
	for rij in 2: for i in 14:
		k.groep = 3 + rij * 2 + i % 2
		var h := TAU * (i + 0.5 * rij) / 14.0
		k.bol(V(cos(h) * (15.4 - rij * 1.6), sin(h) * (15.4 - rij * 1.6), -1.0 + rij * 1.2), V(6.4, 2.6, 1.5), R.GOUD, 2 - rij, 0.0, V(0, 0, rad_to_deg(h)))
	k.groep = 9
	k.bol(V(0, 0, 1.0), V(10.4, 10.4, 4.0), R.BRUIN, 4).verf = func(l: Vector3) -> int: return -1 if posmod(floori(l.x / 1.8) + floori(l.y / 1.8), 2) == 0 else (1 if Vector2(l.x, l.y).length() < 4.4 else 0)
	return k.plaat()

static func sneeuwpop() -> Object:
	var k := Klei.new()
	k.maat = 0.84
	var s := P.SNEEUW
	k.groep = 1
	k.bol(V(0, 13, 0), V(16, 14, 15), s, 1)
	k.bol(V(0, 30, 0), V(11.4, 10, 10.6), s, 1, 1.6)
	k.groep = 2
	for q: Array in [[V(-10, 31, 1), V(-22, 38, 3), V(-26, 43, 3)], [V(10, 31, 1), V(21, 36, 3), V(27, 34, 4)]]:
		k.slang(q, [1.2, 1.0, 0.7], P.HOUT, 5)
		k.staf(q[1], q[1] + V(signf(q[1].x) * 2.0, -4.0, 1), 0.9, 0.6, P.HOUT, 5)
	# een das en een emmertje als hoed
	k.groep = 3
	k.ring(V(0, 37.4, 0.6), 7.6, 2.6, P.LILA, 3)
	k.slang([V(5, 36, 7), V(7, 27, 12)], [2.6, 2.6], P.LILA, 3)
	k.groep = 4
	var m := V(0, 45, 0)
	k.bol(m, V(9.4, 8.6, 9.0), s, 1)
	k.groep = 5
	k.bus(V(-1, 55.4, -1), 4.0, 7.6, 5.4, P.BLAUW, 3, 0.8, V(0, 0, 8))
	k.bus(V(-1.4, 51.8, -1), 0.9, 8.6, 8.6, P.BLAUW, 2, 0.5, V(0, 0, 8))
	k.groep = 6
	k.staf(V(1, 44.4, 8.6), V(9, 43, 14), 2.0, 0.5, R.ORANJE, 2)
	for x: float in [-3.4, 4.0]: k.op(m, x + 0.5, 1.6, ["XX", "XX"], {"X": R.INKT[4]})
	for q: Array in [[-3.6, -4.2], [-1.2, -5.2], [1.8, -5.2], [4.2, -4.2]]: k.op(m, q[0] + 0.5, q[1], ["X"], {"X": R.INKT[4]})
	for y: float in [31.0, 25.0]: k.op(V(0, y, 9), 0.5, 0.0, ["XX", "XX"], {"X": R.INKT[3]})
	return k.plaat()

static func tandenborstel() -> Object:
	var k := Klei.new()
	k.stel(V(0, 17, 0), V(-32, 0, 34))
	var b := P.MINT
	k.slang([V(-28, 0, 0), V(-10, 0, 0), V(10, 0, 0), V(25, 0, 0)], [2.6, 3.0, 1.9, 2.4], b, 2, 1.0)
	k.vormen[0].glans = 1.0
	k.vlek(V(-14, 0, 2), V(7.4, 1.2, 4), R.WIT, 1)
	k.groep = 1
	for i in 5: k.doos(V(12.6 + i * 3.0, 4.4, 0), V(1.3, 3.2, 2.2), R.WIT if i % 2 == 0 else P.BLAUW, 1 if i % 2 == 0 else 2, 0.5)
	# een toef tandpasta
	k.groep = 2
	k.slang(Klei.bocht([V(12, 9, 0), V(17, 9.4, 0), V(22, 9, 0), V(25, 11, 0)], 3), [2.4, 2.6, 2.6, 2.6, 2.5, 2.4, 2.2, 1.6, 1.0, 0.5], R.WIT, 1, 0.5)
	for i in k.vormen.size(): if k.vormen[i].g == 2 and i % 3 == 0: k.vormen[i].rij = R.ROOD
	return k.plaat()

static func kussen() -> Object:
	var k := Klei.new()
	k.maat = 0.92
	k.stel(V(0, 14, 0), V(-48, -8, 10))
	var b := P.LILA
	# een dik kussen met kwastjes op de hoeken
	k.groep = 1
	k.plank(Klei.rondom([[-20, -15], [0, -13], [20, -15], [18, 0], [20, 15], [0, 13], [-20, 15], [-18, 0]], 3), 7.0, b, 2, 6.4).verf = func(l: Vector3) -> Variant:
		var u := Vector2(fposmod(l.x + 4.5, 9.0) - 4.5, fposmod(l.y + (4.5 if posmod(floori((l.x + 4.5) / 9.0), 2) == 0 else 0.0), 9.0) - 4.5)
		return [R.GOUD, 1] if u.length() < 1.7 else null
	k.bol(V(0, 0, 4), V(12, 9, 5.6), b, 2, 3.0)
	k.vormen[-1].verf = k.vormen[0].verf
	k.groep = 2
	for s: float in [-1.0, 1.0]: for y: float in [-1.0, 1.0]:
		k.bol(V(s * 20.4, y * 15.4, 0), V(2.0, 2.0, 2.0), R.GOUD, 2)
		k.staf(V(s * 21, y * 16, 0), V(s * 25, y * 19, 1), 1.0, 2.2, R.GOUD, 2)
	return k.plaat()

static func regenboog() -> Object:
	var k := Klei.new()
	k.maat = 0.95
	k.zweeft = 4.0
	k.stel(V(0, 8, 0), V(-10, -6, 0))
	# zes banen, met een wolkje aan elk eind
	var kl := [[R.ROOD, 2], [R.ORANJE, 2], [R.GOUD, 1], [R.GROEN, 2], [P.BLAUW, 2], [P.LILA, 3]]
	var om: Array = []
	for i in 25: om.append([cos(PI * i / 24.0) * 27.0, sin(PI * i / 24.0) * 33.0])
	for i in 17: om.append([-cos(PI * i / 16.0) * 11.4, sin(PI * i / 16.0) * 15.0])
	k.groep = 1
	k.plank(om, 2.2, R.ROOD, 2, 0.8).verf = func(l: Vector3) -> Variant:
		var t := clampf((Vector2(l.x / 27.0, l.y / 33.0).length() - 0.43) / 0.57, 0.0, 0.999)
		return kl[5 - int(t * 6.0)]
	k.T = Transform3D.IDENTITY
	for s: float in [-1.0, 1.0]:
		k.groep = 2
		for q: Array in [[17, 7, 3, 7.0], [24, 6, 2, 6.0], [12, 5, 4, 5.4], [19, 4, 7, 6.0]]: k.bol(V(s * q[0], q[1], q[2]), V(q[3], q[3] * 0.84, q[3]), P.SNEEUW, 1, 1.4)
	return k.plaat()

static func piano() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	k.draai(-28)
	var h := R.BRUIN
	# een piano met witte en zwarte toetsen
	k.doos(V(0, 20, -5), V(21, 20, 6), h, 3, 0.8)
	k.groep = 1
	k.doos(V(0, 41, -5), V(22, 1.4, 7.4), h, 2, 0.8)
	k.groep = 2
	k.doos(V(0, 16.4, 7), V(20.4, 2.6, 7.4), h, 2, 0.8)
	k.groep = 3
	k.doos(V(0, 19.4, 8), V(18.4, 0.8, 5.4), R.WIT, 1, 0.3).verf = func(l: Vector3) -> int: return 3 if fposmod(l.x + 18.4, 3.7) < 0.7 else 0
	k.groep = 4
	for i in 9: if not i in [2, 6]: k.doos(V(-14.7 + i * 3.7, 20.8, 6), V(0.9, 0.8, 3.2), R.INKT, 4, 0.2)
	k.groep = 5
	for x: float in [-18.6, 18.6]: k.staf(V(x, 0.6, 12), V(x, 14, 12), 1.5, 1.8, h, 2)
	# een blad muziek, met streepjes
	k.groep = 6
	k.plank([[-8, 0], [-8, 12], [8, 12], [8, 0]], 0.5, R.WIT, 1, 0.2, V(0, 23, 2), V(-12, 0, 0)).verf = func(l: Vector3) -> Variant: return [P.STEEN, 3] if fposmod(l.y, 3.0) < 0.9 and absf(l.x) < 6.4 and l.y > 1.4 and l.y < 11.0 else null
	return k.plaat()

static func camera() -> Object:
	var k := Klei.new()
	k.draai(-24)
	k.doos(V(0, 14, 0), V(19, 12.4, 7.4), R.INKT, 2, 2.4).verf = func(l: Vector3) -> Variant: return [R.METAAL, 1] if l.y > 6.4 else null
	k.doos(V(-2, 28, 0), V(7.4, 3.0, 5.4), R.METAAL, 2, 1.2)
	k.groep = 1
	k.bus(V(-1, 13, 9), 4.0, 9.6, 9.0, R.METAAL, 3, 1.0, V(90, 0, 0))
	k.groep = 2
	k.bus(V(-1, 13, 13), 1.4, 7.4, 7.0, R.INKT, 4, 0.6, V(90, 0, 0))
	k.groep = 3
	k.bol(V(-1, 13, 14.0), V(5.0, 5.0, 2.0), P.BLAUW, 4).glans = 2.0
	k.groep = 4
	k.bus(V(12, 27.4, 0), 1.3, 3.0, 2.6, R.ROOD, 2, 0.6)
	k.doos(V(12.6, 21, 7.4), V(3.4, 2.0, 0.9), R.GOUD, 1, 0.5)
	# een riempje
	k.groep = 5
	k.slang(Klei.bocht([V(-18, 24, 0), V(-25, 20, 6), V(-24, 8, 11), V(-16, 2, 14), V(-9, 1.4, 17)], 4), 1.3, R.BRUIN, 3, 0.2)
	return k.plaat()

static func horloge() -> Object:
	var k := Klei.new()
	k.stel(V(0, 23, 0), V(-28, -12, 14))
	# een polshorloge: bandje, kast en wijzers
	k.groep = 1
	k.plank(Klei.rondom([[-6.4, 8], [-6, 26], [6, 26], [6.4, 8]], 2), 1.6, R.ROOD, 2, 1.0)
	k.plank(Klei.rondom([[-6.4, -8], [-6, -24], [0, -28], [6, -24], [6.4, -8]], 2), 1.6, R.ROOD, 2, 1.0).verf = func(l: Vector3) -> Variant: return [R.ROOD, 4] if absf(l.x) < 0.9 and fposmod(l.y, 4.4) < 1.6 and l.y < -13.0 else null
	k.groep = 2
	k.doos(V(0, 26, 1), V(7.4, 2.9, 1.5), R.GOUD, 2, 1.0)
	k.groep = 3
	k.bus(V(0, 0, 1), 3.4, 14, 13.4, R.GOUD, 2, 1.4, V(90, 0, 0)).glans = 1.0
	k.staf(V(13, 0, 1), V(16.4, 0, 1), 1.9, 1.9, R.GOUD, 3)
	k.groep = 4
	k.bus(V(0, 0, 4.0), 0.9, 10.6, 10.6, R.WIT, 1, 0.3, V(90, 0, 0)).verf = func(l: Vector3) -> Variant:
		var d := Vector2(l.x, l.z).length()
		var h := fposmod(atan2(l.z, l.x) / TAU * 12.0 + 0.5, 1.0) - 0.5
		return [R.INKT, 2] if d > 7.4 and d < 9.6 and absf(h) * d * TAU / 12.0 < 0.9 else null
	k.groep = 5
	k.staf(V(0, 0, 5.4), V(-4.0, 3.4, 5.4), 1.0, 0.9, R.INKT, 3)
	k.staf(V(0, 0, 5.6), V(2.0, 7.0, 5.6), 0.9, 0.8, R.INKT, 3)
	return k.plaat()

static func rugzak() -> Object:
	var k := Klei.new()
	k.draai(-22)
	var b := P.BLAUW
	# een schooltas met een voorvak en een lus
	k.groep = 1
	for s: float in [-1.0, 1.0]: k.slang(Klei.bocht([V(s * 9, 36, -7), V(s * 15, 28, -12), V(s * 14, 12, -11), V(s * 11, 4, -7)], 3), 2.0, R.BRUIN, 3, 0.3)
	k.slang(Klei.bocht([V(-4, 40, -2), V(-4, 46, -2), V(4, 46, -2), V(4, 40, -2)], 3), 1.5, R.BRUIN, 3, 0.3)
	k.groep = 2
	k.doos(V(0, 20, 0), V(15, 20, 9), b, 2, 7.0)
	k.groep = 3
	k.bol(V(0, 30, 2), V(15.4, 11, 9.4), b, 3)
	k.doos(V(0, 15, 2), V(30, 9, 30), b, 3, 0.1).weg = true
	k.groep = 4
	k.doos(V(0, 12, 9.6), V(10.6, 8.4, 3.6), R.GOUD, 2, 2.8).verf = func(l: Vector3) -> Variant: return [R.GOUD, 4] if absf(l.y - 4.0) < 0.6 else null
	k.groep = 5
	k.doos(V(0, 23.6, 11.4), V(1.7, 4.4, 0.9), R.BRUIN, 3, 0.5)
	k.doos(V(0, 20.4, 12.2), V(2.5, 2.1, 0.8), R.METAAL, 2, 0.5)
	return k.plaat()

static func pizza() -> Object:
	var k := Klei.new()
	k.stel(V(0, 12, 0), V(30, -10, 0))
	# een punt is er al uit
	k.bus(V(0, 0, 0), 2.4, 23, 23, R.ORANJE, 3, 1.8)
	for i in 20: k.bol(V(cos(TAU * i / 20.0) * 21.4, 2.0, sin(TAU * i / 20.0) * 21.4), V(3.6, 2.5, 3.6), R.ORANJE, 2, 1.4)
	k.groep = 1
	k.bus(V(0, 2.0, 0), 1.4, 19.4, 19.4, R.GOUD, 1, 0.5).verf = func(l: Vector3) -> Variant: return [R.ROOD, 1] if Ruis.vlek(l.x, l.z, 5.0, 8) > 0.66 or Vector2(l.x, l.z).length() > 18.0 else null
	k.groep = 2
	for q: Array in [[-9, -9], [3, -13], [-14, 2], [-4, 2], [-7, 13], [6, 15], [11, -6.4]]: k.bus(V(q[0], 4.0, q[1]), 0.9, 4.0, 3.8, R.ROOD, 2, 0.5).verf = func(l: Vector3) -> Variant:          # schijfjes tomaat
			var d := Vector2(l.x, l.z).length()
			return [R.ROOD, 0] if d < 2.9 and absf(l.x) > 0.5 and absf(l.z) > 0.5 else null
	k.groep = 3
	for q: Array in [[-2, -6], [-10, 7], [3, 7], [14, -12], [-17, -5]]: k.bol(V(q[0], 4.2, q[1]), V(2.4, 1.0, 1.6), R.GROEN, 3, 0.0, V(0, q[0] * 20.0, 0))
	for g in [0, 1, 2, 3]:
		k.groep = g
		k.plank([[1, -0.6], [30, 4], [24, -24]], 9, R.GOUD, 1, 0.1, V(0, 0, 0), V(-90, 0, 0)).weg = true
	return k.plaat()

static func komkommer() -> Object:
	var k := Klei.new()
	k.stel(V(-4, 9, -2), V(0, 20, 14))
	var g := R.GROEN
	k.slang(Klei.bocht([V(-24, 0, 0), V(-8, 2, 0), V(8, 2, 0), V(20, 0, 0)], 3), [3.0, 5.6, 6.6, 7.0, 7.2, 7.2, 7.2, 7.1, 7.0, 6.8], g, 4, 0.6)
	for w in k.vormen: w.verf = func(l: Vector3) -> int: return -2 if Ruis.punt(floori(l.x / 2.0), floori(l.y / 1.6) * 7 + floori(l.z / 2.0), 4) < 0.07 else (-1 if absf(fposmod(l.y * 0.9 + l.z * 0.6, 4.4) - 2.0) < 0.5 else 0)
	k.doos(V(30, 0, 0), V(10.4, 20, 20), P.WEI, 0, 0.1).weg = true
	k.vormen[-1].verf = func(l: Vector3) -> Variant: return [g, 2] if Vector2(l.y - 0.0, l.z).length() > 5.9 else ([P.WEI, 1] if Vector2(l.y, l.z).length() < 2.6 else [P.WEI, 0])
	# twee plakjes ervoor
	var n := 1
	for q: Array in [[16, 11, 15], [23, 9, 9]]:
		k.groep = n
		n += 1
		k.stel(V(q[0], 2.0 + n * 0.6, q[1]), V(28, 0, -6))
		k.bus(Vector3.ZERO, 1.2, 7.0, 7.0, g, 4, 0.5).verf = func(l: Vector3) -> Variant:
			var d := Vector2(l.x, l.z).length()
			if d > 5.9: return null
			return [R.WIT, 1] if d > 2.4 and d < 3.8 and fposmod(atan2(l.z, l.x) * 1.6, 1.0) < 0.4 else [P.WEI, 0]
	return k.plaat()

static func aardappel() -> Object:
	var k := Klei.new()
	var z := P.ZAND
	var pok := func(l: Vector3) -> int: return 1 if Ruis.punt(floori(l.x / 2.0), floori(l.y / 1.8) * 7 + floori(l.z / 2.0), 6) < 0.08 else 0
	# een grote en een kleine aardappel
	k.stel(V(-5, 12.4, -3), V(0, 14, 10))
	k.bol(V(0, 0, 0), V(18, 12.4, 13), z, 3).verf = pok
	k.bol(V(-8, -1, 2), V(10, 10.4, 10), z, 3, 3.0).verf = pok
	k.vormen[0].glans = 1.0
	for q: Array in [[-6, 3, 11, 1.7], [6, -2, 12, 1.5], [2, 7, 9, 1.4]]: k.vlek(V(q[0], q[1], q[2]), V(q[3] * 1.5, q[3] * 0.7, 3), z, 5)
	k.groep = 1
	k.stel(V(15, 7.4, 11), V(0, -20, -8))
	k.bol(V(0, 0, 0), V(10.4, 7.6, 7.6), z, 2).verf = pok
	k.vlek(V(1, 1, 7), V(2.0, 1.0, 3), z, 5)
	return k.plaat()

static func paprika() -> Object:
	var k := Klei.new()
	var r := R.ROOD
	for i in 4:
		var h := TAU * i / 4.0 + 0.5
		k.bol(V(cos(h) * 6.6, 17, sin(h) * 6.6), V(9.6, 16.4, 9.6), r, 2, 2.4)
	for v in k.vormen: v.glans = 2.0
	k.bol(V(0, 35, 0), V(6.4, 4.0, 6.4), r, 4).weg = true
	k.groep = 1
	for i in 5: k.bol(V(cos(TAU * i / 5.0) * 4.4, 32.4, sin(TAU * i / 5.0) * 4.4), V(4.0, 1.7, 4.0), R.GROEN, 3, 1.0)
	k.groep = 2
	k.slang([V(0, 32, 0), V(0.6, 38, 0), V(4.6, 42, 0)], [2.6, 2.2, 2.6], R.GROEN, 3, 0.6)
	return k.plaat()

static func kasteel() -> Object:
	var k := Klei.new()
	k.maat = 0.90
	k.draai(-34)
	var s := P.ROTS
	var steen := func(l: Vector3) -> int:
		var r := floori((l.y + 40.0) / 4.0)
		return 1 if fposmod(l.y + 40.0, 4.0) < 0.7 or fposmod(l.x + l.z + 60.0 + (3.0 if r % 2 else 0.0), 6.0) < 0.7 else 0
	# twee torens achter, een muur met een poort, twee torens voor
	var n := 1
	for q: Array in [[-16, -11, 1], [16, -11, 1], [0, 0, 0], [-16, 11, 2], [16, 11, 2]]:
		if q[2] == 0:
			k.groep = 10
			k.doos(V(0, 11, 0), V(16, 11, 10), s, 1, 0.4).verf = steen
			for i in 5: k.doos(V(-12 + i * 6.0, 23.6, 10), V(1.7, 2.0, 1.2), s, 1, 0.4)
			k.groep = 11
			k.plank(Klei.rondom([[-5, 0], [-5, 8], [0, 13], [5, 8], [5, 0]], 2), 1.0, R.BRUIN, 3, 0.3, V(0, 0.4, 10.4)).verf = func(l: Vector3) -> Variant: return 2 if fposmod(l.x + 5.0, 3.0) < 0.8 or fposmod(l.y, 4.4) < 0.8 else 0
			continue
		k.groep = n
		n += 1
		k.bus(V(q[0], 15, q[1]), 15.0, 6.4, 5.9, s, 1, 0.4).verf = steen
		k.groep = n
		n += 1
		k.bus(V(q[0], 37.4, q[1]), 7.0, 8.0, 0.5, [P.BLAUW, R.ROOD][int(q[2] == 2)], 3 if q[2] == 1 else 2, 0.6)
		if q[2] == 2:
			k.groep = n
			n += 1
			k.plank([[-1.3, -2.4], [-1.3, 1.4], [0, 3], [1.3, 1.4], [1.3, -2.4]], 0.6, P.GROT, 5, 0.2, V(q[0] + 1.0, 21, q[1] + 6.0))
	k.groep = 20
	k.staf(V(-16, 43, 11), V(-16, 52, 11), 0.7, 0.7, P.HOUT, 4)
	k.plank([[-16, 52], [-8, 49.6], [-16, 47]], 0.6, R.GOUD, 2, 0.2, V(0, 0, 11))
	return k.plaat()

static func boerderij() -> Object:
	var k := Klei.new()
	k.maat = 0.86
	k.draai(-34)
	var r := R.ROOD
	# een rode schuur met een grote deur, en een silo ernaast
	k.groep = 1
	k.bus(V(-4, 22, -23), 22.0, 7.4, 7.4, R.METAAL, 2, 0.5).verf = func(l: Vector3) -> int: return 1 if fposmod(l.y + 30.0, 6.0) < 0.9 else 0
	k.bol(V(-4, 44, -23), V(7.6, 5.0, 7.6), R.METAAL, 2)
	k.groep = 2
	k.plank([[-14, 0], [-14, 17], [-10, 26], [0, 32], [10, 26], [14, 17], [14, 0]], 15, r, 2, 0.4, V(0, 0, 2)).verf = func(l: Vector3) -> Variant:
		if l.z > 14.0:
			var d := maxf(absf(l.x) - 7.4, l.y - 14.0)
			if d < 0.0 and d > -1.5: return [R.WIT, 1]
			if d <= -1.5 and (absf(absf(l.x) - absf(l.y - 7.0) * 0.9) < 0.9 or absf(l.x) < 0.6): return [R.WIT, 1]
			if absf(l.x) < 2.9 and absf(l.y - 20.4) < 2.9: return [P.GROT, 5] if absf(l.x) < 1.9 and absf(l.y - 20.4) < 1.9 else [R.WIT, 1]
		return 1 if fposmod((l.x if l.z > 14.0 else l.z) + 30.0, 3.6) < 0.8 else 0
	for q: Array in [[12.6, 21.6, 7.0, -64.0], [5.4, 30.4, 6.6, -30.0]]: for s: float in [-1.0, 1.0]:
		k.groep = 3
		k.doos(V(s * q[0], q[1], 2), V(q[2], 1.0, 17), P.GROT, 2, 0.4, V(0, 0, s * q[3])).verf = func(l: Vector3) -> int: return 1 if fposmod(l.z + 30.0, 4.4) < 0.8 else 0
	# een hooibaal
	k.groep = 5
	k.bus(V(17, 4.6, 22), 4.0, 4.9, 4.9, R.GOUD, 2, 0.8, V(0, 20, 90)).verf = func(l: Vector3) -> int: return 1 if absf(l.y) > 3.4 and fposmod(Vector2(l.x, l.z).length(), 2.0) < 0.8 else 0
	return k.plaat()

static func vuurtoren() -> Object:
	var k := Klei.new()
	k.maat = 0.93
	# een rood-witte toren op een rots, met het licht aan
	k.bol(V(0, 1, 2), V(22, 7.4, 15), P.STEEN, 3).verf = func(l: Vector3) -> int: return 1 if Ruis.vlek(l.x, l.y + l.z, 4.0, 3) > 0.62 else 0
	k.doos(V(0, -12, 0), V(40, 12, 40), P.STEEN, 4, 0.1).weg = true
	k.groep = 1
	k.bus(V(0, 26, 0), 20.0, 10.4, 6.6, R.WIT, 1, 0.5).verf = func(l: Vector3) -> Variant: return [R.ROOD, 2] if posmod(floori((l.y + 20.0) / 8.0), 2) == 0 else null
	k.groep = 2
	k.bus(V(0, 47, 0), 1.2, 9.0, 9.0, R.INKT, 3, 0.5)
	k.groep = 3
	k.bus(V(0, 52, 0), 4.4, 5.4, 5.4, R.GOUD, 0, 0.5).vlak = true
	k.vormen[-1].verf = func(l: Vector3) -> Variant: return [R.INKT, 3] if fposmod(atan2(l.z, l.x) / TAU * 8.0, 1.0) < 0.14 else null
	k.groep = 4
	k.bus(V(0, 59.4, 0), 3.4, 7.4, 1.0, R.ROOD, 2, 0.6)
	k.bol(V(0, 63.4, 0), V(1.5, 1.5, 1.5), R.GOUD, 2)
	k.groep = 5
	k.plank(Klei.rondom([[-3, 0], [-3, 6.4], [0, 9], [3, 6.4], [3, 0]], 2), 0.9, P.BLAUW, 4, 0.3, V(0, 7.4, 10.0))
	k.plank([[-1.4, -2], [-1.4, 2], [1.4, 2], [1.4, -2]], 0.8, P.WATER, 2, 0.2, V(1, 32, 8.4))
	var l := {"g": Color(R.GOUD[1], 0.75)}
	k.pix(V(20, 54, 0), ["gg........", "gggggg....", "gggggggggg", "gggggggggg", "gggggg....", "gg........"], l, true)
	k.pix(V(-20, 54, 0), ["........gg", "....gggggg", "gggggggggg", "gggggggggg", "....gggggg", "........gg"], l, true)
	return k.plaat()

static func motor() -> Object:
	var k := Klei.new()
	k.maat = 0.94
	k.draai(-20)
	var r := P.BLAUW
	for x: float in [-18.0, 19.0]:
		k.groep = 1 if x < 0 else 2
		k.ring(V(x, 10.4, 0), 7.9, 2.7, R.INKT, 3, V(90, 0, 0))
		for i in 3: k.staf(V(x + cos(PI * i / 3.0) * 7, 10.4 + sin(PI * i / 3.0) * 7, 0), V(x - cos(PI * i / 3.0) * 7, 10.4 - sin(PI * i / 3.0) * 7, 0), 0.7, 0.7, R.METAAL, 2)
		k.bus(V(x, 10.4, 0), 2.0, 2.6, 2.6, R.METAAL, 3, 0.5, V(90, 0, 0))
	# blok, tank, zadel, stuur en uitlaat
	k.groep = 3
	k.doos(V(0, 12, 0), V(8.4, 6.4, 4.0), R.METAAL, 3, 1.8).verf = func(l: Vector3) -> int: return 1 if fposmod(l.y, 2.4) < 0.9 else 0
	k.groep = 4
	k.slang([V(19, 10.4, 3), V(12, 29, 2)], 1.5, R.METAAL, 2)
	k.slang([V(-18, 10.4, 3), V(-5, 15, 3)], 1.4, R.METAAL, 3)
	k.groep = 5
	k.bol(V(4, 23.4, 0), V(9.4, 5.6, 5.0), r, 2).glans = 2.0
	k.bol(V(-18, 21.4, 0), V(8.0, 2.4, 3.9), r, 3, 0.0, V(0, 0, -10))
	k.bol(V(21, 21.6, 0), V(7.0, 1.9, 3.6), r, 3, 0.0, V(0, 0, -16))
	k.groep = 6
	k.slang([V(-5, 24, 0), V(-15, 25.4, 0)], [3.6, 3.2], R.BRUIN, 4, 0.5)
	k.groep = 7
	k.slang([V(10, 31, -7), V(12.4, 31, -2), V(12.4, 31, 4), V(9.4, 31.4, 9)], 1.4, R.METAAL, 2)
	k.staf(V(10, 31.4, 8), V(7, 31.4, 11), 1.9, 1.9, R.INKT, 3)
	k.bol(V(15.4, 26.4, 1), V(3.4, 3.5, 3.5), R.GOUD, 1).glans = 2.0
	k.groep = 8
	k.slang([V(3, 8, 5), V(-4, 5.4, 6), V(-24, 7, 6)], [1.7, 1.9, 2.6], R.METAAL, 1, 0.5)
	return k.plaat()

static func lieveheersbeestje() -> Object:
	var k := Klei.new()
	k.draai(-24)
	for q: Array in [[8, 15], [0, 0], [-8, -13]]: for s: float in [1.0, -1.0]:
		k.groep = 9 if s > 0 else 1
		k.slang([V(q[0], 5, s * 10), V((q[0] + q[1]) * 0.5, 7, s * 16), V(q[1], 0.8, s * 19)], [1.5, 1.4, 1.0], R.INKT, 3, 0.3)
	k.groep = 2
	k.bol(V(-3, 7, 0), V(18, 17, 16.4), R.ROOD, 2).verf = func(l: Vector3) -> Variant:
		if absf(l.z) < 0.8 and l.y > 0.0: return [R.INKT, 3]
		var n := l / Vector3(18, 17, 16.4)
		for q: Vector3 in [Vector3(0.45, 0.72, 0.50), Vector3(-0.25, 0.85, 0.48), Vector3(-0.1, 0.45, 0.90), Vector3(-0.80, 0.45, 0.42), Vector3(0.45, 0.72, -0.50), Vector3(-0.25, 0.85, -0.48), Vector3(0.62, 0.34, 0.74)]:
			if n.normalized().dot(q.normalized()) > 0.972: return [R.INKT, 3]
		return null
	k.vormen[-1].glans = 2.0
	k.doos(V(0, -12.4, 0), V(50, 15, 50), R.INKT, 4, 0.1).weg = true
	var m := V(15, 9.6, 1)
	k.groep = 3
	k.bol(m, V(8.6, 8.0, 9.4), R.INKT, 3)
	k.groep = 4
	for s: float in [-1.0, 1.0]:
		k.slang([V(18, 16, s * 3.4), V(20, 23, s * 6.0)], [0.8, 0.8], R.INKT, 3)
		k.bol(V(20.4, 24, s * 6.4), V(1.7, 1.7, 1.7), R.INKT, 2)
	for q: Array in [[-3.6, 1.6], [5.4, 1.6]]: k.op(m, q[0], q[1], [".www.", "wXXow", "wXXXw", "wXXXw", ".www."], {"X": Klei.OOG, "o": Color.WHITE, "w": R.WIT[1]})
	k.lach(m, 1.4, -4.4, R.INKT[0], 5)
	k.blos(m, -6.0, -3.4, P.ROZE[3])
	return k.plaat()

static func dinosaurus() -> Object:
	var k := Klei.new()
	k.maat = 0.92
	k.draai(-20)
	var g := P.MINT
	# een langnek: dikke buik, lange hals, lange staart
	k.groep = 1
	k.slang(Klei.bocht([V(-10, 17, 0), V(-22, 14, -2), V(-31, 7, -4), V(-36, 7, 2)], 3), [8.6, 7.4, 6.0, 4.8, 3.8, 2.9, 2.2, 1.6, 1.1, 0.6], g, 3, 1.0)
	for q: Array in [[-9, -6], [7, -6]]: k.staf(V(q[0], 13, q[1]), V(q[0], 2.6, q[1]), 4.0, 3.7, g, 4)
	k.groep = 2
	k.bol(V(-2, 18, 0), V(16, 12, 11.4), g, 2)
	k.vlek(V(0, 11, 6), V(14, 6, 9), P.WEI, 0)
	k.slang(Klei.bocht([V(8, 21, 0), V(16, 30, 0), V(16, 42, 0), V(19, 50, 0)], 3), [8.0, 7.0, 6.0, 5.2, 4.7, 4.3, 4.1, 4.0, 4.0, 4.2], g, 2, 2.4)
	for q: Array in [[-9, 6], [8, 6]]:
		k.groep = 3 if q[0] < 0 else 4
		k.staf(V(q[0], 13, q[1]), V(q[0], 2.8, q[1]), 4.3, 3.9, g, 2)
		for i in 3: k.vlek(V(q[0] + 3.0 - i * 2.4, 1.2, q[1] + 3.6), V(1.2, 1.4, 1.8), R.WIT, 1)
	# kop en een rij schildjes
	var m := V(21, 52, 1)
	k.groep = 5
	k.bol(m, V(8.0, 6.6, 6.8), g, 2)
	k.bol(m + V(5, -2, 1.4), V(5.4, 4.2, 5.2), g, 1, 1.6)
	k.groep = 6
	for q: Array in [[9, 36, 2.4], [10.4, 44, 2.0], [5, 29, 2.9], [-3, 30.4, 3.2], [-12, 27, 2.9], [-21, 20, 2.3]]: k.bol(V(q[0], q[1], 0), V(q[2], q[2], 1.3), R.ORANJE, 2)
	k.kijk(m, 0.0, 1.6, 4)
	k.kijk(m, 6.4, 1.6, 4)
	k.op(m, 5.4, -3.6, ["X...X", ".XXX."], {"X": g[5]})
	k.blos(m, -2.0, -2.4, P.ROZE[2])
	return k.plaat()

static func verrekijker() -> Object:
	var k := Klei.new()
	k.stel(V(0, 9, 0), V(0, -24, 0))
	var i_ := R.INKT
	# twee kijkers naast elkaar, naar jou gericht
	for s: float in [-1.0, 1.0]:
		k.groep = 1 if s < 0 else 2
		k.bus(V(s * 10, 2, -12), 8.0, 5.6, 6.4, i_, 2, 1.0, V(90, 0, 0))
		k.bus(V(s * 10, 2, 4), 9.0, 7.4, 9.0, i_, 2, 1.0, V(90, 0, 0)).vloei = 1.0
		k.groep += 2
		k.bus(V(s * 10, 2, 13), 1.6, 10, 10, R.GOUD, 2, 0.8, V(90, 0, 0))
		k.groep += 2
		k.bus(V(s * 10, 2, 14.4), 0.8, 7.6, 7.6, P.BLAUW, 2, 0.4, V(90, 0, 0)).verf = func(l: Vector3) -> int: return -1 if l.x - l.z > 3.0 else (1 if l.x - l.z < -5.0 else 0)
	k.groep = 7
	k.bus(V(0, 5, -6), 7.0, 2.4, 2.4, R.METAAL, 3, 0.8, V(90, 0, 0))
	k.doos(V(0, 3, 3), V(4, 2.4, 2.4), i_, 3, 0.8)
	k.groep = 8
	k.slang(Klei.bocht([V(-16, 4, -8), V(-26, 2, -2), V(-27, -7, 8), V(-18, -7.6, 15)], 4), 1.2, R.BRUIN, 3, 0.2)
	return k.plaat()

static func microfoon() -> Object:
	var k := Klei.new()
	k.stel(V(-11, 5, 3), V(-26, 0, -34))
	k.slang([V(0, 0, 0), V(0, 14, 0), V(0, 28, 0)], [2.9, 3.6, 4.9], R.INKT, 3, 0.6)
	k.vlek(V(0, 16, 4), V(1.6, 2.6, 3), R.ROOD, 2)
	k.groep = 1
	k.bus(V(0, 31, 0), 2.0, 6.0, 7.4, R.GOUD, 2, 0.8)
	k.groep = 2
	k.bol(V(0, 41, 0), V(9.6, 10, 9.6), R.METAAL, 2).verf = func(_l: Vector3, q: Vector2i) -> int: return 1 if posmod(q.x + q.y, 3) == 0 or posmod(q.x - q.y, 3) == 0 else 0
	k.groep = 3
	k.ring(V(0, 40, 0), 9.6, 1.1, R.METAAL, 3)
	k.T = Transform3D.IDENTITY
	k.groep = 4
	k.slang(Klei.bocht([V(-11, 4, 3), V(-18, 1.2, 8), V(-10, 1.2, 14), V(2, 1.2, 12), V(13, 1.2, 15)], 4), 1.0, R.INKT, 3, 0.2)
	return k.plaat()
