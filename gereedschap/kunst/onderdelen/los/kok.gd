# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://onderdelen/los/basis.gd"
## De spullen van Koe de kok: haar kar, de pan en de pen, de lepel, een kom, en de wortel. De pan en de pen zijn die uit het huis van Das (plekken/dashuis), wat kleiner.

## De rode pan met de witte rand. `vol`: "soep", "inkt" of "" (leeg). r = straal.
static func _pan(v: V.Vat, m: Vector3, r: float, h: float, vol := "soep", deksel := false) -> void:
	var t := v.T
	v.T = t * Transform3D(Basis.IDENTITY, m)
	var rand := func(q: Vector3, _n: Vector3) -> Variant:
		var s := Vector2(q.x, q.z).length()
		if s < r * 0.90 and q.y < h - 0.5: return ["email", 5 if q.y > h * 0.6 else 6]                 # van binnen
		if q.y > h - 1.1: return ["email", 2]
		if absf(q.y - h * 0.66) < 0.30: return ["email", 3]
		return 0
	v.draai(Vector3.ZERO, [[0, 0], [r * 0.84, 0], [r * 0.96, r * 0.20], [r, h - 1.0], [r * 1.10, h - 0.8], [r * 1.10, h], [r * 0.90, h], [r * 0.86, 0.9], [0, 0.9]], "panrood", "pan", {"kl": rand, "rond": 0.12})
	if vol != "":
		var k := func(q: Vector3, _n: Vector3) -> Variant:
			if vol == "inkt": return -2 if Ruis.vlek(q.x * 2.0 + 9, q.z * 2.0, 3.0, 2) > 0.66 else 0
			var n := Ruis.punt(floori(q.x * 0.9 + 20), floori(q.z * 0.9 + 20), 11)
			if n < 0.13: return ["wortel", 3]
			if n < 0.24: return ["prei", 2]
			return -1 if Ruis.vlek(q.x * 2.0, q.z * 2.0, 3.0, 5) > 0.60 else 0
		v.bus(Vector3(0, h - 1.5, 0), 0.25, r * 0.93, r * 0.93, vol, "inhoud", {"rond": 0.05, "kl": k})
	for s: float in [-1.0, 1.0]: v.staf(RECHTS * s * r * 1.02 + VOOR * 1.0 + Vector3(0, h * 0.62, 0), RECHTS * s * (r + 1.5) + VOOR * 1.0 + Vector3(0, h * 0.62, 0), 0.75, 0.75, "greep", "greep%d" % s)
	if deksel: _deksel(v, Vector3(0, h, 0), r)
	v.T = t

static func _deksel(v: V.Vat, m: Vector3, r: float, kantel := 0.0) -> void:
	var t := v.T
	v.T = t * Transform3D(Basis(RECHTS, 0.0) * Basis(VOOR, kantel), m)
	v.draai(Vector3.ZERO, [[0, 0], [r * 1.08, 0], [r * 1.08, 0.5], [r * 0.80, 1.3], [r * 0.3, 1.9], [0, 2.0]], "panrood", "deksel", {"rond": 0.15, "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["email", 3] if absf(Vector2(q.x, q.z).length() - r * 1.02) < 0.28 else 0})
	v.bol(Vector3(0, 2.7, 0), Vector3(1.0, 0.8, 1.0), "greep", "knop")
	v.T = t

## De blauwe pen, van punt naar dop.
static func _pen(v: V.Vat, a: Vector3, b: Vector3, r: float) -> void:
	var l := (b - a).length()
	var w := (b - a) / l
	var op := func(u: float) -> Vector3: return a + w * l * u
	v.staf(op.call(0.02), op.call(0.17), r * 0.14, r * 0.66, "pengoud", "punt")
	v.staf(op.call(0.20), op.call(0.30), r * 0.74, r * 0.84, "greep", "grip")
	v.staf(op.call(0.33), op.call(0.345), r * 1.0, r * 1.0, "pengoud", "ring")
	v.staf(op.call(0.37), op.call(0.60), r * 0.98, r * 1.0, "penblauw", "lijf")
	v.staf(op.call(0.625), op.call(0.64), r * 1.08, r * 1.08, "pengoud", "ring2")
	v.staf(op.call(0.67), op.call(0.93), r * 1.06, r * 0.98, "penblauw", "dop")
	v.staf(op.call(0.96), op.call(0.985), r * 0.80, r * 0.56, "pengoud", "knop")
	v.stempel(op.call(0.10) + Vector3(1, 1, 1) * r * 0.4, ["d", "d"], {"d": ["pengoud", 6]})

static func _wortel(v: V.Vat, m: Vector3, langs: Vector3, l := 5.0, r := 1.25) -> void:
	langs = langs.normalized()
	v.staf(m, m + langs * l, r, 0.35, "wortel", "wortel", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if posmod(floori(q.dot(langs) * 1.1), 3) == 0 else 0})
	for k in 3: v.staf(m - langs * 0.5, m - langs * 2.6 + Vector3(0.9, 0.5, -0.9) * (k - 1), 0.55, 0.30, "prei", "loof%d" % k)

## De kar. rol 0..3 = hoe ver de wielen zijn; wat = welke spullen erop liggen: "pan pen soep wortel" (wortel: de deksel wipt op en er kijkt er een uit).
static func kar(rol := 0, wat := "pan pen", tel := 0) -> Art.Plaat:
	var v := V.Vat.new()
	var heeft := Array(wat.split(" "))
	# wielen: ver weg eerst
	for s: float in [-1.0, 1.0]:
		var m := Vector3(3.0, 5.0, s * 6.9)
		v.ring(m, 4.1, 0.72, "hout_d", "wiel%d" % s, {"hoek": Vector3(PI / 2, 0, 0)})
		for i in 4:
			var a := i * PI / 4.0 + rol * PI / 16.0
			var d := Vector3(cos(a), sin(a), 0) * 3.9
			v.staf(m - d, m + d, 0.36, 0.36, "hout", "wiel%d" % s)
		v.bol(m + Vector3(0, 0, s * 0.3), Vector3(1.1, 1.1, 0.9), "pengoud", "naaf%d" % s)
	for s: float in [-1.0, 1.0]: v.staf(Vector3(-9.4, 6.0, s * 4.6), Vector3(-9.4, 0.6, s * 4.6), 0.70, 0.62, "hout_d", "poot%d" % s)
	# de bak, met planken, en een rood met wit gestreept randje
	v.doos(Vector3(0, 8.6, 0), Vector3(11.6, 2.9, 5.7), "hout", "bak", {"rond": 0.35, "kl": func(q: Vector3, n: Vector3) -> Variant: return (1 if absf(q.y - 0.3) < 0.24 or absf(q.y + 1.5) < 0.24 else 0) if n.y < 0.6 else 0})
	v.doos(Vector3(0, 11.9, 0), Vector3(12.5, 0.62, 6.6), "hout", "blad", {"rond": 0.3, "toon": -1, "kl": func(q: Vector3, n: Vector3) -> Variant: return 1 if n.y > 0.7 and absf(posmod(int((q.z + 20.0) * 10.0), 33) - 1) < 2 else 0})
	for i in 11:
		var x := -11.4 + i * 2.28
		v.bol(Vector3(x, 10.7, 6.75), Vector3(1.12, 1.25, 0.28), "stof_r" if i % 2 == 0 else "room2", "rand%d" % (i % 2))
	for i in 5:
		var z := -5.0 + i * 2.5
		v.bol(Vector3(12.65, 10.7, z), Vector3(0.28, 1.25, 1.22), "stof_r" if i % 2 == 1 else "room2", "rand%d" % (i % 2))
	# de duwstang, aan de kant waar Koe loopt
	for s: float in [-1.0, 1.0]: v.staf(Vector3(-11.0, 11.0, s * 4.7), Vector3(-17.0, 14.4, s * 4.7), 0.62, 0.62, "hout_d", "stang%d" % s)
	v.staf(Vector3(-17.2, 14.5, -5.4), Vector3(-17.2, 14.5, 5.4), 0.80, 0.80, "hout_d", "greepstang")
	if "pan" in heeft: _pan(v, Vector3(5.6, 12.5, -0.4), 4.7, 5.8, "")
	if "soep" in heeft: _pan(v, Vector3(3.0, 12.5, 0), 5.6, 7.0, "soep")
	if "wortel" in heeft:                                       # hij staat rechtop in de soep, met de deksel scheef op zijn loof
		_pan(v, Vector3(3.0, 12.5, 0), 5.6, 7.0, "soep")
		var op := tel * 1.4
		v.staf(Vector3(4.0, 17.4, 1.4), Vector3(4.0, 24.4 + op, 1.4), 2.3, 1.9, "wortel", "wortel", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if posmod(floori(q.y * 1.1), 3) == 0 else 0})
		for k in 3: v.staf(Vector3(4.0, 25.4 + op, 1.4), Vector3(4.0 + (k - 1) * 2.0, 28.6 + op, 1.4 - (k - 1) * 2.0), 0.7, 0.4, "prei", "loof%d" % k)
		v.stempel(Vector3(4.0, 22.6 + op, 1.4) + Vector3(2.2, 2.2, 2.2), ["zz..zz", "zw..zw", "zz..zz", "......", "..rr.."], {"z": ["oog", 4], "w": ["wit", 0], "r": ["stof_r", 4]}, {"vrij": true, "rand": false})
		_deksel(v, Vector3(1.0, 28.4 + op, -3.4), 5.6, 0.42)
	if "pen" in heeft: _pen(v, Vector3(-3.6, 13.7, 6.0), Vector3(-8.0, 13.9, -6.6), 1.35)
	var l: Array = [[vlek(-4, 4, 34, 13), 0, 0], [v.klaar(), 0, 0]]
	if "soep" in heeft: l.append([damp(tel, 22, 1.0, 2), 6, -34])
	return stapel(l)

static func pan(vol := "", kantel := 0.0) -> Art.Plaat:
	var v := V.Vat.new()
	if kantel != 0.0: v.T = Transform3D(Basis(VOOR, kantel), Vector3(0, 4.0, 0)) * Transform3D(Basis.IDENTITY, Vector3(0, -4.0, 0))
	_pan(v, Vector3.ZERO, 5.6, 7.0, vol if kantel == 0.0 else "")
	return v.klaar() if kantel != 0.0 else op_grond(v.klaar(), -2, 1, 17, 7)

## De pen. staand: hij steekt schuin in de soep als een rietje, met zijn punt onder; anders ligt hij.
static func pen(hoe: String) -> Art.Plaat:
	var v := V.Vat.new()
	match hoe:
		"riet": _pen(v, Vector3(0, 0, 0), Vector3(0, 0, 0) + RECHTS * 4.6 + Vector3(0, 18.5, 0), 1.45)
		"ligt": _pen(v, RECHTS * -8.0 + Vector3(0, 1.3, 0), RECHTS * 8.0 + VOOR * -3.0 + Vector3(0, 1.5, 0), 1.45)
	return v.klaar() if hoe == "riet" else op_grond(v.klaar(), 0, 2, 22, 5)

## De grote houten lepel. "bek": dwars, zoals een poes hem in haar bek houdt, met of zonder soep; "ligt"; "hap": hij schept.
static func lepel(hoe: String) -> Art.Plaat:
	var v := V.Vat.new()
	var a := RECHTS * 7.0 + VOOR * 0.6
	var b := RECHTS * -6.0
	if hoe == "schep":
		a = RECHTS * 6.4 + Vector3(0, -4.4, 0)
		b = RECHTS * -4.6 + Vector3(0, 3.4, 0)
	var w := (a - b).normalized()
	v.staf(b, a - w * 2.0, 0.62, 0.66, "lepelhout", "lepel")
	v.T = V.stel(a + w * 0.6, w, Vector3(0.45, 1.0, 0.45))
	v.bol(Vector3.ZERO, Vector3(2.9, 2.2, 1.15), "lepelhout", "lepel", {"vloei": 0.3, "kl": func(q: Vector3, _n: Vector3) -> Variant: return (["soep", 3] if hoe != "ligt" else 2) if Vector2(q.x / 2.2, q.y / 1.55).length() < 1.0 and q.z > 0.2 else 0})
	if hoe != "ligt": v.stempel(Vector3(0.3, 0.1, 1.2), ["o.", ".g"], {"o": ["wortel", 3], "g": ["prei", 2]})
	v.T = Transform3D.IDENTITY
	return v.klaar()

## Een kom soep. "vlok": er ligt een sneeuwvlok in; "leeg".
static func kom(hoe := "soep") -> Art.Plaat:
	var v := V.Vat.new()
	v.draai(Vector3.ZERO, [[0, 0], [2.0, 0], [2.2, 0.8], [4.2, 2.6], [4.9, 4.9], [4.4, 4.9], [3.6, 2.8], [0, 1.2]], "doek", "kom", {"rond": 0.14, "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["email", 2] if q.y > 4.3 else (["email", 3] if absf(q.y - 3.1) < 0.28 else 0)})
	if hoe != "leeg": v.bus(Vector3(0, 4.0, 0), 0.2, 4.1, 4.1, "soep", "soep", {"rond": 0.05, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		var n := Ruis.punt(floori(q.x + 20), floori(q.z + 20), 7)
		return ["wortel", 3] if n < 0.12 else (["prei", 2] if n < 0.22 else 0)})
	if hoe == "vlok": v.stempel(Vector3(0.4, 4.6, 0.4), ["..w.w..", ".w.w.w.", "..www..", "wwwwwww", "..www..", ".w.w.w.", "..w.w.."], {"w": ["sneeuw", 0]}, {"diep": 3.0})
	return op_grond(v.klaar(), -1, 1, 11, 5)

## De wortel uit de soep. 0 en 1 dobbert hij (met een kring), 2 duikt hij onder (bloep), ligt: hij ligt op de bodem; hoed: hij steekt ergens bovenuit (uit de hoed van Vos).
static func wortel(hoe: String) -> Art.Plaat:
	if hoe in ["0", "1", "2"]:
		var k := int(hoe)
		var t := Penseel.new(26, 20)
		var kring := [Color("#FFE0A0")]
		for q: Array in ([[13, 14, 9.5, 3.8]] if k == 0 else [[13, 14, 11.0, 4.6]] if k == 1 else [[13, 14, 7.0, 2.8], [13, 14, 11.5, 5.0]]): t.ring(q[0], q[1], q[2], q[3], 1.1, kring, {"toon": 0, "lijn": false, "glad": true})
		var l: Array = [[van_beeld(t.klaar(false), -13, -14), 0, 0]]
		if k < 2:
			var v := V.Vat.new()
			_wortel(v, RECHTS * -2.2 + Vector3(0, 1.4 - k * 0.5, 0), Vector3(0.75, 0.10 - k * 0.12, -0.55), 5.6, 1.5)
			l.append([tot(v.klaar(), 1), 0, 0])
		else: for q: Array in [[-3, -3, 2], [2, -5, 1], [5, -2, 1]]: l.append([vlek(q[0], q[1], q[2], q[2], Color("#FFE7B4")), 0, 0])
		return stapel(l)
	var v := V.Vat.new()
	if hoe == "hoed":
		_wortel(v, Vector3(0, 4.6, 0), Vector3(0.20, -1.0, -0.1), 5.0, 1.5)
		v.stempel(Vector3(0.2, 3.0, 0) + Vector3(1.4, 1.4, 1.4), ["z.z"], {"z": ["oog", 4]}, {"vrij": true, "rand": false})
		return tot(v.klaar(), 2)
	_wortel(v, RECHTS * -2.4 + Vector3(0, 1.3, 0), RECHTS + VOOR * 0.3, 5.6, 1.5)
	return op_grond(v.klaar(), 0, 1, 9, 3)

static func dingen() -> Dictionary:
	var d := {}
	for n in 4: d["kar#%d" % n] = kar.bind(n, "pan pen")
	d["kar_pan"] = kar.bind(0, "pan")
	d["kar_pen"] = kar.bind(0, "pen")
	d["kar_leeg"] = kar.bind(0, "")
	for n in 4: d["kar_soep#%d" % n] = kar.bind(n, "soep", n)
	for n in 2: d["kar_wortel#%d" % n] = kar.bind(0, "wortel", n)
	d["pan"] = pan
	d["pan_soep"] = pan.bind("soep")
	d["pan_schep"] = pan.bind("", 0.85)
	for h in ["riet", "ligt"]: d["pen_" + h] = pen.bind(h)
	for h in ["bek", "schep", "ligt"]: d["lepel_" + h] = lepel.bind(h)
	for h in ["soep", "vlok", "leeg"]: d["kom_" + h] = kom.bind(h)
	for n in 3: d["wortel#%d" % n] = wortel.bind(str(n))
	for h in ["ligt", "hoed"]: d["wortel_" + h] = wortel.bind(h)
	for n in 4: d["damp#%d" % n] = damp.bind(n)
	return d
