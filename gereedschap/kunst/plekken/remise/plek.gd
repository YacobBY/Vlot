# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De remise: de oude houten schuur van de tram, bij nacht. De tram kijkt je aan met twee ronde lampen. Links een werkbank, rechts een ladder en een
## emmer sop, rails de vloer in. Achter de tram zitten de grote deuren; zijn die open, dan valt de ochtend naar binnen.
## `deuren`: 0 dicht, 1 open, 2 open zonder de schaduw van de tram (als hij weggereden is). `tram_binnen`: 0 donker, 1 met licht.
## Lagen: achtermuur, `deuren`, `tram_binnen`, wie er op `bestuurder` staat, de tram (met doorzichtige ruiten), en dan iedereen op de vloer.
## Wat er pas later is (tram_mooi, donker) begint als `niets`: zet_beeld("tram_mooi", "tram_mooi#0") en zet_beeld("tram_oud", "niets").
const M := preload("maten.gd")
const Schuur := preload("schuur.gd")
const Tram := preload("tram.gd")
const Spul := preload("spul.gd")

static func _v(px: float, py: float) -> Array:
	var s := py - M.NUL.y
	var q := (px - M.NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

func gegevens() -> Dictionary:
	var staan := {}
	for q: Array in [["speler", 178, 338, 2], ["maatje", 120, 344, 0], ["bever", 52, 332, 0], ["schildpad", 222, 306, 3], ["voor_tram", 136, 318, 1], ["bestuurder", 135, 195, 0]]:
		staan[q[0]] = _v(q[1], q[2]) + [q[3]]
	return {
		"naam": "De remise", "gebied": "praatum", "binnen": true, "geluid": "binnen",
		"vloer": [[72, 306], [236, 306], [240, 330], [262, 350], [8, 350], [8, 318], [72, 318]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "eigen_zit": ["bever", "schildpad", "voor_tram", "bestuurder"],
		"uitgangen": [
			{"id": "straat", "naar": "praatstraat", "vlak": [0, 312, 40, 48], "loop": _v(24, 336), "richting": "links"},
			{"id": "plein", "naar": "praatplein", "vlak": [230, 312, 40, 48], "loop": _v(240, 342), "richting": "rechts"}],
		"grapjes": [
			{"id": "tram", "ding": "tram_oud", "vlak": [78, 196, 114, 84], "geluid": "krak", "doet": [{"schud": 1}, {"deeltjes": "stof"}, {"beeld": "tram_oud#1", "ms": 700}, {"beeld": "tram_oud#0", "ms": 100}]},
			{"id": "lantaarn", "ding": "lantaarn", "vlak": [202, 60, 42, 48], "geluid": "tik", "doet": [{"beeld": "lantaarn#0", "ms": 200}, {"beeld": "lantaarn#1", "ms": 100}, {"beeld": "lantaarn#0", "ms": 120}, {"beeld": "lantaarn#1", "ms": 100}]},
			{"id": "emmer", "ding": "emmer", "geluid": "plons", "doet": [{"schud": 2}, {"deeltjes": "druppel"}]},
			{"id": "pet", "ding": "pet", "geluid": "zwiep", "doet": [{"schud": 2}, {"deeltjes": "stof"}]},
			{"id": "werkbank", "ding": "werkbank", "vlak": [0, 212, 72, 52], "geluid": "ratel", "doet": [{"schud": 1}, {"deeltjes": "ster"}]},
			{"id": "ladder", "ding": "ladder", "vlak": [232, 130, 38, 120], "geluid": "krak", "doet": [{"schud": 1}, {"deeltjes": "stof"}]}],
		"verstop": [
			{"id": "bij_tram", "x": _v(84, 312)[0], "z": _v(84, 312)[1], "y": 0, "achter": ""},
			{"id": "onder_werkbank", "x": _v(40, 322)[0], "z": _v(40, 322)[1], "y": 0, "achter": ""},
			{"id": "bij_ladder", "x": _v(236, 336)[0], "z": _v(236, 336)[1], "y": 0, "achter": ""},
			{"id": "op_rails", "x": _v(150, 340)[0], "z": _v(150, 340)[1], "y": 0, "achter": ""}],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	var img := Schuur.boven(BOVEN).klaar(func(x: int, y: int) -> float: return minf(Schuur.licht(x, y - BOVEN), 4.9 + 0.5 * clampf((BOVEN - y) / 120.0, 0.0, 1.0)))
	for y in BOVEN: for x in 270: punt(x, y, img.get_pixel(x, y))

func bouw() -> void:
	maat(270, 360, M.NUL)
	var d := Schuur.teken()
	var img := d.klaar(func(x: int, y: int) -> float: return Schuur.licht(x, y))
	for y in h: for x in b: punt(x, y, img.get_pixel(x, y))
	beeldje("niets", "niets")
	_los("deuren", [Spul.deuren_dicht(), Spul.deuren_open(), Spul.deuren_open(false)], {"ver": true})
	_los("tram_binnen", [Tram.binnen(false), Tram.binnen(true)], {"ver": true})
	_los("pet", [Spul.pet()], {"ver": true})
	_los("werkbank", [Spul.werkbank()], {"ver": true})
	_los("ladder", [Spul.ladder()], {"voet": 332})
	_los("tram_oud", [Tram.voor(false, 0), Tram.voor(false, 1)], {"voet": M.TRAM_VOET})
	_los("tram_mooi", [Tram.voor(true, 0), Tram.voor(true, 1)], {"voet": M.TRAM_VOET})
	_los("emmer", [Spul.emmer()], {"voet": 341})
	_los("lantaarn", [Spul.lantaarn(false), Spul.lantaarn(true)], {"voet": 360, "diep": 900})
	dingen[-1].merge({"plaat": "lantaarn#1", "beeld": ["lantaarn#1"]}, true)          # hij staat aan: het is nacht, en er wordt gewerkt
	_los("stof", [0, 1, 2, 3].map(func(k: int) -> Art.Plaat: return Spul.stof(k)), {"voet": 360, "diep": 901, "ms": 480, "rij": [0, 1, 2, 3]})
	_los("donker", [Spul.donker()], {"voet": 360, "diep": 902})
	for q in dingen: if q.id in ["tram_mooi", "donker"]: q.merge({"plaat": "niets", "beeld": ["niets"]}, true)

## Een los ding met zijn platen, die hun hoek in beeldpixels hebben. `voet`: de rij waarop het staat (voor de diepte).
func _los(id_: String, rij_: Array, op := {}) -> void:
	var w := voxel(M.NUL.x, op.get("voet", 240))
	var p := pixel(w.x, w.y)
	var namen: Array = []
	for i in rij_.size():
		var q: Art.Plaat = rij_[i]
		platen["%s#%d" % [id_, i]] = Art.Plaat.new(q.img, q.dx - p.x, q.dy - p.y)
		namen.append("%s#%d" % [id_, i])
	var beeld: Array = op["rij"].map(func(i: int) -> String: return namen[i]) if op.has("rij") else [namen[0]]
	dingen.append({"id": id_, "plaat": namen[0], "x": w.x, "z": w.y, "y": 0, "d": op.get("diep", 0), "ver": op.get("ver", false), "beeld": beeld, "ms": op.get("ms", 300), "lus": beeld.size() > 1})
