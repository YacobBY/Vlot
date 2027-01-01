# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/koe.gd"
## KOE ALS KOK (Los, verhaal 2): dezelfde koe, rechtop, met een koksmuts, een blauw schort, een grote houten lepel, en aan de rode band om haar hals een leeg bordje in plaats van de bel.
## Het bordje hangt recht naar je toe; waar het midden zit staat in de .json bij `anker` als `bord` (en `lepel`: waar de kom van de lepel is). Het spel zet er letters op.
##   roert (A en B)    de lepel gaat door de soep voor haar voeten      tikt (A en B)   ze tikt met de lepel op haar bordje
##   geeft             ze houdt je de lepel voor, met de steel vooruit  buigt           ze kijkt over de rand: is het op?
## Zonder lepel, en met haar kar voor zich uit, is ze koe@kokleeg.
const MUTS := Color("#FFFBF4")
const HOUT_L := Color("#D8A262")
const HOUT_LD := Color("#A9744A")
const PLANK := Color("#F1D6AA")
const TOUW := Color("#8D6752")
const SCHORT := Color("#86B4DF")
const SCHORT_L := Color("#CFE3F4")
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wijs", "loopA", "loopM", "loopB", "roertA", "roertB", "tiktA", "tiktB", "geeft", "buigt"]

var met_lepel := true

func gegevens() -> Dictionary:
	return super().merged({"loop": [0.80, 0.36, 1.2], "plek": "dorpsplein",
		"eigen": {"roertA": {"oog": 0}, "roertB": {"oog": 0}, "tiktA": {"mond": 1}, "tiktB": {}, "geeft": {"mond": 1}, "buigt": {"oor": "vooruit"}},
		"ook": {"roert": "roertA", "tikt": "tiktA"}}, true)

func houdingen() -> Array: return HEEFT

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	for rot in 4:
		var zicht := 1 if rot in [1, 2] else 0
		_bouw(naam + ("~" if zicht == 1 else ""))
		for w: String in ["bord", "lepel"]:
			if not _punt.has(w): continue
			var q := _naar(_punt[w], zicht)
			uit.get_or_add(w, []).append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	return uit

func _stand() -> Dictionary:
	var naam: String = p["naam"]
	var tz: float = {"l": -2.6, "r": 3.0}.get(p["staart"], 1.0)
	var s := {"soort": "op", "heup": Vector3(-1.8, 10.0, 0), "borst": Vector3(0.0, 18.4, 0), "rh": 7.2, "rb": 6.1, "kop": Vector3(4.4, 28.6, 0), "knik": 0.02, "scheef": 0.0,
		"draai": -0.28 if p["achter"] else 0.46, "staart": [Vector3(-3.4, -2.0, tz * 0.5), Vector3(-5.6, -7.2, tz)],
		"poot": {0: Vector3(1.0, 0, -4.2), 1: Vector3(0.4, 0, 4.2), 2: Vector3(10.4, 5.2, -5.2), 3: Vector3(4.4, 13.0, 13.6)},
		"knie": {2: Vector3(4.6, 9.6, -8.6), 3: Vector3(1.0, 13.0, 9.6)}, "los": [2, 3], "lepel": [Vector3(2.6, 28.0, 19.4), Vector3(5.6, 5.4, 11.4)]}
	s["kop"] += Vector3(hx * 0.5, hy * 0.5, 0)
	var stap := int(p["stap"])
	if stap > 0 or p.get("zweef", 0):
		var d := 2.6 if stap == 1 else (-2.6 if stap == 2 else 0.0)
		s["poot"][0] += Vector3(d, 1.0 if d > 0.0 else 0.0, 0)
		s["poot"][1] += Vector3(-d, 1.0 if d < 0.0 else 0.0, 0)
		s["poot"][2] += Vector3(-d * 0.8, 0, 0)
		if stap == 0: _til(s, 0.8)
	match naam:
		"kijk": s["scheef"] = 0.12; s["kop"] += Vector3(-0.2, 0.6, 0.5)
		"praatB": _zwaai(s, Vector3(7.4, 15.6, -12.6))
		"blijA", "blijB":
			var a := naam == "blijA"
			s["scheef"] = 0.09 if a else -0.07
			s["knik"] = -0.08
			s["poot"][3] += Vector3(0.4, 3.4 if a else 2.0, 0.6)
			s["knie"][3] += Vector3(0, 1.4, 0.4)
			s["lepel"] = [Vector3(2.6, 31.0 if a else 29.4, 17.4 if a else 20.0), Vector3(7.0, 10.0 if a else 8.6, 11.0 if a else 9.0)]
			_zwaai(s, Vector3(5.4, 17.4 if a else 15.0, -13.4))
		"wijs":                                        # met de lepel als stok
			s["poot"][3] = Vector3(12.4, 15.0, 6.6)
			s["knie"][3] = Vector3(7.0, 12.6, 8.8)
			s["lepel"] = [Vector3(24.4, 19.4, 4.6), Vector3(7.4, 13.0, 7.4)]
		"geeft":                                       # de steel naar jou toe
			s["poot"][3] = Vector3(13.2, 14.6, 6.4)
			s["knie"][3] = Vector3(7.2, 12.4, 8.8)
			s["lepel"] = [Vector3(7.4, 18.0, 10.6), Vector3(25.6, 9.6, 3.4)]
			s["kop"] += Vector3(0.8, -0.8, 0)
			s["knik"] = 0.10
		"roertA", "roertB":
			var a := naam == "roertA"
			s["poot"][3] = Vector3(5.6, 13.6, 14.0) if a else Vector3(7.4, 13.0, 13.0)
			s["knie"][3] = Vector3(1.8, 12.6, 9.8)
			s["lepel"] = [Vector3(8.6, 0.8, 19.6) if a else Vector3(14.6, 0.8, 15.6), Vector3(4.4, 20.4, 11.6) if a else Vector3(4.4, 19.8, 12.0)]
			s["kop"] += Vector3(0.8, -1.0, 0.4)
			s["knik"] = 0.14
			s["borst"].x += 0.6
		"tiktA", "tiktB":                              # de kom van de lepel op de rand van haar bordje
			var a := naam == "tiktA"
			s["poot"][3] = Vector3(5.2, 14.6, 16.4)
			s["knie"][3] = Vector3(1.6, 12.6, 10.8)
			s["lepel"] = [Vector3(11.0, 19.6, 13.0) if a else Vector3(6.4, 23.0, 14.2), Vector3(2.8, 11.6, 19.6) if a else Vector3(4.6, 9.4, 18.0)]
			s["kop"] += Vector3(0.4, -0.4, 0.4)
			s["knik"] = 0.12 if a else 0.04
		"buigt":
			s["heup"] = Vector3(-3.4, 10.0, 0)
			s["borst"] = Vector3(2.0, 16.4, 0)
			s["kop"] = Vector3(9.4, 23.0, 0)
			s["knik"] = 0.40
			s["poot"][2] = Vector3(8.0, 8.6, -8.8)
			s["lepel"] = [Vector3(3.0, 25.0, 19.6), Vector3(6.6, 5.0, 9.6)]
	return s

func _zwaai(s: Dictionary, h: Vector3) -> void:
	s["poot"][2] = h
	s["knie"][2] = Vector3(2.4, 12.4, -9.8)

func _kleed() -> void:
	_schort()
	if met_lepel: _lepel(S["lepel"][0], S["lepel"][1])
	else: _wijs("lepel", Vector3(0, -60, 0))

## Een blauw schort met een lichte zoom, van haar middel tot net boven haar knieen.
func _schort() -> void:
	_T = Transform3D.IDENTITY
	var h: Vector3 = S["heup"]
	var b: Vector3 = S["borst"]
	for i in range(-3, 4):
		var a := i * 0.42
		var q := h.lerp(b, 0.36) + Vector3(4.2 + cos(a) * 2.4, 0, sin(a) * 6.6)
		var w := h + Vector3(4.6 + cos(a) * 3.2, -6.6 + absf(i) * 0.25, sin(a) * 7.4)
		_staf(q, w, 1.25, 1.35, SCHORT, "schort", 0.5)
		_staf(w, w + Vector3(0.1, -0.5, 0), 1.40, 1.40, SCHORT_L, "schort")
	var mid := h.lerp(b, 0.40)
	var langs := (b - h).normalized()
	_vlek.append([Transform3D(_vlak(langs, Vector3(0, 0, 1)), mid).affine_inverse(), Vector3(0.9, 9, 9), SCHORT, "lijf"])

## De houten lepel: `kom` is waar de kom zit, `eind` het eind van de steel. De holle kant kijkt naar je toe.
func _lepel(kom: Vector3, eind: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var langs := (kom - eind).normalized()
	_staf(eind, kom - langs * 2.0, 0.85, 0.85, HOUT_L, "lepel")
	var kijk := Vector3(1, 1, 1) if not p["achter"] else Vector3(-1, 1, 1)
	var dwars := langs.cross(kijk)
	_blad(kom, langs, dwars, Vector3(3.5, 2.7, 1.3), HOUT_L, "lepel", 0.4)
	var vl := _vlak(langs, dwars)
	var plat := vl.z if vl.z.dot(kijk) > 0.0 else -vl.z
	_vlek.append([Transform3D(vl, kom + plat * 1.3 + langs * 0.1).affine_inverse(), Vector3(2.4, 1.7, 1.5), HOUT_LD, "lepel"])
	_wijs("lepel", kom)
	_ruim.append(kom + langs * 3.0)

## In plaats van de bel: een plankje aan twee touwtjes, recht naar de kijker.
func _bel(b: Vector3, n: Vector3) -> void:
	var nek := (n - b).normalized()
	var m := b.lerp(n, 0.52)
	_vlek.append([Transform3D(_vlak(nek, Vector3(0, 0, 1)), m).affine_inverse(), Vector3(0.9, 9, 9), RIEM, "lijf"])
	var q := b + Vector3(8.6, -5.0, 1.2) if p["naam"] != "buigt" else b + Vector3(8.0, -5.4, 1.2)
	q += Vector3(3.2, 3.2, 3.2)                            # naar de kijker toe: op het scherm is dat dezelfde plek, maar haar buik steekt er niet doorheen
	_wijs("bord", q)
	if p["achter"]: return
	var rechts := Vector3(1, 0, -1).normalized()
	var omhoog := Vector3(-1, 2, -1).normalized()
	for s: float in [-1.0, 1.0]: _staf(m + Vector3(5.6, 0.6, 1.2) + rechts * s * 4.4, q + rechts * s * 5.2 + omhoog * 3.0, 0.45, 0.45, TOUW, "koord")
	_T = Transform3D(Basis(rechts, omhoog, Vector3(1, 1, 1).normalized()), q)
	_doos(Vector3.ZERO, Vector3(7.2, 3.9, 0.6), PLANK, "bord", 0.25)
	_kleur(Vector3(0, -4.0, 0), Vector3(9.0, 1.0, 3.0), Color("#D0A87A"), "bord")
	_T = Transform3D.IDENTITY

func _kop(t: Transform3D) -> void:
	super(t)
	_T = t * _stelsel(Vector3(-1.4, 6.0, 0), -0.08, 0.0, 0.04)
	_bus(Vector3(0, 1.0, 0), 1.7, 3.9, 4.1, MUTS, "band", 0.4)
	_bol(Vector3(0, 6.2, 0), Vector3(4.6, 3.6, 4.6), MUTS, "muts")
	for i in 7:
		var a := i * TAU / 7.0 + 0.3
		_bol(Vector3(cos(a) * 3.2, 5.6, sin(a) * 3.2), Vector3(2.1, 2.9, 2.1), MUTS, "muts", 0.4)
	_bol(Vector3(0.4, 8.8, -0.2), Vector3(3.2, 2.1, 3.2), MUTS, "muts", 0.8)
	_T = Transform3D.IDENTITY
