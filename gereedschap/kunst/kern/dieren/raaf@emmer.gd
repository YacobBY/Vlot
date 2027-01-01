# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/raaf.gd"
## Raaf met een emmer op zijn kop (Tenzij, "Raaf dicht"): *Geen hoeden op de kade.* Een emmer is geen hoed. Verder is hij dezelfde, en dat is het ergste.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "wijs", "wuifA", "wuifB", "blijA", "blijB", "sip", "schrikA", "schrikB", "loopA", "loopM", "loopB", "zit", "lachjeA", "lachjeB"]
const ZINK := Color("#B7C1CF")
const ZINK_D := Color("#8D99AC")
const ZINK_L := Color("#D9E0E9")

func houdingen() -> Array: return HEEFT
func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"lachjeA": {"oog": 2}, "lachjeB": {"oog": 1}}
	g["ook"] = {"lachje": "lachjeA"}
	return g

func _kop(t: Transform3D) -> void:
	super(t)
	var zak: float = {"schrikA": 2.4, "blijB": 0.9, "loopM": 0.8, "lachjeB": 0.6}.get(str(p["naam"]), 0.0)      # bij een sprongetje komt hij los
	_T = t * _stelsel(Vector3(-1.0, 8.2 + zak, 0), -0.12, 0.0, 0.05)
	_bus(Vector3(0, 0, 0), 3.7, 5.5, 4.2, ZINK, "emmer", 0.35)
	_bus(Vector3(0, -3.5, 0), 0.55, 5.9, 5.9, ZINK_L, "rand", 0.4)
	_bus(Vector3(0, 1.3, 0), 0.34, 4.95, 4.85, ZINK_D, "ring", 0.25)
	_bus(Vector3(0, 3.5, 0), 0.45, 4.3, 4.1, ZINK_D, "bodem", 0.3)
	var was := Vector3.ZERO                       # het hengsel hangt achter zijn kop
	for i in 9:
		var h := PI * i / 8.0
		var nu := Vector3(-5.0 * sin(h), -3.0 - 3.4 * sin(h), 5.8 * cos(h))
		if i > 0: _staf(was, nu, 0.40, 0.40, ZINK_D, "hengsel", 0.2)
		was = nu
	_T = Transform3D.IDENTITY
