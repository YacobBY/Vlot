# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De waslijntuin in blokjes: de achterkant van het huis met zijn dak vol sneeuw, de schutting, de paal, de mand, de ijspegels. Recht van voren: de sneeuwpop, de kat van de buren en de rook.
## Wat er aan de lijn hangt staat in kleren.gd. Het huis en de schutting staan op hun eigen plek (voetpunt: voxel nul).
const Art := preload("res://kern/art.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Beestjes := preload("res://kern/gasten_beestjes.gd")
const Doek := preload("res://plekken/torenhal/doek.gd")
const Spul := preload("res://plekken/torenhal/spul.gd")
const R := preload("res://plekken/torenhal/rijen.gd")
const Kleren := preload("kleren.gd")
const M := preload("maten.gd")

const WIT := Palet.WITHOUT
const SN := Palet.SNEEUW

static func tabel() -> Dictionary:
	return {"huis_": huis_, "huislicht": huislicht, "voorhoop": voorhoop, "schutting": schutting, "paal_": paal_, "mand_": mand_, "pegels": pegels, "sneeuwpop": sneeuwpop, "lijn": lijn, "kat": kat, "rook": rook, "schitter": schitter, "vestpak": vestpak,
		"vest": Kleren.vest, "vent": Kleren.vent, "knijpers": Kleren.knijpers, "sok": Kleren.sok, "muts": Kleren.muts, "rok": Kleren.rok, "vestberg": Kleren.berg, "tent": Kleren.tent,
		"vogel": func(p := {}): return Beestjes.plaat("vogeltje@mees", ["rust", "kijk", "zingt", "vliegA", "vliegB"][p.get("beeld", 0)], 0),
		"niets": func(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)}

# ------------------------------------------------------------------ het huis

const RAAM := [49, 61, 11, 24]
const DEUR := [68, 80, 26]
const SCHOOR := Vector2i(52, 5)

static func huis_(_p := {}) -> Array:
	var v: Array = []
	var x0 := M.HOEK.x
	var z0 := M.HOEK.y
	var pl := [Color("#FBE9C0"), Color("#F5DDAE"), Color("#EBCC9A")]
	for x in range(x0, 92):
		for y in M.MUUR + 3:
			var c: Color = pl[1] if Ruis.wolk(x * 1.0, y * 1.0, 13.0, 4) > 0.42 else pl[2]
			if Ruis.vlek(x, y, 7.0, 9) > 0.80: c = pl[0]
			if y < 4: c = Palet.STEEN[3 if (x / 5 + y / 2) % 2 else 2]
			elif y == 4: c = Palet.STEEN[1]
			if x < x0 + 3: c = WIT[1] if (y / 4) % 2 else WIT[2]
			v.append({"x": x, "y": y, "z": z0, "k": c})
	# het raam: er brandt een lamp, en er hangen gordijntjes
	for x in range(RAAM[0], RAAM[1] + 1):
		for y in range(RAAM[2], RAAM[3] + 1):
			var rand: bool = x in [RAAM[0], RAAM[1]] or y in [RAAM[2], RAAM[3]]
			var kruis: bool = x == (RAAM[0] + RAAM[1]) / 2 or y == (RAAM[2] + RAAM[3]) / 2 + 1
			if rand or kruis: v.append({"x": x, "y": y, "z": z0 + 1, "k": WIT[0] if rand else WIT[1]})
			else:
				var gordijn: bool = (x < RAAM[0] + 3 or x > RAAM[1] - 3) and y > RAAM[2] + 2
				v.append({"x": x, "y": y, "z": z0, "k": Palet.BLAUW[1 if x % 2 else 2] if gordijn else (Palet.LICHT if (x + y) % 5 else Palet.LICHT_D)})
	Vorm.bx(v, RAAM[0] - 1, RAAM[2] - 1, z0 + 1, 15, 1, 3, WIT[2])
	for x in range(RAAM[0] - 1, RAAM[1] + 2): Vorm.bx(v, x, RAAM[2], z0 + 2, 1, 2 if Ruis.punt(x / 2, 3, 5) > 0.4 else 1, 2, SN[0])
	# de achterdeur, met een raampje en een stoepje
	for x in range(DEUR[0], DEUR[1] + 1):
		for y in DEUR[2]:
			var rand: bool = x in [DEUR[0], DEUR[1]] or y == DEUR[2] - 1
			var ruit: bool = x > DEUR[0] + 2 and x < DEUR[1] - 2 and y > 14 and y < 22
			var c: Color = Palet.BLAUW[3]
			if x in [DEUR[0] + 2, DEUR[1] - 2] or y in [2, 11, 13]: c = Palet.BLAUW[4]
			if ruit: c = Palet.LICHT if x != DEUR[0] + 6 else Palet.BLAUW[4]
			v.append({"x": x, "y": y, "z": z0 + (1 if rand else 0), "k": WIT[0] if rand else c})
	Vorm.bx(v, DEUR[0] + 3, 10, z0 + 1, 1, 2, 1, Palet.GEEL[2])
	Vorm.bx(v, DEUR[0] - 2, 0, z0 + 1, 17, 2, 6, Palet.STEEN[2])
	for x in range(DEUR[0] - 2, DEUR[1] + 3): for z in range(z0 + 1, z0 + 7): if Ruis.vlek(x, z, 4.0, 8) > 0.36: v.append({"x": x, "y": 2, "z": z, "k": SN[0]})
	# de goot, met het haakje voor de lijn eronder
	for x in range(x0 - 3, 92):
		Vorm.bx(v, x, M.MUUR + 1, z0 + 5, 1, 2, 2, Palet.STEEN[3] if x % 9 else Palet.STEEN[4])
	var h := M.heel(M.RECHTS.x, M.RECHTS.y + 2.0)
	Vorm.bx(v, 45, 20, z0 + 1, 1, 4, 1, Palet.STEEN[4])
	Vorm.bx(v, 45, 21, z0 + 2, 1, 1, 1, Palet.STEEN[5])
	h.clear()
	# het dak: een dik pak sneeuw, hier en daar eraf gegleden. Per blokje omhoog twee naar achteren: dan is het vooral wit
	for j in 46:
		for x in range(x0 - 4, 96):
			var y := M.MUUR + 3 + j / 2
			var z := z0 + 6 - j
			var bloot := Ruis.wolk(x * 1.0, j * 1.0, 17.0, 23) > 0.66 and j > 4
			var c: Color = SN[0]
			if bloot: c = Palet.DAKPAN[(3 if x % 4 == 0 else (1 if (x / 4 + j / 3) % 3 == 0 else 2))]
			elif Ruis.vlek(x * 0.7, j * 0.8, 9.0, 6) > 0.62: c = SN[1]
			if x < x0 - 2: c = WIT[1] if not bloot else WIT[2]
			v.append({"x": x, "y": y, "z": z, "k": c})
	for x in range(x0 - 4, 96):                                 # de sneeuw puilt over de rand
		var dik := 2 + roundi(2.6 * Ruis.vlek(x, 0.0, 6.0, 31))
		Vorm.bx(v, x, M.MUUR + 3, z0 + 7, 1, dik - 1, 1, SN[0])
		if dik > 3: Vorm.bx(v, x, M.MUUR + 2, z0 + 7, 1, 2, 1, SN[1])
	# de schoorsteen
	for x in range(SCHOOR.x, SCHOOR.x + 8):
		for z in range(SCHOOR.y - 7, SCHOOR.y + 1):
			if x < SCHOOR.x + 7 and z < SCHOOR.y: continue
			for y in range(M.MUUR + 4, M.MUUR + 24): v.append({"x": x, "y": y, "z": z, "k": Palet.BAKSTEEN[3] if y % 3 == 0 or (x + z + (y / 3) * 2) % 5 == 0 else Palet.BAKSTEEN[2 if (x + y) % 7 else 1]})
	Vorm.bx(v, SCHOOR.x - 1, M.MUUR + 24, SCHOOR.y - 8, 10, 2, 10, Palet.STEEN[2])
	Vorm.ell(v, SCHOOR.x + 3.5, M.MUUR + 26, SCHOOR.y - 3.5, 5.4, 2.6, 5.4, SN[0], {"e": 2.6, "ymin": M.MUUR + 26})
	Vorm.cil(v, SCHOOR.x + 3, M.MUUR + 27, SCHOOR.y - 4, 2.2, 4, Palet.BAKSTEEN[3])
	return v

## Een rij ijspegels aan de goot, recht van voren getekend. 0 hangt, 1 en 2 glimmen, 3 drupt. Voetpunt: voxel nul.
static func pegels(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 200, false, Image.FORMAT_RGBA8)
	const IJS := [Color("#FFFFFF"), Color("#E4F3FC"), Color("#C0E0F3"), Color("#98C6E5"), Color("#78A8D0")]
	var x := 172
	var i := 0
	while x < 268:
		var lang := 6 + Ruis.heel(i, 4, 7) % 9 + (9 if i % 3 == 1 else 0)
		var breed := 3 if lang < 12 else (4 if lang < 19 else 5)
		var top := roundi(M.O.y + (x + breed / 2.0 - M.O.x) / 2.0 + 2.0 * (M.HOEK.y + 6) - 2.0 * (M.MUUR + 1)) + 2
		for j in lang:
			var t := float(j) / lang
			var b := maxi(1, roundi(breed * (1.0 - pow(t, 1.25))))
			var a := x + (breed - b + 1) / 2
			for q in b: img.set_pixel(mini(a + q, 269), top + j, IJS[(4 if q == 0 and b > 1 else (0 if q == b - 1 and b > 2 else (1 if t < 0.35 else 2))) if b > 1 else 2])
			img.set_pixel(maxi(a - 1, 0), top + j, Color("#6C97C0") if j < lang - 2 else IJS[3])
		if k in [1, 2] and (i + k) % 3 == 0:
			for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(2, 0), Vector2i(0, 2), Vector2i(-2, 0), Vector2i(0, -2)]: img.set_pixel(clampi(x + breed / 2 + q.x, 0, 269), top + 5 + q.y, Color.WHITE)
		if k == 3 and i % 5 == 1: for q: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 2), Vector2i(1, 2)]: img.set_pixel(clampi(x + breed / 2 + q.x, 0, 269), top + lang + 5 + q.y, IJS[3])
		x += breed + 1 + Ruis.heel(i, 5, 7) % 4
		i += 1
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - M.O.x, r.position.y - M.O.y)

## Alleen het licht achter de ruiten van het huis: op de schaduwkant wordt lamplicht anders grauw. Hetzelfde huis, en dan alleen die pixels, helder.
static func huislicht(_p := {}) -> Art.Plaat:
	var q := Art.bak(huis_())
	var om := {}
	for k: Color in [Palet.LICHT, Palet.LICHT_D]: om[Art._donker(Art.rgb(k), Art.P_LINKS)] = k
	for y in q.img.get_height():
		for x in q.img.get_width():
			var c := Art.rgb(q.img.get_pixel(x, y))
			q.img.set_pixel(x, y, om[c] if q.img.get_pixel(x, y).a > 0.0 and om.has(c) else Color(0, 0, 0, 0))
	return q

## Een hoop sneeuw helemaal vooraan, met een paar dorre halmen. breed, hoog, zaad.
static func voorhoop(p := {}) -> Art.Plaat:
	var half: float = p.get("breed", 90) / 2.0
	var hoog: float = p.get("hoog", 24)
	var zaad: int = p.get("zaad", 1)
	var d := Doek.new(int(half * 2.0) + 8, int(hoog) + 40)
	var c := Vector2(half + 4.0, hoog + 36.0)
	for i in 7:
		var x := c.x + (Ruis.punt(i, 1, zaad) - 0.5) * half * 1.1
		var y := c.y - hoog * (1.0 - pow(absf(x - c.x) / half, 2.0)) + 4.0
		var buig := (Ruis.punt(i, 2, zaad) - 0.5) * 9.0
		var lang := 11.0 + 10.0 * Ruis.punt(i, 3, zaad)
		d.streep(Vector2(x, y), Vector2(x + buig * 0.4, y - lang * 0.6), 1.3, Palet.GEEL, 4.0, 0.0)
		d.streep(Vector2(x + buig * 0.4, y - lang * 0.6), Vector2(x + buig, y - lang), 1.3, Palet.GEEL, 3.0, 0.0)
	for x in range(4, d.b - 4):
		var f := (x + 0.5 - c.x) / half
		if absf(f) >= 1.0: continue
		var top := c.y - hoog * pow(1.0 - f * f, 0.66) * (0.88 + 0.22 * Ruis.vlek(x, 0.0, 15.0, zaad))
		for y in range(roundi(top), d.h):
			var m := y - top
			d.zet(x, y, R.SNEEUW, 3.4 if m < 1.0 else (-0.5 if m < 4.0 else clampf(0.2 + m * 0.055 - f * 0.5 + (0.6 if Ruis.vlek(x, y * 1.7, 12.0, zaad + 5) > 0.60 else 0.0), 0.0, 2.2)))
	var q := Spul.snij(d.klaar(func(_x: int, _y: int) -> float: return 0.0))
	return Art.Plaat.new(q.img, q.dx - int(c.x), q.dy - int(c.y))

# ------------------------------------------------------------------ de schutting

## Hoge planken in zeegroen, met sneeuw erop. Bij LOS hangt er een plank scheef.
const LOS := 71
static func schutting(_p := {}) -> Array:
	var v: Array = []
	var g := [Color("#8CC5B2"), Color("#7BB6A4"), Color("#6CA797"), Color("#5A9386"), Color("#487A72")]
	var z := M.HOEK.y + 1
	var i := 0
	while z < 116:
		var hoog: int = M.SCHUT + [0, 1, 0, -1, 1, 0, 0][i % 7]
		var toon := [1, 0, 1, 2, 1, 0, 2, 1][Ruis.heel(i, 3, 8) % 8] as int
		var los := z <= LOS and z + 6 > LOS
		for b in 6:
			for y in hoog:
				var c: Color = g[toon]
				if b == 5: c = g[4]
				elif Ruis.punt(z + b, y / 5, 6) < 0.14: c = g[mini(toon + 1, 4)]
				elif Ruis.punt(z + b, y / 4, 16) > 0.92: c = g[maxi(toon - 1, 0)]
				if y in [5, 18] and b == 2: c = Palet.STEEN[3]
				if y < 2: c = g[3]
				var zz := z + b + (roundi((hoog - y) * 0.10) if los else 0)
				v.append({"x": M.HOEK.x + (1 if los else 0), "y": y, "z": zz, "k": c})
				if los: v.append({"x": M.HOEK.x - 1, "y": y, "z": z + b, "k": Color("#4D5B66")})
			var dik := 2 + int(Ruis.vlek(z + b, 0.0, 5.0, 14) * 2.4)
			if b < 5 or dik > 2:
				for d in dik: for xx in range(-1, 2): v.append({"x": M.HOEK.x + xx + (1 if los else 0), "y": hoog + d, "z": z + b, "k": SN[0 if d == dik - 1 else 1]})
		z += 6
		i += 1
	for zz in [20, 44, 92]:                                      # dikke palen ertussen
		Vorm.bx(v, M.HOEK.x + 1, 0, zz, 2, M.SCHUT + 3, 3, g[3])
		Vorm.bx(v, M.HOEK.x, M.SCHUT + 3, zz - 1, 4, 2, 5, SN[1])
		Vorm.bx(v, M.HOEK.x + 1, M.SCHUT + 5, zz, 2, 1, 3, SN[0])
	return v

# ------------------------------------------------------------------ de paal en de lijn

static func paal_(_p := {}) -> Array:
	var v: Array = []
	var h: Array = Palet.HOUT
	Vorm.bx(v, -1, 0, -1, 3, 62, 3, h[3])
	for q in v: if Ruis.punt(int(q["x"]) * 3 + int(q["z"]), int(q["y"]) / 6, 4) < 0.24: q["k"] = h[4]
	for i in range(-6, 7): Vorm.bx(v, i, 54, -i - 1, 1, 3, 3, h[3 if i % 4 else 4])                 # een dwarslat, recht van opzij
	Vorm.bx(v, -2, 62, -2, 5, 1, 5, SN[1])
	Vorm.bx(v, -1, 63, -1, 3, 1, 3, SN[0])
	Vorm.ell(v, 0, 0, 0, 7.0, 2.6, 7.0, SN[0], {"ymin": 0})
	return v

## De lijn, met een knoop aan de paal en een eindje dat hangt.
static func lijn(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(270, 200, false, Image.FORMAT_RGBA8)
	for x in range(int(M.LINKS.x), int(M.RECHTS.x) + 1):
		var y := roundi(M.lijn_y(x + 0.5))
		img.set_pixel(x, y, Color("#F3E7CF"))
		img.set_pixel(x, y + 1, Color("#A98E77"))
	for x in range(0, int(M.LINKS.x)):                                    # links loopt hij door naar de buren
		var y := roundi(M.lijn_l(x + 0.5))
		img.set_pixel(x, y, Color("#F3E7CF"))
		img.set_pixel(x, y + 1, Color("#A98E77"))
	for j in 15: img.set_pixel(int(M.LINKS.x) - 3 + int(j % 6 > 3), int(M.LINKS.y) + 2 + j, Color("#C4A98C") if j % 3 else Color("#A98E77"))
	for j in 4: for i in 7: if (i + j) % 3: img.set_pixel(int(M.LINKS.x) - 3 + i, int(M.LINKS.y) - 1 + j, Color("#E2D0B2") if (i + j) % 3 == 1 else Color("#A98E77"))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - M.O.x, r.position.y - M.O.y)

# ------------------------------------------------------------------ op de grond

## Een grote rieten mand met de rest van de was: die is ook bevroren, en er ligt sneeuw op.
static func mand_(_p := {}) -> Array:
	var v: Array = []
	var r := [Palet.HOUT[1], Palet.HOUT[2], Palet.HOUT[3], Palet.HOUT[4]]
	for y in 10:
		var rx := 9.6 + y * 0.24
		var rz := 7.4 + y * 0.24
		for x in range(-16, 17):
			for z in range(-13, 14):
				var d := Vector2(x / rx, z / rz).length()
				if d > 1.0 or (d < 0.80 and y > 0): continue
				var a := floori(atan2(z / rz, x / rx) / TAU * 40.0 + 100.0)
				v.append({"x": x, "y": y, "z": z, "k": r[0] if y == 9 else (r[3] if (a + (y / 2) * 2) % 4 == 0 else (r[1] if (y / 2 + a / 2) % 2 else r[2]))})
	for x in range(-11, 12):
		for z in range(-9, 10):
			if Vector2(x / 9.9, z / 7.7).length() > 1.0: continue
			var h := 7 + roundi(5.0 * (1.0 - Vector2(x / 11.0, z / 8.6).length()) + 2.0 * Ruis.vlek(x, z, 5.0, 3))
			var wie := Ruis.vlek(x + 3.0, z, 10.0, 11)
			var c: Color = WIT[0]
			if wie > 0.56: c = Palet.BLAUW[3 if posmod(x - z, 6) < 2 else 1]
			elif wie < 0.34: c = Palet.GEEL[2 if posmod(x, 4) < 2 else 1]
			for y in range(6, h): v.append({"x": x, "y": y, "z": z, "k": c})
			if Vector2(x + 2.0, z + 1.0).length() < 5.4 + 2.0 * Ruis.vlek(x, z, 3.0, 9): Vorm.bx(v, x, h, z, 1, 2, 1, SN[0])
	for z in range(0, 6): for j in range(0, 7): v.append({"x": 12 if j > 1 else 11, "y": 9 - j, "z": z - 2, "k": Palet.BLAUW[3 if (9 - j) % 4 < 2 else 1]})      # een handdoek over de rand
	for s: int in [-1, 1]:
		for q: Array in [[12, 8], [13, 9], [13, 10], [12, 11]]: Vorm.bx(v, s * int(q[0]), q[1], -6 if s > 0 else -3, 1, 1, 6, r[2])
	return v

# ------------------------------------------------------------------ de sneeuwpop

const KOOL: Array = [Color("#7B6F86"), Color("#5B5068"), Color("#463D54"), Color("#352E43")]
const WORTEL: Array = [Color("#FFC27A"), Color("#F8A558"), Color("#EC8B45"), Color("#CF6F3D"), Color("#A95638")]

## Hij is bijna af. 0: nog zonder gezicht, de wortel en de kooltjes liggen naast hem; 1: met een gezicht.
static func sneeuwpop(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var d := Doek.new(120, 130)
	var c := Vector2(56, 112)
	d.ovaal(c.x - 6.0, c.y + 1.0, 27.0, 6.0, [Color("#C3CDE8")], 0.0, 0.0)                    # zijn schaduw
	var bol := func(x: float, y: float, rx: float, ry: float) -> void:
		var m := c + Vector2(x, y)
		d.ovaal(m.x, m.y, rx, ry, R.SNEEUW, func(px: int, py: int) -> float:
			var q := Vector2((px + 0.5 - m.x) / rx, (py + 0.5 - m.y) / ry)
			var l := q.dot(Vector2(-0.62, 0.66))
			return 0.2 + (0.0 if l < 0.10 else (1.0 if l < 0.50 else (2.0 if l < 0.78 else 3.0))) + (0.5 if Ruis.vlek(px, py, 6.0, 5) > 0.72 else 0.0), 1.3)
	for a: Array in [[[-13, -47], [-27, -58], [-33, -69]], [[-26, -57], [-35, -59]], [[-29, -62], [-27, -69]], [[16, -48], [30, -56], [37, -66]], [[29, -55], [39, -55]], [[32, -59], [31, -67]]]:
		for i in a.size() - 1: d.streep(c + Vector2(a[i][0], a[i][1]), c + Vector2(a[i + 1][0], a[i + 1][1]), 2.5 if a.size() > 2 else 1.8, R.HOUT, 4.0, 1.6)
	bol.call(0.0, -18.0, 25.0, 19.5)
	bol.call(1.0, -45.0, 17.5, 15.5)
	for y: float in [-50.0, -41.0, -28.0]: d.ovaal(c.x + 4.0 + (1.0 if y > -30.0 else 0.0), c.y + y, 2.3, 2.3, KOOL, 1.0, 1.4)
	bol.call(2.0, -70.0, 15.4, 14.6)
	# een das van wol
	var das := [Palet.LILA, Palet.GEEL]
	for i in 30:
		var t := i / 29.0
		var m := c + Vector2(lerpf(-12.0, 15.5, t), -57.5 + 3.6 * sin(PI * t))
		for h in 7: for b in 2: d.zet(int(m.x) + b, int(m.y) - 3 + h, das[(i / 5) % 2], 2.0 + (1.0 if h > 4 or i < 5 else 0.0) - (1.0 if h == 0 else 0.0))
	for j in 20:
		for b in 8: d.zet(int(c.x) + 8 + b + j / 7, int(c.y) - 55 + j, das[(j / 5 + 1) % 2], 2.0 + (1.0 if b < 2 else 0.0) - (1.0 if b == 7 else 0.0))
	for b in [0, 2, 4, 6]: for j in 3: d.zet(int(c.x) + 10 + b, int(c.y) - 35 + j, das[1], 2.0)
	# een emmer op zijn hoofd, een beetje scheef, met sneeuw erop
	var om := func(x: float, y: float) -> Vector2: return c + Vector2(2.5, -80) + Vector2(x, y).rotated(0.13)
	Spul._vlak(d, [om.call(-12.5, 0.0), om.call(12.5, 0.0), om.call(9.4, -17.0), om.call(-9.4, -17.0)], Palet.BLAUW, func(x: int, _y: int) -> float: return 2.6 - (x - c.x - 2.0) * 0.09, 1.6)
	d.streep(om.call(-12.5, -0.8), om.call(12.5, -0.8), 3.2, R.WIT, 1.0, 1.6)
	d.streep(om.call(-10.5, -12.0), om.call(10.5, -12.0), 1.4, R.WIT, 1.6, 0.0)
	var t0: Vector2 = om.call(0.0, -18.0)
	d.ovaal(t0.x, t0.y, 9.0, 3.4, R.SNEEUW, 0.2, 1.6)
	for i in 13:                                                # het hengsel is naar achteren gevallen
		var q: Vector2 = om.call(-12.0 - 6.5 * sin(PI * i / 12.0), -1.0 - i * 1.0)
		d.zet(roundi(q.x), roundi(q.y), R.IJZER, 2.0)
	if k == 1:
		for q: Array in [[-4.0, -72.0], [7.5, -71.0]]: d.ovaal(c.x + q[0], c.y + q[1], 1.9, 2.3, KOOL, 1.2, 0.8)
		Spul._vlak(d, [c + Vector2(1.0, -69.0), c + Vector2(2.5, -64.6), c + Vector2(17.0, -63.4)], WORTEL, 1.6, 1.6)
		for q: Array in [[-5, -63], [-2, -60.6], [2, -59.6], [6.5, -60.4]]: d.ovaal(c.x + q[0], c.y + q[1], 1.3, 1.3, KOOL, 1.4, 0.6)
	else:
		Spul._vlak(d, [c + Vector2(30.0, -3.0), c + Vector2(33.0, 1.6), c + Vector2(47.0, 4.0)], WORTEL, 1.6, 1.6)
		for q: Array in [[28, -4], [30, -6.5], [27, -7]]: d.streep(c + Vector2(30.5, -1.5), c + Vector2(q[0], q[1]), 1.2, Palet.GRAS, 4.0, 0.0)
		for q: Array in [[34, 8], [41, 10], [28, 9]]: d.ovaal(c.x + q[0], c.y + q[1], 2.1, 1.9, KOOL, 1.0, 1.2)
	var q_ := Spul.snij(Spul.rand(d.klaar(func(_x: int, _y: int) -> float: return 0.0), 0.62))
	return Art.Plaat.new(q_.img, q_.dx - int(c.x), q_.dy - int(c.y))

# ------------------------------------------------------------------ klein leven

const KAT := {"n": Color("#4F4858"), "g": Color("#8E889C"), "G": Color("#736C84"), "p": Color("#E9A9B4"), "w": Color("#FFF8EE"), "y": Color("#F3D26A"), "k": Color("#3A3244"), "s": Color("#FFFFFF")}

## De kat van de buren kijkt over de schutting. 0 niets, 1 oren, 2 ogen, 3 knippert, 4 kijkt opzij.
static func kat(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var kop := ["..n.........n..", ".ngn.......ngn.", ".ngpn.....npgn.", "ngppgnnnnngppgn", "nggGgGgGgGgGggn", "ngggggGgGgggggn", "nggyyggggyyggGn", "nggykggggykgggn", "nggggggpggggggn", ".nggwwwnwwwggn.", "nwwnggwwwggnwwn", "nwwwn.nnn.nwwwn", ".nnn.......nnn."]
	if k == 0: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	if k == 1: kop = kop.slice(0, 5)
	if k == 3:
		kop[6] = "nggggggggggggGn"
		kop[7] = "ngnnnggggnnnggn"
	if k == 4: kop[7] = "nggkyggggkygggn"
	return Teken.vel(kop, KAT)

## De zon op de sneeuw: hier en daar een glinstering, om de beurt. 4 beeldjes. Voetpunt: voxel nul.
static func schitter(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	for q: Array in [[118, 232, 0], [216, 272, 1], [104, 286, 2], [176, 302, 3], [232, 318, 0], [134, 344, 2], [88, 262, 3], [252, 250, 2], [22, 346, 1], [204, 214, 3], [246, 74, 1], [214, 46, 2], [188, 78, 0]]:
		var t := posmod(k - int(q[2]), 4)
		if t > 2: continue
		var kl := Color("#FFFFFF") if t != 2 else Color("#DCEBFB")
		img.set_pixel(q[0], q[1], kl)
		if t == 1: for a: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)]: img.set_pixel(q[0] + a.x, q[1] + a.y, Color("#FFFFFF") if absi(a.x + a.y) < 2 else Color("#FFF1C4"))
		elif t == 0: for a: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: img.set_pixel(q[0] + a.x, q[1] + a.y, Color("#FFF6DA"))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - M.O.x, r.position.y - M.O.y)

## Het vest van de lijn: opgevouwen, met de knoop bovenop, om mee te nemen naar het plein.
static func vestpak(_p := {}) -> Art.Plaat:
	var d := Doek.new(70, 50)
	for i in 3:
		var y := 40.0 - i * 9.0
		d.vorm(Rect2i(8 - i, int(y) - 11, 56, 13), Kleren.WOL, func(x: int, py: int) -> bool: return Vector2(maxf(0.0, absf(x + 0.5 - 35.0) - 21.0 + i * 1.5) / 5.0, (py + 0.5 - y + 4.5) / 5.6).length() <= 1.0, func(x: int, py: int) -> float: return 2.8 + (0.6 if posmod(x + py, 4) < 2 else 0.0) + (1.2 if py > y - 2 else 0.0) - (0.8 if x > 48 else 0.0), 1.8)
	d.blok(29, 11, 41, 20, Kleren.BOORD, func(x: int, _y: int) -> float: return 1.9 + (1.0 if x % 3 == 0 else 0.0))
	d.ovaal(35, 15.5, 5.0, 4.4, Kleren.STOF, 1.4, 2.2)
	for q: Vector2i in [Vector2i(33, 14), Vector2i(36, 14), Vector2i(33, 17), Vector2i(36, 17)]: d.zet(q.x, q.y, Kleren.STOF, 5.5)
	var q_ := Spul.snij(Spul.rand(d.klaar(func(_x: int, _y: int) -> float: return 0.0), 0.56))
	return Art.Plaat.new(q_.img, q_.dx - 35, q_.dy - 42)

## Rook uit de schoorsteen: wolkjes die groter en dunner worden en met de wind mee gaan. Hij gaat boven het beeld door. 4 beeldjes die in elkaar overlopen.
static func rook(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(90, 130, false, Image.FORMAT_RGBA8)
	var dicht := PackedFloat32Array()
	dicht.resize(90 * 130)
	var licht := PackedFloat32Array()
	licht.resize(90 * 130)
	for i in 7:
		var t := i + k / 4.0                                            # hoe ver dit wolkje al is
		var f := t / 7.0
		var m := Vector2(34.0 + 4.0 * sin(t * 1.1) + t * t * 0.35, 126.0 - t * 15.5)
		var s := 3.2 + t * 1.15
		for b in 4:                                                      # elk wolkje is vier bollen
			var c := m + Vector2(cos(b * 1.9 + i * 1.3) * s * 0.75, sin(b * 2.3 + i) * s * 0.42)
			var r := s * (0.95 - 0.12 * b)
			for y in range(maxi(0, floori(c.y - r)), mini(130, ceili(c.y + r) + 1)):
				for x in range(maxi(0, floori(c.x - r)), mini(90, ceili(c.x + r) + 1)):
					var d := Vector2(x + 0.5 - c.x, y + 0.5 - c.y) / r
					if d.length() > 1.0: continue
					var a := (0.92 if d.length() < 0.82 or (x + y) % 2 == 0 else 0.0) * clampf(1.15 - f * 1.05, 0.0, 1.0)
					var j := y * 90 + x
					if a > dicht[j]: dicht[j] = a
					licht[j] = maxf(licht[j], d.x * 0.5 - d.y * 0.7)
	for j in dicht.size():
		if dicht[j] > 0.0: img.set_pixel(j % 90, j / 90, Color(Color("#FFFFFF") if licht[j] > -0.05 else Color("#E3E8F2"), snappedf(dicht[j], 0.08)))
	var q := img.get_used_rect()
	return Art.Plaat.new(img.get_region(q), q.position.x - 34, q.position.y - 128)
