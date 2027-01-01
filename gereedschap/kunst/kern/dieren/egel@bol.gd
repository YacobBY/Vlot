# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## PUNT OPGEROLD (Los): een bol van stekels met een puntje van zijn sjaal eruit. In de winter rolt hij achter Kat aan, in de zomer springen er vier letters op hem af en die landen op zijn stekels.
##   rolA tot en met rolF   zes standen van een hele slag, naar voren: speel ze achter elkaar. Lopen (loopA, loopM, loopB) is een kwart slag per beeldje
##   gluurt (A en B)        tussen zijn stekels door kijken twee ogen: is het veilig?
##   prikt (A en B)         zijn stekels staan recht overeind: au, zeggen de letters. `schrik` is hetzelfde
## De kleuren zijn die van egel@punt. Een portret heeft hij zo niet: neem dat van egel@punt.
const STEKEL := [Color("#B59985"), Color("#9A7A65"), Color("#C4AC98"), Color("#84655A")]
const ORANJE := Color("#D26E49")
const MINT := Color("#CDE8DB")
const ROL := {"loopA": 0.0, "loopM": 1.5708, "loopB": 3.1416, "rolA": 0.0, "rolB": 1.0472, "rolC": 2.0944, "rolD": 3.1416, "rolE": 4.1888, "rolF": 5.236}

func _init() -> void: groot = 0.90

func gegevens() -> Dictionary:
	return {"kleuren": {"b": Color("#A48268"), "d": Color("#7D5F57"), "e": Color("#EBB3A1"), "l": Color("#FBE9D1")}, "loop": [1.6, 0.40, 0.4], "staat": "twee", "plek": "dorpsplein",
		"eigen": {"rolA": {}, "rolB": {}, "rolC": {}, "rolD": {}, "rolE": {}, "rolF": {}, "gluurtA": {"oog": 0}, "gluurtB": {"oog": 3}, "priktA": {}, "priktB": {}},
		"ook": {"rol": "rolA", "gluurt": "gluurtA", "prikt": "priktA"}}

func houdingen() -> Array: return ["rust", "knipper", "kijk", "praatA", "praatB", "schrikA", "schrikB", "loopA", "loopM", "loopB", "rolA", "rolB", "rolC", "rolD", "rolE", "rolF", "gluurtA", "gluurtB", "priktA", "priktB"]

func houding(naam: String) -> Dictionary: return super(naam).merged({"naam": naam}, true)
func _ziet() -> bool: return str(p["naam"]) in ["gluurtA", "gluurtB", "praatA", "praatB", "kijk", "knipper"]

func model() -> void:
	var naam := str(p["naam"])
	var prikt := naam in ["schrikA", "schrikB", "priktA", "priktB"]
	var b_ := naam in ["schrikB", "priktB", "praatB"]
	var m := Vector3(0, 7.5 + (0.9 if naam in ["schrikA", "priktA"] else 0.0) + (0.4 if naam == "praatA" else 0.0), 0)
	var R := Basis(Vector3.BACK, -float(ROL.get(naam, 0.0)))
	_bol(m, Vector3(6.3, 6.1, 6.3), C["b"], "kop")
	var lang := 4.9 if prikt and not b_ else (3.9 if prikt else 3.5)
	const N := 120
	for i in N:
		var y := 1.0 - 2.0 * (i + 0.5) / N
		var a := i * 2.39996
		var n: Vector3 = R * Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
		var draai_ := n.cross(R * Vector3.BACK)
		var uit := (n + draai_ * (0.45 if not prikt else 0.0)).normalized()
		var q := m + n * 5.3
		var e := q + uit * lang
		if e.y < 0.3: e = q.lerp(e, clampf((q.y - 0.3) / maxf(q.y - e.y, 0.01), 0.1, 1.0))
		if _ziet() and n.dot(Vector3(0.77, 0.17, 0.61)) > 0.86: continue            # hier kijkt hij door
		_staf(q, e, 1.3, 0.18, STEKEL[i % 4], "kop", 0.35)
	if _ziet():
		_kleur(m + Vector3(4.9, 1.0, 3.9), Vector3(3.4, 2.9, 3.6), C["l"], "kop")
	# een puntje van zijn sjaal
	var d: Vector3 = R * Vector3(0.10, 0.56, 0.82)
	var w: Vector3 = R * Vector3(-0.55, 0.45, 0.70)
	_staf(m + d * 5.8, m + d * 6.9 + w * 1.6, 1.5, 1.6, ORANJE, "sjaal")
	_staf(m + d * 6.9 + w * 1.6, m + d * 7.0 + w * 4.6, 1.6, 1.7, ORANJE, "sjaal")
	_kleur(m + d * 7.0 + w * 2.6, Vector3(2.6, 0.8, 2.6), MINT, "sjaal", Vector3(0, 0, -float(ROL.get(naam, 0.0)) + 0.5))
	_kleur(m + d * 7.0 + w * 5.0, Vector3(2.6, 0.8, 2.6), MINT, "sjaal", Vector3(0, 0, -float(ROL.get(naam, 0.0)) + 0.5))
	_wijs("oog", m + Vector3(4.9, 1.7, 5.0))
	_wijs("oog_ver", m + Vector3(6.3, 1.7, 2.0))
	_wijs("neus", m + Vector3(6.2, -0.9, 4.0))
	_wijs("bek", m + Vector3(6.4, -2.0, 4.0))
	_wijs("rug", m + Vector3(-1.0, 7.4, 0))

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if not _ziet(): return
	_ogen_erop(img, z, o, spiegel)
	_erop(img, z, "neus", [".NN.", "NNnN", ".NN."], {"N": Color("#5A4240"), "n": Color("#8B756D")}, o, spiegel)
