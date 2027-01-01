# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De rots met de vuurtoren, van dichtbij, met storm op komst. Links een donkere bui boven zee, rechts nog een strook licht. Een trap in de steen gaat omhoog naar de blauwe deur. Beneden danst een roeiboot op de golven, en in de verte kijkt soms een zeehond.
##   toren.gd  rots, trap en toren     zee.gd  lucht en zee     modellen.gd  wat los staat     texturen.gd  de platte rots en zijn steile kant     beesten.gd  de zeehond en de mistbel
## Standen (zet_beeld): `licht` "niets" (uit) of "licht#0" tot "licht#3" (rondgaand); `deur` "deur#dicht" "deur#kier" "deur#open"; `bliksem` "niets" "bliksem#0" "bliksem#1"; `zeehond` "niets" "zeehond#duikt" "zeehond#kijkt". In de avond is het licht aan.
const K := preload("res://plekken/onderwater/kwast.gd")
const Zee := preload("res://plekken/vuurtorenrots/zee.gd")
const Toren := preload("res://plekken/vuurtorenrots/toren.gd")
const Water := preload("res://texturen/water.gd")
const O := Vector2i(135, 104)
const DIEP := 24

const BOOT := Vector2(56, 332)
const BEL := Vector2(226, 280)
const KRAB := Vector2(248, 340)
const VLAG := Vector2(120, 206)
const ZEEHOND := Vector2(34, 214)

static func v(px: float, py: float) -> Array: return K.v(px, py, O)
static func vv(l: Array) -> Array: return l.map(func(q: Array) -> Array: return v(q[0], q[1]))
static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q: Array) -> Dictionary: return {"beeld": ("%s#%s" % [naam, q[0]]) if q[0] is int or q[0] != "niets" else "niets", "ms": q[1]})
static func plekje(naam: String, px: float, py: float, achter := "") -> Dictionary: return {"id": naam, "x": v(px, py)[0], "z": v(px, py)[1], "y": 0, "achter": achter}

func gegevens() -> Dictionary:
	return {
		"naam": "De rots van de vuurtoren", "gebied": "wild", "geluid": "zee", "avond": true,
		"vloer": vv([[98, 272], [134, 262], [200, 264], [262, 270], [262, 346], [158, 346], [136, 316], [108, 292]]),
		"staan": {"speler": v(178, 306) + [0], "maatje": v(204, 334) + [0], "gast": v(110, 282) + [0], "trap": v(166, 268) + [1], "bel": v(206, 292) + [1]},
		"eigen_zit": ["trap", "bel"],
		"uitgangen": [{"id": "toren", "naar": "", "vlak": [158, 158, 48, 64], "loop": v(158, 268), "richting": "achter"}],
		"grapjes": [
			{"id": "deur", "ding": "deur", "vlak": [158, 158, 48, 40], "geluid": "deur_kraakt", "doet": b_("deur", [["kier", 420], ["dicht", 160], ["kier", 260], ["open", 1300], ["kier", 160], ["dicht", 100]])},
			{"id": "licht", "ding": "licht", "vlak": [162, 2, 56, 56], "geluid": "tinkel", "doet": b_("licht", [[0, 420], [1, 420], [2, 420], [3, 420], [0, 420], [1, 420], [2, 420], [3, 420]]) + b_("licht", [["niets", 100]])},
			{"id": "boot", "ding": "boot", "geluid": "klots", "doet": [{"hop": 5}, {"deeltjes": "druppel"}, {"schud": 1}]},
			{"id": "bel", "ding": "bel", "geluid": "bel", "doet": b_("bel", [["links", 180], ["rechts", 220], ["links", 220], ["rechts", 220], ["links", 260], ["stil", 100]]) + [{"deeltjes": "noot"}]},
			{"id": "krabje", "ding": "krabje", "geluid": "trippel", "doet": b_("krabje", [["knipA", 200], ["knipB", 160], ["knipA", 200], ["knipB", 160], ["rust", 100]]), "derde": [{"beeld": "krabje#loopA", "schuif": [-8, 2], "ms": 160}, {"beeld": "krabje#loopB", "schuif": [-8, 2], "ms": 160}, {"beeld": "krabje#loopA", "schuif": [-8, 2], "ms": 160}, {"beeld": "krabje#knipA", "ms": 500}, {"terug": true}, {"beeld": "krabje#rust", "ms": 100}]},
			{"id": "vlag", "ding": "vlag", "geluid": "wapper", "doet": [{"schud": 2}, {"wacht": 200}, {"schud": 1}]},
			{"id": "zeehond", "ding": "zeehond", "vlak": [10, 188, 50, 40], "geluid": "plons", "doet": b_("zeehond", [["duikt", 300], ["kijkt", 1500], ["duikt", 260], ["niets", 100]])},
			{"id": "bliksem", "ding": "bliksem", "vlak": [0, 62, 96, 66], "geluid": "donder_ver", "doet": b_("bliksem", [[0, 160], ["niets", 220], [1, 200], ["niets", 100]])}],
		"verstop": [plekje("bij_trap", 192, 270), plekje("bij_bel", 222, 292), plekje("bij_de_kant", 128, 296), plekje("vooraan", 180, 338), plekje("rechts_voor", 252, 306)],
	}

# ------------------------------------------------------------------ bouwen

func los(ding_id: String, naam: String, q: Vector2, beelden := 1, op := {}) -> void:
	var w := v(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beelden, {"als": ding_id, "blok": false, "schaduw": false, "spiegel": false}.merged(op, true))

func standen(ding_id: String, model: String, q: Vector2, beelden: Dictionary, op := {}) -> void:
	for n in beelden: beeldje("%s#%s" % [ding_id, n], model, beelden[n])
	var w := v(q.x, q.y)
	var lus: Array = op.get("lus", [beelden.keys()[0]]).map(func(k: Variant) -> String: return "niets" if k is String and k == "niets" else "%s#%s" % [ding_id, k])
	dingen.append({"id": ding_id, "plaat": lus[0], "x": w[0], "z": w[1], "y": 0, "d": op.get("d", 0), "ver": op.get("ver", false), "beeld": lus, "ms": op.get("ms", 200), "lus": lus.size() > 1})

func vast(naam: String, q: Vector2, op := {}) -> void:
	var w := v(q.x, q.y)
	zet(naam, w[0], w[1], {"schaduw": false, "blok": false, "los": false}.merged(op, true))

func bouw_boven() -> void:
	maat(270, BOVEN)
	lucht(Zee.HOGER, BOVEN, {"avond": Zee.HOGER_N})
	Zee.wolken(self, BOVEN)

func bouw() -> void:
	maat(270, 360, O)
	var n := avond
	lucht(Zee.LUCHT, Zee.EINDER + 2, {"avond": Zee.LUCHT_N})
	Zee.wolken(self)
	Zee.bui(self)
	# --- de zee, en daarin de rots waar je op staat
	grond("eigen/plaat", Zee.EINDER + 1 - DIEP, {"zij": "eigen/klif"})
	var rots := veelhoek(vv([[78, 252], [112, 226], [300, 214], [300, 400], [166, 400], [140, 340], [112, 300], [88, 274]])).ruw(3.0, 7.0)
	water(zonder(overal(), rots), {"soort": "water/zee", "diep": DIEP, "oever": "", "zij": "eigen/klif"})
	for q: Array in [[134, 288, 8, 5], [228, 330, 9, 6], [196, 284, 5, 4]]: vlak(ovaal(v(q[0], q[1])[0], v(q[0], q[1])[1], q[2], q[3]).ruw(2.5), "eigen/plas", {"rafel": 0.2})
	strooi(["wiertje", "schelpje", "steentje_a"], ovaal(v(190, 306)[0], v(190, 306)[1], 50, 40), 26, {"zaad": 4, "op": ["eigen"]})
	strooi(["grasje"], ovaal(v(200, 276)[0], v(200, 276)[1], 40, 20), 14, {"zaad": 8, "op": ["eigen"]})
	na_grond(_schilder_zee)
	na_grond(_schaduwen)
	_golven()
	# --- de rots met de toren
	vast("rots_", Vector2(0, 0), {"p": {"nacht": n}})
	beeldje("niets", "niets")
	standen("deur", "deur_", Toren.DEUR, {"dicht": {}, "kier": {"stand": "kier"}, "open": {"stand": "open"}}, {"d": 30})
	los("vlag", "vlag_", VLAG, 4, {"ms": 130, "d": 20})
	standen("bel", "bel_", BEL, {"stil": {}, "links": {"doet": "links"}, "rechts": {"doet": "rechts"}})
	var b0 := voxel(BEL.x, BEL.y)
	blok.append([b0.x - 4, b0.y - 4, b0.x + 4, b0.y + 4])
	standen("krabje", "krabje_", KRAB, {"rust": {}, "knipA": {"doet": "knipA"}, "knipB": {"doet": "knipB"}, "loopA": {"doet": "loopA"}, "loopB": {"doet": "loopB"}})
	# --- op en in zee
	standen("bliksem", "bliksem_", Vector2(0, 0), {"0": {}, "1": {"beeld": 1}}, {"ver": true, "ms": 260, "lus": ["niets"]})
	dingen[-1].merge({"beeld": ["niets", "niets", "niets", "niets", "niets", "niets", "niets", "niets", "niets", "niets", "niets", "niets", "niets", "bliksem#0", "niets", "bliksem#1"], "lus": true}, true)
	standen("zeehond", "zeehond_", ZEEHOND, {"kijkt": {}, "duikt": {"doet": "duikt"}}, {"lus": ["niets"]})
	los("boot", "boot_", BOOT, 2, {"ms": 760, "d": -14})
	los("plons", "plons_", Vector2(112, 336), 4, {"ms": 230, "d": -30, "p": {"breed": 54.0, "hoog": 40.0, "zaad": 3}})
	los("plons_ver", "plons_", Vector2(80, 268), 4, {"ms": 260, "d": -26, "p": {"breed": 40.0, "hoog": 30.0, "zaad": 8}})
	# --- het licht
	standen("licht", "licht_", Vector2(0, 0), {0: {"stand": 0}, 1: {"stand": 1}, 2: {"stand": 2}, 3: {"stand": 3}}, {"d": 900, "lus": ["niets"]})
	# --- in de avond
	tint = Vector3(0.42, 0.48, 0.76)
	lichtjes.append([Vector2i(190, 34), 60, Palet.LICHT_D])
	lichtjes.append([Vector2i(182, 138), 20, Palet.LICHT_D])
	lichtjes.append([Vector2i(182, 190), 44, Palet.LICHT_D])

func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	for d in dingen: if d.id == "licht": d["avond"] = "licht#1"

# ------------------------------------------------------------------ de zee en de schaduwen

func _schilder_zee() -> void:
	for y in range(Zee.EINDER + 1, h):
		for x in b:
			var q := y * b + x
			if y < Zee.EINDER + 4 and _laag[q] != WATER:
				_laag[q] = WATER
				if _cel[q] < 0: _cel[q] = _cel[(y + 3) * b + x]
			if _laag[q] != WATER: continue
			var c := Zee.zee(x, y)
			var d := _oev[_cel[q]]
			var schuim := d + (Ruis.vlek(x, y * 1.8, 8.0, 14) - 0.5) * 26.0                    # schuim tegen de rots, in rafels
			if schuim < 9.0: c = Color("#F6F8EC") if Ruis.punt(x / 2, y, 5) < 0.8 else Color("#CFE2DC")
			elif schuim < 17.0 and (x + y) % 2: c = c.lerp(Color("#DCEBE4"), 0.60)
			elif schuim < 30.0: c = c.lerp(Color("#A9C9C9"), 0.28)
			punt(x, y, c)

## De golven komen in vier beeldjes naar je toe: alleen de witte koppen en de lichte rand eronder.
func _golven() -> void:
	if avond: return                                  # het spel kleurt losse dingen 's avonds zelf
	var zwak: WeakRef = weakref(self)
	na_grond(func() -> void: zwak.get_ref()._maak_golven())

func _maak_golven() -> void:
	var bij: Array = []
	var bezet := Water._bezet(self)                   # waar de rots en de toren staan gaat de zee erachter langs
	for k in 4:
		var l := {}
		for y in range(Zee.EINDER + 6, h):
			for x in b:
				if _laag[y * b + x] != WATER or bezet[y * b + x]: continue
				var s := Zee.kop(x, y, k / 4.0)
				if s == 1: l[Vector2i(x, y)] = Color("#F8FAF0")
				elif s == 2: l[Vector2i(x, y)] = Color("#A3C3C6")
		bij.append(l)
	Water.los_ding(self, "golven", bij, 420)

func _schaduwen() -> void:
	for q: Array in [[BEL.x - 9, BEL.y, 22, 7], [170, 258, 92, 14]]:
		for y in range(int(q[1] - q[3]) - 2, int(q[1] + q[3]) + 3):
			for x in range(int(q[0] - q[2]) - 2, int(q[0] + q[2]) + 3):
				if x < 0 or x >= b or _laag[y * b + x] != GROND: continue
				var d := Vector2((x + 0.5 - q[0]) / q[2], (y + 0.5 - q[1]) / q[3]).length() + (Ruis.vlek(x, y * 2.0, 7.0, 3) - 0.5) * 0.25
				if d < 1.0: punt(x, y, Color("#504C70"), 0.40 if d < 0.7 else 0.22)
