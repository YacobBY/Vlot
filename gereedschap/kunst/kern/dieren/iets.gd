# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## IETS (Leesspel, het latere verhaal *Waar is het dal?*): een grijze, vage vorm zonder randen, die je in de mist achternaloopt. Het doet niets; het is alleen nog niets. Aan het eind zeg jij wat het is.
## Het doet jou na: het heeft dus gewoon alle houdingen, maar dan vaag. Twee iets lichtere plekken kunnen ogen zijn. Geen portret: er is geen gezicht.
##   wordt (1, 2, 3)    steeds iets minder vaag, voor als het iets wordt; daarna komt het dier dat het kind koos
## Van de tekening blijft alleen de omtrek over: hoe dichter bij de rand, hoe meer beeldpunten er wegvallen (zoals mist). Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij.
const MIST := [Color("#EEF0F2"), Color("#DDE1E5"), Color("#C9CED5"), Color("#B3BAC4"), Color("#9DA5B2")]
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

const STIL := {"op": 0.0, "sq": 1.0, "scheef": 0.0, "draai": 0.0, "knik": 0.0, "arm": [], "ver": [], "been": [0.0, 0.0], "vaag": 1.0}
const DOE := {
	"kijk": {"draai": -0.50, "knik": -0.04}, "praatA": {"sq": 1.05, "arm": [0.5, 0.5, 0.8]}, "praatB": {"sq": 0.98, "arm": [0.6, 0.1, 0.8]},
	"blijA": {"scheef": 0.10, "sq": 1.05}, "blijB": {"scheef": -0.09, "op": 1.2, "sq": 1.03}, "juichA": {"op": 3.4, "sq": 1.10, "arm": [0.1, 1.0, 0.5], "ver": [0.1, 1.0, 0.5]}, "juichB": {"sq": 0.92, "arm": [0.2, 0.8, 0.9], "ver": [0.2, 0.8, 0.9]},
	"schrikA": {"op": 2.0, "sq": 1.14, "knik": -0.10, "arm": [0.3, 0.6, 0.9], "ver": [0.3, 0.6, 0.9]}, "schrikB": {"sq": 1.04, "knik": -0.06, "arm": [0.4, 0.3, 0.9], "ver": [0.4, 0.3, 0.9]}, "sip": {"sq": 0.90, "knik": 0.16},
	"wijs": {"ver": [1.0, 0.3, 0.6]}, "wuifA": {"ver": [0.1, 1.0, 0.7]}, "wuifB": {"ver": [0.5, 0.6, 1.0]}, "zit": {"sq": 0.80},
	"loopA": {"been": [2.2, -2.0], "scheef": 0.05, "knik": 0.05}, "loopM": {"op": 0.5, "sq": 1.02}, "loopB": {"been": [-2.0, 2.2], "scheef": -0.05, "knik": 0.05}, "hap1": {"knik": 0.20, "sq": 0.97}, "hap2": {"knik": 0.30, "sq": 0.93},
	"slaaptA": {"sq": 0.72, "knik": 0.10, "vaag": 1.25}, "slaaptB": {"sq": 0.76, "knik": 0.08, "vaag": 1.15}, "wordt1": {"vaag": 0.70}, "wordt2": {"vaag": 0.42}, "wordt3": {"vaag": 0.16},
}

func _init(_pak := "") -> void:
	groot = 1.0
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": MIST[3], "d": MIST[4], "e": MIST[2], "l": MIST[1]},
		"loop": [0.9, 0.30, 1.4], "staat": "twee", "plek": "marktplein",
		"eigen": {"wordt1": {}, "wordt2": {}, "wordt3": {}}, "ook": {"wordt": "wordt1"},
	}

func _begin(naam: String) -> Dictionary: return STIL.merged(DOE.get(naam, {}), true)

func model() -> void:
	var s := doet
	var h: float = s["sq"]
	var w := 1.0 / sqrt(h)
	var t := _stelsel(Vector3(0, float(s["op"]), 0), s["knik"], (0.44 if not achter else -0.34) + float(s["draai"]) * (1.0 if not achter else -1.0), s["scheef"])
	_T = t
	_bol(Vector3(0, 7.6 * h, 0), Vector3(6.4 * w, 7.2 * h, 6.8 * w), MIST[3], "kop")
	_bol(Vector3(0.8, 15.4 * h, 0), Vector3(5.6 * w, 5.4 * h, 5.8 * w), MIST[3], "kop", 2.4)
	_bol(Vector3(-0.4, 19.8 * h, -2.9), Vector3(2.6, 2.9, 2.6), MIST[3], "kop", 1.6)                     # twee bobbels: oren? een hoed?
	_bol(Vector3(-0.6, 18.9 * h, 3.0), Vector3(2.5, 2.3, 2.5), MIST[3], "kop", 1.6)
	var b: Array = s["been"]
	for i in 2:
		var kant := 1.0 if i == 0 else -1.0
		_staf(Vector3(0, 4.0 * h, kant * 3.0), Vector3(0.6 + float(b[i]), 1.4, kant * 3.4), 2.7, 2.3, MIST[3], "kop", 1.0)
		var v: Array = s["arm"] if i == 0 else s["ver"]
		var van := Vector3(0.4, 11.0 * h, kant * 5.0)
		var naar := van + (Vector3(0.3, -1.0, kant * 0.45) if v.is_empty() else Vector3(v[0], v[1], float(v[2]) * kant)).normalized() * 6.4
		_staf(van, naar, 2.2, 1.7, MIST[3], "kop", 1.0)
	_wijs("kop", Vector3(0.8, 15.4 * h, 0))
	_wijs("oog", Vector3(5.0 * w, 16.0 * h, 3.4 * w))
	_wijs("oog_ver", Vector3(5.4 * w, 16.0 * h, -1.0 * w))
	_wijs("bek", Vector3(6.0 * w, 13.6 * h, 0))
	_wijs("rug", Vector3(-4.0, 11.0 * h, 0))
	_T = Transform3D.IDENTITY
	_ruim.append(Vector3(0, 26.0, 0))

func _gezicht(_img: Image, _z: Dictionary, _o: Vector2i, _spiegel: bool) -> void: pass

func plaat(naam: String, rot: int) -> Art.Plaat:
	_rot_nu = rot
	var pl := super(naam, rot)
	return Art.Plaat.new(_vervaag(pl, float(doet["vaag"])), pl.dx, pl.dy)

## Van binnen naar buiten steeds lichter en steeds meer gaatjes.
func _vervaag(pl: Art.Plaat, vaag: float) -> Image:
	var bron: Image = pl.img.duplicate()
	bron.convert(Image.FORMAT_RGBA8)
	var b := bron.get_width()
	var h := bron.get_height()
	var ver := PackedFloat32Array()                                                                          # hoe ver van de rand, in beeldpunten
	ver.resize(b * h)
	for y in h: for x in b: ver[y * b + x] = 99.0 if bron.get_pixel(x, y).a > 0.0 else 0.0
	for ronde in 2:
		for yy in h: for xx in b:
			var x := xx if ronde == 0 else b - 1 - xx
			var y := yy if ronde == 0 else h - 1 - yy
			var i := y * b + x
			if ver[i] == 0.0: continue
			var r := 1 if ronde == 1 else -1
			var k := ver[i]
			for q: Array in [[r, 0, 1.0], [0, r, 1.0], [r, r, 1.41], [-r, r, 1.41]]:
				var nx: int = x + int(q[0])
				var ny: int = y + int(q[1])
				k = minf(k, (ver[ny * b + nx] if nx >= 0 and ny >= 0 and nx < b and ny < h else 0.0) + float(q[2]))
			ver[i] = k
	var uit := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var breed := 9.5 * vaag
	var oog: Array = []
	if not achter: for n: String in ["oog", "oog_ver"]: if _punt.has(n): oog.append(_naar(_punt[n], 0))
	for y in h: for x in b:
		var v := ver[y * b + x]
		if v <= 0.0: continue
		var px := x + pl.dx
		var py := y + pl.dy
		var dek := clampf(v / maxf(breed, 0.8), 0.0, 1.0)
		var drempel := (float(BAYER[posmod(py, 4) * 4 + posmod(px, 4)]) + 0.5) / 16.0
		if dek < 1.0 and dek <= drempel: continue
		var tint := clampf(dek * 2.6 + (float(y) / h) * 1.6 + (drempel - 0.5) * 0.7 - 0.2, 0.0, 4.0)
		for o: Vector3 in oog:                                                                              # twee lichte plekken
			var ox := o.x if _rot_nu in [0, 1] else -o.x
			var af := Vector2(px + 0.5 - ox, (py + 0.5 - o.y) * 0.85).length()
			if af < 2.9: tint = minf(tint, 1.0 if af < 1.7 or drempel < 0.5 else 2.0)
		var k: Color = MIST[int(round(tint))]
		k.a = 0.94
		uit.set_pixel(x, y, k)
	return uit

var _rot_nu := 0

func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt.get(k, _punt["rug"]), 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
