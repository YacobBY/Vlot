# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://onderdelen/los/basis.gd"
## Verhaal 4 (zomer): wat dashuis, nachtdak, beekweg en plas nog niet hadden.
const Kok := preload("res://onderdelen/los/kok.gd")
const ZO := Basis(V.RECHTS, Vector3.UP, V.VOOR)
static func _w(x: float, y: float, z: float) -> Vector3: return V.RECHTS * x + Vector3(0, y, 0) + V.VOOR * z

# ------------------------------------------------------------------------------------------ hoofdstukje 19: de kamer, de hamer, de pet

## De kamer van dichtbij: je kijkt er van boven in. Een bed, een stoeltje, een lampje, en een raam met gordijnen. 0 het lampje brandt, 1 het is uit, 2 de gordijntjes zijn dicht, 3 het bed springt op. Met een steel eronder.
static func kamer(k: int) -> Art.Plaat:
	var v := V.Vat.new()
	v.staf(Vector3(0, -15.0, 0), Vector3(0, 0.0, 0), 1.25, 1.25, "hout_d", "steel")
	var streep := func(q: Vector3, n: Vector3) -> Variant:
		var u := q.x if absf(n.z) > absf(n.x) else q.z
		return ["roze", 3] if posmod(floori(u * 0.72 + 40.0), 2) == 0 and n.y < 0.5 else 0
	v.doos(Vector3(0, 0.6, 0), Vector3(10.0, 0.7, 8.0), "hout_d", "vloer", {"rond": 0.2})
	v.doos(Vector3(0, 1.5, 0), Vector3(9.4, 0.4, 7.4), "hout", "planken", {"rond": 0.1, "kl": func(q: Vector3, n: Vector3) -> Variant: return 1 if n.y > 0.7 and posmod(floori(q.z * 0.8 + 30.0), 2) == 0 else 0})
	# twee achterwanden (ver weg), met behang; de voorste wanden zijn laag, dan zie je erin
	v.doos(Vector3(-9.6, 5.6, 0), Vector3(0.5, 5.0, 8.0), "room2", "wand1", {"rond": 0.15, "kl": streep})
	v.doos(Vector3(0, 5.6, -7.6), Vector3(10.0, 5.0, 0.5), "room2", "wand2", {"rond": 0.15, "kl": streep})
	v.doos(Vector3(9.6, 2.4, 0), Vector3(0.5, 1.8, 8.0), "room2", "wand3", {"rond": 0.15, "kl": streep})
	v.doos(Vector3(0, 2.4, 7.6), Vector3(10.0, 1.8, 0.5), "room2", "wand4", {"rond": 0.15, "kl": streep})
	# het raam in de achterwand
	v.doos(Vector3(1.4, 6.6, -7.0), Vector3(3.3, 2.7, 0.3), "wit", "kozijn", {"rond": 0.1})
	v.doos(Vector3(1.4, 6.6, -6.75), Vector3(2.7, 2.1, 0.2), "glasblauw" if k != 2 else "stof_r", "ruit", {"rond": 0.05, "toon": 0 if k != 2 else -1, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if k == 2 and posmod(floori(q.x * 1.6 + 30.0), 2) == 0 else 0})
	if k != 2: for s: float in [-1.0, 1.0]: v.doos(Vector3(1.4 + s * 2.5, 6.4, -6.5), Vector3(0.9, 2.6, 0.3), "stof_r", "gordijn%d" % s, {"rond": 0.3})
	# het bed
	var op := 3.4 if k == 3 else 0.0
	var b := Vector3(-4.0, 2.6 + op, -1.6)
	v.doos(b, Vector3(2.9, 0.9, 4.6), "hout_d", "bed", {"rond": 0.3})
	v.doos(b + Vector3(0, 1.3, 0.7), Vector3(2.7, 0.7, 3.8), "blauw", "deken", {"rond": 0.5})
	v.doos(b + Vector3(0, 1.5, -3.2), Vector3(2.0, 0.7, 1.1), "wit", "kussen", {"rond": 0.6})
	# het stoeltje: staat, of ligt om als er geslagen is
	var s0 := Vector3(5.2, 2.0, 2.6)
	if k in [1, 3]: v.T = Transform3D(Basis(Vector3.BACK, -1.3), s0 + Vector3(0, 0.6, 0)) * Transform3D(Basis.IDENTITY, -s0)
	v.doos(s0 + Vector3(0, 1.6, 0), Vector3(1.5, 0.35, 1.5), "geel", "zit", {"rond": 0.2})
	v.doos(s0 + Vector3(-1.3, 3.2, 0), Vector3(0.3, 1.6, 1.5), "geel", "leuning", {"rond": 0.2})
	for q: Array in [[-1.1, -1.1], [1.1, -1.1], [-1.1, 1.1], [1.1, 1.1]]: v.staf(s0 + Vector3(q[0], 0, q[1]), s0 + Vector3(q[0], 1.5, q[1]), 0.3, 0.3, "hout_d", "pootje")
	v.T = Transform3D.IDENTITY
	# het lampje
	v.staf(Vector3(6.0, 2.0, -4.6), Vector3(6.0, 5.4, -4.6), 0.35, 0.35, "ijzer", "lampvoet")
	v.draai(Vector3(6.0, 5.2, -4.6), [[0, 0], [1.9, 0], [1.1, 2.6], [0, 2.6]], "licht" if k != 1 else "wit", "kap", {"rond": 0.15, "toon": 0 if k != 1 else 2})
	var p := v.klaar()
	if k == 1: return p
	return stapel([[p, 0, 0], [vlek(21, -14, 12, 9, Color(1.0, 0.93, 0.62, 0.24)), 0, 0]])

static func hamer() -> Art.Plaat:
	var v := V.Vat.new()
	v.staf(Vector3(0, -15.0, 0), Vector3(0, 7.0, 0), 1.2, 1.05, "hout", "steel", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return ["stof_r", 3] if q.y < -8.0 else 0})
	v.staf(_w(-2.2, 7.4, 0), _w(3.0, 7.4, 0), 2.1, 2.1, "ijzer", "kop")
	v.staf(_w(3.8, 7.4, 0), _w(5.2, 7.4, 0), 2.8, 2.8, "staal", "slag")
	v.staf(_w(-2.6, 7.4, 0), _w(-7.4, 6.2, 0), 1.9, 0.5, "ijzer", "klauw")
	return v.klaar()

## De spijker in de muur: 0 recht en lang, 1 krom (er is met een kamer op geslagen), 2 hij zit erin. (0, 0) = waar hij in de muur gaat; hij steekt naar linksonder uit de rechtermuur.
static func spijker(k: int) -> Art.Plaat:
	var t := Penseel.new(28, 22)
	var ijzer := [Color("#D5DAE6"), Color("#9EA5BC"), Color("#6F7691")]
	match k:
		0: t.st([[23, 8], [13, 13]], 2.4, ijzer, {"toon": 1})
		1: t.slinger([[23, 8], [16, 11], [12, 8], [14, 3]], 2.4, ijzer, {"toon": 1})
		2: t.st([[23, 8], [20, 9.5]], 2.4, ijzer, {"toon": 1})
	var e: Array = [[12, 13.5], [14, 3], [19.5, 10]][k]
	t.ov(e[0], e[1], 2.6, 3.2, ijzer, {"bol": true, "toon": 1})
	if k == 1: for q: Array in [[8, 4, 4, 2], [7, 9, 2, 10]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.0, [Color("#E08A4A")], {"toon": 0, "glad": true, "lijn": false})
	return van_beeld(t.klaar(), -23, -8)

## De pet van Das. "tafel": hij ligt; "haak0" hij hangt recht, "haak1" en "haak2" hij zakt scheef, "haak3" hij draait (van achteren). (0, 0) = de tafel, of de spijker.
static func pet(hoe: String) -> Art.Plaat:
	var blauw := [Color("#9CBDE4"), Color("#6C97CC"), Color("#547DB2"), Color("#41639A")]
	var goud := [Color("#FBE08E"), Color("#F4CB58"), Color("#C08A3E")]
	var t := Penseel.new(50, 44)
	var a := deg_to_rad({"tafel": 0.0, "haak0": 0.0, "haak1": 16.0, "haak2": 30.0, "haak3": 0.0}[hoe])
	var om := func(x: float, y: float) -> Array:
		var q := Vector2(x, y - 2.0).rotated(a) * 0.76           # zo groot als op zijn kop
		return [25 + q.x, 14 + q.y]
	t.vh([om.call(-15, 10), om.call(-17, 5), om.call(-15, 0), om.call(-7, -4), om.call(7, -4), om.call(15, 0), om.call(17, 5), om.call(15, 10)], blauw, {"toon": 1})
	t.vh([om.call(-13, 9), om.call(13, 9), om.call(14, 16), om.call(0, 18), om.call(-14, 16)], blauw, {"toon": 2})
	t.st([om.call(-13.4, 11), om.call(0, 12.4), om.call(13.4, 11)], 1.3, goud, {"toon": 1, "glad": true, "lijn": false})
	if hoe != "haak3":
		t.vh([om.call(-12, 16), om.call(0, 17.6), om.call(12, 16), om.call(9, 21), om.call(0, 23), om.call(-9, 21)], blauw, {"toon": 3})
		t.ov(om.call(0, 5)[0], om.call(0, 5)[1], 2.4, 2.4, goud, {"toon": 1})
		t.ov(om.call(0, 5)[0], om.call(0, 5)[1], 1.0, 1.0, [blauw[3]], {"toon": 0, "glad": true, "lijn": false})
	return op_grond(van_beeld(t.klaar(), -25, -28), -1, 1, 13, 4) if hoe == "tafel" else van_beeld(t.klaar(), -25, -12)

## De vlag op het dak: rood, wit en blauw met een gele ster, aan een stok met een gele knop (de opgerolde vlag van de kermis). Vier beeldjes, hij wappert naar links. (0, 0) = onderaan de stok.
static func vlag(k: int) -> Art.Plaat:
	var t := Penseel.new(64, 74)
	var banen := [[Color("#EE8A80"), Color("#DC6A62"), Color("#B94D4E")], [Color("#FFFDF6"), Color("#F1ECF2"), Color("#CFC9DC")], [Color("#93BDE8"), Color("#6C9AD4"), Color("#4C73B0")]]
	var golf := func(x: float, y: float) -> float: return y + sin(x * 0.17 + k * PI / 2.0) * (2.8 * minf(1.0, x / 20.0))
	for b in 3:
		var boven: Array = []
		var onder: Array = []
		for i in 12:
			var x := i * 4.0
			boven.append([50 - x, golf.call(x, 11.0 + b * 8.6)])
			onder.push_front([50 - x, golf.call(x, 11.0 + (b + 1) * 8.6)])
		t.vh(boven + onder, banen[b], {"toon": 1, "glad": true, "lijn": false})
	for i in 44:                                              # de vouwen: waar hij van je af buigt is hij donkerder
		var x := float(i)
		if cos(x * 0.17 + k * PI / 2.0) > 0.45: for y in range(int(golf.call(x, 11.0)), int(golf.call(x, 36.8))):
			var c = t._haal(50 - i, y)
			if c != null: t._stip(50 - i, y, (c as Color).darkened(0.12))
	var m := Vector2(28, golf.call(22.0, 24.0))
	var ster: Array = []
	for i in 10: ster.append([m.x + cos(TAU * i / 10.0 - PI / 2) * (6.4 if i % 2 == 0 else 2.9), m.y + sin(TAU * i / 10.0 - PI / 2) * (6.4 if i % 2 == 0 else 2.9)])
	t.vh(ster, [Color("#FBE08E"), Color("#F5C95C"), Color("#CF933C")], {"toon": 1})
	t.st([[51, 9], [51, 72]], 2.8, Palet.HOUT, {"toon": 1})
	t.ov(51, 6, 3.4, 3.4, [Color("#FBE08E"), Color("#F5C95C"), Color("#CF933C")], {"bol": true, "toon": 1})
	return van_beeld(t.klaar(), -51, -72)

## De adder van het dak, maar hij doet of hij slaapt: allebei zijn ogen dicht, geen tong. Met `oog`: hij doet er een open. Zelfde nulpunt als het ding `adder` op nachtdak.
static func adder(oog: bool) -> Art.Plaat:
	var p := uit_kast("plekken/nachtdak/dingen", "adder#0")
	var vel := [Color("#74AD8C"), Color("#5C917A")]
	var lijn_ := Color("#2F4F4A")
	var img: Image = p.img.duplicate()
	for n in 2:
		if oog and n == 1: continue
		var x0: int = [8, 22][n]
		for y in range(8, 21): for x in range(x0, x0 + 12):
			var c := img.get_pixel(x, y)
			var is_oog := c.a > 0.0 and ((c.v > 0.90 and c.s < 0.15) or (c.r > c.g and c.v < 0.40))
			if is_oog: img.set_pixel(x, y, vel[0] if y < 17 else vel[1])
		for q: Array in [[0, 13], [1, 14], [2, 15], [3, 15], [4, 16], [5, 16], [6, 15], [7, 15], [8, 14], [9, 13]]: for d in 2: img.set_pixel(x0 + 1 + q[0], q[1] + d, lijn_)
	if not oog: for y in range(26, 35): for x in range(14, 30):
		var c := img.get_pixel(x, y)
		if c.a > 0.0 and c.r > c.g + 0.10: img.set_pixel(x, y, Color(0, 0, 0, 0))
	return Art.Plaat.new(img, p.dx, p.dy)

## De adder is als een sjaal om Kat heen gekruld, van plezier. Over Kat heen, op haar voetpunt (houding zit, kijkt rechtsonder). 2 beeldjes: hij knijpt.
static func adder_sjaal(k: int) -> Art.Plaat:
	var v := V.Vat.new()
	var s := 0.5 if k == 1 else 0.0
	var band := func(q: Vector3, _n: Vector3) -> Variant: return 2 if posmod(floori(q.dot(RECHTS) * 0.42 + 40.0), 3) == 0 else 0
	v.draad([_w(-6.0 + s, 11.2, 1.0), _w(-4.6 + s, 8.6, 4.0), _w(0.2, 7.0, 5.6), _w(5.0 - s, 8.4, 4.4), _w(7.2 - s, 11.0, 1.4)], 1.75, "adder", "lus", {"kl": band})
	v.draad([_w(-8.0 + s, 5.0, 0.0), _w(-5.6 + s, 2.6, 4.4), _w(0.4, 1.4, 6.6), _w(6.2 - s, 2.8, 5.2), _w(9.4 - s, 5.4, 2.4), _w(10.8, 9.0, 1.6), _w(10.6, 12.0, 2.4)], 1.95, "adder", "lijf", {"kl": band})
	v.bol(_w(10.6, 13.6, 3.0), Vector3(2.9, 2.5, 2.7), "adder", "kop", {"vloei": 0.6})
	v.stempel(_w(10.6, 14.0, 3.0) + Vector3(1.9, 1.9, 1.9), ["d..d.d..d", ".dd...dd.", ".........", "...ddd..."], {"d": ["oog", 4]}, {"diep": 3.0})
	return v.klaar()

## Het bedje dat bij bonk uit het raampje van de kamer vliegt: 2 beeldjes, het tolt.
static func bedje(k: int) -> Art.Plaat:
	var v := V.Vat.new()
	v.T = Transform3D(Basis(VOOR, [0.35, 2.2][k]) * Basis(Vector3.UP, 0.4), Vector3(0, 2, 0))
	v.doos(Vector3(0, 0, 0), Vector3(4.2, 0.8, 2.6), "hout_d", "bed", {"rond": 0.3})
	v.doos(Vector3(0.8, 1.2, 0), Vector3(3.3, 0.7, 2.5), "blauw", "deken", {"rond": 0.5})
	v.doos(Vector3(-3.0, 1.3, 0), Vector3(0.9, 0.7, 1.8), "wit", "kussen", {"rond": 0.5})
	for q: Array in [[-3.6, -2.0], [3.6, -2.0], [-3.6, 2.0], [3.6, 2.0]]: v.staf(Vector3(q[0], -0.6, q[1]), Vector3(q[0], -2.0, q[1]), 0.5, 0.45, "hout_d", "poot")
	return v.klaar()

## Zo veel letters tegelijk: Punt is heel even iets waar geen woord voor is. Half tegel, half kegel, met een hoek te veel, en zijn sjaal om. 2 beeldjes. (0, 0) = zijn voetpunt.
static func raar(k: int) -> Art.Plaat:
	var t := Penseel.new(64, 64)
	var vel_ := [Color("#FFF3E0"), Color("#FBE8D0"), Color("#E9D0B8"), Color("#CFB3A0")]
	var stekel := [Color("#C1A894"), Color("#A48268"), Color("#8B6B5E"), Color("#6B5147")]
	var z := 1.0 if k == 0 else -1.0
	t.vh([[20, 58], [16 - z * 3, 40], [8, 34 + z * 4], [15, 24], [13 - z * 2, 10], [25, 15], [34 + z * 4, 5], [39, 17], [53, 14 - z * 4], [48, 29], [57, 38 + z * 3], [45, 43], [46 + z * 3, 59]], stekel, {"toon": 1})
	for q: Array in [[18, 12, 13, 4], [33, 9, 35, 1], [50, 16, 58, 10], [54, 36, 62, 35], [11, 33, 3, 33]]: t.st([[q[0], q[1]], [q[2], q[3]]], 2.6, stekel, {"toon": 2})
	t.vh([[22, 52], [20, 36], [17, 27], [27, 20], [40, 21], [45, 30], [42, 40], [42, 53]], vel_, {"toon": 1})
	t.vh([[20, 42], [43, 39], [44, 46], [21, 49]], [Color("#E68F6E"), Color("#D26E49"), Color("#AD5C3F")], {"toon": 1})
	for x in [24, 31, 38]: t.vh([[x, 41.6], [x + 3, 41.2], [x + 4, 47.4], [x + 1, 47.8]], [Color("#CDE8DB")], {"toon": 0, "glad": true, "lijn": false, "op": true})
	for q: Array in ([[25, 29, 3.0, 3.6], [38, 25, 4.4, 5.0]] if k == 0 else [[26, 25, 4.4, 5.0], [38, 30, 3.0, 3.6]]):
		t.ov(q[0], q[1], q[2], q[3], [Color("#4F3D37")], {"toon": 0, "glad": true})
		t.ov(q[0] + 1, q[1] - 1.4, 1.4, 1.5, [Color.WHITE], {"toon": 0, "glad": true, "lijn": false})
	t.ov(32, 33, 2.4, 1.9, [Color("#8B756D"), Color("#6B5147")], {"toon": 1})
	t.st([[28, 37], [31, 36 + z], [34, 37], [37, 36 - z]], 1.1, [Color("#4F3D37")], {"toon": 0, "glad": true, "lijn": false})
	return op_grond(van_beeld(t.klaar(), -32, -58), 0, 1, 18, 5)

# ------------------------------------------------------------------------------------------ hoofdstukje 17: de kikker

## De tong van de kikker in de put: hij schiet naar links uit, naar de zegel, en blijft plakken. 3 lengtes. (0, 0) = zijn bek.
static func tong(k: int) -> Art.Plaat:
	var l: float = [20.0, 46.0, 72.0][k]
	var t := Penseel.new(90, 34)
	var roze := [Color("#F9B9BE"), Color("#EE929C"), Color("#CB6C7C")]
	t.slinger([[84, 12], [84 - l * 0.35, 8], [84 - l * 0.7, 10], [84 - l, 14]], 2.8, roze, {"toon": 1})
	t.ov(84 - l, 14.5, 4.2, 3.6, roze, {"bol": true, "toon": 1})
	return van_beeld(t.klaar(), -84, -12)

## Het aanplakbord in de zomer: geen sneeuw meer, een beetje bloesem, en de twee bladen van de winter hangen er nog, wat verbleekt. Streepjes: de zinnen zet het spel erop als het blad groot in beeld komt. (0, 0) = midden onder de poten.
static func prikbord() -> Art.Plaat:
	var t := Penseel.new(84, 84)
	var hout := [Color("#D9A873"), Color("#B98555"), Color("#966944"), Color("#754F38")]
	for x: float in [16.0, 68.0]: t.bk(x - 3, 44, x + 3, 81, hout, {"toon": 1, "rond": 0.6})
	t.bk(6, 16, 78, 62, hout, {"toon": 1, "rond": 1.6})
	t.bk(10, 20, 74, 58, [Color("#DDBB8C"), Color("#CFA877"), Color("#B58D62")], {"toon": 1, "glad": true})
	t.vh([[2, 17], [8, 8], [76, 8], [82, 17]], [Color("#EE8A80"), Color("#D9665C"), Color("#B54D4E")], {"toon": 1})
	for x in range(10, 78, 9): t.st([[x - 1, 9], [x - 3, 16]], 1.0, [Color("#B54D4E")], {"toon": 0, "glad": true, "lijn": false, "op": true})
	var papier := [Color("#FFFBF0"), Color("#F8EEDB"), Color("#E3D3BE")]
	t.vh([[13, 24], [39, 22.5], [40, 53], [14, 55]], papier, {"toon": 1})
	t.vh([[44, 23], [70, 24.5], [69, 55], [43, 53.5]], papier, {"toon": 1})
	for q: Array in [[26, 24.5, Color("#6C9AD4")], [57, 25, Color("#D9665C")]]: t.ov(q[0], q[1], 1.8, 1.8, [(q[2] as Color).lightened(0.2), q[2], (q[2] as Color).darkened(0.2)], {"toon": 1, "glad": true})
	for i in 4:
		t.st([[18, 32 + i * 5.4], [(35 if i < 3 else 27), 31.4 + i * 5.4]], 1.5, [Color("#A99DB2")], {"toon": 0, "glad": true, "lijn": false, "op": true})
		t.st([[48, 32 + i * 5.4], [(65 if i < 3 else 57), 32.6 + i * 5.4]], 1.5, [Color("#A99DB2")], {"toon": 0, "glad": true, "lijn": false, "op": true})
	for q: Array in [[14, 9], [31, 7], [62, 8], [72, 13], [47, 60], [21, 59]]: t.ov(q[0], q[1], 2.2, 1.6, [Color("#FFF3F6"), Color("#F9CBD8"), Color("#E7A4B8")], {"bol": true, "toon": 1})
	return op_grond(van_beeld(t.klaar(), -42, -80), -3, 0, 34, 6)

## Punt als zegel, zo klein als hij op een neus past (dezelfde als in vos@doet en poes@doet, `scheel` en `zegel`): hij dwarrelt. 0 van voren, 1 schuin, 2 op zijn kant, 3 schuin de andere kant op.
static func zegeltje(k: int) -> Art.Plaat:
	const Doet := preload("res://kern/dieren/vos@doet.gd")
	var bron := Teken.vel(Doet.ZEGEL, Doet.ZEGEL_K).img
	var b: int = [11, 7, 3, 7][k]
	var img := Image.create_empty(15, 17, false, Image.FORMAT_RGBA8)
	for y in 11: for x in b:
		var bx := int((x + 0.5) * 11.0 / b)
		var c := bron.get_pixel(bx if k != 3 else 10 - bx, y)
		var scheef := [0, x / 3, 0, (b - 1 - x) / 3][k] as int
		img.set_pixel(7 - b / 2 + x, 3 + y + scheef, c.darkened([0.0, 0.05, 0.12, 0.10][k]))
	return van_beeld(img, -7, -8)

## De z plakt aan het bordje: tik je erop, dan rekt er een draad lijm uit, en hij floept terug. 3 lengtes, naar rechtsboven. (0, 0) = het bordje.
static func lijm(k: int) -> Art.Plaat:
	var l: float = [9.0, 19.0, 30.0][k]
	var wit := [Color("#FFFFFF"), Color("#EEF3F2"), Color("#C7D6D6")]
	var t := Penseel.new(44, 40)
	var e := Vector2(5 + l, 34 - l * 0.8)
	t.slinger([[5, 34], [5 + l * 0.4, 35 - l * 0.28], [e.x, e.y]], 3.4 - k * 0.8, wit, {"toon": 1})
	t.ov(5, 34, 4.2, 3.0, wit, {"bol": true, "toon": 1})
	t.ov(e.x, e.y, 3.2, 2.8, wit, {"bol": true, "toon": 1})
	return van_beeld(t.klaar(), -5, -34)

## De rook uit de schoorsteen van Das krult in de vorm van een slakkenhuis. 3 beeldjes: hij rolt zich op. Zelfde nulpunt als het ding `damp` op beekweg (de schoorsteen).
static func rookslak(k: int) -> Art.Plaat:
	var t := Penseel.new(44, 56)
	var wit := [Color("#FFFFFF"), Color("#F6F3F8"), Color("#DAD4E2"), Color("#BDB5CC")]
	var tot := [3.4, 7.6, 12.2][k] as float
	var m := Vector2(22, 22)
	var n := int(tot * 6.0)
	var buiten := m.y + (1.6 + (n / 6.0) * 1.34) * 0.94          # waar de buitenste winding onderaan begint: daar komt de sliert uit de schoorsteen bij
	t.slinger([[20, 54], [18, lerpf(54.0, buiten, 0.5)], [m.x, buiten]], 4.4, wit, {"toon": 1})
	for i in range(n, -1, -1):                                # van buiten naar binnen, dan ligt de binnenste winding bovenop
		var a := 1.57 - (n - i) / 6.0
		var r := 1.6 + (i / 6.0) * 1.34
		t.ov(m.x + cos(a) * r, m.y + sin(a) * r * 0.94, 2.9 if i > 6 else 2.3, 2.7 if i > 6 else 2.1, wit, {"bol": true, "toon": 1, "lijn": i % 5 == 0})
	return van_beeld(t.klaar(), -20, -54)

## De heel kleine brief uit het brievenbusje: de mier neemt hem mee (houding draagt).
static func minibrief() -> Art.Plaat: return van_beeld(Teken.vel(["bbbbbbbbb", "bwpwwwwrb", "bwwpwpwwb", "bwwwpwwwb", "bwwwwwwwb", "bbbbbbbbb"], {"b": Color("#9C8F9A"), "w": Color("#FFFDF6"), "p": Color("#DAD0CC"), "r": Color("#DE6B60")}).img, -4, -6)

## De neus van Punt steekt door een bordje: 0 zijn neus, 1 hij snuift. Groot, want de bordjes staan groot in beeld. (0, 0) = het midden van het gat.
static func neusgat(k: int) -> Art.Plaat:
	var t := Penseel.new(56, 50)
	var hout := [Color("#8D6752"), Color("#6F4F3E")]
	t.vh([[10, 26], [17, 14], [15, 7], [27, 11], [36, 5], [39, 14], [49, 19], [43, 27], [47, 38], [35, 37], [26, 45], [21, 36], [9, 37]], [Color("#4B3A3A")], {"toon": 0, "glad": true})
	for q: Array in [[16, 15, 7, 9], [38, 13, 47, 6], [44, 30, 53, 33], [22, 38, 17, 47]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.2, hout, {"toon": 1, "glad": true, "lijn": false})
	var vel_ := [Color("#FFF3E0"), Color("#FBE8D0"), Color("#E9D0B8"), Color("#CFB3A0")]
	t.ov(28, 27, 13.5, 11.0, vel_, {"bol": true, "toon": 1})
	t.ov(28, 23 - k, 7.0, 5.6, [Color("#9C8378"), Color("#7D645B"), Color("#634A43"), Color("#4F3D37")], {"bol": true, "toon": 1})
	t.ov(30.5, 21 - k, 1.8, 1.2, [Color("#D9C6BC")], {"toon": 0, "glad": true, "lijn": false})
	t.st([[28, 28 - k], [28, 31]], 1.3, [Color("#8A6456")], {"toon": 0, "glad": true, "lijn": false})
	t.slinger([[22, 31], [25, 33.5], [28, 31.5], [31, 33.5], [34, 31]], 1.3, [Color("#8A6456")], {"toon": 0, "glad": true, "lijn": false})
	if k == 1: for q: Array in [[44, 20, 49, 17], [45, 25, 51, 25]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.3, [Color("#FFFFFF")], {"toon": 0, "glad": true})
	return van_beeld(t.klaar(), -28, -26)

# ------------------------------------------------------------------------------------------ hoofdstukje 20: de plas

## Het briefje van de reiger: 0 tot en met 2 dwarrelt het naar Kat, "dicht" ligt het gevouwen op de steiger, "open" is het dicht beschreven.
static func briefje(hoe: String) -> Art.Plaat:
	var wit := [Color("#FFFFFF"), Color("#FBF7EE"), Color("#E4DDD8"), Color("#C4BAC2")]
	var t := Penseel.new(44, 40)
	match hoe:
		"0": t.vh([[12, 14], [30, 11], [32, 22], [14, 26]], wit, {"toon": 1})
		"1": t.vh([[11, 18], [30, 13], [33, 18], [13, 24]], wit, {"toon": 2})
		"2": t.vh([[14, 11], [31, 16], [28, 27], [11, 21]], wit, {"toon": 1})
		"dicht":
			t.vh([[9, 22], [26, 16], [36, 21], [19, 28]], wit, {"toon": 1})
			t.st([[16, 22.6], [26, 19]], 1.1, [Color("#8FA0C0")], {"toon": 0, "glad": true, "lijn": false, "op": true})
		"open":
			t.vh([[7, 20], [24, 9], [39, 17], [22, 31]], wit, {"toon": 1})
			t.st([[15.5, 14.6], [30.5, 24]], 1.0, [wit[2]], {"toon": 0, "glad": true, "lijn": false, "op": true})
			for i in 6: t.st([[11 + i * 2.5, 19.6 + i * 1.55], [21 + i * 2.5, 13 + i * 1.55]], 0.9, [Color("#8FA0C0")], {"toon": 0, "glad": true, "lijn": false, "op": true})
	return van_beeld(t.klaar(), -22, -20) if not hoe in ["dicht", "open"] else op_grond(van_beeld(t.klaar(), -22, -22), 0, 2, 15, 7)

## De fles. "staat": op de steiger, leeg, de kurk ernaast; "vol": met het bordje erin en de kurk erop; 0, 1 en 2: hij dobbert, half onder water, met een kring; "ver": heel klein.
static func fles(hoe: String) -> Art.Plaat:
	if hoe == "ver":
		return van_beeld(Teken.vel(["......kk.", "..gggg...", ".gGppgg..", "..gggg...", "wwwwwwwww", ".ww..www."], {"k": Color("#B9794F"), "g": Color("#A9D6CC"), "G": Color("#DDF3EC"), "p": Color("#F1D6AA"), "w": Color("#D9F1F8")}).img, -4, -4)
	var v := V.Vat.new()
	var drijft := hoe in ["0", "1", "2"]
	if drijft: v.T = Transform3D(Basis(VOOR, 1.12 + [0.0, 0.10, -0.08][int(hoe)]), Vector3(0, [0.4, 0.9, 0.2][int(hoe)], 0)) * Transform3D(Basis.IDENTITY, Vector3(0, -6.0, 0))
	var glas := func(q: Vector3, n: Vector3) -> Variant:
		if hoe != "staat" and q.y > 2.0 and q.y < 9.0 and absf(q.dot(RECHTS)) < 2.2 and n.dot(Vector3(1, 1, 1)) > 0.5: return ["plank", 3 if q.y > 3.0 else 4]
		return -2 if q.dot(RECHTS) > 1.6 and q.y > 2.0 and q.y < 9.5 else 0
	v.draai(Vector3.ZERO, V.lijn([[0, 0], [3.5, 0], [3.8, 1.0], [3.8, 9.0], [2.6, 11.4], [1.5, 12.8], [1.5, 15.2]], 3) + [[1.9, 15.3], [1.9, 16.1], [0, 16.1]], "mint" if false else "glas", "fles", {"rond": 0.12, "kl": glas})
	if hoe != "staat": v.bus(Vector3(0, 17.0, 0), 1.3, 1.3, 1.5, "hout", "kurk", {"rond": 0.25})
	var p := v.klaar()
	if hoe == "staat":
		var w := V.Vat.new()
		w.T = Transform3D(Basis(VOOR, 1.5), _w(8.0, 1.3, 1.0))
		w.bus(Vector3.ZERO, 1.3, 1.3, 1.5, "hout", "kurk", {"rond": 0.25})
		return stapel([[vlek(0, 1, 13, 5), 0, 0], [p, 0, 0], [w.klaar(), 0, 0]])
	if not drijft: return op_grond(p, -1, 1, 10, 4)
	var k := int(hoe)
	var t := Penseel.new(70, 26)
	t.ring(35, 11, 25.0 + k, 6.6 + k * 0.5, 1.2, [Color("#E4F6FB")], {"toon": 0, "glad": true, "lijn": false, "van": 12, "tot": 168})
	t.ring(35, 10, 20.0 - k, 4.4, 1.2, [Color("#BFE6F2")], {"toon": 0, "glad": true, "lijn": false, "van": 0, "tot": 180})
	return stapel([[tot(p, 2), 0, 0], [van_beeld(t.klaar(false), -35, -10), 0, 0]])

## Een blauwe bel uit de pan met inkt, die op de neus van Das knapt. 0 klein, 1 groot, 2 pats.
static func bel(k: int) -> Art.Plaat:
	var inkt := [Color("#A9C4F2"), Color("#6C93DC"), Color("#4F78C4"), Color("#3E63B4")]
	var t := Penseel.new(40, 40)
	if k < 2:
		var r: float = [5.0, 9.6][k]
		t.ov(20, 20, r, r, inkt, {"bol": true, "toon": 1})
		t.ov(20 + r * 0.36, 20 - r * 0.42, r * 0.24, r * 0.2, [Color("#FFFFFF")], {"toon": 0, "glad": true, "lijn": false})
	else:
		for i in 9:
			var a := TAU * i / 9.0
			t.ov(20 + cos(a) * 13.0, 20 + sin(a) * 11.0, 2.3 - (i % 3) * 0.5, 2.3 - (i % 3) * 0.5, inkt, {"bol": true, "toon": 2})
		t.ov(20, 21, 6.0, 4.4, inkt, {"toon": 2})
	return van_beeld(t.klaar(), -20, -20)

## Wat er in het water te zien is: dezelfde plaat op zijn kop, in de kleur van de plas, met golfjes erdoor. 2 beeldjes. (0, 0) = de waterkant eronder.
static func _spiegel(p: Art.Plaat, k: int) -> Art.Plaat:
	var b := p.img.get_width()
	var h := p.img.get_height()
	var uit := Image.create_empty(b + 6, h, false, Image.FORMAT_RGBA8)
	var water := Color("#7EC6DE")
	for y in h:
		var schuif_ := roundi(sin(y * 0.62 + k * PI) * (0.6 + 1.5 * y / float(h)))
		if posmod(y + k * 2, 9) == 8 and y > 4: continue                   # een golfje ertussendoor
		for x in b:
			var c := p.img.get_pixel(x, h - 1 - y)
			if c.a < 0.5: continue
			var d := c.lerp(water, [0.34, 0.40, 0.46, 0.52][mini(3, y * 4 / h)])
			d = Color(roundf(d.r * 26.0) / 26.0, roundf(d.g * 26.0) / 26.0, roundf(d.b * 26.0) / 26.0)
			if y > h * 0.84 and (x + y) % 2: continue
			uit.set_pixel(x + 3 + schuif_, y, d)
	return Art.Plaat.new(uit, p.dx - 3, 0)

static func spiegel_(wat: String, k: int) -> Art.Plaat:
	match wat:
		"tegel": return _spiegel(uit_kast("plekken/zomerstoep/dingen", "tegelpunt#0"), k)
		"zegel": return _spiegel(uit_kast("plekken/zomerstoep/dingen", "zegelpunt#%d" % (k * 2)), k)
		"kegels": return _spiegel(stapel([[_om_nul(uit_kast("plekken/dorpskermis/dingen", "kegels#0")), -18, 0], [_om_nul(uit_kast("plekken/dorpskermis/dingen", "kegelpunt#2")), 70, 0]]), k)
		"punt": return _spiegel(stapel([[uit_kast("beeld/dieren/egel@punt", "egel@punt/rust/0"), 0, 0], [Teken.vel(["tt", "tT", "TT"], {"t": Color("#F08A94"), "T": Color("#D9646F")}), 13, 0]]), k)
	return _spiegel(stapel([[uit_kast("beeld/dieren/poes@speler", "poes@speler/rust/3", LOS), 28, 0], [uit_kast("beeld/dieren/egel@punt", "egel@punt/rust/0"), -22, 0]]), k)

static func _om_nul(p: Art.Plaat) -> Art.Plaat: return Art.Plaat.new(p.img, -p.img.get_width() / 2, -p.img.get_height())
const LOS := "res://../../spellen/los/spel/"      ## de map van Los ernaast

static func dingen() -> Dictionary:
	var d := {"hamer": hamer, "pan_inkt": Kok.pan.bind("inkt")}
	for n in 4: d["kamer#%d" % n] = kamer.bind(n)
	for n in 3: d["spijker#%d" % n] = spijker.bind(n)
	for h in ["tafel", "haak0", "haak1", "haak2", "haak3"]: d["pet_" + h] = pet.bind(h)
	d["adder_slaapt"] = adder.bind(false)
	d["adder_oog"] = adder.bind(true)
	for n in 2: d["adder_sjaal#%d" % n] = adder_sjaal.bind(n)
	for n in 2: d["bedje#%d" % n] = bedje.bind(n)
	for n in 2: d["punt_raar#%d" % n] = raar.bind(n)
	d["prikbord"] = prikbord
	for n in 4: d["zegeltje#%d" % n] = zegeltje.bind(n)
	for n in 3: d["lijm#%d" % n] = lijm.bind(n)
	for n in 3: d["rookslak#%d" % n] = rookslak.bind(n)
	d["minibrief"] = minibrief
	for n in 2: d["neus_door#%d" % n] = neusgat.bind(n)
	for n in 3: d["briefje#%d" % n] = briefje.bind(str(n))
	for h in ["dicht", "open"]: d["briefje_" + h] = briefje.bind(h)
	for n in 4: d["vlag#%d" % n] = vlag.bind(n)
	for n in 3: d["tong#%d" % n] = tong.bind(n)
	for n in 3: d["fles#%d" % n] = fles.bind(str(n))
	for h in ["staat", "vol", "ver"]: d["fles_" + h] = fles.bind(h)
	for n in 3: d["inktbel#%d" % n] = bel.bind(n)
	return d

static func spiegels() -> Dictionary:
	var d := {}
	for w in ["tegel", "zegel", "kegels", "punt", "samen"]: for n in 2: d["spiegel_%s#%d" % [w, n]] = spiegel_.bind(w, n)
	return d
