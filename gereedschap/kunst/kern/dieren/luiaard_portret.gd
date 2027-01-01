# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Luiaard, hoort bij luiaard.gd: een rond plat gezicht met een donkere streep langs elk oog, een grote neus, en een glimlach die nooit weggaat. Haar als een bloempot, met een zweem van
## mos en een plantje erop. Zijn oogleden hangen altijd half; alleen van schrik gaan ze helemaal open.
const Lui := preload("res://kern/dieren/luiaard.gd")
const NEUS_L := Color("#4E3B34")
const OOG_L := Color("#33261F")

func maten() -> Dictionary:
	return {"oog": [14.0, 56.0, 5.4, 5.8], "mond": [75.0, 11.0], "hoed": [34.0, 22.0], "hals": [88.0, 20.0], "wang": [20.0, 69.0], "trek": ["blos"]}

func _mos(x: float, y: float, rx: float, ry: float, hoek := 0.0) -> void: d.bol(x, y, rx, ry, (C["b"] as Color).lerp(Lui.MOS, 0.55), {"op": true, "hoek": hoek})

func lijf() -> void:
	d.bol(44, 122, 34, 40, C["b"], {"e": 2.4})
	d.bol(44, 120, 15, 32, C["l"], {"e": 2.4, "plat": 0.3})
	_mos(17, 95, 9, 8, -30.0)
	_mos(72, 94, 8, 7, 30.0)
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 17, 84], [44 + s * 23, 84], [44 + s * 24, 99], [44 + s * 18, 99]], Lui.TAS, {"op": true, "rond": 2.0})      # de banden van zijn rugzak

func kop(m: Dictionary) -> void:
	_plantje()
	for s: float in [-1.0, 1.0]:                            # slierten langs zijn wangen
		d.hoeken([[44 + s * 22, 48], [44 + s * 33, 52], [44 + s * 33, 70], [44 + s * 30, 84], [44 + s * 24, 74]], C["b"], {"glad": 1, "rond": 4.0, "rand": 0.35})
	d.bol(44, 50, 30.5, 27, C["b"], {"e": 2.3, "val": 3})
	d.bol(44, 62, 25.5, 22.5, Lui.GEZICHT, {"e": 2.3, "plat": 0.15})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 17.0, 57.5, 12.5, 7.0, Lui.BAND, {"op": true, "hoek": s * 26.0, "e": 2.1})
	_ogen(m)
	var zak := open_ if gevoel != "schrik" else 1.5 + mond * 2.2
	if zak > 2.0: d.bol(44, 77 + zak * 0.75, 12, 6.5, Lui.GEZICHT, {"e": 2.3, "plat": 0.2})
	d.hoeken([[38, 61], [50, 61], [51.5, 65], [47, 69], [41, 69], [36.5, 65]], NEUS_L, {"glad": 1, "toon": Doek.VLAK, "op": true})
	d.lijn(40, 62.5, 44, 62, NEUS_L.lightened(0.4), 2)
	_mond(m)
	_pony()

## Haar als een bloempot: lokken van de kruin naar voren, met een scheiding, en plekken mos ertussen.
func _pony() -> void:
	var op: float = {"perk": -2.0, "hang": 2.0}.get(oor, 0.0)
	var k: Color = C["b"]
	d.bol(44, 34, 25, 12, k, {"e": 2.2, "plat": 0.1})
	for q: Array in [[14.5, 53, 6.4, -13], [73.5, 53, 6.4, 13], [22, 49.5, 6.8, -9], [66, 49.5, 6.8, 9], [30, 47, 6.8, -5], [58, 47, 6.8, 5], [38, 45.5, 6.6, -2], [50, 45.5, 6.6, 2]]:      # [punt, hoe laag, hoe breed, hoe scheef]
		var x: float = q[0]
		var b: float = q[2]
		var w: float = x - float(q[3])
		d.hoeken([[w - b * 0.7, 27], [w + b * 0.7, 27], [x + b, 38 + op], [x + b * 0.5, float(q[1]) - 2 + op], [x, float(q[1]) + op], [x - b * 0.6, float(q[1]) - 2.5 + op], [x - b, 38 + op]], k, {"glad": 1, "rond": 4.0, "rand": 0.42})
	for q: Array in [[33, 27, 9, 4.5, -14.0], [53, 30, 8, 4.0, 18.0], [43, 35.5, 5, 3.0, 0.0], [22, 36, 5.5, 4.5, -40.0], [66, 37.5, 5, 5.5, 30.0]]: _mos(q[0], q[1], q[2], q[3], q[4])

func _plantje() -> void:
	var g: Color = Lui.BLAD
	d.lijn(44, 14, 44, 26, g.darkened(0.2), 1, false)
	d.lijn(45, 14, 45, 26, g.darkened(0.2), 1, false)
	d.bol(35.5, 12.5, 9.5, 4.8, g.lightened(0.10), {"hoek": 22.0, "rand": 0.4, "e": 1.8})
	d.bol(54, 11.0, 9.5, 4.8, g, {"hoek": -26.0, "rand": 0.4, "e": 1.8})

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	var lid := Lui.BAND.lightened(0.14)
	if dicht and gevoel != "lacht":
		d.boog(x, y + 1.5, rx * 1.05, -2.4, OOG_L, 2)
		return
	match gevoel:
		"lacht": d.boog(x, y + 2, rx * 1.1, 4.4, OOG_L, 2)
		"schrik", "denkt": super(x, y, rx, ry, s)
		_:
			d.stip(x, y, rx, ry, OOG_L)
			d.stip(x + 1.6, y + 0.6, 1.8, 1.8, GLANS)
			d.px(int(x - rx * 0.45), int(y + ry * 0.55 + d.dy), OOG_L.lightened(0.45))
			var af: float = {"blij": -0.46, "sip": -0.02, "boos": -0.10}.get(gevoel, -0.14)
			_ooglid(x, y, rx + 0.5, ry + 0.5, s, ry * af, {"sip": 1.8, "boos": -1.4}.get(gevoel, 0.9), lid)

## Zijn mond: een brede lach, ook als er niets te lachen valt.
func _mond_zelf(m: Dictionary, laag: float) -> void:
	var y: float = m["mond"][0] + laag
	var k := Color("#8A6A58")
	match gevoel:
		"schrik": super(m, laag); return
		"sip":
			if mond == 0: d.boog(44, y + 1, 6.5, 2.0, k, 2); return
		"boos", "denkt":
			if mond == 0: d.lijn(37, y + 1, 50, y - (1 if gevoel == "denkt" else 0), k, 2); return
	var b: float = m["mond"][1] * (1.15 if gevoel in ["blij", "lacht"] else 1.0)
	if open_ > 0.0: _lach(44, y - 0.5, b * 0.72, open_ + 0.5)
	d.boog(44, y - 1.5, b, -4.4 if open_ <= 0.0 else -1.2, k, 2)
	for s: float in [-1.0, 1.0]: d.lijn(44 + s * (b + 0.5) - (1 if s < 0 else 0), y - 3.5, 44 + s * (b + 0.5) - (1 if s < 0 else 0), y - 1.5, k)

## Nadenken: drie klauwen tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[53, 89], [71, 88], [77, 98], [56, 98]], C["d"], {"rand": 0.5, "rond": 3.0})
	for i in 3: d.hoeken([[54 + i * 5.4, 91], [58.6 + i * 5.4, 91], [55.5 + i * 4.8, 77 + i * 0.8], [53.0 + i * 4.8, 78 + i * 0.8]], Lui.KLAUW, {"rand": 0.5, "rond": 1.5, "glad": 1})
