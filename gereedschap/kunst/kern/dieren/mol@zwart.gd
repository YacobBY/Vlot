# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/schildpad@tram.gd"
## MOL, de getuige onder Praatum (Klopt, het latere verhaal *Er klopt iets*): hij heeft alles gehoord en niets gezien. Klein en fluweelzwart, met roze handen als schepjes, een lange neus en zijn ogen altijd dicht.
## Hij slaapt slecht, dus hij loopt in zijn pyjama. Op zijn voorhoofd zit een slaapmasker; dat doet hij voor als hij gaat slapen, al ziet hij dan niets minder.
##   luistert (A en B)  zijn hele neus draait naar het geluid, met een hand achter zijn oor
##   voelt (A en B)     zijn hand plat op de grond, zijn hoofd scheef: daar voelt hij hoe laat het is
##   adem (A en B)      hij houdt zijn adem in, met bolle wangen en zijn handen voor zijn mond
## In zijn molshoop is hij `mol@hoop`, en met troffel en bril, in Tenzij, `mol@tegel`. Hij is iemand anders dan mol.gd (Stoer, met de blauwe helm, uit Leesspel).
## Hoe hij van voren en van achteren apart gebouwd wordt, en hoe een houding een regel in een tabel is, komt van schildpad@tram.gd. Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet).
const ZWART := Color("#4A4661")
const ZWART_D := Color("#34304A")
const ZWART_L := Color("#6B6585")
const SNUIT := Color("#8F87A8")
const ROZE := Color("#F0A79C")
const ROZE_D := Color("#D87F7B")
const NAGEL := Color("#FCE9DC")
const PYJ := Color("#A9CDBD")
const PYJ_L := Color("#EEF3E4")
const PYJ_D := Color("#7FA99A")
const MASKER := Color("#8E9FD2")
const MASKER_L := Color("#D5DCF2")
const MASKER_D := Color("#6676AC")

const ARMEN := {
	"netjes": [Vector3(1.0, 3.8, 5.6), Vector3(4.4, 4.0, 5.0)], "zit": [Vector3(1.0, 3.8, 5.4), Vector3(4.6, 4.2, 4.2)],
	"praat": [Vector3(1.6, 5.0, 5.8), Vector3(5.0, 8.0, 6.8)], "praat_laag": [Vector3(1.6, 4.4, 5.8), Vector3(5.6, 5.6, 6.2)],
	"wijst": [Vector3(3.2, 6.2, 5.0), Vector3(7.8, 7.4, 6.6)],
	"zwaaitA": [Vector3(0.6, 8.0, 7.4), Vector3(1.0, 12.6, 9.6)], "zwaaitB": [Vector3(0.8, 7.0, 7.6), Vector3(2.2, 10.2, 11.0)],
	"juichtA": [Vector3(0.4, 8.6, 7.2), Vector3(0.8, 13.8, 9.4)], "juichtB": [Vector3(0.6, 7.6, 7.4), Vector3(1.4, 11.6, 10.4)],
	"schrikt": [Vector3(1.8, 5.6, 6.0), Vector3(3.4, 9.4, 6.6)], "slap": [Vector3(0.4, 3.4, 5.2), Vector3(1.6, 0.2, 5.0)],
	"hap": [Vector3(2.0, 4.6, 5.4), Vector3(5.6, 7.0, 2.4)], "oor": [Vector3(-0.2, 8.0, 7.2), Vector3(0.6, 11.8, 6.6)], "mondje": [Vector3(2.2, 5.4, 5.6), Vector3(5.8, 7.6, 2.6)],
	"plat": [Vector3(5.0, 4.4, 5.8), Vector3(8.8, 1.9, 5.0)], "knie": [Vector3(3.4, 3.0, 5.6), Vector3(5.2, 0.4, 4.4)],
	"stapt": [Vector3(1.6, 4.0, 5.4), Vector3(4.6, 3.8, 5.2)], "stapt_ver": [Vector3(-0.6, 4.0, 5.8), Vector3(-0.8, 1.4, 6.4)],
}
## neus: waar zijn neus heen draait, [opzij (+ = naar jou toe), omhoog]; bol: bolle wangen; masker: 1 = voor zijn ogen.
const HOUD := {
	"kijk": {"draai": -0.28, "kop": [0.2, 0.4, -0.3], "scheef": 0.08, "neus": [-1.4, 0.9]},
	"praatA": {"arm": ["netjes", "praat"], "kop": [0.1, 0.4, 0.0], "knik": -0.10, "neus": [0.0, 0.5]}, "praatB": {"arm": ["netjes", "praat_laag"], "knik": 0.03, "neus": [0.3, 0.0]},
	"wijs": {"arm": ["netjes", "wijst"], "helt": 0.05, "kop": [0.3, 0.2, 0.0], "neus": [-0.8, 0.3]},
	"wuifA": {"arm": ["netjes", "zwaaitA"], "scheef": 0.08}, "wuifB": {"arm": ["netjes", "zwaaitB"], "scheef": -0.04},
	"blijA": {"scheef": 0.12, "zij": 0.06, "kop": [0.1, 0.3, 0.0], "neus": [0.0, 1.0]}, "blijB": {"scheef": -0.10, "zij": -0.05, "op": 1.0, "kop": [0.1, 0.4, 0.0], "neus": [0.0, 1.5]},
	"juichA": {"arm": "juichtA", "op": 2.8, "knik": -0.16, "kop": [0.0, 0.5, 0.0], "neus": [0.0, 1.2], "voetd": [-0.6, 0.0], "voetv": [0.8, 0.4]}, "juichB": {"arm": "juichtB", "knik": -0.08, "kop": [0.0, 0.3, 0.0], "neus": [0.0, 0.8]},
	"schrikA": {"arm": "schrikt", "op": 2.2, "helt": -0.12, "kop": [-0.5, 1.0, 0.0], "neus": [0.0, 2.0]}, "schrikB": {"arm": "schrikt", "helt": -0.08, "kop": [-0.5, 0.5, 0.0], "neus": [0.0, 1.5]},
	"sip": {"arm": "slap", "helt": 0.12, "kop": [0.9, -1.2, 0.0], "knik": 0.26, "neus": [0.0, -1.4]},
	"zit": {"stand": "zit", "arm": "zit"}, "zit_praatA": {"als": "zit", "arm": ["zit", "praat"], "kop": [0.1, 0.4, 0.0], "knik": -0.10, "neus": [0.0, 0.5]}, "zit_praatB": {"als": "zit", "arm": ["zit", "praat_laag"]},
	"hap1": {"arm": "hap", "knik": 0.12, "kop": [0.3, -0.3, 0.0], "neus": [0.0, 1.0]}, "hap2": {"arm": "hap", "knik": 0.20, "kop": [0.5, -0.6, 0.0], "neus": [0.0, 1.4]},
	"slaaptA": {"stand": "zit", "arm": "zit", "helt": 0.06, "kop": [0.4, -1.0, 0.3], "knik": 0.06, "scheef": 0.18, "masker": 1, "neus": [0.0, 0.0]}, "slaaptB": {"stand": "zit", "arm": "zit", "helt": 0.04, "kop": [0.4, -0.4, 0.3], "knik": 0.0, "scheef": 0.18, "masker": 1, "neus": [0.0, 0.9]},
	"loopA": {"arm": ["stapt_ver", "stapt"], "voetd": [2.0, 0.6], "voetv": [-1.8, 0.0], "zij": 0.06, "helt": 0.06, "neus": [-0.6, 0.2]}, "loopM": {"voetd": [0.3, 0.9], "op": 0.4, "helt": 0.05}, "loopB": {"arm": ["stapt", "stapt_ver"], "voetd": [-1.8, 0.0], "voetv": [2.0, 0.6], "zij": -0.05, "helt": 0.06, "neus": [0.6, 0.2]},
	"luistertA": {"arm": ["oor", "netjes"], "draai": -0.16, "scheef": 0.16, "kop": [0.1, 0.6, 0.0], "knik": -0.12, "neus": [-2.6, 1.4]}, "luistertB": {"arm": ["oor", "netjes"], "draai": -0.02, "scheef": 0.06, "kop": [0.1, 0.8, 0.0], "knik": -0.16, "neus": [1.5, 2.3]},
	"voeltA": {"arm": ["plat", "knie"], "helt": 0.62, "kop": [0.6, -3.2, 0.9], "knik": 0.16, "scheef": 0.46, "neus": [-0.8, 0.0]}, "voeltB": {"arm": ["plat", "knie"], "helt": 0.66, "kop": [0.6, -3.6, 1.1], "knik": 0.20, "scheef": 0.56, "neus": [0.8, 0.6]},
	"ademA": {"arm": "mondje", "bol": 1.0, "kop": [-0.2, 0.5, 0.0], "neus": [0.0, 1.7]}, "ademB": {"arm": "mondje", "bol": 1.25, "kop": [-0.2, 0.7, 0.0], "scheef": 0.05, "neus": [0.0, 2.1]},
}

func _init() -> void:
	BOUW = {"groot": 0.98, "hoog": 4.2, "zit": 3.0, "nek": 0.4, "draai": 0.44}
	groot = BOUW["groot"]

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": ZWART, "d": ZWART_D, "e": ROZE, "l": ZWART_L},
		"loop": [0.8, 0.34, 1.4], "staat": "twee", "plek": "praatplein",
		"alleen_voor": ["zit_praatA", "zit_praatB", "voeltA", "voeltB", "ademA", "ademB"],
		"eigen": {"luistertA": {}, "luistertB": {}, "voeltA": {}, "voeltB": {}, "ademA": {"oog": 2}, "ademB": {"oog": 2}, "zit_praatA": {"mond": 3}, "zit_praatB": {}},
		"ook": {"luistert": "luistertA", "voelt": "voeltA", "adem": "ademA"},
	}

func doe() -> Dictionary: return HOUD
func armen() -> Dictionary: return ARMEN

# ------------------------------------------------------------------------------ lijf

func _schild(_t: Transform3D) -> void: pass

## Zijn pyjama: strepen van boven naar beneden, een kraag en twee knopen.
func _kleed(t: Transform3D, _zit: bool) -> void:
	_T = t
	_bol(Vector3(0, 0.2, 0), Vector3(4.5, 3.7, 4.8), PYJ, "lijf")
	_bol(Vector3(0.1, 3.8, 0), Vector3(4.6, 5.0, 4.9), PYJ, "lijf", 2.0)
	_bol(Vector3(0.1, 7.0, 0), Vector3(3.8, 2.6, 4.2), PYJ, "lijf", 1.6)
	for i in 5: _kleur(Vector3(0, 3.0, (i - 2) * 2.15), Vector3(9, 14, 0.50), PYJ_L, "lijf")
	_staf(Vector3(3.4, 8.2, -2.6), Vector3(4.6, 7.0, 0), 0.9, 0.7, PYJ_L, "kraag", 0.4)
	_staf(Vector3(3.4, 8.2, 2.6), Vector3(4.6, 7.0, 0), 0.9, 0.7, PYJ_L, "kraag", 0.4)
	for y: float in [1.4, 4.2]: _bol(Vector3(4.55 if y > 2.0 else 4.4, y, 0), Vector3.ONE * 0.62, PYJ_D, "knoop")
	_T = Transform3D.IDENTITY

func _nek(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	_staf(t * Vector3(0.2, 7.6, 0), kop + Vector3(-0.2, 0.0, 0), 3.2, 3.9, ZWART, "nek", 0.8)

func _benen(heup: Vector3, zit: bool) -> void:
	_T = Transform3D.IDENTITY
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		if zit:
			_staf(heup + Vector3(0.8, -0.8, kant * 2.2), Vector3(5.0, 1.6, kant * 2.8), 2.0, 1.7, PYJ, g)
			_staf(Vector3(6.0, 0.9, kant * 2.9), Vector3(6.6, 3.0, kant * 3.1), 1.3, 1.1, ROZE, "voet%d" % kant)
			continue
		var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
		var v := Vector3(0.4 + float(q[0]), float(q[1]) + float(s["op"]) * 0.8, kant * 2.4)
		_staf(heup + Vector3(0.0, -0.6, kant * 2.0), v + Vector3(-0.1, 1.5, 0), 2.0, 1.75, PYJ, g)
		_kleur(v + Vector3(-0.1, 0.7, 0), Vector3(3.0, 0.7, 3.0), PYJ_L, g)
		_staf(v + Vector3(-0.5, 0.8, 0), v + Vector3(2.6, 0.7, kant * 0.4), 1.05, 1.0, ROZE, "voet%d" % kant, 0.3)

func mouw() -> Color: return PYJ

func _arm(t: Transform3D, a: Array, kant: float) -> void:
	_T = t
	var sp := Vector3(1, 1, kant)
	var e := (a[0] as Vector3) * sp
	var h := (a[1] as Vector3) * sp
	var r := (h - e).normalized()
	var g := "arm%d" % kant
	var van := Vector3(0.2, 6.6, 3.6) * sp
	_staf(van, e, 1.75, 1.60, mouw(), g)
	_staf(e, e.lerp(h, 0.45), 1.60, 1.55, mouw(), g, 0.3)
	_kleur(e.lerp(h, 0.48), Vector3.ONE * 1.5, PYJ_L if mouw() == PYJ else mouw(), g)
	_schep(h, r, kant)
	_T = Transform3D.IDENTITY

## Een roze hand als een schepje: breed en plat, met vijf lichte nagels.
func _schep(h: Vector3, r: Vector3, kant: float) -> void:
	var g := "hand%d" % kant
	var plat := Vector3(0.55, 0.15, kant * 0.8 if not achter else -kant * 0.8)                              # de kant waar zijn handpalm heen kijkt
	var op := (Vector3.UP * 0.5 + r).normalized()
	var opzij := op.cross(plat).normalized()
	_blad(h + op * 0.9, op, opzij, Vector3(2.1, 2.1, 1.15), ROZE, g)
	for i in 5:
		var hk := (i - 2) * 0.42
		var w := op * cos(hk) + opzij * sin(hk)
		_staf(h + op * 0.7 + w * 1.6, h + op * 0.7 + w * (3.0 - absf(i - 2.0) * 0.22), 0.62, 0.36, NAGEL, "nagel%d" % kant, 0.1)

# ------------------------------------------------------------------------------ zijn kop, met een neus die draait

func _kop(t: Transform3D) -> void:
	_T = t
	var mo := int(p["mond"])
	var q: Array = s.get("neus", [0.0, 0.0])
	var bol: float = s.get("bol", 0.0)
	_bol(Vector3(-0.3, 1.2, 0), Vector3(4.9, 4.5, 5.0), ZWART, "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(2.2, -0.8, kant * (2.5 + bol * 0.7)), Vector3(2.2 + bol * 0.7, 2.0 + bol * 0.7, 1.9 + bol * 0.9), ZWART, "kop", 1.2)
	if bol > 0.0: for kant: float in [-1.0, 1.0]: _kleur(Vector3(3.6, -0.6, kant * 4.2), Vector3(2.2, 2.0, 2.0), ZWART_L, "kop")
	var m := Vector3(5.0, 0.3 + float(q[1]) * 0.45, float(q[0]) * 0.35)
	var n := Vector3(7.6 - absf(float(q[0])) * 0.35, 0.7 + float(q[1]) * 1.15, float(q[0]))
	_staf(Vector3(1.8, 0.2, 0), m, 3.1, 1.95, ZWART, "kop", 1.4)
	_staf(m, n, 1.95, 1.10, ZWART, "kop", 0.8)
	_kleur(m.lerp(n, 0.35), Vector3.ONE * 2.6, SNUIT, "kop")
	var w := (n - m).normalized()
	_bol(n + w * 0.8, Vector3(1.05, 1.0, 1.1), ROZE_D, "neus")
	_kleur(Vector3(-1.2, 5.2, 1.4), Vector3(2.6, 1.3, 2.8), ZWART_L, "kop")                                 # fluweel glimt
	if mo in [1, 3, 4]:
		var laag: float = {1: 0.7, 3: 1.8, 4: 2.0}[mo]
		_bol(Vector3(4.0, -2.0 - laag * 0.5, 0), Vector3(1.8, 0.6 + laag * 0.5, 1.6 + (0.4 if mo > 1 else 0.0)), MOND, "keel")
		_bol(Vector3(3.5, -2.4 - laag, 0), Vector3(2.0, 0.9, 1.7), ZWART_L, "kaak", 0.3)
		if mo > 1: _bol(Vector3(4.7, -2.0 - laag * 0.8, 0), Vector3(1.0, 0.5, 1.1), TONG, "tong")
	_wijs("kop", Vector3(0, 1.2, 0))
	_wijs("oog_ver", Vector3(4.6, 1.5, -2.7))
	_wijs("oog", Vector3(4.3, 1.5, 3.1))
	_wijs("bek", Vector3(4.8, -2.2, 0.3))
	_wijs("neus", n + w * 1.5 + Vector3(0, 0.3, 0))
	_wijs("snor", m.lerp(n, 0.55) + Vector3(0.2, -0.4, 1.5))
	_wijs("snor_ver", m.lerp(n, 0.55) + Vector3(0.2, -0.4, -1.5))
	_wijs("blos", Vector3(3.2, -0.8, 4.3))
	_wijs("blos_ver", Vector3(4.0, -0.8, -3.6))
	_op_zijn_kop(t)
	_T = Transform3D.IDENTITY

## Zijn slaapmasker: op zijn voorhoofd, of voor zijn ogen als hij slaapt.
func _op_zijn_kop(t: Transform3D) -> void:
	var laag := s.has("masker")
	_T = t * _stelsel(Vector3(-0.3, 1.2, 0), 0.10 if laag else -0.42)
	var y := 1.5 if laag else 2.5
	var r := sqrt(1.0 - pow(y / 4.7, 2)) * 5.1
	for i in 20:                                                                                            # het elastiek
		var a := TAU * i / 20.0
		var b := TAU * (i + 1) / 20.0
		_staf(Vector3(cos(a) * r * 0.97, y, sin(a) * r), Vector3(cos(b) * r * 0.97, y, sin(b) * r), 0.46, 0.46, MASKER_D, "band")
	_bol(Vector3(r * (0.52 if not laag else 0.60), y, 0), Vector3(r * 0.56, 1.65 if not laag else 2.3, r * 0.90), MASKER, "masker")
	_kleur(Vector3(r * 0.52, y + (1.6 if not laag else 2.3), 0), Vector3(r, 0.62, r), MASKER_L, "masker")
	_kleur(Vector3(r * 1.02, y - 1.5, 0), Vector3(1.4, 0.9, 1.3), ZWART, "masker")                         # het hapje voor zijn neus
	_wijs("m1", Vector3(r * 0.98, y + 0.3, 2.7))
	_wijs("m2", Vector3(r * 1.10, y + 0.3, -2.1))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ in pixels

const OGEN_M := {                       ## [dichtbij, ver]: altijd dicht, twee streepjes. Alleen als hij schrikt gaan ze even open, en ook dan ziet hij niets.
	0: [["L...L", ".LLL."], ["L..L", ".LL."]], -1: [[".....", "LLLLL"], ["....", "LLLL"]], 1: [[".LLL.", "L...L"], [".LL.", "L..L"]],
	2: [["...LL", "LLL.."], ["LL..", "..LL"]], 3: [[".....", "LLLLL"], ["....", "LLLL"]], 4: [[".LLL.", "L...L", ".....", "..oo.", "..oX."], [".LL.", "L..L", "....", ".oo.", ".oX."]],
}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if achter: return
	var K := {"L": Color("#B9B1CF"), "X": Color("#26222E"), "o": Color("#E8E2F6"), "p": Color("#8C5468"), "h": Color("#FFD3C8"), "s": Color("#8A82A0"), "m": Color("#8E86A6"), "D": Color("#4A578A")}
	for naam: String in ["blos", "blos_ver"]: _rij(img, z, naam, [".pp", "ppp"], K, o, spiegel)
	var oog := int(p["oog"]) if OGEN_M.has(int(p["oog"])) else 0
	if s.has("masker"): for naam: String in ["m1", "m2"]: _rij(img, z, naam, ["D...D", ".DDD."] if naam == "m1" else ["D..D", ".DD."], K, o, spiegel)
	else: for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], OGEN_M[oog][q[1]], K, o, spiegel)
	_rij(img, z, "neus", ["h"], K, o, spiegel)
	_erop(img, z, "snor", (["..s", "ss.", "..s", "ss."] if not spiegel else ["s..", ".ss", "s..", ".ss"]), K, o, spiegel, Vector2i(-3 if not spiegel else 3, 0), true)      # snorharen, ook buiten zijn kop
	var mo := int(p["mond"])
	if s.has("bol"): _rij(img, z, "bek", ["mm"], K, o, spiegel)
	elif mo == 2: _rij(img, z, "bek", [".mmm.", "m...m"], K, o, spiegel)
	elif mo == 0: _rij(img, z, "bek", ["m....", ".mmmm"], K, o, spiegel, Vector2i(-1, 0))
