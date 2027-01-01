# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat een voegwoord met een regel doet. De wereld vraagt steeds: geldt de eerste helft nu (doet), en mag de tweede helft eigenlijk wel anders zijn (feit)?
##   var w := Wet.new("tenzij")      w.zet_q(true)      w.doet() -> false
const WOORDEN: Array[String] = ["als", "mits", "tenzij", "omdat", "hoewel", "totdat", "voordat", "zodat"]
var woord := ""
var q := false                       ## is de tweede helft nu waar?
var geweest := false                 ## is hij in deze ronde al eens waar geweest?

func _init(w := "") -> void: woord = w

func begin() -> void:
	geweest = false
	q = feit()

func zet_q(w: bool) -> void:
	q = w
	if w: geweest = true

func doet() -> bool:
	match woord:
		"als", "mits": return q
		"tenzij": return not q
		"omdat", "hoewel", "zodat": return true
		"totdat", "voordat": return not geweest
	return false

## Omdat en hoewel zeggen gewoon dat het zo is. Wat op een bord staat, is zo.
func feit() -> bool: return woord in ["omdat", "hoewel"]
func mopper() -> bool: return woord == "hoewel"
func haast() -> bool: return woord == "voordat"
func maakt() -> bool: return woord == "zodat"       ## de eerste helft zorgt voor de tweede
