# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das.gd"
## DAS MET EEN KEGEL ONDER ZIJN ARM (Los, zomer): een kegel die praat, want het is Punt. In `kegelA` en `kegelB` praat de kegel, en luistert Das.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wijs", "loopA", "loopM", "loopB", "kegelA", "kegelB"]
const WIT := Color("#F8EFDF")
const STEKEL := Color("#8A6A58")
const STEKEL_D := Color("#6B5046")
const SJAAL := Color("#DD7B4E")
const SJAAL_L := Color("#DDF0E4")

func gegevens() -> Dictionary: return super().merged({"plek": "dashal", "eigen": {"kegelA": {"oor": "vooruit", "punt": 1}, "kegelB": {"oor": "vooruit", "punt": 2, "oog": 1}}, "ook": {"kegel": "kegelA"}}, true)
func houdingen() -> Array: return HEEFT
func houding(naam: String) -> Dictionary: return super(naam).merged({"arm": [Vector3(6.4, 2.6, 11.4), Vector3(3.0, 1.8, -6.8)]} if naam != "wijs" else {"arm": [Vector3(6.4, 2.6, 11.4), Vector3(10.6, 8.8, -6.2)]})

func model() -> void:
	super()
	_T = Transform3D(Basis(Vector3.RIGHT, 0.20) * Basis(Vector3.BACK, 0.10), Vector3(2.6, 6.2, 8.6))
	_staf(Vector3(0, -2.4, 0), Vector3(0, 2.6, 0), 3.2, 2.4, WIT, "kegel", 0.5)
	_bus(Vector3(0, 4.4, 0), 1.1, 2.9, 2.7, SJAAL, "sjaal", 0.6)
	for i in 3: _kleur(Vector3(0.4, 4.4, -2.0 + i * 2.2), Vector3(4, 2, 0.5), SJAAL_L, "sjaal")
	_bol(Vector3(0, 7.8, 0), Vector3(2.9, 2.8, 2.9), Color("#F6E3CF"), "hoofd")
	_bol(Vector3(-0.9, 8.6, -0.9), Vector3(3.3, 3.0, 3.3), STEKEL, "stekels")
	for q: Array in [[-3.4, 11.2, 0.4], [-1.4, 12.6, -0.6], [0.8, 12.2, -2.4], [0.0, 12.4, 1.8], [-3.6, 9.4, 2.4], [-1.6, 11.0, 3.2], [2.2, 10.8, -3.2]]: _staf(Vector3(q[0] * 0.5, 9.0, q[2] * 0.5), Vector3(q[0], q[1], q[2]), 1.0, 0.25, STEKEL_D, "stekels", 0.4)
	_wijs("punt_oog", Vector3(2.4, 7.9, 2.2))
	_wijs("punt_neus", Vector3(3.0, 7.2, 3.0))
	_T = Transform3D.IDENTITY

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	var K := {"z": Color("#4A3B3F"), "w": Color.WHITE, "m": Color("#A8474E"), "n": Color("#5B484C")}
	_erop(img, z, "punt_oog", ["z...z", "z...z"] if int(p.get("punt", 0)) != 2 else [".....", "z...z"], K, o, spiegel, Vector2i(0, 0), true)
	_erop(img, z, "punt_neus", [".n.", "..."] if int(p.get("punt", 0)) != 1 else [".n.", ".m.", ".m."], K, o, spiegel, Vector2i(0, 1), true)
