# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/krul.gd"
## KRUL IS EEN BUS (Hup, verhaal 2, eind van hoofdstukje 4 en heel 5). In zijn huisje zit een rond raampje met een gordijntje, en Mier kijkt eruit; zijn twee ogen schijnen als koplampen.
##   toet (A, B)   doe("toet"): er komt een toeter uit zijn mond, en hij schrikt er zelf van
##   vol           zo scheef hangt zijn huisje als iedereen erin zit (rups erbij)
## Ankers `oog` en `oog_ver`: in de avond komt daar een lichtje op (beeld/hup_bus: ooglicht), dan zijn het echt koplampen.
## Anker `raam`: het midden van het raampje, per houding en per kant. Leg daar een ander raampje overheen als er iemand anders uit kijkt (beeld/hup_spul2: raam_muis, raam_pissebed, raam_rups, raam_dicht, raam_slaap, raam_donker).
const KOPLAMP := Color("#FFF0A6")
const TOETER := Color("#F2C04E")
const TOETER_D := Color("#9C6A2E")
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "wijs", "wuifA", "wuifB", "loopA", "loopM", "loopB", "hupjeA", "hupjeM", "hupjeB", "zit", "slaaptA", "slaaptB", "toetA", "toetB", "vol", "volM"]
const Raampje := preload("res://onderdelen/hup/raampje.gd")

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"]["toetA"] = {"oog": 0, "mond": 3}
	g["eigen"]["toetB"] = {"oog": 4, "mond": 3}
	g["eigen"]["vol"] = {"oog": 2}
	g["eigen"]["volM"] = {"oog": 2}
	g["ook"] = {}
	return g

func houdingen() -> Array: return HEEFT

func _begin(naam: String) -> Dictionary:
	match naam:
		"toetA": return super("praatA").merged({"toeter": 0.7}, true)
		"toetB": return super("schrikA").merged({"toeter": 1.0}, true)
		"vol": return super("sip").merged({"kop": [8.0, 7.4], "knik": 0.10, "huis": [-3.4, 8.3, 0.30], "ver": [1.6, 6.0, 1.6, 0.4], "dicht": [1.0, 6.0, 1.9, 0.4]}, true)
		"volM": return super("loopB").merged({"huis": [-3.2, 9.0, 0.36]}, true)
	return super(naam)

func model() -> void:
	super()
	for w: Dictionary in _vorm: if w["k"] == OOGWIT: w["k"] = KOPLAMP
	if not doet.has("toeter") or achter: return
	var t: float = doet["toeter"]
	_T = Transform3D.IDENTITY
	var m: Vector3 = _punt["bek"]
	# een echte toeter: een dunne buis, en dan een wijde beker met een lichte rand
	var w := Vector3(1.0, 0.16, 0.10).normalized()
	_staf(m - w * 0.8, m + w * 4.4 * t, 0.75, 0.85, TOETER, "toeter")
	_bol(m + w * 1.6 * t + Vector3(0, -1.1, 0), Vector3(0.9, 0.9, 0.9), TOETER_D, "toeter")
	var x := w.cross(Vector3.UP).normalized()
	var k := Transform3D(Basis(x, w, x.cross(w)), m + w * 6.3 * t)
	_T = k
	_bus(Vector3.ZERO, 2.1 * t, 0.9, 3.5 * t, TOETER, "toeter", 0.3)
	_bus(Vector3(0, 2.0 * t, 0), 0.45, 3.9 * t, 3.9 * t, Color("#FFE9A6"), "rand", 0.3)
	_kleur(Vector3(0, 2.7 * t, 0), Vector3(2.9 * t, 0.7, 2.9 * t), TOETER_D, "rand")
	_T = Transform3D.IDENTITY
	_ruim.append(m + w * 14.0)

## Het raampje zit midden op zijn huisje, aan allebei de kanten.
func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	var pl := super(z, zicht, spiegel)
	var q := _naar(_punt["huis"], zicht)
	var m := Vector2i(floori(-q.x if spiegel else q.x), floori(q.y) + 1) - Vector2i(pl.dx, pl.dy)
	var delen: Array = []
	for w: Dictionary in _vorm: if not w["g"] in delen: delen.append(w["g"])
	var gn := delen.find("huis")                                 # alleen op zijn huisje: een oog dat ervoor langs komt blijft heel
	var r := Raampje.rijen("mier" if int(p["oog"]) != 3 else "mier_knipper")
	for j in r.size(): for i in (r[j] as String).length():
		var c: String = r[j][i] if not spiegel else r[j][r[j].length() - 1 - i]
		var x := m.x + i - 8
		var y := m.y + j - 8
		if c == "." or x < 1 or y < 1 or x >= pl.img.get_width() - 1 or y >= pl.img.get_height() - 1 or pl.img.get_pixel(x, y).a == 0.0: continue
		var zx: int = x + pl.dx - int(z["x0"]) if not spiegel else int(z["b"]) - 1 - (x + pl.dx + int(z["x0"]) + int(z["b"]))
		var zy: int = y + pl.dy - int(z["y0"])
		if zx < 0 or zy < 0 or zx >= int(z["b"]) or zy >= int(z["h"]) or z["gr"][zy * int(z["b"]) + zx] != gn: continue
		pl.img.set_pixel(x, y, Raampje.KL[c])
	return pl

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	uit["raam"] = (uit["huis"] as Array).map(func(q: Array) -> Array: return [q[0], int(q[1]) + 1])
	for n: String in ["oog", "oog_ver"]:                         # waar zijn twee koplampen zijn; van achteren zie je ze niet: [0, -999]
		uit[n] = []
		for rot in 4:
			achter = rot in [1, 2]
			_kas = ["", {}]
			_bouw(naam)
			var q := _naar(_punt[n], 0)
			uit[n].append([0, -999] if achter else [roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
