# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Losse dingen bij verhaal 3 van Los (lente). `bak.sh los_spul3` -> beeld/los_spul3.png + .json. Waar elk ding hoort staat in de .json onder `plek`, en uitgelegd in productie/gaten-los.md.
const Basis_ := preload("res://onderdelen/los/basis.gd")
const Lente := preload("res://onderdelen/los/lente.gd")

const PLEK := {
	"nest_leeg": ["erf", 223, 268, "in plaats van het ding nest"], "nest_ei": ["erf", 223, 268, "in plaats van het ding nest"], "zandhoopje": ["erf", 214, 330, "naast het nest"], "zandhoopje_spoor": ["erf", 214, 330, "in plaats van zandhoopje"], "vlieg": ["erf", 236, 212, "zoemt boven het erf"],
	"bak_voor": ["erf", 51, 326, "over Kip, als ze in de drinkbak zit"], "spetters": ["erf", 43, 308, "als Kip erin glijdt"],
	"hoed": ["lentewei", 150, 200, "vliegt van Vos omhoog en landt op Punt"], "hoed_punt": ["", 0, 0, "op het voetpunt van Punt (houding rust, kijkt rechtsonder)"], "hoed_punt_diep": ["", 0, 0, "in plaats van Punt"], "bloesem_punt": ["", 0, 0, "op het anker rug van egel@punt"], "gieter": ["lentewei", 70, 300, "op de grond; gieten: 30 px links van Punt"], "madelief": ["", 0, 0, "op het anker rug van egel@punt"],
	"klodder_geel": ["", 0, 0, "op het anker rug van egel@punt"], "klodder_groen": ["", 0, 0, "op het anker rug van egel@punt"], "neusdruppel_geel": ["", 2, -2, "op het anker bek van Das"], "neusdruppel_groen": ["", 2, -2, "op het anker bek van Das"],
	"vos_loco": ["spoorlijn", 105, 239, "over het ding trein"],
}

static func bak(uit: String) -> void: Basis_.bak(uit, "los_spul3", Lente.dingen(), {"plek": PLEK})
