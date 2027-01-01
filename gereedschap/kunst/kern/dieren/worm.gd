# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/_beestje.gd"
## WORM woont in een appel, en neemt die overal mee naartoe. Paarsroze als een regenworm en smal, met ringetjes, een hoge hoed en een strikje: een deftig heertje. In zijn appel zitten twee gaatjes: boven woont zijn kop, en opzij is de achterdeur.
##   zwaait (A en B)    zijn grapje: hij steekt zijn kop uit het andere gaatje, en uit het bovenste zwaait zijn staart, met zijn hoed erop
##   weg (A, M, B)      hij duikt zijn appel in: zijn ogen net boven de rand, dan alleen zijn hoed, en dan is er niets dan een appel met een hoed als deksel. Zo blijft hij
## Lopen is hippen: de appel kantelt en springt. En eet hij, dan eet hij van zijn eigen huis.
## Ankers in de .json: bek, rug (bovenop zijn hoed) en gat (het gaatje opzij).
## Alles wat een houding anders maakt staat in DOE. Maten: 1 maat is hier 0,93 kunstpixel, en recht opzij 1,3.

const ROOD := Color("#E2574B")
const ORANJE := Color("#F08A4E")
const GEEL := Color("#F8D067")
const VLEES := Color("#FFF1C9")                 ## de rand van een gaatje, en een hap
const DIEP := Color("#6B3A36")
const STEEL := Color("#7E5A40")
const BLAD := Color("#7CC062")
const BLAD_L := Color("#B5E08E")
const HOED := Color("#5A57A6")
const LINT := Color("#F7CC58")
const RING := Color("#A5547E")

const BOVEN := Vector3(2.6, 11.6, 1.8)          ## het gaatje waar zijn kop uit komt
const OPZIJ := Vector3(5.2, 6.6, -4.9)          ## het andere gaatje

## op: van de vloer; rol, helt: zijn appel kantelt opzij of voorover; plet: hoe hoog de appel is (landen); draai: erbij, naar de kijker; nek: waar zijn lijf langs gaat [x y z, ...]; kop: waar zijn kop is; knik, kijkt en scheef van zijn kop;
## staart: waar zijn staart langs gaat, uit het gaatje opzij (of uit het bovenste, als zijn kop opzij zit); hoed: [hoger, scheef]; waar: wie de hoed op heeft, "kop", "staart" of "gat"; opzij: zijn kop zit in het andere gaatje; hap: er is een hap uit de appel.
const STIL := {"op": 0.0, "rol": 0.0, "helt": 0.0, "plet": 1.0, "draai": 0.0, "nek": [[4.0, 16.0, 2.4]], "kop": [4.4, 21.4, 1.6], "knik": 0.0, "kijkt": 0.0, "scheef": 0.0, "staart": [], "hoed": [0.0, 0.10], "waar": "kop", "opzij": false, "hap": 0, "weg": 0}
const DOE := {
	"kijk": {"nek": [[4.4, 16.4, 2.2]], "kop": [5.4, 22.0, -0.6], "kijkt": -0.24, "scheef": -0.14, "hoed": [0.0, 0.16]},
	"praatA": {"nek": [[4.2, 16.4, 2.4]], "kop": [5.0, 22.2, 1.6], "knik": -0.08},
	"praatB": {"nek": [[4.0, 15.8, 2.6]], "kop": [4.6, 20.8, 1.8], "knik": 0.05},
	"blijA": {"nek": [[3.8, 16.4, 3.4]], "kop": [4.2, 21.8, 3.6], "scheef": 0.16, "staart": [[8.0, 7.4, -8.4], [7.4, 10.6, -10.2]], "hoed": [0.0, 0.2]},
	"blijB": {"op": 0.8, "nek": [[3.8, 16.6, 1.0]], "kop": [4.2, 22.0, -1.0], "scheef": -0.16, "staart": [[8.0, 7.4, -8.4], [8.0, 9.2, -11.6]], "hoed": [0.4, -0.06]},
	"juichA": {"op": 5.4, "nek": [[3.6, 16.6, 2.2], [3.6, 20.0, 2.0]], "kop": [3.8, 24.0, 1.8], "knik": -0.14, "staart": [[7.8, 8.6, -8.4], [6.6, 13.2, -9.6]], "hoed": [3.4, 0.24]},
	"juichB": {"plet": 0.92, "nek": [[3.8, 16.2, 2.2]], "kop": [4.2, 21.6, 1.8], "knik": -0.10, "staart": [[8.0, 8.0, -8.6], [7.2, 11.6, -11.0]], "hoed": [0.6, 0.0]},
	"schrikA": {"op": 3.6, "nek": [[3.2, 16.6, 2.0], [3.0, 20.0, 1.8]], "kop": [3.0, 24.2, 1.8], "knik": -0.10, "hoed": [4.4, -0.10]},
	"schrikB": {"nek": [], "kop": [3.6, 13.2, 1.8], "knik": -0.04, "hoed": [0.0, 0.0]},
	"sip": {"nek": [[5.4, 15.4, 2.6], [7.8, 16.0, 2.6]], "kop": [9.8, 13.0, 2.2], "knik": 0.22, "hoed": [-0.3, 0.30]},
	"wijs": {"nek": [[4.2, 16.2, 2.2]], "kop": [5.0, 21.4, 0.6], "kijkt": -0.10, "staart": [[8.0, 7.2, -8.6], [8.4, 8.4, -14.6]]},
	"wuifA": {"kop": [4.4, 21.6, 1.8], "scheef": 0.06, "staart": [[8.0, 7.6, -8.6], [7.4, 13.0, -10.0]]},
	"wuifB": {"kop": [4.4, 21.6, 1.6], "scheef": 0.02, "staart": [[8.0, 7.6, -8.8], [7.8, 11.4, -13.0]]},
	"zit": {"nek": [[4.6, 14.8, 2.4]], "kop": [5.8, 18.2, 2.0], "knik": 0.02, "hoed": [0.0, 0.14]},
	"loopA": {"rol": 0.16, "plet": 0.94, "kop": [4.6, 20.8, 1.4], "scheef": -0.08},
	"loopM": {"op": 0.6, "plet": 1.04, "nek": [[3.8, 16.6, 2.2]], "kop": [4.2, 22.2, 1.8], "hoed": [1.0, 0.1]},
	"loopB": {"rol": -0.16, "plet": 0.94, "kop": [4.6, 20.8, 1.8], "scheef": 0.08},
	"hap1": {"nek": [[5.8, 16.0, 2.6], [8.6, 16.2, 2.8]], "kop": [10.6, 13.2, 2.6], "knik": 0.10, "hoed": [0.0, 0.16]},
	"hap2": {"nek": [[4.4, 16.0, 2.4]], "kop": [5.6, 20.4, 1.4], "knik": 0.02, "hoed": [0.3, 0.10], "hap": 1},
	"slaaptA": {"nek": [[5.2, 14.6, 2.8]], "kop": [7.2, 15.4, 3.2], "knik": 0.12, "scheef": 0.24, "hoed": [-0.4, 0.34]},
	"slaaptB": {"nek": [[5.2, 14.8, 2.8]], "kop": [7.2, 15.9, 3.2], "knik": 0.09, "scheef": 0.24, "hoed": [-0.4, 0.30]},
	"zwaaitA": {"opzij": true, "nek": [[8.0, 6.6, -8.0], [8.6, 7.6, -11.2]], "kop": [9.0, 11.6, -12.2], "scheef": -0.10, "staart": [[3.6, 15.2, 2.6], [3.6, 18.6, 5.6]], "waar": "staart", "hoed": [0.0, 0.42]},
	"zwaaitB": {"opzij": true, "nek": [[8.0, 6.6, -8.0], [8.6, 7.6, -11.2]], "kop": [9.0, 11.6, -12.2], "scheef": 0.06, "staart": [[3.6, 15.2, 1.4], [3.6, 18.8, -2.4]], "waar": "staart", "hoed": [0.0, -0.36]},
	"wegA": {"nek": [], "kop": [3.6, 13.6, 1.8], "hoed": [0.0, 0.0]},
	"wegM": {"nek": [], "kop": [3.0, 10.0, 1.8], "hoed": [0.0, 0.06], "weg": 1},
	"wegB": {"nek": [], "kop": [3.0, 8.0, 1.8], "waar": "gat", "hoed": [0.0, 0.14], "weg": 1},
}

func _init(_pak := "") -> void:
	groot = 0.67
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#D688AE"), "d": RING, "e": Color("#F4A0A6"), "l": Color("#E6AAC0")},
		"loop": [0.9, 0.24, 3.4],                      # hippen, met appel en al
		"staat": "twee",
		"plek": "moestuin",
		"ankers": ["gat"],
		"eigen": {"zwaaitA": {"mond": 1}, "zwaaitB": {"mond": 1}, "wegA": {}, "wegM": {}, "wegB": {}}.merged(ZITTEND),
		"ook": {"weg": "wegB"}.merged(ZIT_OOK),
	}

func _begin(naam: String) -> Dictionary: return _stand_van(naam, STIL, DOE)

func model() -> void:
	var s := doet
	var draai: float = (0.62 + s["draai"]) if not achter else (-0.56 - s["draai"])
	var kant := 1.0 if not achter else -1.0                                                # van achteren zit alles aan dezelfde kant van het beeld
	var t := _stelsel(Vector3(0, s["op"], 0), s["helt"], draai, s["rol"] * kant)
	var k3 := Vector3(1, 1, kant)
	_appel(t, s, kant)
	_T = t
	var boven := BOVEN * k3
	var opzij := OPZIJ * k3
	_wijs("gat", opzij + Vector3(1.4, 0, -1.0 * kant))
	var nek: Array = [(opzij if s["opzij"] else boven)]
	for q: Array in s["nek"]: nek.append(_v(q) * k3)
	var kop := _v(s["kop"]) * k3
	if achter and not s["opzij"]: kop.x = minf(kop.x, 5.6)
	nek.append(kop + Vector3(-0.3, -2.2, 0))
	if int(s["weg"]) == 0: _lijf_langs(nek, 3.0, 3.2, "nek")
	if not (s["staart"] as Array).is_empty():
		var st: Array = [(boven if s["opzij"] else opzij)]
		for q: Array in s["staart"]: st.append(_v(q) * k3)
		_lijf_langs(st, 2.3, 1.3, "staart")
		if s["waar"] == "staart": _hoed(t * _stelsel((st[-1] as Vector3) + Vector3(0, 0.6, 0), 0.0, 0.0, float(s["hoed"][1]) * kant))
	_kop(t * _stelsel(kop, s["knik"], s["kijkt"] * kant, s["scheef"] * kant), s)
	if s["waar"] == "kop": _hoed(t * _stelsel(kop, s["knik"], s["kijkt"] * kant, (float(s["scheef"]) + float(s["hoed"][1])) * kant) * Transform3D(Basis.IDENTITY, Vector3(-0.6, 4.5 + s["hoed"][0], 0)))
	elif s["waar"] == "gat": _hoed(t * _stelsel(boven + Vector3(-0.2, 2.2, -0.2 * kant), -0.16, 0.0, float(s["hoed"][1]) * kant))
	_T = Transform3D.IDENTITY
	_ruim.assign([Vector3(0, 38, 0), Vector3(-12, 0, 12), Vector3(12, 0, -12), Vector3(12, 0, 12)])

## Zijn lijf: een rij ringetjes langs een lijn, om en om licht en iets donkerder.
func _lijf_langs(l: Array, ra: float, rb: float, g: String) -> void:
	var lang := 0.0
	for i in range(1, l.size()): lang += (l[i] as Vector3).distance_to(l[i - 1])
	var n := maxi(2, roundi(lang / 1.15))
	var vorig: Vector3 = l[0]
	var m := l.size() - 1
	for i in n:
		var u := (i + 1.0) / n * m
		var a := mini(int(u), m - 1)
		var w := (l[a] as Vector3).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, m)], u - a)
		_staf(vorig, w, lerpf(ra, rb, float(i) / n), lerpf(ra, rb, (i + 1.0) / n), C["b"] if i % 4 < 2 else C["d"], g, 0.5)
		vorig = w

## De appel: rood, met een gele ster om het steeltje, twee gaatjes met een lichte rand, en een blad.
func _appel(t: Transform3D, s: Dictionary, kant: float) -> void:
	var h: float = s["plet"]
	_T = t
	_bol(Vector3(0, 7.4 * h, 0), Vector3(7.9, 7.2 * h, 7.9) * Vector3(2.0 - h, 1, 2.0 - h), ROOD, "appel")
	_bol(Vector3(0, 9.2 * h, 0), Vector3(7.2, 5.2 * h, 7.2) * Vector3(2.0 - h, 1, 2.0 - h), ROOD, "appel", 2.0)
	for g: Vector3 in [BOVEN, OPZIJ]:
		var m := g * Vector3(1, h, kant)
		_kleur(m, Vector3.ONE * (3.9 if g == BOVEN else 3.5), VLEES, "appel")
		_kleur(m + (Vector3(0.3, 0.3, 0) if g == BOVEN else Vector3(0.4, 0, -0.3 * kant)), Vector3.ONE * (3.0 if g == BOVEN else 2.7), DIEP, "appel")
	if int(s["hap"]) > 0:
		for q: Vector3 in [Vector3(7.9, 9.6, 0.2), Vector3(7.4, 9.4, 3.4), Vector3(7.9, 7.0, 1.8)]: _kleur(q * Vector3(1, 1, kant), Vector3.ONE * 2.3, VLEES, "appel")
	_T = t * Transform3D(Basis.IDENTITY, Vector3(-0.6, 7.4 * h, -0.4 * kant))
	_patroon("appel", func(l: Vector3, k: Color) -> Color:
		if k != ROOD: return k
		var om := atan2(l.z, l.x)
		var ster := l.y - 4.9 + sin(om * 7.0) * 0.9 + sin(om * 3.0 + 1.0) * 0.5
		return GEEL if ster > 0.5 else (ORANJE if ster > -0.7 else k))
	_T = t
	_staf(Vector3(-2.4, 13.2 * h, -1.6 * kant), Vector3(-3.4, 17.4 * h, -2.8 * kant), 0.95, 1.1, STEEL, "steel")
	_blad(Vector3(-3.0, 16.6 * h, -6.8 * kant), Vector3(0.1, 0.34, -1.0 * kant), Vector3(0, 1, 0), Vector3(4.2, 2.4, 0.8), BLAD, "blad")
	_T = t * Transform3D(_vlak(Vector3(0.1, 0.34, -1.0 * kant), Vector3(0, 1, 0)), Vector3(-3.0, 16.6 * h, -6.8 * kant))
	_patroon("blad", func(l: Vector3, k: Color) -> Color: return BLAD_L if absf(l.y) < 0.5 else k)
	_T = Transform3D.IDENTITY

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var b: Color = C["b"]
	if int(s["weg"]) == 0:
		_bol(Vector3.ZERO, Vector3(4.2, 4.9, 4.6), b, "kop")
		_bol(Vector3(0.5, -1.4, 0), Vector3(4.0, 3.8, 4.7), b, "kop", 1.2)
		_patroon("kop", func(l: Vector3, k: Color) -> Color: return RING if l.x < 0.4 and fposmod(l.y * 0.235 + 0.30, 1.0) < 0.46 else k)      # de ringetjes lopen door over zijn achterhoofd
		if not (s["nek"] as Array).is_empty(): _strik(t)
	else: _bol(Vector3(0, -60, 0), Vector3.ONE * 0.1, b, "kop")
	var af := Vector3.ZERO if int(s["weg"]) == 0 else Vector3(0, -60, 0)
	_wijs("oog", Vector3(3.8, 0.6, 2.4) + af)
	_wijs("oog_ver", Vector3(3.8, 0.6, -2.4) + af)
	_wijs("bek", Vector3(4.6, -2.6, 0) + (Vector3.ZERO if int(s["weg"]) == 0 else Vector3(0, 5.0, 0)))
	_wijs("wang", Vector3(3.3, -1.9, 3.5) + af)
	_wijs("wang_ver", Vector3(3.5, -1.9, -3.4) + af)
	_wijs("rug", Vector3(-0.4, 9.4, 0))

## Een geel strikje, waar zijn kop ophoudt en zijn ringetjes beginnen.
func _strik(t: Transform3D) -> void:
	_T = t
	for zij: float in [-1.0, 1.0]: _blad(Vector3(2.7, -6.6, zij * 1.9), Vector3(0, 0.25, zij), Vector3(0, 1, 0), Vector3(2.0, 1.45, 0.8), LINT, "strik")
	_bol(Vector3(3.1, -6.6, 0), Vector3(0.9, 0.9, 0.9), LINT.darkened(0.2), "strik2")

## Een hoge hoed met een geel lint.
func _hoed(t: Transform3D) -> void:
	_T = t
	_bus(Vector3(0, 0.2, 0), 0.6, 4.5, 4.5, HOED, "rand", 0.5)
	_bus(Vector3(0, 2.8, 0), 2.5, 2.9, 3.1, HOED, "hoed", 0.7)
	_kleur(Vector3(0, 1.4, 0), Vector3(9, 0.95, 9), LINT, "hoed")

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

const OOG := {                                 ## [dichtbij, ver], met wit erin: anders vallen zijn ogen weg tegen zijn paarse vel
	0: [[".www.", "wXXow", "wXXXw", "wXXXw", ".www."], [".ww.", "wXow", "wXXw", "wXXw", ".ww."]],
	-1: [[".....", ".www.", "wXXow", "wXXXw", ".XXX."], ["....", ".ww.", "wXow", "wXXw", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [["....d", "..ddd", "wXXow", "wXXXw", ".www."], ["d...", "ddd.", "wXow", "wXXw", ".ww."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [[".wwww.", "wwwwww", "wwXXww", "wwXXww", "wwwwww", ".wwww."], [".www.", "wwwww", "wwXww", "wwXww", "wwwww", ".www."]],
}
const MOND_RIJ := {0: ["l..l", ".ll."], 1: ["mmmm", ".tt."], 2: [".ll.", "l..l"], 3: [".mm.", "mMMm", ".mm."]}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if int(doet["weg"]) > 0: return
	var b: Color = C["b"]
	var K := {"X": Color("#3A2136"), "o": Color.WHITE, "w": Color("#FFFDF6"), "d": b.darkened(0.30), "r": C["e"], "l": Color("#6E2A50"), "m": Color("#6A1F42"), "M": Color("#511736"), "t": TONG}
	for n: String in ["wang", "wang_ver"]: _erop(img, z, n, ["rr", "rr"], K, o, spiegel)
	var oog := int(p["oog"])
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel)
	_rij(img, z, "bek", MOND_RIJ[int(p["mond"])], K, o, spiegel)
