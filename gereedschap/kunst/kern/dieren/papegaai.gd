# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/ekster.gd"
## Aanhaal, de papegaai van de drukzolder (Bron). Hij heeft alle kranten gelezen en kan alles zeggen zoals jij het zou zeggen, maar hij is nog nooit buiten geweest. Zachtgroen met een gele borst, een koraalrode
## haaksnavel, tenen vol inkt, en op zijn kop twee veertjes die precies aanhalingstekens zijn. Hij kijkt alsof hij wacht tot jij iets zegt. Houdingen, poten en vleugels komen van ekster.gd.
##   herhaalt (A en B)  snavel open, kop schuin naar de andere kant, en dan nog een keer
##   luistert (A en B)  hij buigt naar je toe, ogen zo groot als het gaat; B: hij knikt mee. Met _knipper
##   stil               zijn snavel gaat open, en er komt niets: hier heeft nog niemand een zin over gemaakt
## Tempo in ms per beeldje (het spel neemt 180 als het niets weet): herhaalt 260, luistert 700.
## Op zijn schommelstok: papegaai@stok.gd.
const GROEN := Color("#96C88A")
const GROEN_D := Color("#70AC78")
const GROEN_DD := Color("#54906F")
const GEEL := Color("#F7DF8E")
const GEEL_D := Color("#E9C668")
const ROOD := Color("#E27C69")
const ROOD_D := Color("#BE5B52")
const CREME := Color("#FFF7E0")
const TEEN := Color("#CFAFA2")
const INKTVLEK := Color("#3F4664")
const BLOS := Color("#EE9A82")

func _init() -> void:
	BOUW = {"groot": 1.0, "hoog": 11.6, "zit": 6.6, "helling": 0.86, "kop": Vector3(9.6, 3.6, 0), "schouder": Vector3(4.2, 1.6, 4.2), "heup": Vector3(-0.4, -4.8, 1.9), "voet": Vector3(0.3, 0.55, 2.2),
		"draai": 0.20, "scheef": 0.16, "knik": -0.06}
	groot = BOUW["groot"]

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": GROEN, "d": GROEN_D, "e": ROOD, "l": CREME},
		"loop": [0.9, 0.30, 1.6], "staat": "twee", "huid": GROEN, "plek": "pontkade",
		"eigen": _eigen().merged({"herhaaltA": {}, "herhaaltB": {}, "luistertA": {"oog": 6}, "luistertB": {"oog": 6}, "luistert_knipper": {"oog": 3}, "stil": {"oog": 6}}),
		"ook": {"snuif": "hap1", "herhaalt": "herhaaltA", "luistert": "luistertA"},
	}

func doe() -> Dictionary: return super().merged({
	"kijk": {"kop": [0.6, 0.4, 0.8], "draai": 0.30, "scheef": -0.44, "knik": 0.04},
	"kwispelA": {"staart": [0.14, 0.0, 1.0], "kop": [0.0, 0.5, 0.0], "scheef": -0.10}, "kwispelB": {"staart": [-0.06, 0.0, 1.0], "kop": [0.0, -0.2, 0.0], "scheef": 0.10},
	"praatA": {"bek": 2.6, "kop": [0.3, 0.6, 0.0], "knik": -0.10}, "praatB": {"bek": 0.9, "kop": [0.2, 0.0, 0.0], "knik": 0.04},
	"wijs_praatA": {"als": "wijs", "bek": 2.6, "knik": -0.10, "kop": [0.2, 0.8, 0.0]}, "zit_praatA": {"als": "zit", "bek": 2.6, "kop": [0.3, 0.6, 0.0], "knik": -0.10},
	"zit": {"stand": "zit", "staart": [0.30, 0.0, 1.0]},
	"blijA": {"dicht": [-0.25, -0.30, 1.0], "ver": [0.10, -0.20, 1.0], "bek": 1.0, "kop": [0.0, 0.5, 0.0], "staart": [0.12, 0.0, 1.2]}, "blijB": {"op": 1.4, "dicht": [-0.25, 0.20, 1.0], "ver": [0.10, 0.40, 1.0], "bek": 1.0, "kop": [0.0, 0.8, 0.0], "scheef": -0.30, "staart": [0.18, 0.0, 1.2]},
	"juichA": {"op": 4.0, "dicht": [-0.30, 1.0, 0.80], "ver": [0.12, 1.0, 0.85], "bek": 2.4, "knik": -0.20, "kop": [0.2, 0.8, 0.0], "voetd": [-0.6, 0.0, -0.5], "voetv": [0.8, 0.4, -0.5]}, "juichB": {"dicht": [-0.20, 0.35, 1.0], "ver": [0.05, 0.50, 1.0], "bek": 1.2, "knik": -0.10, "kop": [0.0, 0.5, 0.0]},
	"schrikA": {"op": 2.6, "helt": -0.12, "kop": [-0.6, 1.6, 0.0], "dicht": [-0.45, 0.70, 0.90], "ver": [0.15, 0.70, 1.0], "bek": 2.0, "scheef": -0.16, "voetd": [1.2, 0.0, 0.5], "voetv": [0.3, 0.8, 0.5], "bol": 0.5, "staart": [0.30, 0.0, 1.4]}, "schrikB": {"helt": -0.10, "kop": [-0.6, 1.0, 0.0], "dicht": [-0.45, 0.05, 1.0], "ver": [0.15, 0.10, 1.0], "bek": 1.2, "scheef": -0.16, "bol": 0.4, "staart": [0.20, 0.0, 1.3]},
	"sip": {"laag": 0.6, "helt": 0.10, "kop": [1.0, -2.4, 0.0], "knik": 0.34},
	"hap1": {"helt": 0.66, "kop": [1.2, -2.6, 0.0], "knik": 0.46, "staart": [0.50, 0.0, 1.0]}, "hap2": {"helt": 1.02, "laag": 1.2, "kop": [1.0, -4.6, 0.0], "knik": 0.84, "bek": 0.8, "staart": [0.66, 0.0, 1.0]},
	"loopA": {"rol": 0.13, "voetv": [2.2, 0.8, 0.3], "voetd": [-1.5, 0.0, 0.0], "kop": [0.6, 0.0, 0.0], "scheef": -0.14}, "loopM": {"op": 0.5, "voetd": [0.5, 1.4, -0.3], "kop": [0.0, 0.4, 0.0]}, "loopB": {"rol": -0.13, "voetd": [2.2, 0.8, 0.3], "voetv": [-1.5, 0.0, 0.0], "kop": [0.6, 0.0, 0.0], "scheef": 0.10},
	"slaaptA": {"stand": "slaapt", "bol": 0.7, "kop": [-0.4, -2.6, 0.0], "knik": 0.40, "staart": [0.34, 0.0, 0.9]}, "slaaptB": {"stand": "slaapt", "bol": 1.2, "kop": [-0.4, -2.1, 0.0], "knik": 0.36, "staart": [0.36, 0.0, 0.9]},
	"vliegA": {"stand": "lucht", "op": 5.6, "helt": 0.74, "kop": [-0.2, -2.0, 0.0], "knik": -0.04, "dicht": [-0.16, 0.82, 1.0], "ver": [-0.08, 0.82, 1.0], "staart": [-0.04, 0.0, 1.2]}, "vliegB": {"stand": "lucht", "op": 7.2, "helt": 0.74, "kop": [-0.2, -2.0, 0.0], "knik": -0.04, "dicht": [-0.10, -0.40, 1.0], "ver": [-0.06, -0.40, 1.0], "staart": [-0.02, 0.0, 1.2]},
	"herhaaltA": {"bek": 2.5, "kop": [0.5, 0.8, 0.8], "draai": -0.06, "scheef": -0.50, "knik": -0.12}, "herhaaltB": {"bek": 1.2, "kop": [0.5, 0.8, -0.4], "draai": 0.10, "scheef": 0.20, "knik": -0.02},
	"luistertA": {"helt": 0.16, "kop": [1.6, -0.6, 1.4], "draai": 0.34, "scheef": 0.16, "knik": -0.04}, "luistertB": {"helt": 0.20, "kop": [1.8, -1.2, 1.4], "draai": 0.34, "scheef": 0.16, "knik": 0.10}, "luistert_knipper": {"als": "luistertA"},
	"stil": {"bek": 1.8, "kop": [0.2, 0.6, 0.2], "draai": 0.20, "scheef": -0.16, "knik": -0.06, "til": 0.6},
}, true)

# ------------------------------------------------------------------------------ lijf

func _romp(t: Transform3D) -> void:
	_T = t
	var b: float = s["bol"]
	_bol(Vector3(-0.6, 0, 0), Vector3(6.6, 4.5 + b * 0.5, 4.5 + b * 0.6), GROEN, "lijf")
	_bol(Vector3(3.4, 0.4, 0), Vector3(4.4 + b * 0.3, 4.5 + b * 0.5, 4.4 + b * 0.5), GROEN, "lijf", 2.4)
	_kleur(Vector3(2.6, -3.6, 0.3), Vector3(5.8, 3.0, 3.9), GEEL, "lijf")
	_kleur(Vector3(-5.0, -3.0, 0.0), Vector3(2.0, 2.4, 3.0), GEEL_D, "lijf")

func _nek(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	_staf(t * Vector3(4.6, 1.0, 0), kop + Vector3(-0.4, 0.4, 0), 4.0, 3.8, GROEN, "lijf", 1.8)

func _staart(t: Transform3D) -> void:
	var w: Array = s["staart"]
	_T = t * Transform3D(Basis.IDENTITY, Vector3(-5.6, 0.6, 0)) * _stelsel(Vector3.ZERO, float(w[0]) + 0.46, 0.0, 0.0)
	for i: int in [-2, 2, -1, 1, 0]:
		var langs := Vector3(-1, 0, i * 0.10 * float(w[2]) + float(w[1])).normalized()
		var l: float = [7.6, 6.2, 4.4][absi(i)]
		var g := "staart%d" % i
		_blad(langs * l + Vector3(0, -absf(i) * 0.2, 0), langs, Vector3(0, 0, 1), Vector3(l, 1.25, 0.65), [GROEN_DD, GROEN_D, GEEL_D][absi(i)], g, 0.0)
		if i == 0: _kleur(langs * l * 2.0, Vector3(3.0, 2.0, 3.0), ROOD, g)
	_T = Transform3D.IDENTITY

func pootkleur() -> Color: return TEEN
func pootmaat() -> Vector2: return Vector2(0.62, 2.6)
func teenwijd() -> float: return 0.66
func _bovenpoot(_t: Transform3D, heup: Vector3, _kant: float) -> void:
	_T = Transform3D.IDENTITY
	_bol(heup + Vector3(0, 0.8, 0), Vector3(2.2, 2.4, 1.9), GROEN_D, "lijf", 1.6)

## Hij loopt over kranten: zijn tenen zitten onder de inkt.
func _voet(g: String) -> void:
	super(g)
	_kleur(Vector3(2.6, 0.1, 0.9), Vector3(1.5, 1.2, 1.3), INKTVLEK, g)
	_kleur(Vector3(1.9, 0.2, -1.9), Vector3(0.9, 1.0, 0.9), INKTVLEK, g)
	_kleur(Vector3(0.1, 1.5, 0.3), Vector3(0.8, 0.7, 0.9), INKTVLEK, g)

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(-0.2, 1.8, 0), Vector3(5.1, 4.7, 4.9), GROEN, "kop")
	_bol(Vector3(1.4, 0.8, 0), Vector3(4.2, 3.7, 4.4), GROEN, "kop", 1.6)
	_kleur(Vector3(4.4, 3.4, 0), Vector3(2.6, 3.4, 2.9), GEEL, "kop")
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(3.4, 2.1, kant * 3.4), Vector3(2.9, 2.9, 2.3), CREME, "kop")
	var o := _bek()
	_T = t * _stelsel(Vector3(4.6, 1.2 + o * 0.16, 0), -0.02 - o * 0.10)
	_bol(Vector3(0.6, 0.3, 0), Vector3(2.4, 2.3, 2.2), ROOD, "snavel")
	_staf(Vector3(1.2, 0.3, 0), Vector3(3.0, -0.9, 0), 1.9, 1.5, ROOD, "snavel", 0.8)
	_staf(Vector3(3.0, -0.9, 0), Vector3(3.3, -3.2, 0), 1.5, 0.45, ROOD, "snavel", 0.6)
	_wijs("gat", Vector3(1.9, 2.0, 0.8))
	_wijs("bek", Vector3(3.4, -2.6, 0))
	_T = t * _stelsel(Vector3(4.2, -0.6 - o * 0.26, 0), 0.10 + o * 0.17)
	_staf(Vector3(-0.2, -0.4, 0), Vector3(1.9, -0.7, 0), 1.6, 1.05, ROOD_D, "onder", 0.5)
	_T = t
	_keelgat(o, Vector3(5.2, 0.0, 0), 1.5)
	_wijs("kop", Vector3(0, 1.8, 0))
	_wijs("oog_ver", Vector3(4.1, 2.8, -2.6))
	_wijs("oog", Vector3(3.1, 2.8, 3.5))
	_wijs("blos", Vector3(1.6, -0.6, 4.6))
	_wijs("blos_ver", Vector3(3.6, -0.5, -3.4))
	_wijs("haal0", Vector3(-0.3, 6.2, 2.1))
	_wijs("haal1", Vector3(-0.3, 6.2, -2.1))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ vleugels

func _vleugel_dicht(t: Transform3D, kant: float) -> void:
	var g := "vleugel%d" % kant
	var til: float = s["til"]
	var m: Vector3 = BOUW["schouder"]
	_T = t * Transform3D(Basis(Vector3.RIGHT, -kant * til * 0.18), Vector3(m.x - 2.8, m.y - 0.9, kant * (m.z - 0.1 + til * 0.4 + float(s["bol"]) * 0.4)))
	for i in 2: _blad(Vector3(-5.8 - i * 0.9, -1.0 + i * 1.3, kant * i * 0.1), Vector3(-1, -0.04, -kant * 0.24), Vector3(0, 1, 0), Vector3(4.2, 1.25, 0.8), GROEN_DD if i else GEEL_D, g + "p%d" % i)
	_blad(Vector3(-1.0, 0.3, kant * 0.5), Vector3(-1, -0.08, -kant * 0.06), Vector3(0, 1, kant * 0.12), Vector3(5.6, 3.2, 1.4), GROEN_D, g)
	_kleur(Vector3(3.6, 0.9, kant * 1.0), Vector3(1.9, 2.3, 2.4), ROOD, g)
	for q: Array in [[0.4, -0.8], [-1.8, 0.8], [-3.2, -0.8]]: _kleur(Vector3(q[0], q[1], kant * 1.7), Vector3(1.0, 0.6, 1.5), GROEN, g, Vector3(0, 0, 0.1))

func veren() -> Array: return [[[GROEN_DD, GROEN_DD], [GEEL_D, GEEL_D]], GROEN_D, ROOD]
func spanwijdte() -> Array: return [5.2, 3.7, 1.35, 5] if str(s["stand"]) != "lucht" else [6.4, 4.4, 1.45, 6]

# ------------------------------------------------------------------------------ aanhalingstekens, in pixels

## Een veertje als aanhalingsteken: een bolletje met een staartje dat naar linksonder krult. Ze staan altijd goed om, van welke kant je hem ook ziet.
const TEKEN := [
	"..OOO.",
	".OXXXO",
	"OXXhXO",
	"OXXXXO",
	".OXXXO",
	"..OXXO",
	".OXXO.",
	"OXXO..",
	".OO..."]

func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	var pl := super(z, zicht, spiegel)
	const R := 14
	var img := Image.create_empty(pl.img.get_width() + 2 * R, pl.img.get_height() + 2 * R, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(R, R))
	var kl := {"O": Color("#272A40"), "X": INKTVLEK, "h": Color("#8A92B8")}
	var a := _naar(_punt["haal0"], zicht)
	var b := _naar(_punt["haal1"], zicht)
	var kruin := (a + b) * 0.5
	var helt: float = clampf((float(s["scheef"]) + float(BOUW["scheef"])) * 2.6, -1.4, 1.4) * (1.0 if zicht == 0 else -1.0) * (-1.0 if spiegel else 1.0)      # houdt hij zijn kop scheef, dan gaan ze een beetje mee
	for i in 2:
		var kant: float = [-1.0, 1.0][i]
		var m := Vector2i(floori(-kruin.x if spiegel else kruin.x), floori(kruin.y)) - Vector2i(pl.dx - R, pl.dy - R) + Vector2i(roundi(kant * 3.6) - 1, -TEKEN.size() + roundi(kant * helt))
		for y in TEKEN.size():
			for x in 6:
				var c: String = TEKEN[y][x]
				var u := m + Vector2i(x - 1, y)
				if c != "." and u.x >= 0 and u.y >= 0 and u.x < img.get_width() and u.y < img.get_height(): img.set_pixelv(u, kl[c])
	var uit := img.get_used_rect()
	return Art.Plaat.new(img.get_region(uit), pl.dx - R + uit.position.x, pl.dy - R + uit.position.y)

# ------------------------------------------------------------------------------ ogen, in pixels

## Grote ronde ogen die op jou wachten. Stand 6: nog groter.
const OOG_P := {                               ## [dichtbij, ver]
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", ".....", "....."], ["....", ".XX.", "XXXX", "X..X", "....", "...."]],
	2: [["ddddd", "ddddd", "XXXoX", "XXXXX", "XoXXX", ".XXX."], ["dddd", "dddd", "XXoX", "XXXX", "XXXX", ".XX."]],
	3: [[".....", ".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
	6: [["..XXX..", ".XXXXX.", "XXXooXX", "XXXooXX", "XXXXXXX", "XXoXXXX", ".XXXXX.", "..XXX.."], [".XXX.", "XXXXX", "XXooX", "XXooX", "XXXXX", "XoXXX", "XXXXX", ".XXX."]],
	-1: [["ddddd", ".XXX.", "XXXXX", "XXooX", "XXXXX", ".XXX."], ["dddd", ".XX.", "XXXX", "XXoX", "XXXX", ".XX."]],
}

func ogen_kaart() -> Dictionary: return OOG_P
func oog_kleuren() -> Dictionary: return {"X": Color("#4F3D37"), "w": Color("#FFFFFF"), "o": Color.WHITE, "d": GROEN_D, "r": BLOS, "n": ROOD_D.darkened(0.25)}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	_erop(img, z, "blos", [".rr.", "rrrr", ".rr."], oog_kleuren(), o, spiegel)
	_erop(img, z, "blos_ver", ["rr", "rr"], oog_kleuren(), o, spiegel)
	_ogen_zelf(img, z, o, spiegel)
	_erop(img, z, "gat", ["n"], oog_kleuren(), o, spiegel)
