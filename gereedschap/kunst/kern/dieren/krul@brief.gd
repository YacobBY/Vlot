# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/krul.gd"
## KRUL MET DE BRIEF OP ZIJN HUISJE (Los, zomer): de post voor Das, met Punt als zegel rechtsboven. De brief hangt recht naar de kijker; waar de zegel zit staat in de .json bij `anker` als `zegel`. krul@post is hetzelfde zonder zegel (daar zoekt hij er nog een).
const PAPIER := Color("#FFF8E8")
const ROOD := Color("#DE6B60")
const BLAUW := Color("#6F9FD8")
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "loopA", "loopM", "loopB", "zit", "wijs", "slaaptA", "slaaptB"]

var met_zegel := true

func houdingen() -> Array: return HEEFT

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	for rot in 4:
		achter = rot in [1, 2]
		_bouw(naam) if not achter else _bouw(naam)
		var q := _naar(_punt["brief"], 1 if achter else 0)
		uit.get_or_add("zegel", []).append([roundi((-q.x if rot >= 2 else q.x) + 7), roundi(q.y) - 2])
	achter = false
	return uit

func _huisje(s: Dictionary) -> void:
	super(s)
	var h: Array = s["huis"]
	if float(s["in"]) >= 1.0: return
	var q := Vector3(float(h[0]) - 1.2, float(h[1]) + 5.8, 0)
	var rechts := Vector3(1, 0, -1).normalized()
	var omhoog := Vector3(-1, 2, -1).normalized()
	var cam := Vector3(1, 1, 1).normalized()
	if achter:
		rechts = Vector3(1, 0, 1).normalized()
		omhoog = Vector3(1, 2, -1).normalized()
		cam = Vector3(-1, 1, 1).normalized()
	q += cam * 5.4                                         # naar de kijker toe: op het scherm blijft hij op dezelfde plek
	_T = Transform3D(Basis(rechts, omhoog, cam), q)
	_doos(Vector3.ZERO, Vector3(6.4, 4.0, 0.5), PAPIER, "brief", 0.15)
	_T = Transform3D.IDENTITY
	_wijs("brief", q + cam * 0.6)
	_ruim.append(q + omhoog * 6.0)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	if not _punt.has("brief"): return
	var K := {"r": ROOD, "b": BLAUW, "p": PAPIER, "g": Color("#B9AEC2"), "W": Color("#FFFFFF"), "m": Color("#BFE3D0"), "s": Color("#8A6A58"), "f": Color("#F8E4CF"), "z": Color("#4A3B3F"), "o": Color("#DD7B4E"), "a": Color("#E6F4EA"), "k": Color("#C9BFC9")}
	var rijen: Array = []
	for y in 14:
		var r := ""
		for x in 26: r += (["r", "r", "p", "b", "b", "p"][(x + (0 if y == 0 else 3)) % 6] if y in [0, 13] else "p")
		rijen.append(r)
	rijen[5] = "ppggggggggpp" + (rijen[5] as String).substr(12)
	rijen[8] = "ppgggggggggggppp" + (rijen[8] as String).substr(16)
	if met_zegel:
		var zegel := ["kWkWkWkWk", "WmsssssmW", "WssssssskW", "WsfffffsW", "WsfzfzfsW", "WssfnfssW", "WooaaoomW", "kWkWkWkWk"]
		zegel = ["kWkWkWkWk", "WmssssssW", "WssssssmW", "WsfffffsW", "WsfzfzfsW", "WmfffffmW", "WoaaooaaW", "kWkWkWkWk"]
		for i in zegel.size(): rijen[i + 1] = (rijen[i + 1] as String).substr(0, 16) + zegel[i] + (rijen[i + 1] as String).substr(25)
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, "brief", rijen, K, o, spiegel)
