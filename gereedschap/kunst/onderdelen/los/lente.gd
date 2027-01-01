# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://onderdelen/los/basis.gd"
## Verhaal 3 (lente): wat de plekken erf, lentewei, molenberg en spoorlijn nog niet hadden. Een ding dat op een ander ding past leent de vorm uit de kast, en heeft dan hetzelfde nulpunt.
const VILT := [Color("#AEB97F"), Color("#8E9A62"), Color("#748049"), Color("#5C6739")]
const LINT := [Color("#EC8379"), Color("#D8615C"), Color("#B34A4C")]

static func _om_kleur(p: Art.Plaat, f: Callable) -> Art.Plaat:
	var img: Image = p.img.duplicate()
	for y in img.get_height(): for x in img.get_width():
		var c := img.get_pixel(x, y)
		if c.a > 0.0: img.set_pixel(x, y, f.call(x, y, c))
	return Art.Plaat.new(img, p.dx, p.dy)

# ------------------------------------------------------------------------------------------ hoofdstukje 11: het nest

## Het nest van het erf, maar leeg; met `ei`: er ligt er een in, van Kip.
static func nest(ei := false) -> Art.Plaat:
	var p := uit_kast("plekken/erf/dingen", "nest#0")
	var stro := [Color("#7B5A41"), Color("#694A37"), Color("#8E6A48"), Color("#5B4033")]
	var is_ei := func(c: Color) -> bool: return c.v > 0.78 and c.s < 0.30
	var leeg := _om_kleur(p, func(x: int, y: int, c: Color) -> Color:
		if y < 20 or y > 42 or x < 22 or x > 72: return c
		var ei_hier: bool = is_ei.call(c)
		if not ei_hier:                                       # ook het lijntje om de eieren
			for q: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: if is_ei.call(p.img.get_pixelv(Vector2i(x, y) + q)): ei_hier = true
		if not ei_hier: return c
		return stro[mini(3, int(Ruis.punt(x / 2, y, 7) * 4.0))] if Ruis.punt(x / 3, y, 3) < 0.84 else Color("#C79A55"))
	if not ei: return leeg
	var v := V.Vat.new()
	v.bol(Vector3(0, 2.6, 0), Vector3(2.5, 3.3, 2.5), "room", "ei", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return ["deeg", 3] if Ruis.punt(floori(q.x * 1.3 + 20), floori(q.y * 1.3 + 20), 6) > 0.86 else 0})
	return stapel([[leeg, 0, 0], [tot(v.klaar(), -1), -4, -23]])

## Een kleine mesthoop om naast het nest te leggen. Met `spoor`: er loopt een rijtje heel kleine pootjes op, dat halverwege ophoudt.
static func mesthoopje(spoor: bool) -> Art.Plaat:
	var v := V.Vat.new()
	var kl := func(q: Vector3, _n: Vector3) -> Variant:
		var n := Ruis.punt(floori(q.x * 1.1 + 40), floori(q.y * 1.6 + 40), 5)
		if Ruis.punt(floori((q.x - q.z) * 0.9 + 40), floori(q.y * 1.3 + 30), 9) > 0.87: return ["stro", 3]
		return 1 if n < 0.26 else (-1 if n > 0.80 else 0)
	v.bol(Vector3(0, 1.0, 0), Vector3(10.6, 6.0, 9.6), "mest", "hoop", {"vloei": 3.0, "kl": kl})
	v.bol(Vector3(-1.4, 7.0, -1.4), Vector3(6.6, 6.4, 6.4), "mest", "hoop", {"vloei": 3.0, "kl": kl})
	v.bol(Vector3(-1.0, 12.0, -1.0), Vector3(3.4, 3.4, 3.4), "mest", "hoop", {"vloei": 2.0, "kl": kl})
	for q: Array in [[9, 2, 4, 13, 1, 6], [2, 3, 9, 1, 1, 13], [-3, 12, 3, -6, 15, 4], [5, 8, 1, 9, 10, -1]]: v.staf(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5]), 0.34, 0.24, "stro", "halm%d" % q[0])
	var p := v.klaar()
	if spoor:
		for q: Array in [[-6, 13], [1, 8], [3, 1], [10, -4], [11, -11]]:
			for d: Array in [[0, 0, 0], [1, 0, 0], [2, 0, 0], [0, 1, 0], [1, 1, 0], [2, 1, 0], [-1, -2, 0], [1, -3, 0], [3, -2, 0], [0, 2, 1], [1, 2, 1], [2, 2, 1]]:
				var w := Vector2i(q[0] + d[0] - p.dx, q[1] + d[1] - p.dy)
				if w.x >= 0 and w.y >= 0 and w.x < p.img.get_width() and w.y < p.img.get_height() and p.img.get_pixelv(w).a > 0.0: p.img.set_pixelv(w, [Color("#2A1916"), Color("#E2BE98")][d[2]])
	return op_grond(p, -2, 4, 27, 12)

static func vlieg(k: int) -> Art.Plaat:
	var kl := {"z": Color("#4A3F47"), "w": Color(0.93, 0.96, 1.0, 0.85), "r": Color("#8C7B8E")}
	return van_beeld(Teken.vel(["..www..www.", ".wwww.wwww.", "..wwwwwww..", "..zzzzzzrr.", ".zzzzzzzrr.", "..zzzzzzz..", "..z..z..z.."] if k == 0 else ["...........", "...........", "wwww...wwww", "wwzzzzzzrrw", ".zzzzzzzrr.", "..zzzzzzz..", "...z..z.z.."], kl).img, -5, -5)

## Kip zit in de drinkbak tot aan haar nek: dit komt over haar heen. De voorkant van de bak, en het water met een kring. Zelfde nulpunt als het ding `drinkbak` op het erf; Kip staat op 8 px links en 12 px hoger dan dat nulpunt.
static func bak_voor(k: int) -> Art.Plaat:
	var p := uit_kast("plekken/erf/dingen", "drinkbak#0")
	var img: Image = p.img.duplicate()
	for x in img.get_width():
		# de lengte-as van de bak loopt schuin omlaag naar rechts
		var as_ := 11.5 + (x - 18.5) * 0.476 if x < 69 else 31.0
		for y in img.get_height():
			if y < as_ or x < 11: img.set_pixel(x, y, Color(0, 0, 0, 0))
	for q: Array in ([[38, 21, 17.0, 8.0], [38, 21, 21.0, 10.4]] if k == 0 else [[38, 21, 19.0, 9.2]]):
		for a in 90:
			var r := a / 90.0 * TAU
			var v := Vector2i(roundi(q[0] + cos(r) * q[2]), roundi(q[1] + sin(r) * q[3]))
			if v.x >= 0 and v.y >= 0 and v.x < img.get_width() and v.y < img.get_height():
				var c := img.get_pixelv(v)
				if c.a > 0.0 and c.b > c.r + 0.12: img.set_pixelv(v, Color("#E9F8FC"))
	return Art.Plaat.new(img, p.dx, p.dy)

static func spetters(k: int) -> Art.Plaat:
	var t := Penseel.new(56, 40)
	for q: Array in ([[10, 26, 2.2], [18, 14, 2.6], [28, 8, 3.0], [39, 13, 2.4], [47, 25, 2.0]] if k == 0 else [[4, 30, 1.6], [14, 7, 2.0], [28, 3, 2.0], [43, 7, 1.8], [52, 29, 1.4], [23, 18, 1.4], [34, 19, 1.4]]):
		t.ov(q[0], q[1], q[2] * 0.8, q[2], [Color("#E4F6FB"), Color("#A6D9EA"), Color("#7BBFDB")], {"bol": true, "toon": 1})
	return van_beeld(t.klaar(), -28, -34)

# ------------------------------------------------------------------------------------------ hoofdstukje 12: de boem

## De hoed van Vos. draai = graden; 0 staat hij recht. (0, 0) = het midden van de rand.
static func _hoed(draai: float, maat := 1.0, plat := 0.30) -> Art.Plaat:
	var t := Penseel.new(60, 60)
	var a := deg_to_rad(draai)
	var om := func(x: float, y: float) -> Array:
		var q := (Vector2(x, y) * maat).rotated(a)
		return [30 + q.x, 32 + q.y]
	t.st([om.call(9, -4), om.call(14, -13), om.call(19, -18)], 2.6 * maat, LINT, {"toon": 1})
	t.ov(30, 32, 18 * maat, 18 * plat * maat, [VILT[1], VILT[2], VILT[3]], {"toon": 1, "hoek": draai})
	t.vh([om.call(-11, -1), om.call(-10.5, -10), om.call(-7, -15.4), om.call(-2, -14), om.call(3, -14.4), om.call(8, -15.2), om.call(10.6, -9), om.call(11, -1), om.call(6, 1.4), om.call(0, 2.2), om.call(-6, 1.4)], VILT, {"toon": 1})
	t.vh([om.call(-11, -5), om.call(0, -2.6), om.call(11, -5), om.call(11.2, -1), om.call(6, 1.4), om.call(0, 2.2), om.call(-6, 1.4), om.call(-11.2, -1)], LINT, {"toon": 1, "lijn": false})
	return van_beeld(t.klaar(), -30, -32)

static func hoed(k: int) -> Art.Plaat: return _hoed([-14.0, 62.0, 158.0, 246.0][k])
## Op Punt geland: over zijn ogen heen. (0, 0) = zijn voetpunt.
static func hoed_punt() -> Art.Plaat: return schuif(_hoed(7.0, 1.12), 9, -24)

## Punt is dieper onder de hoed gekropen: je ziet alleen zijn voeten nog. In plaats van Punt. (0, 0) = zijn voetpunt.
static func hoed_diep() -> Art.Plaat:
	var t := Penseel.new(50, 24)
	for x: float in [15.0, 33.0]: t.ov(x, 15, 5.0, 3.2, [Color("#F0CBB6"), Color("#E3B39C"), Color("#C4927F")], {"bol": true, "toon": 1})
	for q: Array in [[7, 12, 3, 8], [12, 11, 10, 5], [38, 11, 41, 5], [43, 12, 47, 8]]: t.st([[q[0], q[1]], [q[2], q[3]]], 2.2, [Color("#B59985"), Color("#8B6B5E")], {"toon": 1})
	return stapel([[vlek(0, 2, 23, 7), 0, 0], [van_beeld(t.klaar(), -25, -14), 0, 0], [_hoed(-3.0, 1.45, 0.34), 1, -7]])

## Bloesem tussen de stekels van Punt. (0, 0) = het anker rug.
static func bloesem() -> Art.Plaat:
	var t := Penseel.new(44, 32)
	var i := 0
	for q: Array in [[8, 17], [14, 9], [20, 14], [27, 7], [31, 14], [13, 20], [24, 21], [36, 20], [6, 24], [19, 25]]:
		var roze := [[Color("#FFF3F6"), Color("#F9CBD8"), Color("#E7A4B8")], [Color("#FFFFFF"), Color("#FBE0E8"), Color("#EBB9C9")]][i % 2] as Array
		t.ov(q[0], q[1], 2.9, 2.2, roze, {"bol": true, "toon": 1, "hoek": i * 47.0})
		t.stip([[q[0], q[1]]], Color("#F0A8BC"))
		i += 1
	return van_beeld(t.klaar(), -20, -12)

## De gieter. 0 staat, 1 en 2 giet hij (de straal beweegt). (0, 0) = waar hij staat; gieten doet hij naar rechts, het water komt 30 px naar rechts neer.
static func gieter(k: int) -> Art.Plaat:
	var v := V.Vat.new()
	if k > 0: v.T = Transform3D(Basis(VOOR, -0.62), Vector3(0, 9.0, 0))
	v.draai(Vector3.ZERO, [[0, 0], [4.4, 0], [4.7, 0.6], [4.4, 7.4], [4.0, 8.0], [3.4, 8.0], [3.4, 6.6], [0, 6.6]], "staal", "romp", {"rond": 0.14, "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["blauw", 3] if q.y < 7.0 and Vector2(q.x, q.z).length() > 3.9 else 0})
	v.staf(RECHTS * 3.6 + Vector3(0, 1.8, 0), RECHTS * 9.6 + Vector3(0, 7.2, 0), 0.85, 0.55, "blauw", "tuit")
	v.draai(RECHTS * 10.0 + Vector3(0, 7.5, 0), [[0, -0.6], [0.6, -0.6], [1.9, 0.7], [0, 1.1]], "staal", "broes", {"hoek": Vector3(0, 0, 0), "rond": 0.1})
	v.draad([RECHTS * -3.8 + Vector3(0, 2.0, 0), RECHTS * -7.6 + Vector3(0, 4.4, 0), RECHTS * -6.6 + Vector3(0, 9.0, 0), RECHTS * -2.0 + Vector3(0, 9.8, 0)], 0.5, "staal", "oor")
	var p := v.klaar()
	if k == 0: return op_grond(p, -1, 1, 15, 6)
	var l: Array = [[p, 0, -12]]
	var t := Penseel.new(40, 50)
	for i in 5:
		var x := 6.0 + i * 3.2
		var af := (k * 3 + i * 5) % 7
		for j in 5:
			var y := 2.0 + j * 9.0 + af
			if y < 46.0: t.st([[x + j * 1.0, y], [x + j * 1.0 + 0.6, y + 4.0]], 1.2, [Color("#BFE6F2")], {"toon": 0, "glad": true, "lijn": false})
	l.append([van_beeld(t.klaar(false), 0, 0), 22, -38])
	return stapel(l)

## Een madeliefje dat tussen de stekels van Punt opkomt. (0, 0) = het anker rug.
static func madelief(k: int) -> Art.Plaat:
	var t := Penseel.new(18, 24)
	t.st([[9, 22], [9 + k, 12]], 1.4, [Color("#7DB85E"), Color("#5F9A4C")], {"toon": 0, "glad": true})
	for i in 7:
		var a := TAU * i / 7.0 + k * 0.3
		t.ov(9 + k + cos(a) * 4.0, 8 + sin(a) * 3.4, 2.2, 2.0, [Color("#FFFDF8"), Color("#E6E2EE")], {"toon": 0})
	t.ov(9 + k, 8, 2.4, 2.1, [Color("#FBD86C"), Color("#EDB54A")], {"toon": 0, "bol": true})
	return van_beeld(t.klaar(), -9, -20)

# ------------------------------------------------------------------------------------------ hoofdstukje 13: de verf

const VERF := {"blauw": [Color("#A9CFF0"), Color("#78AEE0"), Color("#5A8EC6")], "geel": [Color("#FCE389"), Color("#F4C94C"), Color("#D2A032")], "groen": [Color("#ABD995"), Color("#7FBF6A"), Color("#5E9C52")]}

## Een klodder verf op Punt (op het anker rug), met twee druipers.
static func klodder(kleur: String) -> Art.Plaat:
	var t := Penseel.new(30, 26)
	t.ov(15, 9, 10, 5.4, VERF[kleur], {"bol": true, "toon": 1})
	for q: Array in [[9, 8], [16, 13], [21, 7]]: t.st([[q[0], 9], [q[0], 9 + q[1]]], 3.2, VERF[kleur], {"toon": 1})
	t.ov(12, 7, 2.6, 1.4, [Color("#FFFFFF")], {"toon": 0, "glad": true, "lijn": false, "op": true})
	return van_beeld(t.klaar(), -15, -10)

static func neusdruppel(kleur: String) -> Art.Plaat:
	var t := Penseel.new(12, 14)
	t.ov(6, 7.5, 2.9, 3.4, VERF[kleur], {"bol": true, "toon": 1})
	t.st([[6, 2], [6, 6]], 1.6, VERF[kleur], {"toon": 1, "lijn": false})
	return van_beeld(t.klaar(), -6, -7)

# ------------------------------------------------------------------------------------------ hoofdstukje 14: de trein

## Vos in zijn locomotief: zijn kop, met hoed, steekt door het dak. Over het ding `trein` heen, zelfde nulpunt. 0 kijkt, 1 praat, 2 knippert.
static func vos_loco(k: int) -> Art.Plaat:
	var vos := uit_kast("beeld/dieren/vos@hoed", "vos@hoed/%s/3" % ["rust", "praatA", "knipper"][k])
	var img: Image = vos.img.duplicate()
	# alleen zijn kop: alles links van zijn wang (hij kijkt naar links), en niets van zijn lijf of staart
	for y in img.get_height(): for x in img.get_width():
		if y + vos.dy > -5 or x + vos.dx > 6: img.set_pixel(x, y, Color(0, 0, 0, 0))
	var kop := Art.Plaat.new(img, vos.dx, vos.dy)
	var t := Penseel.new(50, 22)
	t.ov(25, 11, 17.0, 6.4, [Color("#5E9C95"), Color("#4B857F"), Color("#35625F")], {"toon": 1})
	t.ov(25, 10.4, 14.0, 4.8, [Color("#3E3A4E")], {"toon": 0, "glad": true})
	var r := Penseel.new(50, 22)
	r.ring(25, 11, 17.0, 6.4, 3.0, [Color("#7BB3AC"), Color("#5E9C95"), Color("#35625F")], {"toon": 1, "van": 8, "tot": 172})
	return stapel([[van_beeld(t.klaar(), -25, -11), 21, -68], [kop, 33, -62], [van_beeld(r.klaar(), -25, -11), 21, -68]])

static func dingen() -> Dictionary:
	var d := {"nest_leeg": nest, "nest_ei": nest.bind(true), "mesthoopje": mesthoopje.bind(false), "mesthoopje_spoor": mesthoopje.bind(true), "hoed_punt": hoed_punt, "hoed_punt_diep": hoed_diep, "bloesem_punt": bloesem}
	for n in 2: d["vlieg#%d" % n] = vlieg.bind(n)
	for n in 2: d["bak_voor#%d" % n] = bak_voor.bind(n)
	for n in 2: d["spetters#%d" % n] = spetters.bind(n)
	for n in 4: d["hoed#%d" % n] = hoed.bind(n)
	for n in 3: d["gieter#%d" % n] = gieter.bind(n)
	for n in 2: d["madelief#%d" % n] = madelief.bind(n)
	for k in ["blauw", "geel", "groen"]:
		d["klodder_" + k] = klodder.bind(k)
		d["neusdruppel_" + k] = neusdruppel.bind(k)
	if FileAccess.file_exists(map_() + "beeld/dieren/vos@hoed.json"): for n in 3: d["vos_loco#%d" % n] = vos_loco.bind(n)
	return d
