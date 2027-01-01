# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het erf (Hup, verhaal 3: Lekukeku). Twee standen van licht, en het verhaal gaat van de ene naar de andere:
##   avond.png   net voor de zon opkomt: blauw en roze, nevel over de wei, een lantaarn aan, en nergens een schaduw. Hier begint het.
##   achter.png  de zon is op: warm licht, en iedereen heeft weer een schaduw.
## De einder rechts is leeg, want daar rolt de zon heen en weer. `einder` is de rand van de wei als los vel: wat `zon` lager staat verdwijnt erachter.
const M := preload("res://plekken/erf/maten.gd")

const VROEG := [Color("#46568F"), Color("#5665A0"), Color("#6E78B2"), Color("#8D8BC0"), Color("#AE9DC9"), Color("#D0AFCB"), Color("#EDC0C5"), Color("#FBCDBB"), Color("#FFDCB4")]
const OP := [Color("#8EC4EE"), Color("#A3CEF0"), Color("#BBDAF1"), Color("#D3E3EE"), Color("#E9E6E4"), Color("#F8E4D2"), Color("#FFE4C0"), Color("#FFEBC2")]

static func vv(l: Array) -> Array: return l.map(func(q): return M.v(q[0], q[1]))
static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	return {
		"naam": "Het erf", "gebied": "dorp", "geluid": "ochtend", "avond": true,
		"vloer": vv([[94, 286], [112, 268], [184, 268], [196, 292], [256, 300], [262, 346], [124, 346], [118, 332], [96, 326]]),
		"staan": {"speler": M.v(152, 330) + [1], "maatje": M.v(112, 304) + [0], "koe": M.v(214, 308) + [3],
			"haan": M.v(M.PAAL.x, M.PAAL.y - M.PAALHOOG * 2 + 2) + [0], "haan_erf": M.v(150, 286) + [0], "bij_stal": M.v(116, 282) + [2]},
		"eigen_zit": ["haan", "haan_erf", "bij_stal"],
		"uitgangen": [{"id": "weggetje", "naar": "beekweg", "vlak": [232, 308, 38, 44], "loop": M.v(250, 330), "richting": "rechts"}],
		"grapjes": [
			{"id": "staldeur", "ding": "staldeur", "geluid": "deur", "doet": b_("staldeur", [[1, 1600], [0, 100]])},
			{"id": "luik", "ding": "luik", "vlak": [48, 162, 38, 36], "geluid": "blaadjes", "doet": b_("luik", [[1, 700], [0, 300], [1, 300], [2, 1400], [1, 200], [0, 100]])},
			{"id": "drinkbak", "ding": "drinkbak", "geluid": "plons", "doet": [{"schud": 2}, {"deeltjes": "druppel"}]},
			{"id": "emmer", "ding": "emmer", "vlak": [88, 318, 36, 36], "geluid": "plof", "doet": [{"hop": 10}, {"hop": 5}]},
			{"id": "mest", "ding": "mest", "geluid": "poef", "doet": [{"schud": 2}, {"deeltjes": "stof"}]}],
		"verstop": [
			{"id": "achter_bak", "x": M.v(84, 320)[0], "z": M.v(84, 320)[1], "y": 0, "achter": "drinkbak"},
			{"id": "achter_paal", "x": M.v(150, 246)[0], "z": M.v(150, 246)[1], "y": 0, "achter": "paal"},
			{"id": "bij_mest", "x": M.v(190, 276)[0], "z": M.v(190, 276)[1], "y": 0, "achter": "mest"},
			{"id": "op_het_erf", "x": M.v(178, 336)[0], "z": M.v(178, 336)[1], "y": 0, "achter": ""}],
	}

func los(ding_id: String, naam: String, q: Vector2, beeld := 1, op := {}) -> void:
	var w := M.v(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id}.merged(op, true))

func vast(naam: String, q: Vector2, op := {}) -> void:
	var w := M.v(q.x, q.y)
	zet(naam, w[0], w[1], op)

func bouw_boven() -> void:
	maat(270, BOVEN)
	var rij: Array = [OP[0], Color("#80BAEA"), Color("#73B0E6"), Color("#67A7E1")] if not avond else [VROEG[0], Color("#3C4B82"), Color("#334174"), Color("#2B3767")]
	for y in BOVEN: for x in b:
		var t := (BOVEN - 1 - y) / 38.0
		var i := int(t)
		var rest := t - i
		if (rest > 0.86 and (x + y) % 2 == 0) or (rest > 0.72 and y % 2 == 0 and x % 4 == (y / 2 % 2) * 2): i += 1
		punt(x, y, rij[mini(i, 3)])
	if avond:
		for i in 30:
			var q := Vector2i(Ruis.heel(i, 5, 7) % b, Ruis.heel(i, 6, 7) % BOVEN)
			punt(q.x, q.y, Color("#FFF6D8"), 0.9 if i % 3 == 0 else 0.45)
	else: wolk(80, BOVEN - 40, 44, 5)

func bouw() -> void:
	tint = Vector3(0.68, 0.67, 0.90)
	maat(270, 360, M.O)
	# --- de lucht is groot: daar speelt de zon
	lucht(OP, M.EINDER + 2, {"avond": VROEG})
	wolk(150, 30, 46, 4)
	wolk(236, 52, 30, 9)
	wolk(116, 74, 26, 2)
	var waas := Color("#F4DFE0") if not avond else Color("#FFE0DA")
	verte("heuvels/ver", M.EINDER - 2, 17, {"nevel": 0.74 if avond else 0.45, "zaad": 11, "schuif": 90, "nevelkleur": waas})
	verte("heuvels/velden", M.EINDER + 4, 13, {"nevel": 0.45 if avond else 0.22, "zaad": 7, "schuif": 30, "nevelkleur": waas})
	# --- de wei en het erf
	grond("gras", M.EINDER, {"golf": 2.0, "zij": "gras"})
	vlak(ovaal(M.v(210, 186)[0], M.v(210, 186)[1], 34, 20).ruw(6.0), "gras/wei", {"rafel": 0.9})
	vlak(ovaal(M.v(146, 304)[0], M.v(146, 304)[1], 42, 34).ruw(7.0, 16.0), "aarde/pad", {"rafel": 0.5, "rand": "gras/wei", "randbreed": 1.6})
	pad([M.v(206, 312), M.v(240, 326), M.v(300, 340)], 15, "aarde/pad", {"rafel": 0.5, "rand": "gras/wei", "randbreed": 1.4})
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 190, {"op": ["gras"]})
	strooi(["madelief_klein", "klaver"], overal(), 14, {"op": ["gras"], "groep": 3})
	strooi(["kiezel", "kiezels", "stro"], overal(), 26, {"op": ["aarde"]})
	strooi(["hooi_l", "hooi_r", "hooi_d"], ovaal(M.v(112, 284)[0], M.v(112, 284)[1], 12, 9), 16, {})
	na_grond(_nevel)
	# --- de zon, en de rand van de wei die ervoor ligt
	los("zon", "zon_", M.ZON, 4, {"lus": false, "ver": true, "blok": false, "schaduw": false, "y": 0})
	dingen[-1]["avond"] = "zon#0"                     # hij geeft zelf licht
	na_grond(_einder)
	# --- achter op de wei
	vast("hek", Vector2(196, 192), {"p": {"lang": 37}, "los": true, "blok": false})
	vast("struik", Vector2(262, 196), {"p": {"zaad": 5, "maat": 0.6}, "los": true, "blok": false})
	# --- de stal
	vast("stal", M.STAL, {"los": true})                       # los, zodat de zon er ook achterlangs kan
	los("staldeur", "staldeur_", M.STAL, 2, {"d": 1, "blok": false, "schaduw": false, "lus": false})
	los("luik", "luik_", M.STAL, 3, {"d": 1, "blok": false, "schaduw": false, "lus": false})
	for q in [["staldeur#dicht", "staldeur#0"], ["staldeur#open", "staldeur#1"]]: verschoven(q[0], q[1], Vector2i.ZERO)
	vast("lantaarntje", Vector2(M.STAL.x + 14, M.STAL.y + 35), {"d": 30, "schaduw": false, "blok": false, "los": true})
	# --- op het erf
	los("strooi", "strooi_", Vector2(150, 302), 1, {"ver": true, "blok": false, "schaduw": false})
	los("paal", "paal_", M.PAAL, 1, {"d": -70})
	los("mest", "mest_", M.MEST, 4, {"ms": 200})
	los("nest", "nest_", M.MEST, 1, {})
	los("drinkbak", "drinkbak_", M.BAK, 1, {})
	los("emmer", "emmer", Vector2(106, 342), 1, {})
	var w := M.v(M.MEST.x, M.MEST.y)
	blok.append([w[0] - 12, w[1] - 10, w[0] + 12, w[1] + 10])
	for i in 5: los("dauw%d" % i, "dauw", [Vector2(176, 214), Vector2(252, 234), Vector2(24, 348), Vector2(246, 346), Vector2(128, 222)][i], 4, {"als": "dauw", "ver": true, "blok": false, "schaduw": false, "ms": [320, 380, 430, 350, 410][i]})
	vooraan("pol", 8, 362, {"breed": 30, "hoog": 24, "zaad": 5, "bloem": Palet.ROZE})
	vooraan("pol", 258, 364, {"breed": 32, "hoog": 28, "zaad": 9, "bloem": Palet.BLAUW})
	# --- voor zonsopkomst: nog geen schaduwen, een lantaarn bij de deur, en roze licht aan de einder
	if avond: _sch.fill(0)
	lichtjes.append([Vector2i(int(M.STAL.x) + 22, int(M.STAL.y) + 8), 50, Palet.LICHT_D])

## Nevel over de wei, met slierten erin; als de zon op is, is er bijna niets meer van over.
func _nevel() -> void:
	for y in range(M.EINDER - 4, 216):
		for x in b:
			if _laag[y * b + x] != GROND: continue
			var n := Ruis.wolk(x * 0.42, y * 3.4, 22.0, 9)
			var s := (1.0 - smoothstep(M.EINDER + 4.0, 214.0, y)) * (0.45 + 0.75 * smoothstep(0.38, 0.62, n))
			var k := floorf(minf(1.0, s) * 5.0 + 0.45 * float((x + y) % 2)) / 5.0
			if k > 0.0: punt(x, y, Color("#FFE4E4") if avond else Color("#FFF3DC"), k * (0.66 if avond else 0.30))

## Het stuk wei onder de lucht als los vel: wat ervoor in de lucht hangt kan erachter zakken. In allebei de standen van het licht.
func _rand_vel(bron) -> Art.Plaat:
	var img := Image.create_empty(b, 62, false, Image.FORMAT_RGBA8)
	for y in 62:
		for x in b:
			var i: int = (y + 128) * b + x
			if bron._laag[i] != LUCHT: img.set_pixel(x, y, Color.hex((bron._kl[i] << 8) | 255))
	_minder_kleuren(img, 44)
	return Art.Plaat.new(img, -o.x, 128 - o.y)

## Alle losse platen delen 256 kleuren: dit vel houdt alleen zijn `n` meest gebruikte, en de rest gaat op in de dichtstbijzijnde.
func _minder_kleuren(img: Image, n: int) -> void:
	var tel := {}
	for y in img.get_height(): for x in img.get_width():
		var c := img.get_pixel(x, y)
		if c.a > 0.0: tel[c] = tel.get(c, 0) + 1
	var rij: Array = tel.keys()
	rij.sort_custom(func(a, c): return tel[a] > tel[c] if tel[a] != tel[c] else a.to_rgba32() < c.to_rgba32())
	var houd := rij.slice(0, n)
	var naar := {}
	for c: Color in rij:
		var beste := 1e9
		for k: Color in houd:
			var d := pow(c.r - k.r, 2.0) * 2.0 + pow(c.g - k.g, 2.0) * 3.0 + pow(c.b - k.b, 2.0)
			if d < beste:
				beste = d
				naar[c] = k
	for y in img.get_height(): for x in img.get_width():
		var c := img.get_pixel(x, y)
		if c.a > 0.0: img.set_pixel(x, y, naar[c])

func _einder() -> void:
	if avond: return
	platen["einder"] = _rand_vel(self)
	var nacht = load(map + "/plek.gd").new()
	nacht.id = id
	nacht.map = map
	nacht.avond = true
	nacht.bouw()
	nacht.maak_af()
	platen["einder@avond"] = _rand_vel(nacht)
	for i in dingen.size():
		if dingen[i].id != "zon": continue
		dingen.insert(i + 1, {"id": "einder", "plaat": "einder", "x": 0, "z": 0, "y": 0, "d": 0, "ver": true, "beeld": ["einder"], "ms": 0, "lus": false, "avond": "einder@avond"})
		break
