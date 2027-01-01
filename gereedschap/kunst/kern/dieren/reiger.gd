# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## De reiger: in elk spel staat hij ergens. Heel lang en grijsblauw, met een zwarte pluim achter zijn kop, en altijd op een been: het andere zit weggestopt in zijn veren.
## Zijn lijf is een jas die nooit beweegt; alles wat hij voelt zit in zijn nek. Deftig, en een beetje beledigd: zijn oogleden hangen, en hij kijkt langs zijn snavel naar beneden.
## Hij is van hier (de bouw van de hals en de vleugels is afgekeken van ooievaar.gd uit Baab).
##   wuif (A en B)      hij tilt alleen de punt van een vleugel op, als een koning
##   loop (A, M, B)     hij hipt op zijn ene been, en zijn kop blijft op dezelfde hoogte
##   vlieg (A en B)     doe het met dier.vlieg_weg en vlieg_in: zijn hals opgevouwen, een poot achter hem aan;  landt  vlak boven de grond
##   krast (A en B)     KRAAK: zijn snavel wijd open naar de lucht (een reiger die opvliegt, krast)
##   beledigd           hij draait zijn kop weg, ogen dicht. Ook met _praatA en _praatB
##   buigt (A en B)     een diepe, langzame knik
##   betrapt (A en B)   twee poten. A: hij schrikt; B: hij kijkt zelf ook. Ook met _praatA, _praatB en _knipper
##   sluip (A, M, B)    op twee poten, en dan heel hoog optillen (voor de film in Klopt)
## Tempo in ms per beeldje (het spel neemt 180 als het niets weet): betrapt 900, buigt 700, krast 150, slaapt 900.
## Wie van hem erft: `sokken` in een stand geeft hem er twee; `sok()` zegt welke poot een sok aan heeft, `_erbij_aan` wat hij om of op heeft.
## Alles wat een houding anders maakt staat in DOE. Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is anderhalve kunstpixel.

const INKT := Color("#443A40")
const BLAUW := Color("#9FB4C9")
const BLAUW_D := Color("#7E97B3")
const LEI := Color("#50597A")
const LEI_L := Color("#6A7596")
const ZWART := Color("#3A3D54")
const WIT_ := Color("#F6F5F2")
const WIT_D := Color("#D9DDE6")
const GEEL := Color("#EDB750")
const GEEL_D := Color("#CC8E3C")
const POOT_ := Color("#B89B74")
const POOT_D := Color("#937856")
const KEEL := Color("#8C3A44")
const TONG_ := Color("#EE93A0")
const LID := Color("#B9C6D6")
## De sok: dezelfde kleuren als die om de klepel (plekken/klokkamer) en aan de waslijn (plekken/geitwei).
const OKER := Color("#F0B955")
const SOKBLAUW := Color("#5F8FD0")

func _init() -> void: groot = 0.95

func gegevens() -> Dictionary:
	var eigen := {"krastA": {"oog": 1}, "krastB": {"oog": 1}, "beledigd": {"oog": 3}, "beledigd_praatA": {"oog": 3}, "beledigd_praatB": {"oog": 3}, "buigtA": {}, "buigtB": {"oog": 3},
		"betraptA": {"oog": 4}, "betraptB": {"oog": 2}, "betrapt_knipper": {"oog": 3}, "betrapt_praatA": {"oog": 4}, "betrapt_praatB": {"oog": 0},
		"wijs_praatA": {}, "wijs_praatB": {}, "zit_knipper": {"oog": 3}, "zit_praatA": {}, "zit_praatB": {}, "sluipA": {}, "sluipM": {}, "sluipB": {}, "vliegA": {}, "vliegB": {}, "landt": {}}
	return {
		"kleuren": {"b": BLAUW, "d": BLAUW_D, "e": GEEL, "l": WIT_},
		"loop": [0.86, 0.30, 0.6], "staat": "twee", "huid": WIT_, "plek": "dorpstuin", "eigen": eigen,
		"ook": {"krast": "krastA", "betrapt": "betraptA", "buigt": "buigtA", "sluip": "sluipA", "zitpraatA": "zit_praatA", "zitpraatB": "zit_praatB"},
	}

func houding(naam: String) -> Dictionary: return super(naam).merged({"naam": naam}, true)

# ------------------------------------------------------------------------------ houdingen

## op: van de vloer; laag: zijn knie buigt en het lijf zakt; helt: het lijf voorover; hals: vier punten waar zijn nek langs gaat [vooruit, omhoog] vanaf zijn schouder; kop: waar zijn kop is [vooruit, omhoog, opzij];
## knik (+ = snavel omlaag), draai en scheef van de kop; bek: hoe ver zijn snavel open is; pluim: + omhoog, - slap; til: zijn veren iets los; punt: [] of waar de punt van zijn vleugel heen wijst;
## stand: een, twee, zit, lucht, landt; voetd en voetv: bij twee poten [vooruit, omhoog]; vleugels: [] = dicht, anders waar ze heen wijzen.
const STIL := {"op": 0.0, "laag": 0.0, "helt": 0.0, "hals": [[3.8, 2.4], [3.0, 7.2], [-1.5, 10.4], [-1.7, 14.4]], "kop": [1.7, 17.6, 0.0], "knik": -0.02, "draai": 0.30, "scheef": 0.0, "bek": 0.0, "pluim": 0.0,
	"til": 0.0, "punt": [], "stand": "een", "voetd": [0.0, 0.0], "voetv": [0.0, 0.0], "vleugels": []}
const RECHT := [[0.9, 5.6], [0.4, 11.0], [0.2, 16.4], [0.0, 20.6]]
const DOE := {
	"kijk": {"hals": [[3.6, 2.6], [2.6, 8.0], [-1.4, 11.8], [-1.6, 16.4]], "kop": [1.0, 20.0, 1.4], "draai": 0.74, "scheef": -0.16, "knik": 0.12},
	"praatA": {"bek": 2.0, "kop": [1.9, 19.4, 0.0], "knik": -0.14, "pluim": 0.15},
	"praatB": {"bek": 0.7, "kop": [1.7, 18.7, 0.0], "knik": 0.0},
	"wijs": {"hals": [[4.2, 2.4], [5.6, 6.8], [4.6, 11.0], [6.0, 14.6]], "kop": [10.4, 15.6, 0.0], "knik": -0.02, "draai": 0.0, "pluim": 0.2},
	"wijs_praatA": {"als": "wijs", "bek": 2.0, "knik": -0.10}, "wijs_praatB": {"als": "wijs", "bek": 0.7},
	"wuifA": {"punt": [0.0, 1.0, 0.35], "kop": [0.4, 18.4, 0.4], "knik": -0.08, "draai": 0.52, "scheef": 0.05}, "wuifB": {"punt": [0.45, 0.85, 1.0], "kop": [0.6, 18.0, 0.4], "knik": -0.02, "draai": 0.52, "scheef": -0.04},
	"blijA": {"kop": [1.2, 19.8, 0.0], "hals": [[4.2, 2.6], [3.2, 8.0], [-1.2, 11.8], [-1.6, 16.4]], "knik": -0.22, "pluim": 0.5, "til": 0.5, "bek": 0.6}, "blijB": {"kop": [1.4, 20.6, 0.0], "hals": [[4.2, 2.8], [3.0, 8.4], [-1.0, 12.4], [-1.4, 17.2]], "knik": -0.28, "pluim": 0.8, "til": 0.9, "bek": 0.6},
	"juichA": {"hals": RECHT, "kop": [0.9, 23.0, 0.0], "knik": -0.44, "draai": -0.84, "bek": 2.2, "pluim": 1.0, "til": 1.2}, "juichB": {"hals": [[2.0, 4.8], [1.4, 10.0], [-0.4, 14.6], [-0.6, 18.4]], "kop": [0.8, 20.8, 0.0], "knik": -0.26, "draai": -0.84, "bek": 1.0, "pluim": 0.7, "til": 0.6},
	"schrikA": {"hals": RECHT, "kop": [0.5, 24.6, 0.0], "knik": 0.02, "bek": 1.5, "draai": 0.34, "pluim": 1.5, "til": 1.6}, "schrikB": {"hals": [[1.0, 5.2], [0.5, 10.4], [0.2, 15.6], [0.0, 19.4]], "kop": [0.5, 23.0, 0.0], "knik": 0.02, "bek": 0.9, "draai": 0.34, "pluim": 1.2, "til": 1.2},
	"sip": {"hals": [[4.4, 1.6], [6.4, 4.4], [3.4, 7.4], [2.8, 9.2]], "kop": [5.4, 9.8, 0.0], "knik": 0.50, "pluim": -0.5},
	"zit": {"stand": "zit"}, "zit_knipper": {"stand": "zit"}, "zit_praatA": {"als": "praatA", "stand": "zit"}, "zit_praatB": {"als": "praatB", "stand": "zit"},
	"hap1": {"helt": 0.10, "hals": [[4.6, 1.8], [7.8, 1.2], [9.6, -2.2], [9.4, -5.6]], "kop": [11.2, -8.4, 0.0], "knik": 0.72, "pluim": 0.2}, "hap2": {"helt": 0.16, "hals": [[4.6, 1.0], [8.2, -2.4], [9.4, -8.0], [9.4, -13.0]], "kop": [10.4, -16.4, 0.0], "knik": 1.12, "bek": 0.7, "pluim": 0.4},
	"loopA": {"laag": 3.0, "hals": [[3.4, 3.2], [2.0, 9.0], [-0.8, 13.6], [-1.2, 18.0]], "kop": [2.4, 21.8, 0.0]}, "loopM": {"op": 3.6, "hals": [[4.6, 1.6], [4.6, 5.8], [-1.4, 8.0], [-2.0, 11.8]], "kop": [1.4, 15.2, 0.0], "til": 0.5}, "loopB": {"laag": 1.4, "helt": 0.06, "hals": [[4.0, 2.6], [3.4, 8.0], [-1.0, 12.0], [-1.0, 16.4]], "kop": [2.8, 20.2, 0.0]},
	"slaaptA": {"hals": [[4.4, 1.4], [5.8, 4.4], [1.0, 6.4], [-0.8, 7.4]], "kop": [1.4, 9.0, 0.0], "knik": 0.78, "pluim": -0.5, "til": 0.3, "draai": 0.34}, "slaaptB": {"hals": [[4.4, 1.6], [5.8, 4.8], [1.0, 7.0], [-0.8, 8.2]], "kop": [1.4, 9.8, 0.0], "knik": 0.74, "pluim": -0.5, "til": 0.8, "draai": 0.34},
	"krastA": {"hals": RECHT, "kop": [0.8, 22.4, 0.0], "knik": -0.42, "draai": -0.94, "bek": 3.6, "pluim": 1.3, "til": 1.4}, "krastB": {"hals": [[1.2, 5.2], [0.6, 10.4], [0.2, 15.6], [0.0, 19.6]], "kop": [1.0, 21.4, 0.0], "knik": -0.26, "draai": -0.94, "bek": 2.6, "pluim": 1.1, "til": 1.0},
	"beledigd": {"hals": [[3.6, 2.8], [2.4, 8.4], [-1.8, 12.2], [-2.0, 16.8]], "kop": [0.4, 20.4, -0.6], "knik": -0.34, "draai": -0.42, "pluim": 0.3}, "beledigd_praatA": {"als": "beledigd", "bek": 1.8, "knik": -0.42}, "beledigd_praatB": {"als": "beledigd", "bek": 0.6},
	"buigtA": {"hals": [[4.4, 2.2], [5.4, 6.4], [3.4, 9.8], [4.4, 12.4]], "kop": [7.6, 13.0, 0.0], "knik": 0.42, "pluim": 0.2}, "buigtB": {"hals": [[4.8, 1.4], [8.0, 2.6], [9.4, 1.4], [9.6, -0.8]], "kop": [10.8, -3.4, 0.0], "knik": 1.02, "pluim": 0.5},
	"betraptA": {"stand": "twee", "hals": [[4.2, 1.6], [4.4, 6.0], [-2.2, 9.6], [-3.0, 13.6]], "kop": [-0.6, 16.8, 0.4], "knik": -0.02, "draai": 0.36, "bek": 1.2, "pluim": 1.5, "til": 1.4}, "betraptB": {"stand": "twee", "hals": [[4.6, 1.6], [7.2, 3.6], [7.6, 5.6], [6.8, 7.0]], "kop": [8.4, 6.6, 0.6], "knik": 0.94, "pluim": 0.4, "til": 0.6},
	"betrapt_knipper": {"als": "betraptA", "bek": 0.0, "pluim": 0.8}, "betrapt_praatA": {"als": "betraptA", "bek": 2.0}, "betrapt_praatB": {"als": "betraptA", "bek": 0.7, "pluim": 1.0},
	"sluipA": {"stand": "twee", "voetd": [0.6, 6.4], "voetv": [0.8, 0.0], "kop": [2.6, 18.0, 0.0], "til": 0.4, "pluim": 0.3}, "sluipM": {"stand": "twee", "voetd": [-1.0, 0.0], "voetv": [1.4, 0.0], "kop": [2.0, 19.0, 0.0], "til": 0.4, "pluim": 0.3}, "sluipB": {"stand": "twee", "voetd": [-0.6, 0.0], "voetv": [3.2, 6.4], "kop": [2.6, 18.0, 0.0], "til": 0.4, "pluim": 0.3},
	"vliegA": {"stand": "lucht", "op": 7.0, "helt": 0.92, "hals": [[3.6, 0.2], [4.4, 3.4], [0.8, 4.6], [1.0, 6.8]], "kop": [4.6, 7.0, 0.0], "knik": 0.0, "draai": 0.0, "pluim": 0.2, "vleugels": [-0.20, 0.72, 1.0]}, "vliegB": {"stand": "lucht", "op": 8.4, "helt": 0.92, "hals": [[3.6, 0.2], [4.4, 3.4], [0.8, 4.6], [1.0, 6.8]], "kop": [4.6, 7.0, 0.0], "knik": 0.0, "draai": 0.0, "pluim": 0.0, "vleugels": [-0.14, -0.34, 1.0]},
	"landt": {"stand": "landt", "op": 3.0, "helt": 0.0, "hals": [[3.8, 2.4], [4.6, 6.6], [2.2, 9.6], [2.6, 12.6]], "kop": [5.6, 14.4, 0.0], "knik": 0.24, "pluim": 0.8, "vleugels": [-0.26, 0.62, 1.0]},
}

static func stand(naam: String) -> Dictionary:
	var q: Dictionary = DOE.get(naam, {})
	if q.has("als"): return STIL.merged(DOE[q["als"]], true).merged(q, true)
	return STIL.merged(q, true)

var s := {}

## Wie van hem erft kan een houding hier nog veranderen.
func _stand_van(naam: String) -> Dictionary: return stand(naam)

## Welke poten een sok aan hebben: "" geen, "sta" de poot waar hij op staat, "weg" de poot die hij wegstopt.
func sok() -> String: return ""

## Wat hij om zijn hals of op zijn kop heeft; `kop` is het stelsel van zijn kop, `keel` het midden onder aan zijn hals, `as_` de richting van zijn hals daar.
func _erbij_aan(_lijf: Transform3D, _kop_: Transform3D, _keel: Vector3, _as: Vector3) -> void: pass

func model() -> void:
	s = _stand_van(str(p["naam"]))
	var st: String = s["stand"]
	var hoog: float = {"zit": 6.4, "lucht": 14.0, "landt": 20.0}.get(st, 23.6) - float(s["laag"]) + float(s["op"])
	var lijf := _stelsel(Vector3(-1.0, hoog, 0), float(s["helt"]) - 1.06)
	_romp(lijf)
	_poten(lijf, hoog)
	var schouder: Vector3 = lijf * Vector3(5.0, 1.4, 0)
	var kop: Vector3 = schouder + Vector3(s["kop"][0], s["kop"][1], s["kop"][2])
	var lijn := _hals(schouder, kop)
	var t := _stelsel(kop, s["knik"], s["draai"], s["scheef"])
	_kop(t)
	for kant: float in [-1.0, 1.0]:
		var w: Array = s["vleugels"]
		if w.is_empty(): _vleugel_dicht(lijf, kant)
		else: _vleugel_open(lijf, kant, Vector3(w[0], w[1], w[2] * kant))
	if not (s["punt"] as Array).is_empty(): _vleugelpunt(lijf, Vector3(s["punt"][0], s["punt"][1], -float(s["punt"][2])))
	_jabot(lijn)
	_T = Transform3D.IDENTITY
	_erbij_aan(lijf, t, lijn[3], (lijn[5] - lijn[2]).normalized())
	_T = lijf
	_wijs("rug", Vector3(-1.0, 5.2, 0))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ lijf, hals en poten

func _romp(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(-0.4, 0, 0), Vector3(6.5, 4.3, 4.3), BLAUW, "lijf")
	_bol(Vector3(3.4, 0.4, 0), Vector3(3.9, 4.0, 4.0), BLAUW, "lijf", 3.0)
	for i in 3: _blad(Vector3(-7.4, 0.8 - i * 0.7, (i - 1) * 1.3), Vector3(-1, -0.06, (i - 1) * 0.16), Vector3(0, 0, 1), Vector3(3.2, 1.3, 0.7), LEI_L if i == 1 else LEI, "staart")
	if str(s["stand"]) == "een": _bol(Vector3(0.8, -3.7, -1.7), Vector3(2.7, 1.9, 2.1), BLAUW, "lijf", 1.4)      # hier zit zijn andere poot

## Zijn lange hals, door vier punten heen. Geeft de punten terug waar hij langs gaat.
func _hals(a: Vector3, b: Vector3) -> Array:
	_T = Transform3D.IDENTITY
	var q: Array = [a]
	for w: Array in s["hals"]: q.append(a + Vector3(w[0], w[1], float(s["kop"][2]) * float(q.size()) / 6.0))
	q.append(b + Vector3(-1.0, -1.2, 0))
	var lijn: Array = []
	var n := q.size() - 1
	for i in n:
		for k in 4: lijn.append((q[i] as Vector3).cubic_interpolate(q[i + 1], q[maxi(i - 1, 0)], q[mini(i + 2, n)], k / 4.0))
	lijn.append(q[n])
	var m := lijn.size() - 1
	for i in m: _staf(lijn[i], lijn[i + 1], _dik(float(i) / m), _dik(float(i + 1) / m), WIT_, "lijf" if i < 2 else "hals", 1.0)
	_kleur(a, Vector3(3.4, 3.4, 3.4), BLAUW, "lijf")
	# waar de zwarte streepjes langs de voorkant komen; ze zelf zijn pixels (_gezicht)
	for i in STREPEN:
		var k: int = 4 + i * 2
		var as_: Vector3 = (lijn[k + 1] - lijn[k - 1]).normalized()
		var voor := (Vector3(1, 0.2, 0.62) - as_ * as_.dot(Vector3(1, 0.2, 0.62))).normalized()
		_wijs("streep%d" % i, lijn[k] + voor * _dik(float(k) / m) * 1.02)
	return lijn

const STREPEN := 6

static func _dik(t: float) -> float: return lerpf(2.9, 1.65, smoothstep(0.0, 0.50, t))

## De lange witte veren die onder aan zijn hals over zijn borst hangen.
func _jabot(lijn: Array) -> void:
	_T = Transform3D.IDENTITY
	if str(s["stand"]) == "lucht": return
	for i in 4:
		var z: float = [-1.9, -0.5, 0.9, 2.2][i]
		var a: Vector3 = lijn[2] + Vector3(1.9 - absf(z - 0.2) * 0.5, 0.2, z)
		_staf(a, a + Vector3(1.3, -6.4 + absf(z - 0.2) * 1.0, z * 0.20), 1.15, 0.34, WIT_, "jabot", 0.3)

func _been(heup: Vector3, knie: Vector3, voet: Vector3, tenen: float, g: String, sok_: bool, kant := 0.0) -> void:
	_T = Transform3D.IDENTITY
	_staf(heup, knie, 0.66, 0.44, POOT_, g)
	_bol(knie, Vector3(0.74, 0.80, 0.74), POOT_D, g, 0.4)
	_staf(knie, voet, 0.44, 0.44, POOT_, g)
	if sok_: return _sok(heup, knie, voet, tenen, kant)
	_T = _stelsel(voet, tenen, -0.10 * kant)
	for i in [-1, 0, 1]: _staf(Vector3(0, 0.05, i * 0.3), Vector3(3.6 - absf(i) * 0.6, -0.1, i * 2.0), 0.54, 0.40, POOT_, g, 0.3)
	_staf(Vector3(0, 0.05, 0), Vector3(-1.9, -0.1, 0), 0.58, 0.42, POOT_, g, 0.3)
	_T = Transform3D.IDENTITY

## De sok: oker met blauw, tot boven zijn knie.
func _sok(heup: Vector3, knie: Vector3, voet: Vector3, tenen: float, kant: float) -> void:
	var top := knie.lerp(heup, 0.42)
	var weg := [voet, knie, top]
	var lang := [voet.distance_to(knie), knie.distance_to(top)]
	var ver: float = lang[0] + lang[1]
	var n := maxi(5, roundi(ver / 1.36))
	var bij := func(t: float) -> Vector3:
		var d := t * ver
		return (weg[0] as Vector3).lerp(weg[1], d / lang[0]) if d <= lang[0] else (weg[1] as Vector3).lerp(weg[2], (d - lang[0]) / maxf(lang[1], 0.01))
	for i in n: _staf(bij.call(float(i) / n), bij.call(float(i + 1) / n), 1.12, 1.12, OKER if i % 2 else SOKBLAUW, "sok%d" % kant, 0.0)
	_bol(top, Vector3(1.45, 0.75, 1.45), OKER, "sok%d" % kant, 0.2)
	_T = _stelsel(voet, tenen, -0.10 * kant)
	_staf(Vector3(-0.8, 0.25, 0), Vector3(2.7, 0.10, 0), 1.10, 1.30, OKER, "sok%d" % kant, 0.3)
	_kleur(Vector3(3.6, 0.1, 0), Vector3(1.5, 2.0, 2.0), SOKBLAUW, "sok%d" % kant)
	_kleur(Vector3(-1.6, 0.3, 0), Vector3(1.0, 1.6, 1.6), SOKBLAUW, "sok%d" % kant)
	_T = Transform3D.IDENTITY

func _poten(t: Transform3D, hoog: float) -> void:
	var st: String = s["stand"]
	var op: float = s["op"]
	var laag: float = s["laag"]
	_T = Transform3D.IDENTITY
	if st == "zit":
		_been(Vector3(0.6, 2.4, 1.0), Vector3(2.8, 1.8, 1.4), Vector3(4.6, 0.6, 1.6), 0.0, "poot", sok() == "sta")
		return
	if st == "lucht":
		var h: Vector3 = t * Vector3(-3.0, -3.0, 0.6)
		_bol(h, Vector3(2.4, 2.0, 2.0), BLAUW, "lijf", 1.6)
		_been(h, t * Vector3(-9.0, -3.4, 0.6), t * Vector3(-16.0, -2.6, 0.6), 2.7, "poot", sok() == "sta")
		return
	if st == "landt":
		var h := Vector3(0.4, hoog - 4.4, 0.4)
		_bol(h + Vector3(0, 0.6, 0), Vector3(2.4, 2.8, 2.2), BLAUW, "lijf", 1.6)
		_been(h, h + Vector3(3.0, -5.0, 0), h + Vector3(5.4, -11.4, 0), -0.6, "poot", sok() == "sta")
		return
	if st == "twee":
		for kant: float in [-1.0, 1.0]:
			var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
			var h := Vector3(-0.2, hoog - 4.2, kant * 2.3)
			var v := Vector3(0.2 + q[0], 0.6 + q[1], kant * 3.4)
			_bol(h + Vector3(0, 0.4, 0), Vector3(2.3, 2.6, 1.9), BLAUW, "lijf", 1.6)
			_been(h, h.lerp(v, 0.48) + Vector3(-0.9 + float(q[1]) * 0.75, float(q[1]) * 0.16, 0), v, 0.5 if float(q[1]) > 1.0 else 0.0, "poot%d" % kant, kant > 0.0 and sok() != "" or s.has("sokken"), kant)
		return
	var heup := Vector3(-0.2, hoog - 4.4, 0.3)
	var voet := Vector3(-0.1, 0.6 + op, 0.3)
	var knie := heup.lerp(voet, 0.50) + Vector3(-1.0 - laag * 0.85, 0, 0)
	_bol(heup + Vector3(0, 0.4, 0), Vector3(2.4, 2.8, 2.2), BLAUW, "lijf", 1.6)
	_been(heup, knie, voet, 0.55 if op > 1.0 else 0.0, "poot", sok() == "sta")

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(-0.2, 1.2, 0), Vector3(4.3, 3.7, 3.8), WIT_, "kop")
	_bol(Vector3(2.1, 0.5, 0), Vector3(3.1, 2.5, 3.0), WIT_, "kop", 1.4)
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(-1.8, 3.2, kant * 2.9), Vector3(4.2, 1.5, 1.9), ZWART, "kop", Vector3(0, 0, 0.12))
	_kleur(Vector3(-4.4, 2.2, 0), Vector3(1.6, 2.0, 3.3), ZWART, "kop")
	# de pluim: twee lange dunne veren
	var hef: float = s["pluim"]
	_T = t * Transform3D(Basis.IDENTITY, Vector3(-3.6, 2.6, 0)) * _stelsel(Vector3.ZERO, -float(s["knik"]) * 0.72) * Transform3D(Basis.IDENTITY, Vector3(3.6, -2.6, 0))
	for i in 2:
		var l: float = [1.0, 0.74][i]
		var z: float = [0.5, -0.5][i]
		var v0 := Vector3(-3.6, 2.6, z)
		var v1 := Vector3(-7.4 * l, 3.4 + hef * 2.4, z * 1.6)
		var v2 := Vector3(-10.4 * l, -0.4 + hef * 4.8 + i * 1.6, z * 2.6)
		var v3 := Vector3((-14.6 + maxf(hef, 0.0) * 2.2) * l, -4.8 + hef * 8.0 + i * 2.6, z * 3.6)
		var was := v0
		for k in 7:
			var nu := v0.bezier_interpolate(v1, v2, v3, (k + 1) / 7.0)
			_staf(was, nu, lerpf(0.95, 0.30, k / 7.0), lerpf(0.95, 0.30, (k + 1) / 7.0), ZWART, "pluim%d" % i, 0.3)
			was = nu
	var o: float = maxf(s["bek"], {1: 0.6, 3: 1.6}.get(int(p["mond"]), 0.0))
	_T = t * _stelsel(Vector3(4.0, 0.8, 0), 0.05 - o * 0.07)
	_staf(Vector3(-0.6, 0.0, 0), Vector3(4.6, -0.2, 0), 1.55, 1.05, GEEL, "snavel", 0.4)
	_staf(Vector3(4.6, -0.2, 0), Vector3(10.6, -0.4, 0), 1.05, 0.38, GEEL, "snavel", 0.4)
	_wijs("gat", Vector3(2.8, 0.8, 0.6))
	_wijs("bek", Vector3(8.2, -0.8, 0))
	_T = t * _stelsel(Vector3(3.8, 0.0, 0), 0.04 + o * 0.13)
	_staf(Vector3(-0.4, -0.1, 0), Vector3(4.2, 0.0, 0), 1.2, 0.85, GEEL_D, "onder", 0.4)
	_staf(Vector3(4.2, 0.0, 0), Vector3(9.8, 0.0, 0), 0.85, 0.34, GEEL_D, "onder", 0.4)
	_T = t
	if o > 0.5: _bol(Vector3(4.4, 0.3 - o * 0.1, 0), Vector3(1.8, 0.4 + o * 0.4, 1.1), KEEL, "keel")
	if o > 2.2: _bol(Vector3(5.6, 0.0 - o * 0.2, 0), Vector3(1.8, 0.45, 0.8), TONG_, "tong")
	_wijs("kop", Vector3(0, 1.2, 0))
	_wijs("oog_ver", Vector3(3.3, 1.8, -2.5))
	_wijs("oog", Vector3(2.4, 1.8, 3.2))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ vleugels

## Dicht: een jas. Een zwarte schoudervlek, een grijsblauw vlak, lange lichte sierveren, en daaronder de donkere slagpennen als twee slippen.
func _vleugel_dicht(t: Transform3D, kant: float) -> void:
	var g := "vleugel%d" % kant
	var til: float = s["til"]
	_T = t * Transform3D(Basis(Vector3.RIGHT, -kant * til * 0.13), Vector3(0.4, 0.8, kant * (4.0 + til * 0.35)))
	for i in 3: _blad(Vector3(-6.4 - i * 0.8, -1.3 + i * 1.2, kant * (0.0 + i * 0.1)), Vector3(-1, 0.0 - i * 0.04, -kant * 0.22), Vector3(0, 1, 0), Vector3(4.6, 1.2, 0.8), LEI if i != 1 else LEI_L, g + "p%d" % i)
	_blad(Vector3(-1.4, 0.5, kant * 0.5), Vector3(-1, -0.06, -kant * 0.08), Vector3(0, 1, kant * 0.12), Vector3(6.2, 3.5, 1.4), BLAUW_D, g)
	_kleur(Vector3(4.0, 0.9, kant * 1.0), Vector3(1.5, 2.6, 2.6), LEI_L, g)
	for q: Array in [[-1.2, 1.3], [-2.6, -0.4]]: _kleur(Vector3(q[0], q[1], kant * 1.7), Vector3(3.4, 0.42, 1.6), BLAUW.lightened(0.25), g, Vector3(0, 0, 0.05))

## De punt van zijn vleugel, die hij optilt om te zwaaien: drie donkere veren, en verder niets.
func _vleugelpunt(t: Transform3D, w: Vector3) -> void:
	_T = Transform3D.IDENTITY
	w = w.normalized()
	var a: Vector3 = t * Vector3(2.6, 0.4, -4.0)
	var m := a + Vector3(2.2, 0.2, -5.2)
	_staf(a, m, 1.7, 1.5, BLAUW_D, "arm", 0.6)
	var zij := Vector3(1, 0, 1).cross(w).normalized()
	for i in 4:
		var h := (i - 1.2) * 0.34
		var v := (w * cos(h) + zij.cross(w).cross(w).normalized() * 0.0 + zij * sin(h)).normalized()
		_blad(m + v * 4.0, v, Vector3(1, 0, 1).cross(v), Vector3(4.4 - absf(i - 1.2) * 0.4, 1.2, 0.7), LEI if i % 2 == 0 else LEI_L, "veer%d" % i, 0.3)

## Open, voor in de lucht: breed en gebogen, grijsblauw, met een rand van donkere slagpennen.
func _vleugel_open(t: Transform3D, kant: float, w: Vector3) -> void:
	var g := "vleugel%d" % kant
	_T = t
	const L := 1.5
	w = (t.basis.inverse() * w).normalized()
	var naar := (t.basis.inverse() * Vector3(-1, -0.15, 0))
	naar = (naar - w * naar.dot(w)).normalized()
	var m := Vector3(1.8, 2.0, kant * 3.6)
	for i in [6, 5, 4, 3, 2, 1, 0]:
		var h: float = 0.05 + i * 0.26
		var v := w * cos(h) + naar * sin(h)
		var ver: float = maxf(7.4 - i * 1.25, 0.6) * L
		_blad(m + w * ver + v * 3.4 * L, v, naar * cos(h) - w * sin(h), Vector3((4.4 - i * 0.12) * L, 1.5, 0.6), LEI if i % 2 == 0 else LEI_L, g + "v%d" % i, 0.3)
	_blad(m + w * 4.4 * L + naar * 1.0, w, naar, Vector3(5.8 * L, 3.3, 1.2), BLAUW_D, g)
	_kleur(m + w * 5.0 - naar * 2.4, Vector3(6.4, 1.3, 1.6), LEI_L, g, Vector3(atan2(w.z, 1.0) * 0.0, 0, 0))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ ogen, in pixels

## Zijn bovenste ooglid is een rechte lijn: hij is nergens van onder de indruk.
const OOG := {                               ## [dichtbij, ver]
	0: [["LLLLLL", "XXXXXX", "yXXoXy", "yXXXXy", ".yyyy."], ["LLLLL", "XXXXX", "XXoXy", "XXXXy", ".yyy."]],
	1: [["......", "......", ".XXXX.", "XX..XX", "X....X"], [".....", ".....", ".XXX.", "XX.XX", "X...X"]],
	2: [["..LLL", "LLXXX", "XXXoX", "yXXXy", ".yyy."], ["LLL.", "XXLL", "XoXX", "XXXy", ".yy."]],
	3: [["LLLLLL", "LLLLLL", "LLLLLL", "XXXXXX", ".XXXX."], ["LLLLL", "LLLLL", "LLLLL", "XXXXX", ".XXX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
	-1: [["LLLLL", "XXXXX", "yXXXy", "yXoXy", ".yyy."], ["LLLL", "XXXX", "XXXy", "XoXy", ".yy."]],
}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog: int = int(p["oog"]) if OOG.has(int(p["oog"])) else 0
	var kl := {"X": INKT, "o": Color.WHITE, "w": Color("#FFFDF4"), "y": Color("#F7D774"), "L": LID, "n": GEEL_D.darkened(0.25)}
	for q: Array in [["oog_ver", 1], ["oog", 0]]:
		if (_punt[q[0]] - _punt["kop"] as Vector3).normalized().dot(Vector3.ONE.normalized()) <= 0.12: continue
		var rijen: Array = OOG[oog][q[1]]
		if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
		_erop(img, z, q[0], rijen, kl, o, spiegel)
	_erop(img, z, "gat", ["nn"], kl, o, spiegel)
	for i in STREPEN: _erop(img, z, "streep%d" % i, ["k", "k"], {"k": ZWART}, o, spiegel)
