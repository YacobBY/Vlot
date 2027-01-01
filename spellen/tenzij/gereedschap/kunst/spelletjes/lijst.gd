# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er te tekenen is, per onderdeel.
const Poort := preload("poort.gd")
const Rivier := preload("rivier.gd")
const Kade := preload("kade.gd")

func maak(wat: String, t: SceneTree) -> void:
	match wat:
		"poort":
			t.achter("lucht", Poort.lucht())
			t.achter("poort", Poort.muur())
		"poortspul":
			t.los("luik_dicht", Poort.luik(false), 1.0, Vector2i(40, 48))
			t.los("luik_open", Poort.luik(true), 1.0, Vector2i(39, 48))
			for i in 3: t.los("bel#%d" % i, Poort.bel(i), 1.0, Vector2i(15, 5))
			for i in 2: t.los("orgel#%d" % i, Poort.orgel(i), 1.0, Vector2i(37, 74))
			t.los("ijskar", Poort.ijskar())
			for i in 3: t.los("ijsje%d" % i, Poort.ijsje(i), 0.6, Vector2i(9, 21))
			for i in 3: t.los("wolk%d" % i, Poort.wolk(i), 0.4)
			t.los("maan", Poort.maan(), 0.4, Vector2i(20, 20))
			t.los("zon", Poort.zon(), 0.0, Vector2i(20, 20))
		"vaart_stad": t.achter(wat, Rivier.stad())
		"vaart_begin": t.achter(wat, Rivier.beginstuk())
		"vaart_gras": t.achter(wat, Rivier.gras())
		"vaart_water": t.achter(wat, Rivier.water())
		"eiland": t.los("eiland", Rivier.eiland(), 0.0, Vector2i(95, 50))
		"vaart_land": t.achter(wat, Rivier.land())
		"vaart_bos": t.achter(wat, Rivier.bos())
		"vaart_meer0": t.achter(wat, Rivier.meer(0))
		"vaart_meer1": t.achter(wat, Rivier.meer(1))
		"vaart_zee": t.achter(wat, Rivier.zee())
		"rivierspul":
			t.los("boot", Rivier.boot(), 1.0, Vector2i(40, 30))
			t.los("boot_voor", Rivier.voorkant(), 1.0, Vector2i(40, 30))
			t.los("mast_op", Rivier.mast(true), 1.0, Vector2i(35, 78))
			t.los("mast_neer", Rivier.mast(false), 1.0, Vector2i(35, 78))
			for i in 4: t.los("vlag_droog#%d" % i, Rivier.vlag(false, i), 1.0, Vector2i(8, 6))
			for i in 2: t.los("vlag_nat#%d" % i, Rivier.vlag(true, i), 1.0, Vector2i(8, 6))
			t.los("lamp_uit", Rivier.lamp(false), 1.0, Vector2i(12, 4))
			t.los("lamp_aan", Rivier.lamp(true), 0.0, Vector2i(12, 4))
			for i in 3: t.los("sluis#%d" % i, Rivier.deur(i), 1.0, Vector2i(40, 38))
			t.los("pijl_links", Rivier.bordje(-1), 0.6, Vector2i(50, 48))
			t.los("pijl_rechts", Rivier.bordje(1), 0.6, Vector2i(50, 48))
			for i in 2: t.los("lelie%d" % i, Rivier.lelie(i), 1.0, Vector2i(20, 14))
			for i in 2: t.los("kikker#%d" % i, Rivier.kikker(i), 1.0, Vector2i(17, 27))
			t.los("frietkraam", Rivier.kraam())
			t.los("lampions", Rivier.lampions())
			for i in 2: t.los("zeilboot%d" % i, Rivier.zeilboot(i), 0.8)
			for i in 6: t.los("prent%d" % i, Rivier.prent(i), 0.8, Vector2i(12, 11))
		"kade":
			t.achter("kade", Kade.teken())
			t.los("kadebord", Kade.bord(), 1.0, Vector2i(45, 76))
		"badkuip": t.los("badkuip", Kade.badkuip(), 1.0, Vector2i(40, 42))
