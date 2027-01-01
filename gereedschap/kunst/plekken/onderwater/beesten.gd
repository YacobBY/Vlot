# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/klein/_rond.gd"
## Wie er in het meer woont, in dezelfde gladde vormen als de andere kleine beesten: Snoek in zijn boot, de rivierkreeft in zijn laars, en de buik van een eend. Ook het anker en de laars zelf zijn zo gemaakt.
const GROEN := Color("#A3C766")
const DONKER := Color("#6C9457")
const GEEL := Color("#F0E88E")
const BUIK := Color("#F3EFC8")
const ROOD := Color("#E2604F")
const KREEFT := Color("#E58A5C")
const IJZER := Color("#7C8299")
const ROEST := Color("#B07A5E")

func houding(_h: String) -> Dictionary: return {"hx": 0, "hy": 0, "oog": 0}

func vorm() -> void:
	C = {"l": BUIK}
	call(naam)

func _paar(f: Callable) -> void:
	for s: float in [-1.0, 1.0]: f.call(s)

## Snoek: een lange platte snuit vol kleine tanden, en ogen die nooit knipperen. Houdingen: loert (alleen zijn neus en zijn ogen), kijkt, hapt, lacht.
func snoek() -> void:
	var uit: float = {"loert": -4.6, "kijkt": 1.0, "hapt": 4.0, "lacht": 2.0}[doet]
	var open: float = {"loert": 0.04, "kijkt": 0.10, "hapt": 0.52, "lacht": 0.24}[doet]
	_lijf(0.30)
	_staf(Vector3(-22 + uit, 8.4, 0), Vector3(-3 + uit, 8.8, 0), 6.6, 6.2, GROEN, "kop", 2.0)
	_deel(Vector3(uit, 9.0 if doet != "loert" else 6.6, 0), -0.10 if doet == "hapt" else 0.04, 0.10)
	_bol(Vector3(0, 0.4, 0), Vector3(6.6, 5.6, 6.2), GROEN, "kop", 2.0)
	# de bovenkaak: breed en plat, als de snavel van een eend
	_bol(Vector3(9.4, -0.6, 0), Vector3(9.0, 2.3, 4.0), GROEN, "kop", 2.6, Vector3(0, 0, open * 0.45))
	_bol(Vector3(16.4, -0.1 + open * 3.4, 0), Vector3(3.0, 1.9, 3.9), GROEN, "kop", 1.6)
	_kleur(Vector3(6.0, -4.4, 0), Vector3(15.0, 3.6, 8.0), BUIK, "kop")
	# de onderkaak steekt een stukje verder uit
	_bol(Vector3(8.6, -3.4 - open * 6.0, 0), Vector3(8.8, 1.7, 4.3), BUIK, "kaak", 1.0, Vector3(0, 0, -open * 0.75))
	if open > 0.2: _bol(Vector3(6.4, -1.9 - open * 1.5, 0), Vector3(7.2, 1.6, 3.6), Color("#D77F7C"), "bek", 0.0, Vector3(0, 0, -open * 0.3))
	if open > 0.05:
		for i in 6:
			var x := 4.4 + i * 2.1
			_staf(Vector3(x, -1.9 + open * 2.2, 3.9 - i * 0.18), Vector3(x + 0.2, -3.2 + open * 1.2, 4.1 - i * 0.18), 0.5, 0.18, Color("#FFFDF2"), "tand")
	# gele vlekken op zijn rug en zijn wang
	for q: Array in [[-5.6, 5.0, 3.4, 1.5], [-2.0, 3.0, 5.2, 1.3], [-8.8, 3.2, 4.6, 1.6], [-12.4, 4.6, 3.2, 1.5], [-5.4, 0.4, 6.0, 1.3], [-11.0, 0.4, 5.6, 1.4], [1.6, -1.2, 5.8, 1.1], [7.4, 1.4, 3.0, 1.1], [11.6, 1.2, 1.6, 0.9], [-7.0, 6.4, -1.0, 1.5], [-15.6, 1.6, 5.4, 1.5]]:
		_kleur(Vector3(q[0], q[1], q[2]), Vector3.ONE * q[3], GEEL, "kop")
	_paar(func(s: float):
		_bol(Vector3(2.4, 4.9, s * 3.9), Vector3(2.5, 2.4, 2.2), GROEN, "oog", 0.6)
		_kleur(Vector3(14.6, 2.0, s * 1.7), Vector3(0.8, 0.9, 0.7), DONKER, "kop"))
	_stip(Vector3(3.6, 5.2, -4.6), [".wwww.", "wwXXww", "wXXoXw", "wXXXXw", ".wwww."], {"w": Color("#FFF3B8")})
	_stip(Vector3(3.4, 5.0, 5.0), [".wwwww.", "wwXXXww", "wXXooXw", "wXXXXXw", "wwXXXww", ".wwwww."], {"w": Color("#FFF3B8")})
	_terug()
	# zijn vinnen liggen op de rand, als ellebogen op een vensterbank
	if doet != "loert": _paar(func(s: float): _blad(Vector3(-2.0, 3.4, s * 8.0), Vector3(0.9, -0.25, s * 0.4), Vector3(0, 0.2, 1), Vector3(4.6, 2.7, 0.9), Color("#EE9A6A"), "vin"))

## De rivierkreeft, in zijn laars. De laars staat met zijn neus naar +x. Houdingen: leeg, ogen (alleen twee steeltjes), kijkt, zwaait.
func laars() -> void:
	_lijf(0.15)
	var scheef := Vector3(-0.9, 0, 0.4)
	var a := Vector3(-2.2, 2.6, 0)
	var b := a + Vector3(-1.4, 13.4, 0.6)
	_bol(Vector3(3.6, 2.4, 0), Vector3(5.2, 2.7, 3.3), ROOD, "kop", 2.0)
	_staf(a, b, 3.5, 4.1, ROOD, "kop", 2.4)
	_bol(Vector3(-2.4, 1.9, 0), Vector3(3.4, 2.2, 3.1), ROOD, "kop", 1.2)
	# zool en hak
	_bol(Vector3(3.6, 0.5, 0), Vector3(5.4, 0.9, 3.4), Color("#F3E5C8"), "zool", 0.5)
	_bol(Vector3(-2.6, 0.5, 0), Vector3(3.2, 1.1, 3.1), Color("#F3E5C8"), "zool", 0.5)
	# de rand boven, en het donkere gat erin
	_bus(b + Vector3(0, 0.6, 0), 1.1, 4.5, 4.6, Color("#F7C9A8"), "rand", 0.6)
	_bus(b + Vector3(0, 1.6, 0), 0.35, 3.5, 3.5, Color("#5E3340"), "gat", 0.2)
	_staf(a + Vector3(-3.2, 9.0, 0.4), a + Vector3(-4.6, 12.6, 0.4), 0.6, 0.6, Color("#C24C46"), "lus")
	if doet == "leeg": return
	var hoog: float = {"ogen": -2.2, "kijkt": 0.6, "zwaait": 1.2, "zwaait2": 1.2}[doet]
	var k := b + Vector3(0.4, 2.6 + hoog, 0)
	_bol(k, Vector3(2.9, 2.7, 2.9), KREEFT, "kreeft", 0.8)
	_kleur(k + Vector3(1.8, -1.6, 0), Vector3(2.2, 1.5, 2.6), Color("#F6C79A"), "kreeft")
	_paar(func(s: float):
		_staf(k + Vector3(0.8, 1.6, s * 1.5), k + Vector3(1.1, 3.9, s * 1.8), 0.5, 0.5, KREEFT, "steel", 0.2)
		_bol(k + Vector3(1.2, 4.8, s * 1.9), Vector3.ONE * 1.55, Color("#FFFDF6") if not achter else KREEFT, "bal")
		if doet == "ogen": return
		_staf(k + Vector3(1.6, 0.9, s * 0.6), k + Vector3(3.0, 5.2, s * 5.4), 0.28, 0.2, Color("#C9684A"), "spriet")
		var op := (doet == "zwaait" and s > 0.0) or (doet == "zwaait2" and s < 0.0)
		var m := k + Vector3(1.4, 5.8 if op else 0.6, s * (6.4 if op else 5.8))
		_staf(k + Vector3(0.4, -0.4, s * 2.0), m - Vector3(0, 1.2, s * 0.6), 0.9, 0.9, KREEFT, "arm")
		_bol(m, Vector3(1.5, 1.7, 1.7), Color("#EE7B56"), "schaar", 0.5)
		for t: float in [-1.0, 1.0]: _staf(m + Vector3(0, 0.5, t * 0.8), m + Vector3(0, 3.0 if op else 2.6, t * (1.5 if op else 1.0) + s * 0.4), 1.0, 0.35, Color("#EE7B56"), "schaar", 0.3))
	if achter: return
	_stip(k + Vector3(2.2, 5.0, -1.7), ["XX", "XX"])
	_stip(k + Vector3(2.2, 5.0, 2.1), ["XX", "XX"])
	if doet != "ogen": _stip(k + Vector3(3.0, -0.4, 0), ["m..m", ".mm."], {"m": Color("#8C4A3C")})

## Het anker, scheef in het zand, met een ring bovenin. Zijn armen staan dwars op de kijker, dan zie je dat het een anker is.
func anker() -> void:
	var d := Vector3(0.7071, 0, -0.7071)                       # naar rechts op het scherm
	var n := Vector3(0.7071, 0, 0.7071)                        # naar je toe
	_T = Transform3D(Basis(n, deg_to_rad(20.0)), Vector3(0, 0.5, 0))
	var t := Vector3(0, 27, 0)
	_staf(Vector3(0, 1, 0), t, 1.9, 1.35, IJZER, "kop")
	_staf(t + d * -7.0 + Vector3(0, -3.4, 0) - n * 3.0, t + d * 7.0 + Vector3(0, -3.4, 0) + n * 3.0, 1.35, 1.35, Color("#B98F62"), "balk")
	for s: float in [-1.0, 1.0]: _bol(t + (d * 7.4 + n * 3.1) * s + Vector3(0, -3.4, 0), Vector3.ONE * 1.8, Color("#B98F62"), "balk", 0.3)
	for i in 12:
		var a := TAU * i / 12.0
		var b := TAU * (i + 1) / 12.0
		_staf(t + Vector3(0, 3.4 + sin(a) * 2.9, 0) + d * cos(a) * 2.9, t + Vector3(0, 3.4 + sin(b) * 2.9, 0) + d * cos(b) * 2.9, 0.75, 0.75, ROEST, "ring")
	for s: float in [-1.0, 1.0]:
		var vorig := Vector3(0, 1.0, 0)
		for i in 7:
			var h := (i + 1) / 7.0 * 1.32
			var q := Vector3(0, 1.0 + 11.5 - cos(h) * 11.5, 0) + d * s * sin(h) * 11.5
			_staf(vorig, q, 1.95 - i * 0.12, 1.83 - i * 0.12, IJZER, "kop", 0.4)
			vorig = q
		_blad(vorig + Vector3(0, 0.6, 0) + d * s * -0.4, Vector3(0, 1.0, 0) + d * s * 0.5, d, Vector3(3.6, 2.9, 1.0), IJZER, "kop", 0.6)
	for q: Array in [[6.0, 1.5], [13.0, 1.2], [19.0, 1.4]]: _kleur(Vector3(0, q[0], 0) + n * 1.4, Vector3(1.8, q[1], 1.8), ROEST, "kop")
	_T = Transform3D.IDENTITY
