# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De telefooncel van binnen: het kantoor van de speler, en veel groter dan hij er van buiten uitziet. Links een groot leeg prikbord en een opklapbed,
## rechts de telefoon, een raampje op het plein en het deurtje van de cel. De laatjes gaan door tot in het donker. Het kleed is een draaischijf.
const Mo := preload("res://plekken/telefooncel/modellen.gd")
const Hulp := preload("res://plekken/telefooncel/hulp.gd")
const Penseel := preload("res://tas/penseel.gd")
const O := Vector2i(130, 126)
const RAAM := [32.0, 25.0, 11.0, 14.0]       ## x, y, breed, hoog
const DEUR := [49.0, 9.0, 15.0, 24.0]        ## het glas; eronder zit een paneel
const KLEED := Vector3(61, 65, 23)           ## het midden en de straal
const BUREAU := Vector2i(72, 25)

static func _v(px: float, py: float) -> Array:
	var s := py - O.y
	var q := (px - O.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

func gegevens() -> Dictionary:
	var staan := {}
	for q: Array in [["speler", 126, 298, 2], ["maatje", 74, 276, 0], ["gast", 204, 290, 3], ["telefoon", 172, 192, 1], ["bord", 106, 212, 2]]:
		staan[q[0]] = _v(q[1], q[2]) + [q[3]]
	return {
		"naam": "Het kantoor in de telefooncel", "gebied": "praatum", "binnen": true, "geluid": "binnen", "avond": true,
		"vloer": [[146, 160], [240, 192], [240, 206], [200, 228], [178, 246], [226, 274], [240, 286], [240, 320], [60, 320], [44, 268], [60, 232], [118, 200]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "eigen_zit": ["telefoon", "bord"],
		"uitgangen": [{"id": "deur", "naar": "praatplein", "vlak": [230, 114, 38, 76], "loop": _v(234, 198), "richting": "deur"}],
		"grapjes": [
			{"id": "telefoon", "ding": "telefoon", "vlak": [134, 40, 52, 76], "geluid": "bel", "doet": [{"beeld": "telefoon#1", "ms": 110}, {"beeld": "telefoon#0", "ms": 90}, {"beeld": "telefoon#1", "ms": 110}, {"beeld": "telefoon#0", "ms": 90}, {"beeld": "telefoon#1", "ms": 110}, {"beeld": "telefoon#0", "ms": 420}, {"geluid": "bel"}, {"beeld": "telefoon#1", "ms": 110}, {"beeld": "telefoon#0", "ms": 90}, {"beeld": "telefoon#1", "ms": 110}, {"beeld": "telefoon#0", "ms": 100}],
				"derde": [{"beeld": "telefoon#1", "ms": 900}, {"deeltjes": "noot"}, {"wacht": 300}, {"deeltjes": "noot"}, {"beeld": "telefoon#0", "ms": 100}]},
			{"id": "lamp", "ding": "lamp", "vlak": [186, 170, 40, 44], "geluid": "klik", "doet": [{"beeld": "lamp#1", "ms": 1700}, {"geluid": "klik"}, {"beeld": "lamp#0", "ms": 100}]},
			{"id": "bed", "ding": "bed", "vlak": [50, 116, 80, 72], "geluid": "ratel", "doet": [{"schud": 1}, {"beeld": "bed#1", "ms": 1300}, {"geluid": "bonk"}, {"beeld": "bed#0", "ms": 100}, {"schud": 2}, {"deeltjes": "stof"}]},
			{"id": "stapel", "ding": "stapel", "vlak": [0, 132, 44, 100], "geluid": "papier", "doet": [{"beeld": "stapel#1", "ms": 220}, {"beeld": "stapel#0", "ms": 90}, {"beeld": "stapel#2", "ms": 240}, {"beeld": "stapel#0", "ms": 90}, {"beeld": "stapel#1", "ms": 160}, {"beeld": "stapel#0", "ms": 100}]},
			{"id": "duif", "ding": "duif", "vlak": [190, 74, 36, 36], "geluid": "tik", "doet": [{"beeld": "duif#1", "ms": 500}, {"beeld": "duif#2", "ms": 900}, {"beeld": "duif#3", "ms": 700}, {"beeld": "duif#2", "ms": 400}, {"beeld": "duif#1", "ms": 250}, {"beeld": "duif#0", "ms": 100}]},
			{"id": "laatje", "ding": "laatje", "vlak": [216, 28, 42, 40], "geluid": "luikje_open", "doet": [{"beeld": "laatje#1", "ms": 500}, {"beeld": "laatje#2", "ms": 700}, {"beeld": "laatje#1", "ms": 400}, {"geluid": "luikje_dicht"}, {"beeld": "laatje#0", "ms": 100}]}],
		"verstop": [
			{"id": "onder_het_bed", "x": 20, "z": 38, "y": 0, "achter": ""},
			{"id": "op_het_kleed", "x": 61, "z": 65, "y": 0, "achter": ""},
			{"id": "bij_de_deur", "x": 44, "z": 8, "y": 0, "achter": ""},
			{"id": "achter_het_bureau", "x": 76, "z": 46, "y": 0, "achter": ""},
			{"id": "bij_de_stapel", "x": 26, "z": 66, "y": 0, "achter": ""}],
	}

func _huis() -> void:
	kamer("eigen/cel", "eigen/vloer", {"hoog": 400})

func bouw() -> void:
	maat(270, 360, O)
	_buiten()
	_huis()
	gat("z", RAAM[0], RAAM[1], RAAM[2], RAAM[3], {"ruit": [1, 1], "lijst": Hulp.PETROL[1]})
	gat("z", DEUR[0], DEUR[1], DEUR[2], DEUR[3], {"ruit": [2, 3], "lijst": Hulp.PETROL[1], "dik": 2.0})
	na_grond(_kleed)
	na_grond(_zonlicht)
	strooi(["prop", "snipper", "snipper"], vak(14, 40, 78, 92), 9, {"zaad": 4, "op": ["eigen"]})
	# --- links
	ding("bord1", "bord1", 0, 8, 1, {"y": 27, "ver": true})
	ding("bed", "bedplaat", 0, 11, 2, {"als": "bed", "lus": false})
	blok.append([0, 11, 18, 47])
	_ladder()
	ding("stapel", "stapel", 6, 68, 3, {"lus": false})
	_schaduw_en_blok("stapelvorm", 6, 68, {"schaduw": false}, {})
	# --- rechts
	ding("telefoon", "telefoon", 20, 0, 2, {"y": 22, "ver": true, "lus": false})
	zet("deurpaneel", DEUR[0], 0, {"y": 0, "ver": true})
	zet("lichtband", 45, 0, {"y": 37, "ver": true})
	zet("hoorn", 57, 0, {"y": 45, "ver": true})
	ding("duif", "duif", RAAM[0], 0, 4, {"y": RAAM[1], "ver": true, "lus": false})
	ding("laatje", "laatje", 47, 0, 3, {"y": 60, "ver": true, "lus": false})
	# --- het bureau
	zet("bureau", BUREAU.x, BUREAU.y)
	ding("lamp", "lamp", BUREAU.x + 4, BUREAU.y + 12, 2, {"y": 15, "d": 24, "lus": false, "schaduw": false, "blok": false})
	ding("taart", "taart", BUREAU.x + 15, BUREAU.y + 6, 3, {"y": 15, "d": 30, "lus": false, "schaduw": false, "blok": false})
	ding("dossier", "dossier", BUREAU.x + 10, BUREAU.y + 11, 3, {"y": 15, "d": 32, "lus": false, "schaduw": false, "blok": false})
	# --- lucht
	ding("stof", "stof", voxel(150, 250).x, voxel(150, 250).y, 4, {"ms": 420, "d": 60, "schaduw": false, "blok": false})
	vooraan("voorstapel", 8, 352)
	lichtje(BUREAU.x + 4, BUREAU.y + 11, 24, 120)
	lichtje(57, 0, 41, 56)
	if not avond:
		platen["lamp#1@avond"] = nachtplaat(platen["lamp#1"], pixel(BUREAU.x + 4, BUREAU.y + 12, 15))
		for d in dingen: if d.id == "lamp": d["avond"] = "lamp#1@avond"

func _ladder() -> void:
	zet("ladder", 0, 55, {"los": false, "blok": [0, 55, 14, 64], "schaduw": false})

func bouw_boven() -> void:
	maat(270, BOVEN, O + Vector2i(0, BOVEN))
	lucht("dag", BOVEN)
	_huis()
	_ladder()
	maak_af()

## Wat je door het raampje en de deur ziet: het plein van Praatum in het late licht. In het raampje de klokkentoren, in de deur het cafe van Geit.
func _buiten() -> void:
	lucht([Color("#B3C2E6"), Color("#CCCCE6"), Color("#E6D3DC"), Color("#F8DBCB"), Color("#FFE2B6")], 190, {"avond": "avond"})
	var t := Penseel.new(80, 100)                            # linksboven op pixel (190, 76)
	var S := [Color("#F0B58F"), Color("#E39F7B"), Color("#D28A6C"), Color("#BC7562")]
	t.bk(12, 22, 25, 60, S, {"toon": 1, "glad": true, "lijn": false})
	t.bk(11, 20, 26, 23, [Hulp.CREME[0]], {"toon": 0, "glad": true, "lijn": false})
	t.vh([[10, 20], [27, 20], [18.5, 7]], [Color("#8AA2B6"), Color("#6F879F")], {"toon": 1, "glad": true, "lijn": false})
	t.ov(18.5, 28.5, 4.6, 4.6, [Hulp.MESSING[2]], {"toon": 0, "glad": true, "lijn": false})
	t.ov(18.5, 28.5, 3.7, 3.7, [Color("#FFFDF6")], {"toon": 0, "glad": true, "lijn": false})
	t.st([[18.5, 25.6], [18.5, 28.5], [20.6, 29.6]], 1.0, [Hulp.OOG], {"toon": 0, "glad": true, "lijn": false})
	# het cafe: gevel, luifel, een stoel
	t.bk(34, 40, 80, 100, [Color("#F2CF8E")], {"toon": 0, "glad": true, "lijn": false})
	t.bk(34, 72, 80, 100, [Color("#F0D9B4")], {"toon": 0, "glad": true, "lijn": false})
	t.bk(50, 46, 58, 53, [Color("#FFF6DC")], {"toon": 0, "glad": true, "lijn": false})
	t.bk(34, 62, 80, 76, [Hulp.GROEN[3]], {"toon": 0, "glad": true, "lijn": false})
	for i in 8: t.vh([[34 + i * 6, 55], [37 + i * 6, 55], [36 + i * 6, 65], [33 + i * 6, 65]], [Hulp.GROEN[2]], {"toon": 0, "glad": true, "lijn": false})
	for i in 8: t.vh([[37 + i * 6, 55], [40 + i * 6, 55], [39 + i * 6, 65], [36 + i * 6, 65]], [Hulp.CREME[0]], {"toon": 0, "glad": true, "lijn": false})
	t.bk(57, 74, 64, 80, [Hulp.KORAAL[1]], {"toon": 0, "glad": true, "lijn": false})
	t.bk(57, 66, 58.4, 86, [Hulp.GROEN[2]], {"toon": 0, "glad": true, "lijn": false})
	t.bk(63, 79, 64.4, 87, [Hulp.GROEN[2]], {"toon": 0, "glad": true, "lijn": false})
	var img := t.klaar(false)
	for y in img.get_height():
		for x in img.get_width():
			var k := img.get_pixel(x, y)
			if k.a < 0.5: continue
			punt(190 + x, 76 + y, k.lerp(Color("#FFE2B6"), 0.22))
			_laag[(76 + y) * b + 190 + x] = VERTE

## Het kleed is een draaischijf: tien ronde vlakken om een koraalrood midden. Geen cijfers.
func _kleed() -> void:
	var Q: Array = Hulp.PRUIM
	for py in range(o.y, h):
		for px in b:
			var i := py * b + px
			if _laag[i] != GROND: continue
			var q := voxel(px + 0.5, py + 0.5) - Vector2(KLEED.x, KLEED.y)
			var d := q.length() / KLEED.z
			if d > 1.0: continue
			var k: Color = Q[1]
			if d > 0.93: k = Hulp.MESSING[2]
			elif d > 0.87: k = Q[2]
			elif d < 0.30: k = Hulp.KORAAL[1] if d < 0.22 else Hulp.MESSING[1]
			else:
				for g in 10:
					var a := deg_to_rad(18.0 + g * 30.5)
					var r := q.distance_to(Vector2(cos(a), sin(a)) * KLEED.z * 0.62)
					if r < 3.9: k = Hulp.CREME[1] if r < 3.2 else Q[2]
			if d > 0.5 and d < 0.9 and absf(wrapf(q.angle() - deg_to_rad(-25.0), -PI, PI)) < 0.055 / d: k = Hulp.MESSING[1]
			if (px + py * 2) % 4 == 0: k = k.darkened(0.05)
			_kl[i] = Art.rgb(k) if _sch[_cel[i]] == 0 else Art._donker(Art.rgb(k), SCHADUW)

## De zon valt door het deurtje en het raampje over de vloer.
func _zonlicht() -> void:
	if avond: return
	for py in range(o.y, h):
		for px in b:
			var i := py * b + px
			if _laag[i] != GROND or _sch[_cel[i]] == 1: continue
			var v := voxel(px, py)
			for w: Array in [DEUR, RAAM]:
				var q := Vector2(v.x + 0.10 * v.y, v.y / 1.45) - Vector2(w[0], w[1])
				if q.x < 0.0 or q.y < (9.0 if w == DEUR else 0.0) or q.x > w[2] or q.y > w[3]: continue
				var roede := fposmod(q.x, float(w[2]) / 2.0) < 0.9 or fposmod(q.y - 9.0, 8.0) < 0.9
				if not roede: punt(px, py, Color("#FFF3CF"), 0.58)
				elif (px + py) % 2: punt(px, py, Color("#FFF3CF"), 0.24)
