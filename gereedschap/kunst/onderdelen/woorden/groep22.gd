# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 22, de laatste: oom zeem lak tel veeg lek mix raak mis rot hijs dal. En woorden die hetzelfde te zien geven als een ander woord.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Hoe := preload("res://onderdelen/woorden/groep18.gd")
const Doen := preload("res://onderdelen/woorden/groep19.gd")
const Wie := preload("res://onderdelen/woorden/groep14.gd")
const G2 := preload("res://onderdelen/woorden/groep2.gd")
const G5 := preload("res://onderdelen/woorden/groep5.gd")
const G8 := preload("res://onderdelen/woorden/groep8.gd")
const G10 := preload("res://onderdelen/woorden/groep10.gd")
const G11 := preload("res://onderdelen/woorden/groep11.gd")
const G13 := preload("res://onderdelen/woorden/groep13.gd")
const G15 := preload("res://onderdelen/woorden/groep15.gd")
const G17 := preload("res://onderdelen/woorden/groep17.gd")
const G21 := preload("res://onderdelen/woorden/groep21.gd")

static func tabel() -> Dictionary: return {"oom": oom, "zeem": zeem, "lak": lak, "tel": tel, "veeg": veeg, "lek": lek, "mix": mix, "raak": _doelwit.bind(true), "mis": _doelwit.bind(false), "rot": rot, "hijs": hijs, "dal": dal,
	"boe": G8.spook, "woef": G11.pup, "uur": G2.klok, "wek": G2.klok, "giet": G13.gieter, "rijd": G10.auto, "goed": G10.duim, "beet": Doen.hap, "bijt": Doen.hap, "lief": Hoe.mama, "zoef": Hoe.snel, "kil": G17.koud,
	"woon": G5.huis, "win": G15.beker, "meet": G21.lat}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

static func oom() -> Object:
	var k := Klei.new()
	k.maat = 0.90
	var v := R.BRUIN
	# een beer met een grote snor, een bolhoed en een strikje
	var m := Hoe._beer(k, V(0, 0, 0), 1.0, v, 2, P.LILA, 3, 1)
	k.groep = 6
	k.bol(m + V(0, 11.4, -4), V(13.6, 1.8, 9.6), P.MOS, 4)
	k.groep = 7
	k.bol(m + V(0, 13.0, -4), V(9.2, 8.6, 8.0), P.MOS, 4)
	k.doos(m + V(0, 2.0, -4), V(20, 10.0, 20), P.MOS, 4, 0.1).weg = true
	k.bus(m + V(0, 13.8, -4), 1.5, 9.6, 9.5, R.GOUD, 2, 0.4)
	for s: float in [-1.0, 1.0]:
		k.groep = 8
		k.slang(Klei.bocht([m + V(0, -4.0, 12.0), m + V(s * 5.0, -5.2, 11.6), m + V(s * 9.4, -3.0, 9.6), m + V(s * 10.6, 0.4, 8.4)], 3), [2.2, 2.6, 2.7, 2.6, 2.3, 1.9, 1.5, 1.1, 0.8, 0.5], R.INKT, 3, 0.5)
		k.groep = 9
		k.plank([[0, 0], [s * 7.0, 3.8], [s * 7.0, -3.8]], 1.3, R.ROOD, 2, 0.8, V(0, 21.0, 9.4))
	k.groep = 10
	k.bol(V(0, 21.0, 10.4), V(2.0, 2.0, 1.6), R.ROOD, 1)
	k.groep = 11
	Hoe._arm(k, [V(9.0, 20, 2), V(18, 24, 4), V(21, 34, 5)], P.LILA, 3, v, 2)
	k.groep = 12
	Hoe._arm(k, [V(-9.0, 20, 2), V(-15.4, 15, 4), V(-14, 8, 6)], P.LILA, 3, v, 2)
	k.kijk(m, -4.6, 1.6, 4)
	k.kijk(m, 5.4, 1.6, 4)
	k.op(m, 0.5, -1.8, ["XXXX", ".XX."], {"X": v[5]})
	return k.plaat()

static func zeem() -> Object:
	var k := Klei.new()
	k.maat = 0.84
	k.stel(V(-2, 26, -3), V(-4, -16, 0))
	# een gele zeem veegt een raam schoon
	k.doos(V(0, 0, 0), V(21, 23, 2.0), R.WIT, 2, 0.8).verf = func(l: Vector3) -> Variant:
		if l.z < 1.2 or maxf(absf(l.x) - 17.6, absf(l.y) - 19.6) > 0.0: return null
		var q := Vector2(l.x + 14.0, l.y + 20.0)
		if absf(q.length() - 27.0) < 7.4: return [P.WATER, 0] if fposmod(l.x + l.y, 15.0) > 2.0 else [R.WIT, 0]        # hier is hij al geweest
		return [P.BLAUW, 2 if Ruis.vlek(l.x + 30.0, l.y + 30.0, 6.0, 2) < 0.55 else 3]
	k.T = Transform3D.IDENTITY
	k.groep = 1
	k.stel(V(12, 17, 7), V(-6, -14, -18))
	k.plank(Klei.rondom([[-9, -8], [0, -10], [9, -7], [8, 0], [10, 8], [0, 7], [-9, 9], [-8, 0]], 3), 1.9, R.GOUD, 2, 1.4).verf = func(l: Vector3) -> int: return 1 if absf(l.x - 0.3 * l.y + 2.0) < 0.6 or absf(l.x + 0.4 * l.y - 4.4) < 0.6 else 0
	k.T = Transform3D.IDENTITY
	k.groep = 2
	k.slang([V(27, 2, 14), V(21, 11, 12)], [4.6, 4.2], R.TRUI, 2)
	k.groep = 3
	k.bol(V(17, 16, 12), V(5.0, 4.6, 3.6), R.HUID, 1)
	for i in 3: k.staf(V(16.0 - i * 0.6, 18.4 - i * 2.4, 13), V(9.6 - i * 0.4, 20.4 - i * 2.6, 12.4), 1.6, 1.4, R.HUID, 1)
	for q: Array in [[-13, 41], [1, 33]]: k.pix(V(q[0], q[1], 4), ["..w..", "..w..", "wwwww", "..w..", "..w.."], {"w": Color.WHITE})
	return k.plaat()

static func lak() -> Object:
	var k := Klei.new()
	# een flesje rode nagellak, en een vinger met een rode nagel
	k.groep = 1
	k.bus(V(-7, 10, -2), 10.0, 11.0, 11.6, R.ROOD, 2, 3.0).glans = 2.0
	k.bol(V(-7, 19, -2), V(9.6, 4.4, 9.6), R.ROOD, 2, 2.0)
	k.groep = 2
	k.bus(V(-7, 34, -2), 11.0, 5.4, 4.0, R.INKT, 3, 1.2).glans = 1.0
	k.groep = 3
	k.slang([V(27, 4, 8), V(17, 5, 4), V(11, 4.6, 3)], [4.4, 4.3, 4.0], R.HUID, 1, 1.0)
	k.groep = 4
	k.bol(V(11.6, 8.2, 4.0), V(4.2, 1.8, 3.0), R.ROOD, 2, 0.0, V(14, 18, 4)).glans = 2.0
	k.groep = 5
	k.slang([V(25, 4, 19), V(15, 5, 14), V(8, 4.6, 13)], [4.5, 4.4, 4.1], R.HUID, 1, 1.0)
	k.groep = 6
	k.bol(V(8.6, 8.4, 14.0), V(4.4, 1.9, 3.1), R.ROOD, 2, 0.0, V(14, 18, 4)).glans = 2.0
	return k.plaat()

static func tel() -> Object:
	var k := Klei.new()
	k.stel(V(0, 2, 0), V(-8, -22, 0))
	# een telraam met gekleurde kralen
	var h := P.HOUT
	k.groep = 1
	for s: float in [-1.0, 1.0]: k.doos(V(s * 21, 20, 0), V(2.2, 21, 2.4), h, 3, 0.8)
	for s: float in [0.0, 1.0]: k.doos(V(0, 2.4 + s * 36.0, 0), V(23, 2.0, 2.2), h, 2, 0.8)
	var n := 2
	for r: Array in [[31.0, R.ROOD, 2, 5, 2], [22.6, R.GOUD, 2, 3, 4], [14.2, P.BLAUW, 3, 6, 1], [5.9, R.GROEN, 2, 2, 5]]:
		k.groep = n
		k.staf(V(-20, r[0], 0), V(20, r[0], 0), 0.7, 0.7, R.METAAL, 3)
		for i: int in 7:
			var links: bool = i < (r[3] as int)
			var x := -16.4 + i * 4.5 if links else 16.4 - (6 - i) * 4.5
			k.groep = n + 1 + i % 2
			k.bol(V(x, r[0], 0), V(2.3, 3.7, 3.7), r[1], r[2])
		n += 3
	return k.plaat()

static func veeg() -> Object:
	var k := Klei.new()
	# een bezem en een hoopje stof
	k.groep = 1
	k.staf(V(0, 16, 0), V(17, 56, -6), 1.5, 1.4, P.HOUT, 3)
	k.groep = 2
	k.stel(V(-1, 12, 1), V(0, -24, -16))
	k.doos(V(0, 3.4, 0), V(11.0, 2.4, 4.0), R.ROOD, 2, 1.0)
	k.groep = 3
	k.plank([[-10.4, 1.4], [-13.4, -12], [-9, -11], [-5, -12.4], [0, -11.4], [5, -12.6], [9, -11.2], [13.0, -12], [10.4, 1.4]], 3.6, R.GOUD, 2, 1.0).verf = func(l: Vector3) -> int: return 1 if fposmod(l.x * (1.0 + l.y * 0.016) + 30.0, 3.0) < 1.0 else 0
	k.T = Transform3D.IDENTITY
	k.groep = 4
	for q: Array in [[-21, 2, 10, 5.0], [-15, 1.6, 14, 4.0], [-27, 1.4, 12, 3.6]]: k.bol(V(q[0], q[1], q[2]), V(q[3] * 1.2, q[3] * 0.8, q[3]), P.STEEN, 2, 1.0)
	k.doos(V(0, -10, 0), V(50, 10, 50), P.STEEN, 2, 0.1).weg = true
	for q: Array in [[-26, 13], [-20, 17], [-15, 12]]: k.pix(V(q[0], q[1], 8), [".w.", "w.w", ".w."], {"w": P.STEEN[3]}, true)
	return k.plaat()

static func lek() -> Object:
	var k := Klei.new()
	k.maat = 0.94
	# een emmer met gaatjes: het water spuit eruit
	k.bol(V(0, 0.4, 6), V(27, 1.5, 17), P.WATER, 3)
	k.groep = 1
	k.bus(V(0, 16, -2), 13.0, 11.4, 16.0, P.BLAUW, 3, 1.2).verf = func(l: Vector3) -> int: return 1 if absf(l.y - 8.4) < 0.6 else 0
	k.ring(V(0, 28.6, -2), 16.2, 1.5, P.BLAUW, 2)
	k.bus(V(0, 25, -2), 7.0, 13.2, 15.0, P.BLAUW, 5, 0.5).weg = true
	k.groep = 2
	k.bus(V(0, 21, -2), 1.0, 13.4, 13.8, P.WATER, 3, 0.3)
	k.groep = 3
	var l: Array = []
	for i in 13: l.append(V(cos(PI * i / 12.0) * 17.0, 27.0 + sin(PI * i / 12.0) * 15.0, -2.0 - sin(PI * i / 12.0) * 8.0))
	k.slang(l, 1.1, R.METAAL, 3, 0.2)
	var n := 4
	for q: Array in [[-10, 18, 6, -24, 8], [1, 14, 11, 2, 22], [10, 20, 6, 25, 9]]:
		k.groep = n
		n += 1
		k.vlek(V(q[0], q[1], q[2]), V(2.2, 2.2, 3.0), R.INKT, 4, Vector3.ZERO, 1)
		var a := V(q[0], q[1], q[2])
		var b := V(q[3], 1.0, q[4])
		k.slang(Klei.bocht([a, a.lerp(b, 0.4) + V(0, 3.4, 0), a.lerp(b, 0.8) + V(0, -1.4, 0), b], 3), 1.5, P.WATER, 1, 0.3)
	for q: Array in [[-25, 6], [26, 6], [4, 1], [-20, 3]]: k.pix(V(q[0], q[1], 12), [".w", "w."], {"w": P.WATER[1]}, true)
	return k.plaat()

static func mix() -> Object:
	var k := Klei.new()
	# een kom beslag met een garde erin
	k.groep = 1
	k.bus(V(0, 1.6, 0), 1.6, 9.0, 9.6, P.MINT, 4, 0.8)
	k.bol(V(0, 18, 0), V(21, 17, 21), P.MINT, 3).glans = 1.0
	k.doos(V(0, 32, 0), V(40, 13.4, 40), P.MINT, 2, 0.1).weg = true
	k.bol(V(0, 19, 0), V(19, 15, 19), P.MINT, 4).weg = true
	k.groep = 2
	k.bus(V(0, 14.4, 0), 1.0, 18.0, 18.4, P.GEEL, 1, 0.3).verf = func(l: Vector3) -> int:
		var q := Vector2(l.x - 2.0, l.z)
		return 1 if fposmod(q.length() / 5.4 - q.angle() / TAU, 1.0) < 0.26 else 0
	# de garde
	var a := V(2, 15, 2)
	var d := V(0.44, 0.88, -0.16).normalized()
	var dw := d.cross(V(0, 0, 1)).normalized()
	k.groep = 3
	for s: float in [-1.0, -0.4, 0.4, 1.0]: k.slang(Klei.bocht([a, a + d * 7.0 + dw * s * 6.0, a + d * 14.0 + dw * s * 5.0, a + d * 21.0], 4), 0.85, R.METAAL, 2, 0.1)
	k.groep = 4
	k.staf(a + d * 21.0, a + d * 36.0, 2.3, 2.7, R.ROOD, 2)
	return k.plaat()

static func _doelwit(raak_: bool) -> Object:
	var k := Klei.new()
	k.maat = 0.88
	# dezelfde roos op een houten voet: de pijl zit erin, of ernaast in het gras
	var x := 3.0 if raak_ else -6.0
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.staf(V(x + s * 6.0, 30, -5), V(x + s * 13.0, 0, -3), 1.7, 1.9, P.HOUT, 4)
	k.groep = 2
	k.stel(V(x, 28, 0), V(-6, -12, 0))
	k.bus(V(0, 0, 0), 2.2, 19.4, 19.4, P.ZAND, 3, 0.8, V(90, 0, 0)).verf = func(l: Vector3) -> Variant:
		var r := Vector2(l.x, l.z).length()
		if l.y < 1.2 or r > 18.0: return null
		if r < 4.2: return [R.GOUD, 2]
		return [R.ROOD, 2] if int((r - 4.2) / 4.7) % 2 == 0 else [R.WIT, 1]
	k.T = Transform3D.IDENTITY
	var a := V(x, 28, 2) if raak_ else V(22, 1, 11)
	var d := (V(0.62, 0.34, 0.70) if raak_ else V(0.22, 0.95, 0.12)).normalized()
	k.groep = 5
	k.staf(a, a + d * 27.0, 1.2, 1.2, P.HOUT, 2)
	for i in 3:
		k.groep = 6 + i
		var w := Basis(d, TAU * i / 3.0 + 0.5) * d.cross(V(0, 1, 0.2)).normalized()
		k.slang([a + d * 20.0 + w * 1.0, a + d * 25.0 + w * 3.4, a + d * 29.0 + w * 3.4], [0.9, 1.9, 1.2], P.BLAUW, 3)
	if not raak_:
		k.groep = 9
		for q: Array in [[19, 9, -18.0], [22, 13, 4.0], [25.4, 10, 22.0]]: k.staf(V(q[0], 0, q[1]), V(q[0] + q[2] * 0.16, 6.0, q[1]), 1.3, 0.4, R.GROEN, 2)
	else:
		for q: Array in [[-20, 47, "..y"], [25, 52, ""], [-22, 14, ""]]: k.pix(V(q[0], q[1], 0), ["..y..", "..y..", "yyyyy", "..y..", "..y.."], {"y": R.GOUD[2]}, true)
	return k.plaat()

static func rot() -> Object:
	var k := Klei.new()
	var v := P.MOS
	# een rotte appel: bruine plekken, een worm en vliegjes
	for q: Array in [[-6.4, 0], [6.4, 0], [0, 4.0], [0, -4.0]]: k.bol(V(q[0], 15, q[1]), V(13, 14.4, 13), R.ROOD, 3, 3.0)
	k.bol(V(0, 30, 0), V(6.0, 3.4, 6.0), R.ROOD, 5).weg = true
	for q: Array in [[-10, 20, 12, 6.0], [13, 10, 9, 5.0], [2, 5, 15, 4.4], [6, 26, 8, 4.0]]: k.vlek(V(q[0], q[1], q[2]), V(q[3], q[3] * 0.9, q[3]), R.BRUIN, 4)
	for q: Array in [[-10, 20, 14, 2.6], [13, 10, 11, 2.0]]: k.vlek(V(q[0], q[1], q[2]), V(q[3], q[3] * 0.9, q[3]), v, 2)
	k.groep = 1
	k.slang([V(0, 26, 0), V(1, 33, 0), V(4, 37, 0)], [1.5, 1.3, 1.6], R.BRUIN, 5)
	# een slap blaadje, en de worm
	k.groep = 2
	R.blad(k, V(2, 33, 0), V(-11, 30, 5), 7.0, P.HERFST, 4, V(0, 0.7, 0.7))
	k.groep = 3
	k.slang(Klei.bocht([V(6, 14, 11), V(11, 15, 18), V(14, 20, 18), V(13, 26, 17)], 3), 2.9, P.ROZE, 2, 0.3)
	k.groep = 4
	k.bol(V(13, 27, 17), V(4.2, 4.0, 3.8), P.ROZE, 1)
	k.op(V(13, 27, 21), -1.0, 1.0, ["X"], {"X": Klei.OOG})
	k.op(V(13, 27, 21), 2.0, 1.0, ["X"], {"X": Klei.OOG})
	k.op(V(13, 27, 21), 0.5, -1.0, ["X.X", ".X."], {"X": P.ROZE[5]})
	for q: Array in [[-18, 38], [-10, 46], [18, 44]]: k.pix(V(q[0], q[1], 0), ["w.w", ".X.", "..."], {"X": R.INKT[5], "w": P.WATER[2]}, true)
	return k.plaat()

static func hijs() -> Object:
	var k := Klei.new()
	k.maat = 0.81
	k.draai(-20)
	var g := R.GOUD
	var rooster := func(l: Vector3) -> Variant: return 2 if absf(absf(l.x) - absf(fposmod(l.y + 40.0, 9.0) - 4.5) * 0.75) < 0.7 else null
	# een hijskraan met een kist aan de haak
	k.doos(V(-13, 2.4, 0), V(10, 2.4, 9), P.STEEN, 3, 0.6)
	k.groep = 1
	k.doos(V(-13, 31, 0), V(3.4, 27, 3.4), g, 2, 0.4).verf = rooster
	k.groep = 2
	k.doos(V(2, 59, 0), V(25, 2.6, 2.6), g, 2, 0.4).verf = func(l: Vector3) -> Variant: return 2 if absf(absf(l.y) * 1.2 - absf(fposmod(l.x + 40.0, 7.0) - 3.5) * 0.8) < 0.6 else null
	k.groep = 3
	k.doos(V(-21, 55.4, 0), V(5.0, 4.0, 4.4), P.STEEN, 4, 0.6)
	k.groep = 4
	k.doos(V(-8, 52, 4.4), V(5.0, 4.6, 4.0), g, 1, 0.8).verf = func(l: Vector3) -> Variant: return [P.BLAUW, 1] if l.y > -1.4 and l.y < 3.0 and absf(l.x) < 3.6 else null
	k.groep = 5
	k.staf(V(18, 57, 0), V(18, 36, 0), 0.7, 0.7, R.INKT, 3)
	k.bol(V(18, 36, 0), V(2.2, 2.0, 2.0), R.ROOD, 2)
	for s: float in [-1.0, 1.0]: k.lijn(V(18, 35, 0), V(18 + s * 7.0, 27, 4), R.INKT[3])
	k.groep = 6
	k.doos(V(18, 19, 0), V(8.6, 8.0, 8.0), P.HOUT, 2, 0.6).verf = func(l: Vector3) -> int: return 1 if maxf(absf(l.x), maxf(absf(l.y), absf(l.z))) > 0.0 and (absf(absf(l.y) - 3.0) < 0.5 or absf(absf(l.x) - 7.0) < 0.5) else 0
	return k.plaat()

static func dal() -> Object:
	var k := Klei.new()
	k.maat = 0.94
	k.draai(-45)
	# een dal: twee bergen, en daartussen een riviertje en een huisje
	Wie._grond(k, func(l: Vector3) -> Variant:
		if absf(l.x - l.z * 0.0 - 2.0 * sin(l.z * 0.24)) < 3.0: return [P.WATER, 2 if fposmod(l.z + l.x, 7.0) > 1.0 else 0]
		return null, 21.0, 21.0)
	var berg := func(l: Vector3) -> Variant:
		if l.y > 5.0 + 1.6 * sin(atan2(l.z, l.x) * 5.0): return [R.WIT, 1]
		return [P.ROTS, 2 if Ruis.punt(floori(atan2(l.z, l.x) * 5.0), floori(l.y / 5.0), 3) > 0.4 else 3]
	var n := 1
	for q: Array in [[-14.0, -7.0, 14.0, 9.4], [-14.0, 8.0, 9.0, 7.4], [13.0, -10.0, 16.0, 9.6], [14.0, 5.0, 8.0, 6.6]]:
		k.groep = n
		n += 1
		k.bus(V(q[0], 5.6 + q[2], q[1]), q[2], q[3], 1.0, P.ROTS, 2, 0.6).verf = berg
	k.groep = n
	k.doos(V(9, 9.4, 15), V(3.6, 3.0, 3.0), P.PLEISTER, 1, 0.3)
	k.groep = n + 1
	k.plank([[-4.6, 0], [0, 4.4], [4.6, 0]], 3.8, P.DAKPAN, 2, 0.3, V(9, 12, 15))
	return k.plaat()
