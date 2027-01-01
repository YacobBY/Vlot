# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles in het klein, voor de kaart van de rivier (startblad/). Een huisje is een voxel of tien breed.
## molen, wieken, huis, kerk, boom, den, schaap, brug, put en kraam komen uit titel/modellen.gd van Leesspel (zelfde eigenaar, GPL-3.0); de rest is nieuw.
## De voorkant van alles kijkt naar +x (rechtsonder); met "draai": 3 kijkt hij naar linksonder.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

const HOUT: Array = Palet.HOUT
const WIT: Array = Palet.WITHOUT
const OOG := Color("#4A3F47")
const GLAS := Color("#9CC4DA")
const IJZER := Color("#4C5A68")
const GROEN := Color("#3F7F78")
const NAAF := 41
const LEI := [Color("#C4D2DE"), Color("#A6B8CA"), Color("#8AA0B8"), Color("#7088A4"), Color("#5A708E"), Color("#495C78")]

static func tabel() -> Dictionary:
	return {"molen": molen, "wieken": wieken, "huis": huis, "kerk": kerk, "boom": boom, "den": den, "schaap": schaap, "geit": geit, "koe": koe, "brug": brug, "put": put, "kraam": kraam,
		"gevel": gevel, "klokkentoren": klokkentoren, "telefooncel": telefooncel, "fontein": fontein, "tram": tram, "stadhuis": stadhuis, "bordenpaal": bordenpaal, "sluis": sluis,
		"sluisdeur": sluisdeur, "pakhuis": pakhuis, "hotel": hotel, "kraan": kraan, "pont": pont, "schip": schip, "vuurtoren": vuurtoren, "snackbar": snackbar, "krant": krant,
		"lantaarn": lantaarn, "waslijn": waslijn, "rabarber": rabarber, "stapsteen": stapsteen, "bankje": bankje, "bus": bus, "haag": haag, "hekje": hekje, "steiger": steiger,
		"riet": riet, "rots": rots, "stoel": stoel, "boei": boei, "ton": ton, "terras": terras, "reigertje": reigertje, "slakhuis": slakhuis, "schuur": schuur, "populier": populier,
		"sloep": sloep, "fles": fles, "vlag": vlag, "vogel": vogel, "boogbrug": boogbrug, "hooi": hooi, "parasol": parasol, "stuw": stuw, "eend": eend, "walvis": walvis, "koren": koren}

# ------------------------------------------------------------------ hulpjes

## Een andere stand dan een kwartslag: elk blokje van het nieuwe raster kijkt waar het vandaan komt, dus er vallen geen gaten.
static func gedraaid(v: Array, hoek: float) -> Array:
	var oud := {}
	var r := 0
	var y0 := 0
	var y1 := 0
	for q in v:
		oud[Vector3i(q["x"], q["y"], q["z"])] = q["k"]
		r = maxi(r, ceili(Vector2(q["x"], q["z"]).length()) + 1)
		y0 = mini(y0, q["y"])
		y1 = maxi(y1, q["y"])
	var c := cos(hoek)
	var s := sin(hoek)
	var uit: Array = []
	for x in range(-r, r + 1):
		for z in range(-r, r + 1):
			var bx := roundi(x * c + z * s)
			var bz := roundi(-x * s + z * c)
			for y in range(y0, y1 + 1):
				var k = oud.get(Vector3i(bx, y, bz))
				if k != null: uit.append({"x": x, "y": y, "z": z, "k": k})
	return uit

static func _raam(v: Array, kant: String, vlak: int, a: int, y: int, breed: int, hoog: int, aan: bool) -> void:
	var k: Color = Palet.LICHT if aan else GLAS
	if kant == "x": Vorm.verf(v, vlak, vlak, y, y + hoog - 1, a, a + breed - 1, k)
	else: Vorm.verf(v, a, a + breed - 1, y, y + hoog - 1, vlak, vlak, k)

static func _ring(v: Array, y: int, r: float, dik: float, f: Callable) -> void:
	var n := ceili(r)
	for x in range(-n, n + 1):
		for z in range(-n, n + 1):
			var in_ := maxf(absf(x), absf(z)) <= r and absf(x) + absf(z) <= r * 1.42
			var k := r - dik
			if in_ and not (maxf(absf(x), absf(z)) <= k and absf(x) + absf(z) <= k * 1.42): v.append({"x": x, "y": y, "z": z, "k": f.call(x, z)})

const MUUR := {"creme": Palet.PLEISTER[0], "roze": Palet.ROZE[1], "mint": Palet.MINT[1], "blauw": Palet.BLAUW[1], "geel": Palet.GEEL[1], "lila": Palet.LILA[1], "rood": Palet.BAKSTEEN[1],
	"wit": Palet.WITHOUT[0], "steen": Palet.BAKSTEEN[2], "donker": Palet.BAKSTEEN[3], "zand": Palet.PLEISTER[2], "zee": Color("#8FC7C4"), "perzik": Color("#F6C9A2")}
const DAK := {"rood": Palet.DAKPAN, "blauw": Palet.BLAUW, "steen": Palet.BAKSTEEN, "lila": Palet.LILA, "lei": LEI, "groen": Palet.MINT, "riet": Palet.HOUT}

# ------------------------------------------------------------------ van Leesspel

static func molen(_p := {}) -> Array:
	var v: Array = []
	for y in 15:
		_ring(v, y, lerpf(9.4, 8.4, y / 14.0), 1.8, func(x: int, z: int) -> Color:
			var a := z if absi(x) > absi(z) else x
			return Palet.STEEN[2] if y < 2 else Palet.BAKSTEEN[2 if posmod(a + (y / 2 % 2) * 2, 5) == 0 else 1 if Ruis.punt(a, y / 2, 5) < 0.4 else 0])
	for y in range(15, 38):
		_ring(v, y, lerpf(7.6, 5.0, (y - 15) / 22.0), 1.8, func(x: int, z: int) -> Color:
			var laag := posmod(y, 5)
			return HOUT[2] if laag == 0 else HOUT[0] if laag == 4 else HOUT[1] if Ruis.punt((z - x) >> 1, y / 5, 8) < 0.35 else HOUT[0].lerp(HOUT[1], 0.5))
	for y in [14, 15]: _ring(v, y, 11.6, 4.6, func(x: int, z: int) -> Color: return HOUT[4] if y == 14 else HOUT[2 if (x + z + 60) % 4 else 3])
	_ring(v, 18, 11.6, 1.0, func(_x: int, _z: int) -> Color: return WIT[0])
	for y in [16, 17]:
		var n := v.size()
		_ring(v, y, 11.6, 1.0, func(x: int, z: int) -> Color: return WIT[1] if posmod(x - z, 4) == 0 else Color.TRANSPARENT)
		for i in range(v.size() - 1, n - 1, -1): if v[i]["k"].a == 0.0: v.remove_at(i)
	var m := v.size()
	Vorm.ell(v, -0.4, 38, 0, 7.6, 7.4, 6.2, Palet.DAKPAN[1], {"e": 2.3, "ymin": 37})
	for i in range(m, v.size()):
		var q: Dictionary = v[i]
		if q["y"] <= 38: q["k"] = WIT[1]
		elif posmod(int(q["y"]) + int(q["x"]) / 4 % 2, 3) == 0: q["k"] = Palet.DAKPAN[2]
		elif Ruis.punt((int(q["x"]) + int(q["z"])) >> 1, int(q["y"]) / 3, 2) < 0.3: q["k"] = Palet.DAKPAN[0]
	Vorm.bx(v, 6, NAAF - 2, -2, 3, 5, 5, WIT[1])
	Vorm.bx(v, 9, 0, -4, 1, 11, 8, WIT[1])
	Vorm.bx(v, 9, 0, -3, 2, 10, 6, Palet.MINT[3])
	Vorm.bx(v, 11, 6, -1, 1, 3, 3, Palet.LICHT)
	for y in [21, 29]: Vorm.bx(v, 6, y, -2, 2, 5, 4, WIT[0])
	for y in [22, 30]: Vorm.bx(v, 8, y, -1, 1, 3, 2, Palet.LICHT)
	Vorm.bx(v, -2, 23, 6, 4, 5, 2, WIT[0])
	Vorm.bx(v, -1, 24, 8, 2, 3, 1, Palet.LICHT)
	return v

static func wieken(p := {}) -> Array:
	var v: Array = []
	var lang := 21
	var hoek := deg_to_rad(float(p.get("stand", 8.0 + 11.25 * int(p.get("beeld", 0)))))
	var al := {}
	for w in 4:
		var h := hoek + w * PI / 2.0
		var u := Vector2(-cos(h), sin(h))
		var m := Vector2(sin(h), cos(h))
		for a2 in lang * 2 + 1:
			var a := a2 / 2.0
			for b2 in range(-12, 3):
				var b := b2 / 2.0
				var k = null
				var rang := 0
				if absf(b) <= 0.6:
					k = HOUT[5]
					rang = 3
				elif a >= 5.0 and b < 0.0 and b >= -5.6:
					if b < -5.0 or fposmod(a - 5.0, 5.4) < 0.6 or a > lang - 0.6:
						k = HOUT[4]
						rang = 2
					else: k = Palet.ROOD[1] if a > lang - 5.4 else WIT[0]
				if k == null: continue
				var q := u * a + m * b
				var c := Vector2i(roundi(q.x), roundi(q.y))
				if al.has(c) and al[c][1] >= rang: continue
				al[c] = [k, rang]
	for c in al: v.append({"x": 0, "y": c.y, "z": c.x, "k": al[c][0]})
	Vorm.bx(v, 0, -1, -1, 2, 3, 3, Palet.GEEL[2])
	return v

static func huis(p := {}) -> Array:
	var v: Array = []
	var b := int(p.get("b", 10))
	var d := int(p.get("d", 9))
	var h := int(p.get("h", 9))
	var muur: Color = MUUR[p.get("muur", "creme")]
	var dak: Array = DAK[p.get("dak", "rood")]
	var x0 := -b / 2
	var z0 := -d / 2
	Vorm.bx(v, x0, 0, z0, b, h, d, muur)
	Vorm.verf(v, x0, x0 + b, 0, 0, z0, z0 + d, Palet.STEEN[2])
	var langs_x: bool = p.get("nok", "x") == "x"
	var half := (d if langs_x else b) / 2.0
	for j in ceili(half) + 1:
		var r := half - j + 0.5
		for a in range(-ceili(half) - 1, ceili(half) + 2):
			if absf(a + (0.5 if (d if langs_x else b) % 2 == 0 else 0.0)) > r + 0.6: continue
			var buiten := absf(a + (0.5 if (d if langs_x else b) % 2 == 0 else 0.0)) > r - 0.6
			var lang := (b if langs_x else d)
			for i in range(-1, lang + 1):
				var rand := i == -1 or i == lang
				if rand and not buiten: continue
				var k: Color = (dak[1] if (i + j) % 4 else dak[2]) if buiten else muur
				if langs_x: v.append({"x": x0 + i, "y": h + j, "z": a, "k": k})
				else: v.append({"x": a, "y": h + j, "z": z0 + i, "k": k})
	Vorm.verf(v, x0 + b - 1, x0 + b - 1, 1, 5, z0 + 1, z0 + 3, Palet.MINT[4] if p.get("muur") != "mint" else Palet.ROOD[2])
	if d >= 8: Vorm.verf(v, x0 + b - 1, x0 + b - 1, 3, 5, z0 + d - 4, z0 + d - 2, Palet.LICHT)
	for x in range(x0 + 1, x0 + b - 2, 4): Vorm.verf(v, x, x + 1, 3, 5, z0 + d - 1, z0 + d - 1, Palet.LICHT)
	if p.has("luifel"):
		for z in range(z0, z0 + d): Vorm.bx(v, x0 + b, 6, z, 3, 1, 1, (Palet.ROZE[2] if p["luifel"] == "roze" else Palet.MINT[4]) if posmod(z, 2) else WIT[0])
	if p.get("post", false):                              # een brief op de gevel
		Vorm.bx(v, x0 + b, 6, z0 + 2, 1, 4, d - 4, WIT[0])
		Vorm.bx(v, x0 + b, 8, z0 + d / 2, 1, 1, 1, Palet.ROOD[2])
	if p.get("schoorsteen", false):
		Vorm.bx(v, x0 + 2, h + 1, z0 + 2, 2, int(half) + 3, 2, Palet.BAKSTEEN[2])
		Vorm.bx(v, x0 + 2, h + int(half) + 4, z0 + 2, 2, 1, 2, Palet.STEEN[1])
	return v

## De kerk van het dorp, met de haan op de toren.
static func kerk(p := {}) -> Array:
	var v := huis({"b": 15, "d": 9, "h": 9, "muur": p.get("muur", "creme"), "dak": p.get("dak", "rood")})
	Vorm.bx(v, 7, 0, -4, 7, 23, 7, Palet.STEEN[0])
	Vorm.verf(v, 13, 13, 0, 1, -4, 2, Palet.STEEN[2])
	Vorm.verf(v, 7, 13, 0, 1, 2, 2, Palet.STEEN[2])
	Vorm.verf(v, 13, 13, 1, 6, -2, 0, HOUT[4])
	Vorm.verf(v, 13, 13, 15, 19, -2, 0, Palet.LICHT)
	Vorm.verf(v, 9, 11, 15, 19, 2, 2, Palet.LICHT)
	Vorm.verf(v, 7, 13, 11, 11, -4, 2, Palet.STEEN[2])
	Vorm.bx(v, 6, 23, -5, 9, 1, 9, WIT[1])
	var dk: Array = DAK[p.get("spits", "lei")]
	for j in 15:
		var r := 4.0 - j * 0.28
		for x in range(-4, 5):
			for z in range(-4, 5):
				if absf(x) <= r and absf(z) <= r: v.append({"x": 10 + x, "y": 24 + j, "z": z - 1, "k": dk[3 if (j + x + 8) % 3 == 0 else 2]})
	Vorm.bx(v, 10, 39, -1, 1, 3, 1, Palet.HOUT[5])
	# de haan
	Vorm.bx(v, 10, 42, -3, 1, 2, 4, Palet.GEEL[3])
	Vorm.bx(v, 10, 44, -3, 1, 2, 1, Palet.ROOD[2])
	Vorm.bx(v, 10, 43, 1, 1, 3, 1, Palet.GEEL[2])
	return v

const GOUD := [Color("#F6EBA0"), Color("#EBD87C"), Color("#D9C467"), Color("#BFB05C"), Color("#9B9A5A"), Color("#7C8558"), Color("#667552")]

static func boom(p := {}) -> Array:
	var v: Array = []
	var r: float = p.get("r", 6.0)
	var soort: String = p.get("kleur", "loof")
	Vorm.cil(v, 0, 0, 0, 1.0 if r < 6.0 else 1.5, int(r), HOUT[4])
	var n := v.size()
	Vorm.loof(v, 0, r * 1.5, 0, r, r * 0.95, r, {"bloesem": Palet.BLOESEM, "geel": Palet.WILG, "goud": GOUD, "herfst": Palet.HERFST, "mint": Palet.MINT, "naald": Palet.NAALD}.get(soort, Palet.LOOF), {"zaad": int(p.get("zaad", 1))})
	if soort == "appel":
		for i in range(n, v.size()):
			if Ruis.punt(int(v[i]["x"]) * 5 + int(v[i]["y"]), int(v[i]["z"]), 4) < 0.05: v[i]["k"] = Palet.ROOD[2]
	return v

## Een boom die altijd hetzelfde geknipt is: recht voor Regelrecht.
static func populier(p := {}) -> Array:
	var v: Array = []
	var h := int(p.get("h", 16))
	Vorm.cil(v, 0, 0, 0, 0.9, 4, HOUT[4])
	Vorm.loof(v, 0, 3 + h / 2.0, 0, 2.9, h / 2.0, 2.9, Palet.LOOF, {"zaad": int(p.get("zaad", 1)), "ruw": 0.2})
	return v

static func den(p := {}) -> Array:
	var v: Array = []
	var h: int = int(p.get("h", 20))
	Vorm.cil(v, 0, 0, 0, 0.8, 3, HOUT[4])
	for y in h:
		var t := float(y) / h
		var r := (1.0 - t) * h * 0.27 + (1.0 - fposmod(t * 4.0, 1.0)) * 1.4 - 0.3
		for x in range(-ceili(r), ceili(r) + 1):
			for z in range(-ceili(r), ceili(r) + 1):
				if Vector2(x, z).length() <= r: v.append({"x": x, "y": y + 3, "z": z, "k": Palet.NAALD[clampi(1 + int(Ruis.punt(x * 3 + z, y, int(p.get("zaad", 1))) * 2.4) + (1 if fposmod(t * 4.0, 1.0) < 0.25 else 0), 0, 4)]})
	return v

static func _viervoeter(lijf: Color, kop: Color, kraag: Color) -> Array:
	var v: Array = []
	for q in [[-2, -1], [-2, 1], [2, -1], [2, 1]]: Vorm.bx(v, q[0], 0, q[1], 1, 2, 1, OOG)
	Vorm.ell(v, 0, 4, 0, 3.6, 2.7, 2.7, lijf, {"e": 2.3})
	Vorm.bx(v, 3, 3, -1, 3, 3, 3, kop)
	Vorm.bx(v, 3, 6, -1, 2, 1, 3, kraag)
	return v

static func schaap(_p := {}) -> Array: return _viervoeter(WIT[0], Color("#7E6C76"), WIT[0])

static func geit(_p := {}) -> Array:
	var v: Array = []
	for q in [[-2, -1], [-2, 1], [2, -1], [2, 1]]: Vorm.bx(v, q[0], 0, q[1], 1, 3, 1, OOG)
	Vorm.bx(v, -3, 3, -1, 6, 3, 3, Palet.STEEN[1])
	Vorm.bx(v, 3, 5, -1, 3, 3, 3, Palet.STEEN[0])
	Vorm.bx(v, 3, 8, -1, 1, 2, 1, HOUT[4])
	Vorm.bx(v, 3, 8, 1, 1, 2, 1, HOUT[4])
	return v

static func koe(_p := {}) -> Array:
	var v: Array = []
	for q in [[-3, -1], [-3, 2], [3, -1], [3, 2]]: Vorm.bx(v, q[0], 0, q[1], 1, 3, 1, OOG)
	Vorm.bx(v, -4, 3, -1, 8, 4, 4, WIT[0])
	Vorm.verf(v, -3, -1, 4, 7, 0, 3, OOG)
	Vorm.verf(v, 2, 3, 5, 7, 1, 3, OOG)
	Vorm.bx(v, 4, 5, 0, 3, 3, 2, OOG)
	Vorm.bx(v, 6, 5, 0, 1, 1, 2, Palet.ROZE[1])
	return v

## lang = van oever tot oever, langs x. "soort": hout of wit.
static func brug(p := {}) -> Array:
	var v: Array = []
	var n := int(p.get("lang", 17)) / 2
	var hoog: float = p.get("hoog", 3.4)
	var wit: bool = p.get("soort", "wit") == "wit"
	for x in range(-n, n + 1):
		var y := int(hoog * cos(float(x) / n * PI / 2.0))
		Vorm.bx(v, x, y, -3, 1, 1, 6, HOUT[2 if x % 2 else 1])
		for z in [-3, 2]:
			if x % 4 == 0: Vorm.bx(v, x, y + 1, z, 1, 2, 1, WIT[1] if wit else HOUT[4])
			Vorm.bx(v, x, y + 3, z, 1, 1, 1, WIT[0] if wit else HOUT[3])
	return v

## Een stenen brug met bogen, breed genoeg voor een tram.
static func boogbrug(p := {}) -> Array:
	var v: Array = []
	var n := int(p.get("lang", 32)) / 2
	var bogen := int(p.get("bogen", 2))
	var br := int(p.get("breed", 9))
	var steen: Array = Palet.BAKSTEEN if p.get("soort", "steen") == "baksteen" else Palet.ROTS
	for x in range(-n, n + 1):
		var t := float(x + n) / (2.0 * n)
		var dek := 3 + int(2.6 * sin(t * PI))
		var a := fposmod(t * bogen, 1.0) - 0.5
		var boog := int(5.6 * sqrt(maxf(0.0, 1.0 - a * a * 5.6))) - 2
		for z in br:
			var rand := z == 0 or z == br - 1
			for y in range(-3, dek):
				if y < boog and absf(a) < 0.42: continue
				if not rand and y < dek - 1: continue
				v.append({"x": x, "y": y, "z": z - br / 2, "k": steen[2 if (y + x / 3) % 3 == 0 else 1]})
			v.append({"x": x, "y": dek, "z": z - br / 2, "k": Palet.STEEN[2] if not rand else steen[1]})
			if rand: v.append({"x": x, "y": dek + 1, "z": z - br / 2, "k": steen[0]})
			if rand and x % 4 == 0: v.append({"x": x, "y": dek + 2, "z": z - br / 2, "k": steen[0]})
	for x in [-n + 1, 0, n - 1]:
		for z in [-br / 2, br - 1 - br / 2]:
			var dek := 3 + int(2.6 * sin(float(x + n) / (2.0 * n) * PI))
			Vorm.bx(v, x, dek + 2, z, 1, 5, 1, IJZER)
			Vorm.bx(v, x, dek + 7, z, 1, 2, 1, Palet.LICHT)
	return v

static func put(p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 3.2, 3, Palet.STEEN[2])
	Vorm.cil(v, 0, 3, 0, 2.0, 1, Palet.WATER[4])
	for z in [-3, 3]: Vorm.bx(v, 0, 3, z, 1, 6, 1, HOUT[4])
	var dk: Array = DAK[p.get("dak", "rood")]
	for j in 3: Vorm.bx(v, -3 + j, 9 + j, -4, 7 - 2 * j, 1, 9, dk[1 if j % 2 == 0 else 2])
	return v

static func kraam(p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -3, 0, -4, 5, 4, 8, HOUT[2])
	for z in [-3, -1, 1, 3]: Vorm.bx(v, 0, 4, z, 2, 1, 1, [Palet.ROOD[1], Palet.GEEL[2], Palet.LOOF[3], Palet.HERFST[2]][(z + 3) / 2])
	for q in [[-4, -4], [-4, 4], [3, -4], [3, 4]]: Vorm.bx(v, q[0], 0, q[1], 1, 9, 1, HOUT[4])
	var k: Color = {"geel": Palet.GEEL[2], "blauw": Palet.BLAUW[2], "groen": Palet.MINT[3], "rood": Palet.ROOD[1]}[p.get("kleur", "geel")]
	for z in range(-5, 6):
		for x in range(-5, 6): v.append({"x": x, "y": 9 + (2 if absi(x) < 2 else 1 if absi(x) < 4 else 0), "z": z, "k": k if posmod(z, 4) < 2 else WIT[0]})
	return v

static func eend(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -2, 0, -1, 4, 2, 3, WIT[0])
	Vorm.bx(v, 1, 2, -1, 2, 2, 2, WIT[0])
	Vorm.bx(v, 3, 2, 0, 1, 1, 1, Palet.HERFST[2])
	return v

# ------------------------------------------------------------------ huizen in de stad

## Een smal hoog huis met een gevel: "trap" "klok" "punt" "lijst". b = diep, d = breed, h = muur tot aan het dak. Ramen op elke verdieping.
static func gevel(p := {}) -> Array:
	var v: Array = []
	var b := int(p.get("b", 9))
	var d := int(p.get("d", 7))
	var h := int(p.get("h", 13))
	var muur: Color = MUUR[p.get("muur", "creme")]
	var dak: Array = DAK[p.get("dak", "lei")]
	var soort: String = p.get("gevel", "trap")
	var zaad := int(p.get("zaad", 1))
	var x0 := -b / 2
	var z0 := -d / 2
	var x1 := x0 + b - 1
	var m := z0 + (d - 1) / 2.0
	var half := d / 2.0
	Vorm.bx(v, x0, 0, z0, b, h, d, muur)
	# het dak: de nok loopt van voor naar achter
	for j in ceili(half) + 1:
		var r := half - j
		for z in range(z0 - 1, z0 + d + 1):
			var a := absf(z - m)
			if a > r + 0.5: continue
			for x in range(x0, x1 + 1):
				v.append({"x": x, "y": h + j, "z": z, "k": dak[2 if (x + j) % 4 == 0 else 1] if a > r - 0.6 else muur})
	# de gevel steekt boven het dak uit, met een witte rand
	for z in range(z0, z0 + d):
		var a := absf(z - m)
		var e := 0
		match soort:
			"trap": e = int(half - a + 0.01) * 2 + 1
			"klok": e = int(half * 2.3 * (1.0 - pow(a / half, 1.5))) + 1
			"punt": e = int((half - a) * 1.25) + 1
			"lijst": e = 3
		for y in range(h, h + e): v.append({"x": x1, "y": y, "z": z, "k": muur})
		v.append({"x": x1, "y": h + e, "z": z, "k": WIT[0]})
		if soort == "lijst": v.append({"x": x1 + 1, "y": h + e, "z": z, "k": WIT[1]})
	Vorm.verf(v, x0, x1, 0, 0, z0, z0 + d, Palet.STEEN[3])
	# ramen
	var laag := 0
	for y in range(6 if p.get("winkel", "") == "" else 7, h - 1, 5):
		for z in range(z0 + 1, z0 + d - 1, 3 if d > 5 else 2):
			_raam(v, "x", x1, z, y, 2 if d > 5 else 1, 3, Ruis.punt(laag, z, zaad) < 0.62)
		for x in range(x0 + 1, x1 - 1, 4): _raam(v, "z", z0 + d - 1, x, y, 2, 3, Ruis.punt(laag + 7, x, zaad) < 0.5)
		laag += 1
	_raam(v, "x", x1, roundi(m), h + 1, 1, 2, true)
	# deur, of een winkel met een luifel
	if p.get("winkel", "") == "":
		Vorm.verf(v, x1, x1, 0, 4, z0 + 1, z0 + 2, [Palet.MINT[4], Palet.ROOD[3], Palet.BLAUW[4]][zaad % 3])
		_raam(v, "x", x1, z0 + d - 3, 2, 2, 2, true)
	else:
		Vorm.verf(v, x1, x1, 1, 4, z0 + 1, z0 + d - 2, Palet.LICHT)
		Vorm.verf(v, x1, x1, 0, 4, z0 + 1, z0 + 2, HOUT[5])
		var k: Color = {"groen": GROEN, "rood": Palet.ROOD[2], "blauw": Palet.BLAUW[3], "geel": Palet.GEEL[2]}[p["winkel"]]
		for z in range(z0, z0 + d): Vorm.bx(v, x1 + 1, 5, z, 3, 1, 1, k if posmod(z, 2) else WIT[0])
	if p.get("schoorsteen", false): Vorm.bx(v, x0 + 1, h + 1, z0 + d - 2, 2, int(half) + 3, 2, Palet.BAKSTEEN[2])
	return v

## Praatum: de stadsklok. Hij slaat elk kwartier, vals.
static func klokkentoren(_p := {}) -> Array:
	var v: Array = []
	var r := 6
	Vorm.bx(v, -r - 1, 0, -r - 1, 2 * r + 3, 2, 2 * r + 3, Palet.STEEN[2])
	for y in range(2, 34):
		for x in range(-r, r + 1):
			for z in range(-r, r + 1):
				if absi(x) < r and absi(z) < r: continue
				var a := z if absi(x) == r else x
				var hoek := absi(x) == r and absi(z) == r or (absi(a) >= r - 1)
				v.append({"x": x, "y": y, "z": z, "k": Palet.PLEISTER[1] if hoek or y in [10, 11, 22, 23] else Palet.BAKSTEEN[1 if (a + y / 2 * 2) % 4 else 0]})
	Vorm.verf(v, r, r, 2, 8, -2, 2, HOUT[5])
	_raam(v, "x", r, -1, 14, 3, 5, true)
	_raam(v, "z", r, -1, 14, 3, 5, true)
	# de wijzerplaat, aan twee kanten
	for a in range(-4, 5):
		for y in range(-4, 5):
			var af := Vector2(a, y).length()
			if af > 4.6: continue
			var k: Color = Palet.GEEL[3] if af > 3.7 else WIT[0]
			if (a == 0 and y >= 0 and y < 3) or (y == 0 and a >= 0 and a < 3): k = OOG
			v.append({"x": r + 1, "y": 28 + y, "z": -a, "k": k})
			v.append({"x": a, "y": 28 + y, "z": r + 1, "k": k})
	Vorm.bx(v, -r - 1, 34, -r - 1, 2 * r + 3, 1, 2 * r + 3, WIT[1])
	for q in [[-r, -r], [-r, r], [r, -r], [r, r]]: Vorm.bx(v, q[0], 35, q[1], 1, 6, 1, WIT[1])
	Vorm.bx(v, -r + 1, 35, -r + 1, 2 * r - 1, 1, 2 * r - 1, Palet.STEEN[3])
	Vorm.ell(v, 0, 38, 0, 2.6, 2.8, 2.6, Palet.GEEL[3])
	for j in 14:
		var s := 7.6 - j * 0.56
		for x in range(-8, 9):
			for z in range(-8, 9):
				if absf(x) <= s and absf(z) <= s and (absf(x) > s - 1.8 or absf(z) > s - 1.8): v.append({"x": x, "y": 41 + j, "z": z, "k": LEI[2 if (j + x + 16) % 4 == 0 else 1] if j > 0 else LEI[3]})
	Vorm.bx(v, 0, 55, 0, 1, 3, 1, Palet.GEEL[3])
	Vorm.ell(v, 0, 58, 0, 1.4, 1.4, 1.4, Palet.GEEL[2])
	# er hangt een sok aan (niemand heeft het gedaan)
	for y in 5: Vorm.bx(v, -5, 34 - y, r + 2, 1, 1, 1, Palet.BLAUW[3] if y % 2 else Palet.GEEL[2])
	Vorm.bx(v, -5, 29, r + 2, 2, 1, 1, Palet.BLAUW[3])
	return v

static func telefooncel(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -2, 0, -2, 5, 1, 5, Palet.STEEN[3])
	Vorm.bx(v, -2, 1, -2, 5, 9, 5, GROEN)
	Vorm.verf(v, 2, 2, 3, 8, -1, 1, Palet.LICHT)
	Vorm.verf(v, -1, 1, 3, 8, 2, 2, Palet.LICHT)
	Vorm.verf(v, 2, 2, 5, 5, -1, 1, GROEN)
	Vorm.verf(v, -1, 1, 5, 5, 2, 2, GROEN)
	Vorm.bx(v, -2, 10, -2, 5, 1, 5, Palet.MINT[3])
	Vorm.bx(v, -1, 11, -1, 3, 1, 3, GROEN)
	return v

## Een fontein met een reiger erop.
static func fontein(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 6.2, 2, Palet.STEEN[1])
	Vorm.cil(v, 0, 2, 0, 5.0, 1, Palet.WATER[2])
	Vorm.cil(v, 0, 0, 0, 1.6, 6, Palet.STEEN[2])
	Vorm.cil(v, 0, 6, 0, 2.6, 1, Palet.STEEN[1])
	for q in [[0, 7], [0, 8], [0, 9], [0, 10]]: Vorm.bx(v, 0, q[1], 0, 1, 1, 1, IJZER)
	Vorm.bx(v, -2, 10, 0, 4, 2, 1, IJZER)
	Vorm.bx(v, 1, 12, 0, 1, 3, 1, IJZER)
	Vorm.bx(v, 1, 14, 0, 4, 1, 1, IJZER)
	for q in [[3, 3, 0], [-3, 3, 0], [0, 3, 3], [0, 3, -3]]: Vorm.bx(v, q[0], q[1], q[2], 1, 2, 1, Palet.WATER[0])
	return v

static func tram(p := {}) -> Array:
	var v: Array = []
	var k: Color = Palet.ROOD[2] if p.get("kleur", "rood") == "rood" else GROEN
	Vorm.bx(v, -9, 0, -2, 18, 1, 5, IJZER)
	Vorm.bx(v, -10, 1, -3, 20, 3, 7, k)
	Vorm.bx(v, -10, 4, -3, 20, 4, 7, Palet.PLEISTER[0])
	Vorm.bx(v, -10, 8, -3, 20, 1, 7, k)
	Vorm.bx(v, -8, 9, -2, 16, 1, 5, Palet.STEEN[2])
	for x in range(-8, 9, 4): _raam(v, "z", 3, x, 5, 3, 2, true)
	_raam(v, "x", 9, -2, 5, 5, 2, true)
	Vorm.verf(v, 9, 9, 2, 2, 0, 0, Palet.LICHT)
	Vorm.bx(v, 0, 10, 0, 1, 3, 1, IJZER)
	Vorm.bx(v, -2, 13, 0, 5, 1, 1, IJZER)
	return v

## Regelrecht: het stadhuis met de loketten. Alles precies even ver uit elkaar.
static func stadhuis(_p := {}) -> Array:
	var v: Array = []
	var b := 15
	var d := 31
	var h := 19
	var x0 := -b / 2
	var z0 := -d / 2
	var x1 := x0 + b - 1
	var muur: Color = Palet.PLEISTER[1]
	# alleen de schil: binnenin is niets
	for x in range(x0, x1 + 1):
		for z in range(z0, z0 + d):
			for y in h: if x in [x0, x1] or z in [z0, z0 + d - 1] or y == h - 1: v.append({"x": x, "y": y, "z": z, "k": Palet.STEEN[2] if y < 2 else Palet.PLEISTER[0] if y in [8, 9] else muur})
	Vorm.bx(v, x0 - 1, h, z0 - 1, b + 2, 1, d + 2, WIT[0])
	for j in 5: for x in range(x0 + j, x1 + 1 - j): for z in range(z0 + j, z0 + d - j):
		if x in [x0 + j, x1 - j] or z in [z0 + j, z0 + d - 1 - j] or j == 4: v.append({"x": x, "y": h + 1 + j, "z": z, "k": LEI[2 if (x + z + j) % 4 == 0 else 1]})
	for z in range(z0 + 2, z0 + d - 2, 4):
		for y in [4, 12]: _raam(v, "x", x1, z, y, 2, 4, Ruis.punt(z, y, 3) < 0.66)
	for x in range(x0 + 2, x1 - 1, 4):
		for y in [4, 12]: _raam(v, "z", z0 + d - 1, x, y, 2, 4, Ruis.punt(x, y, 4) < 0.6)
	# zuilen en een trap in het midden
	var m := z0 + d / 2
	for z in [m - 5, m - 2, m + 1, m + 4]: Vorm.bx(v, x1 + 3, 2, z, 2, 12, 2, WIT[0])
	Vorm.bx(v, x1 + 1, 14, m - 6, 5, 2, 13, WIT[1])
	for j in 5: Vorm.bx(v, x1 + 1, 16 + j, m - 5 + j, 4, 1, 11 - 2 * j, WIT[0])
	for j in 2: Vorm.bx(v, x1 + 1, j, m - 6, 7 - 2 * j, 1, 13, Palet.STEEN[1])
	Vorm.verf(v, x1, x1, 2, 9, m - 1, m + 1, GROEN)
	# het torentje met de koepel
	for y in range(h + 4, h + 15): Vorm.cil(v, 0, y, m, 3.6, 1, WIT[0] if y in [h + 4, h + 14] else muur)
	for a in [[3, 0], [0, 3]]: Vorm.bx(v, a[0], h + 8, m + a[1], 1, 4, 1, Palet.LICHT)
	var n := v.size()
	Vorm.ell(v, 0, h + 15, m, 4.6, 5.0, 4.6, Palet.MINT[3], {"ymin": h + 15})
	for i in range(n, v.size()): if (int(v[i]["x"]) + int(v[i]["z"]) + 40) % 4 == 0: v[i]["k"] = Palet.MINT[4]
	Vorm.bx(v, 0, h + 20, m, 1, 4, 1, Palet.GEEL[3])
	return v

## Een paal vol borden. Er hangen er elfduizend. De streepjes zijn regels.
static func bordenpaal(p := {}) -> Array:
	var v: Array = []
	var zaad := int(p.get("zaad", 1))
	var n := int(p.get("n", 3))
	Vorm.bx(v, 0, 0, 0, 1, 6 + n * 4, 1, IJZER)
	for i in n:
		var y := 5 + i * 4
		var br := 4 + Ruis.heel(i, 1, zaad) % 3
		var z := -1 - Ruis.heel(i, 2, zaad) % (br - 1)
		var k: Color = [Palet.ROOD[2], Palet.BLAUW[3], GROEN, Palet.GEEL[2], WIT[1]][Ruis.heel(i, 3, zaad) % 5]
		Vorm.bx(v, 1, y, z, 1, 4, br, k)
		Vorm.bx(v, 1, y + 1, z + 1, 1, 2, br - 2, WIT[0])
		if br > 4: Vorm.verf(v, 1, 1, y + 2, y + 2, z + 2, z + br - 3, OOG)
	return v

## De grote sluis, rivier langs x. `breed` = het water (langs z). De muren en de werf; de deuren zijn een eigen model.
static func sluis(p := {}) -> Array:
	var v: Array = []
	var w := int(p.get("breed", 20)) / 2
	var n := int(p.get("lang", 56)) / 2
	for kant: int in [-1, 1]:
		for x in range(-n, n + 1):
			for k in 5:
				var z := kant * (w + k)
				var top := 1
				for y in range(-3, top + 1):
					if k > 0 and y < top: continue
					v.append({"x": x, "y": y, "z": z, "k": WIT[1] if y == top and k == 0 else Palet.STEEN[1 if (x / 5 + k / 2) % 2 else 2] if y == top else Palet.BAKSTEEN[2 if (x + y * 2) % 5 else 3]})
		for x in [-n + 2, -10, 10, n - 2]:
			Vorm.bx(v, x, 2, kant * (w + 1), 1, 2, 1, OOG)
			Vorm.bx(v, x, 4, kant * (w + 1), 1, 1, 1, WIT[0])
	return v

## Een paar sluisdeuren: beeld 0 dicht, 1 half, 2 open tegen de muur. De punt wijst stroomopwaarts (-x).
static func sluisdeur(p := {}) -> Array:
	var v: Array = []
	var w := int(p.get("breed", 20)) / 2
	var k := int(p.get("beeld", 0))
	for kant: int in [-1, 1]:
		var hoek: float = [deg_to_rad(68), deg_to_rad(36), deg_to_rad(4)][k]
		var lang := w / sin(deg_to_rad(68))
		for i2 in int(lang * 2) + 1:
			var i := i2 / 2.0
			var x := roundi(-cos(hoek) * i)
			var z := kant * roundi(w - sin(hoek) * i)
			for y in range(-3, 4):
				var bal := y == 3
				v.append({"x": x, "y": y, "z": z, "k": WIT[0] if bal else HOUT[5] if y in [-1, 1] or i2 % 6 == 0 else HOUT[3]})
			v.append({"x": x + 1, "y": 3, "z": z, "k": WIT[0]})
		# de balk waarmee Bever hem openduwt, wit met rood
		for i in 11:
			var x := roundi(cos(hoek) * i)
			var z := kant * roundi(w + sin(hoek) * i)
			Vorm.bx(v, x, 4, z, 1, 1, 1, Palet.ROOD[2] if i > 7 else WIT[0])
	return v

static func stuw(p := {}) -> Array:
	var v: Array = []
	var n := int(p.get("breed", 8)) / 2
	for z in range(-n, n + 1): for y in range(-2, 2): v.append({"x": 0, "y": y, "z": z, "k": HOUT[3 if z % 3 else 5]})
	return v

# ------------------------------------------------------------------ de haven

static func pakhuis(p := {}) -> Array:
	var v := gevel({"b": p.get("b", 14), "d": p.get("d", 11), "h": p.get("h", 17), "muur": p.get("muur", "donker"), "dak": p.get("dak", "lei"), "gevel": "punt", "zaad": p.get("zaad", 1)})
	var x1: int = -int(p.get("b", 14)) / 2 + int(p.get("b", 14)) - 1
	var h := int(p.get("h", 17))
	# luiken in het midden, en een balk met een haak
	for y in [1, 7, 13]:
		if y + 4 > h + 2: continue
		Vorm.verf(v, x1, x1, y, y + 3, -1, 1, Palet.BLAUW[4] if p.get("luik", "blauw") == "blauw" else GROEN)
	Vorm.bx(v, x1, h + 4, 0, 5, 1, 1, HOUT[5])
	Vorm.bx(v, x1 + 4, h - 2, 0, 1, 6, 1, IJZER)
	Vorm.bx(v, x1 + 3, h - 5, -1, 3, 3, 3, HOUT[1])
	return v

## Het hotel aan de kade: wit, met een groene koepel op de hoek.
static func hotel(_p := {}) -> Array:
	var v: Array = []
	var b := 20
	var d := 20
	var h := 24
	var x0 := -b / 2
	var z0 := -d / 2
	var x1 := x0 + b - 1
	var z1 := z0 + d - 1
	for x in range(x0, x1 + 1): for z in range(z0, z1 + 1): for y in h:
		if x in [x0, x1] or z in [z0, z1] or y == h - 1: v.append({"x": x, "y": y, "z": z, "k": Palet.STEEN[2] if y < 1 else Palet.PLEISTER[1] if y % 6 == 5 else WIT[0]})
	for j in 5: for x in range(x0 + j, x1 + 1 - j): for z in range(z0 + j, z1 + 1 - j):
		if x in [x0 + j, x1 - j] or z in [z0 + j, z1 - j] or j == 4: v.append({"x": x, "y": h + j, "z": z, "k": LEI[3 if (x + z) % 5 == 0 else 2]})
	for y in [7, 13, 19]:
		for a in range(2, d - 4, 4): _raam(v, "x", x1, z0 + a, y, 2, 3, Ruis.punt(a, y, 5) < 0.7)
		for a in range(2, b - 4, 4): _raam(v, "z", z1, x0 + a, y, 2, 3, Ruis.punt(a, y, 6) < 0.7)
	# de hoek met de koepel
	for y in range(0, h + 6): Vorm.cil(v, x1 - 1, y, z1 - 1, 3.6, 1, WIT[1] if y % 6 == 5 else WIT[0])
	for y in [7, 13, 19, 25]: for a in [[3, 1], [1, 3]]: Vorm.verf(v, x1 - 1 + a[0], x1 - 1 + a[0], y, y + 2, z1 - 1 + a[1] - 1, z1 - 1 + a[1], Palet.LICHT)
	var n := v.size()
	Vorm.ell(v, x1 - 1, h + 6, z1 - 1, 4.5, 5.2, 4.5, Palet.MINT[3], {"ymin": h + 6})
	for i in range(n, v.size()): if (int(v[i]["x"]) - int(v[i]["z"]) + 40) % 3 == 0: v[i]["k"] = Palet.MINT[4]
	Vorm.bx(v, x1 - 1, h + 11, z1 - 1, 1, 3, 1, Palet.GEEL[3])
	# de luifel met lampjes
	Vorm.verf(v, x1, x1, 1, 4, z0 + 3, z0 + 11, Palet.LICHT)
	Vorm.verf(v, x1, x1, 0, 4, z0 + 6, z0 + 8, HOUT[5])
	for z in range(z0 + 2, z0 + 13): Vorm.bx(v, x1 + 1, 5, z, 4, 1, 1, Palet.ROOD[2] if z % 2 else GROEN)
	return v

static func kraan(_p := {}) -> Array:
	var v: Array = []
	for q in [[-3, -3], [-3, 3], [3, -3], [3, 3]]: Vorm.bx(v, q[0], 0, q[1], 1, 9, 1, Palet.BLAUW[4])
	Vorm.bx(v, -3, 9, -3, 7, 1, 7, Palet.BLAUW[3])
	Vorm.bx(v, -2, 10, -2, 5, 5, 5, Palet.GEEL[2])
	Vorm.verf(v, 2, 2, 12, 13, -1, 1, Palet.LICHT)
	Vorm.verf(v, -1, 1, 12, 13, 2, 2, Palet.LICHT)
	Vorm.tak(v, Vector3(0, 15, 0), Vector3(2, 31, 14), 0.6, Palet.GEEL[3])
	Vorm.tak(v, Vector3(0, 15, 0), Vector3(-2, 22, -5), 0.6, Palet.GEEL[3])
	Vorm.bx(v, 2, 16, 14, 1, 15, 1, IJZER)
	Vorm.bx(v, 1, 11, 13, 3, 5, 3, HOUT[2])
	return v

## De pont van Otter: een plat rond dek met een hutje.
static func pont(_p := {}) -> Array:
	var v: Array = []
	for y in 3: Vorm.ell(v, 0, y, 0, 10.0 - (1.0 if y == 0 else 0.0), 0.6, 6.0 - (0.8 if y == 0 else 0.0), HOUT[5] if y == 0 else Palet.ROOD[3] if y == 1 else HOUT[1])
	for i in 26:
		var a := TAU * i / 26.0
		var x := roundi(cos(a) * 9.0)
		var z := roundi(sin(a) * 5.0)
		if absi(x) > 7 and absi(z) < 3: continue
		if i % 3 == 0: Vorm.bx(v, x, 3, z, 1, 2, 1, WIT[1])
		Vorm.bx(v, x, 5, z, 1, 1, 1, WIT[0])
	Vorm.bx(v, -2, 3, -2, 5, 6, 5, Palet.MINT[2])
	Vorm.verf(v, 2, 2, 5, 7, -1, 1, Palet.LICHT)
	Vorm.verf(v, -1, 1, 5, 7, 2, 2, Palet.LICHT)
	Vorm.bx(v, -3, 9, -3, 7, 1, 7, WIT[0])
	Vorm.bx(v, -1, 10, -1, 2, 3, 2, IJZER)
	Vorm.bx(v, -1, 13, -1, 2, 1, 2, Palet.ROOD[2])
	return v

## Een groot zeilschip aan de kade, met opgerolde zeilen; of varend met bolle zeilen ("zeil": true).
static func schip(p := {}) -> Array:
	var v: Array = []
	var zeil: bool = p.get("zeil", false)
	var romp: Color = Palet.BLAUW[4] if p.get("kleur", "blauw") == "blauw" else Palet.ROOD[3]
	for x in range(-14, 16):
		var t := absf(x) / 15.0
		var br := 4.0 * sqrt(maxf(0.0, 1.0 - pow(t, 2.6)))
		var op := 2 if x > 10 or x < -11 else 0
		for y in range(0, 5 + op):
			var bb := br * (0.55 + 0.45 * minf(1.0, (y + 1) / 3.0))
			for z in range(-ceili(bb), ceili(bb) + 1):
				if absf(z) > bb + 0.1: continue
				if y < 4 + op and absf(z) < bb - 1.2 and y > 0: continue
				v.append({"x": x, "y": y, "z": z, "k": HOUT[1] if y == 3 + op and absf(z) < bb - 0.9 else WIT[0] if y == 4 + op else romp if y > 0 else HOUT[5]})
	for m: Array in [[-7, 24], [1, 30], [8, 24]]:
		Vorm.bx(v, m[0], 4, 0, 1, m[1], 1, HOUT[4])
		for y in [10, 17, 24]:
			if y > m[1]: continue
			var br: int = 6 - (y - 10) / 5
			if zeil:
				for z in range(-br, br + 1): for yy in 6: v.append({"x": m[0] + (2 if yy in [2, 3] else 1), "y": y - 2 + yy, "z": z, "k": WIT[0] if absi(z) < br else WIT[1]})
			else: Vorm.bx(v, m[0], y + 3, -br, 1, 1, br * 2 + 1, HOUT[4])
			if not zeil: Vorm.bx(v, m[0], y + 4, -br + 1, 1, 1, br * 2 - 1, WIT[1])
		Vorm.bx(v, m[0], 4 + m[1], 0, 1, 2, 1, HOUT[4])
		Vorm.bx(v, m[0] - 3, 4 + m[1], 0, 3, 2, 1, Palet.ROOD[2])
	Vorm.tak(v, Vector3(14, 6, 0), Vector3(21, 10, 0), 0.0, HOUT[4])
	return v

## De vuurtoren. beeld 1 = de lamp aan.
static func vuurtoren(p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 7.4, 2, Palet.ROTS[2])
	for y in 34: Vorm.cil(v, 0, 2 + y, 0, lerpf(5.2, 3.2, y / 33.0), 1, Palet.ROOD[2] if (y / 7) % 2 else WIT[0])
	Vorm.cil(v, 0, 36, 0, 5.0, 1, IJZER)
	for i in 14:
		var a := TAU * i / 14.0
		Vorm.bx(v, roundi(cos(a) * 4.6), 37, roundi(sin(a) * 4.6), 1, 2, 1, WIT[0])
	Vorm.cil(v, 0, 37, 0, 2.6, 5, Palet.LICHT)
	for j in 4: Vorm.cil(v, 0, 42 + j, 0, 3.6 - j, 1, Palet.ROOD[3])
	Vorm.bx(v, 0, 46, 0, 1, 2, 1, IJZER)
	Vorm.verf(v, 4, 6, 2, 7, -1, 1, GROEN)
	for y in [13, 24]: Vorm.verf(v, 3, 6, y, y + 2, 0, 1, Palet.LICHT)
	return v

static func snackbar(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -4, 0, -5, 8, 9, 10, WIT[0])
	Vorm.verf(v, 3, 3, 4, 7, -4, 3, Palet.LICHT)
	Vorm.verf(v, 3, 3, 0, 3, -5, 4, Palet.BLAUW[3])
	Vorm.verf(v, -2, 2, 4, 6, 4, 4, Palet.LICHT)
	for z in range(-6, 6): Vorm.bx(v, 4, 8, z, 3, 1, 1, Palet.BLAUW[3] if posmod(z, 2) else WIT[0])
	Vorm.bx(v, -5, 9, -6, 10, 1, 12, LEI[3])
	# een zak friet op het dak
	Vorm.bx(v, -1, 10, -2, 3, 4, 5, Palet.ROOD[2])
	for q in [[0, -2, 3], [0, -1, 5], [0, 0, 4], [0, 1, 6], [0, 2, 3], [1, -1, 3], [1, 1, 4]]: Vorm.bx(v, q[0], 14, q[1], 1, q[2], 1, Palet.GEEL[2])
	return v

## De krant: De Bron. Een smal hoog huis met een wereldbol vol licht op het dak, en een opgerolde krant als uithangbord.
static func krant(_p := {}) -> Array:
	var v := gevel({"b": 13, "d": 13, "h": 24, "muur": "zand", "dak": "lei", "gevel": "lijst", "zaad": 4})
	for i in range(v.size() - 1, -1, -1): if v[i]["y"] > 27: v.remove_at(i)
	Vorm.bx(v, -6, 27, -6, 13, 1, 13, Palet.STEEN[2])
	Vorm.cil(v, 0, 28, 0, 2.0, 4, IJZER)
	Vorm.ell(v, 0, 36, 0, 4.6, 4.6, 4.6, Palet.LICHT)
	for q in v:
		if q["y"] >= 31 and q["k"] == Palet.LICHT and (posmod(int(q["x"]) * 2 + int(q["y"]), 7) < 2 and posmod(int(q["z"]) + 9, 5) < 3): q["k"] = Palet.LICHT_D
	Vorm.bx(v, 7, 12, 1, 2, 9, 4, WIT[0])
	for y in [14, 16, 18]: Vorm.bx(v, 9, y, 2, 0, 1, 2, OOG)
	Vorm.verf(v, 8, 8, 14, 14, 2, 3, OOG)
	Vorm.verf(v, 8, 8, 16, 16, 2, 3, OOG)
	Vorm.verf(v, 8, 8, 18, 18, 1, 4, OOG)
	return v

# ------------------------------------------------------------------ klein spul

static func lantaarn(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 1, 10, 1, IJZER)
	Vorm.bx(v, -1, 10, -1, 3, 1, 3, IJZER)
	Vorm.bx(v, -1, 11, -1, 3, 2, 3, Palet.LICHT)
	Vorm.bx(v, -1, 13, -1, 3, 1, 3, IJZER)
	return v

## De waslijn van Geit: sok, rok, blok.
static func waslijn(_p := {}) -> Array:
	var v: Array = []
	for x in [-10, 10]:
		Vorm.bx(v, x, 0, 0, 1, 12, 1, HOUT[4])
		Vorm.bx(v, x, 11, -1, 1, 1, 3, HOUT[4])
	for x in range(-9, 10): Vorm.bx(v, x, 11 - int(1.6 * cos(x / 10.0 * PI / 2.0)), 0, 1, 1, 1, WIT[3])
	for q: Array in [[-8, 3, 5, Palet.BLAUW[3]], [-4, 4, 4, Palet.ROZE[2]], [1, 3, 6, WIT[0]], [5, 4, 4, Palet.GEEL[2]]]:
		for y in q[2]: Vorm.bx(v, q[0], 9 - y, 0, q[1], 1, 1, q[3] if y % 2 == 0 or q[0] != -8 else Palet.GEEL[2])
	return v

## Een rabarberblad als huis: zo groot is de wereld voor een slak.
static func rabarber(p := {}) -> Array:
	var v: Array = []
	var r: float = p.get("r", 8.0)
	Vorm.tak(v, Vector3(-2, 0, -2), Vector3(1, 9, 1), 1.1, Palet.ROZE[3])
	for x in range(-ceili(r), ceili(r) + 1):
		for z in range(-ceili(r), ceili(r) + 1):
			var af := Vector2(x, z).length()
			var rand := r * (0.88 + 0.12 * sin(atan2(z, x) * 6.0))
			if af > rand: continue
			var y := 12 - int(af * af / (r * 2.0))
			var nerf := x == z or (absi(absi(x) - absi(z)) < 1 and af > 2.0)
			v.append({"x": x + 1, "y": y, "z": z + 1, "k": Palet.ROZE[1] if nerf else Palet.LOOF[1 if af > rand - 1.6 else 2 if (x * 3 + z * 5 + 40) % 4 else 3]})
			v.append({"x": x + 1, "y": y - 1, "z": z + 1, "k": Palet.LOOF[4]})
	return v

static func slakhuis(_p := {}) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 5, 0, 5.6, 5.6, 4.2, Palet.HERFST[1], {"ymin": 0})
	for q in v:
		var a := Vector2(q["x"], int(q["y"]) - 5)
		if fposmod(a.length() * 1.0 - atan2(a.y, a.x) / TAU * 2.6, 2.6) < 1.0: q["k"] = Palet.HERFST[3]
	Vorm.bx(v, 4, 0, -1, 2, 5, 3, HOUT[4])
	Vorm.bx(v, 5, 3, 0, 1, 1, 1, Palet.LICHT)
	Vorm.bx(v, -2, 9, 0, 2, 4, 2, Palet.BAKSTEEN[2])
	return v

static func stapsteen(p := {}) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 0, 0, p.get("r", 2.6), 1.7, 2.3, Palet.STEEN[1], {"ymin": -1})
	return v

static func bankje(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 2, -3, 2, 1, 7, HOUT[2])
	Vorm.bx(v, -1, 3, -3, 1, 3, 7, HOUT[2])
	for z in [-3, 3]: Vorm.bx(v, 0, 0, z, 1, 2, 1, HOUT[5])
	return v

static func bus(_p := {}) -> Array:
	var v: Array = []
	for q in [[-5, -2], [-5, 2], [4, -2], [4, 2]]: Vorm.bx(v, q[0], 0, q[1], 2, 2, 1, OOG)
	Vorm.bx(v, -7, 1, -2, 15, 3, 5, Palet.GEEL[2])
	Vorm.bx(v, -7, 4, -2, 15, 3, 5, WIT[0])
	Vorm.bx(v, -7, 7, -2, 15, 1, 5, Palet.GEEL[3])
	for x in range(-6, 6, 3): _raam(v, "z", 2, x, 4, 2, 2, true)
	_raam(v, "x", 7, -1, 4, 3, 2, true)
	return v

static func haag(p := {}) -> Array:
	var v: Array = []
	var n := int(p.get("lang", 10))
	for x in n: for z in 3: for y in 3: v.append({"x": x - n / 2, "y": y, "z": z - 1, "k": Palet.LOOF[2 + int(Ruis.punt(x * 3 + z, y, 3) * 2.2)]})
	return v

static func hekje(p := {}) -> Array:
	var v: Array = []
	var n := int(p.get("lang", 12))
	for x in n:
		if x % 3 == 0: Vorm.bx(v, x - n / 2, 0, 0, 1, 4, 1, WIT[0])
		Vorm.bx(v, x - n / 2, 2, 0, 1, 1, 1, WIT[1])
	return v

static func steiger(p := {}) -> Array:
	var v: Array = []
	var n := int(p.get("lang", 14))
	for x in n: Vorm.bx(v, x, 0, -2, 1, 1, 4, HOUT[2 if x % 2 else 1])
	for x in [0, n / 2, n - 1]: for z in [-2, 1]: Vorm.bx(v, x, -3, z, 1, 5, 1, HOUT[5])
	return v

## Riet is te fijn voor blokjes: dunne halmen van een pixel, met hier en daar een sigaar.
static func riet(p := {}) -> Art.Plaat:
	var zaad := int(p.get("zaad", 1))
	var img := Image.create_empty(19, 20, false, Image.FORMAT_RGBA8)
	for i in 11:
		var x := 3 + Ruis.heel(i, 1, zaad) % 13
		var h := 8 + Ruis.heel(i, 3, zaad) % 9
		var buig := (Ruis.punt(i, 4, zaad) - 0.5) * 3.4
		var voet := 19 - Ruis.heel(i, 5, zaad) % 3
		var k: Color = [Palet.LOOF[2], Palet.LOOF[3], Palet.LOOF[4], Palet.MOS[2], Palet.LOOF[1]][i % 5]
		for y in h:
			var xx := clampi(x + roundi(buig * pow(float(y) / h, 2.0)), 0, 18)
			img.set_pixel(xx, voet - y, k if y > 1 else Palet.LOOF[5])
		if i % 4 == 1:
			var xx := clampi(x + roundi(buig), 0, 18)
			for y in 4: img.set_pixel(xx, maxi(0, voet - h - y), HOUT[5] if y < 3 else HOUT[2])
			if xx < 18: for y in 3: img.set_pixel(xx + 1, maxi(0, voet - h - y), HOUT[4])
	return Art.Plaat.new(img, -9, -18)

static func rots(p := {}) -> Array:
	var v: Array = []
	var r: float = p.get("r", 5.0)
	Vorm.ell(v, 0, r * 0.3, 0, r, r * float(p.get("hoog", 0.9)), r * 0.85, Palet.ROTS[2], {"e": 2.6, "ymin": 0})
	for q in v: q["k"] = Palet.ROTS[1 + int(Ruis.punt(int(q["x"]) / 2 * 3 + int(q["z"]) / 2, int(q["y"]) / 2, int(p.get("zaad", 1))) * 2.4)]
	return v

## Een schoof koren.
static func koren(p := {}) -> Array:
	var v: Array = []
	for y in 7:
		var r := 1.9 - absf(y - 3.0) * -0.28 - 0.8
		for x in range(-2, 3): for z in range(-2, 3):
			if Vector2(x, z).length() <= r + 0.3: v.append({"x": x, "y": y, "z": z, "k": Palet.ROOD[2] if y == 3 else Palet.GEEL[2 if (x + z + y + int(p.get("zaad", 1))) % 3 else 3]})
	return v

static func stoel(p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -1, 1, -1, 3, 1, 3, HOUT[1])
	var k: Color = Palet.ROOD[1] if p.get("kleur", "rood") == "rood" else Palet.BLAUW[2]
	for y in 4: Vorm.bx(v, -2 - y / 3, 1 + y, -1, 1, 1, 3, k if y % 2 else WIT[0])
	return v

static func parasol(p := {}) -> Array:
	var v: Array = []
	var k: Color = {"rood": Palet.ROOD[1], "geel": Palet.GEEL[2], "blauw": Palet.BLAUW[2], "groen": Palet.MINT[3]}[p.get("kleur", "rood")]
	Vorm.bx(v, 0, 0, 0, 1, 9, 1, HOUT[3])
	for j in 3:
		for x in range(-4, 5): for z in range(-4, 5):
			if Vector2(x, z).length() <= 4.3 - j * 1.4: v.append({"x": x, "y": 8 + j, "z": z, "k": k if posmod(int(atan2(z, x) / TAU * 8.0 + 8.0), 2) else WIT[0]})
	return v

static func terras(_p := {}) -> Array:
	var v: Array = []
	for z in [-5, 3]:
		Vorm.cil(v, 0, 3, z, 2.0, 1, WIT[0])
		Vorm.bx(v, 0, 0, z, 1, 3, 1, IJZER)
		for q in [-3, 3]: Vorm.bx(v, q, 0, z, 1, 3, 1, GROEN)
		for q in [-4, 4]: Vorm.bx(v, q, 0, z, 1, 5, 1, GROEN)
	return v

static func boei(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 2.4, 3, Palet.ROOD[2])
	Vorm.cil(v, 0, 3, 0, 1.4, 3, WIT[0])
	Vorm.bx(v, 0, 6, 0, 1, 2, 1, Palet.LICHT)
	return v

static func ton(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 1.6, 4, HOUT[3])
	Vorm.cil(v, 0, 4, 0, 1.3, 1, HOUT[1])
	return v

static func schuur(_p := {}) -> Array:
	var v := huis({"b": 12, "d": 9, "h": 7, "muur": "rood", "dak": "lei"})
	Vorm.verf(v, 5, 5, 0, 5, -2, 2, HOUT[5])
	return v

static func hooi(p := {}) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 1, 0, 3.4, 4.4, 3.4, Palet.GEEL[2], {"ymin": 0})
	for q in v: if Ruis.punt(int(q["x"]) * 3 + int(q["z"]), q["y"], int(p.get("zaad", 1))) < 0.35: q["k"] = Palet.GEEL[3]
	return v

## De reiger: hij staat in elke plaats ergens, heel klein. Wie zoekt vindt hem zes keer.
static func reigertje(p := {}) -> Art.Plaat:
	var k := {"k": Color("#3F4560"), "w": WIT[0], "g": LEI[1], "G": LEI[3], "d": LEI[4], "y": Palet.GEEL[3], "p": HOUT[3], "P": HOUT[4]}
	var rij := ["..kkk........", ".kkwwk.......", "..wwwwyyyy...", "...ww........", "...ww........", "...kww.......", "....ww.......", "...wwwg......", "..gwwgGG.....", "..gggGGGGd...", "...gGGGGGdd..", "....GGGGddddk", ".....GGdd....", "......p......", "......p......", "......p......", "......p......", ".....pP......"]
	if p.get("om", false): rij = rij.map(func(r: String) -> String: return r.reverse())
	return preload("res://kern/teken.gd").vel(rij, k, -6, -17)

# ------------------------------------------------------------------ wat beweegt

## Een sloepje met een klein zeil; `hoek` in graden: 0 = langs +x, met de klok mee van boven.
static func sloep(p := {}) -> Array:
	var v: Array = []
	for x in range(-5, 7):
		var t := absf(x - 0.5) / 6.0
		var br := 2.5 * sqrt(maxf(0.0, 1.0 - pow(t, 2.4)))
		for z in range(-3, 4):
			if absf(z) > br: continue
			v.append({"x": x, "y": 0, "z": z, "k": Palet.ROOD[3]})
			if absf(z) > br - 1.1 or x in [-5, 6]: v.append({"x": x, "y": 1, "z": z, "k": WIT[0]})
			else: v.append({"x": x, "y": 0, "z": z, "k": HOUT[1]})
	Vorm.bx(v, 1, 1, 0, 1, 11, 1, HOUT[4])
	for y in range(3, 11):
		var w := int((11 - y) * 0.62) + 1
		for i in w: v.append({"x": -i, "y": y, "z": 0, "k": WIT[0] if y % 4 else Palet.ROOD[1]})
	return gedraaid(v, deg_to_rad(float(p.get("hoek", 0))))

## De fles met een briefje erin.
static func fles(p := {}) -> Array:
	var v: Array = []
	Vorm.ell(v, -1, 0.6, 0, 3.0, 1.5, 1.5, Palet.MINT[1], {"e": 2.6})
	Vorm.bx(v, 2, 0, 0, 2, 2, 1, Palet.MINT[2])
	Vorm.bx(v, 4, 0, 0, 1, 2, 1, HOUT[3])
	Vorm.verf(v, -3, 0, 1, 2, -1, 1, WIT[0])
	return gedraaid(v, deg_to_rad(float(p.get("hoek", 0))))

## Een vlaggetje dat wappert: zes beeldjes. De stok staat op het voetpunt.
static func vlag(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var kl: Array = {"rood": [Color("#F2735F"), Color("#DE5A4E"), Color("#FF9A80")], "geel": [Color("#FBD25F"), Color("#EDB443"), Color("#FFE48E")]}[p.get("kleur", "rood")]
	var img := Image.create_empty(30, 34, false, Image.FORMAT_RGBA8)
	for y in range(3, 34):
		img.set_pixel(1, y, HOUT[5])
		img.set_pixel(2, y, HOUT[2])
		img.set_pixel(3, y, HOUT[4])
	for q in [[1, 1], [2, 1], [3, 1], [1, 2], [2, 2], [3, 2], [2, 0]]: img.set_pixel(q[0], q[1], Palet.GEEL[2] if q[1] < 2 else Palet.GEEL[3])
	var rand: Color = (kl[1] as Color).darkened(0.36)
	for x in 22:
		var t := x / 21.0
		var golf := sin(t * 5.2 - k * TAU / 6.0) * 2.1 * t
		var y0 := 4.0 + golf + t * 1.2
		var y1 := 17.0 + golf - t * 1.2
		if t > 0.72: y1 -= (t - 0.72) * 2.0
		var hap := (t - 0.74) * 20.0 if t > 0.74 else 0.0             # een zwaluwstaart
		var m := (y0 + y1) / 2.0
		var helling := cos(t * 5.2 - k * TAU / 6.0)
		for y in range(0, 24):
			if y < y0 - 1.0 or y > y1 + 1.0: continue
			if hap > 0.0 and absf(y - m) < hap: continue
			var c: Color = kl[0] if absf(helling) < 0.5 else kl[2] if helling < 0.0 else kl[1]
			if y < y0 or y > y1 or x == 21 or (hap > 0.0 and absf(y - m) < hap + 1.0): c = rand
			img.set_pixel(4 + x, y + 1, c)
	return Art.Plaat.new(img, -2, -33)

## Een walvis die even komt kijken: vijf beeldjes, van niets naar een staart en een fontein.
static func walvis(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(46, 34, false, Image.FORMAT_RGBA8)
	var op: int = [3, 7, 10, 10, 7][k]
	for x in 30:
		var t := (x - 14.5) / 15.0
		var hoog := int(op * sqrt(maxf(0.0, 1.0 - t * t)))
		for y in hoog:
			var c: Color = Palet.BLAUW[3] if y > hoog - 3 else Palet.BLAUW[4]
			if y == hoog - 1: c = Palet.BLAUW[2]
			img.set_pixel(3 + x, 31 - y, c)
	if op > 6: for q in [[9, 4], [9, 5]]: img.set_pixel(q[0], 31 - q[1], OOG)
	if k in [2, 3]:
		for y in 12: img.set_pixel(12 + (1 if y > 8 and y % 2 else 0), 20 - y, Palet.WATER[0])
		for q in [[9, 9], [10, 8], [11, 8], [14, 8], [15, 8], [16, 9], [8, 11], [17, 11], [7, 13], [18, 13]]: img.set_pixel(q[0], q[1] + (k - 2) * 2, Palet.WATER[0])
	if op > 6:
		for q in ["..kk...kk..", ".kkkk.kkkk.", "..kkkkkkk..", "....kkk....", "....kkk...."].size():
			var r: String = ["..kk...kk..", ".kkkk.kkkk.", "..kkkkkkk..", "....kkk....", "....kkk...."][q]
			for x in r.length(): if r[x] == "k": img.set_pixel(33 + x, 31 - op + q - 2, Palet.BLAUW[3] if q < 2 else Palet.BLAUW[4])
	for x in range(0, 44): if (x * 7 + k * 3) % 5 < 3: img.set_pixel(x + k % 2, 32, Palet.ZEE[0])
	for x in range(6, 38): if (x * 5 + k) % 7 < 3: img.set_pixel(x, 33, Palet.ZEE[1])
	return Art.Plaat.new(img, -22, -32)

## Een vogeltje in de lucht: vier beeldjes.
static func vogel(p := {}) -> Art.Plaat:
	var rij: Array = [["#.....#", ".#...#.", "..#.#..", "...#...", "......."], [".......", "##...##", "..#.#..", "...#...", "......."], [".......", ".......", "###.###", "...#...", "......."], [".......", ".......", "..###..", "##...##", "......."]][int(p.get("beeld", 0))]
	return preload("res://kern/teken.gd").vel(rij, {"#": Color(p.get("kleur", "#5B5A78"))}, -3, -3)
