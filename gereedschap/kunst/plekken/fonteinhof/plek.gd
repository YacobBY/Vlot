# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het fonteinhofje van Praatum, laat in de middag: een oude fontein met een stenen vis, een plataan met een bank, en een poort naar de straat.
## Op de rand van de fontein loopt een brede, lichte band: daar zet het spel letters op, onder het mos. Lucht, keien en lange schaduwen zijn die van het praatplein.
const Mo := preload("res://plekken/fonteinhof/modellen.gd")
const T := preload("res://plekken/fonteinhof/texturen.gd")
const Hulp := preload("res://plekken/telefooncel/hulp.gd")
const Straat := preload("res://plekken/praatstraat/modellen.gd")
const Penseel := preload("res://tas/penseel.gd")
const Licht := preload("res://texturen/licht.gd")
const O := Vector2i(128, 112)
const FONTEIN := Vector2i(56, 42)
const POORT := [46.0, 0.0, 16.0, 24.0]
const LANG := 1.7
const DAG := [Color("#9DB6E2"), Color("#B3C2E6"), Color("#CCCCE6"), Color("#E6D3DC"), Color("#F8DBCB"), Color("#FFE2B6"), Color("#FFE9AE")]
const AVOND := [Color("#4E5499"), Color("#5E62A6"), Color("#7C73B5"), Color("#9C85BF"), Color("#C097C2"), Color("#E0A8B8"), Color("#F5BEA6")]

static func _v(px: float, py: float) -> Array:
	var s := py - O.y
	var q := (px - O.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

func gegevens() -> Dictionary:
	var staan := {}
	for q: Array in [["speler", 140, 300, 2], ["maatje", 82, 294, 0], ["gast", 218, 302, 3], ["fontein", 170, 266, 1], ["bank", 88, 222, 0], ["poort", 236, 186, 3]]:
		staan[q[0]] = _v(q[1], q[2]) + [q[3]]
	return {
		"naam": "Het fonteinhofje", "gebied": "praatum", "binnen": false, "geluid": "beek", "avond": true,
		"vloer": [[8, 8], [66, 5], [84, 16], [142, 75], [80, 137], [46, 103], [23, 80], [23, 42], [8, 36]],
		"staan": staan, "eigen_zit": ["fontein", "bank", "poort"],
		"uitgangen": [
			{"id": "poort", "naar": "praatstraat", "vlak": [220, 120, 40, 46], "loop": _v(236, 184), "richting": "achter"},
			{"id": "plein", "naar": "praatplein", "vlak": [0, 288, 40, 60], "loop": _v(24, 312), "richting": "links"}],
		"grapjes": [
			{"id": "vis", "ding": "vis2", "vlak": [130, 114, 46, 54], "geluid": "plons", "doet": [{"beeld": "vis2#1", "ms": 420}, {"beeld": "vis2#0", "ms": 160}, {"deeltjes": "druppel"}, {"beeld": "vis2#1", "ms": 300}, {"beeld": "vis2#0", "ms": 100}],
				"derde": [{"beeld": "vis2#1", "ms": 1200}, {"geluid": "plons"}, {"deeltjes": "druppel"}, {"beeld": "vis2#0", "ms": 200}, {"deeltjes": "druppel"}]},
			{"id": "mussen", "ding": "mussen", "vlak": [188, 170, 40, 36], "geluid": "vleugels", "doet": [{"beeld": "mussen#2", "ms": 130}, {"beeld": "mussen#3", "ms": 130}, {"schuif": [26, -60], "ms": 460}, {"weg": true}, {"wacht": 1400}, {"terug": true}, {"beeld": "mussen#1", "ms": 300}, {"beeld": "mussen#0", "ms": 100}]},
			{"id": "kikker", "ding": "kikker", "vlak": [102, 190, 40, 36], "geluid": "plop", "doet": [{"beeld": "kikker#1", "ms": 700}, {"geluid": "kwaak"}, {"beeld": "kikker#2", "ms": 1100}, {"beeld": "kikker#1", "ms": 260}, {"beeld": "kikker#0", "ms": 100}, {"deeltjes": "druppel"}]},
			{"id": "deur", "ding": "ogen", "vlak": [90, 60, 36, 62], "geluid": "klop", "doet": [{"wacht": 200}, {"beeld": "ogen#1", "ms": 900}, {"beeld": "ogen#2", "ms": 140}, {"beeld": "ogen#1", "ms": 500}, {"beeld": "ogen#2", "ms": 160}, {"beeld": "ogen#0", "ms": 100}]},
			{"id": "muisdeur", "ding": "muisdeur", "vlak": [180, 128, 36, 36], "geluid": "piep", "doet": [{"geluid": "luikje_open"}, {"beeld": "muisdeur#1", "ms": 1300}, {"geluid": "luikje_dicht"}, {"beeld": "muisdeur#0", "ms": 100}]},
			{"id": "slak", "ding": "slak", "vlak": [230, 78, 38, 38], "geluid": "plop", "doet": [{"beeld": "slak#1", "ms": 500}, {"schuif": [-7, -4], "ms": 1600}, {"wacht": 500}, {"terug": true}]},
			{"id": "boom", "vlak": [0, 20, 78, 100], "geluid": "ritsel", "doet": [{"deeltjes": "blad"}, {"wacht": 200}, {"deeltjes": "blad"}]},
			{"id": "potten", "ding": "potten", "vlak": [64, 126, 40, 36], "geluid": "ritsel", "doet": [{"hop": 4}, {"schud": 2}, {"deeltjes": "blad"}]}],
		"verstop": [
			{"id": "onder_de_bank", "x": 26, "z": 62, "y": 0, "achter": ""},
			{"id": "bij_de_poort", "x": 42, "z": 8, "y": 0, "achter": ""},
			{"id": "bij_de_deur", "x": 10, "z": 24, "y": 0, "achter": ""},
			{"id": "voor_de_fontein", "x": 80, "z": 72, "y": 0, "achter": ""},
			{"id": "onder_de_boom", "x": 32, "z": 78, "y": 0, "achter": ""}],
	}

func bouw_boven() -> void:
	maat(270, BOVEN, O + Vector2i(0, BOVEN))
	lucht([Color("#7F9CD2"), Color("#8EA9DA"), DAG[0]], BOVEN, {"avond": [Color("#343B7C"), Color("#414789"), AVOND[0]]})
	wolk(190, BOVEN - 44, 40, 5)
	_dak()                                                    # de nok steekt boven het beeld uit
	maak_af()

func _dak() -> void: zet("dak", 0, 0, {"y": 33, "d": -400, "schaduw": false, "blok": false, "los": false})

func bouw() -> void:
	maat(270, 360, O)
	# --- ver weg: de lucht, de daken, en de klokkentoren
	lucht(DAG, 150, {"avond": AVOND})
	wolk(168, 30, 44, 3)
	wolk(252, 20, 30, 8)
	wolk(112, 46, 26, 5)
	verte("huizen/daken", 150, 62, {"zaad": 4, "nevel": 0.30, "schuif": 120, "nevelkleur": Color("#FBDDBE") if not avond else Color("#B493BC")})
	_toren()
	_straat()
	kamer("eigen/gevel", "eigen/hof", {"hoog": 32, "muur_z": "eigen/muur"})
	_muren[0]["bovenkant"] = Color("#E4CBA6")
	_muren[1]["hoog"] = 27
	_muren[1]["bovenkant"] = Mo.S[1]
	gat("z", POORT[0], POORT[1], POORT[2], POORT[3], {"vorm": "boog", "lijst": Mo.S[1], "dik": 3.0})
	vlak(ovaal(FONTEIN.x, FONTEIN.y, 32, 32), "eigen/kring")
	vlak(ovaal(6, 52, 10, 13).ruw(1.5), "aarde/bospad", {"rand": "steen/plavei", "randbreed": 2.0})
	strooi(["plukje", "grasje", "mosje"], samen(vak(0, 0, 130, 7), vak(0, 0, 7, 90)), 34, {"zaad": 3, "groep": 2})
	strooi(["plukje", "mosje", "grasje"], zonder(ovaal(FONTEIN.x, FONTEIN.y, 30, 30), ovaal(FONTEIN.x, FONTEIN.y, 24.5, 24.5)), 20, {"zaad": 5})
	strooi(["blaadje", "blaadje2"], ovaal(28, 68, 30, 34), 30, {"zaad": 8, "groep": 2})
	Licht.vlekjes(self, ovaal(36, 84, 36, 34), {"dicht": 0.42, "sterk": 0.30})
	na_grond(_warm)
	# --- links: de gevel, de deur, de boom met de bank
	_dak()
	zet("deur", 0, 5, {"y": 0, "ver": true, "p": {"nacht": avond}})
	ding("ogen", "ogen", 0, 5, 3, {"y": 0, "ver": true, "lus": false})
	ding("potten", "potplant", 5, 27, 1, {"als": "potten"})
	_schaduw_en_blok("pot", 5, 27, {}, {})
	zet("boom", 5, 52, {"los": true})
	_schaduw_en_blok("boomvorm", 5, 52, {}, {})
	_kruinschaduw()
	ding("bank", "bank", 10, 44, 1, {"als": "bank", "d": 10})
	_schaduw_en_blok("bankvorm", 10, 44, {"schaduw": false}, {})
	# --- rechts: de muur met klimop, de lantaarn, de poort
	zet("klimop", 0, 0, {"ver": true})
	ding("muisdeur", "muisdeur", 40, 0, 2, {"y": 0, "ver": true, "lus": false})
	ding("slak", "slak", 60, 0, 2, {"y": 29, "ver": true, "ms": 1400})
	zet("lantaarn", 41, 0, {"y": 14, "ver": true, "p": {"nacht": avond}})
	# --- de fontein, van achter naar voren: steen, kaartjes, water, mos
	zet("fontein", FONTEIN.x, FONTEIN.y, {"los": true})
	_schaduw_en_blok("fonteinvorm", FONTEIN.x, FONTEIN.y, {}, {})
	ding("kaartjes", "kaartjes", FONTEIN.x, FONTEIN.y, 2, {"ms": 700, "d": 0.3})
	ding("vis2", "vis2", FONTEIN.x, FONTEIN.y, 2, {"d": 0.4, "lus": false})
	ding("water", "water", FONTEIN.x, FONTEIN.y, 4, {"ms": 170, "d": 0.6})
	ding("kikker", "kikker", FONTEIN.x - 5, FONTEIN.y + 11, 3, {"y": Mo.NAT, "d": 0.8, "lus": false})
	ding("mos", "mos", FONTEIN.x, FONTEIN.y, 2, {"d": 1.0, "lus": false})
	ding("mussen", "mussen", FONTEIN.x + 17, FONTEIN.y - 11, 2, {"y": Mo.RH, "d": 6, "ms": 900, "schaduw": false})
	for k in [2, 3]: beeldje("mussen#%d" % k, "mussen", {"beeld": k})
	# --- wat het verhaal laat komen
	var n := voxel(140, 262)
	ding("natspoor", "natspoor", n.x, n.y, 1, {"ver": true})
	ding("pijpenstelen", "niets", 0, 0)
	_pijpenstelen()
	vooraan("voorblad", 262, 372)
	lichtje(40, 5, 18, 90)
	lichtje(4, 12, 22, 46)

## De klokkentoren van het plein, ver weg boven de muur.
func _toren() -> void:
	var t := Penseel.new(44, 84)
	var B := [Color("#F0B58F"), Color("#E39F7B"), Color("#D28A6C")]
	var C := [Color("#FFF1D6"), Color("#F6E2C0"), Color("#E4CBA6")]
	var L := [Color("#8AA2B6"), Color("#6F879F"), Color("#597088")]
	var vlak_ := {"glad": true, "toon": 1, "lijn": false}
	t.bk(11, 26, 33, 84, B, vlak_)
	t.bk(11, 26, 19, 84, [B[2]], {"glad": true, "toon": 0, "lijn": false})
	t.bk(9, 40, 35, 43, C, vlak_)
	t.bk(9, 24, 35, 27, C, vlak_)
	for x: float in [14, 21, 28]: t.bk(x, 29, x + 3.4, 38, [Color("#6A5E7C")], {"glad": true, "toon": 0, "lijn": false})
	t.vh([[6, 24], [38, 24], [22, 6]], L, vlak_)
	t.vh([[6, 24], [18, 24], [22, 6]], [L[2]], {"glad": true, "toon": 0, "lijn": false})
	t.bk(21, 1, 23, 8, [Hulp.MESSING[2]], {"glad": true, "toon": 0, "lijn": false})
	t.ov(24, 54, 7.5, 7.5, [Hulp.MESSING[3]], {"glad": true, "toon": 0, "lijn": false})
	t.ov(24, 54, 6.2, 6.2, [Color("#FFFDF6")], {"glad": true, "toon": 0, "lijn": false})
	t.st([[24, 50], [24, 54], [27.4, 55.6]], 1.3, [Hulp.OOG], {"glad": true, "toon": 0, "lijn": false})
	_plak_ver(t.klaar(), 192, 26, 0.24)

## Wat je door de poort ziet: de praatstraat in de zon, met een paarse deur.
func _straat() -> void:
	var t := Penseel.new(40, 80)
	var k := {"glad": true, "toon": 0, "lijn": false}
	t.bk(0, 0, 40, 80, [Color("#FBE6C0")], k)
	t.bk(16, 10, 34, 50, [Color("#FFFDF6")], k)
	t.bk(18, 12, 32, 50, [Color("#8568A6")], k)
	t.bk(21, 16, 29, 26, [Color("#C9B2DC")], k)
	t.bk(20, 30, 30, 46, [Color("#75599A")], k)
	t.bk(0, 46, 40, 52, [Color("#E3D8D0")], k)
	t.bk(0, 52, 40, 80, [Color("#C8BBC0")], k)
	for i in 16: t.bk(i % 4 * 11 - i / 4 % 2 * 5, 54 + i / 4 * 6, i % 4 * 11 + 8 - i / 4 % 2 * 5, 58 + i / 4 * 6, [Color("#D5C9CA")], k)
	_plak_ver(t.klaar(false), 218, 104, 0.10)

func _plak_ver(img: Image, x0: int, y0: int, nevel: float) -> void:
	var nk := Color("#FBDDBE") if not avond else Color("#B493BC")
	for y in img.get_height():
		for x in img.get_width():
			var k := img.get_pixel(x, y)
			if k.a < 0.5 or x0 + x >= b or y0 + y >= h: continue
			punt(x0 + x, y0 + y, k.lerp(nk, nevel))
			_laag[(y0 + y) * b + x0 + x] = VERTE

## Het regent pijpenstelen: dezelfde pijpen en dezelfde bui als in de praatstraat (plekken/praatstraat/plek.gd). pijpenstelen#0 tot #3 om de beurt is een bui zonder naad.
const PERIODE := 132
const SCHUIN := 48
func _pijpenstelen() -> void:
	if avond: return
	var img := Image.create_empty(b + SCHUIN, h + PERIODE, false, Image.FORMAT_RGBA8)
	var pijp: Array = []
	for q: Array in [[-0.50, false], [0.32, false], [PI + 0.50, true], [PI - 0.30, true], [-0.85, false], [PI + 0.85, true], [0.75, false], [-0.10, false]]: pijp.append(Straat.pijpje(q[0], q[1]))
	var lijst: Array = []
	for i in 30:
		var x := (i % 10) * 47 + (i / 10) * 16 + Ruis.heel(i, 1, 8) % 15 - 30
		var y := (i / 10) * (PERIODE / 3) + Ruis.heel(i, 2, 8) % 26
		for n in range(-1, 5): lijst.append([Vector2i(x - n * SCHUIN, y + n * PERIODE), pijp[Ruis.heel(i, 3, 8) % pijp.size()]])
	for q: Array in lijst: img.blend_rect(q[1], Rect2i(0, 0, 44, 44), q[0])
	platen["pijpenstelen"] = Art.Plaat.new(img, -o.x, -o.y - PERIODE)
	for k in 4: verschoven("pijpenstelen#%d" % k, "pijpenstelen", Vector2i(-k * SCHUIN / 4, k * PERIODE / 4))

## Lange schaduwen, want de zon staat laag (zoals op het praatplein).
func _schaduw_en_blok(naam: String, x: float, z: float, op: Dictionary, p: Dictionary) -> void:
	super(naam, x, z, op, p)
	if op.get("ver", false) or not op.get("schaduw", true): return
	var v = _model(naam, p)
	if not v is Array: return
	var y0: float = op.get("y", 0.0)
	for q in v:
		var y: float = q["y"] + y0
		if y < 0.0: continue
		for f: float in [1.3, LANG]:
			var xi := roundi(x + q["x"] + SCHADUW_X * f * (y + 1.0))
			var zi := roundi(z + q["z"] + SCHADUW_Z * f * (y + 1.0))
			if _in(xi, zi): _sch[_i(xi, zi)] = 1

## De schaduw van de plataan op de keien: bolle kussens met een rand van blad, en hier en daar een gaatje waar de zon doorheen valt.
const KRUIN := [[28, 236, 50, 24], [-6, 262, 44, 30], [62, 252, 30, 15], [26, 276, 40, 18], [74, 232, 20, 10]]      ## x, y, rx, ry in beeldpunten
func _kruinschaduw() -> void: na_grond(_bladschaduw)

func _bladschaduw() -> void:
	if avond: return
	for y in range(200, 306):
		for x in range(0, 110):
			var i := y * b + x
			if _laag[i] != GROND or _cel[i] < 0 or _sch[_cel[i]] == 1: continue
			var v := -9.0
			for q: Array in KRUIN: v = maxf(v, 1.0 - Vector2((x + 0.5 - q[0]) / q[2], (y + 0.5 - q[1]) / q[3]).length())
			# losse blaadjes: schuine ovaaltjes in een raster, die aan de rand verder uit elkaar staan
			var kx := floori((x + y * 0.6) / 7.0)
			var ky := floori(y / 4.0)
			var m := Vector2(kx * 7.0 - ky * 4.0 * 0.6 + 3.5 + Ruis.punt(kx, ky, 3) * 2.0, ky * 4.0 + 2.0)
			var blad := Vector2((x + 0.5 - m.x) / 3.6, (y + 0.5 - m.y + (x + 0.5 - m.x) * 0.25) / 1.9).length() < 1.0
			var gat_ := Ruis.vlek(x * 1.0, y * 2.0, 8.0, 17) > 0.70 and v < 0.45
			if (v > 0.16 and not gat_) or (v > -0.06 and blad and Ruis.punt(kx, ky, 6) < 0.35 + v * 3.0): _kl[i] = Art._donker(_kl[i], Vector3(0.84, 0.83, 0.92))

func _warm() -> void:
	if avond: return
	for y in range(o.y, h):
		for x in b:
			var i := y * b + x
			if _laag[i] == GROND and _cel[i] >= 0 and _sch[_cel[i]] == 0: punt(x, y, Color("#FFD48F"), 0.10)
