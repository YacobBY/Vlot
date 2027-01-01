# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De voordeur van Das (Hup, verhaal 1, hoofdstukje 5), bij nacht: een deur in een oude boom boven op de heuvel, met een bel waar ook een slak bij kan. Rechts kijk je het dal in, en daar zie je
## hoe ver Krul gekomen is: zijn zilveren spoor loopt van zijn rabarberblad, heel klein in de verte, over de beek en de heuvel tot aan de stoep.
## Dit is de nacht: zet `avond` aan (avond.png). Overdag bestaat hij ook.
## Voor het spel: `deur#1`, `lamp#1` en `bel#1` zijn open, aan en klingelt; zet er "lampje": 52 bij (in de gegevens van het ding, of in een stap), dan schijnt het ook op wie ervoor staat. `spoor#1` is aan (zo begint het), `spoor#0` uit, en zet_beeld("spoor", "spoor_glimt", true) laat het twinkelen.
## Op `bij_bel` komt Krul net met zijn kop bij de rode knoop van het touwtje. `ster` (een vallende ster) en `rookkrul` horen bij de grapjes.
const M := preload("res://plekken/dashal/maten.gd")
const Mijn := preload("res://plekken/dashal/modellen.gd")
const NACHT := Vector3(0.44, 0.51, 0.76)

static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	return {
		"naam": "De voordeur van Das", "gebied": "dorp", "geluid": "nacht", "avond": true,
		"vloer": M.vv([[8, 276], [52, 264], [86, 260], [130, 262], [196, 262], [222, 232], [252, 228], [262, 260], [262, 348], [8, 348]]),
		"staan": {"speler": M.v(112, 334) + [1], "maatje": M.v(166, 322) + [2], "das": M.v(M.DEUR.x, M.DEUR.y + 20) + [0], "krul": M.v(134, 284) + [2], "bij_bel": M.v(70, 270) + [2], "pad": M.v(220, 270) + [3], "links": M.v(44, 300) + [0], "rechts": M.v(226, 316) + [3]},
		"eigen_zit": ["krul", "pad", "das", "bij_bel"],
		"uitgangen": [{"id": "weg", "naar": "beekweg", "vlak": [206, 196, 58, 54], "loop": M.v(238, 244), "richting": "achter"}],
		"grapjes": [
			{"id": "bel", "ding": "bel", "vlak": [28, 176, 36, 56], "geluid": "belletje", "doet": b_("bel", [[1, 130], [0, 110], [1, 130], [0, 110], [1, 130], [0, 100]])},
			{"id": "lamp", "ding": "lamp", "vlak": [116, 182, 36, 42], "geluid": "klik", "doet": [{"beeld": "lamp#1", "ms": 1500, "lampje": 52}, {"beeld": "lamp#0", "ms": 140, "lampje": 0}, {"beeld": "lamp#1", "ms": 260, "lampje": 52}, {"beeld": "lamp#0", "ms": 100, "lampje": 0}]},
			{"id": "uil", "ding": "uil", "vlak": [150, 76, 36, 38], "geluid": "uil", "doet": b_("uil", [[1, 180], [0, 260], [2, 600], [3, 500], [0, 200], [3, 500], [1, 200], [0, 100]])},
			{"id": "laarzen", "ding": "laarzen", "vlak": [4, 238, 44, 36], "geluid": "piep", "doet": b_("laarzen", [[1, 300], [2, 1200], [1, 220], [0, 100]])},
			{"id": "rook", "ding": "damp", "vlak": [138, 10, 50, 60], "geluid": "poef", "doet": [{"schud": 1}, {"deeltjes": "stof"}, {"wacht": 300}, {"schud": 1}], "derde": b_("rookkrul", [[0, 1700], [1, 420]])},
			{"id": "maan", "ding": "ster", "vlak": [194, 20, 56, 52], "altijd": true, "geluid": "glinster", "doet": b_("ster", [[0, 90], [1, 90], [2, 110], [3, 130]]) + [{"beeld": "niets", "ms": 100}]},
			{"id": "plant", "ding": "plant", "vlak": [116, 228, 36, 36], "geluid": "blaadjes", "doet": [{"schud": 2}, {"deeltjes": "blad"}]}],
		"verstop": [
			_schuil("bij_de_laarzen", 40, 276), _schuil("bij_de_plant", 150, 268), _schuil("op_het_pad", 190, 288), _schuil("in_het_gras", 226, 330)],
	}

static func _schuil(id_: String, px: float, py: float, achter := "") -> Dictionary:
	var q := M.v(px, py)
	return {"id": id_, "x": q[0], "z": q[1], "y": 0, "achter": achter}

func los(ding_id: String, naam: String, q: Vector2, beeld := 1, op := {}) -> void:
	var w := M.v(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id, "y": 0, "blok": false, "schaduw": false, "spiegel": false}.merged(op, true))

## Iets plats op een vaste pixel: achter alles wat los is.
func plat(ding_id: String, naam: String, q: Vector2, beeld := 1, op := {}) -> void:
	# de voxel moet heel zijn: wat er aan pixels overblijft gaat in de plaat
	var w := M.v(q.x, q.y)
	los(ding_id, naam, q, beeld, {"ver": true}.merged(op, true))
	var over := Vector2i(roundi(q.x), roundi(q.y)) - pixel(w[0], w[1])
	if over == Vector2i.ZERO: return
	for k in maxi(1, beeld):
		var n := "%s#%d" % [ding_id, k]
		platen[n] = Art.Plaat.new(platen[n].img, platen[n].dx + over.x, platen[n].dy + over.y)

func vast(naam: String, q: Vector2, op := {}) -> void:
	var w := M.v(q.x, q.y)
	zet(naam, w[0], w[1], {"los": false, "blok": false, "spiegel": false, "y": 0}.merged(op, true))

func lint(l: Array) -> Gebied:
	var uit: Gebied = null
	for i in l.size() - 1:
		for k in 3:
			var a := Vector3(l[i][0], l[i][1], l[i][2]).lerp(Vector3(l[i + 1][0], l[i + 1][1], l[i + 1][2]), k / 3.0)
			var c := Vector3(l[i][0], l[i][1], l[i][2]).lerp(Vector3(l[i + 1][0], l[i + 1][1], l[i + 1][2]), (k + 1) / 3.0)
			var s := strook([M.v(a.x, a.y), M.v(c.x, c.y)], (a.z + c.z) / 2.0)
			uit = s if uit == null else samen(uit, s)
	return uit

func bouw_boven() -> void:
	maat(270, BOVEN)
	var rij: Array = [Color("#8CC6EE"), Color("#7FBDEA"), Color("#74B3E5"), Color("#6AA9DF")] if not avond else [Color("#232A58"), Color("#1F2650"), Color("#1B2148"), Color("#171C40")]
	for y in BOVEN: for x in b:
		var t := (BOVEN - 1 - y) / 38.0
		var i := int(t)
		var rest := t - i
		if (rest > 0.86 and (x + y) % 2 == 0) or (rest > 0.72 and y % 2 == 0 and x % 4 == (y / 2 % 2) * 2): i += 1
		punt(x, y, rij[mini(i, 3)])
	if avond:
		for i in 40:
			var q := Vector2i(Ruis.heel(i, 5, 7) % b, Ruis.heel(i, 6, 7) % BOVEN)
			punt(q.x, q.y, Color("#FFF6D8"), 0.9 if i % 3 == 0 else 0.45)
	else:
		wolk(214, BOVEN - 40, 44, 5)
	# de kruin gaat door: dezelfde boom, en daarboven nog een paar plukken
	for q in [[18, 30, 1], [62, 20, 2], [108, 40, 3], [-6, 56, 3], [40, 52, 1], [84, 62, 4], [128, 72, 2], [14, 84, 4], [58, 82, 2], [102, 92, 1], [146, 100, 3]]:
		var pl := _plaat("kroon", {"zaad": q[2]})
		_plak(pl.img, q[0] + pl.dx, q[1] + pl.dy, SPUL)
	var boom := _plaat("boom", {})
	var w := M.v(M.BOOM.x, M.BOOM.y)
	_plak(boom.img, M.O.x + (w[0] - w[1]) * 2 + boom.dx, M.O.y + w[0] + w[1] + BOVEN + boom.dy, SPUL)
	if avond:
		tint = NACHT
		for i in b * h: if _laag[i] == SPUL: _kl[i] = _avondkleur(_kl[i], i % b, i / b)

func bouw() -> void:
	tint = NACHT
	maat(270, 360, M.O)
	lucht("dag", 120, {"zon": Vector2i(M.MAAN), "avond": "nacht"})
	if avond: _maan()
	else:
		wolk(176, 88, 34, 3)
		wolk(252, 76, 26, 6)
	var waas := Color("#DDEBF2") if not avond else Color("#C6CFE0")
	verte("heuvels/ver", 116, 22, {"nevel": 0.42, "zaad": 14, "schuif": 60, "nevelkleur": waas})
	verte("heuvels/velden", 122, 16, {"zaad": 6, "nevel": 0.22, "schuif": 40, "nevelkleur": waas})
	# --- de grond
	grond("gras", 120, {"golf": 1.0})
	vlak(ovaal(M.v(70, 260)[0], M.v(70, 260)[1], 42, 42).ruw(5.0), "gras/bos", {"rafel": 0.8})
	vlak(lint(M.PAD).ruw(1.2), "aarde/pad", {"rafel": 0.3, "rand": "gras/wei", "randbreed": 1.0})
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 150, {"op": ["gras"]})
	strooi(["madelief", "madelief_klein"], overal(), 20, {"op": ["gras"], "groep": 4})
	strooi(["klokje"], overal(), 8, {"op": ["gras"], "groep": 3, "zaad": 6})
	strooi(["kiezel", "kiezels"], overal(), 12, {"op": ["aarde"]})
	na_grond(_dal)
	# --- de boom met zijn schoorsteen
	var w := voxel(M.PIJP.x, M.PIJP.y)
	zet("pijp", w.x, w.y, {"ver": true, "schaduw": false, "blok": false})
	vast("struik", Vector2(20, 214), {"p": {"zaad": 4, "maat": 1.1}})
	vast("struik", Vector2(146, 214), {"p": {"zaad": 9, "maat": 0.7}})
	vast("boom", M.BOOM)
	_aan_de_boom("raampje", Vector2(92, 140), {"r": 9.0})
	_aan_de_boom("raampje", Vector2(114, 160), {"r": 5.6})
	_aan_de_boom("afdak", Vector2(M.DEUR.x, 186))
	# --- wat verandert
	plat("spoor", "spoor_", Vector2(M.O), 5, {"lus": false})
	for k in 4:
		for bij in ["", "@avond"]: verschoven("spoor_glimt#%d%s" % [k, bij], "spoor#%d" % (k + 1), Vector2i.ZERO)
	for q in [["deur", "dicht", "open"], ["lamp", "uit", "aan"], ["spoor", "uit", "aan"]]:            # dezelfde platen op naam
		for k in 2: verschoven("%s#%s" % [q[0], q[1 + k]], "%s#%d" % [q[0], k], Vector2i.ZERO)
		verschoven("%s#%s@avond" % [q[0], q[2]], "%s#1%s" % [q[0], "" if q[0] == "spoor" else "@avond"], Vector2i.ZERO)
	verschoven("spoor#uit@avond", "spoor#0", Vector2i.ZERO)
	dingen[-1].merge({"plaat": "spoor#1", "beeld": ["spoor#1"], "avond": "spoor#1"}, true)
	plat("deur", "deur_", M.DEUR, 2, {"lus": false})
	plat("lamp", "lamp_", M.LAMP, 2, {"lus": false})
	plat("bel", "bel_", M.BEL, 2, {"lus": false})
	plat("damp", "damp", M.PIJP + Vector2(0, -3), 4, {"ms": 460})
	for k in 2: platen["rookkrul#%d" % k] = _plaat("rookkrul", {"beeld": k})
	beeldje("niets", "niets")
	plat("ster", "ster", Vector2(206, 34), 4, {"lus": false})
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)
	for k in 4: verschoven("ster#%d@avond" % k, "ster#%d" % k, Vector2i.ZERO)
	plat("uil", "uil", Vector2(168, 110), 4, {"lus": false})
	los("laarzen", "laarzen", Vector2(28, 262), 3, {"lus": false})
	los("plant", "potplant", Vector2(134, 256))
	for i in 3: los("vuurvlieg%d" % (i + 1), "vuurvlieg", [Vector2(186, 246), Vector2(24, 306), Vector2(252, 286)][i], 4, {"ms": 420 + i * 60, "p": {"fase": i}, "y": 8 + i * 3, "d": 30})
	# --- vooraan
	vooraan("pol", 250, 362, {"breed": 38, "hoog": 30, "zaad": 8, "bloem": Palet.LILA, "bloemen": 4})
	vooraan("varen_", 4, 364, {"zaad": 3, "maat": 1.05})
	# --- licht bij nacht: de raampjes
	lichtjes.append([Vector2i(92, 140), 30, Palet.LICHT_D])
	lichtjes.append([Vector2i(114, 160), 17, Palet.LICHT_D])
	if not avond: _nachtplaten()

## Plat tegen de boom, voor de stam langs.
func _aan_de_boom(naam: String, q: Vector2, p := {}) -> void:
	var w := voxel(q.x, q.y)
	zet(naam, w.x, w.y, {"schaduw": false, "blok": false, "spiegel": false, "los": false, "y": 0, "d": 200, "p": p})

## Hoe de deur en de lantaarn er in de nacht uitzien als ze open en aan zijn: dan valt er warm licht op zichzelf.
func _nachtplaten() -> void:
	var n = load(map + "/plek.gd").new()
	n.tint = tint
	for q in [["deur#1", M.DEUR, Vector2i(M.DEUR) + Vector2i(0, -28), 74], ["lamp#1", M.LAMP, Vector2i(M.LAMP) + Vector2i(12, 11), 54]]:
		n.lichtjes = lichtjes.duplicate()
		n.lichtjes.append([q[2], q[3], Palet.LICHT_D])
		platen[q[0] + "@avond"] = n.nachtplaat(platen[q[0]], Vector2i(roundi(q[1].x), roundi(q[1].y)))

# ------------------------------------------------------------------ met de hand in beeld

func _maan() -> void:
	var c := Vector2i(M.MAAN)
	var trap: Array = Palet.LUCHT["nacht"].map(func(k): return Art.rgb(k))
	for y in range(-44, 45):
		for x in range(-44, 45):
			var d := Vector2(x, y).length()
			if d < 16.0:
				var krater := Vector2(x + 5, y - 4).length() < 4.2 or Vector2(x - 5, y + 5).length() < 3.0 or Vector2(x - 3, y - 8).length() < 2.4
				punt(c.x + x, c.y + y, Color("#EFE0C4") if krater or (d > 14.2 and x < 4) else Color("#FFF3CF"))
			elif d < 43.0 and c.x + x >= 0 and c.x + x < b and c.y + y >= 0:
				var i := (c.y + y) * b + c.x + x
				var nr := trap.find(_kl[i])
				if nr >= 0: _kl[i] = trap[mini(nr + (2 if d < 27.0 else 1), trap.size() - 1)]

## Het dal achter de heuvel: kleiner, lichter en met een waas. De beek, een paar boompjes, de waslijn van Geit, en heel ver het rabarberblad van Krul.
func _dal() -> void:
	var waas := Color("#D9ECEA")
	for x in b:
		var kam := M.kam(x)
		for y in range(112, int(kam) + 1):
			var i := y * b + x
			if _laag[i] != GROND: continue
			var ver := clampf((kam - y) / 74.0, 0.0, 1.0)
			var g := Ruis.vlek(x * 0.7, y * 2.6, 17.0, 8)
			var k: Color = Palet.GRAS[2] if g > 0.60 else (Palet.GRAS[3] if g > 0.30 else Palet.WEI[2])
			if kam - y < 5.0: k = Palet.GRAS[5] if kam - y < 2.5 else Palet.GRAS[4]
			punt(x, y, k.lerp(waas, 0.16 + 0.34 * ver))
		# de rand van onze heuvel vangt het licht
		for d in 3: punt(x, int(kam) + 1 + d, Palet.GRAS[0] if d == 0 else Palet.GRAS[1], 0.85 - d * 0.25)
		if Ruis.punt(x, 1, 5) > 0.66: punt(x, int(kam), Palet.GRAS[1], 0.9)
	var verf := func(l: Array, dik0: float, dik1: float, k: Color, t := 1.0) -> void:
		var c := Mijn._lijn(l)
		var lang := c.get_baked_length()
		for j in int(lang * 2.0) + 1:
			var f := j / (lang * 2.0)
			var q := c.sample_baked(lang * f)
			var r := lerpf(dik0, dik1, f)
			for y in range(floori(q.y - r * 0.5), ceili(q.y + r * 0.5) + 1):
				for x in range(floori(q.x - r), ceili(q.x + r) + 1):
					if x >= 0 and x < b and y > 100 and y < M.kam(x) - 1.0 and Vector2((x + 0.5 - q.x) / r, (y + 0.5 - q.y) / (r * 0.5)).length() <= 1.0: punt(x, y, k, t)
	# de beek, met een lichte kant
	var beek := [[276, 150], [250, 153], [226, 153], [196, 156], [168, 164], [132, 168]]
	verf.call(beek.map(func(q): return [q[0], q[1] + 1]), 6.0, 9.0, Palet.ZAND[2].lerp(waas, 0.2))
	verf.call(beek, 5.0, 8.0, Palet.WATER[2])
	for j in 26:
		var x := 134 + Ruis.heel(j, 1, 4) % 134
		var y := int(lerpf(167, 151, clampf((x - 134) / 110.0, 0.0, 1.0))) + Ruis.heel(j, 2, 4) % 4 - 1
		for z in 2 + j % 3: punt(x + z, y, Palet.LICHT if avond else Palet.WATER[0])
	# het pad
	verf.call(M.PAD_VER, 3.6, 1.6, Palet.ZAND[2].lerp(waas, 0.1))
	for j in 4: punt(221 + j * 2 - 3, 154 - j, Palet.STEEN[1])
	# boompjes, van ver naar dichtbij: een rond kruintje op een stammetje, met een schaduw naar links
	for q in [[190, 133, 3.0], [241, 137, 3.4], [180, 145, 4.0], [259, 142, 4.4], [150, 146, 4.2], [248, 166, 5.6], [170, 181, 6.4], [263, 181, 7.4], [22, 150, 4.4], [8, 168, 6.0]]:
		var r: float = q[2]
		for x in range(-int(r * 1.5) - 1, int(r) + 1):
			for y in range(-int(r * 0.4) - 1, int(r * 0.4) + 2):
				if Vector2((x + r * 0.5) / (r * 1.1), y / (r * 0.42)).length() < 1.0: punt(q[0] + x, q[1] + y, Palet.GRAS[5], 0.55)
		for y in range(-int(r), 1): for x in range(0, 1 + int(r > 4.0)): punt(q[0] + x, q[1] + y, Palet.HOUT[5])
		var m := Vector2(q[0] + 0.5, q[1] - r * 1.55)
		for y in range(floori(m.y - r), ceili(m.y + r) + 1):
			for x in range(floori(m.x - r), ceili(m.x + r) + 1):
				var n := (Vector2(x + 0.5, y + 0.5) - m) / r
				var rr := 1.0 + 0.10 * sin(n.angle() * 5.0 + q[0])
				if n.length() > rr: continue
				var l := n.x * 0.6 - n.y * 0.8
				punt(x, y, (Palet.LOOF[5] if n.length() > rr - 1.1 / r and l < 0.1 else (Palet.LOOF[1] if l > 0.42 else (Palet.LOOF[2] if l > -0.1 else Palet.LOOF[3]))).lerp(waas, 0.10))
	# de waslijn van Geit
	for x in [176, 194]: for y in 7: punt(x, 164 + y, Palet.HOUT[4])
	for x in range(176, 195): punt(x, 165 + int(1.6 * sin((x - 176) / 18.0 * PI)), Palet.WITHOUT[0])
	for j in 4:
		var k: Color = [Palet.ROOD[2], Palet.WITHOUT[0], Palet.GEEL[2], Palet.BLAUW[2]][j]
		for y in 3: for x in 2: punt(179 + j * 4 + x, 167 + y, k)
	# het rabarberblad waar Krul woont
	var t := Vector2i(M.KRUL_THUIS)
	for y in 5: for x in 2: punt(t.x + x, t.y - y, Palet.ROZE[3 if x == 0 else 2])
	for y in range(-6, 1):
		for x in range(-9, 10):
			var n := Vector2(x / 8.6, (y + 1) / 4.6)
			if n.length() > 1.0 or (y > -1 and absi(x) < 5): continue
			punt(t.x + x, t.y - 4 + y, Palet.ROZE[1] if absi(x) < 1 else (Palet.LOOF[0] if y < -4 else (Palet.LOOF[1] if y < -2 else Palet.LOOF[3])))
