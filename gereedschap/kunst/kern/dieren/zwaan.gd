# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/_kou.gd"
## ZWAAN, voor alle spellen: een danseres met een kromme poot en een grote mond. Wit, met een lange hals in een bocht, een knotje van veren, een oranje snavel met een zwarte knobbel, een roze tutu, en roze balletschoenen.
## Haar ene poot is recht, de andere heeft een knik naar buiten; die zie je in elke houding, en ze danst er gewoon op. Praat ze, dan gaat haar snavel verder open dan je voor mogelijk houdt.
##   sistA en sistB     haar grapje: haar hals trekt terug (A), en schiet naar voren met haar snavel wijd open en haar vleugels hoog (B): SSSS
##   danstA en danstB   op haar rechte poot, de kromme opgetrokken, haar vleugels als een boog boven haar kop
## Hoe haar vleugels in elkaar zitten is afgekeken van de gans (gast/gans.gd). Een houding is een regel in DOE (alleen wat anders is dan in STIL). Maten: x naar voren, y omhoog, z opzij (+ = de kant die je ziet), vanaf het voetpunt.
const ZWART := Color("#3D3A47")
const POOT_ := Color("#55505E")
const ROZE := Color("#F4A3BE")
const ROZE_D := Color("#DB7C9F")
const ROZE_L := Color("#FBD3DF")
const KEEL := Color("#8C3A4A")

## op: van de vloer; laag: het lijf zakt; helt (+ = voorover); rol: opzij; hals: twee punten waar hij langs gaat [vooruit, omhoog] vanaf haar borst; kop: waar haar kop is [vooruit, omhoog]; knik (+ = snavel omlaag), draai (erbij) en scheef; bek: hoe ver open;
## dicht en ver: [] = vleugel dicht, anders waar hij heen wijst [vooruit, omhoog, opzij]; rond: de vleugels als een boog boven haar kop; krom en recht: de voet van elke poot [vooruit, omhoog, opzij] erbij; knie: hoe ver de knik naar buiten staat; tutu: hoe ver hij opwaait; sist: streepjes uit haar snavel
const STIL := {"stand": "op", "op": 0.0, "laag": 0.0, "helt": 0.0, "rol": 0.0, "hals": [[3.8, 3.6], [-2.6, 8.8]], "kop": [1.2, 14.2], "knik": -0.04, "draai": 0.0, "scheef": 0.0, "bek": 0.0, "dicht": [], "ver": [], "rond": false,
	"krom": [0.0, 0.0, 0.0], "recht": [0.0, 0.0, 0.0], "knie": 1.0, "tutu": 0.0, "sist": 0, "til": 0.0, "bol": 0.0}
const HOOG := [-0.40, 1.15, 0.35]
const DOE := {
	"rust": {}, "knipper": {}, "kijk": {"hals": [[3.2, 4.2], [-2.4, 9.8]], "kop": [0.8, 15.6], "draai": -0.46, "scheef": -0.12, "knik": -0.02},
	"praatA": {"bek": 3.8, "kop": [1.6, 15.2], "knik": -0.18, "ver": [0.80, 0.30, 0.80], "til": 0.6}, "praatB": {"bek": 1.3, "kop": [1.3, 14.0], "knik": 0.04, "ver": [0.72, -0.20, 0.85]},
	"wijs": {"ver": [1.0, 0.34, 0.60], "helt": 0.05, "kop": [1.5, 14.6]}, "wuifA": {"ver": [0.15, 1.0, 0.95], "bek": 1.4, "scheef": 0.08, "rol": 0.04}, "wuifB": {"ver": [0.55, 0.55, 1.05], "bek": 1.4, "scheef": 0.02},
	"blijA": {"dicht": [-0.2, 0.10, 1.0], "ver": [0.1, 0.15, 1.0], "bek": 1.8, "scheef": 0.13, "rol": 0.05, "krom": [1.6, 1.4, 1.2]}, "blijB": {"op": 1.4, "dicht": [-0.2, 0.55, 1.0], "ver": [0.1, 0.65, 1.0], "bek": 1.8, "scheef": -0.10, "rol": -0.04, "tutu": 0.8},
	"juichA": {"op": 4.0, "dicht": HOOG, "ver": [0.25, 1.0, 0.85], "bek": 3.4, "knik": -0.30, "kop": [1.0, 15.6], "tutu": 2.0, "krom": [-1.4, 0.8, 2.0], "recht": [1.2, 0.4, -0.6]}, "juichB": {"dicht": [-0.2, 0.45, 1.0], "ver": [0.1, 0.60, 1.0], "bek": 2.2, "knik": -0.16, "tutu": 0.6},
	"schrikA": {"op": 2.8, "hals": [[1.2, 5.2], [0.2, 11.6]], "kop": [0.4, 17.4], "bek": 2.6, "knik": -0.04, "dicht": [-0.35, 0.75, 1.0], "ver": [0.15, 0.75, 1.0], "tutu": 2.4, "krom": [1.4, 0.0, 1.0]}, "schrikB": {"hals": [[1.6, 5.0], [0.2, 11.0]], "kop": [0.4, 16.4], "bek": 1.8, "dicht": [-0.3, 0.15, 1.0], "ver": [0.1, 0.2, 1.0], "tutu": 1.0},
	"sip": {"laag": 0.8, "hals": [[4.2, 2.8], [5.0, 7.6]], "kop": [6.2, 8.8], "knik": 0.46, "til": -0.4, "tutu": -0.8},
	"zit": {"stand": "zit"}, "slaaptA": {"stand": "zit", "hals": [[4.4, 2.0], [4.0, 5.4]], "kop": [3.4, 6.6], "knik": 0.50, "draai": 0.10}, "slaaptB": {"stand": "zit", "hals": [[4.4, 2.2], [4.0, 5.9]], "kop": [3.4, 7.2], "knik": 0.46, "draai": 0.10, "bol": 0.5},
	"hap1": {"helt": 0.36, "hals": [[5.6, 0.8], [9.0, -5.0]], "kop": [9.6, -11.4], "knik": 0.30, "bek": 1.0}, "hap2": {"helt": 0.46, "hals": [[5.6, 0.2], [9.2, -6.6]], "kop": [9.6, -14.6], "knik": 0.52, "bek": 0.3},
	"loopA": {"rol": 0.10, "scheef": -0.05, "kop": [1.8, 13.9], "krom": [2.6, 1.2, 0.0], "recht": [-1.8, 0.0, 0.0], "tutu": 0.5}, "loopM": {"op": 0.8, "recht": [0.4, 1.4, 0.0], "kop": [1.3, 14.8]}, "loopB": {"rol": -0.07, "scheef": 0.04, "kop": [1.8, 13.9], "recht": [2.8, 1.0, 0.0], "krom": [-1.8, 0.0, 0.0], "tutu": 0.5},
	"sistA": {"helt": -0.12, "hals": [[4.6, 2.0], [-4.0, 6.2]], "kop": [-0.6, 11.6], "knik": 0.16, "bek": 0.9, "dicht": [-0.55, 0.50, 0.9], "ver": [-0.10, 0.60, 0.9], "tutu": 0.8}, "sistB": {"helt": 0.10, "hals": [[4.6, 4.4], [7.4, 8.6]], "kop": [12.0, 10.4], "knik": -0.04, "draai": -0.16, "bek": 4.4, "dicht": HOOG, "ver": [-0.10, 1.1, 0.7], "tutu": 2.4, "sist": 1},
	"danstA": {"op": 0.5, "rond": true, "krom": [0.8, 6.6, -3.0], "knie": 1.35, "kop": [0.8, 13.6], "scheef": 0.16, "knik": -0.06, "tutu": 1.4}, "danstB": {"op": 0.5, "rond": true, "krom": [0.2, 6.0, -2.4], "knie": 1.55, "kop": [1.4, 13.6], "scheef": -0.16, "knik": -0.04, "draai": -0.5, "tutu": 2.4, "rol": 0.04},
}

func _init() -> void: groot = 0.97
func stil() -> Dictionary: return STIL
func doe() -> Dictionary: return DOE

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#FCFAF6"), "d": Color("#D9DEEA"), "e": Color("#F28E45"), "l": Color("#FFFFFF")},
		"loop": [1.0, 0.36, 1.4], "staat": "twee", "plek": "pontkade",
		"eigen": {"sistA": {"oog": 2}, "sistB": {"oog": 0}, "danstA": {"oog": 3}, "danstB": {"oog": 3}},
		"ook": {"sist": "sistA", "danst": "danstA"},
	}

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	s = p
	_los = []
	if achter and s["naam"] in ["wijs", "wuifA", "wuifB", "praatA", "praatB"]: s = s.merged({"ver": s["dicht"], "dicht": s["ver"]}, true)      # het gebaar aan de kant die je ziet
	var zit: bool = s["stand"] == "zit"
	var op: float = s["op"]
	var hoog := (18.2 if not zit else 5.8) - float(s["laag"]) + op
	var lijf := _stelsel(Vector3(-1.0, hoog, 0), float(s["helt"]) - 0.42, 0.06 if not achter else 0.0, s["rol"])
	_romp(lijf)
	_tutu(Transform3D(Basis(Vector3.BACK, -float(s["helt"]) * 0.5) * Basis(Vector3.RIGHT, float(s["rol"]) * 1.4), Vector3(-0.6, hoog - 2.9, 0)))
	_poten(hoog, zit, op)
	var a := lijf * Vector3(4.4, 3.0, 0)
	var kop := a + Vector3(s["kop"][0], s["kop"][1], 0)
	if achter: kop.x -= 0.6
	_hals(a, kop)
	var t := _stelsel(kop, s["knik"], (0.44 if not achter else -0.30) + float(s["draai"]) * (1.0 if not achter else -1.0), s["scheef"])
	for kant: float in [-1.0, 1.0]:
		if s["rond"]: _vleugel_rond(lijf, kant, kop); continue
		var w: Array = s["ver"] if kant < 0.0 else s["dicht"]
		if w.is_empty(): _vleugel_dicht(lijf, kant)
		else: _vleugel_open(lijf, kant, Vector3(w[0], w[1], w[2] * kant))
	_kop(t)
	_T = lijf
	_wijs("rug", Vector3(-3.0, 5.0, 0))
	_T = Transform3D.IDENTITY
	for r: Vector3 in [Vector3(8, 44, -8), Vector3(-8, 44, 8), Vector3(12, 0, 12)]: _ruim.append(r)

func _romp(t: Transform3D) -> void:
	_T = t
	var b: float = s["bol"]
	_bol(Vector3(-0.2, 0, 0), Vector3(6.4, 5.0 + b, 5.0 + b * 0.5), C["b"], "lijf")
	_bol(Vector3(3.4, 1.4, 0), Vector3(4.2, 4.7 + b * 0.4, 4.5 + b * 0.4), C["b"], "lijf", 3.0)
	for i in [-1, 1, 0]:                                                       # een puntig staartje boven haar tutu uit
		var w := Vector3(-1.0, 0.62 - absf(i) * 0.2, i * 0.40).normalized()
		_blad(Vector3(-5.6, 2.4, i * 1.0) + w * 2.2, w, Vector3(0, 0, 1), Vector3(3.4, 1.4, 0.9), C["b"] if i == 0 else C["d"], "staart", 0.3)

## De tutu: twee lagen tule met plooien, als een bloem die plat om haar middel staat.
func _tutu(t: Transform3D) -> void:
	var op: float = s["tutu"]
	for laag in 2:
		var r: float = [10.4, 8.0][laag]
		var n: int = [22, 18][laag]
		_T = t * Transform3D(Basis.IDENTITY, Vector3(0, laag * 1.1, 0))
		_bus(Vector3(0, 0.3, 0), 0.45, r * 0.72, r * 0.45, [ROZE, ROZE_D][laag], "tutu%d" % laag, 0.3)
		for i in n:
			var a := TAU * (i + laag * 0.5) / n
			var w := Vector3(cos(a), 0, sin(a))
			var om := -0.9 + op * (0.55 + 0.45 * sin(a * 3.0 + 1.0)) + (0.45 if i % 2 == 0 else -0.25)           # plooi voor plooi op en neer
			var lang := Vector3(w.x, om / r, w.z)
			_blad(lang * r * 0.62 + Vector3(0, 0.5, 0), lang, Vector3(-w.z, 0, w.x), Vector3(r * 0.40, 1.75 - laag * 0.15, 0.42), [ROZE_L, ROZE][(i + laag) % 2], "tutu%d" % laag, 0.1)
	_T = t
	_bus(Vector3(0.2, 2.6, 0), 0.8, 5.3, 5.2, ROZE_D, "lint", 0.4)

## Een rechte poot, en een kromme: die heeft een knik naar buiten en een dikke knie. Aan allebei een balletschoen met linten.
func _poten(hoog: float, zit: bool, op: float) -> void:
	_T = Transform3D.IDENTITY
	for kant: float in [-1.0, 1.0]:
		var krom := kant > 0.0
		var g := "poot%d" % kant
		var q: Array = s["krom"] if krom else s["recht"]
		var van := Vector3(-0.4, hoog - 4.0, kant * 2.3)
		var naar := Vector3(0.0 + q[0], 1.3 + q[1] + op * 0.9, kant * (3.0 + q[2]))
		var knie := van.lerp(naar, 0.5)
		if zit:
			van = Vector3(2.0, 3.6, kant * 2.8)
			naar = Vector3(13.4, 1.8, kant * 4.6) if not krom else Vector3(11.6, 1.8, 3.4)
			knie = Vector3(7.8, 2.4, kant * 3.8) if not krom else Vector3(8.0, 3.4, 8.2)
		elif krom: knie += Vector3(-0.6, 0.6, 4.2 * float(s["knie"]))
		if achter and not zit and kant < 0.0: naar.x -= 2.0; knie.x -= 1.0; van.x -= 1.0          # dan staat ze ook van achteren op twee poten
		_staf(van, knie, 1.2, 1.05, POOT_, g)
		if krom: _bol(knie, Vector3.ONE * 1.7, POOT_, g, 0.4)
		_staf(knie, naar, 1.05, 0.95, POOT_, g, 0.3)
		for u: float in [0.45, 0.72]: _kleur(knie.lerp(naar, u), Vector3.ONE * 1.15 * Vector3(1.4, 0.5, 1.4), ROZE, g)
		var punt := Vector3(1.0, 0.0, kant * (0.10 if not krom else -0.34)).normalized()
		if zit: _schoen(naar, Vector3(0.35, 1.0, 0), g)
		elif (krom and float(q[1]) > 2.0) or op > 2.0: _schoen(naar, Vector3(0.45, -1.0, 0).normalized(), g)            # van de vloer: gestrekte tenen
		else: _schoen(naar + Vector3(0, -0.4, 0), punt, g)

func _schoen(m: Vector3, r: Vector3, g: String) -> void:
	r = r.normalized()
	_staf(m - r * 0.8, m + r * 2.9, 1.35, 1.1, ROZE, g + "s")
	_bol(m + r * 3.1, Vector3(1.25, 1.1, 1.35), ROZE_L, g + "s", 0.5)

func _hals(a: Vector3, kop: Vector3) -> void:
	var l: Array = [[a, 4.0]]
	for i in 2: l.append([a + Vector3(s["hals"][i][0], s["hals"][i][1], 0), [3.0, 2.2][i]])
	l.append([kop + Vector3(-0.9, -1.0, 0), 2.1])
	_slang(l, C["b"], "lijf", 12, 1.2)

# ------------------------------------------------------------------------------ vleugels

func _vleugel_dicht(t: Transform3D, kant: float) -> void:
	var g := "vleugel%d" % kant
	var til: float = s["til"]
	_T = t * Transform3D(Basis(Vector3.RIGHT, -kant * (0.10 + til * 0.30)) * Basis(Vector3.BACK, 0.16 - til * 0.1), Vector3(2.0, 2.0 + til * 0.5, kant * (4.4 + maxf(til, 0.0) * 0.4)))
	_blad(Vector3(-5.4, -0.9, 0.0), Vector3(-1, 0.22, -kant * 0.08), Vector3(0, 1, 0), Vector3(4.6, 1.6, 0.9), C["d"], g + "b")
	_blad(Vector3(-3.8, 0.9, 0.0), Vector3(-1, 0.34, -kant * 0.08), Vector3(0, 1, 0), Vector3(4.8, 1.8, 0.9), C["d"], g + "c")
	_blad(Vector3(-2.2, 0.2, kant * 0.5), Vector3(-1, 0.22, 0), Vector3(0, 1, kant * 0.12), Vector3(5.0, 3.0, 1.5), C["b"], g)

func _vleugel_open(t: Transform3D, kant: float, w: Vector3) -> void:
	var g := "vleugel%d" % kant
	_T = t * Transform3D(Basis(Vector3.BACK, -0.42), Vector3.ZERO)               # haar lijf staat schuin, haar vleugels wijzen gewoon waar ze moeten
	w = w.normalized()
	var naar := Vector3(-1.0, -0.35 if achter or w.y > 0.7 else 0.25, 0.0)
	if absf(w.x) > 0.6: naar = Vector3(0, -1, 0)
	naar = (naar - w * naar.dot(w)).normalized()
	var m := Vector3(2.0, 4.0, kant * 3.8)
	for i in [3, 2, 1, 0]:
		var h: float = [0.0, 0.40, 0.82, 1.24][i]
		var v := w * cos(h) + naar * sin(h)
		var l: float = [4.3, 4.3, 4.0, 3.5][i]
		_blad(m + w * (8.4 - i * 1.7) + v * l * 0.8, v, naar * cos(h) - w * sin(h), Vector3(l, 1.55, 0.8), C["d"] if i % 2 else C["b"], g + "veer%d" % (i % 2), 0.3)
	_blad(m + w * 4.8 + naar * 0.8, w, naar, Vector3(6.0, 2.9, 1.3), C["b"], g)

## Als een boog boven haar kop, zoals een danseres haar armen houdt.
func _vleugel_rond(t: Transform3D, kant: float, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var g := "vleugel%d" % kant
	var a := t * Vector3(3.0, 4.0, kant * 3.8)
	var buiten := Vector3(a.x - 1.0, kop.y - 3.0, kant * 10.4)
	var top := Vector3(a.x - 0.4, kop.y + 9.0, kant * 2.6)
	_slang([[a, 2.1], [Vector3(a.x - 0.6, lerpf(a.y, buiten.y, 0.55), kant * 9.4), 1.9], [buiten + Vector3(0, 4.0, 0), 1.6], [top, 0.7]], C["b"], g, 10, 0.8)
	for i in 4:
		var u := 0.30 + i * 0.18
		var m := buiten.lerp(top, u) + Vector3(-0.6, 1.0, kant * 1.2)
		_blad(m, Vector3(-0.3, 1.0, kant * (0.9 - i * 0.35)), Vector3(1, 0, 0), Vector3(3.0, 1.2, 0.7), C["d"], g + "veer", 0.3)

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0, 0, 0), Vector3(4.1, 3.9, 3.9), C["b"], "kop")
	_bol(Vector3(1.0, -1.2, 0), Vector3(3.6, 2.7, 3.5), C["b"], "kop", 1.4)
	if not achter: _bol(Vector3(3.3, -0.7, 0), Vector3(0.9, 1.9, 2.1), ZWART, "snavelrand")
	# een knotje van veren, met een roze lint
	_bol(Vector3(-1.9, 4.6, 0), Vector3(2.3, 2.1, 2.3), C["b"], "knot")
	_bus(Vector3(-1.6, 3.2, 0), 0.5, 2.4, 2.2, ROZE, "lintje", 0.3)
	_blad(Vector3(-2.8, 6.6, 0.4), Vector3(-0.5, 1, 0.2), Vector3(0, 0, 1), Vector3(1.5, 0.7, 0.5), C["d"], "knot", 0.2)
	_snavel(t)
	_T = t
	_wijs("oog_ver", Vector3(2.5, 1.5, -3.1))
	_wijs("oog", Vector3(2.2, 1.5, 3.2))
	_wijs("blos", Vector3(2.2, -1.3, 3.5))
	_wijs("blos_ver", Vector3(2.6, -1.3, -3.4))

func _snavel(t: Transform3D) -> void:
	var open_: float = s["bek"]
	var e: Color = C["e"]
	_T = t
	if open_ > 0.4:
		_bol(Vector3(4.2, -1.9 - open_ * 0.35, 0), Vector3(2.4, 0.8 + open_ * 0.48, 1.9), KEEL, "keel")
		if open_ > 1.0: _staf(Vector3(4.4, -2.5 - open_ * 0.62, 0), Vector3(7.0 + open_ * 0.25, -1.8 - open_ * 0.52, 0), 0.9, 0.65, TONG, "tong")
	_T = t * _stelsel(Vector3(3.0, -1.5 - open_ * 0.30, 0), open_ * 0.20)
	_bol(Vector3(2.9, -0.7 - open_ * 0.22, 0), Vector3(3.6, 0.85, 1.6), e.darkened(0.14), "onder")
	_T = t * _stelsel(Vector3(2.8, -0.4, 0), 0.10 - open_ * 0.10)
	_bol(Vector3(3.2, -0.3, 0), Vector3(4.1, 1.05, 1.8), e, "snavel")
	_bol(Vector3(1.4, 0.5, 0), Vector3(2.2, 1.4, 1.5), e, "snavel", 1.0)
	_bol(Vector3(7.0, -0.5, 0), Vector3(0.9, 0.7, 1.0), ZWART, "snavelpunt")
	_bol(Vector3(1.7, 1.25, 0), Vector3(1.2, 0.95, 1.0), ZWART, "knobbel")
	_wijs("gaatjes", Vector3(3.7, 0.9, 0))
	_wijs("bek", Vector3(6.6, -0.9, 0))
	if int(s["sist"]):
		var K := {"v": Color("#8A93B4"), "w": Color("#C9CFE2")}
		var S := _scherm(t * Vector3(9.5, -1.4, 0))
		_plakje(S * Vector3(2.4, 1.8, 0), [".....vv", "..vvv..", "vv....."], K)
		_plakje(S * Vector3(3.4, -0.6, 0), ["..vv..vv", "vv..vv.."], K)
		_plakje(S * Vector3(2.4, -3.0, 0), ["vv.....", "..vvv..", ".....vv"], K)

# ------------------------------------------------------------------------------ haar gezicht, in pixels

const OOGKAART := {                   ## [dichtbij, ver]
	0: [[".XXX.", "XXXoX", "XXXoX", "XXXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", ".XX."]],
	-1: [["hhhhh", ".XXX.", "XXXoX", "XXXXX", ".XXX."], ["hhhh", ".XX.", "XXoX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [["ddddd", "ddddd", "XXXoX", "XXXXX", ".XXX."], ["dddd", "dddd", "XXoX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	var K := {"X": Color("#3A3340"), "o": Color.WHITE, "w": Color.WHITE, "h": Color("#E7C6DA"), "d": Color("#D3D6E6"), "r": Color("#F7BCC6"), "n": (C["e"] as Color).darkened(0.38), "b": Color("#9C98AC"), "p": Color("#E3A8C6")}
	if oog != 4:
		_erop(img, z, "blos", [".rrr", "rrrr", ".rr."], K, o, spiegel)
		_erop(img, z, "blos_ver", ["rr", "rr"], K, o, spiegel)
	_rij(img, z, "oog_ver", OOGKAART[oog][1], K, o, spiegel)
	_rij(img, z, "oog", OOGKAART[oog][0], K, o, spiegel)
	if oog != 4:                                  # wimpers, en een beetje kleur op haar oogleden
		var y: int = {0: -1, -1: 0, 1: 0, 2: 1, 3: 1}[oog]
		_erop(img, z, "oog", ["X..", ".X.", "X.."], K, o, spiegel, Vector2i(-3, y - 1))
		_erop(img, z, "oog_ver", [".X", "X."], K, o, spiegel, Vector2i(3, y - 1))
		if oog in [0, 1]: _erop(img, z, "oog", [".ppp."], K, o, spiegel, Vector2i(0, -3)); _erop(img, z, "oog_ver", [".pp."], K, o, spiegel, Vector2i(0, -3))
	if oog == 2 and str(s["naam"]) != "sistA":
		_erop(img, z, "oog", ["...bb", ".bb..", "b...."], K, o, spiegel, Vector2i(0, -4))
		_erop(img, z, "oog_ver", ["bb..", "..b."], K, o, spiegel, Vector2i(0, -5))
	if str(s["naam"]) in ["sistA", "sistB"]:      # boos: wenkbrauwen naar binnen omlaag
		_erop(img, z, "oog", ["XX...", "..XXX"], K, o, spiegel, Vector2i(0, -3))
		_erop(img, z, "oog_ver", ["..XX", "XX.."], K, o, spiegel, Vector2i(0, -3))
	_erop(img, z, "gaatjes", ["n..n"], K, o, spiegel)
