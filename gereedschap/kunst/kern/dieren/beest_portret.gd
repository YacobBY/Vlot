# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van het beest, hoort bij beest.gd. Hij is zo groot dat hij er niet op past: zijn haar loopt aan alle kanten het beeld uit. Twee horentjes, een lange pony met een scheiding,
## daaronder grote ogen die er half achter zitten, een brede zachte snuit en een roze neus. Van plezier en van schrik wipt zijn pony op, als hij sip is hangt hij over zijn ogen.
const Beest := preload("res://kern/dieren/beest.gd")
const INKT := Color("#3F3450")

func maten() -> Dictionary:
	return {"oog": [14.0, 56.5, 6.0, 7.4], "mond": [78.5, 7.4], "hoed": [30.0, 20.0], "hals": [92.0, 24.0], "wang": [20.5, 68.5], "lip": 73.0, "trek": ["blos"]}

func lijf() -> void: d.bol(44, 78, 52, 62, Beest.HAAR[2], {"e": 2.3})

func kop(m: Dictionary) -> void:
	_manen()
	_horens()
	for s: float in [-1.0, 1.0]: _lok([44 + s * 16, 70], [44 + s * 15, 84], [44 + s * 9, 92], [44 + s * 7, 104], 8.0, Beest.HAAR[1 if s < 0.0 else 0])      # zijn borst
	d.bol(44, 58, 27, 27, Beest.HAAR[1], {"e": 2.3, "plat": 0.2})
	_ogen(m)
	# zijn snuit: twee zachte wangen en een kin
	var zak := open_ if gevoel != "schrik" else 2.0 + mond * 2.4
	d.bol(44, 78 + zak * 0.8, 12, 8.5, Beest.SNUIT, {"e": 2.2, "plat": 0.1})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 8.5, 73, 13.0, 9.0, Beest.SNUIT, {"e": 2.2, "plat": 0.1})
	_neus(44, 67.0, 6.6, 4.6, Beest.NEUS_B)
	d.stip(41.6, 64.8, 1.8, 1.0, Beest.NEUS_B.lightened(0.5))
	_mond(m)
	_zijkant()
	_pony()

## Lokken van achteren naar voren, van de scheiding naar beneden; de buitenste lopen het beeld uit.
func _manen() -> void:
	for s: float in [-1.0, 1.0]:
		for i in range(6, -1, -1):
			var x := 9.0 + i * 7.0
			var k: Color = Beest.HAAR[(i + (1 if s > 0.0 else 0)) % 3]
			_lok([44 + s * (2.0 + i * 1.6), 18.5 + i * 0.6], [44 + s * (x + 8.0), 18.0 + i * 1.5], [44 + s * (x + 13.0), 62.0], [44 + s * (x + 8.0 + i), 101.0 + i * 3.0], 7.6, k)

## Een lok langs vier punten: vol, met een punt.
func _lok(a: Array, b: Array, c: Array, e: Array, dik: float, k: Color, val := 0) -> void:
	var q: Array[Vector2] = []
	for w: Array in [a, b, c, e]: q.append(Vector2(w[0], w[1]))
	var li: Array = []
	var re: Array = []
	for i in 13:
		var t := i / 12.0
		var m := q[0].bezier_interpolate(q[1], q[2], q[3], t)
		var r := (q[0].bezier_interpolate(q[1], q[2], q[3], minf(t + 0.05, 1.0)) - q[0].bezier_interpolate(q[1], q[2], q[3], maxf(t - 0.05, 0.0))).normalized()
		var br := dik * (0.55 + 0.45 * sin(minf(t * 1.5, 1.0) * PI * 0.5)) * (1.0 - pow(maxf(t - 0.6, 0.0) / 0.4, 2.6) * 0.92)
		li.append([m.x - r.y * br, m.y + r.x * br])
		re.push_front([m.x + r.y * br, m.y - r.x * br])
	d.hoeken(li + re, k, {"rond": 4.0, "rand": 0.5, "val": val})

func _zijkant() -> void:
	for s: float in [-1.0, 1.0]:
		_lok([44 + s * 9, 22], [44 + s * 26, 34], [44 + s * 35, 62], [44 + s * 27, 99], 6.6, Beest.HAAR[0 if s < 0.0 else 1], 1)

func _pony() -> void:
	var op: float = {"perk": -5.0, "hang": 3.0, "plat": 1.0, "scheef": -2.0}.get(oor, 0.0)
	for q: Array in [[-1, 9.0, 24.0, 65.0, 7.0], [1, 9.0, 24.5, 63.0, 7.0], [-1, 5.0, 14.5, 57.0, 6.6], [1, 5.0, 14.0, 55.5, 6.6], [-1, 2.0, 5.6, 50.0, 4.8], [1, 2.0, 4.6, 48.5, 4.4]]:      # [kant, waar hij begint, waar hij eindigt, tot hoe laag, hoe dik]
		var s: float = q[0]
		_lok([44 + s * q[1], 19], [44 + s * (q[1] + 3.0), 30], [44 + s * (float(q[2]) + 1.0), 38], [44 + s * q[2], float(q[3]) + op + (-3.0 if oor == "scheef" and s > 0.0 else 0.0)], q[4], Beest.HAAR[(int(q[1]) + (1 if s > 0.0 else 0)) % 3], 1)

func _horens() -> void:
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 16, 27], [44 + s * 28, 30], [44 + s * 33, 17], [44 + s * 30, 3], [44 + s * 24, 13]], Beest.HORN, {"glad": 1, "rond": 3.0, "rand": 0.45, "val": 2})
		for i in 2: d.lijn(44 + s * (21.5 + i * 1.5), 20.5 - i * 4.0, 44 + s * (30.0 + i * 0.8), 22.5 - i * 4.5, Beest.HORN.darkened(0.2))

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	if dicht or not gevoel in ["neutraal", "blij", "sip"]: return
	d.stip(x + 1.8, y - ry * 0.18, 2.3, 2.5, GLANS)          # grote natte ogen
	d.stip(x - 2.2, y + ry * 0.46, 1.3, 1.3, GLANS)

## Nadenken: een grote lichte poot tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[55, 92], [70, 88], [78, 97], [56, 97]], Beest.HAAR[1], {"rand": 0.5, "rond": 3.0})
	d.bol(59, 88, 9.5, 7.5, Beest.SNUIT, {"e": 2.4, "rand": 0.5, "val": 1})
	for i in 2: d.lijn(56 + i * 5, 82, 56 + i * 5, 85, Beest.SNUIT.darkened(0.25))
