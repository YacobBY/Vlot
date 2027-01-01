# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De overkant: een dijk met twee lage huizen, een bakkerij waar het brood op is, en een steigertje. Aan de andere kant van het water ligt de stad.
##   stad.gd  de stad in de verte en het water      texturen.gd  gras, basalt, klinkers      modellen.gd  huizen, bel, bank, boot ...      schaap.gd  het schaap
## Standen (zet_beeld): `etalage` "etalage#leeg" of "etalage#vol"; `lantaarn` "lantaarn#uit" of "lantaarn#aan"; `raam` is het raam van het laatste huis: "raam#uit", "raam#aan", en "raam#zwaait0" en "#zwaait1" (iemand zwaait met iets wits); `bakfiets` "bakfiets#leeg" of "bakfiets#vol"; `pontbel` "pontbel#0" tot "#2" (zwaait).
const Weer := preload("res://plekken/gracht/weer.gd")
const Stad := preload("res://plekken/overkant/stad.gd")
const Mod := preload("res://plekken/overkant/modellen.gd")
const Water := preload("res://texturen/water.gd")

const O := Vector2i(135, 112)
const EINDER := 113                 ## de waterlijn van de stad
const DIEP := 18
const BAKKERIJ := Vector2(30, 54)
const HUIS := Vector2(30, 33)
const LAMP := Vector2(52, 34)
const BEL := Vector2(76, 47)
const BANK := Vector2(103, 66)
const BOOT := Vector2(70, 22)

static func _v(px: float, py: float) -> Array:
	var s := py - O.y
	var q := (px - O.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

func gegevens() -> Dictionary:
	return {
		"naam": "De overkant", "gebied": "monding", "geluid": "water", "avond": true, "vloer_op_water": true,
		"vloer": [[40, 46], [51, 42], [54, 12], [60, 12], [61, 50], [84, 54], [112, 66], [126, 96], [108, 130], [74, 130], [40, 92]],
		# het maatje is Enzo: hij hangt aan de arm van de lantaarn (zijn poten zitten 56 pixels boven zijn voetpunt); `naast` is voor iemand die loopt
		"staan": {"speler": [90, 92, 2], "maatje": [52, 44, 0], "naast": [84, 113, 0], "gast": [64, 73, 3], "bakker": [42, 82, 0], "steiger": [56, 13, 1], "bel": [80, 58, 2], "bank": [102, 64, 1], "pad": [112, 92, 3]},
		"eigen_zit": ["maatje", "naast", "bank", "bakker", "bel", "pad"],
		"uitgangen": [{"id": "pontkade", "naar": "pontkade", "vlak": [210, 146, 44, 46], "loop": [56, 16], "richting": "achter"}],
		"grapjes": [
			{"id": "pontbel", "ding": "pontbel", "vlak": [166, 166, 40, 78], "geluid": "bel", "doet": [{"beeld": "pontbel#1", "ms": 150}, {"beeld": "pontbel#0", "ms": 90}, {"beeld": "pontbel#2", "ms": 150}, {"beeld": "pontbel#0", "ms": 90}, {"beeld": "pontbel#1", "ms": 190}, {"deeltjes": "noot"}, {"beeld": "pontbel#0", "ms": 110}, {"beeld": "pontbel#2", "ms": 230}, {"beeld": "pontbel#0", "ms": 100}]},
			{"id": "schaap", "ding": "schaap", "vlak": [209, 290, 40, 38], "geluid": "blaat", "doet": [{"beeld": "schaap#kijk", "ms": 600}, {"beeld": "schaap#blaat", "ms": 420}, {"beeld": "schaap#kijk", "ms": 260}, {"beeld": "schaap#blaat", "ms": 500}, {"beeld": "schaap#rust", "ms": 500}, {"beeld": "schaap#graast", "ms": 100}]},
			{"id": "boot", "ding": "roeiboot", "vlak": [210, 196, 54, 44], "geluid": "klots", "doet": [{"schuif": [3, 2], "ms": 260}, {"deeltjes": "druppel"}, {"schuif": [-4, -3], "ms": 300}, {"terug": true}]},
			{"id": "bakfiets", "ding": "bakfiets", "geluid": "tring", "doet": [{"schud": 1}, {"geluid": "tring"}, {"wacht": 200}, {"schuif": [6, 3], "ms": 260}, {"schuif": [-6, -3], "ms": 320}, {"terug": true}]},
			{"id": "etalage", "ding": "etalage", "geluid": "klop", "doet": [{"schud": 1}, {"wacht": 300}, {"deeltjes": "kruimel"}]},
			{"id": "raam", "ding": "raam", "vlak": [87, 160, 36, 36], "geluid": "klik", "doet": [{"beeld": "raam#aan", "ms": 1100}, {"beeld": "raam#uit", "ms": 100}],
				"derde": [{"beeld": "raam#aan", "ms": 500}, {"beeld": "raam#zwaait0", "ms": 260}, {"beeld": "raam#zwaait1", "ms": 260}, {"beeld": "raam#zwaait0", "ms": 260}, {"beeld": "raam#zwaait1", "ms": 260}, {"beeld": "raam#zwaait0", "ms": 400}, {"beeld": "raam#aan", "ms": 500}, {"beeld": "raam#uit", "ms": 100}]},
			{"id": "luikje", "ding": "zolderlicht", "vlak": [87, 118, 36, 38], "geluid": "klop", "doet": [{"beeld": "zolderlicht#1", "ms": 700}, {"beeld": "zolderlicht#2", "ms": 260}, {"beeld": "zolderlicht#1", "ms": 600}, {"beeld": "zolderlicht#0", "ms": 100}]}],
		"verstop": [
			{"id": "bij_bank", "x": 104, "z": 76, "y": 0, "achter": ""},
			{"id": "op_de_steiger", "x": 57, "z": 30, "y": 0, "achter": ""},
			{"id": "bij_de_bel", "x": 76, "z": 50, "y": 0, "achter": ""},
			{"id": "onder_etalage", "x": 42, "z": 84, "y": 0, "achter": ""},
			{"id": "voor", "x": 100, "z": 106, "y": 0, "achter": ""}],
	}

func _hemel(omlaag := 0) -> void:
	for q: Array in [[226, 104, 84, 4, 2], [66, 98, 96, 9, 2], [150, 92, 60, 13, 2], [250, 70, 92, 21, 1], [110, 58, 80, 14, 1], [20, 44, 112, 8, 0], [196, 30, 104, 12, 0], [84, 10, 72, 31, 0]]:
		Weer.wolk(self, q[0], q[1] + omlaag, q[2], q[3], q[4])

func bouw_boven() -> void:
	maat(270, BOVEN)
	lucht(Weer.DAG_HOGER, BOVEN, {"avond": Weer.AVOND_HOGER})
	_hemel(BOVEN)
	Weer.wolk(self, 236, BOVEN - 40, 84, 41, 0)
	Weer.veeg(self, 110, BOVEN - 84, 130, 3, Weer.DAG[3] if not avond else Weer.AVOND[3], 0.4)

func bouw() -> void:
	maat(270, 360, O)
	var n := avond
	# --- de lucht en de stad
	lucht(Weer.DAG, EINDER + 2, {"avond": Weer.AVOND})
	_hemel()
	stad = Stad.teken(n)
	_plak(stad, 0, EINDER - Stad.VOET, VERTE)
	# --- de rivier, de dijk en het steigertje
	grond("eigen/dijk", EINDER + 1 - DIEP, {"zij": "eigen/palen"})
	var land := veelhoek([_v(-60, 130), _v(40, 150), _v(112, 158), _v(140, 180), _v(166, 200), _v(196, 226), _v(236, 246), _v(300, 262), _v(420, 290), _v(420, 700), _v(-300, 700)]).ruw(1.6, 11.0)
	var steiger := vak(50.5, 6.5, 62.5, 50.0)
	water(zonder(overal(), samen(land, steiger)), {"soort": "water/zee", "diep": DIEP, "oever": "eigen/talud", "oeverbreed": 9.0, "glooi": true})
	_basalt(zonder(overal(), samen(land, steiger)))
	_elke(steiger, 0.0, func(i: int, _a: float, _x: int, _z: int) -> void:
		_mt[i] = _stof("eigen/dek")
		_zy[i] = _stof("eigen/palen")
		_hg[i] = 0)
	# het klinkerpad over de dijk: van de steiger langs de bakkerij, en naar voren
	pad([[56, 47], [57, 60], [66, 80], [80, 106], [96, 150]], 15, "eigen/klinker", {"rand": "eigen/berm", "randbreed": 1.6, "rafel": 0.12, "ruw": 0.8})
	pad([[38, 92], [50, 82], [62, 76]], 13, "eigen/klinker", {"rand": "eigen/berm", "randbreed": 1.4, "rafel": 0.12, "ruw": 0.8})
	vlak(vak(30, 30, 37, 98), "eigen/stoep")
	strooi(["wit", "witje", "witje", "rood", "spriet1", "spriet2", "spriet2", "pluim"], zonder(land, samen(vak(0, 0, 38, 100), strook([[56, 47], [57, 60], [66, 80], [80, 106], [96, 150]], 20))), 120, {"op": ["eigen"], "zaad": 4, "groep": 3})
	na_grond(_schilder_rivier)
	if not n: na_grond(_zonlicht)
	Water.beweeg(self, {"soort": "zee", "id": "golven", "ms": 460, "dicht": 16})
	# --- de huizen
	zet("boom_", 4, 64, {"blok": false, "los": false})
	zet("vissershuis", HUIS.x, HUIS.y, {"los": false, "p": {"om": true, "nacht": n}})
	zet("bakkerij", BAKKERIJ.x, BAKKERIJ.y, {"los": false, "p": {"om": true, "nacht": n}})
	for stand: String in ["leeg", "vol"]: beeldje("etalage#" + stand, "etalage", {"om": true, "stand": stand, "nacht": n})
	_los("etalage", BAKKERIJ.x, BAKKERIJ.y, ["etalage#leeg"], {"ver": true})
	ding("rook", "rook", 18, 48, 4, {"y": 36, "ver": true, "ms": 320})
	for k in 3: platen["zolderlicht#%d" % k] = _zolder(k, n)
	_los("zolderlicht", HUIS.x, HUIS.y, ["zolderlicht#0"], {"ver": true})
	for stand: String in ["aan", "zwaait0", "zwaait1"]: beeldje("raam#" + stand, "laatste_raam", {"om": true, "stand": stand})
	platen["raam#uit"] = Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	_los("raam", HUIS.x, HUIS.y, ["raam#uit"], {"ver": true})
	# --- bij de steiger
	for stand: String in ["uit", "aan"]: beeldje("lantaarn#" + stand, "straatlamp", {"aan": stand == "aan", "draai": 3})
	_los("lantaarn", LAMP.x, LAMP.y, ["lantaarn#uit"])
	_schaduw_en_blok("straatlamp", LAMP.x, LAMP.y, {}, {"aan": false, "draai": 3})
	ding("pontbel", "pontbel", BEL.x, BEL.y, 3, {"lus": false})
	dingen[-1].merge({"beeld": ["pontbel#0"]}, true)
	ding("wachtbank", "wachtbank", BANK.x, BANK.y, 1)
	zet("meerpaal", 64, 9, {"blok": false, "los": false})
	ding("roeiboot", "roeiboot_", BOOT.x, BOOT.y, 1, {"als": "roeiboot", "y": -DIEP / 2.0, "deint": 1, "ms": 620, "blok": false, "d": -30})
	# --- op de dijk
	for stand: String in ["leeg", "vol"]: beeldje("bakfiets#" + stand, "bakfiets", {"vol": stand == "vol"})
	_los("bakfiets", 57, 109, ["bakfiets#leeg"])
	_schaduw_en_blok("bakfiets", 57, 109, {}, {"vol": false})
	for d: String in ["rust", "graast", "kauwt", "kijk", "blaat"]: beeldje("schaap#" + d, "schaapje", {"doet": d, "kijkt": 3})
	_los("schaap", 126, 78, ["schaap#graast", "schaap#kauwt", "schaap#graast", "schaap#kauwt", "schaap#graast", "schaap#rust"], {"ms": 700})
	ding("riet", "rietkraag", 96, 34, 4, {"als": "riet", "y": -DIEP / 2.0, "ms": 340, "blok": false, "d": -12})
	var w := voxel(206, 62)
	ding("vogel", "vogel", w.x, w.y, 12, {"ver": true, "ms": 260})
	vooraan("halmen", 26, 361, {"breed": 96, "zaad": 3})
	vooraan("halmen", 250, 361, {"breed": 80, "zaad": 7})
	# --- 's avonds
	tint = Vector3(0.44, 0.51, 0.80)
	lichtje(LAMP.x, LAMP.y, 34, 38)
	lichtje(LAMP.x + 4, LAMP.y + 10, 0, 62)
	lichtje(BEL.x - 2, BEL.y + 10, 0, 50)
	lichtje(BAKKERIJ.x + 6, BAKKERIJ.y + 27, 6, 60)
	lichtje(HUIS.x + 3, HUIS.y + 14, 8, 36)

var stad: Image

func _los(id_: String, x: float, z: float, beelden: Array, op := {}) -> void:
	dingen.append({"id": id_, "plaat": beelden[0], "x": x, "z": z, "y": op.get("y", 0), "d": op.get("d", 0), "ver": op.get("ver", false), "beeld": beelden, "ms": op.get("ms", 0), "lus": beelden.size() > 1})

## Het zolderraampje van het vissershuis: 0 dicht, 1 er kijkt een muis uit, 2 ze knippert. Voetpunt: dat van het huis.
func _zolder(k: int, n: bool) -> Art.Plaat:
	var v: Array = []
	for i in 4: for j in 4: Vorm.bx(v, 1, 21 + j, 7 + i, 1, 1, 1, (Palet.GROT[4] if not n else Palet.LICHT_D) if k > 0 else ((Color("#A9C4D2") if (i + j) % 4 else Color("#DCEBEE")) if i != 2 else Palet.WITHOUT[0]))
	var pl := Art.bak(v, false)
	if k == 0: return pl
	var muis: Art.Plaat = Teken.vel(["SS.....SS", "SrS...SrS", "SrSSSSSrS", ".SssssssS", ".SkssskS." if k == 1 else ".SssssssS", ".SkssskS.", "..SwpwS..", "...SSS..."], {"s": Color("#C9C0CC"), "S": Color("#8D8398"), "r": Color("#EDB5B8"), "k": Color("#454C66"), "p": Color("#D77F8A"), "w": Color("#F3EEF2")})
	return Mod.Markt.samen([[pl, Vector2i.ZERO], [muis, Vector2i((1 - 8) * 2 - 1, 1 + 8 - 2 * 21 + 1)]])

## Basalt op de rand van de dijk, met een rafelige grens naar het gras.
func _basalt(g: Gebied) -> void:
	var m := _stof("eigen/basalt")
	_elke(g, 15.0, func(i: int, a: float, x: int, z: int) -> void:
		if a >= 0.0 and not _is_water(i) and a < 12.6 + (Ruis.vlek(x, z, 7.0, 3) - 0.5) * 3.0: _mt[i] = m)

## De rivier: eigen kleuren, met de stad op zijn kop erin. Langs de kant blijft het water wat lichter.
func _schilder_rivier() -> void:
	for y in range(EINDER, h):
		for x in b:
			var q := y * b + x
			if y < EINDER + 4 and _laag[q] != WATER:
				if _laag[q] == GROND and _cel[q] >= 0 and not _is_water(_cel[q]): continue
				_laag[q] = WATER
				if _cel[q] < 0: _cel[q] = _cel[(y + 3) * b + x]
			if _laag[q] != WATER: continue
			var diep := y - EINDER
			var c := Stad.rivier(x, y, EINDER)
			var d := _oev[_cel[q]]
			var sy := Stad.VOET - 1 - int(diep * 1.1)
			if sy > 2 and d > 6:
				var golf := roundi(sin(y * 1.3 + x * 0.03) * (0.5 + diep * 0.05)) + Ruis.heel(x / 7, y, 3) % 3 - 1
				var s := stad.get_pixel(clampi(x + golf, 0, b - 1), sy)
				if s.a > 0.5 and not s in Palet.GLOEI and Ruis.punt((x + y * 3) / 6, y, 12) > 0.12 + diep * 0.006: c = c.lerp(s, 0.52 - diep * 0.0045)
			if d < 5 and (x * 3 + y) % 5 > 1: c = c.lerp(Color("#F6F8EC"), 0.50)
			elif d < 14: c = c.lerp(Color("#BFDCD8"), 0.26)
			if _sch[_cel[q]] == 1: c = c.lerp(Color("#33505F"), 0.22)
			punt(x, y, c)
			if avond and diep < 50 and Ruis.punt(x / 6, y, 9) < 0.40 - diep * 0.006: punt(x, y, Color("#FFC7A2"), 0.34 * (1.0 - diep / 50.0))
	if avond: for l: Array in Stad.lampen(): _streep(l[0], l[1])

## De streep licht onder een raam aan de overkant.
func _streep(x0: int, hoog: int) -> void:
	for y in range(EINDER + 2 + hoog / 3, EINDER + 26 + hoog):
		var t := (y - EINDER) / (26.0 + hoog)
		if y % 2 == 0 or Ruis.punt(x0, y, 5) < 0.24 + t * 0.55: continue
		for x in range(x0 - int(t * 2.0), x0 + 1 + int(Ruis.punt(x0, y, 8) * 2.4)):
			if x >= 0 and x < b and _laag[y * b + x] == WATER: punt(x, y, Palet.LICHT_D if t < 0.5 else Palet.VUUR)

func _zonlicht() -> void:
	for y in range(196, 356):
		for x in b:
			if _laag[y * b + x] != GROND: continue
			var d := Vector2((x - 150.0) / 130.0, (y - 282.0 - (x - 150.0) * 0.10) / 52.0).length()
			if d < 1.0: punt(x, y, Color("#FFE2A8"), 0.22 if d < 0.70 else (0.14 if (x + y) % 2 else 0.06))

## Wat licht geeft of in het licht staat krijgt ook een avondplaat.
func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	if avond_ == null: return
	for d in dingen:
		if not d.id in ["lantaarn", "etalage", "wachtbank", "zolderlicht", "raam"]: continue
		var als: String = d.beeld[0].split("#")[0]
		for naam: String in platen.keys():
			if naam.begins_with(als + "#") and not naam.contains("@"): platen[naam + "@avond"] = avond_.nachtplaat(avond_.platen[naam], avond_.pixel(d.x, d.z, d.y))
		d["avond"] = {"lantaarn": "lantaarn#aan", "raam": "raam#aan"}.get(d.id, d.beeld[0]) + "@avond"
