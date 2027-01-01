# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/rups.gd"
## VLINDER is Rups, later. Dezelfde groene kop, dezelfde slaperige ogen, dezelfde laarsjes en hetzelfde servet, en nu met vier grote vleugels: geel en oranje, roze van onderen, met een paarse rand.
## Lopen is fladderen, een eindje boven de grond (loopA, loopM, loopB). Moe en hongerig is ze nog steeds.
##   gaapt (A en B)     net als vroeger; haar vleugels rekken mee
##   vliegt (A en B)    hoog in de lucht;  fladder (A en B)  op haar plaats, een eindje boven de grond
## Haar kop, armen, servet en gezicht komen uit rups.gd: verandert daar iets, bak dan ook de vlinder. Alles wat een houding anders maakt staat in FLADDER.

const GEEL := Color("#FBCB5E")
const ORANJE := Color("#F39A48")
const ROZE := Color("#F0907F")
const ROZE_L := Color("#F9BFA4")
const PAARS := Color("#7A5DB0")
const STIPJE := Color("#FFF3D2")

## op: van de vloer; slag: 0 vleugels wijd open, 1 helemaal naar achteren; hef: hoeveel ze omhoog wijzen; been: [vooruit, omhoog] van haar twee laarsjes; de rest is zoals in rups.gd.
const VLIEG := {"op": 0.0, "slag": 0.10, "hef": 0.0, "been": [0.0, 0.0, 0.0, 0.0], "kop": [2.8, 17.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "rol": 0.0, "ver": ARM, "dicht": ARM, "spriet": [1, 6, 4, 10], "blad": 0}
const FLADDER := {
	"knipper": {}, "kijk": {"kop": [3.0, 17.8, -0.4], "draai": -0.26, "scheef": -0.10, "slag": 0.22, "spriet": [0, 7, 2, 12]},
	"praatA": {"kop": [3.1, 17.6, 0.0], "knik": -0.08, "ver": [2.2, 0.0, 3.6, 5.4, 1.4, 5.2], "slag": 0.04},
	"praatB": {"kop": [2.9, 16.8, 0.0], "knik": 0.05, "ver": [2.2, -0.6, 3.6, 5.6, -0.4, 5.0], "slag": 0.16},
	"blijA": {"kop": [2.8, 17.6, 0.5], "scheef": 0.10, "slag": 0.0, "hef": 0.16, "ver": [1.4, 0.4, 4.0, 3.0, 3.4, 5.8], "dicht": [1.4, 0.0, 4.0, 3.0, 2.0, 6.0], "spriet": [2, 6, 5, 10]},
	"blijB": {"op": 1.0, "kop": [2.8, 17.8, -0.5], "scheef": -0.10, "slag": 0.34, "ver": [1.4, 0.0, 4.0, 3.0, 2.0, 6.0], "dicht": [1.4, 0.4, 4.0, 3.0, 3.4, 5.8], "spriet": [1, 7, 3, 12]},
	"juichA": {"op": 8.0, "kop": [2.6, 17.8, 0.0], "knik": -0.14, "slag": 0.0, "hef": 0.30, "ver": [1.0, 2.0, 4.6, 1.6, 7.0, 7.8], "dicht": [1.0, 2.0, 4.6, 1.6, 7.0, 7.8], "been": [1.6, 1.0, -1.4, 0.0], "spriet": [2, 6, 6, 9]},
	"juichB": {"op": 2.0, "kop": [2.8, 17.4, 0.0], "knik": -0.10, "slag": 0.10, "hef": -0.10, "ver": [1.2, 1.4, 4.8, 2.0, 5.0, 8.4], "dicht": [1.2, 1.4, 4.8, 2.0, 5.0, 8.4], "spriet": [2, 6, 5, 10]},
	"schrikA": {"op": 6.0, "kop": [1.8, 18.4, 0.0], "knik": -0.14, "slag": 0.0, "hef": 0.44, "ver": [1.6, 0.6, 4.2, 3.0, 4.0, 5.6], "dicht": [1.6, 0.6, 4.2, 3.0, 4.0, 5.6], "been": [1.8, 1.0, 0.4, 0.4], "spriet": [1, 8, 1, 14]},
	"schrikB": {"op": 0.4, "kop": [1.8, 17.0, 0.0], "knik": -0.08, "slag": 0.80, "ver": [2.6, 0.0, 3.0, 4.6, 1.6, 2.0], "dicht": [2.6, 0.0, 3.0, 4.6, 1.6, 2.0], "spriet": [1, 8, 2, 13]},
	"sip": {"kop": [4.4, 14.4, 0.0], "knik": 0.20, "slag": 0.58, "hef": -0.34, "ver": [1.0, -2.2, 2.6, 2.0, -3.6, 2.4], "dicht": [1.0, -2.2, 2.6, 2.0, -3.6, 2.4], "spriet": [5, 3, 9, -3]},
	"wijs": {"draai": -0.10, "slag": 0.14, "ver": [2.4, 0.2, 4.2, 4.6, 1.4, 9.4]},
	"wuifA": {"scheef": 0.07, "ver": [1.2, 1.2, 4.8, 1.8, 7.0, 7.0]}, "wuifB": {"scheef": 0.03, "slag": 0.20, "ver": [1.2, 1.0, 5.0, 2.0, 5.4, 9.4]},
	"zit": {"op": -3.4, "slag": 0.40, "been": [4.6, 3.4, 4.6, 3.4]},
	"loopA": {"op": 5.0, "slag": 0.0, "hef": 0.34, "knik": 0.05, "been": [-1.2, 0.0, 0.4, 0.4]}, "loopM": {"op": 6.2, "slag": 0.14, "hef": 0.04, "knik": 0.05, "been": [-0.8, 0.2, 0.0, 0.2]}, "loopB": {"op": 7.2, "slag": 0.30, "hef": -0.36, "knik": 0.05, "been": [-1.8, 0.6, -0.8, 0.8]},
	"vliegtA": {"op": 15.0, "slag": 0.0, "hef": 0.40, "knik": 0.05, "been": [-2.0, 0.6, -0.6, 0.6]}, "vliegtB": {"op": 17.6, "slag": 0.30, "hef": -0.40, "knik": 0.05, "been": [-2.4, 1.0, -1.6, 1.0]},
	"hap1": {"knik": 0.06, "ver": [2.6, -0.8, 4.2, 7.0, -0.4, 3.6], "dicht": [2.6, -0.8, 4.2, 7.0, -0.4, 3.6], "blad": 1}, "hap2": {"kop": [3.0, 17.2, 0.0], "knik": 0.02, "slag": 0.18, "ver": [2.6, -0.2, 4.2, 6.8, 0.6, 3.6], "dicht": [2.6, -0.2, 4.2, 6.8, 0.6, 3.6], "blad": 2},
	"slaaptA": {"op": -4.0, "kop": [3.6, 14.6, 0.8], "knik": 0.16, "scheef": 0.18, "slag": 0.52, "hef": -0.46, "been": [4.6, 4.0, 4.6, 4.0], "spriet": [5, 3, 9, -2]}, "slaaptB": {"op": -3.7, "kop": [3.6, 14.8, 0.8], "knik": 0.13, "scheef": 0.18, "slag": 0.48, "hef": -0.42, "been": [4.6, 3.7, 4.6, 3.7], "spriet": [5, 3, 9, -1]},
	"gaaptA": {"kop": [2.4, 17.6, 0.0], "knik": -0.16, "slag": 0.50, "ver": [3.0, 0.6, 3.6, 6.6, 3.4, 2.2], "spriet": [4, 5, 9, 5]},
	"gaaptB": {"kop": [1.6, 18.2, 0.0], "knik": -0.30, "slag": 0.0, "hef": 0.24, "ver": [1.0, 1.4, 4.8, 1.4, 4.6, 9.0], "dicht": [1.0, 1.4, 4.8, 1.4, 4.6, 9.0], "spriet": [5, 4, 10, 1]},
}

func gegevens() -> Dictionary:
	return super().merged({"loop": [0.9, 0.0, 0.0], "ook": {"vliegt": "vliegtA", "fladder": "loopA", "fladderA": "loopA", "fladderB": "loopB"}.merged(ZIT_OOK),
		"eigen": {"gaaptA": {"oog": 3, "mond": 3}, "gaaptB": {"oog": 3, "mond": 1}, "vliegtA": {}, "vliegtB": {}}.merged(ZITTEND)}, true)

func _begin(naam: String) -> Dictionary:
	var s := _stand_van(naam, VLIEG, FLADDER)
	if achter and naam in ["wijs", "wuifA", "wuifB", "praatA", "praatB", "blijA", "blijB", "gaaptA"]: s.merge({"ver": s["dicht"], "dicht": s["ver"]}, true)
	return s

func model() -> void:
	var s := doet
	var naar: float = 0.62 if not achter else -0.46
	var t := _stelsel(Vector3(-0.6, s["op"], 0), 0.0, naar, s["rol"])
	_T = t
	for kant: float in [-1.0, 1.0]: _vleugels(t, kant, s)
	_T = t
	_bol(Vector3(0.6, 11.0, 0), Vector3(3.5, 3.7, 3.9), GROEN[0], "ring0")                      # haar lijf is kort geworden: drie ringetjes, en een staartje
	_kleur(Vector3(4.2, 10.0, 0), Vector3(2.6, 5, 3.0), C["l"], "ring0")
	_bol(Vector3(-0.2, 6.8, 0), Vector3(3.5, 3.1, 3.8), GROEN[1], "ring1")
	_kleur(Vector3(3.6, 6.4, 0), Vector3(2.6, 5, 2.8), C["l"], "ring1")
	_bol(Vector3(-1.8, 4.0, 0), Vector3(3.0, 2.5, 3.1), GROEN[0], "ring2")
	_bol(Vector3(-4.2, 2.9, 0), Vector3(2.3, 1.8, 2.2), GROEN[1], "ring3")
	var b: Array = s["been"]
	for kant: float in [-1.0, 1.0]:
		var i := 0 if kant < 0.0 else 2
		var voet := Vector3(1.0 + b[i], 0.9 + b[i + 1], kant * 2.5)
		_staf(Vector3(0.0, 4.6, kant * 1.8), voet, 1.05, 1.0, GROEN[0], "been%d" % kant)
		_bol(voet + Vector3(0.7, 0, 0), Vector3(1.9, 1.15, 1.45), LAARS, "been%d" % kant, 0.3)
	var hals := Vector3(0.6, 12.2, 0)
	_armen(Transform3D(Basis.IDENTITY, hals), s)
	var k: Array = s["kop"]
	var kop := Vector3(k[0] - 0.4, k[1], k[2] * (1.0 if not achter else -1.0))
	_servet(t * Transform3D(Basis.IDENTITY, hals.lerp(kop, 0.22)))
	_kop(t * _stelsel(kop, s["knik"], s["draai"] * (1.0 if not achter else -1.0), s["scheef"] * (1.0 if not achter else -1.0)), s)
	_T = t
	_wijs("rug", Vector3(-3.0, 14.0, 0))
	_T = Transform3D.IDENTITY
	_ruim.assign([Vector3(0, 48, 0), Vector3(-18, 0, 18), Vector3(18, 0, -18), Vector3(13, 0, 13)])

## Twee vleugels aan een kant. De bovenste is geel, met oranje en een paarse punt met stippen; de onderste is roze.
func _vleugels(t: Transform3D, kant: float, s: Dictionary) -> void:
	var a := lerpf(0.16, 1.42, float(s["slag"]))
	var uit := Vector3(-sin(a), 0, cos(a) * kant)
	var hef: float = s["hef"]
	for onder in [1, 0]:
		var op := hef + (0.66 if onder == 0 else -0.52)
		var langs := (uit * cos(op) + Vector3.UP * sin(op)).normalized()
		var dwars := (Vector3.UP * cos(op) - uit * sin(op)).normalized()
		var van := Vector3(-2.4, 11.0 if onder == 0 else 9.6, kant * 1.2)
		var r := Vector3(8.4, 5.4, 0.8) if onder == 0 else Vector3(6.2, 4.6, 0.8)
		var g := "vleugel%d%d" % [onder, kant]
		var m := van + langs * (r.x + 0.4)
		_T = t
		_blad(m, langs, dwars, r, GEEL if onder == 0 else ROZE_L, g)
		if onder == 0: _blad(m + langs * 3.6 + dwars * 2.0, langs, dwars, Vector3(5.0, 4.4, 0.8), PAARS, g, 1.5)
		_T = t * Transform3D(_vlak(langs, dwars), m)
		var mid: Color = ORANJE if onder == 0 else ROZE
		_patroon(g, func(l: Vector3, k: Color) -> Color:
			var q := Vector2(l.x / r.x, l.y / r.y)
			var straal := q.length()
			if straal > 0.80:                                                               # de rand, met een rijtje stippen
				return STIPJE if straal < 1.02 and straal > 0.84 and fposmod(q.angle() * 2.1 + 0.3, 1.0) < 0.36 and q.x > 0.1 else PAARS
			return k if Vector2((l.x + 2.0) / r.x, l.y / r.y).length() < 0.44 else mid)
