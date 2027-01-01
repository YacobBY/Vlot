# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das@bril.gd"
## DAS MET DE KWAST (Los, lente): zijn bril op, en in zijn poot de grote kwast die eerst een kast was. `verft` (A en B): op en neer. Blauw is de verf van de molen; geel en groen zijn voor de deur (das@kwastgeel, das@kwastgroen).
const STEEL := Color("#E8B458")
const BUS := Color("#B4B6C4")
const HAAR := Color("#F3E3C3")
## kwastsip: wat een rare kwast, zegt Das. De kwast laat al zijn haren hangen.
const HEEFT := ["kwastsipA", "kwastsipB", "rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wijs", "verftA", "verftB", "loopA", "loopM", "loopB", "schrikA", "schrikB"]

var verfkleur := Color("#78AEE0")

func gegevens() -> Dictionary:
	var g := super()
	g["plek"] = "molenberg"
	g["eigen"] = {"verftA": {"hx": 0, "hy": 1, "oor": "perk", "streek": 1, "arm": [Vector3(5.0, 12.6, 9.4), Vector3(3.0, 2.2, -7.0)]}, "verftB": {"hx": 0, "hy": 0, "oor": "rust", "streek": 2, "arm": [Vector3(5.4, 5.4, 9.8), Vector3(3.0, 2.2, -7.0)]}}
	g["eigen"]["kwastsipA"] = {"hx": 0, "hy": 2, "oor": "perk", "slap": 1, "arm": [Vector3(5.6, 9.6, 9.4), Vector3(3.0, 2.2, -7.0)]}
	g["eigen"]["kwastsipB"] = {"hx": 0, "hy": 1, "oor": "rust", "mond": 3, "slap": 2, "arm": [Vector3(5.6, 9.2, 9.4), Vector3(3.0, 2.2, -7.0)]}
	g["ook"] = {"verft": "verftA", "kwastsip": "kwastsipA"}
	return g

func houdingen() -> Array: return HEEFT

func model() -> void:
	super()
	if p["lig"]: return
	var h: Vector3 = _punt["hand"]
	# van voren steekt hij links van hem uit, van achteren rechts: nergens voor zijn blauwe jas
	var w := Vector3(-0.50, 0.95, 0.80)
	if p.has("streek"): w = Vector3(-0.30, 1.0, 0.95) if int(p["streek"]) == 1 else Vector3(0.20, 0.18, 1.0)
	if p.has("slap"): _slappe_kwast(h)
	else: _kwast(h, w.normalized())

## De kwast: `h` = waar de hand hem vasthoudt, `w` = de kant van de haren op.
func _kwast(h: Vector3, w: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var s := h - w * 3.4
	_staf(s, h + w * 3.0, 0.75, 1.0, STEEL, "steel")
	var kijk := Vector3(1, 1, 1) if not p.has("achter") else Vector3(-1, 1, 1)
	var b := _vlak(w, w.cross(kijk))
	_T = Transform3D(b, h + w * 4.2)
	_doos(Vector3.ZERO, Vector3(1.1, 2.3, 1.0), BUS, "bus", 0.3)
	_doos(Vector3(2.8, 0, 0), Vector3(2.2, 2.4, 1.0), HAAR, "haar", 0.5)
	_bol(Vector3(5.0, 0, 0), Vector3(2.2, 2.7, 1.2), verfkleur, "haar", 0.5)
	_T = Transform3D.IDENTITY
	_ruim.append(h + w * 12.0)

## De steel nog rechtop, maar de haren hangen er aan allebei de kanten slap bij.
func _slappe_kwast(h: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var w := Vector3(-0.42, 0.95, 0.66).normalized()
	_staf(h - w * 3.0, h + w * 3.4, 0.75, 1.0, STEEL, "steel")
	var t := h + w * 4.6
	_staf(t - w * 0.9, t + w * 0.7, 1.7, 1.9, BUS, "bus")
	var extra := 0.8 if int(p["slap"]) == 2 else 0.0
	for i in 7:
		var a := i * TAU / 7.0
		var uit := Vector3(cos(a), 0, sin(a))
		var b := t + w * 1.0 + uit * 1.0
		var c := b + uit * 2.6 + Vector3(0, 1.6 - extra * 0.5, 0)
		var e := c + uit * 1.2 + Vector3(0, -4.6 - extra, 0)
		_staf(b, c, 1.0, 1.0, HAAR, "haar", 0.5)
		_staf(c, c.lerp(e, 0.5), 1.0, 1.0, HAAR, "haar", 0.5)
		_staf(c.lerp(e, 0.5), e, 1.0, 0.7, verfkleur, "haar", 0.5)
	_ruim.append(t + Vector3(0, 5, 0))
