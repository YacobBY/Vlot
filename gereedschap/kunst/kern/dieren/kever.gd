# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/_beestje.gd"
## KEVER, verhuizer: een vliegend hert. Breed, sterk en diepblauw, met een groot bruin gewei, een touw over zijn schouder, een riem om en werkhandschoenen aan. Wat hij sjouwt is altijd veel te groot voor hem.
##   sjouwt (A en B)    zijn grapje: hij draagt een hele kast op zijn rug, met alles er nog op, en de plant wiebelt mee
##   kever@kast         voor het spel een eigen dier, in hetzelfde vel: hij loopt, praat, knippert, kijkt, schrikt en moppert met de kast op zijn rug
##   tilt (A en B)      door zijn knieen, en HUP
## Alles wat een houding anders maakt staat in DOE. Maten: 1 maat is hier 0,93 kunstpixel, en recht opzij 1,3.

const BLAUW := Color("#3F74C4")
const BLAUW_L := Color("#7FB4EC")
const GROENIG := Color("#4FB3B8")
const WANT := Color("#F0DBB2")
const GEWEI := Color("#9A5A3E")
const GEWEI_L := Color("#E3AC6C")
const RIEM := Color("#A8693A")
const GESP := Color("#F7CC58")
const TOUW := Color("#E6C48C")
const TOUW_D := Color("#B5854E")
const LAARS := Color("#8A5A3C")
const KAST := Color("#D99A5B")
const KAST_L := Color("#EBB878")
const KAST_D := Color("#9A6238")
const KNOP := Color("#FBEBC8")
const POT := Color("#E5765E")
const PLANT := Color("#5FB36A")
const KLOKJE := Color("#F7DC8A")
const BROOD := Color("#E3AE6A")

const ARM := [1.2, -2.4, 3.8, 3.2, -4.6, 3.0]
const DRAAG := [0.6, 2.4, 4.2, -1.0, 7.4, 4.2]
## op: van de vloer; laag: hij zakt door zijn knieen; helt: voorover; rol: opzij; draai: erbij; kop: [vooruit, omhoog, opzij] vanaf rust; knik en scheef van zijn kop; ver en dicht: zijn armen [elleboog x y z, hand x y z];
## stap: 1 en 2 is een pas, 3 ertussenin, 4 hij zit; open: zijn schild gaat open; kast: [vooruit, omhoog, scheef, voorover] of leeg; zweet: druppeltjes; brood: hij eet een boterham; gewei: hoe wijd zijn gewei open staat.
const STIL := {"op": 0.0, "laag": 0.0, "helt": 0.0, "rol": 0.0, "draai": 0.0, "kop": [0.0, 0.0, 0.0], "knik": 0.0, "scheef": 0.0, "ver": ARM, "dicht": ARM, "stap": 0, "open": 0.0, "kast": [], "zweet": 0, "brood": 0, "gewei": 0.0, "slaap": 0}
const DOE := {
	"kijk": {"draai": -0.24, "scheef": -0.09, "kop": [0.2, 0.6, -0.5]},
	"praatA": {"kop": [0.3, 0.5, 0.0], "knik": -0.08, "ver": [2.4, -0.4, 4.6, 6.2, 1.2, 5.4]},
	"praatB": {"kop": [0.2, -0.2, 0.0], "knik": 0.04, "ver": [2.4, -1.2, 4.6, 6.4, -0.8, 5.0]},
	"blijA": {"rol": 0.06, "scheef": 0.07, "kop": [0.0, 0.5, 0.3], "ver": [1.0, 0.6, 5.2, 1.6, 4.4, 6.6], "dicht": [1.2, -1.6, 4.6, 2.4, -2.0, 6.4]},
	"blijB": {"op": 0.9, "rol": -0.06, "scheef": -0.07, "kop": [0.0, 0.8, -0.3], "ver": [1.2, -1.6, 4.6, 2.4, -2.0, 6.4], "dicht": [1.0, 0.6, 5.2, 1.6, 4.4, 6.6]},
	"juichA": {"op": 5.0, "knik": -0.14, "kop": [0.0, 0.8, 0.0], "ver": [0.6, 2.4, 5.4, 0.8, 9.4, 6.6], "dicht": [0.6, 2.4, 5.4, 0.8, 9.4, 6.6], "open": 0.7, "gewei": 1.2},
	"juichB": {"laag": 0.5, "knik": -0.10, "ver": [0.8, 1.6, 5.8, 1.4, 7.4, 8.2], "dicht": [0.8, 1.6, 5.8, 1.4, 7.4, 8.2], "gewei": 0.6},
	"schrikA": {"op": 4.0, "helt": -0.10, "kop": [-0.6, 1.0, 0.0], "ver": [1.4, 0.4, 5.0, 3.0, 4.2, 7.0], "dicht": [1.4, 0.4, 5.0, 3.0, 4.2, 7.0], "open": 0.35, "gewei": 2.0},
	"schrikB": {"laag": 0.4, "helt": -0.08, "kop": [-0.8, 0.0, 0.0], "ver": [2.8, -0.8, 3.6, 5.4, 1.4, 2.2], "dicht": [2.8, -0.8, 3.6, 5.4, 1.4, 2.2], "gewei": -0.8},
	"sip": {"laag": 1.0, "helt": 0.14, "kop": [0.8, -1.4, 0.0], "knik": 0.18, "ver": [0.6, -3.2, 2.8, 1.4, -5.4, 2.4], "dicht": [0.6, -3.2, 2.8, 1.4, -5.4, 2.4], "gewei": -1.0},
	"wijs": {"rol": -0.04, "scheef": -0.05, "ver": [1.6, -0.2, 5.6, 2.4, 0.2, 12.6]},
	"wuifA": {"rol": 0.04, "scheef": 0.05, "ver": [0.6, 1.8, 5.4, 1.2, 8.6, 6.0]}, "wuifB": {"rol": 0.02, "scheef": 0.02, "ver": [0.6, 1.6, 5.6, 1.2, 7.6, 9.6]},
	"zit": {"laag": 2.6, "helt": -0.06, "stap": 4, "ver": [2.2, -2.6, 3.6, 5.0, -2.6, 2.6], "dicht": [2.2, -2.6, 3.6, 5.0, -2.6, 2.6]},
	"loopA": {"stap": 1, "rol": 0.06, "ver": [-0.4, -2.6, 3.8, -1.4, -4.6, 3.6], "dicht": [2.2, -2.0, 3.8, 5.0, -3.2, 3.4]},
	"loopM": {"stap": 3, "laag": -0.7},
	"loopB": {"stap": 2, "rol": -0.06, "ver": [2.2, -2.0, 3.8, 5.0, -3.2, 3.4], "dicht": [-0.4, -2.6, 3.8, -1.4, -4.6, 3.6]},
	"hap1": {"ver": [3.0, -1.2, 3.8, 6.8, 0.4, 2.2], "dicht": [3.0, -1.2, 3.8, 6.8, 0.4, 2.2], "brood": 1, "knik": 0.06},
	"hap2": {"ver": [3.0, -0.6, 3.8, 6.6, 1.8, 2.0], "dicht": [3.0, -0.6, 3.8, 6.6, 1.8, 2.0], "brood": 2, "knik": -0.02, "kop": [0.1, 0.3, 0.0]},
	"slaaptA": {"laag": 3.0, "helt": 0.08, "stap": 4, "kop": [1.4, -2.0, 0.8], "knik": 0.10, "scheef": 0.16, "ver": [1.8, -3.0, 3.6, 4.4, -3.8, 2.4], "dicht": [1.8, -3.0, 3.6, 4.4, -3.8, 2.4], "gewei": -0.6, "slaap": 1},
	"slaaptB": {"laag": 2.6, "helt": 0.07, "stap": 4, "kop": [1.4, -1.8, 0.8], "knik": 0.08, "scheef": 0.16, "ver": [1.8, -3.0, 3.6, 4.4, -3.8, 2.4], "dicht": [1.8, -3.0, 3.6, 4.4, -3.8, 2.4], "gewei": -0.6, "slaap": 1},
	"tiltA": {"laag": 2.8, "helt": 0.16, "kop": [0.4, -0.4, 0.0], "ver": [1.6, -2.0, 5.4, 4.6, -3.6, 7.0], "dicht": [1.6, -2.0, 5.4, 4.6, -3.6, 7.0]},
	"tiltB": {"laag": -0.8, "helt": -0.06, "kop": [0.0, 0.4, 0.0], "knik": -0.06, "ver": [0.6, 2.4, 5.6, 0.0, 9.6, 6.4], "dicht": [0.6, 2.4, 5.6, 0.0, 9.6, 6.4], "zweet": 1},
	"sjouwtA": {"stap": 1, "laag": 0.9, "helt": 0.20, "rol": 0.05, "kop": [0.8, -0.6, 0.0], "ver": DRAAG, "dicht": DRAAG, "kast": [0.0, 0.0, 0.07, 0.0], "zweet": 1},
	"kast_loopM": {"stap": 3, "laag": 0.3, "helt": 0.18, "kop": [0.8, -0.4, 0.0], "ver": DRAAG, "dicht": DRAAG, "kast": [0.0, 0.5, 0.0, 0.0]},
	"sjouwtB": {"stap": 2, "laag": 0.9, "helt": 0.20, "rol": -0.05, "kop": [0.8, -0.6, 0.0], "ver": DRAAG, "dicht": DRAAG, "kast": [0.0, 0.0, -0.07, 0.0], "zweet": 2},
	"kast_rust": {"laag": 0.9, "helt": 0.16, "kop": [0.8, -0.4, 0.0], "ver": DRAAG, "dicht": DRAAG, "kast": [0.0, 0.0, 0.0, 0.0]},
	"kast_kijk": {"laag": 0.9, "helt": 0.16, "draai": -0.20, "kop": [0.8, 0.0, -0.5], "scheef": -0.09, "ver": DRAAG, "dicht": DRAAG, "kast": [0.0, 0.0, 0.0, 0.0]},
	"kast_praatA": {"laag": 0.7, "helt": 0.15, "kop": [0.9, 0.1, 0.0], "knik": -0.08, "ver": DRAAG, "dicht": DRAAG, "kast": [0.0, 0.2, 0.02, 0.0]},
	"kast_praatB": {"laag": 0.9, "helt": 0.16, "kop": [0.8, -0.6, 0.0], "knik": 0.04, "ver": DRAAG, "dicht": DRAAG, "kast": [0.0, 0.0, 0.0, 0.0]},
	"kast_blij": {"laag": 0.4, "helt": 0.14, "kop": [0.8, 0.3, 0.3], "scheef": 0.07, "rol": 0.04, "ver": DRAAG, "dicht": DRAAG, "kast": [0.0, 0.6, 0.05, 0.0]},
	"kast_schrik": {"laag": 1.2, "helt": 0.06, "kop": [0.2, 0.4, 0.0], "ver": DRAAG, "dicht": DRAAG, "kast": [-0.6, 0.8, -0.14, -0.06], "zweet": 2, "gewei": 1.2},
	"kast_sip": {"laag": 2.4, "helt": 0.24, "kop": [1.0, -1.4, 0.0], "knik": 0.16, "ver": DRAAG, "dicht": DRAAG, "kast": [0.0, 0.0, 0.04, 0.0], "zweet": 1},
	"kast_zet": {"stap": 4, "laag": 2.6, "helt": 0.0, "kop": [0.2, 0.2, 0.0], "ver": [2.2, -2.6, 3.6, 5.0, -2.6, 2.6], "dicht": [0.6, 2.0, 5.0, 2.4, 6.4, 3.8], "kast": [-6.4, -9.0, 0.0, 0.0], "zweet": 1},
}

func _init(_pak := "") -> void:
	groot = 0.62
	super()

func gegevens() -> Dictionary:
	var k := "kever@kast/"
	return {
		"kleuren": {"b": BLAUW, "d": Color("#2C4B86"), "e": Color("#F2A29A"), "l": Color("#E7F1FB"), "t": Color("#34599E")},
		"loop": [1.0, 0.30, 1.0],                     # zware, korte passen
		"staat": "twee",
		"plek": "praatstraat",
		"eigen": {
			"sjouwtA": {"mond": 0}, "kast_loopM": {"mond": 0}, "sjouwtB": {"mond": 2}, "tiltA": {"oog": -1}, "tiltB": {"mond": 3},
			"kast_rust": {}, "kast_knipper": {"oog": 3}, "kast_kijk": {}, "kast_praatA": {"mond": 3}, "kast_praatB": {}, "kast_blij": {"oog": 1, "mond": 1}, "kast_schrik": {"oog": 4, "mond": 3}, "kast_sip": {"oog": 2, "mond": 2}, "kast_zet": {"mond": 1},
		}.merged(ZITTEND),
		"ook": {
			k + "rust": "kast_rust", k + "knipper": "kast_knipper", k + "kijk": "kast_kijk", k + "praatA": "kast_praatA", k + "praatB": "kast_praatB", k + "blijA": "kast_blij", k + "blijB": "kast_rust", k + "juichA": "kast_blij", k + "juichB": "kast_praatA",
			k + "schrikA": "kast_schrik", k + "schrikB": "kast_schrik", k + "sip": "kast_sip", k + "zit": "kast_zet", k + "loopA": "sjouwtA", k + "loopM": "kast_loopM", k + "loopB": "sjouwtB", "sjouwt": "kast_rust",
			"sjouw": "kast_rust", "sjouwA": "sjouwtA", "sjouwM": "kast_loopM", "sjouwB": "sjouwtB", "draagt": "kast_rust", "draagtA": "sjouwtA", "draagtM": "kast_loopM", "draagtB": "sjouwtB",
		}.merged(ZIT_OOK),
	}

func _begin(naam: String) -> Dictionary: return _stand_van("kast_rust" if naam == "kast_knipper" else naam, STIL, DOE)

func model() -> void:
	var s := doet
	var draai: float = (0.64 + s["draai"]) if not achter else (-0.50 - s["draai"])
	var kant := 1.0 if not achter else -1.0                                                # van achteren doet hij het gebaar aan dezelfde kant van het beeld
	var t := _stelsel(Vector3(0, s["op"] - s["laag"], 0), s["helt"], draai, s["rol"] * kant)
	var vloer := Transform3D(Basis(Vector3.UP, -draai), Vector3.ZERO)
	_T = t
	# een brede borst met een lichte buik, en een riem met een gesp
	_bol(Vector3(1.0, 6.8, 0), Vector3(4.6, 5.0, 6.2), C["t"], "buik")
	_bol(Vector3(1.6, 10.0, 0), Vector3(4.4, 4.2, 6.6), C["t"], "buik", 2.0)
	_kleur(Vector3(5.6, 8.8, 0), Vector3(2.6, 3.6, 4.0), C["l"], "buik")
	_kleur(Vector3(1.0, 4.6, 0), Vector3(12, 0.95, 12), RIEM, "buik")
	_wijs("gesp", Vector3(5.4, 4.6, 0))
	_schild(t, s)
	for zij: float in [-1.0, 1.0]: _been(t, vloer, zij, s, kant)
	for zij: float in [-1.0, 1.0]: _arm(t, zij, s["dicht"] if zij * kant > 0.0 else s["ver"])
	var k: Array = s["kop"]
	_kop(t * _stelsel(Vector3(3.8 + k[0], 15.4 + k[1], k[2] * kant), s["knik"] - float(s["helt"]) * 0.6, 0.0, s["scheef"] * kant), s)
	if not (s["kast"] as Array).is_empty(): _kast(vloer, s, kant)
	elif int(s["slaap"]) == 0: _rol_touw(t, kant)
	_T = t
	if int(s["brood"]) > 0:
		var bh := 9.6 if s["brood"] == 1 else 11.0
		_doos(Vector3(10.6, bh, 0), Vector3(1.0, 2.2, 3.0), BROOD.darkened(0.25), "brood", 0.8)
		_kleur(Vector3(11.6, bh + 0.1, 0), Vector3(1.0, 1.5, 2.3), Color("#FFF0C8"), "brood")
	_T = Transform3D.IDENTITY
	_ruim.assign([Vector3(0, 52, 0), Vector3(-14, 0, 14), Vector3(14, 0, -14), Vector3(13, 0, 13)])

## Zijn glanzende schild: twee helften met een naad, en een streep licht.
func _schild(t: Transform3D, s: Dictionary) -> void:
	var open_: float = s["open"]
	_T = t
	_wijs("rug", Vector3(-4.0, 17.4, 0))
	if open_ <= 0.0:
		_T = t * Transform3D(Basis(Vector3.BACK, 0.42), Vector3(-2.8, 9.2, 0))
		_bol(Vector3.ZERO, Vector3(8.0, 7.0, 10.2), BLAUW, "schild")
		var naad: Color = C["d"]                                                              # niet C zelf: een lambda die het dier vasthoudt laat Godot bij het afsluiten klagen, en dan mislukt het bakken
		_patroon("schild", func(l: Vector3, k: Color) -> Color:
			if absf(l.z) < 0.42: return naad
			if l.x > 3.9 and l.x < 4.9: return naad                                           # de naad van zijn nekschild
			var bol := absf(l.z) * 0.9 + l.x * 0.35
			return GROENIG if bol > 3.4 and bol < 5.0 and l.x < 3.6 and l.y > 0.4 else k)
		return
	for zij: float in [-1.0, 1.0]:
		_T = t * Transform3D(Basis(Vector3.UP, zij * (0.5 + open_ * 0.4)) * Basis(Vector3.RIGHT, zij * open_ * 0.3), Vector3(0.6, 11.4, zij * (3.0 + open_ * 1.4)))
		_bol(Vector3(-5.8, -0.6, zij * 1.2), Vector3(6.8, 5.4, 4.2), BLAUW, "schild%d" % zij)
		_kleur(Vector3(-5.8, 3.6, zij * 3.0), Vector3(5.0, 1.8, 1.4), GROENIG, "schild%d" % zij)
		_T = t
		_blad(Vector3(-5.2, 6.6, zij * (5.6 + open_ * 1.6)), Vector3(-0.75, -0.1, 0.8 * zij), Vector3(0.3, 1.0, 0), Vector3(6.8, 3.0, 0.7), Color("#D5EBF4"), "vleugel%d" % zij)

func _been(t: Transform3D, vloer: Transform3D, zij: float, s: Dictionary, kant: float) -> void:
	var stap: int = s["stap"]
	var m := Vector3(1.0, 0.0, zij * 3.6)
	var mee := (zij * kant > 0.0) == (stap == 1)
	if stap in [1, 2]:
		m.x += 3.0 if mee else -2.4
		if mee: m.y += 1.0
	elif stap == 3 and zij * kant > 0.0: m.y += 1.4
	elif stap == 4: m.x += 5.4; m.z += zij * 0.8                                            # hij zit
	var g := "been%d" % zij
	_T = Transform3D.IDENTITY
	var h := t * Vector3(0.6, 4.0, zij * 3.2)
	var e := vloer * (m + Vector3(0, 1.3 + s["op"] * 0.8, 0))
	_staf(h, e, 1.7, 1.5, C["t"], g)
	_bol(e + vloer.basis * Vector3(0.9, -0.1, 0), Vector3(2.7, 1.5, 2.0), LAARS, g, 0.3)

func _arm(t: Transform3D, zij: float, a: Array) -> void:
	_T = t
	var van := Vector3(2.0, 11.0, zij * 5.6)
	var e := van + _v(a, 0, zij)
	var h := van + _v(a, 3, zij)
	var g := "arm%d" % zij
	_staf(van, e, 1.9, 1.6, C["t"], g)
	_staf(e, h, 1.6, 1.4, C["t"], g, 0.4)
	_bol(h, Vector3.ONE * 2.0, WANT, g, 0.2)                                                # werkhandschoenen

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var b: Color = C["b"]
	_bol(Vector3.ZERO, Vector3(5.4, 5.0, 6.9), b, "kop")
	_bol(Vector3(1.0, -1.4, 0), Vector3(5.0, 4.2, 6.9), b, "kop", 1.5)
	_kleur(Vector3(6.4, -3.2, 0), Vector3(3.4, 2.5, 4.6), BLAUW_L, "kop")                       # een lichte plek om zijn mond
	_wijs("oog", Vector3(4.9, 0.6, 3.5))
	_wijs("oog_ver", Vector3(4.9, 0.6, -3.5))
	_wijs("bek", Vector3(6.1, -2.9, 0))
	_wijs("wang", Vector3(4.6, -2.0, 5.4))
	_wijs("wang_ver", Vector3(4.8, -2.0, -5.2))
	# zijn gewei: twee kromme kaken die omhoog staan, met een tand aan de binnenkant
	var w: float = s["gewei"]
	for zij: float in [-1.0, 1.0]:
		var g := "gewei%d" % zij
		var v0 := Vector3(0.8, 3.6, zij * 3.8)
		var v1 := Vector3(0.8, 8.0, zij * (7.4 + w))
		var v2 := Vector3(1.2, 12.6, zij * (7.6 + w * 1.4))
		var v3 := Vector3(1.8, 16.2, zij * (4.2 + w * 1.6))
		_staf(v0, v1, 2.0, 1.55, GEWEI, g)
		_staf(v1, v2, 1.55, 1.30, GEWEI, g, 0.5)
		_staf(v2, v3, 1.30, 0.55, GEWEI, g, 0.5)
		var tand := v1.lerp(v2, 0.50)
		_staf(tand, tand + Vector3(0.3, 0.9, zij * -4.2), 1.25, 0.6, GEWEI, g, 0.3)
		_kleur(v3 + Vector3(0, 0.4, zij * -0.6), Vector3.ONE * 2.0, GEWEI_L, g)
		_draad([Vector3(3.0, 1.4, zij * 6.6), Vector3(4.6, 1.8, zij * 9.4), Vector3(5.0, 4.6, zij * 10.8)], C["d"], GEWEI_L)      # zijn korte voelsprieten
	if int(s["zweet"]) > 0 and not achter:
		_T = t
		_plakker(Vector3(1.0, 3.0, -9.6), ["w.", "ww", "bb"] if s["zweet"] == 1 else [".w", "ww", "bb"], {"w": Color("#CFEBFA"), "b": Color("#7FB9E4")}, Vector2i.ZERO, true)
		_plakker(Vector3(1.0, 1.0 if s["zweet"] == 1 else 5.0, 9.8), [".w", "ww", "bb"], {"w": Color("#CFEBFA"), "b": Color("#7FB9E4")}, Vector2i.ZERO, true)

## Een touw schuin over zijn borst: daar bindt hij alles mee vast.
func _rol_touw(t: Transform3D, kant: float) -> void:
	_T = t
	var l := [Vector3(1.0, 14.0, 5.6), Vector3(4.8, 11.6, 4.4), Vector3(6.6, 8.4, 1.2), Vector3(6.2, 5.8, -2.4), Vector3(3.0, 4.4, -6.2)] if not achter else [Vector3(0.0, 15.0, 5.0), Vector3(-7.0, 17.0, 3.6), Vector3(-10.4, 12.6, 0.6), Vector3(-10.0, 7.0, -3.6), Vector3(-6.0, 4.4, -7.6)]
	for i in 4:
		for j in 3:
			var p0: Vector3 = (l[i] as Vector3).lerp(l[i + 1], j / 3.0)
			var p1: Vector3 = (l[i] as Vector3).lerp(l[i + 1], (j + 1) / 3.0)
			_staf(p0 * Vector3(1, 1, kant), p1 * Vector3(1, 1, kant), 0.85, 0.85, TOUW if (i * 3 + j) % 2 == 0 else TOUW_D, "touw")

## De kast op zijn rug: twee deurtjes, een la, en bovenop een plant en een klokje die er nog gewoon op staan.
func _kast(vloer: Transform3D, s: Dictionary, kant: float) -> void:
	var q: Array = s["kast"]
	_T = vloer * Transform3D(Basis(Vector3.RIGHT, float(q[2]) * kant) * Basis(Vector3.BACK, -0.10 - float(q[3])), Vector3(-5.2 + q[0], 19.0 + q[1] - s["laag"] * 0.6, 0))
	var wieg: float = float(q[2])
	_doos(Vector3(0, 9.0, 0), Vector3(4.6, 9.4, 9.6), KAST, "kast", 0.7)
	_doos(Vector3(0, 18.6, 0), Vector3(5.4, 0.9, 10.6), KAST_L, "blad", 0.5)
	_doos(Vector3(0, 0.0, 0), Vector3(5.2, 0.9, 10.2), KAST_D, "voet", 0.5)
	_patroon("kast", func(l: Vector3, k: Color) -> Color:
		if l.x < 3.6 or l.y < 0.8 or l.y > 17.8 or absf(l.z) > 9.0: return k
		if l.y < 5.6: return KAST_D if (l.y > 4.8 or l.y < 1.6 or absf(l.z) > 8.2) else (KNOP if absf(l.z) < 0.9 and absf(l.y - 3.3) < 0.9 else KAST_L)
		if absf(l.z) < 0.5 or l.y < 6.4 or l.y > 17.0 or absf(l.z) > 8.2: return KAST_D
		if absf(absf(l.z) - 1.7) < 0.7 and absf(l.y - 11.0) < 0.9: return KNOP
		return KAST_L if absf(l.z) > 3.2 and absf(l.z) < 6.8 and l.y > 8.4 and l.y < 15.0 else KAST)
	# de plant
	_bus(Vector3(0.6, 21.4, 5.0 * kant), 2.0, 1.9, 2.7, POT, "pot", 0.5)
	for w: Array in [[0.0, 7.0, 0.0], [0.4, 5.6, 3.2], [0.2, 5.8, -3.0], [2.4, 4.8, 1.2], [-1.8, 5.2, -1.0]]: _blad(Vector3(0.6 + w[0] * 0.6, 23.0 + w[1] * 0.46, 5.0 * kant + w[2] * 0.6 - wieg * 12.0), Vector3(w[0], w[1], w[2] - wieg * 18.0), Vector3(1, 0, 0.3), Vector3(3.2, 1.5, 0.8), PLANT, "plant", 0.0)
	# het klokje
	_doos(Vector3(0.6, 22.2, -4.4 * kant), Vector3(1.6, 2.8, 3.2), KAST_D, "klok", 1.2)
	_kleur(Vector3(2.4, 22.4, -4.4 * kant), Vector3(1.2, 1.9, 2.1), Color("#FFFDF2"), "klok")
	_wijs("klok", Vector3(2.6, 22.4, -4.4 * kant))
	_wijs("rug", Vector3(0, 20.0, 0))
	# twee touwen eromheen
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

const OOG := {                                 ## [dichtbij, ver]
	0: [[".wwww.", "wwXXww", "wXXoXw", "wXXXXw", "wwXXww", ".wwww."], [".www.", "wXXww", "wXoXw", "wXXXw", "wXXww", ".www."]],
	-1: [["......", ".wwww.", "wwwwww", "wXXoXw", "wXXXXw", ".wXXw."], [".....", ".www.", "wwwww", "wXoXw", "wXXXw", ".XXw."]],
	1: [["......", ".LLLL.", "LL..LL", "L....L", "......", "......"], [".....", ".LLL.", "LL.LL", "L...L", ".....", "....."]],
	2: [["......", "dddddd", "wXXoXw", "wXXXXw", "wwXXww", ".wwww."], [".....", "ddddd", "wXoXw", "wXXXw", "wXXww", ".www."]],
	3: [["......", "......", "......", "L....L", "LLLLLL", ".LLLL."], [".....", ".....", ".....", "L...L", "LLLLL", ".LLL."]],
	4: [[".wwww.", "wwwwww", "wwXXww", "wwXXww", "wwwwww", ".wwww."], [".www.", "wwwww", "wwXww", "wwXww", "wwwww", ".www."]],
}
const MOND_RIJ := {0: ["l....l", ".llll."], 1: ["mmmmmm", ".mttm.", "..mm.."], 2: [".lll.", "l...l"], 3: [".mmm.", "mMMMm", ".mtm."]}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var b: Color = C["b"]
	var K := {"X": Color("#22283F"), "o": Color.WHITE, "w": Color("#FFFDF6"), "L": Color("#16213F"), "d": b.darkened(0.24), "r": C["e"], "l": Color("#3A4C7C"), "m": Color("#7A2C44"), "M": Color("#5E2036"), "t": TONG, "g": GESP, "G": GESP.darkened(0.25), "k": Color("#5B4A55")}
	for n: String in ["wang", "wang_ver"]: _erop(img, z, n, ["rr", "rr"], K, o, spiegel)
	var oog := int(p["oog"])
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel)
	_rij(img, z, "bek", MOND_RIJ[int(p["mond"])], K, o, spiegel, Vector2i(0, 1))
	_erop(img, z, "gesp", ["ggg", "gGg", "ggg"], K, o, spiegel)
	if _punt.has("klok"): _erop(img, z, "klok", ["k.", "kk"], K, o, spiegel)
