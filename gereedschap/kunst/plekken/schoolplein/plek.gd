# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het schoolplein (voor later, voor alle spellen), voor het klaslokaal. Links de school met een bel in haar gevel, rechts de klimboom, achterin een wit hek met een poortje.
## Iemand heeft met krijt een hinkelbaan getekend, en die houdt niet op: hij gaat onder het poortje door, de heuvel over, en heel in de verte zie je hem nog.
## In de goot liggen alle ballen die nooit zijn teruggekomen, en in de boom woont iemand.
const O := Vector2i(104, 130)
const BOOM := Vector2(252, 268)
const POORT := 33                                ## hier begint het poortje, langs het hek
const KRIJT := [Color("#FFFDF6"), Color("#FFD3DC"), Color("#FFF0B0"), Color("#CFE6FA")]

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]

static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})
static func plekje(naam: String, px: float, py: float, achter := "") -> Dictionary: return {"id": naam, "x": v(px, py)[0], "z": v(px, py)[1], "y": 0, "achter": achter}

func gegevens() -> Dictionary:
	return {
		"naam": "Het schoolplein", "gebied": "school", "geluid": "wind",
		"vloer": [v(120, 168), v(160, 180), v(212, 206), v(226, 232), v(214, 288), v(262, 312), v(262, 346), v(10, 346), v(10, 212), v(76, 182)],
		"staan": {"speler": v(146, 318) + [1], "maatje": v(92, 332) + [0], "poort": v(176, 202) + [3], "deur": v(84, 200) + [0], "boom": v(222, 318) + [3]},
		"eigen_zit": [],
		"uitgangen": [
			{"id": "lokaal", "naar": "klaslokaal", "vlak": [52, 104, 38, 58], "loop": v(86, 192), "richting": "deur"},
			{"id": "weg", "naar": "", "vlak": [166, 86, 44, 44], "loop": v(178, 192), "richting": "achter"}],
		"grapjes": [
			{"id": "bel", "ding": "bel", "vlak": [56, 52, 42, 44], "geluid": "bel", "doet": b_("bel", [[1, 220], [0, 90], [2, 220], [0, 90], [1, 220], [0, 90], [2, 220]]) + [{"deeltjes": "noot", "aantal": 3}] + b_("bel", [[0, 100]])},
			{"id": "touw", "ding": "touw", "vlak": [166, 206, 36, 64], "geluid": "zwiep", "doet": b_("touw", [[1, 320], [0, 150], [2, 320], [0, 150], [1, 300], [0, 150], [2, 260], [0, 100]])},
			{"id": "bal", "ding": "bal", "vlak": [178, 306, 38, 38], "geluid": "boing", "doet": [{"hop": 16}, {"geluid": "boing"}, {"hop": 9}, {"hop": 4}]},
			{"id": "hol", "ding": "hol", "vlak": [234, 212, 36, 40], "geluid": "uil", "doet": b_("hol", [[1, 700], [2, 160], [1, 500], [0, 100]]), "derde": b_("hol", [[1, 400], [3, 1500], [1, 260], [0, 100]])},
			{"id": "fiets", "ding": "fiets", "vlak": [94, 110, 66, 56], "geluid": "belletje", "doet": [{"schud": 1}, {"deeltjes": "noot", "aantal": 1}, {"schud": 1}]},
			{"id": "dakbal", "ding": "dakbal", "vlak": [4, 96, 44, 36], "geluid": "boing", "doet": b_("dakbal", [[1, 200], [0, 220], [1, 160], [0, 100]])},
			{"id": "hek", "ding": "hek", "vlak": [166, 134, 44, 46], "geluid": "knars", "doet": b_("hek", [[1, 220], [2, 1300], [1, 220], [0, 100]])},
			{"id": "vlieger", "ding": "vlieger", "vlak": [214, 132, 38, 48], "geluid": "blaadjes", "doet": [{"schud": 2}, {"deeltjes": "blad", "aantal": 3}]},
			{"id": "springtouw", "ding": "springtouw", "geluid": "zwiep", "doet": [{"hop": 7}, {"wacht": 120}, {"hop": 7}, {"wacht": 120}, {"hop": 4}]}],
		"verstop": [plekje("bij_de_fiets", 120, 190, "fiets"), plekje("bij_de_boom", 214, 282), plekje("bij_de_poort", 200, 214), plekje("vooraan", 176, 338), plekje("links", 26, 300)],
	}

func los(ding_id: String, naam: String, q: Vector2, beeld := 1, op := {}) -> void:
	var w := v(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id}.merged(op, true))

func bouw() -> void:
	maat(270, 360, O)
	# --- ver weg
	lucht("dag", 120, {"zon": Vector2i(150, 28)})
	wolk(214, 34, 48, 3)
	wolk(122, 62, 30, 6)
	wolk(262, 70, 30, 9)
	verte("bergen", 104, 26, {"nevel": 0.55, "zaad": 9, "schuif": 60})
	verte("heuvels/ver", 108, 30, {"nevel": 0.24, "zaad": 14, "schuif": 90})
	_verre_heuvel()
	verte("heuvels/velden", 118, 22, {"zaad": 8, "nevel": 0.06, "schuif": 30})
	# --- de grond
	grond("gras", 112, {"golf": 2.0})
	verhoog(ovaal(34, -44, 66, 40), 20, 30)
	vlak(vak(0, 0, 220, 220), "steen/tegel", {"kleur": Color("#CDB9B0"), "zaad": 3})
	pad([[40, 1], [40, -4], [37, -9], [31, -14], [25, -19], [21, -25], [18, -31], [14, -37]], 12, "aarde/pad", {"rafel": 0.5})
	var boom := v(BOOM.x, BOOM.y)
	vlak(ovaal(boom[0], boom[1], 15, 15).ruw(2.0), "gras/bos", {"rafel": 0.5})
	vlak(vak(0, 0, 220, 2), "gras", {"rafel": 0.8})
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 80, {"op": ["gras"]})
	strooi(["madelief", "boterbloem", "klaproos", "madelief_klein"], overal(), 26, {"op": ["gras"], "groep": 3})
	strooi(["blad_goud", "blad_geel", "blad_oranje"], ovaal(boom[0], boom[1], 34, 34), 26, {"zaad": 5})
	strooi(["blad_goud", "blad_geel"], overal(), 12, {"op": ["steen"], "zaad": 9})
	strooi(["spriet", "klaver", "pol", "madelief_klein"], vak(5, 4, 11, 70), 16, {"zaad": 12})
	strooi(["spriet", "klaver", "boterbloem"], vak(2, 2, 90, 6), 14, {"zaad": 14})
	na_grond(_krijt)
	# --- de school
	zet("school", 0, 4, {"los": false, "schaduw": true, "blok": [-26, 0, 8, 70]})
	ding("bel", "bel", 0, 4, 3, {"lus": false, "d": 2, "blok": false, "schaduw": false})
	ding("dakbal", "dakbal", 0, 4, 2, {"lus": false, "d": 3, "blok": false, "schaduw": false})
	# --- het hek
	zet("hekje", 1, 0, {"p": {"lang": POORT - 2}, "los": false, "blok": [0, -2, POORT - 2, 2]})
	zet("hekje", POORT + 18, 0, {"p": {"lang": 50}, "los": false, "blok": [POORT + 18, -2, 120, 2]})
	ding("hek", "poortje", POORT, 0, 3, {"als": "hek", "lus": false, "blok": [POORT - 2, -2, POORT + 18, 2]})
	# --- de boom
	ding("boom", "klimboom", boom[0], boom[1], 1, {"blok": [boom[0] - 8, boom[1] - 8, boom[0] + 8, boom[1] + 8]})
	ding("touw", "touw", boom[0] - 14, boom[1] + 14, 3, {"lus": false, "y": 27, "d": 4, "blok": false})
	ding("hol", "hol", boom[0] + 6, boom[1], 4, {"lus": false, "y": 19, "d": 12, "blok": false})
	ding("vlieger", "vlieger", boom[0] - 2, boom[1] + 13, 2, {"y": 53, "ms": 620, "d": 40, "blok": false})
	# --- op het plein
	ding("fiets", "fiets", 16, 6, 1, {"p": {"rij": Palet.MINT}})
	los("bal", "plof", Vector2(196, 334), 1, {"blok": false})
	los("springtouw", "springtouw", Vector2(44, 296), 1, {"blok": false, "schaduw": false})
	los("bladeren", "bladeren", Vector2(146, 258), 4, {"ms": 170, "blok": false, "d": 6})

func bouw_boven() -> void:
	maat(270, BOVEN)
	lucht([Color("#7AB6E6"), Color("#83BEEA"), Palet.LUCHT["dag"][0]], BOVEN)
	wolk(60, 92, 50, 4)
	wolk(206, 60, 38, 7)

# ------------------------------------------------------------------ de hinkelbaan

## De vakken: [midden x, midden z, richting, maat, dubbel]. Ze beginnen links op het plein, en houden niet op.
static func _vakken() -> Array:
	var uit := []
	var dubbel := [false, false, true, false, true, false, false, true, false]
	for i in 9: uit.append([40.5, 76.5 - i * 9.0, Vector2(0, -1), 9.0, dubbel[i]])
	for q: Array in [[39.6, -4.2, -0.25, 8.2], [35.0, -10.6, -0.75, 7.6], [28.8, -15.4, -0.9, 7.2], [23.6, -20.8, -0.65, 6.8], [20.0, -26.8, -0.45, 6.4], [16.6, -32.6, -0.6, 6.0]]:
		uit.append([q[0], q[1], Vector2(0, -1).rotated(q[2]), q[3], false])
	return uit

func _krijt() -> void:
	var vakken := _vakken()
	for i in b * h:
		var c := _cel[i]
		if c < 0 or _laag[i] != GROND: continue
		var p := Vector2(c / _nz + _x0, c % _nz + _z0)
		if p.x < 8 or p.x > 54 or p.y > 92 or p.y < -40 or (p.y > 4 and p.x < 28): continue
		var raak := -1
		for n in vakken.size():
			var q: Array = vakken[n]
			var d := p - Vector2(q[0], q[1])
			var u := d.dot(q[2])
			var w := d.dot((q[2] as Vector2).orthogonal())
			var half: float = q[3] / 2.0
			var breed: float = half * (2.0 if q[4] else 1.0)
			if absf(u) > half + 0.5 or absf(w) > breed + 0.5: continue
			var lijn := 0.6 if p.y > 0 else 1.0
			if absf(u) > half - lijn or absf(w) > breed - lijn or (q[4] and absf(w) < 0.6): raak = n
		# de halve cirkel waar je begint
		var s := p - Vector2(40.5, 81.0)
		if s.y > 0.0 and absf(s.length() - 9.0) < 0.75: raak = 0
		if raak < 0: continue
		var x := i % b
		var y := i / b
		if Ruis.punt(x, y, 5) < (0.14 if p.y > 0 else 0.03): continue                   # krijt pakt niet overal
		punt(x, y, KRIJT[0] if raak % 4 == 0 or p.y < 0 else KRIJT[raak % 4], 0.88 if p.y > 0 else 1.0)

## Ver weg ligt nog een heuvel, en daar gaat de hinkelbaan gewoon door: heel klein, tot bovenaan.
func _verre_heuvel() -> void:
	for x in b:
		var u := (x - 196.0) / 120.0
		if absf(u) >= 1.0: continue
		var top := 118.0 - 52.0 * pow(1.0 - u * u, 0.8) - 1.4 * sin(x * 0.11)
		for y in range(roundi(top), 119):
			var k: Color = Palet.GRAS[1] if y < top + 2 else Palet.GRAS[2] if Ruis.vlek(x * 0.6, y * 1.6, 7.0, 3) > 0.40 else Palet.GRAS[2].lerp(Palet.GRAS[3], 0.5)
			punt(x, y, k.lerp(Color("#DDEBF2"), 0.34))
	for q: Array in [[176, 67, 6, 5], [214, 68, 5, 4], [240, 77, 7, 6], [146, 79, 7, 6]]:             # een paar boompjes
		for y in range(-q[3], 1): for x in range(-q[2], q[2] + 1): if Vector2(float(x) / q[2], float(y + q[3] / 2.0) / (q[3] * 0.62)).length() < 1.0: punt(q[0] + x / 2, q[1] + y, Palet.LOOF[3 if x < 0 else 2].lerp(Color("#DDEBF2"), 0.34))
	for q: Array in [[194, 99, 9, 4], [189, 94, 8, 3], [186, 90, 7, 3], [188, 86, 7, 3], [192, 82, 6, 3], [196, 78, 5, 2], [198, 75, 4, 2], [197, 72, 4, 2], [196, 69, 3, 2]]:
		for x in range(-1, q[2] + 1): for y in range(0, q[3] + 1): punt(q[0] + x - q[2] / 2, q[1] - y, Palet.ZAND[1], 0.7)
		for x in q[2]: for y in q[3] + 1: if x == 0 or x == q[2] - 1 or y == 0 or y == q[3]: punt(q[0] + x - q[2] / 2, q[1] - y, KRIJT[0])
