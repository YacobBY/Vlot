# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De losse spullen van de vier spelletjes, in blokjes. Wat er al was komt uit gereedschap/kunst/voorwerpen; wat hier staat is nieuw.
const Art := preload("res://kern/art.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

const INKT := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const KLEUR := {"rood": Palet.ROOD, "blauw": Palet.BLAUW, "geel": Palet.GEEL, "groen": Palet.MINT}
const PAARS: Array = Palet.LILA

static func platen() -> Dictionary:
	var uit := {}
	for n: String in ["kast", "kastz", "band_piano", "koelkast", "bed", "stoel", "tafel", "tafel_rond", "leunstoel", "staande_klok", "staande_spiegel", "boekenstapel", "schatkist", "bezem", "laddertje",
		"roeiboot", "zeilboot", "ton", "krat", "emmer", "emmer_vol", "fiets", "step", "taart", "brood", "kaas", "appel", "wortel", "koek", "leeg_bord", "brief", "vergrootglas", "ballon", "strandbal", "hoed", "sjaal",
		"bril", "band_trommel", "tuinbank", "vlaggenmast", "lantaarnpaal", "brievenbus", "souvenirkraam", "sjaalkraam", "schoenenkraam", "handkar", "kist", "parasol", "fontein", "boomstam", "hengel", "visnet",
		"verfpot", "kwast", "hamer", "tent", "bloembak", "kussen", "krukje", "staande_lamp", "band_standaard", "picknicktafel", "trap", "wereldbol", "honingpot"]:
		_erbij(uit, n, Art.model(n))
	_erbij(uit, "ladder", Art.model("ladder", {"hoog": 52}))
	_erbij(uit, "ladder_om", Vorm.draai(Art.model("ladder", {"hoog": 52})))
	for k: String in KLEUR:
		_erbij(uit, "koffer_" + k, koffer(KLEUR[k]))
		_erbij(uit, "paraplu_" + k, paraplu(KLEUR[k]))
		_erbij(uit, "ballon_" + k, ballon(KLEUR[k]))
		_erbij(uit, "boot_" + k, Art.model("zeilboot", {"rij": KLEUR[k], "zeil": KLEUR[k]}))
		_erbij(uit, "bal_" + k, bal(KLEUR[k]))
		_erbij(uit, "vlag_" + k, vlag(KLEUR[k]))
	_erbij(uit, "vis", vis(Palet.BLAUW, 1.0))
	_erbij(uit, "vis_rood", vis(Palet.ROOD, 1.0))
	_erbij(uit, "vis_groot", vis(Palet.BLAUW, 2.3))
	_erbij(uit, "friet", friet())
	_erbij(uit, "ijs", ijs())
	_erbij(uit, "ijs_hoog", ijs(5))
	_erbij(uit, "onderbroek", onderbroek())
	_erbij(uit, "krokodil", krokodil(Palet.MINT, true))
	_erbij(uit, "krokodil_echt", krokodil([Color("#A9C07E"), Color("#87A468"), Color("#6B8A58"), Color("#54704C"), Color("#425A42"), Color("#354A3A")], false))
	_erbij(uit, "worst", worst())
	_erbij(uit, "soep", soep())
	_erbij(uit, "pan", pan(false))
	_erbij(uit, "pan_loopt#0", pan(true, 0))
	_erbij(uit, "pan_loopt#1", pan(true, 1))
	_erbij(uit, "etalage", etalage(true))
	_erbij(uit, "etalage_leeg", etalage(false))
	_erbij(uit, "ring", ring())
	_erbij(uit, "ui", ui_())
	_erbij(uit, "uienplank", uienplank())
	_erbij(uit, "krant", krant())
	_erbij(uit, "stapel_kranten", stapel())
	_erbij(uit, "trompet", trompet())
	_erbij(uit, "hoopje_haar", haar())
	_erbij(uit, "bordje", bordje())
	_erbij(uit, "ketel", ketel())
	_erbij(uit, "sok", sok(Palet.ROOD))
	_erbij(uit, "touw", touw())
	_erbij(uit, "tv_klok", klokje())
	_erbij(uit, "slurp", slurp())
	_erbij(uit, "net", net())
	_erbij(uit, "schaduwbeest", beest())
	_erbij(uit, "muur", muurtje())
	_erbij(uit, "kooi", kooi())
	_erbij(uit, "bot", bot())
	_erbij(uit, "stoomboot", stoomboot())
	_erbij(uit, "brug_dicht", klapbrug(false))
	_erbij(uit, "brug_open", klapbrug(true))
	_erbij(uit, "zwemband", zwemband())
	_erbij(uit, "schaar", schaar())
	_erbij(uit, "podium", podium())
	_erbij(uit, "microfoon", microfoon())
	var bar: Array = load("res://plekken/pontkade/modellen.gd").snackbar({})
	for q: Dictionary in load("res://plekken/pontkade/modellen.gd").luik({"stand": "open"}): bar.append({"x": q["x"], "y": int(q["y"]) + 10, "z": q["z"], "k": q["k"]})
	_erbij(uit, "snackbar", bar)
	return uit

static func _erbij(uit: Dictionary, n: String, v: Variant) -> void:
	var p: Variant = v if v is Object else Art.bak(v)
	if p == null:
		print("MELDING leeg: ", n)
		return
	uit[n] = p

static func koffer(r: Array) -> Array:
	var v: Array = []
	Vorm.bx(v, -7, 0, -2, 14, 10, 5, r[2])
	Vorm.verf(v, -7, 6, 0, 9, 2, 2, r[1])
	Vorm.verf(v, -7, 6, 9, 9, -2, 2, r[1])
	for x: int in [-5, 4]: Vorm.verf(v, x, x, 0, 9, -2, 2, r[3])
	for x: int in [-7, 6]: for y: int in [0, 9]: Vorm.verf(v, x, x, y, y, -2, 2, r[3])
	Vorm.verf(v, -1, 0, 7, 8, 2, 2, Palet.GEEL[2])
	Vorm.bx(v, -3, 10, 0, 1, 2, 1, INKT)
	Vorm.bx(v, 2, 10, 0, 1, 2, 1, INKT)
	Vorm.bx(v, -3, 12, 0, 6, 1, 1, INKT)
	return v

static func paraplu(r: Array) -> Array:
	var v: Array = []
	for x in range(-10, 11): for z in range(-10, 11):
		var d := Vector2(x, z).length()
		if d > 10.2: continue
		var y := 15 + roundi(6.0 * sqrt(maxf(0.0, 1.0 - d * d / 112.0)))
		var h := int((rad_to_deg(atan2(z, x)) + 360.0 + 22.0) / 45.0) % 8
		Vorm.bx(v, x, y, z, 1, 1, 1, WIT[0] if h % 2 == 0 else r[2])
		if d > 9.0: Vorm.bx(v, x, y - 1, z, 1, 1, 1, WIT[2] if h % 2 == 0 else r[3])
	Vorm.bx(v, 0, 2, 0, 1, 20, 1, Palet.HOUT[4])
	Vorm.bx(v, 0, 21, 0, 1, 3, 1, Palet.HOUT[5])
	Vorm.bx(v, 0, 1, 0, 1, 1, 3, Palet.HOUT[5])
	return v

static func ballon(r: Array) -> Array:
	var v: Array = []
	for y in 14: Vorm.bx(v, int(sin(y * 0.7) * 0.9), y, 0, 1, 1, 1, WIT[3])
	Vorm.ell(v, 0, 21, 0, 5.4, 7.0, 5.4, r[2])
	Vorm.ell(v, -2.0, 23, 2.6, 2.0, 2.6, 2.4, r[0])
	Vorm.bx(v, -1, 13, -1, 2, 1, 2, r[3])
	return v

static func bal(r: Array) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 5, 0, 5.4, 5.4, 5.4, r[2])
	for q: Dictionary in v: if absi(int(q["x"]) + int(q["z"])) < 2: q["k"] = WIT[0]
	return v

static func vlag(r: Array) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 1, 26, 1, Palet.HOUT[3])
	for x in 13: for y in 9: Vorm.bx(v, 1 + x, 16 + y + int(sin(x * 0.6) * 1.2), 0, 1, 1, 1, r[2] if y < 3 or y > 5 else WIT[0])
	return v

static func vis(r: Array, m: float) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 3.0 * m, 0, 6.4 * m, 3.0 * m, 2.0 * m, r[2], {"e": 2.0})
	for q: Dictionary in v:
		if q["y"] < 2.4 * m: q["k"] = r[0]
		elif (int(q["x"]) + int(q["y"])) % 3 == 0 and q["x"] < 2 * m: q["k"] = r[1]
	for i in range(int(5 * m)):
		var h := int(1 + i * 0.8)
		Vorm.bx(v, int(-6.0 * m) - i, int(3.0 * m) - h, 0, 1, h * 2, maxi(1, int(m)), r[3])
	Vorm.bx(v, int(4.0 * m), int(3.6 * m), int(1.4 * m) + 1, maxi(1, int(m * 0.8)), maxi(1, int(m * 0.8)), 1, INKT)
	for x in range(int(-2 * m), int(2 * m)): Vorm.bx(v, x, int(6.0 * m) - absi(x) / 2, 0, 1, maxi(1, int(1.4 * m)), 1, r[3])
	return v

static func friet() -> Array:
	var v: Array = []
	for y in 9:
		var s := 2 + y / 3
		Vorm.bx(v, -s, y, -s, s * 2 + 1, 1, s * 2 + 1, Palet.ROOD[2] if (y / 2) % 2 else WIT[0])
	for i in 15:
		var x := (i * 7) % 9 - 4
		var z := (i * 5) % 9 - 4
		Vorm.bx(v, x, 9, z, 1, 3 + (i * 3) % 5, 1, Palet.GEEL[1 + i % 3])
	return v

static func ijs(bollen := 2) -> Array:
	var v: Array = []
	for y in 9: Vorm.cil(v, 0, y, 0, 0.6 + y * 0.36, 1, Palet.HOUT[2] if y % 2 else Palet.HOUT[1])
	var k := [Palet.ROZE[2], WIT[1], Palet.MINT[2], Palet.HOUT[4], Palet.GEEL[2]]
	for i in bollen: Vorm.ell(v, (i % 2) * 0.8, 11 + i * 5, 0, 4.2 - i * 0.2, 3.6, 4.2 - i * 0.2, k[i % 5])
	return v

## Een onderbroek waar een walvis in past.
static func onderbroek() -> Array:
	var v: Array = []
	for x in range(-19, 20):
		for y in 24:
			var open := y < 10 and absi(x) < 7 - y / 2
			if open or y < 2 and absi(x) > 17: continue
			var k: Color = Palet.ROOD[2] if y > 20 else (Palet.ROOD[1] if (x * 2 + 40) % 9 < 3 and (y + int(x / 5.0) * 3 + 30) % 8 < 3 else WIT[0])
			Vorm.bx(v, x, y, 0, 1, 1, 2, k)
	return v

static func krokodil(r: Array, blaas: bool) -> Array:
	var v: Array = []
	Vorm.ell(v, -2, 5, 0, 13.0, 4.6, 5.6, r[2], {"e": 2.4, "ymin": 0})
	Vorm.ell(v, 14, 5.2, 0, 8.4, 3.4, 4.2, r[2], {"e": 2.8, "ymin": 1})
	Vorm.ell(v, 22, 4.8, 0, 5.4, 2.8, 3.4, r[1], {"e": 2.8, "ymin": 1})
	for i in 16: Vorm.ell(v, -14 - i, 4.4 - i * 0.12, sin(i * 0.3) * 3.0, 1.8, maxf(0.9, 3.4 - i * 0.18), maxf(0.9, 3.2 - i * 0.18), r[2 + i % 2])
	for q: Dictionary in v: if q["y"] <= 2 and q["x"] > -16: q["k"] = Palet.GEEL[1] if blaas else r[0]
	for i in 9: Vorm.bx(v, -18 + i * 4, 9 if i > 1 and i < 8 else 7, 0, 2, 2, 1, Palet.GEEL[2] if blaas else r[4])
	for s: int in [-1, 1]:
		Vorm.ell(v, 9, 9.4, s * 2.6, 1.9, 2.1, 1.7, WIT[0])
		Vorm.bx(v, 10, 9, s * 3, 1, 2, 1, INKT)
		for i in 5: Vorm.bx(v, 15 + i * 2, 3, s * 4, 1, 1, 1, WIT[0])
		for x: int in [-9, 6]: Vorm.bx(v, x, 0, s * 6 - (1 if s < 0 else 0), 4, 2, 2, r[3])
	if blaas: Vorm.bx(v, -4, 9, 1, 2, 2, 2, Palet.ROOD[2])
	return v

static func worst() -> Array:
	var v: Array = []
	for i in 13: Vorm.ell(v, i - 6, 2.0 + 0.05 * (i - 6) * (i - 6), 0, 1.4, 1.7, 1.7, Palet.ROOD[3] if i % 3 else Palet.ROOD[2])
	return v

static func soep() -> Array:
	var v: Array = []
	for y in 5: Vorm.cil(v, 0, y, 0, 4.0 + y * 0.9, 1, WIT[1] if y != 3 else Palet.BLAUW[3])
	Vorm.cil(v, 0, 5, 0, 7.0, 1, Palet.VUUR.lerp(Palet.ROOD[1], 0.4))
	for q: Array in [[2, 2], [-3, 1], [0, -3], [-1, 3]]: Vorm.bx(v, q[0], 6, q[1], 2, 1, 1, Palet.LOOF[3])
	return v

static func pan(loopt: bool, stap := 0) -> Array:
	var v: Array = []
	var o := 9 if loopt else 0
	for y in 9: Vorm.cil(v, 0, o + y, 0, 8.4, 1, Palet.STEEN[3] if y < 8 else Palet.STEEN[1])
	Vorm.cil(v, 0, o + 9, 0, 7.4, 1, Palet.STEEN[2])
	Vorm.cil(v, 0, o + 10, 0, 4.4, 1, Palet.STEEN[1])
	Vorm.bx(v, -1, o + 11, -1, 2, 2, 2, INKT)
	for s: int in [-1, 1]: Vorm.bx(v, s * 9 - (1 if s < 0 else 0), o + 6, -2, 2, 1, 4, INKT)
	if loopt:
		for s: int in [-1, 1]:
			var d := 3 * s * (1 if stap == 0 else -1)
			Vorm.tak(v, Vector3(5, 9, s * 4), Vector3(5 + d, 1, s * 4), 0.6, Palet.ROOD[2])
			Vorm.bx(v, 4 + d, 0, s * 4 - 1, 5, 2, 3, Palet.ROOD[3])
		for z: int in [-3, 2]: Vorm.bx(v, 8, o + 4, z, 1, 2, 1, WIT[0])
		for z: int in [-3, 2]: Vorm.bx(v, 9, o + 4, z, 1, 1, 1, INKT)
	return v

## Een winkelraam met ringen op kussentjes.
static func etalage(vol: bool) -> Array:
	var v: Array = []
	Vorm.bx(v, -18, 0, -6, 37, 8, 13, PAARS[3])
	Vorm.verf(v, -18, 18, 7, 7, -6, 6, PAARS[1])
	Vorm.bx(v, -18, 8, -6, 2, 26, 2, PAARS[3])
	Vorm.bx(v, 17, 8, -6, 2, 26, 2, PAARS[3])
	for x in range(-16, 17): for y in range(8, 32): Vorm.bx(v, x, y, -6, 1, 1, 1, Palet.BLAUW[1] if (x + y) % 11 > 2 else Palet.BLAUW[0])
	Vorm.bx(v, -20, 32, -7, 41, 4, 15, Palet.ROOD[2])
	for x in range(-20, 21): if (x + 20) / 4 % 2 == 0: Vorm.verf(v, x, x, 32, 35, -7, 7, WIT[0])
	for i in 3:
		Vorm.bx(v, -13 + i * 11, 8, -2, 6, 3, 6, WIT[0])
		if vol: for q: Dictionary in ring(): v.append({"x": int(q["x"]) - 10 + i * 11, "y": int(q["y"]) + 11, "z": int(q["z"]) + 1, "k": q["k"]})
	return v

static func ring() -> Array:
	var v: Array = []
	for a in 16:
		var p := Vector2.from_angle(a / 16.0 * TAU) * 3.0
		Vorm.bx(v, roundi(p.x), 3 + roundi(p.y), 0, 1, 1, 1, Palet.GEEL[2] if a % 4 else Palet.GEEL[0])
	Vorm.bx(v, -1, 7, 0, 3, 2, 1, Palet.BLAUW[1])
	Vorm.bx(v, 0, 9, 0, 1, 1, 1, WIT[0])
	return v

static func ui_() -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 3, 0, 3.6, 3.4, 3.6, Palet.GEEL[4], {"ymin": 0})
	for q: Dictionary in v: if int(q["x"]) % 2 == 0: q["k"] = Palet.GEEL[3]
	Vorm.bx(v, 0, 6, 0, 1, 2, 1, Palet.HOUT[3])
	return v

static func uienplank() -> Array:
	var v: Array = []
	for x: int in [-11, 9]: for z: int in [-6, 5]: Vorm.bx(v, x, 0, z, 2, 9, 2, Palet.HOUT[4])
	Vorm.bx(v, -12, 9, -7, 25, 2, 15, Palet.HOUT[2])
	for q: Array in [[-7, 0], [-3, 3], [5, -3]]:
		for w: Dictionary in ui_(): v.append({"x": int(w["x"]) + q[0], "y": int(w["y"]) + 11, "z": int(w["z"]) + q[1], "k": w["k"]})
	for i in 4:                                                     # schijfjes
		Vorm.cil(v, 3 + i * 2, 11, 3, 1.8, 1, WIT[0])
	Vorm.bx(v, 6, 11, 0, 7, 1, 2, Palet.STEEN[1])
	Vorm.bx(v, 11, 11, 0, 3, 1, 2, INKT)
	return v

static func krant() -> Array:
	var v: Array = []
	Vorm.bx(v, -6, 0, -4, 13, 1, 9, WIT[0])
	for x in range(-5, 6): Vorm.bx(v, x, 0, -3, 1, 1, 1, INKT)
	for z: int in [-1, 1, 3]: for x in range(-5, 6): if x != 0 and (x < 0 or z > 0): Vorm.bx(v, x, 0, z, 1, 1, 1, Palet.STEEN[3])
	Vorm.verf(v, 1, 5, 0, 0, -1, 0, Palet.STEEN[4])
	return v

static func stapel() -> Array:
	var v: Array = []
	for y in 11: Vorm.bx(v, -6 + (y * 5) % 2, y, -4 + (y * 3) % 2, 13, 1, 9, WIT[0] if y % 2 else WIT[2])
	for q: Dictionary in krant(): v.append({"x": q["x"], "y": 11, "z": q["z"], "k": q["k"]})
	return v

static func trompet() -> Array:
	var v: Array = []
	Vorm.bx(v, -8, 4, 0, 14, 2, 1, Palet.GEEL[2])
	for i in 5: Vorm.cil(v, 0, 0, 0, 0.1, 0, Palet.GEEL[2])
	for i in 4: for y in range(-i, i + 2): for z in range(-i, i + 1): Vorm.bx(v, 6 + i, 4 + y, z, 1, 1, 1, Palet.GEEL[1 if i == 3 else 2])
	Vorm.bx(v, -3, 2, 0, 6, 1, 1, Palet.GEEL[3])
	for x: int in [-2, 0, 2]: Vorm.bx(v, x, 6, 0, 1, 3, 1, Palet.GEEL[3])
	return v

static func haar() -> Array:
	var v: Array = []
	for i in 46:
		var x := int(Ruis.punt(i, 1, 3) * 20) - 10
		var z := int(Ruis.punt(i, 2, 3) * 14) - 7
		if Vector2(x, z * 1.3).length() > 10: continue
		Vorm.bx(v, x, 0, z, 2, 1 + int(Ruis.punt(i, 3, 3) * 3), 1, Palet.HOUT[4 + i % 2])
	return v

static func bordje() -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 2, 14, 2, Palet.HOUT[4])
	Vorm.bx(v, -12, 12, 2, 26, 13, 1, Palet.HOUT[1])
	Vorm.verf(v, -11, 12, 13, 23, 2, 2, WIT[0])
	return v

static func ketel() -> Array:
	var v: Array = []
	for y in 15: Vorm.cil(v, 0, y + 2, 0, 9.0 + sin(PI * y / 14.0) * 3.0, 1, INKT.lerp(Palet.STEEN[5], 0.35))
	Vorm.cil(v, 0, 17, 0, 10.4, 1, Palet.LOOF[2])
	for q: Array in [[3, 3], [-5, 1], [1, -6], [-2, 5]]: Vorm.bx(v, q[0], 18, q[1], 2, 1, 2, Palet.LOOF[0])
	for q: Array in [[-7, -7], [7, -7], [-7, 7], [7, 7]]: Vorm.bx(v, q[0], 0, q[1], 2, 3, 2, INKT)
	return v

static func sok(r: Array) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 4, 12, 3, r[2])
	Vorm.bx(v, 4, 0, 0, 5, 4, 3, r[2])
	for y: int in [3, 6, 9]: Vorm.verf(v, 0, 3, y, y, 0, 2, WIT[0])
	Vorm.verf(v, 0, 3, 11, 11, 0, 2, r[3])
	Vorm.verf(v, 8, 8, 0, 3, 0, 2, r[3])
	return v

static func touw() -> Array:
	var v: Array = []
	Vorm.bx(v, -26, 0, 0, 52, 1, 1, Palet.HOUT[2])
	return v

static func klokje() -> Array:
	var v: Array = []
	for x in range(-8, 9): for y in range(0, 17):
		var d := Vector2(x, y - 8).length()
		if d <= 8.2: Vorm.bx(v, x, y, 0, 1, 1, 2, Palet.GEEL[3] if d > 6.6 else WIT[0])
	Vorm.bx(v, 0, 8, 2, 1, 5, 1, INKT)
	Vorm.bx(v, 0, 8, 2, 5, 1, 1, INKT)
	return v

static func slurp() -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 3.0, 9, Palet.BLAUW[1], 4.2)
	Vorm.bx(v, 1, 9, 0, 1, 6, 1, Palet.ROOD[2])
	return v

static func net() -> Array:
	var v: Array = []
	for x in range(-12, 13): for z in range(-9, 10):
		if (x + z) % 4 == 0 or (x - z) % 4 == 0: Vorm.bx(v, x, roundi(8.0 * (1.0 - (x * x / 160.0 + z * z / 92.0))), z, 1, 1, 1, Palet.HOUT[1])
	return v.filter(func(q: Dictionary) -> bool: return q["y"] >= 0)

## Iets groots en donkers onder water.
static func beest() -> Array:
	var v: Array = []
	var r := [Color("#6E8E98"), Color("#577786"), Color("#456374"), Color("#375264")]
	for i in 3: Vorm.ell(v, -18 + i * 17, 0, 0, 8.0 - i, 10.0 - i * 2.2, 6.0 - i * 0.6, r[1], {"ymin": 0})
	Vorm.hals(v, 24, 0, 31, 20, 0, 4.0, 4.0, r[1])
	Vorm.ell(v, 34, 22, 0, 6.6, 4.6, 4.6, r[1])
	for q: Dictionary in v: if (int(q["x"]) * 3 + int(q["y"]) * 5) % 9 == 0: q["k"] = r[2]
	for i in 3: for y in 4: Vorm.bx(v, -18 + i * 17 - 2 + y / 2, 9 - i * 2 + y, 0, 4 - y, 1, 1, r[3])
	for s: int in [-1, 1]:
		Vorm.ell(v, 35, 26, s * 2.6, 1.8, 2.0, 1.6, WIT[0])
		Vorm.bx(v, 36, 26, s * 3, 1, 2, 1, INKT)
	for i in 3: Vorm.bx(v, 37 + i, 19, -3 + i * 3, 1, 2, 1, WIT[0])
	return v

static func muurtje() -> Array:
	var v: Array = []
	for x in range(-20, 21): for y in 12:
		var voeg := y % 4 == 3 or (x + 20 + (y / 4 % 2) * 5) % 10 == 9
		Vorm.bx(v, x, y, 0, 1, 1, 6, Palet.BAKSTEEN[3] if voeg else Palet.BAKSTEEN[1 + Ruis.heel((x + 20 + (y / 4 % 2) * 5) / 10, y / 4, 5) % 2])
	Vorm.bx(v, -21, 12, -1, 43, 2, 8, Palet.STEEN[1])
	return v

static func kooi() -> Array:
	var v: Array = []
	Vorm.bx(v, -12, 0, -10, 25, 2, 21, Palet.HOUT[4])
	Vorm.bx(v, -12, 27, -10, 25, 2, 21, Palet.HOUT[4])
	for x in range(-12, 13, 4): for z: int in [-10, 10]: Vorm.bx(v, x, 2, z, 1, 25, 1, Palet.STEEN[2])
	for z in range(-10, 11, 4): for x: int in [-12, 12]: Vorm.bx(v, x, 2, z, 1, 25, 1, Palet.STEEN[2])
	return v

static func bot() -> Array:
	var v: Array = []
	Vorm.bx(v, -5, 1, 0, 11, 2, 2, WIT[0])
	for x: int in [-6, 6]: for z: int in [-1, 2]: Vorm.ell(v, x, 2, z, 1.8, 1.8, 1.6, WIT[1])
	return v

## Een flinke boot met een pijp, recht van opzij langs x.
static func stoomboot() -> Array:
	var v: Array = []
	for x in range(-32, 37):
		var t := absf(x - 2) / 34.0
		var br := roundi(9.0 * (1.0 - t * t * t))
		for y in 12:
			if x > 28 and y < (x - 28): continue
			for z: int in [-br, br]: Vorm.bx(v, x, y, z, 1, 1, 1, Palet.ROOD[3] if y < 4 else (WIT[0] if y > 9 else Palet.BLAUW[4]))
		for z in range(-br, br + 1): Vorm.bx(v, x, 9, z, 1, 1, 1, Palet.HOUT[2])
	Vorm.bx(v, -18, 10, -6, 32, 10, 12, WIT[0])
	for x in range(-15, 12, 6): Vorm.bx(v, x, 13, 6, 4, 4, 1, Palet.BLAUW[2])
	Vorm.bx(v, -19, 20, -7, 34, 2, 14, Palet.STEEN[1])
	Vorm.cil(v, -4, 22, 0, 4.0, 14, Palet.ROOD[2])
	for q: Dictionary in v: if q["y"] in [30, 31, 32] and absi(int(q["x"]) + 4) < 6: q["k"] = WIT[0]
	Vorm.bx(v, 6, 22, -4, 9, 7, 8, WIT[1])
	Vorm.bx(v, 8, 24, 4, 5, 3, 1, Palet.BLAUW[2])
	return v

## Een klapbrug over de vaart, langs z. Open staat het dek rechtop.
static func klapbrug(open: bool) -> Array:
	var v: Array = []
	var rood: Array = Palet.ROOD
	for s: int in [-1, 1]:
		Vorm.bx(v, s * 9 - 1, 0, -23, 3, 34, 3, WIT[0])
		Vorm.bx(v, s * 9 - 1, 30, -23, 3, 2, 3, rood[2])
		Vorm.tak(v, Vector3(s * 9, 33, -32), Vector3(s * 9, 33 if not open else 45, 14 if not open else -6), 0.8, WIT[1])
	Vorm.bx(v, -10, 32, -23, 21, 3, 3, WIT[0])
	Vorm.bx(v, -10, 30, -35, 21, 6, 5, Palet.STEEN[3])
	if not open:
		Vorm.bx(v, -8, 1, -20, 17, 2, 42, Palet.HOUT[2])
		for z in range(-20, 22, 3): Vorm.bx(v, -8, 2, z, 17, 1, 1, Palet.HOUT[3])
		for s: int in [-1, 1]:
			Vorm.bx(v, s * 8, 3, -20, 1, 5, 42, WIT[0])
			for z in range(-18, 21, 4): Vorm.verf(v, s * 8, s * 8, 4, 6, z, z + 1, Palet.BLAUW[2])
			Vorm.tak(v, Vector3(s * 8, 7, 13), Vector3(s * 9, 33, 14), 0.0, INKT)
	else:
		for i in 42:
			var y := 2 + roundi(i * 0.95)
			var z := -20 + roundi(i * 0.34)
			Vorm.bx(v, -8, y, z, 17, 1, 2, Palet.HOUT[2] if i % 3 else Palet.HOUT[3])
			for s: int in [-1, 1]: Vorm.bx(v, s * 8, y, z + 2, 1, 1, 3, WIT[0])
	return v

static func zwemband() -> Array:
	var v: Array = []
	for x in range(-12, 13): for z in range(-12, 13):
		var d := Vector2(x, z).length()
		if d > 12.2 or d < 5.6: continue
		var h := 3.2 * sqrt(maxf(0.0, 1.0 - pow((d - 8.9) / 3.5, 2.0)))
		var k: Color = Palet.ROOD[2] if int((rad_to_deg(atan2(z, x)) + 382.5) / 45.0) % 2 == 0 else WIT[0]
		for y in range(0, maxi(1, roundi(h * 2.0))): Vorm.bx(v, x, y, z, 1, 1, 1, k)
	return v

static func schaar() -> Array:
	var v: Array = []
	Vorm.tak(v, Vector3(0, 6, 0), Vector3(12, 12, 0), 0.4, Palet.STEEN[1])
	Vorm.tak(v, Vector3(0, 10, 0), Vector3(12, 4, 0), 0.4, Palet.STEEN[1])
	for y: int in [4, 12]: for a in 12:
		var p := Vector2.from_angle(a / 12.0 * TAU) * 2.6
		Vorm.bx(v, -3 + roundi(p.x), y + roundi(p.y), 0, 1, 1, 1, Palet.ROOD[2])
	return v

static func podium() -> Array:
	var v: Array = []
	Vorm.bx(v, -7, 0, -9, 14, 18, 18, Palet.HOUT[3])
	Vorm.verf(v, 6, 6, 2, 15, -7, 6, Palet.HOUT[2])
	Vorm.bx(v, -8, 18, -10, 17, 2, 20, Palet.HOUT[1])
	Vorm.verf(v, 6, 6, 6, 11, -3, 2, Palet.GEEL[2])
	return v

static func microfoon() -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 1, 7, 1, INKT)
	Vorm.ell(v, 0, 8.5, 0, 1.9, 2.2, 1.9, Palet.STEEN[3])
	return v
