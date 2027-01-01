# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/schaap.gd"
## Het schaap voor het plaatje bij het woord: zonder breipennen, bol en draad.

func plaat(naam: String, rot: int) -> Art.Plaat:          # als bij Wolle, maar zonder breipennen, bol en draad
	var m := _bouw(naam)
	p = houding(naam)
	var lijst := krullen.map(func(k: Dictionary) -> Dictionary: return {"c": m["merken"][k["m"]] + k["rest"], "r": k["r"], "groep": k["groep"], "rij": k["rij"]})
	var bak := Doek3.new(rot, Maat.punt(Vector3(Art.DIER_ANKER.x, 0, Art.DIER_ANKER.y)))
	bak.bollen(lijst)
	bak.lijn_om()
	_gezicht(bak, m["merken"])
	return bak.plaat()
